plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.test_clever_tap"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.example.test_clever_tap"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    dependencies {
        // Firebase Cloud Messaging
        implementation("com.google.firebase:firebase-messaging:21.0.0")

        // AndroidX dependencies
        implementation("androidx.core:core:1.3.0")
        implementation("androidx.fragment:fragment:1.3.6")

        // For CleverTap App Inbox support
        implementation("androidx.appcompat:appcompat:1.3.1")
        implementation("androidx.recyclerview:recyclerview:1.2.1")
        implementation("androidx.viewpager:viewpager:1.0.0")
        implementation("com.google.android.material:material:1.4.0")
        implementation("com.github.bumptech.glide:glide:4.12.0")

        // Install Referrer for CleverTap
        implementation("com.android.installreferrer:installreferrer:2.2")

        // Optional AndroidX Media3 Libraries (for Audio/Video support)
        implementation("androidx.media3:media3-exoplayer:1.1.1")
        implementation("androidx.media3:media3-exoplayer-hls:1.1.1")
        implementation("androidx.media3:media3-ui:1.1.1")
    }
}

flutter {
    source = "../.."
}

// Apply Google Services plugin
apply plugin: "com.google.gms.google-services"  // Only if you're using Firebase Cloud Messaging (FCM)
