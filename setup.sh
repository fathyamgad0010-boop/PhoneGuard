#!/bin/bash
set -e

mkdir -p app/src/main/java/com/phoneguard/app
mkdir -p app/src/main/res/values
mkdir -p app/src/main/res/drawable
mkdir -p app/src/main/res/mipmap-anydpi-v26

# ------------------------------------------------------------------ settings.gradle.kts
cat > settings.gradle.kts <<'EOF_A'
pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
    }
}
rootProject.name = "PhoneGuard"
include(":app")
EOF_A

# ------------------------------------------------------------------ build.gradle.kts
cat > build.gradle.kts <<'EOF_A'
plugins {
    id("com.android.application") version "8.5.2" apply false
    id("org.jetbrains.kotlin.android") version "1.9.24" apply false
}
EOF_A

# ------------------------------------------------------------------ gradle.properties
cat > gradle.properties <<'EOF_A'
org.gradle.jvmargs=-Xmx2048m -Dfile.encoding=UTF-8
android.useAndroidX=true
kotlin.code.style=official
android.nonTransitiveRClass=true
EOF_A

# ------------------------------------------------------------------ app/build.gradle.kts
cat > app/build.gradle.kts <<'EOF_A'
plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}

android {
    namespace = "com.phoneguard.app"
    compileSdk = 34

    defaultConfig {
        applicationId = "com.phoneguard.app"
        minSdk = 26
        targetSdk = 34
        versionCode = 1
        versionName = "1.0"
    }

    buildTypes {
        release { isMinifyEnabled = false }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions { jvmTarget = "17" }

    buildFeatures { compose = true }
    composeOptions { kotlinCompilerExtensionVersion = "1.5.14" }

    packaging {
        resources { excludes += "/META-INF/{AL2.0,LGPL2.1}" }
    }
}

dependencies {
    implementation("androidx.core:core-ktx:1.13.1")
    implementation("androidx.activity:activity-compose:1.9.0")
    implementation("androidx.lifecycle:lifecycle-viewmodel-compose:2.8.2")
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.8.1")
    implementation(platform("androidx.compose:compose-bom:2024.06.00"))
    implementation("androidx.compose.ui:ui")
    implementation("androidx.compose.foundation:foundation")
    implementation("androidx.compose.material3:material3")
}
EOF_A

# ------------------------------------------------------------------ AndroidManifest.xml
cat > app/src/main/AndroidManifest.xml <<'EOF_A'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">

    <uses-permission android:name="android.permission.QUERY_ALL_PACKAGES" />
    <uses-permission android:name="android.permission.REQUEST_DELETE_PACKAGES" />
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />

    <application
        android:allowBackup="false"
        android:icon="@mipmap/ic_launcher"
        android:label="@string/app_name"
        android:supportsRtl="true"
        android:theme="@style/Theme.PhoneGuard">

        <activity
            android:name=".MainActivity"
            android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
    </application>
</manifest>
EOF_A

# ------------------------------------------------------------------ values.xml
cat > app/src/main/res/values/values.xml <<'EOF_A'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="app_name">حارس الموبايل</string>

    <style name="Theme.PhoneGuard" parent="android:Theme.Material.Light.NoActionBar">
        <item name="android:windowBackground">@android:color/white</item>
        <item name="android:statusBarColor">@android:color/white</item>
        <item name="android:navigationBarColor">@android:color/white</item>
        <item name="android:windowLightStatusBar">true</item>
    </style>
</resources>
EOF_A

# ------------------------------------------------------------------ الأيقونة (موبايل + عدسة)
cat > app/src/main/res/drawable/ic_launcher_foreground.xml <<'EOF_A'
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">

    <path
        android:fillColor="#EAF2FF"
        android:strokeColor="#1565C0"
        android:strokeWidth="3.5"
        android:strokeLineJoin="round"
        android:pathData="M36,24 H54 A6,6 0 0 1 60,30 V70 A6,6 0 0 1 54,76 H36 A6,6 0 0 1 30,70 V30 A6,6 0 0 1 36,24 Z" />

    <path
        android:strokeColor="#1565C0"
        android:strokeWidth="2.5"
        android:strokeLineCap="round"
        android:pathData="M40,30 H50" />

    <path
        android:strokeColor="#00A86B"
        android:strokeWidth="6"
        android:strokeLineCap="round"
        android:pathData="M69.5,67.5 L79,77" />

    <path
        android:fillColor="#FFFFFF"
        android:fillAlpha="0.92"
        android:strokeColor="#00A86B"
        android:strokeWidth="4"
        android:pathData="M47,58 A13,13 0 1 1 73,58 A13,13 0 1 1 47,58 Z" />

    <path
        android:strokeColor="#00A86B"
        android:strokeWidth="3.5"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M53,58 L58,63 L67,52" />
</vector>
EOF_A

cat > app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml <<'EOF_A'
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@android:color/white" />
    <foreground android:drawable="@drawable/ic_launcher_foreground" />
</adaptive-icon>
EOF_A

# ------------------------------------------------------------------ Guard.kt
cat > app/src/main/java/com/phoneguard/app/Guard.kt <<'EOF_KT'
package com.phoneguard.app

import android.app.KeyguardManager
import android.app.admin.DevicePolicyManager
import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageInfo
import android.content.pm.PackageManager
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.app.NotificationManagerCompat
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.withContext
import java.io.File
import java.security.KeyStore
import java.time.LocalDate
import java.time.temporal.ChronoUnit
import java.util.Collections

// ======================================================================= الموديلات

enum class Severity(val label: String, val weight: Int) {
    CRITICAL("خطير جدًا", 35),
    HIGH("عالي", 18),
    MEDIUM("متوسط", 8),
    LOW("منخفض", 3),
    INFO("معلومة", 0)
}

enum class FixType(val label: String) {
    UNINSTALL("🗑️ إلغاء التثبيت"),
    ACCESSIBILITY("♿ إعدادات إمكانية الوصول"),
    DEVICE_ADMIN("🛡️ مديرو الجهاز"),
    NOTIFICATION_ACCESS("🔔 الوصول للإشعارات"),
    APP_INFO("ℹ️ معلومات التطبيق"),
    DEV_OPTIONS("🧰 خيارات المطور"),
    SECURITY("🔐 إعدادات الأمان"),
    WIFI("📶 إعدادات الواي فاي"),
    VPN("🌐 إعدادات VPN"),
    UPDATE("⬆️ تحديث النظام")
}

data class Fix(val type: FixType, val packageName: String? = null)

data class Finding(
    val id: String,
    val title: String,
    val reasons: List<String>,
    val severity: Severity,
    val howTo: String,
    val fixes: List<Fix> = emptyList(),
    val packageName: String? = null
) {
    val key: String get() = packageName ?: id
}

data class ScanResult(
    val findings: List<Finding>,
    val appsScanned: Int,
    val durationMs: Long
) {
    val score: Int
        get() = (100 - findings.sumOf { it.severity.weight }).coerceIn(0, 100)

    fun toReport(): String = buildString {
        appendLine("تقرير حارس الموبايل")
        appendLine("درجة الأمان: $score / 100")
        appendLine("تطبيقات تم فحصها: $appsScanned")
        appendLine("------------------------")
        if (findings.isEmpty()) appendLine("مفيش تهديدات ظاهرة ✅")
        findings.forEach { f ->
            appendLine("[${f.severity.label}] ${f.title}")
            f.reasons.forEach { appendLine("  - $it") }
            appendLine("  الحل: ${f.howTo}")
            appendLine()
        }
    }
}

// ======================================================================= الحلول

object Fixes {
    /** يفتح الشاشة المناسبة للحل. كل خطوة بتتم بتأكيد من المستخدم. */
    fun run(ctx: Context, fix: Fix): Boolean {
        val pkgUri = fix.packageName?.let { Uri.parse("package:$it") }
        val intent = when (fix.type) {
            FixType.UNINSTALL ->
                if (pkgUri != null) Intent(Intent.ACTION_DELETE, pkgUri) else Intent(Settings.ACTION_SETTINGS)
            FixType.ACCESSIBILITY -> Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)
            FixType.DEVICE_ADMIN -> Intent("android.settings.DEVICE_ADMIN_SETTINGS")
            FixType.NOTIFICATION_ACCESS -> Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS)
            FixType.APP_INFO ->
                if (pkgUri != null) Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, pkgUri)
                else Intent(Settings.ACTION_SETTINGS)
            FixType.DEV_OPTIONS -> Intent(Settings.ACTION_APPLICATION_DEVELOPMENT_SETTINGS)
            FixType.SECURITY -> Intent(Settings.ACTION_SECURITY_SETTINGS)
            FixType.WIFI -> Intent(Settings.ACTION_WIFI_SETTINGS)
            FixType.VPN -> Intent(Settings.ACTION_VPN_SETTINGS)
            FixType.UPDATE -> Intent("android.settings.SYSTEM_UPDATE_SETTINGS")
        }
        return try {
            ctx.startActivity(intent)
            true
        } catch (e: Exception) {
            try {
                ctx.startActivity(Intent(Settings.ACTION_SETTINGS))
                true
            } catch (e2: Exception) {
                false
            }
        }
    }
}

// ======================================================================= الفحص

@Suppress("DEPRECATION")
class PhoneScanner(private val ctx: Context) {

    private val pm: PackageManager = ctx.packageManager

    suspend fun scan(ignored: Set<String>, onProgress: (String, Float) -> Unit): ScanResult =
        withContext(Dispatchers.Default) {
            val t0 = System.currentTimeMillis()
            val all = mutableListOf<Finding>()

            onProgress("بفحص إعدادات الحماية في الجهاز…", 0.10f); delay(400)
            all += safe { checkDeviceSettings() }

            onProgress("بفحص الشبكة والشهادات والـ VPN…", 0.30f); delay(400)
            all += safe { checkNetwork() }

            onProgress("بدوّر على علامات الروت…", 0.45f); delay(400)
            all += safe { checkRoot() }

            onProgress("بفحص التطبيقات والصلاحيات…", 0.60f); delay(300)
            var count = 0
            try {
                val (f, c) = scanApps()
                all += f
                count = c
            } catch (e: Exception) {
                // نكمل حتى لو حصل خطأ في جزء
            }

            onProgress("بجمّع النتائج…", 0.95f); delay(300)
            val filtered = all.filter { it.key !in ignored }.sortedBy { it.severity.ordinal }
            onProgress("خلص الفحص ✅", 1f)
            ScanResult(filtered, count, System.currentTimeMillis() - t0)
        }

    private fun safe(block: () -> List<Finding>): List<Finding> =
        try { block() } catch (e: Exception) { emptyList() }

    // ------------------------------------------------------------ إعدادات الجهاز
    private fun checkDeviceSettings(): List<Finding> {
        val out = mutableListOf<Finding>()
        val cr = ctx.contentResolver

        val km = ctx.getSystemService(KeyguardManager::class.java)
        if (km != null && !km.isDeviceSecure) {
            out += Finding(
                "lock", "الجهاز من غير قفل شاشة",
                listOf("أي حد يمسك الموبايل يقدر يدخل على كل بياناتك وحساباتك."),
                Severity.HIGH,
                "فعّل بصمة أو PIN أو Pattern قوي من إعدادات الأمان.",
                listOf(Fix(FixType.SECURITY))
            )
        }

        val wifiAdb = Settings.Global.getInt(cr, "adb_wifi_enabled", 0) == 1
        val adb = Settings.Global.getInt(cr, Settings.Global.ADB_ENABLED, 0) == 1
        val dev = Settings.Global.getInt(cr, Settings.Global.DEVELOPMENT_SETTINGS_ENABLED, 0) == 1

        if (wifiAdb) {
            out += Finding(
                "adbwifi", "Wireless Debugging شغّال",
                listOf("أي جهاز على نفس الشبكة ممكن يحاول يتحكم في الموبايل عن بُعد."),
                Severity.HIGH,
                "افتح خيارات المطور وقفل Wireless debugging، والأفضل تقفل خيارات المطور كلها.",
                listOf(Fix(FixType.DEV_OPTIONS))
            )
        } else if (adb) {
            out += Finding(
                "adb", "USB Debugging شغّال",
                listOf("لو وصّلت الموبايل بكمبيوتر غريب أو شاحن عام ممكن يتسحب منه بيانات."),
                Severity.MEDIUM,
                "افتح خيارات المطور وقفل USB debugging لو مش محتاجه.",
                listOf(Fix(FixType.DEV_OPTIONS))
            )
        } else if (dev) {
            out += Finding(
                "dev", "خيارات المطور مفعّلة",
                listOf("مش خطر بحد ذاته، لكن الأفضل تقفلها لو مش بتستخدمها."),
                Severity.LOW,
                "افتح خيارات المطور وقفلها من الزرار اللي فوق.",
                listOf(Fix(FixType.DEV_OPTIONS))
            )
        }

        if (Settings.Global.getInt(cr, "package_verifier_enable", 1) == 0) {
            out += Finding(
                "verifier", "فحص التطبيقات (Play Protect) متقفل",
                listOf("الحماية اللي بتفحص التطبيقات المثبّتة من خارج المتجر مش شغالة."),
                Severity.MEDIUM,
                "افتح Google Play ← الملف الشخصي ← Play Protect ← الإعدادات وفعّل الفحص.",
                listOf(Fix(FixType.SECURITY))
            )
        }

        try {
            val patch = LocalDate.parse(Build.VERSION.SECURITY_PATCH)
            val days = ChronoUnit.DAYS.between(patch, LocalDate.now())
            if (days > 180) {
                out += Finding(
                    "patch", "تحديثات الأمان قديمة",
                    listOf("آخر تحديث أمان: ${Build.VERSION.SECURITY_PATCH} (من حوالي ${days / 30} شهر)."),
                    if (days > 365) Severity.HIGH else Severity.MEDIUM,
                    "اعمل تحديث للنظام لو متاح. لو مفيش، يبقى الجهاز وقف دعمه وتحتاج تحذر أكتر.",
                    listOf(Fix(FixType.UPDATE))
                )
            }
        } catch (e: Exception) { }

        if (Build.VERSION.SDK_INT < 30) {
            out += Finding(
                "oldos", "نسخة أندرويد قديمة (${Build.VERSION.RELEASE})",
                listOf("النسخ القديمة فيها ثغرات معروفة ومبتتصلحش."),
                Severity.MEDIUM,
                "حدّث النظام لو متاح، أو فكّر تغيّر الجهاز على المدى البعيد.",
                listOf(Fix(FixType.UPDATE))
            )
        }
        return out
    }

    // ------------------------------------------------------------ الشبكة
    private fun checkNetwork(): List<Finding> {
        val out = mutableListOf<Finding>()

        try {
            val ks = KeyStore.getInstance("AndroidCAStore")
            ks.load(null, null)
            val user = Collections.list(ks.aliases()).filter { it.startsWith("user:") }
            if (user.isNotEmpty()) {
                out += Finding(
                    "usercerts", "شهادات أمان مثبّتة يدويًا (${user.size})",
                    listOf(
                        "الشهادات دي بتسمح لجهة بمراقبة اتصالك المشفّر (HTTPS) لو مش انت اللي ضفتها.",
                        "ممكن تكون شرعية لو شركتك أو برنامج حماية ضافها."
                    ),
                    Severity.HIGH,
                    "افتح: الإعدادات ← الأمان ← التشفير وبيانات الاعتماد ← بيانات اعتماد المستخدم، واحذف أي شهادة مش عارفها.",
                    listOf(Fix(FixType.SECURITY))
                )
            }
        } catch (e: Exception) { }

        val cm = ctx.getSystemService(ConnectivityManager::class.java)
        if (cm != null) {
            val proxy = cm.defaultProxy
            if (proxy != null && !proxy.host.isNullOrBlank()) {
                out += Finding(
                    "proxy", "فيه Proxy شغّال على الشبكة",
                    listOf("كل تصفحك بيعدّي على ${proxy.host}:${proxy.port} وده ممكن يتراقب."),
                    Severity.HIGH,
                    "افتح إعدادات الواي فاي ← الشبكة الحالية ← Proxy واختار None.",
                    listOf(Fix(FixType.WIFI))
                )
            }
            val caps = cm.getNetworkCapabilities(cm.activeNetwork)
            if (caps != null && caps.hasTransport(NetworkCapabilities.TRANSPORT_VPN)) {
                out += Finding(
                    "vpn", "فيه VPN شغّال حاليًا",
                    listOf("لو انت اللي شغّلته يبقى تمام. لو لأ، كل نشاطك ممكن يعدّي على سيرفر غريب."),
                    Severity.LOW,
                    "افتح إعدادات VPN وتأكد إن كل الاتصالات هناك تعرفها، واحذف أي حاجة مش معروفة.",
                    listOf(Fix(FixType.VPN))
                )
            }
        }
        return out
    }

    // ------------------------------------------------------------ الروت
    private fun checkRoot(): List<Finding> {
        val reasons = mutableListOf<String>()
        val paths = listOf(
            "/system/bin/su", "/system/xbin/su", "/sbin/su", "/su/bin/su",
            "/data/local/xbin/su", "/data/local/bin/su", "/system/sd/xbin/su",
            "/system/app/Superuser.apk"
        )
        paths.filter { try { File(it).exists() } catch (e: Exception) { false } }
            .forEach { reasons += "ملف روت موجود: $it" }

        if (Build.TAGS?.contains("test-keys") == true) {
            reasons += "النظام موقّع بمفاتيح اختبار (test-keys)"
        }
        listOf(
            "com.topjohnwu.magisk", "eu.chainfire.supersu", "me.weishu.kernelsu",
            "com.koushikdutta.superuser", "com.noshufou.android.su", "com.thirdparty.superuser"
        ).filter { isInstalled(it) }.forEach { reasons += "تطبيق إدارة روت: $it" }

        if (reasons.isEmpty()) return emptyList()
        return listOf(
            Finding(
                "root", "الجهاز عليه روت (Root)",
                reasons,
                Severity.HIGH,
                "الروت بيدّي أي تطبيق صلاحيات كاملة على الجهاز. لو انت اللي عملته وعارف بتعمل إيه اضغط تجاهل. " +
                    "لو مش انت، اعمل نسخة احتياطية لبياناتك ونزّل الروم الرسمي من جديد (Factory Reset / Flash).",
                emptyList()
            )
        )
    }

    private fun isInstalled(pkg: String): Boolean =
        try { pm.getPackageInfo(pkg, 0); true } catch (e: Exception) { false }

    // ------------------------------------------------------------ التطبيقات
    private fun installedPackages(): List<PackageInfo> {
        val flags = PackageManager.GET_PERMISSIONS
        return if (Build.VERSION.SDK_INT >= 33) {
            pm.getInstalledPackages(PackageManager.PackageInfoFlags.of(flags.toLong()))
        } else {
            pm.getInstalledPackages(flags)
        }
    }

    private fun installerOf(pkg: String): String? = try {
        if (Build.VERSION.SDK_INT >= 30) pm.getInstallSourceInfo(pkg).installingPackageName
        else pm.getInstallerPackageName(pkg)
    } catch (e: Exception) { null }

    private fun accessibilityPackages(): Set<String> = try {
        val s = Settings.Secure.getString(ctx.contentResolver, Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES)
        (s ?: "").split(':').map { it.substringBefore('/') }.filter { it.isNotBlank() }.toSet()
    } catch (e: Exception) { emptySet() }

    private fun adminPackages(): Set<String> = try {
        val dpm = ctx.getSystemService(DevicePolicyManager::class.java)
        (dpm?.activeAdmins ?: emptyList()).map { it.packageName }.toSet()
    } catch (e: Exception) { emptySet() }

    private fun listenerPackages(): Set<String> = try {
        NotificationManagerCompat.getEnabledListenerPackages(ctx)
    } catch (e: Exception) { emptySet() }

    private fun scanApps(): Pair<List<Finding>, Int> {
        val a11y = accessibilityPackages()
        val admins = adminPackages()
        val listeners = listenerPackages()

        val findings = mutableListOf<Finding>()
        val sideloadedOnly = mutableListOf<String>()
        var count = 0

        for (pi in installedPackages()) {
            val ai = pi.applicationInfo ?: continue
            val pkg = pi.packageName
            if (pkg == ctx.packageName) continue
            if ((ai.flags and ApplicationInfo.FLAG_SYSTEM) != 0) continue
            count++

            val label = pm.getApplicationLabel(ai).toString()
            val installer = installerOf(pkg)
            val sideloaded = installer == null || installer !in TRUSTED_INSTALLERS

            val requested = HashSet<String>()
            val granted = HashSet<String>()
            val req = pi.requestedPermissions ?: emptyArray()
            val fl = pi.requestedPermissionsFlags ?: IntArray(0)
            req.forEachIndexed { i, p ->
                requested += p
                if (i < fl.size && (fl[i] and PackageInfo.REQUESTED_PERMISSION_GRANTED) != 0) granted += p
            }

            val internet = "android.permission.INTERNET" in requested
            val hasA11y = pkg in a11y
            val hasAdmin = pkg in admins
            val hasListener = pkg in listeners
            val smsGranted = granted.any { it in SMS_PERMS }
            val overlay = "android.permission.SYSTEM_ALERT_WINDOW" in requested
            val spyGranted = granted.count { it in SURVEILLANCE_PERMS }

            val rs = mutableListOf<Pair<Severity, String>>()
            val fixes = mutableListOf(Fix(FixType.UNINSTALL, pkg))

            val lower = (pkg + " " + label).lowercase()
            if (SPY_KEYWORDS.any { lower.contains(it) }) {
                rs += (if (sideloaded) Severity.HIGH else Severity.MEDIUM) to
                    "الاسم بيشبه برامج التجسس/المراقبة المعروفة."
            }
            if (hasA11y) {
                rs += (if (sideloaded) Severity.HIGH else Severity.MEDIUM) to
                    "عنده خدمة إمكانية وصول مفعّلة: يقدر يقرأ شاشتك وكل اللي بتكتبه ويتحكم فيها."
                fixes += Fix(FixType.ACCESSIBILITY)
            }
            if (hasAdmin) {
                rs += (if (sideloaded) Severity.HIGH else Severity.MEDIUM) to
                    "مفعّل كمدير للجهاز: بيصعّب حذفه وممكن يقفل أو يمسح الجهاز."
                fixes += Fix(FixType.DEVICE_ADMIN)
            }
            if (hasListener) {
                rs += (if (sideloaded) Severity.HIGH else Severity.LOW) to
                    "يقدر يقرأ كل إشعاراتك (ومنها أكواد التحقق OTP)."
                fixes += Fix(FixType.NOTIFICATION_ACCESS)
            }
            if (smsGranted && internet && sideloaded) {
                rs += Severity.CRITICAL to
                    "من خارج المتجر وعنده صلاحية الرسائل + إنترنت: أسلوب معروف لسرقة أكواد البنوك."
            }
            if (overlay && sideloaded) {
                rs += (if (hasA11y) Severity.CRITICAL else Severity.MEDIUM) to
                    (if (hasA11y) "بيرسم فوق التطبيقات + إمكانية وصول: نفس أسلوب فيروسات البنوك."
                    else "يطلب الرسم فوق التطبيقات (ممكن يستخدمها في صفحات تصيّد).")
            }
            if (spyGranted >= 3 && sideloaded) {
                rs += Severity.HIGH to
                    "من خارج المتجر وواخد $spyGranted صلاحيات حساسة (ميكروفون/كاميرا/مكالمات/موقع/رسائل)."
            }
            if ("android.permission.REQUEST_INSTALL_PACKAGES" in requested && sideloaded) {
                rs += Severity.MEDIUM to "يقدر ينزّل ويثبّت تطبيقات تانية."
            }
            if ((ai.flags and ApplicationInfo.FLAG_DEBUGGABLE) != 0) {
                rs += Severity.MEDIUM to "التطبيق في وضع debug (سهل التلاعب فيه)."
            }
            if (rs.isNotEmpty() && sideloaded && pm.getLaunchIntentForPackage(pkg) == null) {
                rs += Severity.MEDIUM to "مفيش له أيقونة تشغيل: ممكن يكون بيتخفى."
            }

            if (rs.isEmpty()) {
                if (sideloaded) sideloadedOnly += label
                continue
            }

            val top = rs.minByOrNull { it.first.ordinal }!!.first
            val reasons = mutableListOf("📦 $pkg")
            reasons += (if (sideloaded) "مصدر التثبيت: خارج المتاجر المعروفة" else "مصدر التثبيت: متجر موثوق")
            reasons += rs.sortedBy { it.first.ordinal }.map { it.second }
            fixes += Fix(FixType.APP_INFO, pkg)

            findings += Finding(
                id = "app:$pkg",
                title = label,
                reasons = reasons,
                severity = top,
                howTo = "لو مش فاكر إنك نزّلت التطبيق ده أو مش محتاجه، احذفه. اضغط (إلغاء التثبيت) وهيظهر تأكيد من النظام. " +
                    "لو رفض الحذف لأنه مدير جهاز: اضغط (مديرو الجهاز) وألغِ تفعيله ثم احذفه. " +
                    "لو التطبيق تعرفه وواثق فيه اضغط (تجاهل).",
                fixes = fixes.distinct(),
                packageName = pkg
            )
        }

        if (sideloadedOnly.isNotEmpty()) {
            findings += Finding(
                id = "sideloaded",
                title = "تطبيقات من خارج المتاجر (${sideloadedOnly.size})",
                reasons = sideloadedOnly.take(15).map { "• $it" } +
                    (if (sideloadedOnly.size > 15) listOf("… و${sideloadedOnly.size - 15} غيرهم") else emptyList()),
                severity = Severity.INFO,
                howTo = "مفيهاش مؤشرات خطر، لكن اتأكد إنك نزّلتها من مصدر موثوق.",
                fixes = emptyList()
            )
        }
        return findings to count
    }

    private companion object {
        val TRUSTED_INSTALLERS = setOf(
            "com.android.vending", "com.sec.android.app.samsungapps", "com.huawei.appmarket",
            "com.xiaomi.mipicks", "com.xiaomi.market", "com.amazon.venezia",
            "com.heytap.market", "com.oppo.market", "com.vivo.appstore", "com.bbk.appstore"
        )
        val SMS_PERMS = setOf("android.permission.READ_SMS", "android.permission.RECEIVE_SMS")
        val SURVEILLANCE_PERMS = setOf(
            "android.permission.RECORD_AUDIO", "android.permission.CAMERA",
            "android.permission.READ_CALL_LOG", "android.permission.ACCESS_BACKGROUND_LOCATION",
            "android.permission.READ_SMS", "android.permission.RECEIVE_SMS"
        )
        val SPY_KEYWORDS = listOf(
            "spy", "stalk", "keylog", "mspy", "flexispy", "hoverwatch",
            "phonesheriff", "webwatcher", "eyezy", "thetruthspy", "snoop"
        )
    }
}
EOF_KT

# ------------------------------------------------------------------ MainActivity.kt
cat > app/src/main/java/com/phoneguard/app/MainActivity.kt <<'EOF_KT'
package com.phoneguard.app

import android.app.Application
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.widget.Toast
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.viewModels
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import kotlinx.coroutines.launch

// ======================================================================= ViewModel

class MainViewModel(app: Application) : AndroidViewModel(app) {

    private val prefs = app.getSharedPreferences("guard", Context.MODE_PRIVATE)
    private val scanner = PhoneScanner(app)

    var scanning by mutableStateOf(false)
        private set
    var progress by mutableStateOf(0f)
        private set
    var step by mutableStateOf("")
        private set
    var result by mutableStateOf<ScanResult?>(null)
        private set
    var ignoredCount by mutableStateOf(loadIgnored().size)
        private set

    private var needsRescan = false

    private fun loadIgnored(): Set<String> =
        HashSet<String>(prefs.getStringSet("ignored", emptySet()) ?: emptySet())

    fun startScan() {
        if (scanning) return
        scanning = true
        progress = 0f
        viewModelScope.launch {
            try {
                result = scanner.scan(loadIgnored()) { s, p -> step = s; progress = p }
            } finally {
                scanning = false
            }
        }
    }

    fun ignore(f: Finding) {
        val set = HashSet<String>(loadIgnored())
        set += f.key
        prefs.edit().putStringSet("ignored", set).apply()
        ignoredCount = set.size
        result = result?.let { r -> r.copy(findings = r.findings.filter { it.key != f.key }) }
    }

    fun resetIgnored() {
        prefs.edit().remove("ignored").apply()
        ignoredCount = 0
        startScan()
    }

    fun markFixLaunched() { needsRescan = true }

    fun onResume() {
        if (needsRescan && !scanning) {
            needsRescan = false
            startScan()
        }
    }
}

// ======================================================================= Activity

class MainActivity : ComponentActivity() {

    private val vm: MainViewModel by viewModels()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent {
            GuardTheme {
                CompositionLocalProvider(LocalLayoutDirection provides LayoutDirection.Rtl) {
                    GuardApp(vm)
                }
            }
        }
    }

    override fun onResume() {
        super.onResume()
        vm.onResume()
    }
}

// ======================================================================= الواجهة

val Blue = Color(0xFF1565C0)
val Green = Color(0xFF1B9E5A)
val Amber = Color(0xFFF2A100)
val Red = Color(0xFFD93025)
val Ink = Color(0xFF263238)

fun Severity.color(): Color = when (this) {
    Severity.CRITICAL -> Color(0xFFB00020)
    Severity.HIGH -> Color(0xFFE8590C)
    Severity.MEDIUM -> Color(0xFFF2A100)
    Severity.LOW -> Color(0xFF1565C0)
    Severity.INFO -> Color(0xFF6B7785)
}

@Composable
fun GuardTheme(content: @Composable () -> Unit) {
    MaterialTheme(
        colorScheme = lightColorScheme(primary = Blue, background = Color.White, surface = Color.White),
        content = content
    )
}

@Composable
fun GuardApp(vm: MainViewModel) {
    val ctx = LocalContext.current
    val result = vm.result

    Scaffold(containerColor = Color.White) { pad ->
        LazyColumn(
            modifier = Modifier.fillMaxSize().padding(pad),
            contentPadding = PaddingValues(16.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp),
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            item {
                Text("🛡️ حارس الموبايل", fontSize = 26.sp, fontWeight = FontWeight.Bold, color = Blue)
            }
            item { ScoreRing(result?.score, vm.scanning, vm.progress) }
            item { StatusText(result, vm.scanning) }

            if (vm.scanning) {
                item {
                    Column(horizontalAlignment = Alignment.CenterHorizontally) {
                        LinearProgressIndicator(
                            progress = { vm.progress },
                            modifier = Modifier.fillMaxWidth().clip(RoundedCornerShape(50))
                        )
                        Text(vm.step, modifier = Modifier.padding(top = 8.dp), color = Ink)
                    }
                }
            } else {
                item {
                    Button(
                        onClick = vm::startScan,
                        modifier = Modifier.fillMaxWidth().padding(horizontal = 8.dp),
                        shape = RoundedCornerShape(16.dp)
                    ) {
                        Text(
                            if (result == null) "🔍 ابدأ الفحص الشامل" else "🔄 افحص تاني",
                            fontSize = 18.sp,
                            modifier = Modifier.padding(vertical = 6.dp)
                        )
                    }
                }
            }

            if (result == null && !vm.scanning) {
                item { IntroCard() }
            }

            if (result != null && !vm.scanning) {
                item {
                    Text(
                        "اتفحص ${result.appsScanned} تطبيق في ${result.durationMs / 1000.0} ثانية",
                        fontSize = 13.sp, color = Color(0xFF6B7785)
                    )
                }
                if (result.findings.none { it.severity != Severity.INFO }) {
                    item { SafeCard() }
                }
                items(result.findings, key = { it.id }) { f ->
                    FindingCard(
                        f = f,
                        onFix = { fx ->
                            if (Fixes.run(ctx, fx)) vm.markFixLaunched()
                            else Toast.makeText(ctx, "مقدرتش أفتح الشاشة دي، افتح الإعدادات يدويًا", Toast.LENGTH_LONG).show()
                        },
                        onIgnore = { vm.ignore(f) }
                    )
                }
                item {
                    Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        OutlinedButton(onClick = { shareReport(ctx, result) }) { Text("📤 شارك التقرير") }
                        if (vm.ignoredCount > 0) {
                            OutlinedButton(onClick = vm::resetIgnored) {
                                Text("↩️ رجّع المتجاهَل (${vm.ignoredCount})")
                            }
                        }
                    }
                }
                item { Disclaimer() }
            }
        }
    }
}

@Composable
fun ScoreRing(score: Int?, scanning: Boolean, progress: Float) {
    val target = if (scanning) progress else (score ?: 0) / 100f
    val animated by animateFloatAsState(targetValue = target, animationSpec = tween(700), label = "ring")
    val color = when {
        scanning -> Blue
        score == null -> Color(0xFF9AA5B1)
        score >= 85 -> Green
        score >= 60 -> Amber
        else -> Red
    }
    Box(Modifier.size(210.dp), contentAlignment = Alignment.Center) {
        Canvas(Modifier.fillMaxSize()) {
            val sw = 20.dp.toPx()
            val tl = Offset(sw / 2, sw / 2)
            val sz = Size(size.width - sw, size.height - sw)
            drawArc(
                color = Color(0xFFE9EEF4), startAngle = 0f, sweepAngle = 360f, useCenter = false,
                topLeft = tl, size = sz, style = Stroke(sw)
            )
            drawArc(
                color = color, startAngle = -90f, sweepAngle = 360f * animated, useCenter = false,
                topLeft = tl, size = sz, style = Stroke(sw, cap = StrokeCap.Round)
            )
        }
        Column(horizontalAlignment = Alignment.CenterHorizontally) {
            when {
                scanning -> Text("${(progress * 100).toInt()}%", fontSize = 44.sp, fontWeight = FontWeight.Bold, color = color)
                score == null -> Text("🛡️", fontSize = 60.sp)
                else -> {
                    Text("$score", fontSize = 56.sp, fontWeight = FontWeight.Bold, color = color)
                    Text("من 100", fontSize = 14.sp, color = Color(0xFF6B7785))
                }
            }
        }
    }
}

@Composable
fun StatusText(result: ScanResult?, scanning: Boolean) {
    val (text, color) = when {
        scanning -> "الفحص شغّال… استنى شوية" to Blue
        result == null -> "لسه ماتفحصش الجهاز" to Color(0xFF6B7785)
        result.score >= 85 -> "جهازك في حالة كويسة ✅" to Green
        result.score >= 60 -> "فيه حاجات محتاجة انتباهك ⚠️" to Amber
        else -> "جهازك محتاج تدخّل عاجل 🚨" to Red
    }
    Text(text, fontSize = 20.sp, fontWeight = FontWeight.Bold, color = color, textAlign = TextAlign.Center)
}

@Composable
fun IntroCard() {
    Card(
        modifier = Modifier.fillMaxWidth(),
        shape = RoundedCornerShape(16.dp),
        colors = CardDefaults.cardColors(containerColor = Color(0xFFF3F8FF))
    ) {
        Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
            Text("هنفحص إيه؟", fontWeight = FontWeight.Bold, color = Blue)
            Text("• التطبيقات المشبوهة وصلاحياتها الخطيرة", color = Ink)
            Text("• خدمات إمكانية الوصول ومديرو الجهاز والوصول للإشعارات", color = Ink)
            Text("• قفل الشاشة والتحديثات والروت وUSB Debugging", color = Ink)
            Text("• الشهادات المثبّتة يدويًا والـ Proxy والـ VPN", color = Ink)
            Text("🔒 الفحص كله على جهازك، ومفيش أي بيانات بتتبعت لأي مكان.", color = Green, fontWeight = FontWeight.Bold)
        }
    }
}

@Composable
fun SafeCard() {
    Card(
        modifier = Modifier.fillMaxWidth(),
        shape = RoundedCornerShape(16.dp),
        colors = CardDefaults.cardColors(containerColor = Color(0xFFEAF8F0))
    ) {
        Text(
            "✅ مفيش أي تهديد ظاهر. كمّل على نفس الحذر.",
            modifier = Modifier.padding(16.dp), color = Green, fontWeight = FontWeight.Bold
        )
    }
}

@Composable
fun Disclaimer() {
    Text(
        "ملحوظة: التطبيق بيفحص الصلاحيات والسلوك والإعدادات، وده مش بديل كامل لمضاد فيروسات متخصص. " +
            "لو شاكك إنك مخترَق: غيّر الباسوردات من جهاز تاني، فعّل التحقق بخطوتين، وفكّر في Factory Reset.",
        fontSize = 12.sp, color = Color(0xFF6B7785), textAlign = TextAlign.Center
    )
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
fun FindingCard(f: Finding, onFix: (Fix) -> Unit, onIgnore: () -> Unit) {
    var open by remember { mutableStateOf(false) }
    val c = f.severity.color()
    Card(
        modifier = Modifier.fillMaxWidth(),
        shape = RoundedCornerShape(16.dp),
        colors = CardDefaults.cardColors(containerColor = c.copy(alpha = 0.06f)),
        border = BorderStroke(1.dp, c.copy(alpha = 0.5f))
    ) {
        Column(Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Text(
                    f.title, modifier = Modifier.weight(1f),
                    fontWeight = FontWeight.Bold, fontSize = 16.sp, color = Ink
                )
                Box(
                    Modifier.clip(RoundedCornerShape(50)).background(c)
                        .padding(horizontal = 10.dp, vertical = 3.dp)
                ) {
                    Text(f.severity.label, color = Color.White, fontSize = 12.sp)
                }
            }
            f.reasons.forEach { Text(it, fontSize = 13.sp, color = Color(0xFF3B4650)) }

            TextButton(onClick = { open = !open }) {
                Text(if (open) "إخفاء الحل ▲" else "إيه الحل؟ ▼")
            }
            if (open) {
                Text(f.howTo, fontSize = 13.sp, color = Ink)
            }

            FlowRow(
                horizontalArrangement = Arrangement.spacedBy(8.dp),
                verticalArrangement = Arrangement.spacedBy(4.dp)
            ) {
                f.fixes.forEach { fx ->
                    Button(
                        onClick = { onFix(fx) },
                        colors = ButtonDefaults.buttonColors(
                            containerColor = if (fx.type == FixType.UNINSTALL) Red else Blue
                        )
                    ) { Text(fx.type.label, fontSize = 13.sp) }
                }
                OutlinedButton(onClick = onIgnore) { Text("🙈 تجاهل (موثوق)", fontSize = 13.sp) }
            }
        }
    }
}

private fun shareReport(ctx: Context, r: ScanResult) {
    val i = Intent(Intent.ACTION_SEND).apply {
        type = "text/plain"
        putExtra(Intent.EXTRA_TEXT, r.toReport())
    }
    ctx.startActivity(Intent.createChooser(i, "شارك التقرير"))
}
EOF_KT

echo "Project generated OK"
