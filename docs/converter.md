# Converting sound with FFmpeg

[All pages](index.md)

Many films have Dolby or DTS sound, which most browsers cannot play. A server on a computer or in a container can convert that sound while you watch, with FFmpeg, a free program for video and sound. In Crabaret this is the **Converter (FFmpeg)**.

**After version 0.6.2, the Docker image and the packages for Windows and Linux bring it.** It is FFmpeg 8.1.4, under the LGPL, a small build that makes each download about 2 MB larger. Nothing needs to be installed. A newer FFmpeg comes with a new version of Crabaret. The Android apps do not use FFmpeg.

Versions 0.5.4 to 0.6.2 do not bring it: there an administrator [adds it](#add-it) once.

## What it does

- Only the **sound** is converted, to stereo AAC, a format that browsers know. The picture is copied as it is, so this is light work.
- It is used when a player cannot play Dolby Digital (AC3), Dolby Digital Plus (EAC3), DTS or Dolby TrueHD sound, or another sound that it does not know.
- It also helps when only the kind of file, such as MKV, is in the way. The sound is converted then too.
- You can choose a sound that is not the first one, also in a browser that can play only the first sound of a file.
- You can jump to any place in the film.
- Three people can watch converted films at once. People whose films play as they are do not count.

With the converter, the server does not quietly swap in another language for a sound that it can convert. If the film's usual sound cannot play, it converts that sound. It takes another one only if it is in the same language and plays as it is.

## Where it works

| Server runs on | Converter |
| --- | --- |
| Linux, Intel or AMD | Included |
| Linux, ARM 64-bit, also in a container | Included |
| Windows 10 or 11, Intel or AMD | Included |
| The Crabaret Server app for Android | Not needed. The phone converts with its own video chip, see [Formats and conversion](formats.md#converting-on-a-phone) |

## Add it

This is only for a server that did not come with the converter: version 0.6.2 or older, or a program built without one. Settings then offers **Install**. You need to be an administrator, and the server needs the internet for this once.

1. Open **Settings, Converting films** in the web app.
2. Under **Converter (FFmpeg)**, press **Install**.
3. Wait until it says **Installed and working**.

The server downloads about 2 MB from Crabaret's [release page on GitHub](https://github.com/bee-zed/crabaret/releases/tag/ffmpeg-8.1.4-1). On disk it takes about 4 to 4.5 MB. The server checks that the file is exactly the one it expects, converts a tiny film of its own as a test, and only then uses it. It is kept in the folder `addons/ffmpeg`, inside the server's data folder.

The switch **Convert while watching**, below the section, turns converting off and on. It is on to begin with.

**Free space.** While somebody watches, converted pieces of the film are kept for a while in the server's data folder. The first viewer needs about 600 MB of free space there, and each further one about 400 MB more.

## What the section says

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

An FFmpeg is used only if it passes the server's test. It needs at least an AC3 decoder and an AAC encoder. Some Linux systems ship one that cannot read Dolby Digital Plus (EAC3). AC3 and DTS films still play with it, and an EAC3 film says why it cannot. The included one reads it.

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

- **It does not change the picture.** It does not make a film smaller. If the browser cannot play the picture itself, for example HEVC in a browser without it, the film is still refused, and the message says so.
- **MKV, MP4 and MOV films only.** Not films in pieces ([DASH and HLS](dash-hls.md)), and not [other files](formats.md#other-files).
- **Stereo only.** 5.1 sound is mixed down to two channels. Keeping 5.1 is planned for later.
- **Three viewers at once.** A fourth is told that the server is already converting for as many viewers as it can.
- **The film needs an index of its keyframes,** the complete pictures from which playing can start. A film without one, or with keyframes very far apart, is refused.
- **It needs a player that can take the film in MP4 pieces** (HLS). Some apps cannot.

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

Two other messages can appear when you press a button: "The converter is busy. Try again in a moment." means that a download or test is still running. "It is not ours to remove: this FFmpeg was on the computer already." and "It is not removed: this FFmpeg came with the server." mean what they say.

### When a film does not play

When only the sound is in the way, the web app says "This browser cannot play the film's … sound, and this server could not convert it", followed by **The server says:** and the reason. In other cases the message is "This device cannot play …, and the server cannot convert it:" and the reason.

| Reason | What it means |
| --- | --- |
| "the converter is not installed; an administrator can add it in Settings" | The included one is missing. Install the server again, or [add one](#add-it) |
| "converting while watching is turned off in Settings" | Turn on **Convert while watching** |
| "it is still starting up: try again in a moment" | The server is still testing FFmpeg |
| "the FFmpeg on this computer cannot be used; the server's log says why" | See the section in Settings, or the [server's messages](troubleshooting.md#see-what-the-server-says) |
| "the FFmpeg on this computer cannot read its … sound" | Another FFmpeg than the included one is in use. If `config.json` names one, take that line out |
| "it can only convert the sound here, not the picture, its size or this kind of file" | Converting the sound would not be enough for this player |
| "only MKV and MP4 files can be converted" | MOV files work too. Other kinds do not |
| "it has no picture" | There is no picture to copy |
| "it has no index of keyframes that can be used", "its index of keyframes cannot be used", "its keyframes are too far apart to cut it into pieces" | The film's index does not allow it. Another app may play the file as it is |
| "its keyframes are too far apart for its size: a piece would take too much memory" | The same |
| "the chosen sound is missing", "the chosen sound cannot be found in the file" | Choose another sound |
| "the server has too little free space" | See **Free space** under [Add it](#add-it) |

"The server is already converting for as many viewers as it can. Try again later." means that all three places are taken.

If a film starts and then stops, look at the [server's messages](troubleshooting.md#see-what-the-server-says). Lines about FFmpeg begin with "cannot convert the sound of the film".

## Licence and source

The program that is included, and the one that can be downloaded, is FFmpeg 8.1.4, under the GNU Lesser General Public License, version 2.1 or later. Crabaret builds it with only what this job needs. Its source code, the build script and the licence texts are in the same [release](https://github.com/bee-zed/crabaret/releases/tag/ffmpeg-8.1.4-1) as the programs, and the settings section links there. [How it is built](../scripts/ffmpeg/README.md).

## What was tested

The tests below were made with a downloaded FFmpeg, which is the same program as the included one.

- Playing converted films in Chromium 159 and Firefox 162 on one Linux laptop, with test films that we made.
- A real installation from GitHub on that laptop.
- The programs for Linux on Intel or AMD, Linux on ARM and Windows were built and tried on GitHub's computers.
- Inside HomeDroid on one phone, a Galaxy A20e, in a test container: installing from GitHub (46 seconds), and playing in Chromium and Firefox on a laptop with jumps forwards and back. A 1080p film of ours at 12 Mbit/s played too; there the phone's Wi-Fi was the limit, not the converting. With the published image of 0.5.4 the same was tried with three small films, and also: the converter is still there after the container is restarted, **Test again** works, and **Remove** takes it away.

**Not tested:** the converter on a Windows computer used by a person, the converter in Docker on a computer or on a Raspberry Pi, three viewers at once on a phone, Safari, Google Chrome, Crabaret for Android, Dolby TrueHD in a browser, large real films, and how much memory three viewers take.
