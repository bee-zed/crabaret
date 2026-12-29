# Users and passwords

[All pages](index.md)

Every person can have a user of their own, with their own progress, favourites and watched marks.

## The first user

The first user is the administrator. You make it in the phone app, or with `--add-user` on a computer or in a container.

Creating it from the web app or another device is off, because anyone on your network could otherwise become the administrator of a new server. To allow it:

- On a phone: open Crabaret Server, then Phone options, and turn on **Allow the first user from another device**.
- On a computer or in a container: start the server with `--allow-set-up`.

The sign-in page then shows a form for the first user. This works only while there is no administrator, and turns itself off once there is one.

## Username and display name

- The **username** is for signing in. It has up to 40 letters, digits, dots, dashes or underscores, without spaces. Only an administrator can change it.
- The **display name** is what others see. Two people may have the same one, and everybody can change their own.
- An **email address** can be added. It is not needed, and the server sends no mail.

## Profile picture

From version 0.5.3 everybody can give themselves a picture, and an administrator can set anybody's.

- In the web app: your picture at the top right, **My account**, then **Add Image**. To change it, press the picture itself. **Delete Image** removes it.
- The web app sends a small copy of the photo, at most 512 pixels on its longer side and standing upright. What the photo says about where and with which camera it was taken is not sent. A GIF is sent as it is, so that it can move.
- The server takes JPEG, PNG, WebP and GIF, up to 5 MB. An app made for Jellyfin may send the photo as it is; then the server keeps it as it came.
- Crabaret for Android shows the picture, and follows a new one when the app comes back into sight. Choosing one there is not built yet. In the Crabaret Server app, Settings has the same page as the web app.
- The picture is not secret at home: like the posters, it is fetched without a sign-in by whoever knows the user's id.

## Add somebody

Sign in as an administrator, open **Settings**, then **Users**. Choose a username and a password. You can also make the person an administrator. Administrators can change folders, users and all settings of the server.

The last administrator cannot be removed.

## Choose what somebody sees

Each person sees all folders, or only the ones you choose. Open **Settings**, then **Users**, and select the person. Turn off **All folders** and choose from the list. In the phone app it is under Phone options, then **Users**.

- Films from other folders are not listed or found for that person, and cannot be opened with a direct link.
- A change counts at once, also for a film that is playing.
- A folder you add later is not visible to people with a list, until you choose it for them. The same is true for a folder that you remove and add again.
- A film that is in two folders is visible if the person may see one of them.
- Administrators always see all folders.

## Let people sign up

People can also make their own account. This is off until an administrator turns on **Let people sign up**, in Settings under Users, or in the phone app under Phone options, then **Users**. The sign-in page then shows **Create an account**.

- New people are never administrators.
- **New accounts wait for an administrator.** This is on by itself, and you can turn it off. Until you approve them, new people cannot sign in.
- Anyone who can open the server can ask for an account, so turn sign-up off again when everybody has one.
- From one device, 5 accounts can be made in 24 hours.
- At most 20 people can wait at the same time.
- It does not work while the server has no administrator.

### Approve or refuse

People who wait are at the top of **Users**, with their number. The phone app also shows it on its first screen.

- **Approve** asks which folders the person may see. Then they can sign in.
- **Refuse** removes the account.

### Without approval

If you turn approval off, new people can sign in at once. They see only the folders you choose under **Folders for new people**. Until you choose some, they see nothing. People who were waiting already still need your approval.

## Change a password

- Your own: Settings, under your profile.
- Somebody else's: an administrator does it in Settings, Users. The person then signs in again on their devices.
- An administrator can also set their own password without typing the old one.

A password has at least four characters. Longer is better.

## Too many wrong passwords

After five wrong passwords in a row, the device has to wait before the next try, and longer each time, up to 15 minutes. Devices that are signed in notice nothing. If the server is behind a reverse proxy, name the proxy in `trustedProxies` in `config.json`. Otherwise everybody behind it counts as one device.

## Forgotten password

On a phone: open Crabaret Server, then Phone options, then **Forgotten password**.

On a computer or in a container there is no such button. If another administrator can still sign in, they can set a new one. If not, stop the server, add a second user with `--add-user`, and start it again. Only the very first user becomes an administrator that way, so make a second administrator while you still can.

## What is not there yet

Apart from folders, users cannot be limited: no age ratings, no switched-off users. The server refuses such a setting instead of pretending that it works.
