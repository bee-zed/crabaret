# Versions that fit together

[All pages](index.md)

The server and the apps are updated separately, so they can have different versions. Usually that is fine. From version 0.3.0 the Crabaret app for Android checks it for you.

## What the app may tell you

| Message | What it means | What to do |
| --- | --- | --- |
| Nothing | They fit. Different version numbers alone are no problem | Nothing |
| The server is older than the app | Films play, but some newer things are missing | Update the server when it suits you |
| They do not fit | The app could behave wrongly with this server | Update the older one. Until then, use the web version |

Crabaret for Android from 0.6.0 says to a server from before 0.6.0, once, that the server is older than the app and that some things are missing: these are the new [kinds of library](kinds.md).

**The web version** always fits, because it comes from the server itself. The app can open it for you. It has no swiping for brightness and volume, no sound with the screen off, and no picture subtitles from Blu-ray and DVD.

## Update

Install the newer version over the old one. Settings, users and progress stay. All files are on the [releases page](https://github.com/bee-zed/crabaret/releases/latest).

- **Server on a phone:** in the Crabaret Server app on that phone. See [Install on a phone](install-phone.md).
- **Server on a computer:** [Install on Windows or Linux](install-computer.md)
- **Server in a container:** [Install with Docker or Podman](install-docker.md)

Do not go back to an older server. Version 0.1.0, for example, does not know folder limits and would ignore them. A server from before 0.6.0 would read a home videos, music videos or mixed library as films.

## How it is decided

Besides its version, the server has a whole number, `Api`, that goes up only when apps would notice a change. It also says which is the oldest app it still serves, `OldestApi`. The app knows the number it was made for, and the oldest server it can work with.

| Server | `Api` | `OldestApi` |
| --- | --- | --- |
| 0.2.0 | 1, taken for granted since this version does not say | 1 |
| 0.3.0 to 0.5.4 | 2 | 1 |
| 0.6.0 and 0.6.1 | 3 | 1 |

Anybody can read them at `http://server-address:16192/Crabaret/Version`.

## Jellyfin servers

The Crabaret app also works with [Jellyfin](https://jellyfin.org) servers. These have no such number, so nothing is checked. Settings that only Crabaret has are left out.

Crabaret's server follows the API of Jellyfin 12.4, and tells apps made for Jellyfin that version. It is not the version of Crabaret.
