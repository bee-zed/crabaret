# Start here

Crabaret has a **server**, which holds your films, series and other videos, and **apps**, which play them. The server runs on one device that stays on. You watch from any other device on the same home network.

## Which way to install?

| You have | Use | Converts films |
| --- | --- | --- |
| An Android phone you no longer use | [The phone app](install-phone.md) | Yes, with the phone's video chip |
| A Windows or Linux computer that is often on | [The program for computers](install-computer.md) | Yes, with the [converter](converter.md), on the processor |
| An Android phone that should run other services too | [HomeDroid](install-homedroid.md) | Yes, with the [converter](converter.md), on the processor |
| A computer or home server with Docker or Podman | [The container](install-docker.md) | Yes, with the [converter](converter.md), on the processor |

Converting matters when a player cannot play a film as it is. [Formats and conversion](formats.md) says which films that concerns.

## What you need

- For the phone: Android 8 or newer. It was tested on two Galaxy phones, an A20e and an S20 FE. Other phones may work, but nobody has checked.
- For a computer: 64-bit Windows 10 or 11 on Intel or AMD, or 64-bit Linux on Intel, AMD or ARM. The container image has been tried on Intel, AMD and ARM, but not on a Raspberry Pi.
- Films, series or other videos as files in folders. Crabaret does not come with any, and does not help you find them.
- A home network. There is no HTTPS yet, so keep the server at home. See [Your network](network.md).

## The first ten minutes

1. Install the server in one of the ways above.
2. Create your user. The first user is the administrator.
3. [Put your films in folders](folders.md) and add the folders in Settings, under Libraries.
4. Open the server's address in a browser on another device, for example `http://server-address:16192`.
5. [Connect an app](apps.md), if you prefer one to the browser.

> Crabaret is at version 0.7.1. 


## All pages

- [Install on a phone](install-phone.md): Turn an Android phone into the server with the Crabaret Server app.
- [Install on Windows or Linux](install-computer.md): Packages that you double-click, how to stop the server, and the warnings Windows shows.
- [Install with Docker or Podman](install-docker.md): A small image with the server and the web app, for one command or a compose file.
- [Run Crabaret inside HomeDroid](install-homedroid.md): For a phone that should run other services too. HomeDroid runs Crabaret as a custom container, beside them.
- [Linux by hand](install-linux.md): Run the server program by hand, or as a service that starts with the computer.
- [Folders and file names](folders.md): How to name films, series, pictures and subtitles so that they are recognised.
- [Kinds of library](kinds.md): Movies, shows, home videos, music videos and mixed libraries, and how their files should lie.
- [Users and passwords](users.md): Add people, choose what they see, and change passwords.
- [Settings](settings.md): One list with your own settings first and the server's after them.
- [Formats and conversion](formats.md): When a film plays as it is, when it is converted, and what cannot be converted.
- [Converting films with FFmpeg](converter.md): For computers and containers, so that films play that a player cannot take as they are.
- [DASH and HLS films](dash-hls.md): Films that are already cut into pieces, in one or more sizes.
- [Connect an app](apps.md): The browser, Crabaret for Android, and apps made for Jellyfin.
- [Versions that fit together](versions.md): What it means when an app and a server do not fit, and what to do about it.
- [Your network](network.md): Addresses, how apps find the server, and why it should stay at home.
- [Troubleshooting](troubleshooting.md): What to check when something does not work.
- [Building from source](building.md): What you need, and the commands for the server, the web app and both Android apps.
- [Privacy](privacy.md): What the server keeps, what leaves your home, and what does not.
