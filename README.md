# Citation Builder: Five Styles

One style at a time, five available: type the source once and paste the reference

Citation Builder holds the sources of a paper as records: author, year, title, type, publisher, journal, pages, URL and the date you accessed it. The same record is shown in five styles and the whole list copies in one tap. The library is six chapters of how each style orders a reference, how the four common source types differ, what to do with no author or no date, and how to check a list before submitting. Everything works offline and nothing leaves the device.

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

`flutter test` on the whole directory can hang while loading an asset in some
sandboxes; the files pass one at a time. See `docs/testing-notes.md`.
