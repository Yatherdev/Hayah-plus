# Flutter embedding and plugins
-keep class io.flutter.** { *; }
-dontwarn io.flutter.**

# Kotlin stdlib and coroutines
-keep class kotlin.** { *; }
-keep class kotlinx.** { *; }
-dontwarn kotlin.**
-dontwarn kotlinx.**

# AndroidX lifecycle (common with plugins)
-keep class androidx.lifecycle.** { *; }
-dontwarn androidx.lifecycle.**

# URL Launcher plugin
-keep class io.flutter.plugins.urllauncher.** { *; }

# App Links plugin variants
-keep class com.llfbandit.app_links.** { *; }
-keep class com.lanars.app_links.** { *; }
-keep class io.flutter.plugins.applinks.** { *; }
-dontwarn com.llfbandit.app_links.**
-dontwarn com.lanars.app_links.**
-dontwarn io.flutter.plugins.applinks.**

# Lottie (defensive)
-keep class com.airbnb.lottie.** { *; }
-dontwarn com.airbnb.lottie.**

# Keep annotations and reflection metadata
-keepattributes Signature, InnerClasses, EnclosingMethod, *Annotation*
# =========================================================================
# Custom ProGuard/R8 Rules for Flutter Applications
# File: android/app/proguard-rules.pro
# =========================================================================

# 1. FLUTTER CORE RULES (Very important)
# Keep all Flutter related classes from being obfuscated or removed.
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.plugins.**

# Keep Flutter entry points (Dart reflection issues)
-keep class * extends io.flutter.embedding.android.FlutterActivity
-keep class * extends io.flutter.embedding.android.FlutterFragment

# 2. GOOGLE PLAY CORE / R8 ERROR FIX (Addressing your latest error)
# These rules protect the classes related to Deferred Components (SplitCompat)
# and the Google Play Core Tasks API, which R8 was incorrectly removing.
-keep class com.google.android.play.core.** { *; }
-keep interface com.google.android.play.core.** { *; }
-dontwarn com.google.android.play.core.**

-keep class com.google.android.play.core.tasks.** { *; }
-keep interface com.google.android.play.core.tasks.** { *; }

# 3. LOTTIE ANIMATION (Common issue for missing assets/widgets)
# Lottie uses reflection to read animation models, which is often broken by R8.
-keep class com.airbnb.lottie.** { *; }
-keep interface com.airbnb.lottie.** { *; }
-dontwarn com.airbnb.lottie.**

# 4. IMAGE PICKER & FIREBASE (If used, common for I/O and reflection)
# If you are using libraries that interact heavily with the system (like image_picker)
# or Firebase, these rules can help prevent crashes.
-keep class * extends java.lang.Enum
-keepnames class com.google.firebase.** { *; }

# Glide (Image Loading - used by many image/Lottie libraries indirectly)
-keep class * implements com.bumptech.glide.module.GlideModule
-keep class * extends com.bumptech.glide.module.AppGlideModule
-keep public enum com.bumptech.glide.load.ImageHeaderParser$** {
  **[] $VALUES;
  public *;
}

# 5. SUPABASE (If used)
# Sometimes API libraries need protection for models/reflection
# -keepnames class your.app.package.name.models.** { *; }
# (You can ignore this section if not using Supabase or other complex API libraries)

# 6. GENERAL OPTIMIZATION (Prevent breaking custom code)
# Keep any methods annotated with @Keep (if you use it in your Java/Kotlin code)
-keep class * { @Keep <methods>; }