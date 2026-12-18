# Flutter Wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Keep SQLite native loader (sqlite3_flutter_libs)
-keep class eu.simonbinder.sqlite3_flutter_libs.** { *; }

# Keep audioplayers plugin classes
-keep class xyz.luan.audioplayers.** { *; }

# Suppress warnings for optional Play Core split-install classes referenced by Flutter embedding
-dontwarn com.google.android.play.core.**
