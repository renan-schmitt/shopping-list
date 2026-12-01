# O WorkManager (trazido pelo AdMob) cria o banco do Room por reflexão (WorkDatabase_Impl).
# Sem estas regras o R8 remove a classe e o app fecha ao abrir.
-keep class androidx.work.** { *; }
-keep class * extends androidx.room.RoomDatabase { *; }
-keep class androidx.room.** { *; }
-dontwarn androidx.room.**
