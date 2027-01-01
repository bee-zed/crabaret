# Formats and conversion

[All pages](index.md)

A video file holds a picture, sound and often subtitles, each in some format. If the player knows them all, the server simply sends the file. Hardly any work is needed, and several people can watch at once.

## Three ways to play a film

1. **As it is.** Always tried first.
2. **A version prepared in advance.** If you switched on Prepare films while charging, and this film has one.
3. **Converted while you watch.** Picture and sound, or the sound only where that is enough. A phone with the Crabaret Server app converts with its video chip, for one viewer at a time. A computer or a container converts with the [converter](converter.md), on its processor. A converted picture is kept, so the same part is not converted twice: see [Cache of converted films](settings.md#cache-of-converted-films).

If none of the three is possible, the player tells you which format is the problem.

## The safe choice

MP4 with H.264 video and AAC sound plays nearly everywhere. If a browser refuses a film, another player on the same device may still play it.

## Other files

AVI, TS, M2TS, MTS, WMV, FLV, MPG and similar files are listed and sent as they are, for players that know them. The server does not convert them. It reads the length of AVI, TS, M2TS and MTS files, so they can count as watched, and their picture and sound tracks. On the film's page they are under **More**, **Media Info**. The others stay under Continue watching until you mark them as watched yourself. DVDs copied as a folder (`VIDEO_TS`) cannot be played.

Crabaret for Android plays TS, M2TS and MTS files itself, also those from camcorders and Blu-ray discs. Their picture subtitles are not shown. When the app cannot play a film's sound, it says so and offers to open the film in another app.

## Converting on a phone

The phone uses the converter that is built into Android, and its own video chip where it can.

- The result is H.264 with stereo AAC, 720p at most.
- 10-bit and HDR films cannot be converted yet.
- The phone gets warmer and uses more battery meanwhile.
- It can be turned off in [Settings](settings.md).

Measured on a Galaxy A20e: a film starts after 5 to 7 seconds, and is converted 2.8 times faster than it plays. On a Galaxy S20 FE, an AV1 film with Dolby Digital Plus sound started after 2 seconds. The A20e cannot read AV1 at all. Other phones will differ.

## Prepare films while charging

The phone makes a 720p version of films that some players or a slow Wi-Fi cannot manage. It works only while charging and 5 °C below the heat limit (40 °C as installed), on one film at a time, and within the space you allow. Your own files stay as they are.

## On a computer or in a container

There the [converter](converter.md), with FFmpeg, does it. It comes with the server; versions 0.5.4 to 0.6.2 need an administrator to add it.

- Where only the sound is in the way, such as Dolby or DTS in a browser, only the sound is converted. This is light work, for three viewers at once.
- Where the player cannot play the picture, or a smaller version is asked for, the picture is converted too: from H.264 or HEVC in MKV, MP4 and MOV files, to H.264 at 720p, 480p or 360p. This is heavy work, for one viewer at a time on up to 8 processor cores. A computer that is too slow for a size gives the next smaller one.
- Other kinds of picture, such as AV1, VP9, MPEG-2 and MPEG-4, are not converted. HDR films are likely to look pale. Subtitles are not drawn into the picture, and no video chip is used.

Older versions convert only the sound. [Converting films with FFmpeg](converter.md) has the details and what was measured.

Films are not prepared in advance there. When a film cannot be played, the message says why. Prepare films that the converter cannot help with yourself, for example with [HandBrake](https://handbrake.fr) or FFmpeg.

## Subtitles

| Kind | Works |
| --- | --- |
| `.srt` and `.vtt` files beside the film | Yes, in UTF-8 or UTF-16. Older files in a Windows character set are read by the language in the file's name: `Film.ru.srt` as Cyrillic, `Film.ar.srt` as Arabic, and so for Greek, Hebrew, Turkish and Central European languages. Without a language in the name, Crabaret guesses between Western European, Cyrillic and Arabic. If the letters come out wrong, save the file as UTF-8 |
| SRT, WebVTT and MP4 text inside MKV and MP4 | Yes. They are taken out the first time somebody chooses one, and kept |
| ASS and SSA inside the film | As plain text, without their look |
| PGS (Blu-ray) and VobSub (DVD), which are pictures | No, except in players that read them from the film itself |
| Subtitles inside AVI, TS, M2TS and MTS films | Only in players that read them from the film itself |

## Sound tracks

Some browsers can play only the first sound track of a file. If the server runs on a phone, the film is then converted, so that you can choose. On a computer or in a container with the [converter](converter.md), the sound you choose is converted, if the film is an MKV, MP4 or MOV file and the browser can play its picture, or the converter can convert that too. Without the converter, or with an AVI, TS, M2TS or MTS file, you hear the first one. If you choose another, the player says that this browser cannot play it, instead of playing the wrong language.

Firefox on a computer leaves out AC3, EAC3 and DTS sound. When only such sounds stand in front of the one that is to be played, Firefox plays that one as if it were the first, so Crabaret sends the film as it is.
