# Band measurements, citation on c93d80b

Rows in `store/captures`. A band is a run of rows with no pure-white card pixel
and no ink across the width, so a frame can end in it without slicing a card
or a heading. Apple card: 1290x2796, card top 660, max height 2136, frame px
per capture row 0.98974; for offset `o` and band midpoint `m`, height is
`(m - o) / 1.0053`.

- `editor.png` 1170x2900: bands at 822-919, 954-996, 1035-1188, 1344-1433, 1469-1561, 1599-2900
- `editor_ar.png` 1170x2900: bands at 820-919, 959-996, 1041-1188, 1344-1439, 1487-1563, 1605-2900
- `editor_new.png` 1170x2900: bands at 1145-1324, 1358-1456, 1491-1533, 1572-1725, 1881-1918, 1956-2900
- `editor_new_ar.png` 1170x2900: bands at 1156-1324, 1359-1456, 1496-1533, 1578-1725, 1881-1920, 1962-2900
- `home_ieee.png` 1170x2900: bands at 1324-1351, 1393-1417, 1459-1483, 1525-1568, 2322-2388, 2662-2700
- `home_ieee_ar.png` 1170x2900: bands at 0-50, 279-345, 1144-1186, 1368-1412, 2169-2235, 2457-2492
- `home_list.png` 1170x2900: bands at 755-821, 1043-1133, 1385-1503, 1542-1619, 2201-2492, 2662-2708
- `home_list_ar.png` 1170x2900: bands at 755-821, 1043-1133, 1385-1503, 1551-1619, 2201-2492, 2662-2708
- `library.png` 1170x2900: bands at 1512-1554, 1854-1878, 2007-2049, 2349-2373, 2502-2544, 2844-2868
- `library_ar.png` 1170x2900: bands at 1650-1674, 1803-1845, 2079-2103, 2232-2274, 2508-2532, 2661-2703
- `tab_home.png` 1170x2900: bands at 1234-1285, 1324-1351, 1393-1417, 1459-1483, 1525-1568, 2433-2492
- `tab_home_ar.png` 1170x2900: bands at 0-50, 279-345, 1144-1186, 1368-1412, 2283-2349
- `tab_records.png` 1170x2900: bands at 372-468, 579-666, 1620-1727, 1783-2555, 2597-2657, 2662-2708
- `tab_records_ar.png` 1170x2900: bands at 373-468, 579-666, 1620-1727, 1786-2555, 2605-2659, 2662-2708
- `tab_settings.png` 1170x2900: bands at 147-195, 696-757, 795-852, 906-948, 1641-1683, 2142-2184
- `tab_settings_ar.png` 1170x2900: bands at 528-586, 624-684, 738-780, 1473-1515, 1908-1950, 2511-2553

## Final set (captures 51aa46e)

Apple 1290x2796, card bottom fixed at y=2650 (measured last card pixel 2649 in
every frame). Play 1080x1920, card bottom fixed at y=1760 (last card pixel 1759
in every frame). The crop offset floats per screen; the only offsets used are
ones where BOTH the first and the last row of the crop fall in a band (a row
with no pure-white card pixel and no dark ink). Offsets below are capture rows.

| screen | en | ar | why that offset |
| --- | --- | --- | --- |
| tab_home | 434 | 336 | en opens on the card top (435) after its 61-row band; ar opens on the card top (338) after its 66-row band |
| home_ieee | 375 | 165 | en: 61-row band above the card top 435. ar: 16-row band between the heading and the intro paragraph, so the paragraph starts whole at the top edge |
| editor_new | 250 | 245 | both: the band above the "Fill from a DOI or an ISBN" label, so the label, the field and the field's top border are all whole. At 330 the label fell outside the crop and the field read as unlabelled |
| library | 0 | 0 | both open at the screen top, because the screen's name and its 62-entry count are what the frame is for. en reaches the shared bottom line (ends in the 2007-2048 band). ar has no band at that end row, so its card stops at 2465 instead of 2650, in the 1803-1844 band: heading and three cards whole, rather than four cards and no heading |

Play (1451-row crop):
| editor_new | 200 | 200 | band above the label, so the label is whole in both languages |

Library: the two card footers that looked like they disagreed do not. The left
number counts the chapter's items and the right counts its checklist steps, so
"8 items" beside "0 of 14" is two different quantities, not a contradiction.
The frame ships. What it cannot show is progress: content.json gives 78 steps
only three distinct ids (t1 62 times, t2 14, t3 2), so every bar reads zero and
no seed can put one chapter further along than another. The frame is the honest
default state, and the id defect is an app fix, not a frame fix.

Dropped, and why:
- `tab_records`: the filter chip row is a horizontal scroll with no trailing
  space, so a chip is cut at the card edge. A frame of that bug is not a frame
  of the app.
- `tab_settings`: at the anchored height English only has band pairs at
  202-243 and Arabic only at 571-585, so the two languages cannot open on the
  same block. A pair of frames that show different things is worse than a
  missing frame.
- Play `home_ieee` and Play `tab_home`: at a 1451-row crop neither has a single
  offset with both ends in a band, in either language. Both leave both
  languages. Play ships two.

## The library's progress bars

The bars were empty because content.json gave 78 checklist steps only three
distinct ids (t1 62 times, t2 14, t3 2), so one tick marked 62 steps and no seed
could put one chapter further along than another. That was fixed in daca3c9:
78 steps, 78 ids, and a progress map keyed by step id. The captures here were
re-shot afterwards, at 51aa46e, and the seed marks 20 of the 78 steps: styles
9 of 14, sources 5 of 5, in-text 2 of 4, the hard cases 4 of 15. The bars in
the frame are that state, drawn by the app.

## The library frame's ticks

A fresh install is 0 of 78, so an all-zero library frame is honest but shows
nothing, and any progress on a frame is a state someone chose. The seed ticks
six steps in the styles chapter (14 steps) and nothing in any other chapter: a
first session ends mid-chapter, and a chapter at "5 of 5" is a finished bar that
no first session produces. The count printed on the frame is the count the app
shows for that state, "6 of 14 steps", read off the rendered frame in both
languages.

The captures for this set come from 59c2784, where the seed is that state.
