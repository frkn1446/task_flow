import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// The permanent release key lives outside the repository; key.properties
// (ignored by git) points at it. Debug builds do not need it.
val keyPropertiesFile = rootProject.file("key.properties")
val keyProperties = Properties().apply {
    if (keyPropertiesFile.exists()) keyPropertiesFile.inputStream().use { load(it) }
}

android {
    namespace = "com.furkan.task_flow"
    // Latest installed platform (ROADMAP 0.1.8: >= 36).
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.furkan.task_flow"
        // DECISIONS R11: minSdk 31 (Android 12); Android 16 features are
        // guarded at runtime.
        minSdk = 31
        targetSdk = 36
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // Patrol end-to-end tests (ROADMAP 0.2.1, working guide §5).
        testInstrumentationRunner = "pl.leancode.patrol.PatrolJUnitRunner"
        testInstrumentationRunnerArguments["clearPackageData"] = "true"
    }

    testOptions {
        execution = "ANDROIDX_TEST_ORCHESTRATOR"
    }

    signingConfigs {
        if (keyPropertiesFile.exists()) {
            create("release") {
                storeFile = rootProject.file(keyProperties.getProperty("storeFile"))
                storePassword = keyProperties.getProperty("storePassword")
                keyAlias = keyProperties.getProperty("keyAlias")
                keyPassword = keyProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.findByName("release")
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

// A release build without the key must fail loudly, never fall back to the
// debug key: an app signed with another key cannot update the installed one.
tasks.matching { it.name == "preReleaseBuild" }.configureEach {
    val present = keyPropertiesFile.exists()
    doFirst {
        if (!present) {
            throw GradleException(
                "Release signing: android/key.properties is missing. " +
                    "Restore it (storeFile, storePassword, keyAlias, keyPassword).",
            )
        }
    }
}

dependencies {
    androidTestUtil("androidx.test:orchestrator:1.5.1")
}
