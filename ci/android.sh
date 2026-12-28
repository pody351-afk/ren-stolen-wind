P=com.renstolenwind.game
adb shell settings put secure immersive_mode_confirmations confirmed
adb shell settings put global hide_error_dialogs 1
adb install -r out/ren-test.apk
sleep 25
adb logcat -c
s(){ adb exec-out screencap -p > out/a_$1.png; }
adb shell am start -W -n $P/.MainActivity | tee out/start.txt
sleep 14; s 1
adb shell input tap 1200 300; sleep 4; adb shell input tap 1200 300; sleep 5; s 2
adb shell input tap 1500 595; sleep 7; s 3
adb shell input tap 2150 90; sleep 5; s 4
adb shell input keyevent 4; sleep 3; adb shell input tap 470 350; sleep 4; s 5
adb shell input tap 470 900; sleep 16; s 6
adb shell input swipe 345 870 480 870 2500; s 7
adb shell input tap 2240 915; s 8
adb shell input keyevent 4; sleep 2; s 9
adb shell input keyevent 3; sleep 4; adb shell am start -W -n $P/.MainActivity >> out/start.txt; sleep 4; s 10
adb shell dumpsys meminfo $P | grep -E "TOTAL|Graphics" > out/mem.txt
adb shell pidof $P > out/pid.txt || echo dead > out/pid.txt
adb logcat -d > /tmp/l.txt; grep -E "FATAL|AndroidRuntime|ANR in|chromium|Capacitor" /tmp/l.txt | tail -80 > out/log.txt
true
