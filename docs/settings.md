# Settings

[All pages](index.md)

There is one Settings, not two. Your own settings come first. The server's come after them, and only administrators see those. The phone app opens the same pages.

## For the server

### General

| Setting | Meaning |
| --- | --- |
| Server name | What people see when they look for this server |
| Port | The number at the end of the address, 16192 to begin with. A server that was set up before 0.4.2 keeps 8096. A new one needs a restart. In the container it is fixed |
| Let apps find this server | Apps on the same Wi-Fi find it without an address |
| Sign-in needed for video files | On to begin with. Turn it off only for a player that cannot sign in. Anyone on your network could then open files if they know the address |
| Look for updates once a day | On to begin with. Tells administrators when there is a newer version. [Privacy](privacy.md) says what GitHub sees. **Check now** looks at once |

### Users

See [Users and passwords](users.md).

### Libraries

The folders with your films, series and other videos, a button to look for new files, and the key for posters and descriptions. Each library has a [kind](kinds.md), which you choose when you add it.

**Posters and descriptions** come from The Movie Database, and only if you add your own free key. Nothing is looked up for home videos and music videos. Make an account at [themoviedb.org](https://www.themoviedb.org), open its Settings, then API, and copy the key. Once saved it is hidden, and you can only replace or remove it. [Privacy](privacy.md) says what is sent there.

**When a film or series got the wrong details**, open its page as an administrator, choose **More**, then **Identify**. In Crabaret for Android, **Identify** is a button on that page. Search by name, year, or its number at The Movie Database or IMDb, and pick the right one. Your choice stays, also after the next look for new files. For a series, seasons and episodes follow by themselves. What comes from an `.nfo` file or a picture in the folder is never replaced, and the page tells you what that is.

### Converting films

| Setting | Meaning |
| --- | --- |
| Converter (FFmpeg) | On a computer or in a container: shows and tests [the converter](converter.md), and adds or removes a downloaded one |
| Convert while watching | For films a player cannot play as they are. On a phone: one viewer at a time, 720p at most. With the converter: only the sound, three viewers |
| Prepare films while charging | Makes a 720p version in advance. Off to begin with |
| Space, in GB | The most that prepared films may use. 10 GB to begin with. Two hours take about 2.4 GB |

Preparing films, and the space for them, work only when the server runs on a phone. **Convert while watching** also works on a computer or in a container, with the converter.

## Where they are kept

In `config.json` in the server's data folder. The web app and the phone app both change this one file, and nothing is kept in two places.
