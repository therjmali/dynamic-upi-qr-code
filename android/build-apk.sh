#!/usr/bin/env bash
# Builds a release of the Dynamic UPI QR Code Android app, signs it, and writes downloads/latest.json
# (the file installed apps read to offer "Update available").
# Supports both standard Linux SDK (android-23.jar + dx) and Termux (android_stubs_v11.jar + d8 + aapt2).
# Usage: VNAME=6.0 VCODE=60 KS=path/to/keystore KSPASS=password ./build-apk.sh
set -euo pipefail
cd "$(dirname "$0")"
VNAME="${VNAME:-6.0}"; VCODE="${VCODE:-60}"
NOTES="${NOTES:-Bottom pill navigation for UPI, Credit Card & Library|Full QR Library with direct share, JPG/SVG download, quick preview & edit|JSON backup/restore, tags, pinning & Android system bar theming}"
SITE=".."; OUT="build"
JAR="${ANDROID_JAR:-/usr/share/java/com.android.android-23.jar}"
DX="${DX_JAR:-/usr/share/java/com.android.dx.jar}"
BASE="https://therjmali.github.io/dynamic-upi-qr-code/downloads"

rm -rf "$OUT"; mkdir -p "$OUT/classes" "$OUT/assets/www/fonts"
for f in index.html qrcode.js jsqr.js logos.js banks.js favicon.svg icon-180.png icon-192.png icon-512.png icon-maskable-512.png manifest.webmanifest NOTICE.txt; do
  cp "$SITE/$f" "$OUT/assets/www/"
done
cp "$SITE"/fonts/*.woff2 "$OUT/assets/www/fonts/"

if [ -f "$JAR" ] && [ -f "$DX" ]; then
  javac -nowarn -source 8 -target 8 -bootclasspath "$JAR" -d "$OUT/classes" $(find src -name '*.java')
  java -cp "$DX" com.android.dx.command.Main --dex --output="$OUT/classes.dex" "$OUT/classes"
  aapt package -f -M AndroidManifest.xml -S res -A "$OUT/assets" -I "$JAR" -F "$OUT/app-unsigned.apk" \
    --min-sdk-version 29 --target-sdk-version 34 --version-code "$VCODE" --version-name "$VNAME"
else
  STUBS="${ANDROID_STUBS:-${TMPDIR:-/data/user/0/ai.antigem/files/usr/tmp}/android_stubs_v11.jar}"
  FWRES="${FRAMEWORK_RES:-/system/framework/framework-res.apk}"
  mkdir -p "$OUT/stub/android/provider" "$OUT/compiled_res" "$OUT/gen" "$OUT/dex"
  cat > "$OUT/stub/android/provider/MediaStore.java" <<'JAVA'
package android.provider;
import android.net.Uri;
public final class MediaStore {
    public static final class Images {
        public static final class Media {
            public static final Uri EXTERNAL_CONTENT_URI = Uri.parse("content://media/external/images/media");
        }
    }
}
JAVA
  aapt2 compile -o "$OUT/compiled_res" $(find res -type f)
  aapt2 link -I "$FWRES" --manifest AndroidManifest.xml \
    --min-sdk-version 29 --target-sdk-version 34 \
    --version-code "$VCODE" --version-name "$VNAME" \
    --java "$OUT/gen" -A "$OUT/assets" -o "$OUT/app-unsigned.apk" "$OUT"/compiled_res/*.flat
  javac -nowarn --release 11 -cp "$STUBS" -d "$OUT/classes" \
    "$OUT/stub/android/provider/MediaStore.java" $(find src "$OUT/gen" -name '*.java')
  JHOME="${JAVA_HOME:-$(dirname "$(dirname "$(readlink -f "$(command -v javac)")")")}"
  d8 --min-api 29 --lib "$JHOME" --lib "$STUBS" --output "$OUT/dex" $(find "$OUT/classes/in" -name '*.class')
  cp "$OUT/dex/classes.dex" "$OUT/classes.dex"
fi

( cd "$OUT" && aapt add app-unsigned.apk classes.dex >/dev/null )
zipalign -p -f 4 "$OUT/app-unsigned.apk" "$OUT/app-aligned.apk"
APK="$OUT/Dynamic-UPI-QR-Code-v$VNAME.apk"
SIGN_ARGS=(sign --min-sdk-version 24 --v1-signing-enabled false --v2-signing-enabled true --v3-signing-enabled true --ks "$KS" --ks-pass "pass:$KSPASS" --out "$APK")
if [ -n "${KSALIAS:-}" ]; then SIGN_ARGS+=(--ks-key-alias "$KSALIAS"); fi
if [ -n "${KEYPASS:-}" ]; then SIGN_ARGS+=(--key-pass "pass:$KEYPASS"); fi
apksigner "${SIGN_ARGS[@]}" "$OUT/app-aligned.apk"
apksigner verify -v "$APK"

mkdir -p "$SITE/downloads"
cp "$APK" "$SITE/downloads/Dynamic-UPI-QR-Code-v$VNAME.apk"
cp "$APK" "$SITE/downloads/Dynamic-UPI-QR-Code-latest.apk"
python3 - "$APK" "$VNAME" "$VCODE" "$BASE" "$NOTES" "$SITE/downloads/latest.json" <<'PY'
import sys,json,hashlib,os,datetime
apk,vn,vc,base,notes,out=sys.argv[1:7]
d=open(apk,"rb").read()
json.dump({"versionName":vn,"versionCode":int(vc),"url":"%s/Dynamic-UPI-QR-Code-v%s.apk"%(base,vn),"sha256":hashlib.sha256(d).hexdigest(),"size":len(d),"minAndroid":10,"notes":[n for n in notes.split("|") if n],"published":datetime.date.today().isoformat()},open(out,"w"),indent=2)
print("latest.json written for v"+vn)
PY
echo "Built: $APK"
