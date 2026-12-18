import groovy.json.JsonOutput
import groovy.json.JsonSlurper
import java.util.Base64

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val flavorConfig = JsonSlurper().parse(rootProject.file("../config/flavors.json")) as Map<*, *>

// Flutter forwards --dart-define and --dart-define-from-file as Base64 key=value pairs.
val dartDefines = providers.gradleProperty("dart-defines").orNull.orEmpty()
    .split(',')
    .filter { it.isNotBlank() }
    .associate { encoded ->
        val entry = Base64.getDecoder().decode(encoded).toString(Charsets.UTF_8)
        entry.substringBefore('=') to entry.substringAfter('=')
    }

android {
    buildFeatures {
        buildConfig = true
    }

    namespace = "com.example.live_code"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.live_code"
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
    }

    flavorDimensions += "environment"
    productFlavors {
        for (environment in listOf("dev", "staging", "prod")) {
            create(environment) {
                dimension = "environment"
                val urlKey = "${environment.uppercase()}_API_BASE_URL"
                val url = dartDefines["API_BASE_URL"] ?: dartDefines[urlKey]
                    ?: (flavorConfig[urlKey] as String)
                val source = dartDefines["DATA_SOURCE"] ?: if (url.isEmpty()) "mock" else "remote"
                buildConfigField("String", "API_BASE_URL", JsonOutput.toJson(url))
                buildConfigField("String", "DATA_SOURCE", JsonOutput.toJson(source))
            }
        }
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
