# Run Crabaret inside HomeDroid

[All pages](index.md)

[HomeDroid](https://github.com/sudiptacmd/homedroid) is an app that turns an Android phone into a small home server, with several services side by side. It is made by someone else, not by the Crabaret project. From version 2 it can run other programs as custom containers, and Crabaret can be one of them.

## Which should you use?

| You want | Use |
| --- | --- |
| Only your films and series | [The Crabaret Server app](install-phone.md). It is simpler |
| Films converted when a player cannot play them | [The Crabaret Server app](install-phone.md) converts with the phone's video chip. In HomeDroid, [the converter](converter.md) does it on the processor, which is heavy work for a phone |
| Other services on the same phone as well | HomeDroid, as described here |

## What you need

We tried this on a Galaxy A20e with Android 11, with HomeDroid 2.1.0 and Crabaret 0.4.2 to 0.4.4. A second phone, a Huawei Mate 9, was set up by hand with this guide, with films on its internal storage, and works. The names of buttons and fields are from that version of HomeDroid and may differ a little in yours.

- A 64-bit ARM phone, as most newer phones are, with HomeDroid 2 or newer. See HomeDroid's own page for how to install it.
- A computer or another device on the same home network, with a web browser.

## Before you begin

- Crabaret in HomeDroid is a new, separate server. Users and progress from the Crabaret Server app do not come with it. Your films can stay where they are.
- If the Crabaret Server app runs on the same phone, stop it, or make sure that it uses another port. New installs of both use 16192.
- The phone needs internet for the install. It downloads about 34 MB.

## Add Crabaret

1. On the phone, open HomeDroid and start the server. The app shows the address of its dashboard, which ends in `:8800`, and the dashboard password.
2. Open that address in a browser and sign in with the password.
3. Open **Modules** and choose to add a custom container.
4. Open **Import from docker run or docker-compose.yml** and paste this one line:

```
docker run -d --name crabaret -p 16192:16192 -e MODULE_ROOTS=/storage -v data:/data ghcr.io/bee-zed/crabaret:0.7.1 --allow-set-up
```

5. The line fills in the form **Add custom container**. In the field **Library folder (optional)**, type `/media`. Check that **Persistent folders** says `data:/data` and **Environment variables** says `MODULE_ROOTS=/storage`.
6. Press **Save & install**, and wait until Crabaret shows as running.

## Create your user

Do this right after installing. Until there is a user, anyone on your network could create it.

1. In a browser, open `http://phone-address:16192`. Use the same address as for the dashboard, with 16192 in place of 8800.
2. Fill in a username and a password, and press **Set up this server**. This user is the administrator. The `--allow-set-up` at the end of the line allows this only while there is no administrator. You can leave it there.

## Let Crabaret see your films

This is done on the phone itself.

1. In the HomeDroid app, open **Apps** and find the card of Crabaret.
2. Beside the library, which is inside the app to begin with, press **Change**. Choose the storage that holds your films: the internal shared storage, or a memory card if one is listed.
3. HomeDroid asks for **Access to files**. Allow it. Without it, Crabaret cannot see your films.

## Add your films

Open **Settings**, **Libraries** in Crabaret, and add a folder. Crabaret shows the folders of the phone, starting at `/storage`. Choose the folder with your films:

- **Films that stay where they are.** The internal storage is `/storage/emulated/0`. A folder such as `Movies` is inside it.
- **Films in HomeDroid's folder.** HomeDroid made the folder `Homedroid/custom-crabaret` on the storage you chose. You can move films there, and choose that folder.

We tested the list of folders with a script: it showed `emulated`, then `0`, then the folders of the internal storage, and a folder chosen by its full path was scanned and played. We have not yet clicked through the list in the browser.

**If you cannot reach your films this way,** remove Crabaret in HomeDroid and add it again, this time without `-e MODULE_ROOTS=/storage` in the line. Then Crabaret offers only one folder, `/media`. That is HomeDroid's folder `Homedroid/custom-crabaret`, so move your films there.

[Folders and names](folders.md) says how to name films and series.

## What works, and what does not

- A film on the internal shared storage was found and played. It was in HomeDroid's folder. Other folders, such as `Movies`, were not tried.
- If Crabaret crashed, HomeDroid started it again after about 2 seconds.
- After switching the service off and on, or HomeDroid itself, users, films and progress were still there.
- It ran beside Jellyfin on the same phone.
- Updating kept everything. We changed the version twice (0.4.2 to 0.4.3, then to 0.4.4) with a script, through HomeDroid's API. Users, films, watch marks and the place in a film were still there. The server was away for about 20 seconds. With 0.6.1 we did it again in a test module with libraries of all five kinds, from 0.6.0: we changed the tag of the image and installed the module again. The user, the libraries, every title, a watched mark and a favourite stayed. HomeDroid needed about four minutes to fetch the new image on a slow line, and the old server went on answering until the new one took over.
- A library with two folders worked, added in the browser.
- **The processor converts.** The [converter](converter.md) comes with the image; with 0.6.2 or older an administrator adds it in Settings. Films with Dolby or DTS sound play in browsers, as only the sound is converted then. A picture that a player cannot play is converted too, to 720p or smaller, for one viewer at a time on a phone with up to 8 processor cores. Older images convert only the sound.
- **How fast that is.** In a trial on a Galaxy A20e inside HomeDroid, with a trial build of FFmpeg, a 1920x800 H.264 film was made into 480p about 1.5 times as fast as it plays, and into 720p slower than it plays. The released version has not been measured on a phone yet. [All the numbers](converter.md#how-fast-it-is).
- **No phone options.** Crabaret does not pause by itself when the phone is hot or the battery is low, also not while it converts. That is part of the Crabaret Server app.
- **Apps may not find the server by themselves.** Apps look for servers on port 7359. If another server on the phone already uses it, such as Jellyfin, type the address into the app: `http://phone-address:16192`.

## Not tested yet

- A memory card
- Films in your own folders, such as `Movies`, and choosing a folder by clicking in the browser
- Whether Crabaret starts when the phone starts
- Running for days
- Updating to a newer version of Crabaret in HomeDroid's own form. See below for what we did try.
