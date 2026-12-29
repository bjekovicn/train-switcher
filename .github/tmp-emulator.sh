P=com.nb.trainswitcher
adb logcat -G 16M; adb logcat -c
timeout 90 adb install -r build/app/outputs/flutter-apk/app-release.apk
timeout 240 adb logcat -v brief | grep --line-buffered -iE 'BENCH|impeller|FATAL|flutter *\(' > bench.txt &
timeout 60 adb shell am start -W -n $P/.MainActivity
for i in $(seq 1 44); do sleep 5; grep -q 'BENCH done' bench.txt && break; done
cut -c1-300 bench.txt; true
