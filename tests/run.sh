#!/bin/sh
# CabBus's tests: its window run by a script with no screen, no sound
# played (CABBY_SOUND=none), and what's "recorded" a file (CABBY_SOUND_IN):
#
#   an instrument track, a region of notes put in on the piano roll,
#   played, and saved; a MIDI file read into a new song (its parts as
#   tracks, its tempo and time) and saved again as MIDI; an audio track
#   armed and recorded, its take kept as a WAV file, a region of it.
#
#   tests/run.sh ./cabbus [where-to-put-the-pictures]
set -eu
EXE=${1:-./cabbus}
case $EXE in /*) ;; *) EXE=$PWD/$EXE ;; esac
SHOTS=${2:-}
HERE=$(cd "$(dirname "$0")" && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
fail() { echo "FAIL: $*"; echo "--- what it printed"; cat "$WORK/out"; exit 1; }
ok() { echo "ok   $*"; }
shot() { [ -n "$SHOTS" ] && echo "shot $SHOTS/$1.png;" || true; }
has() { grep -qF -- "$1" "$WORK/out" || fail "$2"; }
export CABBY_LOOK="$HERE/look" CABBY_SOUND=none CABBUS_TELL=1 LANG=C.UTF-8
export HOME="$WORK/home" XDG_CONFIG_HOME="$WORK/home/.config" XDG_DATA_HOME="$WORK/home/.local/share"
mkdir -p "$HOME"
SONG=$HOME/Music/CabBus/Untitled
# (1280 by 800: the buttons under the heads at 115, 642 and 680; the
# first track's lane from y 98, its R at 202, 118; the piano roll's keys
# 14 high from y 108, C5 at the top, a beat 60 wide from x 68)

# an instrument track; a region (a double click on its lane, bar 2); three
# notes on the piano roll (C4, E4, G4 on beats 1, 2, 3); played; saved
CABBY_GUI_SCRIPT="wait 100; press 1 115 680; wait 50; double 1 400 130; wait 50; press 1 70 283; press 1 130 227; press 1 190 185; wait 50; $(shot roll) key tab; wait 20; $(shot tracks) key space; wait 600; key space; key ctrl+s; close" \
	timeout 60 "$EXE" >"$WORK/out" 2>&1 || fail "it ran (exit $?)"
has "region at 2.1" "a region, at bar 2"
has "note C4 at 0.0" "C4 on its first beat"
has "note G4 at 2.0" "G4 on its third"
has "playing from 1.1" "played"
python3 - "$SONG/project.json" <<'PY' || fail "saved: the track, its region, its notes"
import json, sys
p = json.load(open(sys.argv[1]))
t = p["tracks"][0]
assert t["kind"] == "instrument" and t["instrument"] == "piano"
r = t["regions"][0]
assert r["start"] == 4 and r["length"] == 16
assert [(n["key"], n["beat"]) for n in r["notes"]] == [(60, 0), (64, 1), (67, 2)]
PY
ok "an instrument track: a region, notes on the piano roll, played, saved"

# a MIDI file (two parts, 96 bpm, 3/4) read into a song of its own; saved
# as MIDI again
cabby "$HERE/make_song.cby" "$WORK/tune.mid" || fail "the MIDI file made"
CABBY_GUI_SCRIPT="wait 100; $(shot imported) press 1 179 718; wait 50; close" timeout 60 "$EXE" "$WORK/tune.mid" >"$WORK/out" 2>&1 || fail "it ran with a MIDI file"
has "imported 2" "its two parts, as tracks"
has "exported true" "saved as MIDI again"
python3 - "$HOME/Music/CabBus/tune/project.json" <<'PY' || fail "the MIDI file's song: its tempo, time and tracks"
import json, sys
p = json.load(open(sys.argv[1]))
assert round(p["tempo"]) == 96 and p["top"] == 3, (p["tempo"], p["top"])
assert [t["instrument"] for t in p["tracks"]] == ["piano", "bass"], [t["instrument"] for t in p["tracks"]]
assert len(p["tracks"][0]["regions"][0]["notes"]) == 6
PY
[ -f "$HOME/Music/CabBus/tune/tune.mid" ] || fail "tune.mid saved in the song's folder"
ok "a MIDI file read (its parts as tracks, its tempo and time), and saved as MIDI"

# an audio track, armed (R), recorded (R, a while, R): its take kept
rm -rf "$SONG"
CABBY_SOUND_IN="$HERE/take.wav" CABBY_GUI_SCRIPT="wait 100; press 1 115 642; wait 50; press 1 202 118; wait 50; key r; pause 900; wait 900; key r; wait 50; $(shot recorded) close" \
	timeout 60 "$EXE" >"$WORK/out" 2>&1 || fail "it ran, recording"
has "recording from 1.1" "recording, from the start"
has "take 1 true" "the take: a region"
[ -s "$SONG/audio/take-1.wav" ] || fail "the take, kept as a WAV file"
ok "an audio track armed and recorded: its take kept, as a region"

# Record with nothing armed (a new song): an audio track made, armed, and recorded into
mkdir -p "$WORK/fresh"
HOME="$WORK/fresh" XDG_CONFIG_HOME="$WORK/fresh/.config" XDG_DATA_HOME="$WORK/fresh/.local/share" \
	CABBY_SOUND_IN="$HERE/take.wav" CABBY_GUI_SCRIPT="wait 100; key r; pause 900; wait 900; key r; wait 50; $(shot recorded-new) close" \
	timeout 60 "$EXE" >"$WORK/out" 2>&1 || fail "it ran, recording with nothing armed"
has "armed Audio 1" "Record with nothing armed: an audio track made and armed"
has "recording from 1.1" "and recorded into"
ok "Record with nothing armed: a track made for it, and recorded into"
echo "all passed"
