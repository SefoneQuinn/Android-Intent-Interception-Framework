plugins {
    alias(libs.plugins.agp.app)
}

android {
    namespace = "io.selena.intent"
    compileSdk = 35
    buildToolsVersion = "35.0.0"

    defaultConfig {
        applicationId = "io.selena.intent"
        // libxposed API requires minSdk 26 (Android 8.0)
        minSdk = 26
        targetSdk = 35
        versionCode = 1
        versionName = "0.1.0"
    }

    buildTypes {
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles("proguard-rules.pro")
            // NOTE: debug signing for early tests only. Create a private
            // signing key before any public release (never commit it).
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    lint {
        abortOnError = true
        checkReleaseBuilds = false
    }
}

dependencies {
    // Modern libxposed API (Vector / API 102). compileOnly: the framework
    // provides the implementation at runtime on the device.
    compileOnly(libs.libxposed.api)
}
