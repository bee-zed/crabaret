# Converting films with FFmpeg

[All pages](index.md)

Not every player can play every film. A browser may know a film's picture but not its Dolby or DTS sound, or not the picture either. A server on a computer or in a container can convert such a film while you watch, with FFmpeg, a free program for video and sound. In Crabaret this is the **Converter (FFmpeg)**.

**The Docker image and the packages for Windows and Linux bring it.** It is FFmpeg 8.1.4 with the x264 encoder, a small build under the GPL, version 2 or later, that makes each download about 3 MB larger. Nothing needs to be installed. A newer FFmpeg comes with a new version of Crabaret. The Android apps do not use FFmpeg.

On a computer or in a container, versions of Crabaret before 0.7.1 convert only the sound. **Settings, Converting films** says what your server does.

## What it does

The server does as little as it can:

- **Only the sound,** when the player can play the picture. The sound is converted to stereo AAC, a format that browsers know, and the picture is copied as it is. This is light work. It is used for Dolby Digital (AC3), Dolby Digital Plus (EAC3), DTS and Dolby TrueHD sound that a player cannot play, and also when only the kind of file, such as MKV, is in the way.
- **Picture and sound,** when the player cannot play the picture, or when a smaller version is asked for, for example over a slow connection. This is heavy work.

You can choose a sound that is not the first one, also in a browser that can play only the first sound of a file. You can jump to any place in the film.

With the converter, the server does not quietly swap in another language for a sound that it can convert. If the film's usual sound cannot play, it converts that sound. It takes another one only if it is in the same language and plays as it is.

## Converting the picture

| | |
| --- | --- |
| Films | H.264 and HEVC in MKV, MP4 and MOV files, 8 or 10 bit |
| Result | H.264 picture at 720p, 480p or 360p, with stereo AAC sound |
| Size and shape | The film keeps its shape and is never made larger. A wide film gets fewer lines than the name of the size says |
| Which size | By what the connection manages: 720p at most |

It does **not**:

- convert other kinds of picture, such as AV1, VP9, MPEG-2 or MPEG-4;
- adjust the colours of HDR films. Expect them to look pale (we have not tried one);
- draw subtitles into the picture;
- use a video chip or graphics card of the computer.

**It is heavy work.** One viewer at a time gets a converted picture on a computer with up to 8 processor cores, two with up to 16, and so on. The server counts threads: a processor with 4 cores and 8 threads counts as 8. Viewers for whom only the sound is converted are counted apart: three at once. People whose films play as they are do not count. Anyone beyond that is told that the server is already converting for as many viewers as it can. A place becomes free about a minute after somebody leaves.

**A computer that is too slow for a size** gives the next smaller one. The server measures how fast it converts as films are watched. A size that it makes less than 1.1 times as fast as the film plays is not given for a while, and the viewer gets a smaller one. One slow measure may only mean that the computer was busy, so the size is tried again after an hour; if it is slow again, after a day; and from then on once in 7 days. Settings shows each size's speed and when it is tried again, and "Forget these speeds" makes the server measure anew. 360p is always given, as there is nothing smaller, so a very slow computer may stop now and then.

**Converted pictures are kept** in the [cache of converted films](settings.md#cache-of-converted-films), so the same part is not converted again. Converted sound alone is not kept.

### How fast it is

These were measured on 31 December 2026 with a trial build of FFmpeg, not with the one that comes with Crabaret, and without the server around it. A number above 1 means faster than the film plays. The films were 90 seconds long.

| Film | Made into | Galaxy A20e, inside HomeDroid | Laptop (Intel Core i5-8365U) |
| --- | --- | ---: | ---: |
| H.264, 1920x800 | 480p | 1.57 | 8.4 |
| H.264, 1920x1080 | 480p | 1.86 | 6.8 |
| HEVC 10 bit, 1920x800 | 480p | 1.23 | 6.0 |
| H.264, 1920x800 | 720p | 0.87, slower than the film | 3.6 |

Over ten and a half minutes the phone stayed at about 1.5 to 1.6 times for the first film at 480p, with nearly all of its processor busy. A whole film, and the heat that builds up over it, were not tried. **The released 0.7.1, inside HomeDroid on the same phone on 2 January 2027,** made 360p 2.4 times, 480p 1.8 times and 720p 1.07 times as fast as the film plays, so it marked 720p as too slow there and gave 480p instead. Those were 90-second films asked for by a script, with nobody watching. Your server's own numbers are in Settings.

## Where it works

| Server runs on | Converter |
| --- | --- |
| Linux, Intel or AMD | Included |
| Linux, ARM 64-bit, also in a container | Included |
| Windows 10 or 11, Intel or AMD | Included |
| The Crabaret Server app for Android | Not needed. The phone converts with its own video chip, see [Formats and conversion](formats.md#converting-on-a-phone) |

## Add it

This is only for a server that did not come with the converter: version 0.6.2 or older, or a program built without one. Versions 0.5.4 to 0.6.2 do not bring it, and the one they add converts only the sound. Settings then offers **Install**. You need to be an administrator, and the server needs the internet for this once.

1. Open **Settings, Converting films** in the web app.
2. Under **Converter (FFmpeg)**, press **Install**.
3. Wait until it says **Installed and working**.

The server downloads it from Crabaret's release pages on GitHub. From 0.7.1 it is [FFmpeg with x264](https://github.com/bee-zed/crabaret/releases/tag/ffmpeg-8.1.4-2): about 2.5 MB to download, 5 to 6.5 MB on disk. Versions 0.5.4 to 0.7.0 download the [older one without x264](https://github.com/bee-zed/crabaret/releases/tag/ffmpeg-8.1.4-1), which converts only sound: about 2 MB, 4 to 4.5 MB on disk. The server checks that the file is exactly the one it expects, converts a tiny film of its own as a test, and only then uses it. It is kept in the folder `addons/ffmpeg`, inside the server's data folder.

The switch **Convert while watching**, below the section, turns converting off and on. It is on to begin with.

**Free space.** Where only the sound is converted, the pieces of the film are kept in the server's data folder while somebody watches. The first viewer needs about 600 MB of free space there, and each further one about 400 MB more. Converted pictures go into the [cache](settings.md#cache-of-converted-films), which has limits of its own.

## What the section says

The words at the top of the section say what converting does on your server: the sound and the picture, or the sound only. When the FFmpeg in use cannot convert pictures, a line says why. Below them:

| It says | Meaning | Buttons |
| --- | --- | --- |
| Included with Crabaret. Working, version …. | The FFmpeg that came with the server is in use | **Test again** |
| Included with Crabaret. Working, version …. The downloaded one is kept but not used. | As above, and an earlier version had downloaded one | **Test again**, **Remove** |
| Not installed. Download about …, uses …. | There is no FFmpeg yet | **Install** |
| Downloading: …% | The file is on its way | |
| Checking that it works. | The test is running. It also runs when the server starts | |
| Installed and working. Version …. | The downloaded FFmpeg is in use | **Test again**, **Remove** |
| Using the FFmpeg already on this computer (version …). Nothing was downloaded. | The server found one on the computer, or you named one | **Install** (not if you named one), **Test again** |
| Using the FFmpeg named in the server's config file (version …). The downloaded one is kept and not used. | See [Use your own FFmpeg](#use-your-own-ffmpeg) | **Test again**, **Remove** |
| Using the FFmpeg already on this computer (version …). The downloaded one is kept but not used. | The downloaded one did not pass, for example after an update of the server | **Install**, **Test again**, **Remove** |
| It did not work: …. | The download or the test failed. The reason follows | **Install**, **Test again**, **Remove** |
| A download is not available for this system yet. | There is no build for this kind of computer. You can still [use your own FFmpeg](#use-your-own-ffmpeg) | |
| Not needed. The phone already converts films itself. | The server runs in the phone app | |

A button that cannot be used now may still be shown, but greyed out. A line that begins with **The server says:** tells you about something that went wrong while the converter keeps working.

Where pictures can be converted, **How fast this server converts pictures** lists each size that was measured, such as "480p: 1.6 times as fast as the film plays". A size that is too slow says so, and when it is tried again. **Forget these speeds** makes the server try every size again, for example after the computer was busy with something else. Before anything is measured, there is nothing to list.

## Remove it

The converter that came with the server is not removed. To stop converting, turn off **Convert while watching**. An FFmpeg that an earlier version downloaded stays in the data folder, unused, until you press **Remove**.

For a downloaded one in use: press **Remove** and confirm. The downloaded FFmpeg is deleted. Anyone who is watching a film converted with it is stopped. You can install it again later. If there is another FFmpeg on the computer, the server uses that one.

An FFmpeg that was on the computer already is not removed.

## Use your own FFmpeg

You can have the server use another FFmpeg than its own. It looks in this order, and takes the first that passes its test:

1. the program named by `ffmpegPath` in `config.json`
2. the one that came with the server, the file `crabaret-ffmpeg` beside the server's program. It is used only if it is unchanged
3. the downloaded one
4. `ffmpeg` on the computer's `PATH`, the list of folders where the system looks for programs

An FFmpeg is used only if it passes the server's test. It needs at least an AC3 decoder and an AAC encoder. To convert pictures it also needs the x264 encoder (`libx264`) and the `scale` filter, and a test conversion of a picture must work. Without them it converts only the sound. Some Linux systems ship one that cannot read Dolby Digital Plus (EAC3). AC3 and DTS films still play with it, and an EAC3 film says why it cannot. The included one reads it.

To name a program:

1. Stop the server.
2. Make a copy of `config.json`, in case something goes wrong.
3. Open `config.json` and find `"ffmpegPath":""`. It may be in the middle of a long line. Write the path between the last two quote marks, like this:

```
"ffmpegPath":"/usr/bin/ffmpeg"
```

4. Start the server again.

If there is no `ffmpegPath` in the file, add it just after the first `{`, with a comma after it: `"ffmpegPath":"/usr/bin/ffmpeg",`. The name must be in the file only once, or the server does not start. If there is no `config.json` yet, save any setting in the web app first, or make the file yourself with only this in it: `{"ffmpegPath":"/usr/bin/ffmpeg"}`.

If the file is not valid after your change, the server does not start and says in its log what is wrong and where. A path that cannot be run is passed over: the log says so, and the server goes on to the next FFmpeg in the order above.

Write the full path to the program itself, not to its folder. On Windows, write every backslash twice: `"C:\\ffmpeg\\bin\\ffmpeg.exe"`.

This can only be set in the file, not in the web app. That is on purpose: otherwise somebody who got hold of an administrator's sign-in could make the server run any program.

`config.json` is in the server's data folder:

| | Folder |
| --- | --- |
| Windows, installed | `%LOCALAPPDATA%\Crabaret Server` |
| Windows, unpacked from the zip | `data`, beside the program |
| Linux | `~/.local/share/crabaret` |
| Linux, as a service | `/var/lib/crabaret-server` |

The server looks for FFmpeg when it starts. If you install FFmpeg on the computer while the server runs, restart the server.

## What it cannot do

- **No video chips or graphics cards.** The processor does all the work.
- **MKV, MP4 and MOV films only.** Not films in pieces ([DASH and HLS](dash-hls.md)), and not [other files](formats.md#other-files).
- **Pictures from H.264 and HEVC only,** to 720p at most. See [Converting the picture](#converting-the-picture) for the rest that is left out.
- **Stereo only.** 5.1 sound is mixed down to two channels. Keeping 5.1 is planned for later.
- **It needs a player that can take the film in MP4 pieces** (HLS). Some apps cannot.
- **Converting only the sound needs an index of the film's keyframes,** the complete pictures from which playing can start. A film without one, or with keyframes very far apart, is converted whole where pictures can be converted, and refused where they cannot.

## If it does not work

### In Settings

These words follow **It did not work:** or **The server says:**.

| The server says | What to do |
| --- | --- |
| "the download could not be reached", "the download broke off" | Check that the server can reach the internet, then press **Install** again |
| "the download was not found", "the download was refused; try again later" | Try again later |
| "the download led to an address that is not allowed", "the download is larger than it should be", "the download is not what it should be", "the downloaded file does not unpack into what it should" | What arrived was not the expected file. Something on the way, such as a proxy, may have changed it. Try again later |
| "the server has too little free space for it", "it cannot be written here: …", "it cannot be put in its place: …" | Free some space, and check that the server may write in its data folder |
| "the downloaded FFmpeg does not work here: …" | The rest of the line says what failed. Please report it |
| "the included FFmpeg: it is not the FFmpeg that this version of the server was made for, so it is not used" | The file `crabaret-ffmpeg` beside the server was changed or comes from another version. Install the server again. Until then you can press **Install** |
| "the added FFmpeg: it has been changed since it was installed, so it is not used; install it again" | Press **Install** |
| "the added FFmpeg: it is from another version of this server; install it again" | A newer server expects a newer FFmpeg. Press **Install** |
| A path, then "it has no decoder for AC3 sound", "it has no AAC encoder", "it is not FFmpeg", "it cannot be started: …" or similar | That FFmpeg cannot be used. Press **Install**, or name another one |
| A path, then "it is not written as a full path" | Write the whole path in `ffmpegPath` |

A line that begins with **This FFmpeg cannot convert pictures** says why the FFmpeg in use converts only the sound: it has no x264, it cannot change the size of a picture, or its test with a picture did not work. The included FFmpeg can do all three. If another one is in use, take `ffmpegPath` out of `config.json`, or see [Use your own FFmpeg](#use-your-own-ffmpeg).

Two other messages can appear when you press a button: "The converter is busy. Try again in a moment." means that a download or test is still running. "It is not ours to remove: this FFmpeg was on the computer already." and "It is not removed: this FFmpeg came with the server." mean what they say.

### When a film does not play

When only the sound is in the way, the web app says "This browser cannot play the film's … sound, and this server could not convert it", followed by **The server says:** and the reason. In other cases the message is "This device cannot play …, and the server cannot convert it:" and the reason.

| Reason | What it means |
| --- | --- |
| "the converter is not installed; an administrator can add it in Settings" | The included one is missing. Install the server again, or [add one](#add-it) |
| "converting while watching is turned off in Settings" | Turn on **Convert while watching** |
| "it is still starting up: try again in a moment" | The server is still testing FFmpeg |
| "the FFmpeg on this computer cannot be used; the server's log says why" | See the section in Settings, or the [server's messages](troubleshooting.md#see-what-the-server-says) |
| "the FFmpeg on this computer cannot read its … sound", "… cannot read its … picture" | Another FFmpeg than the included one is in use. If `config.json` names one, take that line out |
| "it can only convert the sound of such a film: pictures are converted from H.264 and HEVC, not …" | The film's picture is of another kind. Try another browser or app |
| "it can only convert the sound here, not the picture, its size or this kind of file" | The FFmpeg in use cannot convert pictures, or the film is not one it can convert. See the section in Settings |
| "only MKV and MP4 files can be converted" | MOV files work too. Other kinds do not |
| "it has no picture" | There is no picture to play |
| "it has no index of keyframes that can be used", "its index of keyframes cannot be used", "its keyframes are too far apart to cut it into pieces" | Only where pictures cannot be converted: the film's index does not allow copying the picture. Another app may play the file as it is |
| "its keyframes are too far apart for its size: a piece would take too much memory" | The same |
| "the chosen sound is missing", "the chosen sound cannot be found in the file" | Choose another sound |
| "the server has too little free space" | See **Free space** under [Add it](#add-it) |

"The server is already converting for as many viewers as it can. Try again later." means that all places are taken: see [Converting the picture](#converting-the-picture).

A film that FFmpeg tried to convert and could not is not tried again until you press **Test again** or restart the server. The message then gives what FFmpeg said.

If a film starts and then stops, look at the [server's messages](troubleshooting.md#see-what-the-server-says). Lines about FFmpeg begin with "cannot convert the sound of the film" or "cannot convert while it is watched".

## Licence and source

The FFmpeg that is included, and the one that can be downloaded, is FFmpeg 8.1.4 with the x264 encoder. **Because of x264 the program is under the GNU General Public License, version 2 or later.** (Versions before 0.7.1 brought or downloaded a smaller one without x264, under the LGPL.) The server runs it as a program of its own. Crabaret builds it with only what this job needs. Its source code, that of x264, the build script and the licence texts are in the same [release](https://github.com/bee-zed/crabaret/releases/tag/ffmpeg-8.1.4-2) as the programs, and the settings section links there. [How it is built](../scripts/ffmpeg/README.md).

## What was tested

**Converting the picture** was tested on one Linux laptop, with a trial build of FFmpeg and test films that we made: in Chromium and Firefox, with jumps forward and back, and 120 seconds of playing without a stop. It was **not** tested on a phone, in HomeDroid, in Docker, on Windows or on ARM with the version described here, and not with HDR films, over whole long films, or with several viewers on a large computer.

**Converting the sound** was tested with an earlier, smaller FFmpeg of our own, downloaded, which was the same program as the one included then:

- Playing converted films in Chromium 159 and Firefox 162 on one Linux laptop, with test films that we made.
- A real installation from GitHub on that laptop.
- The programs for Linux on Intel or AMD, Linux on ARM and Windows were built and tried on GitHub's computers.
- Inside HomeDroid on one phone, a Galaxy A20e, in a test container: installing from GitHub (46 seconds), and playing in Chromium and Firefox on a laptop with jumps forwards and back. A 1080p film of ours at 12 Mbit/s played too; there the phone's Wi-Fi was the limit, not the converting. With the published image of 0.5.4 the same was tried with three small films, and also: the converter is still there after the container is restarted, **Test again** works, and **Remove** takes it away.

**Not tested** with it: the converter on a Windows computer used by a person, the converter in Docker on a computer or on a Raspberry Pi, three viewers at once on a phone, Safari, Google Chrome, Crabaret for Android, Dolby TrueHD in a browser, large real films, and how much memory three viewers take.
