P=com.renstolenwind.game
adb install -r out/ren-test.apk
adb logcat -c
s(){ adb exec-out screencap -p > out/a_$1.png; }
adb shell am start -W -n $P/.MainActivity | tee out/start.txt
sleep 12; s 1
adb shell input tap 1200 500; sleep 6; s 2
adb shell input tap 1200 500; sleep 6; s 3
adb shell wm size > out/size.txt
adb shell input tap 1720 560; sleep 8; s 4
adb shell input keyevent 4; sleep 3; s 5
adb shell input keyevent 4; sleep 3; s 6
adb shell input keyevent 3; sleep 3; adb shell am start -W -n $P/.MainActivity >> out/start.txt; sleep 4; s 7
adb shell dumpsys meminfo $P | head -40 > out/mem.txt
adb shell pidof $P > out/pid.txt || echo dead > out/pid.txt
adb logcat -d > /tmp/l.txt; grep -E "FATAL|AndroidRuntime|chromium.*(ERROR|CONSOLE)|Capacitor" /tmp/l.txt | tail -80 > out/log.txt
true
