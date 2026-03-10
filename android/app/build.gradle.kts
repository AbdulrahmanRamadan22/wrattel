plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.wrattel"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.wrattel"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = 34
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }

    packagingOptions {
        exclude("lib/*/libagora_ai_denoise_extension.so")
        exclude("lib/*/libagora_spatial_audio_extension.so")
        exclude("lib/*/libagora_clear_vision_extension.so")
        exclude("lib/*/libagora_segmentation_extension.so")
        exclude("lib/*/libagora_content_inspect_extension.so")
        exclude("lib/*/libagora_screen_capture_extension.so")
        exclude("lib/*/libagora_beauty_extension.so")
        exclude("lib/*/libagora_super_resolution_extension.so")
        exclude("lib/*/libagora_face_detection_extension.so")
    }
}

flutter {
    source = "../.."
}
