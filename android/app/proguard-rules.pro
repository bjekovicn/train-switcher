# Room finds each database's generated <Name>_Impl class by reflection. Nothing creates it directly, so R8 full
# mode made androidx.work.impl.WorkDatabase_Impl (WorkManager, pulled in by the ads and Firebase libraries)
# abstract and the release app crashed on start: "Failed to create an instance of androidx.work.impl.WorkDatabase".
-keep class * extends androidx.room.RoomDatabase { <init>(); }
