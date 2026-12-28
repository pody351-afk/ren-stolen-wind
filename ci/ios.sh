set -o pipefail
mkdir -p out; xcodebuild -version > out/xcode.txt
xcodebuild -project ios/App/App.xcodeproj -scheme App -configuration Release -sdk iphonesimulator -derivedDataPath dd CODE_SIGNING_ALLOWED=NO build > /tmp/x.txt 2>&1; r=$?
grep -E "error:|BUILD|warning: .*deprecat" /tmp/x.txt | tail -30 | tee out/build.txt; [ $r = 0 ] || { tail -60 /tmp/x.txt > out/fail.txt; exit 1; }
A=$(find dd/Build/Products -name "App.app" -maxdepth 3 | head -1); du -sh "$A" >> out/build.txt; ls "$A" | head -40 >> out/build.txt
n=0
xcrun simctl list devices available | grep -E "iPhone .*Pro Max|iPad Pro 13" | sed 's/^ *//' > out/dev.txt
for k in "Pro Max" "iPad Pro 13"; do
 U=$(xcrun simctl list devices available | grep "$k" | tail -1 | grep -oE "[0-9A-F-]{36}"); [ -n "$U" ] || continue; n=$((n+1))
 xcrun simctl boot $U; xcrun simctl bootstatus $U -b >/dev/null; xcrun simctl install $U "$A"
 xcrun simctl launch $U com.renstolenwind.game | tee -a out/run.txt; sleep 20; xcrun simctl io $U screenshot out/i_${n}_1.png; sleep 25; xcrun simctl io $U screenshot out/i_${n}_2.png
 xcrun simctl spawn $U launchctl list | grep -c renstolenwind >> out/run.txt
 xcrun simctl spawn $U log show --last 3m --predicate 'process == "App"' 2>/dev/null | grep -iE "error|fault|exception" | tail -20 > out/ilog_$n.txt
 xcrun simctl shutdown $U
done
true
