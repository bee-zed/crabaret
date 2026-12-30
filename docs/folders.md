# Folders and file names

[All pages](index.md)

Crabaret reads names the way Jellyfin and Kodi do. A library made for them should need no changes.

Give films and series a folder each, and add both in Settings, under Libraries. This page is about films and series. From version 0.6.0 a library can also hold home videos, music videos, or films and series mixed: see [Kinds of library](kinds.md).

A library may have several folders, for example films on the phone and more on a memory card. Under Libraries, press **Add a folder** on the library. What is in its folders shows as one library. A series that is in two folders of one library, under the same folder name, becomes one series. The same film in two folders shows twice.

While a memory card or drive is out, its films are not listed. Settings then says that the folder is empty or cannot be read. Put the card back and scan again: the films return, with your watch marks.

## Films

```
Films/
  Big Buck Bunny (2008)/
    Big Buck Bunny (2008).mp4
    poster.jpg
    backdrop.jpg
    Big Buck Bunny (2008).en.srt
  Sintel (2010).mkv
```

- Put the year in brackets after the title. It keeps films with the same name apart.
- A folder for each film is best, because pictures can then have short names. Films directly in the main folder work too.
- Words such as `1080p` or `BluRay` after the year are left out of the title.

### Blu-ray folders

A Blu-ray copied to a folder (the folder holds `BDMV`) shows as one film, named after its folder: `Films/Example Film (2019)/BDMV/…`. The server cannot join the pieces of a disc, so it plays the largest one, which on most discs is the film itself. On a disc that splits the film over several pieces you see only one of them.

A film on several discs shows once for each disc, as "Example Film - Disc 1" and "Example Film - Disc 2". Name the folders `Example Film (2019)/Disc 1` and `Disc 2`, or `Example Film (2019) Disc 1`. Jellyfin joins such discs into one film; Crabaret does not, so that every disc can be played.

A camcorder's card has the same folders (`AVCHD/BDMV/STREAM`). There every recording is listed.

DVD folders (`VIDEO_TS`) are not shown.

## Series

```
Series/
  Example Show (2019)/
    poster.jpg
    Season 01/
      Example Show S01E01 The Beginning.mkv
      Example Show S01E02.mkv
    Specials/
      Example Show S00E01.mkv
```

- `S01E02`, `s1e2` and `1x02` are all understood. `S01E01-E02` is one file with two episodes. What follows the number becomes the name of the episode.
- From 0.5.0, the other forms Jellyfin knows are read too: `01.mkv`, `04 - The Title.mkv`, `Episode 3`, `E05`, `Example Show - 12`. The season then comes from the folder. With these the file name stays the episode's name until a title is found online.
- A daily show named by date, `Example Show 2024-05-01.mkv`, is put in order by its day. It gets no title or picture from the internet, since those are looked up by episode number.
- Season folders: `Season 2`, `S02`, `Example Show Season 2`, and the word in other languages, such as `Staffel 2`, `Saison 2` or `Temporada 2`.
- `Specials` or `Season 00` holds extras that belong to no season.
- Use `S01E02` where you can. The other forms can be misread, as in Jellyfin: in a series folder, `Example Show 1080p.mkv` is taken for episode 1080.

## File types

`mp4`, `m4v`, `mkv`, `webm`, `mov`, `avi`, `ts`, `m2ts`, `mpg`, `mpeg`, `wmv`, `flv`, `ogv`, `3gp`, and films in pieces as `.m3u8` or `.mpd` ([DASH and HLS](dash-hls.md)). Being listed does not mean that every player can play it. See [Formats and conversion](formats.md).

## Pictures

| Picture | File name in the film's own folder |
| --- | --- |
| Poster | `poster`, `folder`, `cover` or `movie` |
| Wide background | `backdrop`, `fanart`, `background` or `art` |
| Title as a picture | `logo` or `clearlogo` |
| Wide card | `landscape` or `thumb` |

The end is `.jpg`, `.jpeg`, `.png` or `.webp`. When several films share a folder, put the film's file name in front: `Sintel (2010)-poster.jpg`. For an episode: `Example Show S01E01-thumb.jpg`.

While a picture loads, the web app and Crabaret for Android show its colours as a blur. The server makes these blurs for `.jpg` and `.png` pictures after it has looked for new files, one picture at a time, so on a phone a large library takes some minutes. `.webp` pictures get none.

## Descriptions

`.nfo` files as Kodi writes them are read: title, year, plot, genres, people, rating and more. For a film, use the film's file name or `movie.nfo`. For a series, `tvshow.nfo`. For a season, `season.nfo` in the season's folder.

Names, pictures and `.nfo` files beside your films always win over what is found online.

## Subtitles

Put `.srt` or `.vtt` files beside the film, with the same name and then the language: `Sintel (2010).en.srt`. Add `.forced` for subtitles that show only foreign speech.

## What is left out

- Files and folders whose name begins with a dot
- A folder that holds a file called `.ignore`
- Trailers and samples: files whose names end in `-trailer`, `-sample`, `-featurette`, `-behindthescenes`, `-deleted`, `-interview`, `-scene` or `-short`
- Folders for extras, below the top of a library: `Extras`, `Extra`, `Trailers`, `Featurettes`, `Behind The Scenes`, `Deleted Scenes`, `Interviews`, `Scenes`, `Shorts`, `Samples`, `Other`, `Clips`, `Theme-music` and `Backdrops`. From 0.6.0, a folder with one of these names **directly** in a library's folder is shown, and `Extra` and `Clips` further down are left out
- From 0.5.0, the folders Jellyfin leaves out too: recycle bins (`$RECYCLE.BIN`, `#recycle`, `@Recycle`), folders a NAS makes for itself (`@eaDir`, `.snapshot`, `lost+found`, `System Volume Information`), and folders called `metadata`, `subs`, `sample`, `extrafanart` or `extrathumbs`
- Files called `sample.mkv` or ending in `.sample.mkv`. A film such as `Sample People (2000).mkv` is listed
- Links to folders. Links to single files are followed

## When something new does not appear

The server does not watch the folders all the time. It looks when it starts, when you change the libraries, and when you ask for a scan in Settings, under Libraries.
