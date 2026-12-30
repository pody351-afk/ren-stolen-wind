set -eo pipefail
X=$(ls -d /Applications/Xcode_26*.app /Applications/Xcode_27*.app 2>/dev/null | grep -vi beta | sort -V | tail -1 || true); ls -d /Applications/Xcode*.app; if [ -n "$X" ]; then sudo xcode-select -s "$X"; fi
xcodebuild -version
xcodebuild -project ios/App/App.xcodeproj -scheme App -configuration Release -sdk iphoneos -destination 'generic/platform=iOS' -archivePath dd/ren.xcarchive \
  DEVELOPMENT_TEAM="$TEAM" CURRENT_PROJECT_VERSION="$BUILD" CODE_SIGN_IDENTITY="-" CODE_SIGN_STYLE=Manual AD_HOC_CODE_SIGNING_ALLOWED=YES archive > /tmp/x.txt 2>&1 || { grep -E "error|BUILD|ARCHIVE" /tmp/x.txt | tail -30; exit 1; }
tail -2 /tmp/x.txt
ls -la dd/ren.xcarchive/Products/Applications; codesign -d --entitlements - dd/ren.xcarchive/Products/Applications/App.app 2>&1 | tail -5; du -sh dd/ren.xcarchive
[ -n "$ASC_KEY" ] && [ -n "$ASC_KEY_ID" ] && [ -n "$ASC_ISSUER" ] || { echo "::warning::Archive is fine. Add the ASC_KEY, ASC_KEY_ID and ASC_ISSUER secrets first"; exit 0; }
umask 077; K="$RUNNER_TEMP/k.p8"; python3 -c 'import os,re,sys;b=re.sub(r"-----[A-Z ]+-----|\s","",os.environ["ASC_KEY"].replace("\\n",""));open(sys.argv[1],"w").write("-----BEGIN PRIVATE KEY-----\n"+"\n".join(b[i:i+64] for i in range(0,len(b),64))+"\n-----END PRIVATE KEY-----\n")' "$K"; unset ASC_KEY; openssl pkey -in "$K" -noout || { echo "::error::ASC_KEY is not a valid key"; exit 1; }
A=(-allowProvisioningUpdates -authenticationKeyPath "$K" -authenticationKeyID "$ASC_KEY_ID" -authenticationKeyIssuerID "$ASC_ISSUER")
cat > /tmp/o.plist <<P
<?xml version="1.0" encoding="UTF-8"?><!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict><key>method</key><string>app-store-connect</string><key>destination</key><string>upload</string><key>teamID</key><string>$TEAM</string><key>signingStyle</key><string>automatic</string><key>manageAppVersionAndBuildNumber</key><false/><key>uploadSymbols</key><true/></dict></plist>
P
xcodebuild -exportArchive -archivePath dd/ren.xcarchive -exportOptionsPlist /tmp/o.plist -exportPath dd/up "${A[@]}" 2>&1 | grep -vE "^\s*$" | tail -40
