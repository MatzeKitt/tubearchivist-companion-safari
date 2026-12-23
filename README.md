# Tube Archivist Companion for Safari

Safari port of the [Tube Archivist Companion](https://github.com/tubearchivist/browser-extension) browser extension, packaged as a macOS and iOS app.

The extension itself is upstream's code. This repository adds the Safari manifest, two small Safari patches and the Xcode project around it. See [UPSTREAM](UPSTREAM) for the imported version.

## Installing on macOS

1. Download `Tube-Archivist-Companion-x.y.z.dmg` from the [latest release](https://github.com/MatzeKitt/tubearchivist-companion-safari/releases/latest).
2. Open it and drag `Tube Archivist Companion.app` to Applications.
3. Open the app once, then enable the extension in Safari → Settings → Extensions.
4. Continue with step 4 of [Build and run](#build-and-run).

The app is signed with Developer ID and notarized, so it opens without a Gatekeeper warning.

The app updates itself with [Sparkle](https://sparkle-project.org). It checks for updates once a day while it's open, or whenever you choose Tube Archivist Companion → Check for Updates…. The extension runs in Safari without the app, so open the app now and then to get updates.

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

## Crash reports

When the app crashes, it sends a report to the developer the next time it starts, so the crash can be fixed. To turn that off, open it and uncheck "Send crash reports".

The reports go to `rustrak.kittmedia.com`, the developer's own server. It runs [Rustrak](https://rustrak.dev), an open source error tracker, so no third party receives them. The app creates them with the [Sentry SDK](https://github.com/getsentry/sentry-cocoa).

A report contains:

- where in the code the app crashed, and what its other threads were doing at that moment
- the error message, and the file paths of the app and the system libraries it uses (on a Mac, these contain your user name if the app is in your home folder)
- the version of the app and when it was started
- the device model, the system version, the region setting and the memory

It contains no account and no ID of you or your device. As with every connection, the server sees the IP address the report comes from. Nothing is sent unless the app crashes: no usage statistics, no network requests and no screenshots. The extension itself, which runs in Safari, sends no reports.

For development: [`CrashReporter.swift`](Tube%20Archivist%20Companion/Shared%20(App)/CrashReporter.swift) is the same in all of the developer's apps, and [`CrashReporterDSN.swift`](Tube%20Archivist%20Companion/Shared%20(App)/CrashReporterDSN.swift) names the Rustrak project the reports go to, one per app and platform. Debug builds report nothing, unless they get a DSN in the environment variable `CRASH_REPORTER_DSN`. Then `kill -SEGV <pid>` makes a report to try it with. Crashes aren't reported while a debugger is attached.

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

The workflow archives the `Tube Archivist Companion (macOS)` scheme with the Developer ID Application certificate and the hardened runtime. It exports the archive with [ExportOptions-DeveloperID.plist](Tube%20Archivist%20Companion/ExportOptions-DeveloperID.plist), which re-signs Sparkle's nested helpers, notarizes the app and staples the ticket. It publishes the app in a disk image together with `appcast.xml`, the Sparkle feed the app reads from the latest release. Signing needs these repository secrets:

| Secret | Content |
| --- | --- |
| `DEVELOPER_ID_P12` | The certificate and its private key as a `.p12`, base64-encoded |
| `DEVELOPER_ID_P12_PASSWORD` | The `.p12`'s export password |
| `NOTARY_KEY` | An App Store Connect API key (`.p8` file content), Developer role |
| `NOTARY_KEY_ID` | That key's ID |
| `NOTARY_ISSUER_ID` | The issuer ID shown above the team keys |
| `SPARKLE_PRIVATE_KEY` | The EdDSA key that signs updates |

```sh
base64 -i DeveloperID.p12 | gh secret set DEVELOPER_ID_P12
gh secret set DEVELOPER_ID_P12_PASSWORD
gh secret set NOTARY_KEY < AuthKey_XXXXXXXXXX.p8
gh secret set NOTARY_KEY_ID
gh secret set NOTARY_ISSUER_ID
```

The API key is created in App Store Connect under Users and Access → Integrations → Team Keys. `gh secret set` without input asks for the value.

### Sparkle

Updates are signed with an EdDSA key. The public key is `SUPublicEDKey` in [Info.plist](Tube%20Archivist%20Companion/macOS%20(App)/Info.plist). The private key lives in the login keychain under the account `tubearchivist-companion` and in the `SPARKLE_PRIVATE_KEY` repository secret. Keep it: installed apps reject updates signed with a different key. The workflow stops if the secret doesn't match the public key. To set the secret from the keychain:

```sh
xcodebuild -resolvePackageDependencies -project "Tube Archivist Companion/Tube Archivist Companion.xcodeproj" \
    -scheme "Tube Archivist Companion (macOS)" -derivedDataPath build/DerivedData
build/DerivedData/SourcePackages/artifacts/sparkle/Sparkle/bin/generate_keys --account tubearchivist-companion -x sparkle-key.txt
gh secret set SPARKLE_PRIVATE_KEY < sparkle-key.txt
rm sparkle-key.txt
```

The app is sandboxed, so Sparkle installs updates through its installer launcher service (`SUEnableInstallerLauncherService` in `Info.plist`). The [entitlements](Tube%20Archivist%20Companion/macOS%20(App)/macOS%20(App).entitlements) allow the app to reach it. Commit `Package.resolved` again whenever the Sparkle package changes.

The iOS app isn't released by the workflow.

## Icons

`assets/icon.svg` is a vector redraw of upstream's `extension/images/icon.png`. Run `scripts/make-icons.sh` to render the app icons from it (requires `rsvg-convert` and ImageMagick).

## License

GPL-3.0, as upstream. See [LICENSE](LICENSE).
