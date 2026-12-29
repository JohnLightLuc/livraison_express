import java.util.Properties

plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Clé Google Maps : jamais dans le dépôt. Par ordre : -PGOOGLE_MAPS_API_KEY, variable
// d'environnement, ou env/secrets.properties (généré par `dart run tool/sync_secrets.dart`).
val googleMapsApiKey: String = run {
    val fromProject = providers.gradleProperty("GOOGLE_MAPS_API_KEY").orNull
    val fromEnv = System.getenv("GOOGLE_MAPS_API_KEY")
    val file = rootProject.file("../../../env/secrets.properties")
    val fromFile = if (file.exists()) {
        Properties().apply { file.inputStream().use { load(it) } }.getProperty("GOOGLE_MAPS_API_KEY")
    } else null
    (fromProject ?: fromEnv ?: fromFile ?: "").also {
        if (it.isEmpty()) logger.warn("GOOGLE_MAPS_API_KEY absente : la carte restera vide.")
    }
}

android {
    namespace = "ci.express.express_driver"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // Requis par flutter_local_notifications.
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "ci.express.express_driver"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        manifestPlaceholders["googleMapsApiKey"] = googleMapsApiKey
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
