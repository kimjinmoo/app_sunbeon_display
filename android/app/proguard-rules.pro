# Flutter Core & Plugin Rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn com.google.android.play.core.**

# App Native Components (MethodChannels)
-keep class com.grepiu.sunbeondisplay.MainActivity { *; }

# Flutter Reactive BLE & RxAndroidBle + Protobuf
-keep class com.signify.hue.flutterreactiveble.** { *; }
-keep class com.polidea.rxandroidble2.** { *; }
-keep class com.google.protobuf.** { *; }
-dontwarn com.signify.hue.flutterreactiveble.**
-dontwarn com.polidea.rxandroidble2.**
-dontwarn com.google.protobuf.**

# Permission Handler
-keep class com.baseflow.permissionhandler.** { *; }
-dontwarn com.baseflow.permissionhandler.**

# Firebase Core & Analytics
-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**

# JNI
-keep class com.github.dart_lang.jni.** { *; }
-dontwarn com.github.dart_lang.jni.**
