mkdir -p out; P=com.nb.trainswitcher; F=/data/data/$P/shared_prefs/FlutterSharedPreferences.xml
shot() { adb exec-out screencap -p > out/$1.png; }
mark() { adb shell log -t MARK "$1"; }
adb root; sleep 5; adb wait-for-device; adb logcat -G 16M; adb logcat -c
adb install -r build/app/outputs/flutter-apk/app-release.apk
mark "cold start, classic locomotive"
adb shell am start -W -n $P/.MainActivity; sleep 25; shot 1-first
mark "tap play: first ride"
adb shell input tap 540 790; sleep 15; shot 2-first-ride
adb shell am force-stop $P; adb shell cat $F > out/prefs.xml
DAY=$(( $(date +%s) / 86400 )); STARS=$(python3 -c "import json;print(json.dumps(['%d:3'%i for i in range(1,35)]).replace('\"','&quot;'))")
L='VGhpcyBpcyB0aGUgcHJlZml4IGZvciBhIGxpc3Qu!'
cat > p.xml <<X
<?xml version='1.0' encoding='utf-8' standalone='yes' ?>
<map>
<boolean name="flutter.tutorialDone" value="true" />
<string name="flutter.language">en</string>
<string name="flutter.garage.selected">usa</string>
<string name="flutter.garage.owned">$L[&quot;classic&quot;,&quot;usa&quot;]</string>
<string name="flutter.junction.stars">$L$STARS</string>
<long name="flutter.daily.lastClaim" value="$DAY" />
<long name="flutter.daily.lastDay" value="4" />
</map>
X
adb push p.xml /data/local/tmp/p.xml; adb shell "cat /data/local/tmp/p.xml > $F"
adb shell svc wifi disable; adb shell svc data disable
mark "start with the talking locomotive"
adb shell am start -W -n $P/.MainActivity; sleep 15; shot 3-home
mark "tap play: ride with announcement"
adb shell input tap 540 790; sleep 4; shot 4-ride; sleep 14; shot 5-ride
adb shell am force-stop $P; mark "garage"
adb shell am start -W -n $P/.MainActivity; sleep 12; adb shell input tap 108 150; sleep 15; shot 6-garage
adb shell input keyevent 4; sleep 3; mark "junction"
adb shell input tap 540 1060; sleep 6; shot 7-levels; adb shell input tap 540 1700; sleep 6; shot 8-junction; sleep 12; shot 9-junction
adb shell input keyevent 3; sleep 3; adb shell am start -W -n $P/.MainActivity; sleep 5; shot 10-resumed
adb logcat -d > out/log.txt; adb shell pidof $P > out/pid.txt; ls /data/anr 2>/dev/null; true
