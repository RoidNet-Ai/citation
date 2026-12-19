# Citation Builder: Eight Styles

One style at a time, eight available: type the source once and paste the reference

Citation Builder holds the sources of a paper as records: author, year, title, type, publisher, journal, pages, URL and the date you accessed it. The same record is shown in eight styles and the whole list copies in one tap. The library is nine chapters of how each style orders a reference, how the four common source types differ, what to do with no author or no date, and how to check a list before submitting. Everything works offline and nothing leaves the device.

AMA and Vancouver abbreviate the journal name. The app prints an abbreviation
only when it has the NLM Catalog's own: `lib/data/nlm.dart` holds the journals
it knows, and `docs/nlm-abbreviations.md` names the NLM record and NlmId behind
every row. Any other journal prints as typed, because a guessed abbreviation is
a wrong reference the reader cannot spot.

- Package: `com.roidnet.citation`
- Repo: `citation`
- Ads and purchases are wired but inert until their ids exist: an empty id
  means no ad is requested and billing stays unconfigured.

## Build

```
flutter pub get
flutter analyze
flutter test
```

`flutter test` on the whole directory can hang; the files pass one at a time. The
one real cause found so far was an asset over 50 KB, which `rootBundle.loadString`
sends to an isolate that never answers under `flutter_test`; the app now reads
its JSON with `rootBundle.load` and decodes it itself. See
`docs/testing-notes.md`.
