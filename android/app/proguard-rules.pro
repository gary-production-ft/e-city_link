# Nashik Transit ProGuard / R8 Rules
# Preserve Flutter & Google Fonts / Play Core classes as needed
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn com.google.errorprone.annotations.**

-dontwarn com.google.android.play.core.**
