# Testing notes

## `flutter test` on the whole directory can hang; the files pass one at a time

Seen on 19-20 December 2026 in this repo and in the `attendance` repo, on a
pristine clone as well as a modified one:

- The full-directory run prints `loading test/...`, never reaches a test, and
  dies with `Bad state: Cannot close sink while adding stream`.
- The same files run one at a time pass in about a second each.
- It reproduces with the asset bundle and not with any particular test: it has
  hung on `rootBundle.loadString('assets/spec.json')` and on a test that only
  boots the app.

Narrowed on 20 December: in this repo the hang shows up when one test file loads
the app twice. `app_test.dart` had two widget tests that each called
`AppController.load()`; the first returned and the second never did. Merging them
into one boot - one controller, every screen check running off it - took the file
from a 60-second hang to three consecutive passes in about a second. So the
trigger is the second asset load in one isolate, not the size of the asset or the
test itself.

### Corrected on 20 December: the trigger is 50 KB, not the second load

The paragraph above is wrong about the cause, and it cost an hour, so it stays
here struck through by this one. Measured:

- `rootBundle.loadString` keeps the work in this isolate for anything under
  50 KB and hands anything larger to `compute`, which starts an isolate. The
  threshold is in the Flutter SDK itself, `services/asset_bundle.dart`, with the
  comment "50 KB of data should take 2-3 ms to parse on a Moto G4".
- An isolate started from `compute` never reports back under `flutter_test`, so
  the load future never completes and the test dies with "did not complete".
- It is deterministic, not a flake, once the asset is over the line:
  `assets/content.json` at 49,250 bytes loaded in under a second; the same file
  at 58,923 bytes - the library growing from 44 entries to 50 - hung every time,
  three runs out of three, at the `loadString` await and nowhere else.
- It is not the second load, and it is not the test: one `loadString` call on its
  own, in a widget test that does nothing else, hung on the larger file.

The fix is in `AppController._readJson`: read the bytes with `rootBundle.load`
and decode them with `utf8.decode` in this isolate. That takes the size of the
library back to being a content decision. With it, `app_test` boots and taps all
eight styles in 18 seconds.

A whole-directory run still prints its files one at a time, so run them one at a
time; a hang on a test that never reaches its first `expect` is worth checking
against the asset sizes before anything else.

## The goldens are reproducible only on the pinned Flutter version

The shot tests load the app's own bundled fonts through `FontLoader`
(`assets/fonts/noto`, `assets/fonts/almarai`, MaterialIcons) before the first
frame, so a machine without those fonts cannot quietly produce a baseline of its
own - there is no system font for the renderer to fall back to, and wrong text
would be visible in the image.

What does change the pixels is the Flutter version, because the renderer is the
test renderer and not a device. The repo pins 3.50.3 in `ci.yml` and in the SDK
constraint. That pin is load-bearing: bumping Flutter will fail these goldens
for reasons that have nothing to do with the app, and the right response is to
regenerate them in the same change that bumps the version, after reading the new
images - not to delete the tests.
