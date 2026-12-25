import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Untracked: storeFile, storePassword, keyAlias, keyPassword.
val releaseKey = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}

android {
    namespace = "app.nagare.downloader"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "app.nagare.downloader"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // versionCode is the pubspec build number: MAJOR*10000 + MINOR*100 + PATCH, the same for
        // every APK of a release, so arm64 and universal replace each other. Flutter's per-ABI
        // offset is switched off in gradle.properties. Check: tool/check_version_codes.ps1.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // youtubedl-android runs its binaries from nativeLibraryDir, so they must be extracted.
    packaging {
        jniLibs.useLegacyPackaging = true
        // Zip archives named *.so; strip cannot read them.
        jniLibs.keepDebugSymbols += "**/*.zip.so"
        // Flutter has no 32-bit x86 build.
        jniLibs.excludes += "lib/x86/**"
    }

    signingConfigs {
        if (!releaseKey.isEmpty) {
            create("release") {
                storeFile = file(releaseKey.getProperty("storeFile"))
                storePassword = releaseKey.getProperty("storePassword")
                keyAlias = releaseKey.getProperty("keyAlias")
                keyPassword = releaseKey.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            // Without key.properties (a build from source) the debug key signs.
            signingConfig = signingConfigs.findByName("release")
                ?: signingConfigs.getByName("debug")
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
    val youtubedl = "0.18.1"
    implementation("io.github.junkfood02.youtubedl-android:library:$youtubedl")
    implementation("io.github.junkfood02.youtubedl-android:ffmpeg:$youtubedl")
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.11.0")
}
