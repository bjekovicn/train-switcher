import java.util.Properties

plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Firebase (Analytics, Crashlytics, player suggestions) is switched on by google-services.json next to this file.
if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
    apply(plugin = "com.google.firebase.crashlytics")
}

// Release signing: android/key.properties (never committed) points to the upload keystore.
// Without it, release builds are signed with the debug key (fine for testing, not for the Play Store).
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}

// AdMob app ID: ADMOB_APP_ID in config/env.json (never committed), else Google's test app ID.
val envFile = rootProject.file("../config/env.json")
val admobAppId =
    (if (envFile.exists()) (groovy.json.JsonSlurper().parse(envFile) as Map<*, *>)["ADMOB_APP_ID"] as String? else null)
        ?.takeIf { it.isNotBlank() } ?: "ca-app-pub-3940256099942544~3347511713"

android {
    namespace = "com.nb.trainswitcher"
    // flutter_local_notifications and androidx.core 1.19 need API 37 to compile against (targetSdk stays Flutter's)
    compileSdk = maxOf(flutter.compileSdkVersion, 37)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // flutter_local_notifications (daily reminder) needs library desugaring
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.nb.trainswitcher"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["admobAppId"] = admobAppId
    }

    signingConfigs {
        create("release") {
            if (keystorePropertiesFile.exists()) {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    // lintVital (fatal Android lint checks over the app and every plugin) took minutes of each release build.
    lint {
        checkReleaseBuilds = false
    }

    buildTypes {
        release {
            proguardFiles("proguard-rules.pro")
            signingConfig =
                if (keystorePropertiesFile.exists()) signingConfigs.getByName("release") else signingConfigs.getByName("debug")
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
    // Play Games leaderboard read in MainActivity (same version as the games_services plugin uses)
    implementation("com.google.android.gms:play-services-games-v2:21.0.0")
}
