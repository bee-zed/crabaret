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
| Convert while watching | For films a player cannot play as they are. With the phone app: one viewer at a time, 720p at most. With the [converter](converter.md): the sound only for three viewers, or the picture too, to 720p or smaller, for one viewer at a time on up to 8 processor cores |
| Cache of converted films | From version 0.7.0. Keeps what was converted while somebody watched, so that it is not converted again: see below |
| Prepare films while charging | Makes a 720p version in advance. Off to begin with |
| Space, in GB | The most that prepared films may use. 10 GB to begin with. Two hours take about 2.4 GB |

Preparing films, and the space for them, work only with the phone app. **Convert while watching** also works on a computer or in a container, with the converter.

#### Cache of converted films

From version 0.7.0. When a film's picture is converted while somebody watches it, the converted pieces are kept. Watching the same part again in the same quality then needs no converting: the film starts sooner and the server has less work. Only the parts that were watched are kept, so ten minutes watched take the space of ten minutes.

The cache is filled by the phone app, and by the [converter](converter.md) on a computer, in a container or inside HomeDroid when it converts pictures. Where only the sound is converted, nothing is kept, because those pieces would be as large as the film itself. Nothing fills the cache on a server whose FFmpeg cannot convert pictures, as in older versions of Crabaret on a computer. The section says which your server is.

| Setting | Meaning |
| --- | --- |
| Most space for the cache, in GB | 5 GB to begin with. 0 turns the cache off. One minute at 720p takes up to about 20 MB, so 5 GB hold about four hours or more |
| Days to keep a film that nobody watches | 30 to begin with, counted from the last time any part of it was watched |
| Space always left free on the storage, in GB | 2 GB to begin with. The cache stores nothing that would leave less free |

The cache empties itself. A film that nobody watched for the set number of days goes. When the cache is full, the films watched longest ago go first, whole, to make room for new pieces. A film that somebody is watching is never removed for that; if there is still no room, the new pieces are simply not kept.

Below the settings is the list of cached films, each with its quality, its size and when it was last watched. **Keep** protects a film: it is never removed to make room and stays however long nobody watches it. **Remove** deletes its pieces. **Empty the cache** deletes all of them, also those of kept films. Your films themselves are never touched; what was removed is converted again when it is next watched.

When you replace a film's file with another one, its cached pieces are dropped, because they no longer fit.

## Where they are kept

In `config.json` in the server's data folder. The web app and the phone app both change this one file, and nothing is kept in two places.
