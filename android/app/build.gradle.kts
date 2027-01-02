plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.youssef.qurb"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.youssef.qurb"
        // Live Updates need API 36, and the app targets a single phone on Android 17.
        minSdk = 36
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Recordings that may not be published. Git ignores the folder, and the app works without it.
    sourceSets.getByName("main").res.srcDir("src/personal/res")

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

// Google Play takes a bundle. One with the personal recordings, the Mushaf or the tafsir must never be built.
gradle.taskGraph.whenReady {
    if (hasTask(":app:bundleRelease")) {
        check(fileTree("src/personal").isEmpty) {
            "src/personal holds recordings that may not be published. See docs/ADHAN_PLAN.md"
        }
        check(listOf("mushaf/pages.json", "tafsir/muyassar.json").none { file("../../assets/$it").exists() }) {
            "assets/mushaf and assets/tafsir hold files whose terms for publishing are not settled. See docs/PHASE_4_PLAN.md"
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
    implementation("androidx.core:core-ktx:1.18.0")
    implementation("androidx.work:work-runtime:2.11.2")
    implementation("com.batoulapps.adhan:adhan2:0.0.7")
    testImplementation("junit:junit:4.13.2")
}
