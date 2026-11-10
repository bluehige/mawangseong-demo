import com.android.tools.build.bundletool.commands.BuildApksCommand;
import com.android.tools.build.bundletool.model.Password;
import com.android.tools.build.bundletool.model.SigningConfiguration;
import java.nio.file.Path;
import java.security.KeyStore.PasswordProtection;
import java.util.Arrays;
import java.util.HashMap;
import java.util.Map;
import java.util.Optional;

/** bundletool's CLI supports pass:/file:, so use its API with an inherited secret. */
class BundletoolEnv {
    public static void main(String[] args) {
        char[] password = null;
        int exitCode = 0;
        try {
            Map<String, String> flags = new HashMap<>();
            for (String arg : args) {
                if (arg.startsWith("--") && arg.contains("=")) {
                    int separator = arg.indexOf('=');
                    flags.put(arg.substring(2, separator), arg.substring(separator + 1));
                }
            }
            String envName = flags.get("password-env");
            if (!"GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD".equals(envName)
                    && !"GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD".equals(envName)) {
                throw new IllegalArgumentException("Expected build signing environment name");
            }
            password = System.getenv(envName).toCharArray();
            final char[] secret = password;
            Password supplied = new Password(() -> new PasswordProtection(secret));
            SigningConfiguration signing = SigningConfiguration.extractFromKeystore(
                    Path.of(flags.get("ks")), flags.get("ks-key-alias"),
                    Optional.of(supplied), Optional.of(supplied));
            BuildApksCommand.builder()
                    .setBundlePath(Path.of(flags.get("bundle")))
                    .setOutputFile(Path.of(flags.get("output")))
                    .setDeviceSpec(Path.of(flags.get("device-spec")))
                    .setSigningConfiguration(signing)
                    .setOverwriteOutput(true)
                    .build().execute();
            System.out.println("Device-spec APK set built with inherited signing environment.");
        } catch (Exception error) {
            System.err.println("APK set build failed (" + error.getClass().getSimpleName() + ").");
            exitCode = 1;
        } finally {
            if (password != null) Arrays.fill(password, '\0');
        }
        System.exit(exitCode);
    }
}
