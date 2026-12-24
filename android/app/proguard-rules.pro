# Flutter wrapper & plugins
-dontoptimize
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**
-ignorewarnings

# Firebase & Google Services
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.firebase.**

# Hive
-keep class com.hive.** { *; }

# OneSignal
-keep class com.onesignal.** { *; }
-dontwarn com.onesignal.**

# WebView
-keep class android.webkit.** { *; }

# AndroidX Room, WorkManager & Startup (R8 full mode strips generated *_Impl constructors)
-keep class * extends androidx.room.RoomDatabase {
  *;
}
-keep class androidx.work.impl.WorkDatabase_Impl {
  *;
}
-keep class * extends androidx.room.migration.AutoMigrationSpec {
  <init>(...);
}
-keep class * implements androidx.startup.Initializer {
  <init>(...);
}
-keep class * extends androidx.work.InputMerger {
  public <init>();
}
-keep class * extends androidx.work.ListenableWorker {
  public <init>(android.content.Context, androidx.work.WorkerParameters);
}


