-dontwarn javax.annotation.**
-dontwarn sun.misc.Unsafe

# Play Core (deferred components - not used but referenced by Flutter)
-dontwarn com.google.android.play.core.splitcompat.**
-dontwarn com.google.android.play.core.splitinstall.**
-dontwarn com.google.android.play.core.tasks.**

# Flutter
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }
-keep class io.flutter.embedding.**  { *; }
-keep class io.flutter.embedding.engine.** { *; }
-keep class io.flutter.embedding.engine.plugins.** { *; }
-keep class io.flutter.embedding.engine.FlutterEngine { *; }
-keep class io.flutter.embedding.engine.FlutterEngineCache { *; }
-keep class io.flutter.embedding.engine.FlutterJNI { *; }
-keep class io.flutter.plugin.platform.PlatformView { *; }
-keep class io.flutter.plugin.platform.PlatformViewFactory { *; }
-keep class io.flutter.plugin.platform.PlatformViewWrapper { *; }
-keep class io.flutter.plugin.platform.SurfaceTextureWrapper { *; }
-keep class io.flutter.view.FlutterView { *; }
-keep class io.flutter.view.FlutterNativeView { *; }
-keep class io.flutter.view.FlutterView$EngineLifecycleListener { *; }
-keep class io.flutter.view.PlatformMessageHandler { *; }
-keep class io.flutter.view.AccessibilityBridge { *; }
-keep class io.flutter.view.AccessibilityBridge$* { *; }

# Supabase / Kotlin Serialization
-keep class io.github.jan-tennert.supabase.** { *; }
-keep class com.github.kotlincurl.** { *; }
-keepclassmembers class kotlinx.serialization.json.** { *** Companion; }
-keepclasseswithmembers class kotlinx.serialization.json.** { kotlinx.serialization.KSerializer serializer(...); }
-keep,includedescriptorclasses class com.example.fitness_center_mobile.**$$serializer { *; }
-keepclassmembers class com.example.fitness_center_mobile.** { *** Companion; }
-keepclasseswithmembers class com.example.fitness_center_mobile.** { kotlinx.serialization.KSerializer serializer(...); }
-keep class kotlinx.serialization.** { *; }

# Supabase Realtime / Postgrest / Auth
-keep class io.github.jan.supabase.** { *; }
-keep class io.github.jan.supabase.gotrue.** { *; }
-keep class io.github.jan.supabase.postgrest.** { *; }
-keep class io.github.jan.supabase.realtime.** { *; }
-keep class io.github.jan.supabase.storage.** { *; }
-keep class io.github.jan.supabase.functions.** { *; }

# Keep data classes for serialization
-keep class com.example.fitness_center_mobile.** { *; }

# OkHttp
-dontwarn okhttp3.**
-dontwarn okio.**
-keep class okhttp3.** { *; }
-keep class okio.** { *; }

# geolocator
-keep class com.baseflow.geolocator.** { *; }

# mobile_scanner
-keep class com.google.mlkit.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_barcode.** { *; }

# shared_preferences
-keep class io.flutter.plugins.sharedpreferences.** { *; }

# connectivity_plus
-keep class io.flutter.plugins.connectivity.** { *; }

# url_launcher
-keep class io.flutter.plugins.urllauncher.** { *; }

# permission_handler
-keep class com.baseflow.permissionhandler.** { *; }

# sqflite
-keep class com.tekartik.sqflite.** { *; }

# app_links
-keep class com.baseflow.app_links.** { *; }

# Keep enums
-keepclassmembers enum * {
    public static **[] values();
    public static ** valueOf(java.lang.String);
}

# Keep Parcelable
-keepclassmembers class * implements android.os.Parcelable {
    public static final ** CREATOR;
}

# Keep R class
-keepclassmembers class **.R$* {
    public static <fields>;
}

# Remove logging in release
-assumenosideeffects class android.util.Log {
    public static int v(...);
    public static int d(...);
    public static int i(...);
    public static int w(...);
}
