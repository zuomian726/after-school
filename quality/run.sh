#!/bin/bash
# 使用编辑器二进制执行断言，禁止测试走联网输入路径。
set -eu
cd "$(dirname "$0")"/..
engine="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
if [[ ! -x "$engine" ]]; then engine=$(command -v godot); fi
run_dir="$(mktemp -d "${TMPDIR:-/tmp}/MaplewoodTests.XXXXXX")"
echo "本次测试日志保存在 $run_dir"
check() {
  local name="$1" expected="$2" logfile="$run_dir/$1.log"
  shift 2
  echo "—— $name ——"
  if ! "$engine" --path "$PWD" "$@" > "$logfile" 2>&1 || grep -E 'ERROR|FAIL|OVERFLOW |WARNING' "$logfile" || ! grep -q "$expected" "$logfile"; then
    tail -25 "$logfile"
    exit 1
  fi
  grep -E 'PASS|COMPLETE|PATHS|OVERFLOWS|grades|NEIGHBOURS_OK|AVENUE' "$logfile" || true
}
"$engine" --headless --path "$PWD" --import --quiet
check package 'PACKAGE PASS' --headless --quit-after 640 -- --demo-test --verify-package
check clinic 'CLINIC PASS' --headless --script quality/clinic.gd --quit-after 1200 -- --demo-test
check dispute 'DISPUTE PASS' --headless --script quality/dispute.gd --quit-after 2000 -- --demo-test
check appearance 'NPC APPEARANCE PASS' --headless --script quality/npc_appearance.gd --quit-after 1600 -- --demo-test
check lessons 'TWO LESSONS PASS' --headless --script quality/two_lessons.gd --quit-after 2000 -- --demo-test --live-route
check wardrobe 'WARDROBE 200 PASS' --headless --script quality/wardrobe200.gd --quit-after 2000 -- --demo-test
check clubs 'CLUB BOARD PASS' --headless --script quality/club_board.gd --quit-after 2400 -- --demo-test --club-walk
check residential 'RESIDENTIAL_OK' --headless --script quality/residential.gd --quit-after 2000 -- --demo-test
check corner 'CORNER SHOP PASS' --headless --script quality/corner_shop.gd --quit-after 2000 -- --demo-test
check navigation 'NAVIGATION_OK' --headless --script quality/navigation.gd --quit-after 5000 -- --demo-test
check dialogue 'DIALOGUE MODE PASS' --headless --script quality/dialogue_mode.gd --quit-after 2000 -- --demo-test
check attention 'ATTENTION PASS' --headless --script quality/attention.gd --quit-after 2200 -- --demo-test
check boutique 'BOUTIQUE PASS' --headless --script quality/boutique.gd --quit-after 2200 -- --demo-test
check transfer 'TRANSFER CARE' --headless --script quality/transfer.gd --quit-after 2200 -- --demo-test
check seminar 'SEMINAR PASS' --headless --script quality/seminar.gd --quit-after 2600 -- --demo-test
check neighbours 'NEIGHBOURS_OK' --headless --script quality/neighbours.gd --quit-after 2400 -- --demo-test
check daylight 'DAYLIGHT PASS' --headless --script quality/daylight.gd --quit-after 1700 -- --demo-test
check bell '60 CLASS NOTICES' --headless --script quality/bell.gd --quit-after 400 -- --demo-test
check avenue '10 signpost walks' --headless --script quality/avenue.gd --quit-after 1600 -- --demo-test
check doors '70 DOOR ROUND TRIPS' --headless --script quality/doorways.gd --quit-after 5200 -- --demo-test
check replies 'SAVE + FALLBACK + LATE REPLY + NO NETWORK PASS' --headless res://quality/voices_probe.tscn --quit-after 2500 -- --demo-test
check stroll 'STROLL PASS' --headless --script quality/stroll.gd --quit-after 1500 -- --demo-test
check walking 'GAIT AND ENROLLMENT PASS' --headless --script quality/walking.gd --quit-after 950 -- --demo-test
for test in paths residents bonds; do
  case "$test" in
    paths) marker="DRIVING PRACTICE + JUNIOR TEST + SAVE PASS" ;;
    residents) marker="ALL 60 TOWN STORIES" ;;
    bonds) marker="RELATION SAVE MIGRATION" ;;
  esac
  check "$test" "$marker" --headless --script "quality/$test.gd" --quit-after 3200 -- --demo-test
done
check together "TOGETHER PASS" --headless --script quality/together.gd --quit-after 3600 -- --demo-test
check shared_social "SHARED SOCIAL PASS" --headless --script quality/shared_social.gd --quit-after 1800 -- --demo-test
check attitude "ATTITUDE PASS" --headless --script quality/attitude.gd --quit-after 1800 -- --demo-test
check tenth "TENTH PASS" --headless --script quality/tenth.gd --quit-after 1800 -- --demo-test
check craft "CRAFT PASS" --headless --script quality/craft.gd --quit-after 1800 -- --demo-test
check build_sites "BUILD SITES PASS" --headless --script quality/build_sites.gd --quit-after 1800 -- --demo-test
check album "ALBUM PASS" --headless --script quality/album.gd --quit-after 1800 -- --demo-test
check daily "DAILY PASS" --headless --script quality/daily.gd --quit-after 2400 -- --demo-test
check heart_view "HEART VIEW PASS" --headless --script quality/heart_view.gd --quit-after 2400 -- --demo-test
check chip "CHIP PASS" --headless --script quality/chip.gd --quit-after 2400 -- --demo-test
check running "RUNNING PASS" --headless --script quality/running.gd --quit-after 2400 -- --demo-test
check relay_recovery "RELAY RECOVERY PASS" --headless --script quality/relay_recovery.gd --quit-after 2400 -- --demo-test
check rumors "RUMORS PASS" --headless --script quality/rumors.gd --quit-after 2400 -- --demo-test
check letters "LETTERS PASS" --headless --script quality/letters.gd --quit-after 2400 -- --demo-test
check goals "GOALS PASS" --headless --script quality/goals.gd --quit-after 2400 -- --demo-test
check quiz "QUIZ PASS" --headless --script quality/quiz.gd --quit-after 2400 -- --demo-test
check kin_chat "KIN CHAT PASS" --headless --script quality/kin_chat.gd --quit-after 2400 -- --demo-test
check focus_check "FOCUS PASS" --headless --script quality/focus_check.gd --quit-after 2400 -- --demo-test
check planner_view "PLANNER VIEW PASS" --headless --script quality/planner_view.gd --quit-after 2400 -- --demo-test
check campus_clock "CAMPUS CLOCK PASS" --headless --script quality/campus_clock.gd --quit-after 2400 -- --demo-test
check props "PROPS PASS" --headless --script quality/props.gd --quit-after 2400 -- --demo-test
check bus_stop "BUS STOP PASS" --headless --script quality/bus_stop.gd --quit-after 2400 -- --demo-test
check encounters "ENCOUNTERS PASS" --headless --script quality/encounters.gd --quit-after 2400 -- --demo-test
if [[ ${1:-} == --full ]]; then
  check wardrobe_render "80 directions, failures=0" --resolution 1280x720 --script quality/wardrobe_render.gd --quit-after 1800 -- --demo-test
  check complexion "COMPLEXION PASS" --resolution 1280x720 --script quality/complexion.gd --quit-after 1200 -- --demo-test
  for test in check house life league touch milestones merged; do
    case "$test" in
      check) marker="MIGRATION PASS" ;;
      house) marker="SCHOOL + PATROL + DAY EVENTS PASS" ;;
      life) marker="TREASURE TRAILS + FISHING PASS" ;;
      league) marker="FIVE LEAGUES" ;;
      touch) marker="3 STICK SIZES" ;;
      milestones) marker="16 INVALID IMPORTS + RESTORE PASS" ;;
      merged) marker="MERGED COMPLETE" ;;
    esac
    check "$test" "$marker" --resolution 1280x720 --max-fps 60 --script "quality/$test.gd" --quit-after 5500 -- --demo-test
  done
fi
echo '全部选定测试已通过。'
