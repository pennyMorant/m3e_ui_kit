import org.jetbrains.kotlin.gradle.dsl.JvmTarget

// The sample UI, shared by the Android app (:androidApp) and the iOS app
// (iosApp/, which links the M3ESampleApp framework).
plugins {
    alias(libs.plugins.kotlinMultiplatform)
    alias(libs.plugins.androidMultiplatformLibrary)
    alias(libs.plugins.composeMultiplatform)
    alias(libs.plugins.composeCompiler)
}

kotlin {
    android {
        namespace = "com.m3e.uikit.sample.shared"
        compileSdk {
            version = release(libs.versions.android.compileSdk.get().toInt()) {
                minorApiLevel = libs.versions.android.compileSdkMinor.get().toInt()
            }
        }
        minSdk = libs.versions.android.minSdk.get().toInt()
        compilerOptions {
            jvmTarget.set(JvmTarget.JVM_17)
        }
    }

    listOf(
        iosArm64(),
        iosSimulatorArm64(),
    ).forEach { iosTarget ->
        iosTarget.binaries.framework {
            baseName = "M3ESampleApp"
            isStatic = true
        }
    }

    sourceSets {
        commonMain.dependencies {
            api(projects.m3eUikit)
            implementation(libs.compose.material.icons.extended)
        }
        androidMain.dependencies {
            implementation(libs.androidx.activity.compose)
        }
    }
}
