# Mobile apps

The iOS and Android editions are Capacitor wrappers around the web game. The
five static game files are copied into each native application; neither app
loads the deployed website or starts a local Node server.

Leaderboard entries remain on the device in the WebView's local storage. They
survive normal app restarts and upgrades, but uninstalling the app may remove
them. A future storage plugin would be appropriate if scores need export,
cloud sync, or stronger backup guarantees.

## First-time setup

```sh
npm install
npm run mobile:add:ios
npm run mobile:add:android
```

The generated `ios/` and `android/` projects are source code and should be
committed. Before an App Store or Play Store release, replace their generated
icons and splash screens and confirm that
`online.lukesplace.thegolfernext` is the intended permanent application ID.

## Build after a web change

```sh
npm run mobile:sync
```

This copies only `index.html`, `style.css`, `app.mjs`, `data.mjs`, and
`engine.mjs` into `mobile/www`, then synchronises them into both native
projects. `server.mjs` and deployment files are deliberately excluded.

Open or run a platform with:

```sh
npm run mobile:open:ios
npm run mobile:open:android
npm run mobile:run:ios
npm run mobile:run:android
```

iOS builds require a full Xcode installation and Apple signing. Android builds
require Android Studio and its bundled JDK/SDK. Store distribution also needs
the normal Apple Developer or Google Play developer account and review.
