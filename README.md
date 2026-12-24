# CabBus

A music studio in [Cabby](https://github.com/cabby-lang/cabby): MusicBus again, in the suite's own language and look. It has tracks of sound recorded from a microphone or an audio interface (a Focusrite Scarlett 2i2, say), and tracks of an instrument's notes, played on a MIDI keyboard or put in on the piano roll, laid along the bars. A mixer sets how loud each is; a metronome keeps time. Songs come in from MIDI files (MuseScore's, or any notation program's) and go out as them.

```sh
cabbus                     # ~/Music/CabBus/Untitled (made if it isn't there)
cabbus ~/Music/CabBus/Hymn # a song's folder (made if it isn't there)
cabbus lesson-12.mid       # a MIDI file, read into a new song of its own
```

It's cards on the desktop, as the rest of the suite is (Cabpatch's Cabby style: dark, Catppuccin's colours), with the transport along the top and three views under it: **Tracks**, **Mixer** and **Piano roll**.

## The transport

| | |
|---|---|
| ⏮ | back to the start |
| ▶ / ■ | play, or stop (**Space**) |
| ● | record the armed tracks, or stop (**R**) |
| 3.2 · 0:05 | where the playhead is: bar 3, beat 2; and the time |
| − 120 bpm + | the tempo |
| 4/4 | the time signature: click for 3/4, 6/8, 2/4, 5/4 and back |
| Click | the metronome, on or off (**K**) |

## Tracks

Each track has a head on the left and its regions along the bars on the right.

- **The head** shows the track's name, its instrument or input, and its fader (click along it). **M** mutes it, **S** solos it (only the soloed tracks are heard), and **R** arms it to record.
- **+ Audio track** adds a track of sound recorded. Its input is the computer's usual one, or one chosen in the mixer.
- **+ Instrument track** adds a track of notes, played with an instrument: piano to begin with. The mixer chooses another: electric piano, organ, guitars, basses, strings, wind, brass, choir, or drums.
- **A double click on an instrument track's lane** makes a region there, four bars long, and opens it on the piano roll. A double click on a region opens that one.
- **A click on the bars' numbers** moves the playhead there.
- **Delete** removes the region picked (or, with none picked, the track).
- **Read MIDI** reads a MIDI file: each of its parts becomes an instrument track, with the file's tempo and time signature if the song's empty. From MuseScore: *File → Export → MIDI*.
- **Save MIDI** saves the instrument tracks as `SONG.mid` in the song's folder, for MuseScore or anything else that reads MIDI.

The wheel, or a finger, scrolls along the bars.

## Recording

Arm a track with its **R**, then press **●** (or **R**). With nothing armed, ● arms the track picked (or the first audio track, or a new one) and records into it. It plays from the playhead, the metronome counting, and records as it goes. Stop it with **■**, **Space** or **R**.

- **An audio track** records from its input (the computer's usual one, or the one chosen in the mixer: your Scarlett). Each take is kept as `audio/take-N.wav` in the song's folder and becomes a region where it was recorded. Recordings are moved earlier by the sound card's own delay, so they line up with what you heard as you played. One audio track records at a time, so arming one disarms the others.
- **An instrument track** records what's played on a MIDI keyboard, if one's plugged in, into a region there (one is made if there's none, and it grows as you play past its end). The keyboard plays through the armed track's instrument, so you hear it as you play.

## The mixer

Each track has a strip, and the master has one on the right.

- **The fader:** click up or down it.
- **What it plays with**, for an instrument track: click for the next instrument.
- **What it records from**, for an audio track: click for the next input the computer has.
- **M**, **S** and **R**, as on the track's head.

## The piano roll

This shows the picked region's notes, with the keys up the side and the beats along (the bars are the brighter lines).

- **A click** on an empty place puts a note there, a beat long, snapped to the half beat, and plays it.
- **A click on a note** picks it; a second click removes it (or **Delete**).
- **Up and Down** move the picked note a half step; **Left and Right** move it half a beat. **Shift+Left** and **Shift+Right** make it shorter or longer.
- The wheel (or a finger, up and down) goes up and down the keys. **Shift** and the wheel (or a finger, sideways) goes along the beats.

## Keys

| | |
|---|---|
| **Space** | play, or stop |
| **R** | record, or stop |
| **Home** | back to the start |
| **Tab** | the next view: Tracks, Mixer, Piano roll |
| **K** | the metronome on or off |
| **Delete** | the region picked, or the note on the piano roll |
| **Ctrl+S** | save (it's saved as it closes too) |
| **Escape** | stop |

## Songs

A song is a folder: `project.json` (its tempo, time, tracks, regions and notes, as JSON you can read) and `audio/` (its recordings, as WAV files). It's saved with **Ctrl+S** and as CabBus closes.

## How it plays

The instrument tracks heard are made into one MIDI song from the playhead on, played by the sound library's synthesizer (its SoundFont: `sound.set_soundfont`, or `CABBY_SOUNDFONT`, for one of your own). Each recording is a sound file, started as the playhead reaches it. The metronome is a bar of clicks made as a sound file and looped by the sound library, so its time is the sound card's.

## Building it

```sh
make                # cabbus
make test           # its tests (tests/run.sh)
sudo make install   # with a .desktop file (sudo make uninstall takes it out again)
```

It needs Cabby with fingers on a canvas (Cabby #178), built with its gui and sound libraries. `make apk` makes an Android app of it, though it's made for a computer's screen.

## Its tests

`make test` runs `tests/run.sh`. It runs CabBus with a script and no screen. No sound is played (`CABBY_SOUND=none`), and what's "recorded" is a file (`CABBY_SOUND_IN`). The script:

1. makes an instrument track, puts three notes in on the piano roll, plays it, and checks what's saved;
2. reads a MIDI file of two parts (made by `tests/make_song.cby`, at 96 bpm in 3/4), checks its tracks, tempo and time, and saves it as MIDI again;
3. arms an audio track and records a take, then checks its WAV file and its region.

## Still to come

MusicBus's list, in Cabby:

- **More at once:** recording up to 16 channels together (the sound library records one input at a time for now).
- **Busses:** sends to busses, and routing between them.
- **Effects:** EQ, compression, reverb and delay on a channel strip, and plugins (LV2).
- **Editing:** regions dragged and trimmed, loops, and a cycle to record over.
- **Notation:** notes put in as music is written.
- **Export:** the mix bounced to a WAV or FLAC file.
