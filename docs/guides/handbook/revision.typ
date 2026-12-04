#import "lib.typ": *
#set document(title: "AgriAgent Final Year Project — Revision Sheets", author: "AgriAgent team")
#set page(paper: "a4", margin: (x: 1.3cm, top: 1.5cm, bottom: 1.3cm), numbering: "1",
  header: context { if here().page() > 1 { set text(font: "Inter", size: 8pt, fill: c-muted); [AgriAgent · Revision sheets]; h(1fr); let on = query(heading.where(level: 1)).filter(h => h.location().page() == here().page()); let hs = query(selector(heading.where(level: 1)).before(here())); if on.len() > 0 { on.first().body } else if hs.len() > 0 { hs.last().body } } })
#set text(font: ("Noto Serif", "Noto Sans Symbols 2", "DejaVu Sans"), size: 8.8pt, lang: "en")
#set par(justify: true, leading: 0.58em, spacing: 0.8em)
#show heading: set text(font: "Inter")
#show heading.where(level: 1): it => { pagebreak(weak: true); block(width: 100%, inset: (bottom: 5pt), stroke: (bottom: 1.2pt + c-def))[#text(size: 15pt, weight: "bold", fill: c-def, it.body)]; v(0.3em) }
#show heading.where(level: 2): it => block(above: 1.1em, below: 0.5em)[#text(size: 11.5pt, weight: "bold", it.body)]
#show heading.where(level: 3): it => block(above: 0.9em, below: 0.4em)[#text(size: 10pt, weight: "semibold", fill: c-def, it.body)]
#show heading.where(level: 4): it => block(above: 0.8em, below: 0.3em)[#text(size: 9.5pt, weight: "semibold", it.body)]
#set math.mat(delim: "[")
#set math.vec(delim: "[")
#set table(stroke: 0.5pt + luma(190), inset: 4pt)
#show table.cell.where(y: 0): set text(weight: "bold")
#show table: set par(justify: false)
#show raw.where(block: true): it => block(fill: luma(246), inset: 6pt, radius: 2pt, width: 100%, text(size: 8.5pt, it))

#align(center)[
  #text(font: "Inter", size: 18pt, weight: "bold", fill: c-def)[AgriAgent: A Safety-Gated Zero-Shot Vision Pipeline for Crop–Weed Spot Spraying]
  #v(0.1cm)
  #text(font: "Inter", size: 11pt)[Revision sheets · the night before 8 Dec 2026 · numbers, rules, contrasts, probes]
]
#tip(title: "What this is")[
  The condensed version of the Structured handbook: every number, rule list, contrast table and the top probes, for the night before. Nothing here is new: if a line is unclear, the handbook explains it (same module numbers).
]
#outline(depth: 1, title: [Contents])

#include "build/index_rev.typ"
