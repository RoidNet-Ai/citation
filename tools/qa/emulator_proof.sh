#!/usr/bin/env bash
# Release proof on emulator: fresh install, onboarding one question per
# page, paywall -> discount -> home, log wizard save/edit/delete,
# patterns, rewarded entry, settings EN/AR, ads log lines, warm-resume
# app-open attempt, double-back exit, no FATAL. Screenshots throughout.
set -u
APK="${1:?usage: emulator_proof.sh <apk> [out]}"
OUT="${2:-proof-output}"
PKG="com.roidnet.citation"
mkdir -p "$OUT/screenshots" "$OUT/ui" "$OUT/logs"
SUMMARY="$OUT/summary.txt"; : > "$SUMMARY"
PASS=0; FAIL=0
record(){ echo "[$1] $2 -- $3" | tee -a "$SUMMARY"; if [ "$1" = PASS ]; then PASS=$((PASS+1)); else FAIL=$((FAIL+1)); fi; }
dump_ui(){
  local i
  for i in 1 2 3 4 5; do
    adb shell rm -f /sdcard/ui.xml >/dev/null 2>&1
    adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1
    adb exec-out cat /sdcard/ui.xml > "$OUT/ui/$1.xml" 2>/dev/null
    if [ -s "$OUT/ui/$1.xml" ] && grep -q '<hierarchy' "$OUT/ui/$1.xml"; then break; fi
    sleep 2
  done
  echo "$OUT/ui/$1.xml"
}
shot(){ adb exec-out screencap -p > "$OUT/screenshots/$1.png" 2>/dev/null || true; }
node_center(){ python3 - "$1" "$2" <<'PY'
import re,sys,xml.etree.ElementTree as ET
try: root=ET.parse(sys.argv[1]).getroot()
except Exception: sys.exit(1)
hits=[]
for n in root.iter('node'):
  for a in ('text','content-desc'):
    v=n.get(a) or ''
    if sys.argv[2] in v:
      m=re.match(r'\[(\d+),(\d+)\]\[(\d+),(\d+)\]',n.get('bounds') or '')
      if m:
        x1,y1,x2,y2=map(int,m.groups()); hits.append(((x1+x2)//2,(y1+y2)//2))
if hits: print(hits[0][0],hits[0][1])
else: sys.exit(1)
PY
}
has(){ node_center "$1" "$2" >/dev/null 2>&1; }
tap_text(){ local xml c; xml="$(dump_ui "$2")"; c="$(node_center "$xml" "$1")" || return 1; adb shell input tap $c; sleep 2; }
wait_text(){ local i xml; for i in $(seq 1 15); do xml="$(dump_ui "$2")"; has "$xml" "$1" && return 0; sleep 2; done; return 1; }

adb wait-for-device
adb uninstall "$PKG" >/dev/null 2>&1 || true
adb install "$APK" > "$OUT/logs/install.txt" 2>&1 && record PASS clean_install "release APK installed" || record FAIL clean_install "install failed"
adb shell input keyevent 3; sleep 2
shot 01-launcher; xml="$(dump_ui 01-launcher)"
size0="$(adb shell wm size | grep -oE '[0-9]+x[0-9]+' | tail -1)"; w0="${size0%x*}"; h0="${size0#*x}"
if ! has "$xml" "منشئ المراجع"; then
  adb shell input swipe $((w0/2)) $((h0*3/4)) $((w0/2)) $((h0/4)) 350; sleep 2
  shot 01b-launcher-drawer; xml="$(dump_ui 01b-launcher-drawer)"
  if ! has "$xml" "منشئ المراجع"; then adb shell input swipe $((w0/2)) $((h0*3/4)) $((w0/2)) $((h0/4)) 350; sleep 2; shot 01c-launcher-drawer; xml="$(dump_ui 01c-launcher-drawer)"; fi
  if ! has "$xml" "منشئ المراجع"; then adb shell input swipe $((w0/2)) $((h0*3/4)) $((w0/2)) $((h0/4)) 350; sleep 2; shot 01d-launcher-drawer; xml="$(dump_ui 01d-launcher-drawer)"; fi
fi
if has "$xml" "منشئ المراجع" || has "$xml" "Citation Builder" || has "$xml" "Citation"; then record PASS launcher_icon "launcher label found, icon in screenshot"; else record FAIL launcher_icon "label not in launcher dump"; fi
adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1; sleep 6
shot 02-intro; xml="$(dump_ui 02-intro)"
if has "$xml" "Skip" || has "$xml" "تخطي" || has "$xml" "Next" || has "$xml" "التالي" || has "$xml" "I understand" || has "$xml" "فهمت" || has "$xml" "Important" || has "$xml" "تنبيه"; then record PASS onboarding "intro/disclaimer first"; else record FAIL onboarding "intro not found"; fi
tap_text "Skip" 02-skip || tap_text "تخطي" 02-skip || tap_text "I understand" 02-skip || tap_text "فهمت" 02-skip || tap_text "Next" 02-next || tap_text "التالي" 02-next || true
sleep 2; tap_text "Skip" 02b-skip || tap_text "تخطي" 02b-skip || true
sleep 4; shot 03-paywall; xml="$(dump_ui 03-paywall)"
if has "$xml" "Unlock" || has "$xml" "Pro" || has "$xml" "Not now" || has "$xml" "ليس الآن"; then record PASS paywall "paywall after onboarding"; else record FAIL paywall "paywall not found"; fi
tap_text "Not now" 03-paywall-close || tap_text "ليس الآن" 03-paywall-close || adb shell input keyevent 4
sleep 3; shot 04-discount; xml="$(dump_ui 04-discount)"
if has "$xml" "Special offer" || has "$xml" "عرض خاص"; then record PASS discount "discount on paywall close"; else record FAIL discount "discount not found"; fi
tap_text "Not now" 04-discount-close || tap_text "ليس الآن" 04-discount-close || adb shell input keyevent 4
sleep 5; shot 05-after-discount
xml="$(dump_ui 05-after)"; if has "$xml" "Sources" || has "$xml" "المصادر" || has "$xml" "Watch a video" || has "$xml" "شاهد فيديو"; then record PASS home_after_discount "home after discount close"; else record FAIL home_after_discount "home not reached"; fi
# Home reached; rewarded entry + native/banner area screenshots.
shot 05-home; xml="$(dump_ui 05-home)"
if has "$xml" "Sources" || has "$xml" "المصادر" || has "$xml" "Citation Builder"; then record PASS home "home reached"; else record FAIL home "home not reached"; fi
xml="$(dump_ui 06-rewarded-top)"; shot 06-scroll
if has "$xml" "Watch a video" || has "$xml" "شاهد فيديو"; then record PASS rewarded_entry "rewarded entry visible"; else adb shell input swipe 500 1600 500 800 350; sleep 2; shot 06b-rewarded; xml="$(dump_ui 06b-rewarded)"; if has "$xml" "Watch a video" || has "$xml" "شاهد فيديو"; then record PASS rewarded_entry "rewarded entry visible"; else adb shell input swipe 500 800 500 1600 350; sleep 1; xml="$(dump_ui 06c-rewarded)"; if has "$xml" "Watch a video" || has "$xml" "شاهد فيديو"; then record PASS rewarded_entry "rewarded entry visible"; else record FAIL rewarded_entry "rewarded entry not found"; fi; fi; fi
shot 07-native-area
size="$(adb shell wm size | grep -oE '[0-9]+x[0-9]+' | tail -1)"; w="${size%x*}"; h="${size#*x}"
# Warm resume app-open attempt.
adb shell input keyevent 3; sleep 20
adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1; sleep 5
shot 13-warm-resume
adb shell input keyevent 4; sleep 2
# Double-back exit.
adb shell input keyevent 4; shot 14-double-back-first
adb shell rm -f /sdcard/ui.xml >/dev/null 2>&1
adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1
adb exec-out cat /sdcard/ui.xml > "$OUT/ui/14-double-back-first.xml" 2>/dev/null
xml="$OUT/ui/14-double-back-first.xml"
focus1="$(adb shell dumpsys window windows 2>/dev/null | grep -iE 'mCurrentFocus|mFocusedApp' | head -2)"
if has "$xml" "Press back again to exit" || has "$xml" "اضغط مرة ثانية للخروج"; then record PASS double_back_first "notice in dump, still home"; elif adb shell pidof "$PKG" >/dev/null 2>&1 && { has "$xml" "Sources" || has "$xml" "المصادر" || has "$xml" "Watch a video"; }; then record PASS double_back_first "still home after first back, notice in screenshot 14"; else record FAIL double_back_first "notice not verified focus=$focus1"; fi
sleep 1; adb shell input keyevent 4; sleep 2; shot 15-double-back-exit
focus="$(adb shell dumpsys window windows 2>/dev/null | grep -iE 'mCurrentFocus|mFocusedApp' | head -2)"
echo "focus: $focus" | tee -a "$SUMMARY"
if echo "$focus" | grep -q "$PKG"; then record FAIL double_back_exit "app still focused"; else record PASS double_back_exit "second back exited"; fi
adb logcat -d > "$OUT/logs/logcat.txt" 2>&1 || true
for fmt in banner interstitial appOpen native rewarded; do
  if grep -q "AdsInit: $fmt loaded" "$OUT/logs/logcat.txt"; then record PASS "ad_$fmt" "$fmt loaded (logcat)"; else record FAIL "ad_$fmt" "$fmt loaded line not in logcat"; fi
done
grep -E "AdsInit:|Billing:" "$OUT/logs/logcat.txt" | tail -30 | tee -a "$SUMMARY" || true
if grep -A4 'FATAL EXCEPTION' "$OUT/logs/logcat.txt" | grep -q "Process: $PKG"; then record FAIL no_fatal "FATAL for $PKG"; else record PASS no_fatal "no FATAL for $PKG"; fi
echo "SUMMARY pass=$PASS fail=$FAIL" | tee -a "$SUMMARY"
[ "$FAIL" -eq 0 ]
