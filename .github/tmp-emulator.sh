P=com.nb.trainswitcher
timeout 90 adb install -r build/app/outputs/flutter-apk/app-release.apk
for run in 1 2 3; do
  timeout 20 adb shell pm clear $P; timeout 20 adb logcat -G 16M; timeout 20 adb logcat -c
  timeout 45 adb logcat -v time > log$run.txt &
  L=$!
  timeout 40 adb shell am start -W -n $P/.MainActivity
  for i in $(seq 1 12); do grep -q 'push . /ride' log$run.txt && break; timeout 10 adb shell input tap 540 790; sleep 1; done
  wait $L
  echo "===== RUN $run"
  grep -E 'CRUMB|STALL|FATAL|ANR in' log$run.txt | cut -c1-1500
done; true
