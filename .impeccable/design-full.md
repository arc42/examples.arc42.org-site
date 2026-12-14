# examples.arc42.org — site design

Status: initial · 2026-08-06

This file documents the **site-local** design system. It must stay reconciled
with the code — a stale design document is worse than none, because people
trust it.

## Family

The family definition is [meta.arc42.org](https://github.com/arc42/meta.arc42.org):
`DESIGN.md` (the model, the named rules, shared component specs) and `BRAND.md`
(tokens, hues, assets). Both are normative here. This site inherits every
family constant: the Libre Caslon Text / Atkinson Hyperlegible Next pair, the
masthead band, flat-paper surface language, the three-step wash ladder, the
pinned-note shadow, light-only, WCAG 2.2 AA with measured ratios recorded at the
declaration site, and the 65–75ch reading measure.

It departs from the family in exactly one place, and by ADR: **it has no
signature hue.**

## The spine — this site's device

Registered by [ADR-0008](https://github.com/arc42/meta.arc42.org/blob/main/adr/0008-examples-owns-a-device-not-a-hue.md).

A 6px rule under the masthead, tiling six **shared family tokens** edge to edge:

| | 1 | 2 | 3 | 4 | 5 | 6 |
|---|---|---|---|---|---|---|
| token | teal | coral-deep | amber | green-ink | coral | maroon |
| hex | `#5fb49c` | `#c22b47` | `#ffc95c` | `#1b5e20` | `#ff5c7c` | `#8a2e2e` |

Definition and measurements: `_data/spine.yml`. Styling: `_sass/_spine.scss`.

Three properties are load-bearing and must not be "tidied":

1. **Shared tokens only.** No site's signature hue appears, so ADR-0001's
   Imprint Rule holds literally rather than by argument. `make check` enforces
   this.
2. **Non-spectral order.** Lightness alternates instead of advancing round the
   wheel. Weakest adjacent pair 30.1 ΔE00, against the family's 18.8 bar. A
   spectral order would make the device a rainbow, which it must not be.
3. **Decorative.** It encodes nothing and is `aria-hidden`. This is why WCAG
   1.4.11 does not apply to the segments. *If a segment is ever made to mean
   something — a category, a filter, the current example — it stops being
   decorative and every segment then needs 3:1 against its neighbours.*

This site is also the family's strongest **Visible-Token Rule** proof point:
all six shared tokens have a named, visible job here, in one place, on screen
at once.

**The home page carries no spine** (2026-08-07, re-examined and upheld
2026-08-12 — the critique that day raised the cost out loud: the site's one
identifying mark is missing from the page most visitors ever see, and below the
hero the home page is ~1850px of achromatic ledger. Both were weighed and the
original argument won. Two alternatives were considered and rejected with it:
the spine under the hero as well, which is the doubling the 2026-08-07 decision
removed, and the spine below the grid as a closing rule, which makes the device
a page ornament instead of a mark and puts it where nothing needs marking).
The hero band there is a row
of fourteen coloured specimens, and six colour blocks immediately under it read
as a second statement of the same idea rather than as the site's mark. Colour
and spine divide the site between them: the hero carries the variety on the one
page that has a hero, the spine carries it on every other page, where it is the
only colour on screen. ADR-0008 is unaffected — the device is still this site's
answer to having no signature hue — but the ADR should be annotated, because
"the device appears under the masthead" is no longer true without exception.
Reverting is one `unless` in `_includes/masthead.html`.

## The ground

`--ground #3a332b` (umber graphite), `--ground-deep #2f2922`.

A neutral, making no hue claim — the same position status.arc42.org's slate
occupies. Measured 13.9 ΔE00 from that slate and 19.3 from the masthead navy,
i.e. better separated from slate than slate is from navy (8.9).

White on the ground measures **12.44:1**; secondary on-band text `--tint-soft
#dcdad9` measures **8.93:1**. Full token set and every measured pair:
`_sass/_tokens.scss`, which is the only file allowed to contain a hex literal.

## Links, without a hue

A site with no signature hue has no link colour to spend. Links are ink-dark
(`--link` = `--ground-deep`, 14.12:1 on paper) and carry a **persistent
underline**, which is what actually distinguishes them. Hover thickens the
underline and adds a wash; it never introduces a hue.

An umber link ramp (`#6a5439`, 7.02:1 on paper) was measured and rejected: at
12.4 ΔE00 from pdfminion's sienna it read as a quotation of another site's
signature hue, which the Imprint Rule forbids in any role.

## Colours

Every colour is a custom property in `_sass/_tokens.scss`, and the measured
contrast of every text pair is recorded at its declaration there. A value
enters as a token or not at all: no loose hex in a partial, and
`scripts/check-brand.sh` fails the build on a retired one. A pair that fails
is replaced, never waived. Colour never carries meaning on its own; links are
told apart by their underline.

- **No signature hue.** The site is recognised by the spine (above), not by an
  accent colour. Wanting "the site colour" for something means a neutral plus
  a shape, or a family token with a named job.
- **Surfaces and text.** `--paper` (#fcfdff) is the page, `--ink` (#2a2e34)
  the text at 13.41:1, `--muted` (#5e6975) the meta text at 5.50:1 on paper
  and 4.77:1 on `--wash-calm`.
- **The ground.** `--ground` (#3a332b, umber graphite) fills the masthead and
  footer; `--ground-deep` (#2f2922) colours headings, rules, links and the
  pinned-note shadow. Text on the ground is `--tint` or `--tint-soft`.
- **The wash ladder.** Three fills mixed from paper towards the ground:
  `--wash-calm` (8%, the dashboard field), `--wash-active` (14%, current
  items), `--wash-hover` (25%). Borders come in two strengths:
  `--wash-border` is a decorative hairline at 1.98:1, and `--wash-edge`
  (#827d78, 4.00:1) is the outline of anything a reader has to find.
- **Family hues.** The six shared arc42 tokens appear as the six spine
  segments. Beyond that each has at most one named job: amber is the focus
  ring on the ground and the review-note accent, maroon belongs to the
  training block, coral-deep to errors, emerald to status marks.

## Typography

Two families, both self-hosted from `assets/fonts/` under the SIL Open Font
Licence, and the platform's monospace for code.

- **Libre Caslon Text, 700, for headings only.** It never appears in a
  control. Headings set in `--ground-deep` at line-height 1.25 with
  `text-wrap: balance`. In prose, h2 is 1.5rem and h3 1.1875rem; h4 drops to
  the sans at body size, bold.
- **Atkinson Hyperlegible Next for body text and interface.** Body text is
  17px (1.0625rem, because Atkinson runs small at 16) at line-height 1.65.
- **Monospace** is `ui-monospace` and its platform fallbacks; inline code may
  wrap, block code scrolls in its own container.
- **Measure.** Prose caps at `--measure`; how wide that is, and why, is under
  *Measure and breakpoints*.

## The hero band

The home page hero carries a **herbarium frieze**: a row of fourteen botanical
specimens, no two alike, drawn in one flat illustrative hand — the metaphor for
what this site is, many different specimens under one identical documentation
format. The generation brief and export pipeline were never committed to
this repository.

It is **in full colour** (2026-08-07). The first version was monochrome warm
grey, so that the spine kept the site's only pigment; the hero and the spine
have since swapped jobs (see *The spine*, above). Two rules make it safe:

1. **The art never sits under text, and that is now load-bearing.**
   `.ex-masthead__band` paints an opaque `--ground` scrim from the left edge to
   50px past the H1's longest line, then ramps to clear over the next 260px.
   Every glyph is over flat `--ground`, so the recorded 12.44:1 stays a
   measurement.

   The stop is expressed in **fixed pixels below `--shell-max` and as a calc()
   off the centre from 1400px up**, because that is where the heading itself
   changes what it is anchored to. A percentage stop anywhere below 1400px is a
   bug, not a simplification: it tracks the window while the heading tracks the
   window's left edge, so narrowing the window *grows* the gap between the text
   and the first specimen.

   With saturated art there is no ink ceiling underneath as a second line of
   defence — white over the yellows in this frieze would read at under 2:1.
   The scrim is the whole guarantee, which is why its stops are derived from
   the tagline's **measured** width in the shipped font rather than estimated,
   with the table recorded at the declaration in `_sass/_masthead.scss`. The
   tagline's length is therefore a layout constraint; `_config.yml` says so.

2. **The art's ground is the site's ground.** The export remaps the
   generator's background to `--ground`, so the scrim and the image meet with
   no seam. Measured on the shipped file: `#3c322a` against the token's
   `#3a332b`, one WebP quantisation step.

**Below 700px the art comes out from behind the text** and sits under it as a
140px frieze (`.ex-masthead__band::after`), between the heading and the page
body. The scrim treatment cannot work down there — the text column is the full
width, so an opaque scrim would cover the whole picture — but that is an
argument against putting the art *behind* the text, not against showing it.

The frieze has no scrim and must never grow one: nothing is set over it, which
is the only reason it is safe. Its height is derived rather than chosen.
`background-size: auto 100%` ties the art's rendered width to its height at the
file's 5.505:1, so covering the widest viewport this rule sees (699px) needs at
least 127px; 140px clears that with room. The pay-off is that **the specimens
never shrink**: a 320px phone shows about six of them at full size and a 699px
tablet about thirteen of the same size, where scaling the whole strip to the
width would fit all fourteen at 28px each and read as coloured noise.

It is the same file at both sizes on purpose. At 140 CSS px on a 3× phone the
frieze wants roughly 420 × 2100 device pixels, which is close enough to the
shipped 2560 × 465 that a second asset would save nothing and add a second
export to keep in step with the brief.

The same export appears a third time as an inline figure on `/about/`
(2026-08-12), where the herbarium metaphor is explained in words. There it is
content rather than chrome: nothing sits over it, so it needs no scrim, and
the prose figure styles in `_sass/_content.scss` govern it like any other
image.

The H1 is deliberately **tall and narrow** — three short lines capped at `15ch`,
at up to 2.5rem — and sits at the top of the band rather than centred in it.
Both follow from the scrim: the heading's *width* is the width of ground that
has to be painted over the art, so a heading set across the band buys its own
size out of the specimens. Three lines make the block ~337px wide where one
line was 603px, and the type is 54% larger at the same time.

The **lockup** is the `arc42` mark plus the word *Examples*, in the bar, in
sans (Two Voices Rule — it sits inside a link in the chrome). It moved there
from the hero on 2026-08-07. The word is sized off the mark, not off the nav:
the logo renders 28px of cap height, Atkinson's cap height is 0.67em, so
2.375rem sets the two at the same visual size. The hero's H1 is the
**tagline**, this page's only H1 and its actual subject line; the site name is
not repeated below the wordmark that already says it.

Brand left, then **search and nav pushed to the right end** of the bar by an
auto margin on the lockup. The search `<form>` is last in the DOM and last on
screen, so the tab order still runs the way the eye does.

## What the home page owes the fold

The band is the site's best asset and it is staying at full height. What could
not stay is what sat between it and the examples. Measured before 2026-08-12:
the grid began **672px** down at 1440×900 and **1060px** down at 390×844, so
**no tile was fully above the fold at any width** — a page whose entire job is
handing over six examples opened with a claim, then two paragraphs that sent the
reader to two other sites.

So the page is now ordered by what a visitor came for. Above the grid: one
sentence saying what the things below it are. Below the grid: everything that
points away from this page — `docs.arc42.org` for section-sized illustrations,
`/in-the-wild/` for what we may not host. They live in an `endnotes:` front
matter block on `index.md` and render through `markdownify` into a slot in
`_layouts/home.html`, because they are content and content belongs in the page
file, not the template. They are set at `--muted` and one step down in size:
they are footnotes now, and the only reader they are for is one who has already
scrolled past six examples and still wants something else.

The grid top moved 672px → **528px** at 1440×900 and 1060px → **804px** at
390×844, and the document got 275px shorter, without touching the hero. Three
tiles then stood ~94% visible on a 1440×900 first screen.

Removing the filter and trimming the stacked shells (2026-08-12, see *The
filter is gone* and *The field*) moved it again: **512px** at 1440×900 and
**728px** at 390×844, on a 4164px document. The first row's tiles end at
909px against the 900px fold — three tiles 98% visible, nine pixels short.
Those nine are not coming out of the frieze either.

## The field

The dashboard sits on a full-bleed `--wash-calm` band (2026-08-12): paper
intro, wash field, paper endnotes. A tile's fill is `--paper` and so is the
page's — 1.00:1 — so the tile's border was the only thing making it an object,
and six outlines drawn on one continuous sheet read as a single grey area,
which is why the grid squinted into nothing after the hero's burst of colour.
Paper on the field is 1.15:1: not a recorded contrast claim, a figure-ground
step — six sheets of paper lying on a desk.

Full-bleed and not a box at the grid's width, because a wash box wrapped
around the tiles is one more card, and this family does not nest cards in
cards. The band forced the home layout from one shell to three (the field must
sit outside any shell to run edge to edge); the stacked shells trim their
facing edges — declarations in `_sass/_base.scss` and `_sass/_dashboard.scss`
— or every seam would carry 96px of doubled padding.

The field is what moved the edge tier from 55% to 60%: see *Surfaces*.

## Announced examples

An example may go on the dashboard before it is written: `upcoming: true` in
its `index.md` (2026-08-14, first used by RGCAT). The tile is real, in the
real grid, at its own `order` — not a placeholder card appended after the
others, because a separate rail for "soon" would be a second dashboard, which
is the mistake `/in-the-wild/` exists to avoid making twice.

It is marked three ways, and the reason there are three is that each one alone
is deniable:

- **Recessed fill and a dashed border.** The fill mixes `--paper` 60% toward
  the field; the border keeps its weight and colour and changes only its
  *style*. Both are deliberate alternatives to `opacity`, which was the first
  instinct and fails the site's own floor: `--ink` at 60% over `--paper` lands
  near 4.3:1 and the `--muted` eyebrow near 2.9:1, so the two rows a reader
  most needs — what it is, and who is building it — would be the two that stop
  passing. Stepping the surface keeps every foreground token exactly as
  computed elsewhere: 12.3:1 and 5.1:1, both still AA. The tile reads as
  recessed because it is recessed, not because its text is half erased.
- **A diagonal `COMING SOON` band**, `--ground` with `--tint` on it (12.44:1),
  rotated −8°, clipped to the tile. **No new hue**: the obvious colour for
  "not ready" is amber, and amber is spoken for by the pinned-annotation voice
  — a second meaning on the same pigment is how a palette stops meaning
  anything. The ground is already this family's "chrome, not content" signal,
  which is what a stamp is. It is real text in the flow, not generated
  content: a reader who cannot see the band must still be told, and it sits
  after the title so it reads as "RGCAT — coming soon".
- **The goal clamped to three lines.** Unclamped, the band cut a line in half
  and the tile shipped a sliced word, which reads as a broken render rather
  than a stamp. The clamp is also what makes the band's position predictable:
  capped goal above, bottom-anchored scale below, band in the space left.

Two consequences elsewhere, both load-bearing. The catalogue numeral is
hidden — an unwritten example has a place in the order but nothing catalogued.
And the intro sentence counts announced tiles **separately** (`index.md`),
because it calls everything it counts "a complete architecture documentation"
and an announced tile has no sections at all; folding it into the number made
the page's first claim false. (Since 2026-12-09 the sentence no longer says
"complete": RGCAT documents six sections by its authors' choice, so it now
promises the arc42 structure and says most examples cover all twelve. The
reason for counting announced tiles separately is unchanged.)

`decisions` and `keywords` are not owed, and `scripts/check-system-fields.sh`
exempts an upcoming system from both rather than inviting invented ones — but
it still reports supplying one without the other. The four tile fields are
owed either way: an announced tile that says nothing about what is coming is
just a gap in the grid.

## The invitation

The dashboard asks for examples (2026-09-10). A few thousand people read the
page every month and the corpus grows only when one of them sends something,
so the ask sits where the readers are: one tile in the grid, at the fifth
slot, the centre of a three-by-three block. It is placed by grid cell,
`invite.after` in `index.md` (by catalogue position until 2026-09-25, when
the two-cell featured tile made cells and positions differ; see *Recently
added and featured*), not appended after the last example,
because a card at the end of the grid is the one nobody scrolls to, and a
fixed slot keeps it central as examples arrive. The catalogue numbering runs
past it unbroken: the numeral counts systems, and this is not one.

It is not a system tile, and it is not the announced-example treatment
either. Dashed and recessed says "an example, not yet written". This has
read nothing and summarises nothing, so it takes the family's other surface:
`--ground` with `--tint` on it, the pairing the masthead, the footer and the
`COMING SOON` band already use for "chrome, not content". One dark sheet
among nine paper ones is the eye-catcher the ask needs, with no new hue and
no legend owed, because the ground already carries exactly this meaning. The
distinction is not visual alone: the eyebrow says *An invitation*, the title
is a sentence addressed to the reader, and there is no domain, goal, decision
list or scale to mistake for an audit.

The tile keeps `.ex-tile`'s geometry, stretched link and hover lift, so it
sits in the grid's rhythm and behaves like its neighbours under the cursor.
Its content is front matter on `index.md`, as the endnotes are, because it is
content; the markup is `_includes/invite-tile.html`, the surface is
`_sass/_invite.scss`. The intro sentence's count is untouched: the invitation
is not a landing page and never enters `landings`.

A flower. The invitation carries a piece of the herbarium art in its
top-right corner, from `assets/images/brand/contribution-flower.png`,
decorative and `alt=""`, on the tile and on the `/in-the-wild/` block alike.
It sits where a system tile prints its catalogue number, the one corner this
tile leaves empty, and the eyebrow and title keep clear of it. The include
renders it only when the file exists, so the art can arrive separately from
the markup and an invitation with a broken image never ships. It is not on
the training note: the flower says "grow this collection", and the training
note is not asking for that.

The same component closes `/in-the-wild/` as a block at the measure, after
the last run, with the run heading's serif so it reads as part of that page.
That list grows only when somebody sends a link, and the ask is made once, at
the end, after a reader has seen what an entry looks like. The box is not
`.ex-note`: the wash box is an aside in the reader's own voice, and this is
the site asking for something.

## Recently added and featured

Prototype, 2026-09-25. The question was whether the dashboard should rotate
its order, "example of the week", or sort newest first so the older examples
drift down. Both were rejected for the same reason: `order` is curated. The
first tiles are the most complete starting points, and a first-time reader,
who is most readers, should meet them first. Rotation also renumbers the
catalogue every week, and the numbers get quoted in trainings.

What shipped instead leaves `order` alone and adds two things on top of it.

**A tab for recent arrivals.** A tile whose `imported:` month falls inside
`recent.months` (counted back from the build's month) gets a tab on its top
edge: *Added Sep 2026*. It prints the month and not the word "New", because
the page changes only when the site is rebuilt and nothing guarantees a
rebuild; a dated tab stays true on a page nobody has touched for months.
`recent.since` excludes the founding collection, the nine examples imported
in August 2026, which would otherwise have made the marker cover almost the
whole grid.

**One featured example**, named in `featured` on `index.md` with an `until`
date. It moves to the head of the grid and spans two cells wherever the grid
has two columns, with one figure from its own documentation mounted as a
plate and a sentence in the maintainers' voice on why it is worth reading.
It keeps its catalogue number, so its old slot shows as a gap in the
numbering and nothing else is renumbered. After `until`, or with a system
name that matches nothing, the grid falls back to plain `order` without
printing anything broken.

A tile carries one tab at most (2026-10-30). A featured example that was
also imported recently shows *Featured* only, because two tabs on one tile
read as clutter and *Featured* is the one that explains its position.

It costs no band above the grid. *What the home page owes the fold* spent a
day moving everything that was not an example out of that space, and a
featured strip there would put it back. In the grid it takes one cell more
than the tile it replaces.

Constraints this respects, each for a reason recorded elsewhere here:

- **No new hue.** Both tabs are `--ground` with `--tint`, 12.44:1, the
  pairing the masthead, the footer, the COMING SOON band and the invitation
  already use for the site remarking on its content. Amber stays with the
  review notes.
- **Row alignment.** The tabs are positioned absolutely, top left, half over
  the border, so they add no height, and they never meet the numeral in the
  top-right corner. The featured tile's text column is sized to one ordinary
  tile's content width (C/2 − 36px of a two-cell span), so its goal and
  decisions wrap as they would in any tile.
- **One link per tile.** The tabs and the plate let clicks through to the
  stretched link on the title.
- **Reading order.** The tabs are real text directly after the title, like
  the COMING SOON band. The plate sits left only by grid areas; in the
  source the text comes first.
- **Phones.** Below 43rem the plate is not shown: a diagram at ~290px is
  unreadable and would push every other example ~200px further down. The
  sentence stays, after the byline.

The invitation's slot is counted in cells since this change, so it keeps
the centre of the first three-by-three block with a featured tile present.

Open: the plate is the first imagery in the grid, and a coloured diagram
brings the documentation's own colours onto a dashboard that has none. That
is the example's content, not a per-example colour scheme, so it does not
reopen *Open decision: colour on tiles*; but it should be watched, and a
featured tile may leave `image` out.

## Learn from the originals

The training note (2026-09-10). The arc42 team's note about its training,
headed *Learn from the originals*, with the next date of each course. On the
home page it is the **last tile of the grid, two columns wide**; on
`/in-the-wild/` it closes the page after the invitation. It began the day in
a fourth shell under the home page's endnotes, and moved the same afternoon:
the foot of the page is the part nobody scrolls to, and the grid is where the
reader already is. With nine examples and the invitation the grid holds ten
tiles, and a two-wide twelfth cell closes a three-column grid to four full
rows with no orphan. The span is dropped below 43rem, where the grid has one
column and a span would scroll the page sideways.

It is not an `.ex-tile`: it has several links, so the stretched-link
invariant does not apply, and it takes no lift on hover because it is not a
thing that opens. It is the family's `subtle-ad`, the
component docs.arc42.org, faq.arc42.org, arc42.org and arc42.de render at the
foot of their pages, and it takes the family's class names under the
Same-Name Rule the footer follows: a published interface, matched, keeps its
name.

It is the first thing on this site to spend `--arc42-maroon`, which
`_sass/_tokens.scss` has carried as "sponsor quarantine only" since the
palette was set. The quarantine is the point: the maroon appears in this box
and nowhere else, so a reader who knows the family's note recognises it, and
a reader who does not still sees a colour nothing else on the page uses, on a
hard offset shadow no content surface carries. Both say "an aside from the
maintainers, not part of the examples".

The rows are the next date of **each course**, in date order, not the next
eight dates across all courses as docs renders. On a home page four rows that
show four different courses say more than five rows of which three are the
same one. A course with no admissible date has no row; zero rows degrade to
the sentence and the link. Cancelled and full dates never render, waitlist
renders with a marker, and every row carries a DE/EN badge because language
is a required field of the feed.

The data is a snapshot. `_data/trainings.json` is the expiry-filtered copy
of <https://trainings.arc42.org/api/trainings.json> that
`.github/workflows/refresh-trainings.yml` commits weekly, on demand, and on
the `trainings-updated` dispatch the trainings site sends after its feed
republishes. Nothing is fetched at build or run time. Because the workflow stores the
filtered payload, a date that merely passes changes the file, and after that
commit the workflow starts the deploy in `pages.yml` that keeps "today"
honest. (A push made with the workflow token starts no workflow by itself.) The dispatch is an
accelerator, never a dependency: if it does not arrive, the weekly run bounds
staleness at one week, and a failed fetch keeps the last snapshot.

Two departures from docs' copy of the component. The kicker is real text,
not generated content, because "from the arc42 team" is the disclosure a
screen-reader user most needs before the heading. And the heading is an `h2`
at this site's scale, because here it heads a block of its own rather than a
footnote under an article.

## The filter is gone

The dashboard filter (label, search input, live count, empty state,
`filter.js`) was removed on 2026-08-12, answered by one question: what did it
do that ⌘K does not? It substring-matched a hidden front-matter haystack;
`search.json` indexes the **full body text of every section**, where the words
a reader actually types — "Drools", "template method" — live. The filter's
reach was a strict subset of the search's, it carried a standing trap (it
matched `technologies`, which appear nowhere on the tile, so a hit could look
like a false positive), and its own header comment set its ceiling at ~15
examples. At six, the eye narrows a visible grid faster than typing does.

Two things replaced it, neither optional: the tile front matter it used to
match moved into `search.json`'s landing records, so nothing stopped being
findable; and the intro sentence now states the collection's size from a
computed count (`index.md`) — at rest, the old page never said six examples
existed until you typed. If the corpus ever approaches the old ceiling, the
thing to build is a row of domain facets — which needs the closed vocabulary
below — not a text box.

## In the wild — a bibliography, not a second dashboard

`/in-the-wild/` lists arc42 documentation we link to but do not host, from
`_data/in-the-wild.yml`. Expected size 10–40 entries. Component `.ex-wild`,
styles in `_sass/_in-the-wild.scss`.

**The name is load-bearing** (renamed from "Elsewhere", 2026-08-09). The home
page hero is a *herbarium*: specimens collected, pressed and mounted in one
identical format. *In the wild* is the exact complementary category — the same
plants, where they actually grow, uncollected by us. The site's own metaphor
therefore carries the distinction this page has to make, before the disclaimer
says a word. Nothing else on the site depends on the word, but a rename back to
something inert would cost that.

**It has no tiles, and that is the design.** A dashboard tile is not a card, it
is the summary of a completed audit: `domain`, `main_goal`, three `decisions`,
three `technologies`, `scale`. Every one of those fields can only be filled in by
someone who has read all twelve sections. For a link nobody here has audited, a
tile would be either half-empty or fabricated — so the data file deliberately
has no field to put in one.

What the page uses instead is **genre**. Name, byline, description, note, a
column of labelled facts, a rule between entries: that is a bibliography, and a
reader identifies it as a different kind of thing from a dashboard before
reading a word of the disclaimer. This matters because the Visible-Token Rule's
sibling constraint applies here too — a purely visual distinction must never be
the only signal. "The same tile with a dashed border" was considered and
rejected for exactly that reason: near-equivalence is what implies equivalence
of quality.

**The list is grouped into runs** (2026-08-11), named and ordered in
`_data/in-the-wild-runs.yml`, with each entry naming its run in `group`. The
order is editorial and roughly easiest-first, and nothing is sorted at render
time. A run is marked by space and a Caslon heading, pointedly not by a rule:
there is already a rule between entries, and two breaks on one axis leave only
weight to tell them apart. An entry whose `group` matches no run renders
unheaded at the foot of the page and fails `make check`.

**Every entry is addressable.** Its `<li>` carries the slugified title as an
`id`, `search.json` emits one record per entry pointing at that anchor rather
than one record for the whole page, and from eight entries up the page renders a
contents block listing every title under its run. Below eight, every run heading
is already on screen and an index would print each title twice for nothing.

**The facts are a labelled `<dl>`, not a hairline facts line** (2026-08-11).
Four rows in a fixed order, Sections first because it is the question every
visitor has. An absent licence prints "not stated" and an absent language prints
"English", so the first three rows always render and only `year` can be missing;
that fixed order is what lets a reader compare a value to the same value one
entry below. Above 1040px the `<dl>` is a 200px rail beside the reading column,
with one continuous rule per run; below that its rows wrap into a single line
under the entry.

`sections` is the one value printed twice, and deliberately: in the rail, where
it can be compared down the page, and beside the kind chip above the title,
where it arrives *before* the decision it informs. On a phone the rail lands
after 150 words of our opinion, which is the same fault this page already fixed
by moving the destination host up to the byline.

Two smaller departures, both deliberate:

- **Links open in the same tab**, unlike the external links in the footer. A
  page whose entire content is off-site links would spawn one tab per click,
  and WCAG 2.2 §3.2.5 asks us not to open windows without warning. The
  destination host is printed under the title beside the author; showing where a
  link goes *is* the warning, and that only works while it is visible at the
  moment the reader decides to click. For the same reason these links carry no
  `rel="noopener noreferrer"`: see `_includes/in-the-wild-entry.html`.
- **The disclaimer appears once**, in the framing paragraph, not per entry.
  Thirty repetitions of "not reviewed" is noise.

**An entry may now carry more than one link** (2026-08-15). It could not until
then, and the rule was inherited rather than reasoned: one link per *tile* is
the stretched-link invariant of `.ex-system-tile`, and `.ex-wild` has no
stretched link, so nothing structural was ever at stake here. What is at stake
is the same-tab rule above, and each of the three link sites answers it its own
way:

- The **title link** is the documentation, always, and prints its host on the
  byline beneath it. An entry whose title link points at a project's home page
  instead has become an advertisement.
- **`links:`** is up to three labelled rows at the foot, under the note's
  signature, for where the project lives: its own site, its source, its
  maintainer. The link text *is* the bare host, so the warning is the link. A
  `<dl>`, so the `<dt>` supplies the accessible name that "swcode.io" alone
  cannot. The labels are a closed vocabulary for the same reason `kind` is: the
  block earns its place only if a value can be compared to the same value one
  entry below. Never funders or commissioning bodies, which are provenance and
  belong in the note.
- **The note is markdown** and may link inline. Here there is no host to print,
  so the schema requires the *link text* to name the destination. The case that
  bought this was "openCode, the German public sector's Platform for Digital
  Sovereignty", where the useful part is the aside that it is not `opencode.ai`.
  A labelled row cannot make that remark; a sentence can.

Link rot is the page's one running cost, and it grew with the above:
`check-external-links.sh` now reads markdown link targets out of notes as well
as `url:` keys, because a dead link inside a sentence is worse than a dead one
in the rail. The sentence goes on asserting whatever it claimed about the
destination. `make check-external` reads the data
file and requests every URL; it is **not** part of `make check` or
`make check-links`, because a build must not fail over somebody else's server.

## Site-local components

All prefixed `.ex-`, never `.arc42-`. Per the **Same-Name Rule**, a family class
name is a published interface; a component that deviates from the family spec
takes a different name rather than shipping a second incompatible design under
a shared one.

- **`.ex-tile`** — dashboard tile. Neutral paper, hairline border, flat at rest,
  hover-lift (the one sanctioned dynamic shadow). Stretched link: one real `<a>`
  expanded by a pseudo-element, so exactly one link per tile reaches the tab
  order and the accessibility tree. Its boundary is `--wash-edge` (4.00:1 on
  its own paper, 3.48:1 on the field), not a hairline: the border and the
  field step are together the entire difference between an object and a sheet
  of paper.

  **No pills at all** (2026-08-11): `decisions` is a plain list of at most three
  clauses, and `technologies` — the last chip row to survive on the dashboard —
  no longer renders on the tile. The chips were a fourth texture, the loudest
  one, repeating what the decisions had usually just said in words. They render
  in full on the system's own page and are indexed on the landing record in
  `search.json`.

  **And no tagline** (2026-08-12). Removing the chips took away the tile's
  newest information and left its most redundant: `tagline` and `main_goal` were
  two paragraphs saying one thing on half the corpus — "Broken-link checker for
  generated HTML documentation" directly above "Find broken links and missing
  images in generated HTML". The goal is the sentence that tells one example
  apart from another, so the goal is the one that stayed. The second paragraph
  also cost the row its alignment: two blocks wrapping to different depths put
  the decision list at a different `y` in every tile, and comparing across a row
  is the one thing a dashboard is for. A tile is now domain, number, title,
  goal, three decisions, scale — and the six titles sit on one baseline.

  **A creator byline, on third-party tiles only** (2026-08-12). A third-party
  system — `contributed: true` in its front matter, a dedicated boolean
  because `imported:` is a date every system carries — closes its tile with
  one muted line, "Created by Umweltbundesamt (UBA)", derived from the
  `attribution` field the overview page already prints. Site-authored tiles
  show nothing: the line credits the creator on the page most visitors see,
  it does not caption every tile. The verb is "Created", not "Contributed"
  (2026-08-12): the corpus holds both an actively contributed documentation
  (UBA, by Freigabe) and a licence-based import (docToolchain, MIT), and only
  creation is true of both. It is plain text, never a link — one
  link per tile is the stretched-link invariant — set a step below the scale
  line at 0.8125rem `--muted`. The placement is the alignment argument: title,
  goal and decisions are what a reader compares across a row, and a
  variable-height line anywhere above the bottom tier would push all of them
  off the shared baseline on exactly the tiles that carry it. So it renders
  last, under the scale line's hairline, where it costs only its own height.

  The grid itself is capped at `--measure-wide` (2026-08-12). It had no
  `max-width` at all, so it ran the full shell: 4 × 320px at 1440 *and* at 1920,
  six tiles landing 4 + 2 with half an empty row before the footer, and a track
  narrow enough to wrap three of the six domain eyebrows onto two lines. The
  cap was already written for this element in `_sass/_tokens.scss` and had never
  been applied to it.
- **`.ex-chip`** — the kind label on `/in-the-wild/`, and since 2026-08-12 the
  only chip on the site, styled in `_sass/_in-the-wild.scss` where its only
  user lives. Deliberately *not* `arc42-tag`: the family spec for that is
  "site-hue wash, always links", and this is neither. **A value earns a pill
  only if it can recur.** The dashboard carried 58 chips across six tiles with
  55 singleton values and lost them all (2026-08-11); the system facts block
  kept its three chip rows a day longer and lost them on two counts. The
  count this rule asks for: `technologies` measured 15-of-17 singletons,
  `keywords` 3-of-3, and `decisions` are one-off clauses by definition. And a
  second fault the dashboard never had: the facts chips were non-interactive
  bordered rounded boxes one scroll above the section grid's 24 bordered
  rounded cells that really are links, so the one shape that page teaches to
  mean "click me" was worn by things that do nothing. The facts block now
  prints decisions as the same plain list the tile uses and technologies and
  keywords as middot-separated plain text, the way `/in-the-wild/` prints its
  facts. The surviving chip passes both halves of the law: `kind` is a closed
  three-value vocabulary that recurs by construction, and nothing box-shaped
  on its page is a link. The `--tech` mono variant died with the facts chips.
- **`.ex-wild`** — the external reading list. Defined as much by what it
  omits as by what it has: no border, no fill, no radius, no hover-lift, no
  stretched link, no catalogue number, and **exactly one chip** — `kind`, from a
  closed vocabulary (`Production system` · `Invented subject` ·
  `Student coursework`), above the title with section coverage printed beside it
  as plain text (2026-08-11). Everything else that was a chip is one line of
  plain text under the byline. Eighteen pills across five entries were the most
  clickable-looking things on a page where the title was then the only link, and
  at one weight they gave a reader nothing to rank. Since 2026-08-15 an entry
  may also carry inline links in its note and a `.ex-wild__also` block of up to
  three at the foot; the chip argument is unchanged, because none of those are
  box-shaped either. See the section above.
- **`.ex-review`** — an arc42 review note (2026-08-14): a subjective remark by
  a named arc42 maintainer, pinned into a section's prose at the passage it
  discusses, the way a comment lands in an architecture-documentation review.
  The corpus imports documentation **as-is**, so the one voice on a section
  page that is ours must never be mistakable for the content it interrupts —
  the note wears the pinned-annotation treatment (`--wash-calm`, hairline,
  offset shadow), two devices apart from the blockquote-with-rule the imported
  originals use for their own asides. It also sits **off the prose grid**:
  stepped in from the left at every width, and from 1250px up overhanging the
  column's right edge into the empty paper beside the measure (budget measured
  at the declaration in `_sass/_review.scss`) — aligned flush, it read as one
  more text box in the document's own flow, the opposite of its job. It opens
  with a head row: the **review
  pin** glyph (`_includes/review-pin.html`, the ball-head pin the shadow
  metaphor implies, `aria-hidden`), the uppercase kind label, and the
  reviewer's name. The note also carries the site's one content-page dose of
  colour (2026-08-14): the pin's ball-head and a 4px strip along the card's
  top edge are `--arc42-amber` — the family's sticky-note colour, which is
  what the pinned-annotation metaphor says this card is. That is amber's
  registered second surface job (declared with measurements at
  `_sass/_tokens.scss`); the disclaimer wears the same strip, the
  source-and-licence note pointedly does not — the accent belongs to the
  review voice, not to pinned annotations in general. All of it decorative:
  amber is 1.3:1 on the wash, so the hairline, shadow and labelled head row
  carry the boundary, and the label carries the meaning — a visual mark is
  never the only signal. Authoring is **sidecar** (ADR-0009, 2026-08-14,
  superseding the first day's inline-capture model): note texts live in one
  review report per system, a YAML file per slug in `_data/reviews/` — deliberately
  outside the author's directory, because the review is the maintainers'
  voice, not part of the contributed work — and the section `.md` carries a
  one-line marker, `{% include review-note.html id="…" %}`, at the commented
  passage, while `_originals/` stays the untouched as-is proof. Each note has
  a `title` (the finding's headline) and an anchor. The framing — these are
  our subjective opinions, the original is unchanged — appears **once per
  system** on the overview, per the in-the-wild precedent that a disclaimer
  repeated per instance is noise; it is **derived from the report file's
  existence**, not flagged, so a stale flag cannot exist. Beneath it, the
  **findings list**: one line per note — location, headline, reviewer —
  linked to the note's anchor; the full text renders solely at the passage,
  never twice. `check-review.sh` in `make check` holds the marker⇔entry
  bijection both ways, entry completeness, signatures, and orphaned reports.
  Styles: `_sass/_review.scss`, ratios recorded at the declarations.
- **`.ex-spine`**, **`.ex-rail`**, **`.ex-stepper`**, **`.ex-sectiongrid`**,
  **`.ex-facts`**, **`.ex-pinned`**.

The **pinned-note shadow** (`3px 3px 0 0 var(--ground-deep)`, zero blur, zero
spread) has exactly one genre here: annotations pinned onto the page, which is
what the family reserves it for. Until 2026-08-14 that meant one element, the
source-and-licence note on a system overview; it now also marks the arc42
review notes and their overview disclaimer — the same genre, our voice pinned
onto somebody else's document, never headings and never cards at rest.

## The 42 family menu

The family component ([family-menu concept](https://github.com/arc42/meta.arc42.org/blob/main/wiki/concepts/family-menu.md)
in meta.arc42.org), added
2026-11-02: a **42** button at the right end of the bar that opens a popover
naming req42, arc42 and systems42, with this site's entry marked "You are
here". It keeps the family class names (`.family-*`) under the Same-Name Rule,
because the structure is the family's. Data: `_data/family.yml`. Markup:
`_includes/family-menu.html`. Styles: `_sass/_family.scss`. Behaviour:
`assets/js/family-menu.js`. Until 2026-11-05 the footer repeated the three
links as "The 42 family: req42 · arc42 · systems42"; that line is gone, so the
menu is now the only way to the sibling sites, and it needs JavaScript.

What is this site's own:

- **The panel opens with the spine.** A site with no hue has no colour to give
  a popover except its device, and the sheet that drops from a bar ending in
  the spine carries the same edge. It is `_includes/spine.html` itself, so the
  segments still come from `_data/spine.yml` and stay decorative. Paper below
  it, so every text pair is one the site already measures.
- **A floating shadow, not the pinned-note one.** The hard offset belongs to
  annotations pinned onto the page (end of *Site-local components*, above).
  An open popover floats above the page, which is what the search panel's
  shadow already says.
- **The bar's layout contract.** Search and the button share
  `.ex-masthead__tools`, which wraps as one piece; below 1020px it takes the
  full second row, field stretched and "42" at its right end. The popover
  hangs from the button's right edge, so the button must stay the rightmost
  item of its row at every width.
- **Focus.** The panel's links sit inside `.ex-masthead` in the DOM but on
  paper, so they take `--focus-ring` (14.12:1), not the amber band ring, which
  measures 1.5:1 on paper.
- **"You are here"** wears the ground with `--tint` (12.44:1), the pairing of
  the COMING SOON stamp: chrome, not content, and no new colour.

The two family dots, `--family-arc` and `--family-req`, are the only colours
this component adds. They are shared with docs and systems42, decorative
(each sits next to its site's name in text) and neither is a signature hue in
BRAND.md's registry. The family still owes an ADR for them.

## Surfaces

Three tinted surfaces plus the code wash, each with one job — the family cap:

| Token | Job |
|---|---|
| `--wash-calm` | the kind chip, facts block, pinned note, code — and the dashboard field |
| `--wash-active` | the current row in the rail |
| `--wash-hover` | every interactive hover fill |
| `--wash-border` | hairlines and `::marker`s — decorative, 1.98:1 |
| `--wash-edge` | component boundaries — **4.00:1** on paper, **3.48:1** on the field; the tier that must be seen |

**The edge tier is new (2026-08-12) and it exists because the old table was
wrong.** `--wash-border` was described here as "the border tier that must be
seen" and measures **1.98:1** on `--paper` — two thirds of the 3:1 WCAG 1.4.11
asks of anything that identifies a component. It was drawing decorative
hairlines and `::marker`s *and* the outline of the dashboard tile, whose fill is
`--paper` on a `--paper` page: **1.00:1**, so that one line was the only thing
making a tile a tile. Six examples read as a single grey field, and the filter
input's border — the filter has since left, see above — failed outright with
no decorative argument available.

`--wash-edge` is 60% of the ladder, `#827d78`, measured — resolved and read
back from a canvas in headless Chromium, which reproduces the recorded 55%
literal byte for byte by the same route. It was 55% for part of one day: the
50% step was rejected because it resolves to `#95918e` at 3.07:1, a pass one
rounding step wide, and this site does not record ratios it would not defend —
and then the dashboard gained its `--wash-calm` field, against which the 55%
step is 3.04:1, the same one-rounding-step pass one surface later. At 60% the
edge clears both of its neighbours with room: 4.00:1 on paper, 3.48:1 on the
field, against ~1.25:1 for the divider inside the tile — two tiers apart
enough to read as two.

The tier holds every whole-surface click target's boundary, and that is now
two components: the dashboard tile, and (2026-08-12, later than the tile and
by the tile's own argument) the section grid's twelve cells, which had been
left at `--wash-border` — the same 1.98:1 fault on the site's other
whole-cell target. The grid sits on paper with paper-filled cells, so its one
measured pair is 4.00:1; its hover state needed no matching change, because
the hover border is `--ground-deep` (14.12:1 on paper) over a `--wash-calm`
fill, still tiers above the new rest state.

## Measure and breakpoints

Prose caps at `--measure: 68ch`. Non-prose blocks (tables, diagrams, code) may
take `--measure-wide` (~116ch) and scroll inside their own container — the page
body never scrolls sideways.

**1ch is 11.016px**, measured from the shipped woff2 and not estimated. CSS
defines `ch` as the advance of `0`, which Atkinson Hyperlegible Next sets at
648/1000 em, so at the 17px body size it is 11.016px and `--measure` renders at
749.1px. The 9.35px this section used to quote is the advance of `n` (550/1000):
a different letter, and 0.85 of the right number.

`/in-the-wild/` has exactly one breakpoint, **1040px**, and the shell has two
widths either side of it: the measure plus its own padding below (797.1px), the
measure plus the 200px rail and its gap above (1029.1px). The reading column is
68ch on both sides. The derivation is in `_sass/_in-the-wild.scss` at the
declarations.

The systems rail collapses at **1040px**, and it collapsed at 940px until
2026-08-11, which was wrong by one letter. `_sass/_rail.scss` put 1ch at 9.35px
and attributed it to the `0` advance; 9.35px is the advance of `n`. At the real
11.016px the railed layout gives 1056px → 68.1ch, 1040px → 66.6ch, 1022px →
65.0ch and 940px → 57.6ch, so the old breakpoint sat 7ch below the floor the
same comment invoked. 1022px is where the prose breaks and 1040px is the
nearest step that clears it with room. 1024px was rejected: it clears by 0.18ch,
and it is a tablet width.

**Both rails on this site now collapse at 1040px** — the systems rail and the
one on `/in-the-wild/` — by different arithmetic and to the same answer.

The **masthead** has its own breakpoint, the width where the brand, the nav and
the search field stop fitting on one line. It was 940px until 2026-11-05 and is
**1020px** since "By Section" joined the nav (see *Cross-system section views*).
It is measured, not estimated, and it is not the rail's number;
`_sass/_masthead.scss` says both at the declaration.

Below the rail breakpoint the rail becomes a horizontal scrolling strip rather
than disappearing: a twelve-part document must stay navigable on a phone.

Two things keep the strip useful past section 2 (2026-12-14, critique F4 and
F20):

- **It opens at the section being read.** `assets/js/rail.js` sets the
  strip's own scroll position once on load, to the pill before the current
  one when both fit and to the current one otherwise. It never scrolls the
  page and does not animate. The strip snaps pills to 32px from its edge
  (`scroll-padding-left`), so a sliver of the earlier pill always shows that
  the strip continues to the left. Without JavaScript the strip opens at
  section 1, as before. The same script brings the current item into view
  in the desktop rail when a short window makes that column scroll.
- **The end of the page leads back to it.** Below 1040px the masthead is not
  sticky and the strip is at the top of a page that can run to 9,000px on a
  phone, so the stepper carries a third row, "All sections of RGCAT ↑",
  linking to `#ex-rail`. It is hidden from 1040px, where the rail is a sticky
  column and always in view.

## Open decision: colour on tiles

Tiles are currently **neutral**, and the domain is carried as text. This was a
deliberate choice at design time, and it has a cost worth restating: the site's
subject is variety across domains, and none of that variety is expressed in
colour — the spine is the only colour on the page.

The hook for changing it is already in the markup: every tile carries
`data-domain="<slugified domain>"`. Turning that into quality.arc42.org's
`--cat` mechanism is one attribute selector setting one custom property, with no
template edit and no content migration.

If it is ever taken up, two things must come with it, not after it: a **legend**
(colour must never be the only category signal) and a **fixed domain
vocabulary** (today `domain:` is free text).

That second condition is stronger than it sounds, and it is now measured: the
six `domain` values are six distinct strings for six systems, so the mechanism
would today produce **six colours for six single-member categories**, plus a
legend of six entries with one item each. That is not a category system, it is a
colour-coded list. Two of the values also carry two axes in one slash
("Personal / fitness tracking" is audience plus domain, "Embedded / law
enforcement" is platform plus sector), and three of six wrap to two lines at
1440px and push their tile titles out of alignment across a row.

So the vocabulary has to close **before** the hook is switched on, not with it:
terms that can recur, at most 18 characters (the eyebrow track is ~174px after
the catalogue number's 3rem clearance), no "/" in a value, and a
`check-system-fields.sh` beside the existing wild-fields check to hold it.

**Decided against closing it, for now (2026-08-12).** The taxonomy question
was put directly — close `domain` into a fixed vocabulary, or go loose the way
docs.arc42.org tags its tips — and the answer was keywords. `domain` stays
free text on the eyebrow, and the corpus gains an optional `keywords:` axis
instead (`_systems/_TEMPLATE/index.md`): loose like blog tags, reusing the
docs.arc42.org tip vocabulary where it fits, so the two sites stay searchable
in the same words. The two are different axes and must not be conflated — the
domain says what the *system* is, keywords say what the *documentation
demonstrates*. Keywords render as plain text on the system's own page, are
indexed by the site search, and never appear on the tile.

**Keywords adopted corpus-wide (2026-08-12, follow-up).** The optional
`keywords:` axis is no longer optional in practice: all seven systems now
carry 3–5 values from one deliberately small shared vocabulary — ten terms,
every one taken verbatim from docs.arc42.org's tip keyword index, every one
used by at least two systems (median recurrence 3). The axis means what the
template says it means — what the *documentation* demonstrates, never what
the system is — and its first use, which had conflated it with `domain`, was
repaired to match. The owed `check-system-fields.sh` now exists beside the
wild-fields check and is wired into `make check`: it holds the five tile
fields present, the silent `limit: 3` on decisions honest, and every keyword
lowercase-kebab, without closing the vocabulary. An "all keywords" index page
stays deferred, on the same precedent as the cross-system section views: it
is worth building once recurrence makes it more than a table of contents.

The consequence for this section is honest bookkeeping: the precondition for
colour is now unmet by decision, not by omission. The `data-domain` hook stays
in the markup at zero cost, but the tint stays off until someone reopens the
vocabulary question — and the site's colour story below the hero is the wash
ladder (see *The field*), not hues.

## Cross-system section views

Built 2026-08-23. `/sections/` and twelve pages under it, one per arc42
section, each gathering that section from every documented system. The
deferral this replaces said the idea was worth building "once there are enough
examples for a comparison to say something", and that is the condition that
changed.

Each page carries two bands. **Worth starting with** is maintainers' voice: a
system, and one line saying why that section of that document repays the time.
**This section in every documentation** is generated and complete. The first is
an opinion, the second is a fact, and the fact sits directly under the opinion.

Above each page's title sits a small uppercase eyebrow, "arc42 section 5"
(`.ex-sechead__num`, `_sass/_sections.scss`), in `--muted` like the domain
eyebrows on system pages. The title alone says "Building Block View"; the
eyebrow is the number readers navigate arc42 by, and it ties the page to the
rail and the twelve-cell grid, which lead with the same number. The design
hook flags it as a kicker; the maintainers confirmed it as intended on
2026-12-14, together with the domain, invitation and training eyebrows, and
those findings are silenced in `.impeccable/config.json`.

The curated band is declared per system, in `highlights:` in its own
`index.md`, because a central section-picks file in `_data/` is exactly the registry
`_includes/system-context.html` forbids, and it would be the file nobody
remembers to revisit when a system is added.

The loop runs over system LANDING pages and then resolves each system's file
for this section by path. It does not select section documents with
`where: 'order', 5`, which is the trap this design walked up to and stepped
around: landing pages carry `order` too, for tile placement, so that filter
works only by accident of every landing order being at least 10.

docs.arc42.org links its twelve section pages here. It learns exactly one thing
per section: a URL, in its own
[sections file](https://github.com/arc42/docs.arc42.org-site/blob/main/_data/sections.yml). No data crosses the
boundary, not system names, not depth, and above all not a count. A JSON feed
was considered and rejected: the family already runs one for training dates, so
the pattern is proven, but a feed only earns its keep if the consumer renders
something that varies, and docs deliberately renders nothing that varies.

The price of that decision is that a renamed route here 404s there silently, so
`scripts/check-sections.sh` asserts the twelve route slugs are exactly the
section filenames in `_systems/_TEMPLATE/`. That check is what stands behind
the twenty-four outbound links. It also asserts that every `highlights` entry
names a section its system actually has, because such an entry renders nothing
at all rather than a dead link.

### Sections the original leaves out

Added 2026-12-14. Every system has twelve section files, because the rail and
the stepper expect twelve, and where the authors wrote nothing for a section
the file says so in one line. Those files carry `not_in_original: true` in
their front matter. Before the flag, such a file looked exactly like a
documented section everywhere: a reader picking "2 Architecture Constraints"
from RGCAT's overview landed on one sentence, and `/sections/02/` listed
RGCAT under "This section in every documentation", which was not true.

The flag changes three places, and none of them hides the file:

- **The overview grid** draws the cell as an absence: dashed edge at the same
  `--wash-edge`, numeral and name in `--muted`, and the words "not in the
  original" under the name. The words carry the meaning; the styling agrees
  with them. The cell still links, because the sentence on the other side
  often says where the material went (RGCAT's constraints are on its
  Inception Canvas). "Start reading" goes to the first written section.
- **The rail** sets the name in italic and `--muted`, dashes the pill on the
  phone strip, and gives screen readers "(not in the original)". The rail
  has no room for the visible phrase, so italic is the cue that does not
  depend on colour.
- **The cross-section page** leaves the system out of "This section in every
  documentation" and names it in one sentence after the list, "Left out of
  the original documentation of …", linked to the system's overview. A
  flagged section is never a pick.

The wording is "not in the original" and not "missing" or "not documented".
These are other people's documents, and leaving a section out is often a
choice the authors made on purpose, as RGCAT's overview says.

`scripts/check-sections.sh` holds the flag to the file in both directions: a
short file that reads as a placeholder must carry it, a file with more than
80 words must not, and a highlight may not name a flagged section.

### Blank table rows in imported examples

Also 2026-12-14. HtmlSanityCheck and MaMa-CRM were converted from AsciiDoc,
and the conversion left a `| | |` line after every table row, 158 blank rows
in all. `_plugins/empty-table-rows.rb` drops rows whose cells are all empty
`<td>` at build time, on the `systems` collection only. The authors' Markdown
stays as imported, so a re-import needs no second clean-up. Header rows are
not touched.

The same reasoning keeps identifiers whole. Requirement and decision tables
lead with plain-text IDs (G-1, QS-2, R-001, ADR-12), and the hyphen let the
browser break them into "G-" and "1". `_plugins/table-id-cells.rb` marks a
cell holding one hyphenated token of at most 16 characters with
`ex-nobreak`, which `_sass/_content.scss` sets `nowrap`; about 80 cells
across six examples. A non-breaking hyphen in the source would have done it
too, but it changes what a reader copies and what search finds.

In the masthead nav since 2026-11-05, as **By Section**, the first item. Until
then the only way in on this site was a sentence in the home page endnotes,
below every example tile, and the pages were better known from docs.arc42.org
than from here. It goes first because it is the site's own content read across
the corpus; In the Wild links to other people's sites, and Contribute and About
are about this one. The label names the axis rather than the thing: on a system
page the rail already lists that document's twelve sections, and a nav item
called "Sections" would read as those.

Since 2026-12-14 the item is marked on the twelve pages under `/sections/` as
well, with `aria-current="true"` there and `"page"` on `/sections/` itself.
Before, the exact-URL test left those pages with no current item at all.

The layout consequence the deferral anticipated was the masthead breakpoint.
A fourth item moved it from 940px to 1020px. Between those widths the bar
would otherwise have wrapped to two rows while still sticky, which is the
occluded-anchor bug that breakpoint exists to prevent.
