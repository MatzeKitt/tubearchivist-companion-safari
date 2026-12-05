# Tube Archivist Companion for Safari

Safari port of the [Tube Archivist Companion](https://github.com/tubearchivist/browser-extension) browser extension, packaged as a macOS and iOS app.

The extension itself is upstream's code. This repository adds the Safari manifest, two small Safari patches and the Xcode project around it. See [UPSTREAM](UPSTREAM) for the imported version.

## Layout

| Path | Content |
| --- | --- |
| `extension/` | Upstream's `extension/` folder, plus a Safari `manifest.json` |
| `patches/` | Safari changes, applied on top of upstream on every sync |
| `Tube Archivist Companion/` | Xcode project (macOS and iOS app with the web extension) |
| `scripts/sync-upstream.sh` | Imports an upstream release and re-applies the patches |
| `scripts/make-icons.sh` | Renders the app icons from `assets/icon.svg` |

## Build and run

1. Open `Tube Archivist Companion/Tube Archivist Companion.xcodeproj`.
2. Pick the `Tube Archivist Companion (macOS)` or `(iOS)` scheme and run it.
3. Enable the extension in Safari → Settings → Extensions (on iOS: Settings → Apps → Safari → Extensions).
4. Allow the extension on `youtube.com`.
5. Open the extension popup, enter your Tube Archivist URL and API key and click **Save**.
6. When Safari asks for access to your Tube Archivist server, allow it.

The project is signed for team `QR2CW5GWB2` with the bundle identifier `com.kittmedia.TubeArchivistCompanion`. Change both under *Signing & Capabilities* to build with a different account.

## Safari differences

Tube Archivist only accepts cross-origin requests from `chrome-extension://` and `moz-extension://` origins. Safari's origin is `safari-web-extension://`, but Safari skips the CORS check for the background script on hosts the extension has been granted. Because the server URL is user-defined, the manifest declares `optional_host_permissions`. The popup requests access to the server host when you click **Save** ([patch](patches/0001-popup-request-server-host-access.patch)).

If the popup shows *Could not connect to server*, check that the extension may access the server host in Safari → Settings → Extensions, then click **Save** again. Setting `DISABLE_CORS=True` on the Tube Archivist container also works.

A failed `fetch` in Safari reports `Load failed` instead of Chrome's `Failed to fetch`. It now gets the same readable error message ([patch](patches/0002-background-safari-fetch-error.patch)).

On iPhone, YouTube serves `m.youtube.com`. The download buttons are only injected on `www.youtube.com`, so they appear on iPad and Mac, while the popup works everywhere.

## Updating to a new upstream release

```sh
scripts/sync-upstream.sh          # latest tag
scripts/sync-upstream.sh v0.5.1   # specific tag or branch
```

The script replaces `extension/` with upstream's files (except `manifest.json`), applies `patches/*.patch` and updates the version in `manifest.json` and the Xcode project. If a patch no longer applies, update it and run the script again. If upstream adds a new top level file, the script warns, and you need to add it to both extension targets in Xcode.

Check upstream's `manifest-chrome.json` for new permissions and copy them to `extension/manifest.json`.

To change a patch, edit the file in `extension/` and regenerate the patch from the diff:

```sh
git diff --src-prefix=a/ --dst-prefix=b/ -- extension/popup.js > patches/0001-popup-request-server-host-access.patch
```

## Icons

`assets/icon.svg` is a vector redraw of upstream's `extension/images/icon.png`. Run `scripts/make-icons.sh` to render the app icons from it (requires `rsvg-convert` and ImageMagick).

## License

GPL-3.0, as upstream. See [LICENSE](LICENSE).
