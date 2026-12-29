P=com.nb.trainswitcher
timeout 90 adb install -r build/app/outputs/flutter-apk/app-release.apk
timeout 20 adb root; sleep 4; timeout 30 adb wait-for-device
# name, busy loops, seconds between the intro and Go
one() {
  timeout 20 adb shell am force-stop $P; timeout 20 adb shell pm clear $P; timeout 20 adb logcat -G 16M; timeout 20 adb logcat -c
  timeout 55 adb logcat -v time > log$1.txt &
  L=$!
  for i in $(seq 1 $2); do timeout 58 adb shell "timeout 52 nice -n -5 sh -c 'while :; do :; done'" & done
  timeout 40 adb shell am start -W -n $P/.MainActivity
  for i in $(seq 1 15); do grep -q 'push . /ride' log$1.txt && break; timeout 10 adb shell input tap 540 790; sleep 1; done
  sleep $3
  for i in 1 2 3 4 5 6; do
    grep -q 'tmp: GO' log$1.txt && break
    timeout 10 adb shell input swipe 540 1400 540 200 150; sleep 0.4
    for y in 1660 1720 1780 1840; do timeout 10 adb shell input tap 540 $y; done
  done
  sleep 10; timeout 10 adb shell input keyevent 4; sleep 1; timeout 10 adb shell input keyevent 4
  wait $L
  echo "===== RUN $1 busy=$2 wait=$3"
  grep -E 'flutter .*CRUMB|I/STALL|FATAL|ANR in' log$1.txt | cut -c1-1500
}
one A 0 0
one B 8 0
one C 8 12
true
