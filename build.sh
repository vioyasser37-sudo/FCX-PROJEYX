#!/bin/bash
set -euo pipefail
ROOT="$HOME/workspace/block-blast-apk"
export JAVA_HOME="$ROOT/tools/jdk"
export PATH="$JAVA_HOME/bin:$PATH"
BT="$ROOT/tools/sdk/build-tools/34.0.0"
ANDROID_JAR="$ROOT/tools/sdk/platforms/android-34/android.jar"
PROJ="$ROOT/android-project"
OUT="$ROOT/build"
rm -rf "$OUT"; mkdir -p "$OUT"/{compiled,classes,dex}
cp "$ROOT/game/index.html" "$PROJ/assets/index.html"

echo "== aapt2 compile =="
"$BT/aapt2" compile --dir "$PROJ/res" -o "$OUT/compiled/res.zip"
echo "== aapt2 link =="
"$BT/aapt2" link -o "$OUT/unsigned.apk" -I "$ANDROID_JAR" \
  --manifest "$PROJ/AndroidManifest.xml" -A "$PROJ/assets" \
  --min-sdk-version 24 --target-sdk-version 34 --version-code 1 --version-name 1.0 \
  "$OUT/compiled/res.zip"
echo "== javac =="
javac -source 8 -target 8 -bootclasspath "$ANDROID_JAR" -d "$OUT/classes" \
  "$PROJ/src/com/raizen/blockblast/MainActivity.java" 2>&1 | grep -v "bootstrap class path" || true
echo "== d8 =="
"$BT/d8" --lib "$ANDROID_JAR" --min-api 24 --output "$OUT/dex" $(find "$OUT/classes" -name '*.class')
echo "== package dex =="
cd "$OUT/dex" && zip -q "$OUT/unsigned.apk" classes.dex
echo "== zipalign =="
"$BT/zipalign" -f -p 4 "$OUT/unsigned.apk" "$OUT/aligned.apk"
echo "== keystore =="
if [ ! -f "$ROOT/debug.keystore" ]; then
  keytool -genkeypair -v -keystore "$ROOT/debug.keystore" -alias androiddebugkey \
    -keyalg RSA -keysize 2048 -validity 10000 -storepass android -keypass android \
    -dname "CN=Block Blast,O=Raizen,C=ID" >/dev/null 2>&1
fi
echo "== apksigner sign =="
"$BT/apksigner" sign --ks "$ROOT/debug.keystore" --ks-pass pass:android \
  --key-pass pass:android --out "$OUT/block-blast.apk" "$OUT/aligned.apk"
mkdir -p "$HOME/workspace/your_files/block-blast"
cp "$OUT/block-blast.apk" "$HOME/workspace/your_files/block-blast/block-blast.apk"
echo "BUILD_OK"
ls -lh "$HOME/workspace/your_files/block-blast/block-blast.apk"
