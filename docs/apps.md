# Connect an app

[All pages](index.md)

## In a browser

Open the server's address, for example `http://server-address:16192`. The phone app shows it, with buttons to copy and share it. Nothing has to be installed.

## Crabaret for Android

An early app for watching on phones and tablets, about 3 MB. It needs Android 8 or newer.

[Download Crabaret for Android](https://github.com/bee-zed/crabaret/releases/latest)

It finds servers on your Wi-Fi, plays with the phone's own player, and tells the server what the phone can play. It has subtitles, choice of sound and quality, picture in picture, and the same single Settings.

What it can do:

- **Getting around.** Home, Libraries, Search and Favourites are at the bottom of an upright phone, and at the side of a wide window or a tablet. Your picture at the top opens Settings and signs you out. Hold a button to see its name.
- **Audio and subtitles are remembered**, for each person and film, on the server. The next episode follows, if it has the same language. Two switches in Settings turn this off.
- **Your own player.** Subtitles, audio, quality, turning and the lock are in view, and the rest is under **More**. Choose which ones and in what order in Settings, Playback, **Player buttons**. This belongs to the phone.
- **Jump.** Tap twice at the left or right of the film. More taps add up, and a sign says how far.
- **Direction of the picture.** A wide film opens sideways and a tall one upright. A button in the player turns the picture by hand. Another default can be chosen in Settings, Playback, and belongs to this phone, not to your account.
- **Full screen** shows the whole picture. "Zoom to fill", under **More** in the player, cuts off the edges.
- **When it ends.** The player says at what time the film will be over. Tap the length to see the time left instead.
- **Watched.** Mark a film, an episode, a season or a whole series on its page.
- **Home videos and music videos**, from version 0.6.0. You open these libraries folder by folder. **All videos** lists every video of the library. Long press a folder to mark all videos in it as watched. Search and Favourites have their own groups for videos and music videos. A folder cannot be made a favourite, and the next video does not start by itself. A mixed library is one list of films and series.
- **Identify**, for administrators, when a film or series got the wrong details.
- **Kept on the phone.** Home, your libraries and their pictures are kept, so that they open at once. While the server cannot be reached you can still look through them; a line at the top says so, with **Try again**, and nothing plays until the server is back. What is not used for 30 days is deleted, and signing out deletes all of it. The space for pictures and a **Clear** button are in Settings, under **Kept on this phone**.

It has no downloads, no casting, no layout for TVs, and speaks only English.

## The home screen

At the top are Continue watching, Next up, your favourites, the newest of each library, and "Because you watched". From 0.5.0 the server adds rows of its own below them, the same in the browser and in Crabaret for Android:

- **Top rated, not seen yet**
- **More Comedy** and the like: up to three genres, the ones you watch most
- **Released lately:** this year and last
- **From the 1990s:** one decade, another one each day
- **Under 90 minutes**
- **Watch again:** what you watched more than half a year ago, and favourites you have watched
- **Your favourites**, in the Android app
- **With** an actor or **Directed by** a director of whom you have much left to see

A row shows only when it has at least six films or series with a poster, so a small library has few of these rows. Home videos and music videos are not in them, except that favourite ones with a picture can be in **Your favourites**. They stay the same all day and change with what you watch. Press the name of a row to see all of it; "Under 90 minutes" and "Watch again" have no such list.

Apps made for Jellyfin do not show these rows.

## Apps made for Jellyfin

The server follows Jellyfin's API, so apps made for Jellyfin can connect. Choose to add a server, and pick the one that is found or type its address.

| App | State |
| --- | --- |
| Jellyfin for Android (phone) | Tested once, on 23 December 2026: it found the server, signed in, and played a film through MX Player. Films in DASH, and later versions of the server, were not tested in it |
| Playing in another app from there, such as MX Player | Works with MX Player. The link opens that one film for twelve hours, without a sign-in |
| Jellyfin for iPhone, TVs, Kodi and others | **Not tested.** Some may need something that this server does not have yet |

Parts for music, live TV, plugins or watching together stay empty, because the server has none of these.

## If an app does not find the server

Type the address. [Your network](network.md) explains why it may not be found.
