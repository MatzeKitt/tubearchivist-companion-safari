# Tube Archivist Companion for Safari

Safari port of the [Tube Archivist Companion](https://github.com/tubearchivist/browser-extension) browser extension, packaged as a macOS and iOS app.

The extension itself is upstream's code. This repository adds the Safari manifest, two small Safari patches and the Xcode project around it. See [UPSTREAM](UPSTREAM) for the imported version.

## Installing on macOS

1. Download `Tube-Archivist-Companion-x.y.z.zip` from the [latest release](https://github.com/MatzeKitt/tubearchivist-companion-safari/releases/latest).
2. Unzip it and move `Tube Archivist Companion.app` to Applications.
3. Open the app once, then enable the extension in Safari → Settings → Extensions.
4. Continue with step 4 of [Build and run](#build-and-run).

The app is signed with Developer ID and notarized, so it opens without a Gatekeeper warning. It doesn't update itself. Download new releases manually.

## Layout

| Path | Content |
| --- | --- |
| `extension/` | Upstream's `extension/` folder, plus a Safari `manifest.json` |
| `patches/` | Safari changes, applied on top of upstream on every sync |
| `Tube Archivist Companion/` | Xcode project (macOS and iOS app with the web extension) |
| `scripts/sync-upstream.sh` | Imports an upstream release and re-applies the patches |
| `scripts/make-icons.sh` | Renders the app icons from `assets/icon.svg` |
| `.github/workflows/release.yml` | Builds, signs, notarizes and publishes the macOS app |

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

## Releasing

Pushing a version tag builds, signs, notarizes and publishes the macOS app:

```sh
git tag -a v0.5.0 -m "Release notes in Markdown"
git push origin v0.5.0
```

The tag must match the version in `extension/manifest.json`, which `scripts/sync-upstream.sh` sets to upstream's version. For a Safari-only fix on the same upstream version, add a revision: `v0.5.0-1`, `v0.5.0-2`, and so on. The [release workflow](.github/workflows/release.yml) sets `MARKETING_VERSION` to the upstream version and `CURRENT_PROJECT_VERSION` to the version plus the revision (`0.5.0.1`). The release notes come from the tag message. A lightweight tag gets a list of commits since the previous tag instead.

The workflow archives the `Tube Archivist Companion (macOS)` scheme with the Developer ID Application certificate and the hardened runtime. It exports the archive with [ExportOptions-DeveloperID.plist](Tube%20Archivist%20Companion/ExportOptions-DeveloperID.plist), notarizes the app, staples the ticket and uploads the zipped app to a GitHub release. Signing needs these repository secrets:

| Secret | Content |
| --- | --- |
| `DEVELOPER_ID_P12` | The certificate and its private key as a `.p12`, base64-encoded |
| `DEVELOPER_ID_P12_PASSWORD` | The `.p12`'s export password |
| `NOTARY_KEY` | An App Store Connect API key (`.p8` file content), Developer role |
| `NOTARY_KEY_ID` | That key's ID |
| `NOTARY_ISSUER_ID` | The issuer ID shown above the team keys |

```sh
base64 -i DeveloperID.p12 | gh secret set DEVELOPER_ID_P12
gh secret set DEVELOPER_ID_P12_PASSWORD
gh secret set NOTARY_KEY < AuthKey_XXXXXXXXXX.p8
gh secret set NOTARY_KEY_ID
gh secret set NOTARY_ISSUER_ID
```

The API key is created in App Store Connect under Users and Access → Integrations → Team Keys. `gh secret set` without input asks for the value.

The iOS app isn't released by the workflow.

## Icons

`assets/icon.svg` is a vector redraw of upstream's `extension/images/icon.png`. Run `scripts/make-icons.sh` to render the app icons from it (requires `rsvg-convert` and ImageMagick).

## License

GPL-3.0, as upstream. See [LICENSE](LICENSE).
