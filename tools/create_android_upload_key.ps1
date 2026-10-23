# Run interactively from ANDROID_서명키_만들기.bat. Never run in an agent session.
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$keyPath = Join-Path $env:USERPROFILE 'Documents\MawangCastle-Signing\mawangcastle-upload.jks'
$secretPath = Join-Path $env:LOCALAPPDATA 'Orchestra\secrets\android_upload_pw.dpapi'
$fingerprintPath = Join-Path (Split-Path $keyPath) 'upload-certificate-sha256.txt'
$password = $null
$confirmation = $null
$pointer = [IntPtr]::Zero
$plain = $null
$secretStream = $null
$exitCode = 1
try {
    # Fail before prompting or touching anything if either existing identity is present.
    if ((Test-Path -LiteralPath $keyPath) -or (Test-Path -LiteralPath $secretPath)) {
        throw '기존 업로드 키 또는 비밀번호 파일이 있습니다. 덮어쓰지 않고 중단합니다.'
    }
    $jdk = Get-ChildItem -LiteralPath (Join-Path $env:LOCALAPPDATA 'Programs\Temurin17') -Directory |
        Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'bin\keytool.exe') } |
        Sort-Object Name -Descending | Select-Object -First 1
    if (-not $jdk) { throw 'Temurin17 keytool을 찾지 못했습니다.' }
    Write-Host '업로드 키를 만듭니다. 비밀번호는 화면에 표시되지 않습니다.'
    Write-Host '비밀번호는 채팅이나 문서에 입력하지 마세요. 안전한 암호 관리자에 따로 보관하세요.'
    $password = Read-Host '업로드 키 비밀번호 (12자 이상)' -AsSecureString
    $confirmation = Read-Host '같은 비밀번호 다시 입력' -AsSecureString
    if ($password.Length -lt 12) { throw '12자 이상으로 입력하세요. 생성하지 않았습니다.' }
    $pointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($password)
    $plain = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($pointer)
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($pointer)
    $pointer = [IntPtr]::Zero
    $pointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($confirmation)
    if ($plain -cne [Runtime.InteropServices.Marshal]::PtrToStringBSTR($pointer)) {
        throw '비밀번호가 일치하지 않습니다. 생성하지 않았습니다.'
    }
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($pointer)
    $pointer = [IntPtr]::Zero
    New-Item -ItemType Directory -Force -Path (Split-Path $keyPath), (Split-Path $secretPath) | Out-Null
    $env:ORCHESTRA_ANDROID_UPLOAD_PASSWORD = $plain
    # Lock before rechecking: two helpers cannot create/update the same identity.
    $lock = [IO.File]::Open(($keyPath + '.creating'), 'CreateNew', 'Write', 'None')
    try {
        if ((Test-Path -LiteralPath $keyPath) -or (Test-Path -LiteralPath $secretPath)) {
            throw '기존 업로드 키 또는 비밀번호 파일이 있습니다. 덮어쓰지 않고 중단합니다.'
        }
        $keytool = Join-Path $jdk.FullName 'bin\keytool.exe'
        # Only the environment variable NAME is on the process command line.
        # Capture native output in memory; never echo errors containing tool arguments.
        $oldPreference = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        $nativeOutput = & $keytool -genkeypair -noprompt -storetype JKS -keystore $keyPath `
            -alias mawangcastle-upload -keyalg RSA -keysize 4096 -validity 10000 `
            -dname 'CN=MawangCastle Upload, OU=Android, O=MawangCastle, C=KR' `
            -storepass:env ORCHESTRA_ANDROID_UPLOAD_PASSWORD -keypass:env ORCHESTRA_ANDROID_UPLOAD_PASSWORD 2>&1
        $nativeCode = $LASTEXITCODE
        $ErrorActionPreference = $oldPreference
        $nativeOutput = $null
        if ($nativeCode -ne 0) { throw 'keytool 생성 실패. 기존/부분 키는 보존했습니다. 자동 재시도하지 마세요.' }
        $encrypted = ConvertFrom-SecureString $password
        $bytes = [Text.Encoding]::ASCII.GetBytes($encrypted)
        $secretStream = [IO.File]::Open($secretPath, 'CreateNew', 'Write', 'None')
        $secretStream.Write($bytes, 0, $bytes.Length)
        $secretStream.Dispose()
        $secretStream = $null
        # Export only the public certificate to memory and hash its DER bytes.
        $ErrorActionPreference = 'Continue'
        $certificateOutput = & $keytool -exportcert -rfc -keystore $keyPath -alias mawangcastle-upload `
            -storepass:env ORCHESTRA_ANDROID_UPLOAD_PASSWORD 2>$null
        $nativeCode = $LASTEXITCODE
        $ErrorActionPreference = $oldPreference
        if ($nativeCode -ne 0) { throw '키 생성 후 인증서 확인에 실패했습니다. 키와 암호화 파일을 보존했습니다.' }
        $pem = ($certificateOutput -join "`n") -replace '(?s).*-----BEGIN CERTIFICATE-----', ''
        $pem = $pem -replace '(?s)-----END CERTIFICATE-----.*', ''
        $der = [Convert]::FromBase64String(($pem -replace '\s', ''))
        $hasher = [Security.Cryptography.SHA256]::Create()
        try { $fingerprint = ([BitConverter]::ToString($hasher.ComputeHash($der))).Replace('-', ':') }
        finally { $hasher.Dispose() }
        [IO.File]::WriteAllText($fingerprintPath, ('SHA-256: ' + $fingerprint + [Environment]::NewLine))
        Write-Host ('인증서 SHA-256: ' + $fingerprint)
        Write-Host '완료. 키 파일과 비밀번호를 USB와 클라우드 등 서로 다른 2곳에 안전하게 백업하세요.'
        Write-Host '서명키와 비밀번호를 분실하면 업데이트할 수 없습니다. 업로드 키 재설정은 별도 복구 절차입니다.'
        Write-Host 'DPAPI 파일은 이 PC의 이 Windows 계정 전용입니다. 이 파일만 백업해서는 복구할 수 없습니다.'
        $exitCode = 0
    } finally {
        $lock.Dispose()
        [IO.File]::Delete(($keyPath + '.creating'))
    }
} catch {
    # Our fixed messages only; do not dump exceptions/native output/variables.
    Write-Host '서명키 준비를 중단했습니다. 기존 키·암호화 파일은 덮어쓰지 않았습니다.'
    if ($_.Exception.Message -match '^[가-힣]') { Write-Host $_.Exception.Message }
} finally {
    Remove-Item Env:ORCHESTRA_ANDROID_UPLOAD_PASSWORD -ErrorAction SilentlyContinue
    if ($pointer -ne [IntPtr]::Zero) { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($pointer) }
    if ($secretStream) { $secretStream.Dispose() }
    if ($password) { $password.Dispose() }
    if ($confirmation) { $confirmation.Dispose() }
    $plain = $null
}
exit $exitCode
