P=com.nb.trainswitcher
timeout 90 adb install -r build/app/outputs/flutter-apk/app-release.apk
# name, network on (1/0), busy loops
one() {
  timeout 20 adb shell am force-stop $P; timeout 20 adb shell pm clear $P
  if [ "$2" = 1 ]; then timeout 10 adb shell svc wifi enable; timeout 10 adb shell svc data enable; sleep 6
  else timeout 10 adb shell svc wifi disable; timeout 10 adb shell svc data disable; sleep 2; fi
  timeout 20 adb logcat -c
  timeout 50 adb logcat -v time > log$1.txt &
  L=$!
  for i in $(seq 1 $3); do timeout 48 adb shell "timeout 44 sh -c 'while :; do :; done'" & done
  timeout 40 adb shell am start -W -n $P/.MainActivity
  for i in $(seq 1 15); do grep -q 'push . /ride' log$1.txt && break; timeout 10 adb shell input tap 540 790; sleep 1; done
  sleep 17; timeout 10 adb shell input keyevent 4; sleep 2; timeout 10 adb shell input tap 780 760; sleep 1; timeout 10 adb shell input keyevent 4
  wait $L
  echo "===== RUN $1 network=$2 busy=$3"
  grep -E 'flutter .*CRUMB|I/STALL|FATAL|ANR in' log$1.txt | cut -c1-2600
}
one A 1 0
one B 0 0
one C 1 3
true
