# Flutter wrapper & engine
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Keep native SQLite / plugin classes
-keep class com.tekartik.sqflite.** { *; }
-keep class dev.fluttercommunity.plus.connectivity.** { *; }

# Optional Play Core deferred components referenced by Flutter embedding
-dontwarn com.google.android.play.core.**
