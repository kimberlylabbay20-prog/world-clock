# Flutter specific
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class com.worldclock.** { *; }

# Keep notification plugin
-keep class com.dexterous.** { *; }

# Keep serialization models
-keep class com.worldclock.world_clock.models.** { *; }

# Keep HTTP client
-dontwarn okhttp3.**
-dontwarn okio.**

# Keep Flutter embedding
-keep class io.flutter.embedding.** { *; }

# Keep Flutter play store deferred loading
-keep class io.flutter.embedding.engine.deferredcomponents.** { *; }
-dontwarn com.google.android.play.core.**
-dontwarn io.flutter.embedding.engine.deferredcomponents.**
