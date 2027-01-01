#!/usr/bin/env python3
"""يعدّل مشروع أندرويد المُولَّد بواسطة `flutter create` ليناسب التطبيق:
- صلاحيات الإنترنت والميكروفون
- معرّف تطبيق AdMob (من المتغير ADMOB_APP_ID، الافتراضي معرّف الاختبار)
- اسم التطبيق على الهاتف
- الحد الأدنى لإصدار أندرويد 24
- queries لخدمة التعرف على الكلام (أندرويد 11+)
- أيقونة التطبيق من android_res/
"""
import os
import re
import sys

APP_NAME = os.environ.get("APP_NAME", "لمعة")
ADMOB_APP_ID = os.environ.get(
    "ADMOB_APP_ID", "ca-app-pub-3940256099942544~3347511713"
).strip()

manifest_path = "android/app/src/main/AndroidManifest.xml"
if not os.path.exists(manifest_path):
    sys.exit("لم يتم العثور على AndroidManifest.xml - شغّل flutter create أولاً")

with open(manifest_path, encoding="utf-8") as f:
    m = f.read()

permissions = """    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE"/>
    <uses-permission android:name="android.permission.RECORD_AUDIO"/>
    <uses-permission android:name="android.permission.BLUETOOTH"/>
    <uses-permission android:name="android.permission.BLUETOOTH_ADMIN"/>
    <uses-permission android:name="android.permission.BLUETOOTH_CONNECT"/>
"""

if "android.permission.RECORD_AUDIO" not in m:
    m = m.replace("<application", permissions + "    <application", 1)

# الإشعارات المحلية (التذكير اليومي)
if "android.permission.POST_NOTIFICATIONS" not in m:
    notif_perms = """    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
"""
    m = m.replace("<application", notif_perms + "    <application", 1)

if "ScheduledNotificationReceiver" not in m:
    receivers = """
        <receiver android:exported="false"
            android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver"/>
        <receiver android:exported="false"
            android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED"/>
                <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
            </intent-filter>
        </receiver>
"""
    m = m.replace("</application>", receivers + "    </application>", 1)

# اسم التطبيق
m = re.sub(r'android:label="[^"]*"', f'android:label="{APP_NAME}"', m, count=1)

# معرّف AdMob داخل <application>
if "com.google.android.gms.ads.APPLICATION_ID" not in m:
    meta = (
        '\n        <meta-data\n'
        '            android:name="com.google.android.gms.ads.APPLICATION_ID"\n'
        f'            android:value="{ADMOB_APP_ID}"/>'
    )
    m = re.sub(r"(<application[^>]*>)", lambda mo: mo.group(1) + meta, m, count=1)

# خدمة التعرف على الكلام (مطلوبة لأندرويد 11+)
if "android.speech.RecognitionService" not in m:
    queries = """
    <queries>
        <intent>
            <action android:name="android.speech.RecognitionService"/>
        </intent>
    </queries>
"""
    m = m.replace("</manifest>", queries + "</manifest>")

with open(manifest_path, "w", encoding="utf-8") as f:
    f.write(m)

# الحد الأدنى لـ minSdk
patched = False
for gradle in ("android/app/build.gradle.kts", "android/app/build.gradle"):
    if not os.path.exists(gradle):
        continue
    with open(gradle, encoding="utf-8") as f:
        g = f.read()
    new = re.sub(r"minSdk\s*=\s*flutter\.minSdkVersion", "minSdk = 24", g)
    new = re.sub(r"minSdkVersion\s+flutter\.minSdkVersion", "minSdkVersion 24", new)
    # Google Play يتطلب targetSdk 36
    new = re.sub(r"targetSdk\s*=\s*flutter\.targetSdkVersion", "targetSdk = 36", new)
    new = re.sub(r"targetSdkVersion\s+flutter\.targetSdkVersion", "targetSdkVersion 36", new)
    new = re.sub(r"compileSdk\s*=\s*flutter\.compileSdkVersion", "compileSdk = 36", new)
    new = re.sub(r"compileSdkVersion\s+flutter\.compileSdkVersion", "compileSdkVersion 36", new)
    if new != g:
        with open(gradle, "w", encoding="utf-8") as f:
            f.write(new)
        patched = True
    print(f"{gradle}: minSdk patched = {patched}")

# desugaring: تتطلبه مكتبة الإشعارات المحلية
gk = "android/app/build.gradle.kts"
if os.path.exists(gk):
    with open(gk, encoding="utf-8") as f:
        g = f.read()
    if "isCoreLibraryDesugaringEnabled" not in g:
        g = re.sub(r"(compileOptions\s*\{)",
                   r"\1\n        isCoreLibraryDesugaringEnabled = true", g, count=1)
        g += """
dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
"""
        with open(gk, "w", encoding="utf-8") as f:
            f.write(g)
        print("تم تفعيل core library desugaring")
    if "isCoreLibraryDesugaringEnabled = true" not in g:
        sys.exit("تعذّر تفعيل desugaring في build.gradle.kts - راجع القالب")

# أيقونة التطبيق (adaptive + legacy) من مجلد android_res في جذر المشروع
import shutil

if os.path.isdir("android_res"):
    shutil.copytree("android_res", "android/app/src/main/res", dirs_exist_ok=True)
    print("تم نسخ أيقونة التطبيق")

# توقيع نسخة النشر: يُفعَّل فقط إذا مُرِّر KEYSTORE_PATH (انظر release-aab.yml)
if os.environ.get("KEYSTORE_PATH"):
    done = False
    for gradle in ("android/app/build.gradle.kts",):
        if not os.path.exists(gradle):
            continue
        with open(gradle, encoding="utf-8") as f:
            g = f.read()
        block = """    signingConfigs {
        create("release") {
            storeFile = file(System.getenv("KEYSTORE_PATH"))
            storePassword = System.getenv("KEYSTORE_PASSWORD")
            keyAlias = System.getenv("KEY_ALIAS")
            keyPassword = System.getenv("KEY_PASSWORD")
        }
    }

"""
        if "signingConfigs {" not in g and "    buildTypes {" in g:
            g = g.replace("    buildTypes {", block + "    buildTypes {", 1)
        g = g.replace(
            'signingConfig = signingConfigs.getByName("debug")',
            'signingConfig = signingConfigs.getByName("release")',
        )
        with open(gradle, "w", encoding="utf-8") as f:
            f.write(g)
        done = 'getByName("release")' in g and 'create("release")' in g
    if not done:
        sys.exit("تعذّر إعداد التوقيع في build.gradle.kts - راجع القالب")
    print("تم إعداد توقيع نسخة النشر")

print("تم تعديل ملفات أندرويد بنجاح")

# السماح لـ AGP الأقدم بالبناء على compileSdk 36
props = "android/gradle.properties"
if os.path.exists(props):
    with open(props, encoding="utf-8") as f:
        t = f.read()
    if "suppressUnsupportedCompileSdk" not in t:
        with open(props, "a", encoding="utf-8") as f:
            f.write("\nandroid.suppressUnsupportedCompileSdk=36\n")
    print("gradle.properties: suppressUnsupportedCompileSdk set")
