plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Firebase Cloud Messaging (T-134 (6)): google-services.json depoya girmez; CI `mobil-yayin` gizli değerden yazar.
// Dosya yoksa (yerel, fork PR'ı, `ci.yml` hata ayıklama derlemesi) eklenti uygulanmaz; uygulama Firebase'siz açılır
// ve push jetonu vermez (hatırlatmalar SMS ile).
if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
}

// Yayın imzası (K4): upload key depo dışında (parola yöneticisi ve CI gizli değerleri). Ortam değişkenleri:
// OMVILA_UPLOAD_STORE_FILE (.jks yolu), OMVILA_UPLOAD_STORE_PASSWORD (PKCS12; anahtar parolası aynı).
// Yoksa yayın derlemesi hata ayıklama anahtarıyla imzalanır (yerelde `flutter run --release`); mağazaya yüklenemez.
val uploadStoreFile: String? = System.getenv("OMVILA_UPLOAD_STORE_FILE")
val uploadStorePassword: String? = System.getenv("OMVILA_UPLOAD_STORE_PASSWORD")
val hasUploadKey = !uploadStoreFile.isNullOrBlank() && !uploadStorePassword.isNullOrBlank()

android {
    namespace = "com.omvila.app"
    // sms_autofill 2.6 compileSdk 37 istiyor; Flutter 3.50 varsayılanı 36. Yalnız derleme API'si;
    // targetSdk (çalışma davranışı) Flutter'ın varsayılanında kalır.
    compileSdk = maxOf(flutter.compileSdkVersion, 37)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.omvila.app"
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

    signingConfigs {
        if (hasUploadKey) {
            create("upload") {
                storeFile = file(uploadStoreFile!!)
                storeType = "pkcs12"
                storePassword = uploadStorePassword
                keyAlias = "upload"
                keyPassword = uploadStorePassword
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(if (hasUploadKey) "upload" else "debug")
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
