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
the map. The section at the end records how each number was checked against the
formatter, so the next person can re-run the same test instead of trusting the
name. `test/app_test.dart`, `test/preview_titles_test.dart` and
`test/citation_test.dart` assert these strings, so a rename that skips this
table fails a test rather than shipping.

## Checked against the formatter, 22 December 2026

The numbers are not decoration; each one was tested against what the code
prints for one source with a place, a publisher and a DOI:

- **Chicago 17** prints the place of publication, in the bibliography
  ("London: Routledge, 2021") and in the note ("(London: Routledge, 2021)").
  The place is the rule the 18th edition drops, so this is the 17th.
- **Turabian 9** prints it too, with the year moved up behind the author, which
  is the 9th edition's form.
- **AMA 11** prints place and publisher, and lists the first three authors then
  et al, which is the 11th edition's rule.
- **APA 7** prints no place and gives the DOI as a link, which is the 7th
  edition's change from the 6th.
- **MLA 9** prints the 8th edition's core-element entry, which the 9th kept
  unchanged, so nothing in the code distinguishes 9 from 8. The name follows the
  edition the app is maintained against.

The DOI is not a test of Chicago's edition: Chicago has written it as
https://doi.org/… since the 17th, so both editions do that. The place is the
test.
