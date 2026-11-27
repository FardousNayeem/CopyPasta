#!/usr/bin/env bash
# Renders icon.svg into the icon files of every platform folder.
# Needs rsvg-convert and ImageMagick 7 (magick). Run from any directory.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
src="$here/icon.svg"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# Variants of the source, made by editing the background and the mark scale.
# full: square corners, for platforms that apply their own mask (iOS, web maskable).
sed 's/rx="228"/rx="0"/' "$src" > "$tmp/full.svg"
# maskable: full bleed with the mark inside the central 80 percent safe zone.
sed -e 's/rx="228"/rx="0"/' -e 's/scale(1)/scale(0.8)/' "$src" > "$tmp/maskable.svg"
# foreground: Android adaptive layer, mark only, inside the 66 of 108 dp safe zone.
sed -e '/id="background"/d' -e 's/scale(1)/scale(0.7)/' "$src" > "$tmp/foreground.svg"
# background: Android adaptive layer, gradient only.
sed -e 's/rx="228"/rx="0"/' -e '/id="mark"/,/^  <\/g>/d' "$src" > "$tmp/background.svg"

png() { rsvg-convert -w "$2" -h "$2" "$1" -o "$3"; }

# Android legacy and adaptive launcher icons.
res="$root/android/app/src/main/res"
for pair in mdpi:48 hdpi:72 xhdpi:96 xxhdpi:144 xxxhdpi:192; do
  d="${pair%%:*}" s="${pair##*:}"
  a=$((s * 9 / 4)) # adaptive layers are 108 dp against a 48 dp legacy icon
  png "$src" "$s" "$res/mipmap-$d/ic_launcher.png"
  png "$tmp/foreground.svg" "$a" "$res/mipmap-$d/ic_launcher_foreground.png"
  png "$tmp/background.svg" "$a" "$res/mipmap-$d/ic_launcher_background.png"
done
mkdir -p "$res/mipmap-anydpi-v26"
cat > "$res/mipmap-anydpi-v26/ic_launcher.xml" <<'XML'
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@mipmap/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
</adaptive-icon>
XML

# iOS: full bleed, no alpha channel (App Store rejects alpha in the 1024 icon).
ios="$root/ios/Runner/Assets.xcassets/AppIcon.appiconset"
if [ -d "$ios" ]; then
  png "$tmp/full.svg" 1024 "$tmp/ios.png"
  for f in "$ios"/Icon-App-*.png; do
    name="$(basename "$f" .png)"           # Icon-App-83.5x83.5@2x
    pt="${name#Icon-App-}"; pt="${pt%%x*}"  # 83.5
    scale="${name##*@}"; scale="${scale%x}" # 2
    s="$(awk "BEGIN { printf \"%d\", $pt * $scale + 0.5 }")"
    magick "$tmp/ios.png" -resize "${s}x${s}" -background "#0A4F7C" -alpha remove -alpha off "$f"
  done
fi

# macOS: rounded square inset to the 824 of 1024 grid Apple uses for Big Sur icons.
mac="$root/macos/Runner/Assets.xcassets/AppIcon.appiconset"
if [ -d "$mac" ]; then
  png "$src" 824 "$tmp/mac824.png"
  magick "$tmp/mac824.png" -background none -gravity center -extent 1024x1024 "$tmp/mac.png"
  for s in 16 32 64 128 256 512 1024; do
    magick "$tmp/mac.png" -resize "${s}x${s}" "$mac/app_icon_$s.png"
  done
fi

# Windows: multi-size .ico.
for s in 16 24 32 48 64 128 256; do png "$src" "$s" "$tmp/win-$s.png"; done
magick "$tmp"/win-{16,24,32,48,64,128,256}.png "$root/windows/runner/resources/app_icon.ico"

# Web.
png "$src" 32 "$root/web/favicon.png"
png "$src" 192 "$root/web/icons/Icon-192.png"
png "$src" 512 "$root/web/icons/Icon-512.png"
png "$tmp/maskable.svg" 192 "$root/web/icons/Icon-maskable-192.png"
png "$tmp/maskable.svg" 512 "$root/web/icons/Icon-maskable-512.png"

# Linux: window icon loaded by linux/runner/my_application.cc.
png "$src" 256 "$root/linux/runner/resources/app_icon.png"
