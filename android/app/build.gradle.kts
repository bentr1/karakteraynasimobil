// Gerekli Java sınıflarını import et
import java.util.Properties
import java.io.FileInputStream

// key.properties dosyasını oku
val keyProperties = Properties()
val keyPropertiesFile = rootProject.file("key.properties")
if (keyPropertiesFile.exists()) {
    keyProperties.load(FileInputStream(keyPropertiesFile))
}

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

// local.properties dosyasını okuyan doğru Kotlin kodu
val localProperties = Properties()
val localPropertiesFile = rootProject.file("local.properties")
if (localPropertiesFile.exists()) {
    localProperties.load(FileInputStream(localPropertiesFile))
}

val flutterVersionCode: String? = localProperties.getProperty("flutter.versionCode")
val flutterVersionName: String? = localProperties.getProperty("flutter.versionName")
val flutterMinSdkVersion: String? = localProperties.getProperty("flutter.minSdkVersion")


android {
    namespace = "com.example.karakter_aynasi_yeni"
    // ✅ GÜNCELLENDİ: Hata mesajında istenen en yüksek SDK sürümü.
    compileSdk = 36
    // ✅ GÜNCELLENDİ: Hata mesajında istenen NDK sürümü.
    ndkVersion = "27.0.12077973"

    compileOptions {
        // ✅ GÜNCELLENDİ: Java versiyonu modernize edildi.
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        // ✅ GÜNCELLENDİ: Kotlin için Java hedefi modernize edildi.
        jvmTarget = "11"
    }

    signingConfigs {
        create("release") {
            keyAlias = keyProperties["keyAlias"] as String?
            keyPassword = keyProperties["keyPassword"] as String?
            storeFile = if (keyProperties["storeFile"] != null) file(keyProperties["storeFile"] as String) else null
            storePassword = keyProperties["storePassword"] as String?
        }
    }

    defaultConfig {
        applicationId = "com.seninadin.karakteraynasi" // Kendi paket adınla değiştir
        minSdk = (flutterMinSdkVersion ?: "23").toInt()
        targetSdk = 34 // targetSdk'yı şimdilik 34'te bırakabiliriz, bu bir sorun teşkil etmez.
        versionCode = (flutterVersionCode ?: "1").toInt()
        versionName = flutterVersionName ?: "1.0"
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
        }
    }
}

flutter {
    source = "../.."
}
