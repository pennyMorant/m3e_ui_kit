import org.jetbrains.kotlin.gradle.dsl.JvmTarget
import org.jetbrains.kotlin.gradle.dsl.abi.ExperimentalAbiValidation

plugins {
    alias(libs.plugins.kotlinMultiplatform)
    alias(libs.plugins.androidMultiplatformLibrary)
    alias(libs.plugins.composeMultiplatform)
    alias(libs.plugins.composeCompiler)
    alias(libs.plugins.mavenPublish)
    alias(libs.plugins.dokka)
}

// Maven Central only takes a verified namespace: for a GitHub account,
// io.github.<name>. The Kotlin packages stay com.m3e.uikit.
group = "io.github.pennymorant"
version = "0.1.0"

// `dokkaGeneratePublicationHtml` writes the API reference to
// build/dokka/html, for the docs site (.github/workflows/docs.yml).
dokka {
    moduleName.set("m3e-uikit")
    dokkaSourceSets.configureEach {
        sourceLink {
            localDirectory.set(projectDir.resolve("src"))
            remoteUrl("https://github.com/pennyMorant/m3e_ui_kit/tree/main/kmp/m3e-uikit/src")
            remoteLineSuffix.set("#L")
        }
    }
}

kotlin {
    // The public API, Android's and the iOS klibs', is kept in api/; CI
    // fails when the code no longer matches it. After an intended change,
    // regenerate it (see CONTRIBUTING.md).
    @OptIn(ExperimentalAbiValidation::class)
    abiValidation()

    android {
        namespace = "com.m3e.uikit"
        compileSdk {
            version = release(libs.versions.android.compileSdk.get().toInt()) {
                minorApiLevel = libs.versions.android.compileSdkMinor.get().toInt()
            }
        }
        minSdk = libs.versions.android.minSdk.get().toInt()
        compilerOptions {
            jvmTarget.set(JvmTarget.JVM_17)
        }
        // The Compose UI tests in commonTest run here on Robolectric, which
        // needs the merged test manifest (ComponentActivity) and resources.
        withHostTest {
            isIncludeAndroidResources = true
        }
    }

    listOf(
        iosArm64(),
        iosSimulatorArm64(),
    ).forEach { iosTarget ->
        iosTarget.binaries.framework {
            baseName = "M3EUiKit"
            isStatic = true
        }
    }

    sourceSets {
        commonMain.dependencies {
            api(libs.compose.runtime)
            api(libs.compose.foundation)
            api(libs.compose.material3)
            api(libs.compose.material3.adaptive.navigation.suite)
            api(libs.compose.ui)
            // Used inside the kit only (a few default icons): consumers that
            // want the icon set declare it themselves.
            implementation(libs.compose.material.icons.extended)
            api(libs.compose.animation)
        }
        androidMain.dependencies {
            implementation(libs.androidx.core)
            // The FAB menu's back.
            implementation(libs.androidx.activity.compose.kit)
        }
        commonTest.dependencies {
            implementation(kotlin("test"))
            implementation(libs.compose.ui.test)
        }
        getByName("androidHostTest").dependencies {
            implementation(libs.robolectric)
            implementation(libs.androidx.compose.ui.test.manifest)
        }
    }
}

// `-Pm3e.composeReports` writes the Compose compiler's reports (which
// composables skip, which classes are stable) to build/compose-reports.
if (providers.gradleProperty("m3e.composeReports").isPresent) {
    composeCompiler {
        reportsDestination.set(layout.buildDirectory.dir("compose-reports"))
        metricsDestination.set(layout.buildDirectory.dir("compose-reports"))
    }
}

// Robolectric draws with real Skia (native graphics), so the UI tests'
// captureToImage sees the pixels Android would draw.
tasks.withType<Test>().configureEach {
    systemProperty("robolectric.graphicsMode", "NATIVE")
}

// `-Pm3e.updateGoldens` makes SeedSchemeGoldensWriter (an Android host test)
// rewrite the seed-scheme goldens both kits are tested against. When they
// change, that run fails (the golden tests in it read the old ones); the next
// run passes.
if (providers.gradleProperty("m3e.updateGoldens").isPresent) {
    val repoRoot = rootDir.parentFile.absolutePath
    tasks.withType<Test>().configureEach {
        systemProperty("m3e.updateGoldens", repoRoot)
        outputs.upToDateWhen { false }
    }
}

// Maven coordinates io.github.pennymorant:m3e-uikit (plus one artifact per
// target). `publishAllPublicationsToBuildRepository` writes them to build/repo
// for a look before they go anywhere public; the release workflow runs
// `publishAndReleaseToMavenCentral` with the Central Portal token and the
// signing key as Gradle properties (see .github/workflows/release.yml).
mavenPublishing {
    publishToMavenCentral()
    // Central needs every file signed. Without a key (a local build, CI)
    // nothing is signed, and nothing can go to Central either.
    if (providers.gradleProperty("signingInMemoryKey").isPresent) {
        signAllPublications()
    }
    coordinates(group.toString(), "m3e-uikit", version.toString())
    pom {
        name.set("M3E UI Kit")
        description.set(
            "Material 3 Expressive UI kit for Compose Multiplatform: " +
                "Jetpack Compose Material 3 Expressive on Android.",
        )
        inceptionYear.set("2026")
        url.set("https://github.com/pennyMorant/m3e_ui_kit")
        licenses {
            license {
                name.set("Apache-2.0")
                url.set("https://www.apache.org/licenses/LICENSE-2.0.txt")
                distribution.set("repo")
            }
        }
        developers {
            developer {
                id.set("pennyMorant")
                name.set("pennyMorant")
                url.set("https://github.com/pennyMorant")
            }
        }
        scm {
            url.set("https://github.com/pennyMorant/m3e_ui_kit")
            connection.set("scm:git:https://github.com/pennyMorant/m3e_ui_kit.git")
            developerConnection.set("scm:git:ssh://git@github.com/pennyMorant/m3e_ui_kit.git")
        }
    }
}

publishing {
    repositories {
        maven {
            name = "build"
            url = uri(layout.buildDirectory.dir("repo"))
        }
    }
}
