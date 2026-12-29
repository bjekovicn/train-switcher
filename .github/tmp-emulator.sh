P=com.nb.trainswitcher
adb logcat -G 16M; adb logcat -c
adb install -r build/app/outputs/flutter-apk/app-release.apk
adb shell am start -W -n $P/.MainActivity
for i in $(seq 1 60); do sleep 5; adb logcat -d | grep -q 'BENCH done' && break; done
adb logcat -d | grep -iE 'BENCH|impeller|FATAL|E/flutter|E flutter' | cut -c1-300
