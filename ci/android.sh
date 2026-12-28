P=com.renstolenwind.game
a(){ timeout 40 adb "$@"; }
s(){ timeout 40 adb exec-out screencap -p > out/a_$1.png; }
(adb logcat -v time > /tmp/l.txt 2>/dev/null &)
(for i in $(seq 1 130); do echo "$(date +%T) $(timeout 8 adb shell 'cat /proc/loadavg; free -m | sed -n 2p' 2>&1 | tr '\n' ' ')"; sleep 5; done > out/load.txt &)
a shell settings put secure immersive_mode_confirmations confirmed
a shell settings put global hide_error_dialogs 1
timeout 120 adb install -r out/ren-test.apk
for p in com.google.android.apps.messaging com.google.android.googlequicksearchbox com.google.android.youtube com.google.android.apps.photos com.google.android.gm com.google.android.apps.maps com.android.vending com.google.android.apps.wellbeing; do a shell pm disable-user --user 0 $p >/dev/null 2>&1; done
for i in $(seq 1 50); do L=$(timeout 10 adb shell cat /proc/loadavg | cut -d. -f1); echo "wait load $L"; [ -n "$L" ] && [ "$L" -lt 3 ] && break; sleep 6; done
a shell am start -W -n $P/.MainActivity | tee out/start.txt
sleep 14; s 1
a shell input tap 1200 300; sleep 4; a shell input tap 1200 300; sleep 5
a shell input tap 1500 595; sleep 7; a shell input keyevent 4; sleep 3
a shell input tap 470 350; sleep 4; a shell input tap 470 900; sleep 14; s 2
for k in 1 2 3 4 5 6 7 8 9 10; do
 a shell input swipe 345 870 480 870 4000; a shell input tap 2020 950; a shell input tap 2240 915; a shell input tap 2240 915
 [ $((k%5)) = 0 ] && s p$k
done
a shell input keyevent 4; sleep 2; s 9
a shell input keyevent 3; sleep 4; a shell am start -W -n $P/.MainActivity >> out/start.txt; sleep 4; s 10
a shell dumpsys meminfo $P | grep -E "TOTAL|Graphics" > out/mem.txt
a shell pidof $P > out/pid.txt || echo dead > out/pid.txt
grep -E "FATAL|AndroidRuntime|ANR in|chromium|Capacitor|lowmemory|died|crash" /tmp/l.txt | tail -120 > out/log.txt; tail -40 /tmp/l.txt > out/tail.txt
pkill -f "seq 1 130" ; pkill adb; true
