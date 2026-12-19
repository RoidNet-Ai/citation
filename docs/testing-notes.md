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

Run the files individually, or in small groups. A whole-directory hang is this
flake, not a regression. If it ever shows up in CI, try `--concurrency=1` and a
fixed asset order before looking at the app.
