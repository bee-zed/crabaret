# Troubleshooting

[All pages](index.md)

## The page does not open

- Is the server running? The phone app says so at the top. In a container, look at `docker ps`.
- Are both devices on the same network? A guest Wi-Fi often keeps devices apart.
- Does the address begin with `http://`, not `https://`? There is no HTTPS yet.
- Did the address change? Compare it with the one in the phone app.

## The port is already used

Another program has the server's port. New servers use 16192. Servers set up before 0.4.2 use 8096, the same as Jellyfin. Stop the other program, or change the port: on a phone under Phone options, on a computer with `--port`, in a container with `-p 9000:16192`.

## The library is empty

- The library must be of the right kind for what is in its folders. See [Kinds of library](kinds.md).
- The server must be allowed to read it. On a phone, look at Phone options, Permissions. In a container, see the notes on user 1000 and on SELinux in [Docker](install-docker.md).
- Series need a folder for each series inside the folder you chose.
- Look for new files in Settings, under Libraries.

## My home videos have no pictures

This version makes no picture from a video. Put a picture beside each file, with the same name, for example `clip 001.jpg` for `clip 001.mp4`, and scan again. Music videos are the same. See [Kinds of library](kinds.md#no-picture-is-made-from-the-video).

## My series shows up as films in a mixed library

In a **Mixed movies and shows** library, a folder is a series only if it lies directly in the library's folder and holds a season folder such as `Season 1`, or a file called `tvshow.nfo`. Folders called only `1`, `2` or `Specials` are not enough. Rename the season folder, or add `tvshow.nfo`, and scan again. See [Mixed movies and shows](kinds.md#mixed-movies-and-shows).

## A video is missing

Folders such as `Extras` or `Clips` below the top of a library are left out, and so are files whose names end in words such as `-short` or `-scene`. Photos are not shown. See [What is left out](folders.md#what-is-left-out).

## A film does not play

The message names the part your player cannot play, such as the picture or the sound, and says why the server could not convert it.

- "the converter is not installed; an administrator can add it in Settings": a computer or a container converts with [the converter](converter.md). It is missing: install the server again, or [add one](converter.md#add-it).
- "it can only convert the sound here, not the picture, its size or this kind of file": the FFmpeg in use cannot convert pictures, or not this film. **Settings, Converting films** says which. Try another browser or app.
- "it can only convert the sound of such a film: pictures are converted from H.264 and HEVC, not …": the film's picture is of another kind, such as AV1 or MPEG-2. Try another browser or app.
- "converting while watching is turned off in Settings": turn on **Convert while watching** under Converting films.
- More reasons about the converter: see [Converting films with FFmpeg](converter.md#if-it-does-not-work).
- "the phone that runs the server has no decoder for EAC3 sound": that phone cannot read this sound. Another app may play the film as it is, for example Crabaret for Android.
- "does not find the … sound in this file" or "does not start on the phone that runs the server": the server's messages say what the phone saw. Please report it.
- "10-bit and HDR films cannot be converted yet", from the phone app: try another player that knows the format.
- Others are watching converted films. The phone app converts for one viewer at a time. The converter converts a picture for one viewer at a time on up to 8 processor cores, two on up to 16, and sound only for three. A place becomes free about a minute after somebody leaves.
- A converted film stops and waits: the server may be too slow. **Settings, Converting films** lists how fast it converts on a computer or in a container. Choose a lower quality in the player, or see [Converting the picture](converter.md#converting-the-picture).
- A film in pieces: see [DASH and HLS](dash-hls.md).

- "the server cannot read this kind of file": see [Other files](formats.md#other-files).
- "This device can only play the first sound of a film": choose the first sound, or watch in the Crabaret app.
- "This film's sound cannot be played here", in Crabaret for Android: the film plays without sound. Press **Open in another app**.
- "This film's file is damaged or incomplete", in Crabaret for Android: the file ends too soon or part of it cannot be read. Copy it to the server again.

Try another browser or app too. What can be played depends on the player.

## "Too many attempts to sign in"

Wait as long as the message says. See [Users and passwords](users.md#too-many-wrong-passwords).

## The phone stops the server

- Allow Crabaret Server to run in the background, under Phone options, Permissions.
- Many makers have a battery saver of their own. Look in Android's Settings for it.
- "Paused: the phone is too hot" means that the phone has reached the heat limit, 45 °C as installed. The message shows the reading and the limit. It goes on 4 °C below the limit. If your phone reads its heat wrongly, choose a higher limit or switch it off under Phone options, Heat limit.
- With Run only while charging on, it stops when unplugged. That is meant so.

## No posters

Without a key, only pictures beside your films are shown. See [Settings](settings.md). A title without a year may be mistaken for another, so add the year to the name.

## See what the server says

| Where | How |
| --- | --- |
| Phone | Phone options, then Messages |
| Computer | The file `server.log` in the [data folder](install-computer.md#where-your-settings-are) |
| Linux, as a service | `journalctl -u crabaret-server` |
| Container | `docker logs crabaret` |
| systemd | `journalctl --user -u crabaret` |

Before you send messages to anybody, remove names and addresses.
