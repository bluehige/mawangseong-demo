[CmdletBinding()]
param(
    [ValidateSet('Auto', 'Debug', 'Release')][string]$Mode = 'Auto',
    [string]$BundletoolJar,
    [switch]$PreflightOnly,
    [switch]$SkipExport
)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$work = Join-Path $root 'tmp\android_0173'
$keyPath = Join-Path $env:USERPROFILE 'Documents\MawangCastle-Signing\mawangcastle-upload.jks'
$secretPath = Join-Path $env:LOCALAPPDATA 'Orchestra\secrets\android_upload_pw.dpapi'
$password = $null
$pointer = [IntPtr]::Zero
$secret = $null
$buildLock = $null
$exitCode = 1

function Invoke-CheckedTool([string]$Executable, [string[]]$Arguments, [string]$Log) {
    # .NET starts the tool without a shell. No password values in Arguments.
    $info = New-Object Diagnostics.ProcessStartInfo
    $info.FileName = $Executable
    $info.Arguments = ($Arguments | ForEach-Object {
        '"' + [regex]::Replace([regex]::Replace($_, '(\\*)"', '$1$1\"'), '(\\+)$', '$1$1') + '"'
    }) -join ' '
    $info.UseShellExecute = $false
    $info.CreateNoWindow = $true
    $info.RedirectStandardOutput = $true
    $info.RedirectStandardError = $true
    $process = [Diagnostics.Process]::Start($info)
    try {
        $stdout = $process.StandardOutput.ReadToEndAsync()
        $stderr = $process.StandardError.ReadToEndAsync()
        $process.WaitForExit()
        $output = $stdout.Result + $stderr.Result
        if ($script:secret) { $output = $output.Replace($script:secret, '[REDACTED]') }
        [IO.File]::WriteAllText($Log, $output)
        if ($process.ExitCode -ne 0) { throw '서명/검증 도구 실패. 단계별 로그를 확인하세요.' }
        return $output
    } finally { $process.Dispose() }
}

try {
    New-Item -ItemType Directory -Force -Path $work | Out-Null
    $buildLock = [IO.File]::Open((Join-Path $work 'build.lock'), 'OpenOrCreate', 'ReadWrite', 'None')
    $helper = Join-Path $PSScriptRoot 'android_aab.py'
    & python $helper preflight
    $preflightCode = $LASTEXITCODE
    if ($preflightCode -ne 0) {
        $exitCode = $preflightCode
        throw 'SDK/NDK 선행 조건이 부족합니다. 자동 설치하지 않았습니다. preflight.json을 확인하세요.'
    }
    if ($PreflightOnly) { $exitCode = 0; return }
    if (-not $BundletoolJar -or -not (Test-Path -LiteralPath $BundletoolJar -PathType Leaf)) {
        $exitCode = 3
        throw '공식 bundletool-all JAR 경로를 -BundletoolJar로 지정하세요. 자동 다운로드하지 않습니다.'
    }
    if ($Mode -eq 'Auto') { $Mode = if (Test-Path -LiteralPath $keyPath) { 'Release' } else { 'Debug' } }
    if ($Mode -eq 'Release' -and (-not (Test-Path -LiteralPath $keyPath) -or -not (Test-Path -LiteralPath $secretPath))) {
        $exitCode = 3
        throw '업로드 키/DPAPI 비밀번호가 없습니다. 사용자가 서명키 만들기 도구를 먼저 실행해야 합니다.'
    }
    $jdk = Get-ChildItem -LiteralPath (Join-Path $env:LOCALAPPDATA 'Programs\Temurin17') -Directory |
        Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'bin\jarsigner.exe') } |
        Sort-Object Name -Descending | Select-Object -First 1
    if (-not $jdk) { throw 'Temurin17을 찾지 못했습니다.' }
    $shim = (Get-Command godot-gui.cmd).Source
    $engineMatch = [regex]::Match([IO.File]::ReadAllText($shim), '(?m)^"([^"\r\n]+\.exe)"')
    if (-not $engineMatch.Success) { throw 'Godot GUI 실행 경로를 확인하지 못했습니다.' }
    $kind = $Mode.ToLowerInvariant()
    # Export unsigned first. Godot/Gradle never receive the upload password;
    # signing later with jarsigner prevents Godot's -P password expansion/logging.
    if ($SkipExport) {
        if (-not (Test-Path -LiteralPath (Join-Path $work ('mawangcastle-1.3.1-' + $kind + '-unsigned.aab')))) {
            throw '재사용할 무서명 AAB가 없습니다.'
        }
    } else {
        & python $helper export --kind $kind --godot $engineMatch.Groups[1].Value
        if ($LASTEXITCODE -ne 0) { throw 'Godot Gradle AAB export 실패.' }
    }
    $alias = 'mawangcastle-upload'
    if ($Mode -eq 'Release') {
        $password = Get-Content -LiteralPath $secretPath -Raw | ConvertTo-SecureString
    } else {
        $settings = [IO.File]::ReadAllText((Join-Path $env:APPDATA 'Godot\editor_settings-4.6.tres'))
        $keyMatch = [regex]::Match($settings, '(?m)^export/android/debug_keystore = "([^"\r\n]+)"')
        $passMatch = [regex]::Match($settings, '(?m)^export/android/debug_keystore_pass = "([^"\r\n]+)"')
        $aliasMatch = [regex]::Match($settings, '(?m)^export/android/debug_keystore_user = "([^"\r\n]+)"')
        if (-not $keyMatch.Success -or -not $passMatch.Success) {
            throw '기존 Godot debug 키 설정이 없습니다. 키를 자동 생성하거나 추측하지 않습니다.'
        }
        $keyPath = $keyMatch.Groups[1].Value
        $alias = if ($aliasMatch.Success) { $aliasMatch.Groups[1].Value } else { 'androiddebugkey' }
        $password = ConvertTo-SecureString $passMatch.Groups[1].Value -AsPlainText -Force
        $settings = $null
        $passMatch = $null
    }
    $pointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($password)
    $secret = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($pointer)
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($pointer)
    $pointer = [IntPtr]::Zero
    $envName = 'GODOT_ANDROID_KEYSTORE_' + $Mode.ToUpperInvariant() + '_PASSWORD'
    [Environment]::SetEnvironmentVariable($envName, $secret, 'Process')
    $aab = Join-Path $work ('mawangcastle-1.3.1-' + $kind + '.aab')
    Copy-Item -LiteralPath (Join-Path $work ('mawangcastle-1.3.1-' + $kind + '-unsigned.aab')) -Destination $aab
    $signer = Join-Path $jdk.FullName 'bin\jarsigner.exe'
    Invoke-CheckedTool $signer @('-keystore', $keyPath, '-storepass:env', $envName,
        '-keypass:env', $envName, '-sigalg', 'SHA256withRSA', '-digestalg', 'SHA-256', $aab, $alias) (Join-Path $work 'sign.txt') | Out-Null
    $verified = Invoke-CheckedTool $signer @('-verify', '-verbose', '-certs', $aab) (Join-Path $work 'aab_signature.txt')
    if ($verified -notmatch 'jar verified\.') { throw 'AAB JAR 서명 확인 실패.' }
    Invoke-CheckedTool (Join-Path $jdk.FullName 'bin\keytool.exe') @('-J-Duser.language=en', '-J-Duser.country=US', '-printcert', '-jarfile', $aab) `
        (Join-Path $work 'aab_certificate.txt') | Out-Null
    & python $helper measure --kind $kind --jdk $jdk.FullName --bundletool $BundletoolJar --aab $aab --keystore $keyPath --alias $alias
    if ($LASTEXITCODE -ne 0) { throw 'bundletool 분할/용량 검증 실패.' }
    $sdk = Join-Path $env:LOCALAPPDATA 'Android\Sdk'
    $preflight = Get-Content -LiteralPath (Join-Path $work 'preflight.json') -Raw | ConvertFrom-Json
    $apksignerJar = Join-Path $sdk ('build-tools\' + $preflight.versions.buildTools + '\lib\apksigner.jar')
    $sizes = Get-Content -LiteralPath (Join-Path $work 'sizes.json') -Raw | ConvertFrom-Json
    foreach ($split in $sizes.splits) {
        Invoke-CheckedTool (Join-Path $jdk.FullName 'bin\java.exe') @('-jar', $apksignerJar, 'verify', '--verbose', '--print-certs', $split.path) `
            (Join-Path $work ((Split-Path $split.path -Leaf) + '-signature.txt')) | Out-Null
    }
    Write-Host ('AAB 생성·서명·분할 APK 검증 완료: ' + $aab)
    Write-Host 'Play Console 업로드·제출은 사용자가 직접 진행하세요.'
    $exitCode = 0
} catch {
    Write-Host 'AAB 준비 미완료. 자동 설치·Play 접속·업로드는 하지 않았습니다.'
    if ($_.Exception.Message -match '^[가-힣A-Z]') { Write-Host $_.Exception.Message }
} finally {
    if ($pointer -ne [IntPtr]::Zero) { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($pointer) }
    if ($password) { $password.Dispose() }
    if ($envName) { [Environment]::SetEnvironmentVariable($envName, $null, 'Process') }
    $secret = $null
    if ($buildLock) { $buildLock.Dispose() }
}
exit $exitCode
