# The editions behind the style names

`citationStyleNames` in `lib/data/citation.dart` is the only place a style's
displayed name is set. The name carries the edition the app implements, because
a number in a name is a promise: it tells the reader whose rules they are
getting.

| Name | Edition | Year |
|---|---|---|
| APA 7 | Publication Manual of the American Psychological Association, 7th ed. | 2020 |
| MLA 9 | MLA Handbook, 9th ed. | 2021 |
| AMA 11 | AMA Manual of Style, 11th ed. | 2020 |
| Chicago 17 | The Chicago Manual of Style, 17th ed. | 2017 |
| Turabian 9 | A Manual for Writers of Research Papers, Theses, and Dissertations, 9th ed. | 2018 |

Harvard (Cite Them Right), IEEE and Vancouver are cited without a numbered
edition, so their names carry none. A number on one of those would promise a
numbering that does not exist.

A new edition is a one-line edit in that map plus its year in the comment above
the map. `test/app_test.dart`, `test/preview_titles_test.dart` and
`test/citation_test.dart` assert these strings, so a rename that skips this
table fails a test rather than shipping.
