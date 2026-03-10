# SLF4J rules
-dontwarn org.slf4j.**
-keep class org.slf4j.impl.StaticLoggerBinder { *; }
-keep class org.slf4j.** { *; }

# Agora RTC rules
-keep class io.agora.** { *; }
-dontwarn io.agora.**
-dontwarn javax.naming.**
-dontwarn javax.net.ssl.**

# For general Flutter/Android release builds
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn com.google.android.gms.**
-dontwarn com.google.firebase.**

# Force ignore remaining warnings if they block the build
-ignorewarnings
