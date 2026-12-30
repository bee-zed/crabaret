# Kinds of library

[All pages](index.md)

A library is a set of folders that hold one kind of thing. The kind decides how the server reads the files. From version 0.6.0 there are five:

| Kind | For | Looked up online |
| --- | --- | --- |
| **Movies** | Films | Yes, with your key |
| **Shows** | Series with seasons and episodes | Yes, with your key |
| **Home videos** | Your own recordings | No |
| **Music videos** | Music videos | No |
| **Mixed movies and shows** | Films and series in the same folder | Yes, with your key |

You choose the kind when you add the library, in Settings, under Libraries, **Add a folder**. The key for posters and descriptions is explained under [Settings](settings.md#libraries).

## Movies

Every video is a film. Extras are left out. A folder for each film is best. Names, pictures, descriptions and subtitles are explained in [Folders and file names](folders.md#films).

```
Films/
  Big Buck Bunny (2008)/
    Big Buck Bunny (2008).mp4
    poster.jpg
  Sintel (2010).mkv
```

Each of the two becomes one film.

## Shows

Each folder is a series. Its seasons and episodes are read from the folder and file names. See [Series](folders.md#series).

```
Series/
  Example Show (2019)/
    Season 01/
      Example Show S01E01.mkv
      Example Show S01E02.mkv
```

This becomes one series with one season and two episodes.

## Home videos

For what you filmed yourself. The library looks like your folders: you open them one by one. In the web app that is the tab **Folders**; the tab **Videos** lists every video without the folders. The tabs **Photos** and **Photo albums** are there as in Jellyfin and stay empty.

```
Home videos/
  2019/
    Summer/
      clip 001.mp4
      clip 001.en.srt
      clip 002.mkv
    Birthday_part1.mp4
    Birthday_part2.mp4
  Named/
    a.mp4
    a.nfo
    a-poster.jpg
```

| In the folder | What it becomes |
| --- | --- |
| A folder | A folder, also when it holds one video or none |
| A video file | A video |
| `clip 001.en.srt` | English subtitles of `clip 001` |
| Photos and other files | Not shown |

- **Name:** the file name without its ending, as it is. Nothing is cut off, and no year is taken from it. A title in the `.nfo` file of the same name (`a.nfo` for `a.mp4`) replaces it.
- **Date:** from the `.nfo` file. Without one, from a date stored inside an MP4, MOV or MKV file: first a date tag, then the day the file was made. Other kinds of file give no date.
- **Description:** from the `.nfo` file.
- **Pictures:** files beside the videos. See [No picture](#no-picture-is-made-from-the-video).

Nothing is looked up on the internet.

## Music videos

```
Music videos/
  Artist A/
    First Album/
      Song Two.mkv
      Song Two.nfo
    Song One.mp4
  Artist B/
    Artist B - One.mp4
    Artist B - Two.mp4
  Single/
    Single.mp4
    poster.jpg
  Loose Song.mp4
```

| In the folder | What it becomes |
| --- | --- |
| A video file | A music video |
| A folder with exactly one video and no folder of its own, such as `Single` and `First Album` | Not shown. The video takes its place and keeps its file name. The folder's picture goes with it |
| Any other folder, such as `Artist A` and `Artist B` | A folder |

A folder of extras inside does not count as "a folder of its own".

- **Name:** the file name without its ending. A title in the `.nfo` file of the same name replaces it. A title stored inside the video file is not used.
- **Year:** read from the file name, as in `Song (1999).mp4`, `Song.1999.mp4` or `Prince - 1999.mp4`. When the file name has none and the video is the only one in its folder, the folder's name is read. A year in the `.nfo` file wins over the name, and the name wins over a date stored inside the file. The name that is shown keeps the year. A number from 1900 to 2099 after the name is taken as the year even when it is not one: `Song 1920x1080.mp4` gets 1920, as in Jellyfin. A name that is only a year or begins with one gives none, and neither does a full date such as `Song 2019-07-14.mp4`.
- **Artist and album:** first from the `.nfo` file of the same name, then from tags inside the file. Tags are read from MP4, MOV and MKV files only. The folder name and the file name give no artist and no album.
- **Date:** as for home videos.
- **Pictures:** files beside the videos.

In the `.nfo` file, write one `<artist>` line for each artist, and `<album>` for the album. In a tag, several artists can be separated, for example by `;`. A few names with a `/` in them, such as AC/DC, are kept whole.

There are no pages for artists, and music videos are not grouped by artist or album. Search finds a music video by its name, not by its artist. Nothing is looked up on the internet.

## Mixed movies and shows

For folders where films and series lie together.

```
Mixed/
  Film (2001)/
    Film (2001).mp4
  Loose Film (2002).mkv
  Show With Seasons/
    Season 01/
      Show With Seasons S01E01.mkv
    Season 02/
      Show With Seasons S02E01.mkv
  Show With Nfo/
    tvshow.nfo
    S01E01.mkv
```

The server decides for each folder that lies **directly** in the library's folder:

| The folder | What it becomes |
| --- | --- |
| Holds a file called `tvshow.nfo` | A series |
| Holds a season folder, such as `Season 1`, `S02` or `2. Staffel` | A series |
| Anything else | Read as in a Movies library: its videos are films |

Here the two folders with `Show` in their names become series. `Film (2001)` and `Loose Film` become films. Names, pictures, descriptions and lookups are as for films and series.

**Check your series.** Folders called only `1`, `2` or `Specials` are not enough here. File names such as `S01E01` are not enough either. A show like that appears as separate films. Rename a season folder to `Season 1`, or put a file called `tvshow.nfo` in the show's folder. An empty file of that name is enough. Then scan again.

**Do not put a folder of series one level down.** If you add a folder that holds `Films` and `Series`, the series inside `Series` are not found, and their episodes become films. Add the two folders to the library one by one instead, with **Add a folder** on the library.

## Things to know

### No picture is made from the video

In this version the server takes no picture out of a video, neither a frame nor a picture stored in the file. A home video or music video without a picture file shows a placeholder with its name. To give it a picture, put one beside it:

| Picture for | File names, for a video `clip 001.mp4` |
| --- | --- |
| A video | `clip 001`, `clip 001-poster`, `clip 001-folder`, `clip 001-cover`, `clip 001-default` or `clip 001-movie` |
| A video that is the only one in its folder | Also `poster`, `folder`, `cover`, `default` or `movie`. Not for videos directly in the library's folder |
| A folder | Inside it: the folder's own name, `poster`, `folder`, `cover` or `default` |

The ending is `.jpg`, `.jpeg`, `.png` or `.webp`. On the home screen videos have wide cards, so a wide picture fits best. An upright one is cut at the top and bottom. In a folder where hardly any video has a picture, the web app shows square cards with the names on them.

### Short videos start again from the beginning

A video shorter than five minutes keeps no place to continue from. If you stop between 5 % and 90 % of it, it is marked as watched. The same is true for short films, and Jellyfin does the same.

### Folders for extras are left out

Below the top of a library, folders with these names are not shown, in every kind of library: `Extras`, `Extra`, `Trailers`, `Featurettes`, `Behind The Scenes`, `Deleted Scenes`, `Interviews`, `Scenes`, `Shorts`, `Samples`, `Other`, `Clips`, `Theme-music` and `Backdrops`. Capitals do not matter. A folder with one of these names **directly** in the library's folder is shown.

Some files are left out by their names too: names ending in `-trailer`, `-sample`, `-featurette`, `-behindthescenes`, `-deleted`, `-interview`, `-scene` or `-short`. So a home video called `Beach-short.mp4` does not appear. Rename it. The [full list of what is left out](folders.md#what-is-left-out) has more.

### Files in several parts are not joined

`Birthday_part1.mp4` and `Birthday_part2.mp4` are two videos. Two versions of one song or film are listed separately too.

### Photos are not shown

In a home videos or music videos library, a folder that holds only photos looks empty. A folder with no video in it is still shown, and counts as watched.

### Deep folders

In home videos and music videos libraries, folders are listed six levels deep. A folder at the sixth level shows its videos, but not its folders.

### Discs

A Blu-ray folder is one video. For a camcorder's card, every recording is listed. DVD folders (`VIDEO_TS`) cannot be played. In a home videos library they look like empty folders.

### Changing the kind of a library

The kind cannot be changed. Remove the library and add its folders again with the new kind. Your files are not touched.

- Watched marks, favourites and the place where you stopped stay only if a file is still listed as the same sort of thing. A film stays a film when a Movies library becomes a mixed one. A film that becomes a home video or a music video starts without them.
- People who see only some folders must get the new library chosen for them again. See [Choose what somebody sees](users.md#choose-what-somebody-sees).

## Where they appear

New home videos and music videos appear in the newest of their library and in Continue watching. They are found by search and can be favourites. They are left out of the rows that the server makes from what it knows about films and series; see [The home screen](apps.md#the-home-screen). In the web app, favourite videos have a row of their own on Home, below the favourite films and series.

## What was tested

- The server's automatic tests, and a check script that reads three test folders made from our own clips: one with home videos, one with music videos and one mixed.
- Lookups and **Identify** in a mixed library, with a stand-in for The Movie Database.
- An update from 0.5.4: sign-in, two users, films, series, watched marks and libraries stayed, and a home videos library could be added.
- The web app, in Chromium without a visible window on one Linux laptop, against a server with those three test folders: every tab of the three kinds of library at two widths, folders opened to the deepest one and back, the page of a home video and of a music video, a few seconds of playing each, watched and favourite marks, search, the rows on Home, and adding libraries of the new kinds. The pictures of the screen were looked at as reduced sheets, several to a sheet.
- Crabaret Server and the Crabaret app on a Galaxy A20e with Android 11, as test copies beside the real apps, with the same three test folders and four test films. First the app was updated from 0.5.4 and then the server: sign-in, watched marks, a favourite and the place where a film was stopped stayed. The server made of the three folders what was expected, and its first screen counted the videos. In the app: the libraries, folders three deep, **All videos**, marking a folder with Undo, the pages of a video and of a music video, Home, Search and Favourites, most of them dark and light, upright and sideways. One home video and one music video were played. All of it was judged from pictures of the screen.

**Not tested:** nothing was compared with a running Jellyfin (its behaviour was read from its source code), files made by other programs than FFmpeg, large libraries, how long it takes to read a large library again after the update, Windows, and a drive that is pulled out. Two things on this page come from reading the code and were never tried: DVD folders looking like empty folders, and what happens to watched marks when you change the kind of a library. In the web app: no other browser than Chromium, no phone or television layout, subtitles of a home video, and the orders by rating, because the test videos have none.
On the phone: the sound of these videos, their subtitles and sound tracks, long file names, large letters, **Open in another app**, and the guess of a kind from a folder's name.

**Corrected in 0.6.1:** with the phone sideways, the page of a video now shows its whole picture in a box beside the name, and in the light theme the clock at the top can be read. The search box says "Films, series and videos". In the web app the **Folders** tab lists the folders first, as the app does. These were looked at again on the Galaxy A20e and in Chromium; the video page on a tablet or in a wide window was not.
