## Flutter / plugins
-keep class io.flutter.** { *; }
-dontwarn io.flutter.embedding.**

## flutter_local_notifications (uses Gson reflection for persisted notifications)
-keep class com.dexterous.** { *; }
-keep class com.google.gson.** { *; }
-keep class * extends com.google.gson.TypeAdapter
-keep class * implements com.google.gson.TypeAdapterFactory
-keep class * implements com.google.gson.JsonSerializer
-keep class * implements com.google.gson.JsonDeserializer
-keepattributes Signature
-keepattributes *Annotation*

## workmanager
-keep class dev.fluttercommunity.workmanager.** { *; }

## Play core deferred components (not used)
-dontwarn com.google.android.play.core.**

## Gson generic type tokens (flutter_local_notifications persists scheduled
## notifications as JSON and reloads them after reboot via TypeToken)
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken
-keep class com.google.gson.stream.** { *; }
-keepclassmembers,allowobfuscation class * {
  @com.google.gson.annotations.SerializedName <fields>;
}

## audio_service / just_audio_background (media session + foreground service)
-keep class com.ryanheise.** { *; }
-keep class androidx.media.** { *; }
-keep class android.support.v4.media.** { *; }

## just_audio / ExoPlayer (media3)
-keep class com.ryanheise.just_audio.** { *; }
-dontwarn androidx.media3.**

## workmanager: the worker is instantiated by class name from WorkManager's DB
-keep class dev.fluttercommunity.workmanager.** { *; }
-keep class * extends androidx.work.ListenableWorker { *; }

## Our own activity/channel (manifest-referenced; explicit for safety)
-keep class com.ramykhashan.rafiqalmuslim.MainActivity { *; }

## JNI-based plugins (package:jni). Dart looks these classes and methods up
## by name at runtime, so R8 must not rename or strip them; without this the
## release build hangs on the splash screen with
## NoSuchMethodError: SharedPreferencesApiRegistrar.getAll.
-keep class io.flutter.plugins.sharedpreferences.** { *; }
-keep class io.flutter.plugins.pathprovider.** { *; }
-keep class com.github.dart_lang.jni.** { *; }
-keep class com.github.dart_lang.jni_flutter.** { *; }
# Suspend functions called through JNI: package:jni resolves the Kotlin
# coroutine machinery (Continuation, CoroutineSingletons, Result...) by name.
-keep class kotlin.coroutines.** { *; }
-keep class kotlin.Result { *; }
-keep class kotlin.Result$* { *; }
-keep class kotlinx.coroutines.** { *; }
-dontwarn kotlinx.coroutines.**
