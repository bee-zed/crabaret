# Install on Windows or Linux

[All pages](index.md)

For Windows 10 or 11 (64-bit Intel or AMD) and for Linux (64-bit Intel, AMD or ARM, such as a Raspberry Pi with a 64-bit system).

Files are sent as they are where the player knows them. Otherwise the [converter](converter.md) converts them while you watch: the sound only where that is enough, so that browsers can play Dolby and DTS films, or the picture too, to 720p or smaller. Converting a picture is heavy work for the processor. The packages bring the converter (FFmpeg 8.1.4 with x264, under the GPL, version 2 or later, about 3 MB of the download), and nothing needs to be installed. From 0.5.4 to 0.6.2 an administrator adds it in Settings, and there it converts only the sound. See also [Formats and conversion](formats.md).

[Download the files](https://github.com/bee-zed/crabaret/releases/latest)

## Which file?

| You have | File | What it does |
| --- | --- | --- |
| Windows | `windows-x64-setup.exe` | Installs for you alone, without administrator rights |
| Windows, nothing to install | `windows-x64.zip` | Unpack and start. Everything stays in that folder |
| Any Linux | `.AppImage` | One file. Make it executable, then double-click |
| Debian, Ubuntu, Mint, Raspberry Pi OS | `.deb` | In the list of apps, and can run as a service |
| Fedora, openSUSE and similar | `.rpm` | The same |
| Any Linux, by hand | `.tar.gz` | Unpack and start |

## First start

Start it, and your browser opens. Create your user, then add your folders under Settings, Libraries. Other devices at home open `http://server-address:16192`, with the address of this computer.

Only the browser that the program itself opened can create the first user.

## Stop it

- **Windows:** right-click the blue icon near the clock, perhaps behind the small arrow, then "Stop the server". "Stop Crabaret Server" in the start menu does the same.
- **Linux:** it runs while its small window is open. In a terminal, use Ctrl+C or `crabaret-server --stop`.

## Windows will warn you

- **"Windows protected your PC".** The files are not signed, because a certificate costs money every year. Windows warns about unsigned programs that few people have downloaded. "More info", then "Run anyway" starts it.
- **The firewall.** Windows may ask whether the program may use the network. Allow private networks, or your other devices cannot reach the server. An account without administrator rights cannot allow it.

## As a service on Linux

The `.deb` and `.rpm` packages can run the server also when nobody is signed in. This is the way for a computer without a screen. They do not turn it on by themselves:

```
sudo crabaret-server --add-user anna
sudo systemctl enable --now crabaret-server
```

The service runs as its own user, and reads only what everybody on the computer may read. To use films in your home folder, follow `/usr/share/doc/crabaret-server/README`.

## Where your settings are

| | Folder |
| --- | --- |
| Windows, installed | `%LOCALAPPDATA%\Crabaret Server` |
| Windows, unpacked from the zip | `data`, beside the program |
| Linux | `~/.local/share/crabaret` |
| Linux, as a service | `/var/lib/crabaret-server` |

To make a backup, stop the server and copy the folder. Your films are only read, never changed.

## Update or remove it

Install the newer version over the old one. The settings stay. When you remove it on Windows, you are asked whether to delete the settings too. On Linux they stay until you delete the folder.

## What was tested

By automatic tests on 25 December 2026: installing, the first user, adding folders, playing and removing. Updating was tried with the Windows installer and the `.deb` only.

- **Windows:** on Windows Server 2022, which has much in common with Windows 10. Nobody has tried it on a Windows 10 or 11 computer yet.
- **Linux, Intel and AMD:** Debian 10 and 13, Ubuntu 16.04, 24.04 and 26.04, CentOS 7, Fedora 43 and Alpine 3.23.
- **Linux, ARM:** Debian 10 and 12, Ubuntu 18.04 and 24.04, Fedora 43, on a server. Not on a Raspberry Pi.
