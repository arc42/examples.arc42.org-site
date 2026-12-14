---
layout: system

permalink: /systems/rgcat/

title: RGCAT
tagline: Geometry coverage analysis for roboforming process data.

domain: Academia and research

highlights:
  - section: 9
    why: thirty-seven short ADRs, grouped by decision area in one table
  - section: 6
    why: one analysis run drawn twice, as overview and in full detail
  - section: 3
    why: says plainly what the toolkit is not responsible for

main_goal: >-
  Turn tabular roboforming geometry data into reduced representations and
  clusters, find the regions the process has not covered, and make every run
  reproducible enough to compare one pipeline variant against another.

decisions:
  - One YAML config selects every pipeline stage
  - Stage packages behind a single central runner
  - Every run writes an immutable artifact folder

technologies:
  - Python
  - PyTorch
  - HDBSCAN

keywords:
  - adr
  - runtime-view
  - building-block
  - lean

scale: Master's thesis · Ruhr-Universität Bochum · 37 ADRs

order: 100

# ---------------------------------------------------------------------------
# Provenance. RGCAT is Per Starke's master's thesis project at Ruhr-Universität
# Bochum, supervised by Jan Schäfer; the LICENSE names both as copyright
# holders. Snapshot of docs/arc42/ at commit c4b7b22 (2026-08-09), imported
# 2026-12 under the MIT licence. The original covers arc42 sections 1, 3, 4,
# 5, 6 and 9 by the authors' choice; the other six say so in one line.
# The Mermaid blocks are kept as in the original and rendered to SVG by the
# build (_plugins/mermaid.rb); the alt lines after them are ours.
# ---------------------------------------------------------------------------
attribution: Per Starke & Jan Schäfer, Ruhr-Universität Bochum
contributed: true
licence: MIT
licence_url: https://github.com/Per-Starke/RGCAT-Roboforming-Geometric-Coverage-Analysis-Toolkit/blob/main/LICENSE
source_url: https://github.com/Per-Starke/RGCAT-Roboforming-Geometric-Coverage-Analysis-Toolkit/tree/main/docs/arc42
imported: 2026-12
---

![RGCAT logo: a formed sheet-metal surface rendered as a coloured mesh above
the wordmark](images/rgcat-logo.png)

**RGCAT**, the Roboforming Geometric Coverage Analysis Toolkit, is a Python
toolkit for *roboforming*: incremental sheet forming, in which robot arms push
a blank into shape along a path instead of pressing it in a die. A campaign of
such runs produces a table of geometries. RGCAT works out which shapes the
campaign has not made yet, where the covered region of the geometry space has
holes, and which candidate geometry would fill the largest of them.

**Per Starke** built it as a master's thesis at Ruhr-Universität Bochum,
supervised by **Jan Schäfer**, and wrote the architecture documentation
alongside the code. The project has its own
[home page](https://rgcat-toolkit.github.io/).

## What to read it for

Section 9 holds thirty-seven ADRs, written as the toolkit grew. The early ones
are two or three sentences each: status, date, the decision in one line, and
a short reason. The later ones, for larger decisions such as Optuna tuning
and the analytical extension evaluation, switch to context, decision and
consequences. A table at the
top of the section groups them by decision area, so a reader can find the
records behind reproducibility or gap analysis without reading all of them.

The runtime view draws the same configured analysis run at two levels, a
grouped overview and a package-level sequence, and then adds a flowchart for
the representation branch alone. Section 3 lists what RGCAT does not do:
collect production data, manufacture or measure geometries, or train the
downstream networks.

## Six sections, by choice

The documentation covers arc42 sections 1, 3, 4, 5, 6 and 9. The authors say
in their README that the set "intentionally documents only the arc42 sections
that are most useful for the current project". The other six sections on this
site say so in one line, and point to the canvases below where they cover the
same ground.

## Two canvases

The project also filled in two arc42 canvases: an Architecture Inception
Canvas in March 2026 and an Architecture Communication Canvas in August. Both
are shown as the authors made them.

![Architecture Inception Canvas for RGCAT, dated 27 March 2026: business case,
functional overview, quality goals, business context, organisational and
technical constraints, architectural hypotheses, and technical challenges and
risks](images/architecture-inception-canvas.webp)

![Architecture Communication Canvas for RGCAT, dated 8 August 2026: value
proposition, key stakeholders, core functions, quality goals, core decisions,
technologies, business context and module diagrams, and risks and open
issues](images/architecture-communication-canvas.webp)

## Licence

RGCAT and its documentation are **MIT-licensed**, copyright Per Starke and Jan
Schäfer. You may copy and adapt these chapters, including into closed
documentation of your own, as long as the licence notice travels with what you
take. The notice is in the
[RGCAT repository](https://github.com/Per-Starke/RGCAT-Roboforming-Geometric-Coverage-Analysis-Toolkit/blob/main/LICENSE).
The two canvas templates carry their own CC BY-SA 4.0 notice, printed on each
canvas.

This page reproduces the documentation as of August 2026. The original draws
its diagrams in Mermaid; they are shown here as rendered images.
