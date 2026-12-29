# Legion for Android

Open this directory in Android Studio and build the `app` module. The game is
bundled in `app/src/main/assets/index.html` and loads from a local HTTPS origin
inside WebView, so battles and local progress work without a network connection.

Cloud login, reward delivery and synchronization require internet. The bundled
game does not automatically update when GitHub Pages changes: copy the new
`../index.html` into `app/src/main/assets/index.html`, increment `versionCode`,
and rebuild the APK. Keep the same signing key for installable updates.
