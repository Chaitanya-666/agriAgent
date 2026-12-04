// Shared styles and boxes for the EBFM structured notes.

#let c-def = rgb("#3b5b92")
#let c-formula = rgb("#1f7a6d")
#let c-example = rgb("#5a6b2f")
#let c-tip = rgb("#a86a12")
#let c-trap = rgb("#a33a3a")
#let c-muted = rgb("#5f6670")

#let box-base(title, accent, body) = block(
  width: 100%,
  breakable: true,
  inset: (x: 10pt, y: 8pt),
  radius: 3pt,
  fill: accent.lighten(92%),
  stroke: (left: 2.5pt + accent),
  spacing: 0.9em,
)[
  #if title != none {
    block(sticky: true, below: 0.5em, text(font: "Inter", size: 8.5pt, weight: "bold", fill: accent, upper(title)))
  }
  #body
]

#let defn(title: "Definition", body) = box-base(title, c-def, body)
#let formula(title: "Formula", body) = box-base(title, c-formula, body)
#let example(title: "Worked numerical", body) = box-base(title, c-example, body)
#let tip(title: "Exam tip", body) = box-base(title, c-tip, body)
#let trap(title: "Common trap", body) = box-base(title, c-trap, body)
#let note(title: "Note", body) = box-base(title, c-muted, body)

// ---- DM additions ----
#let c-app = rgb("#2f6f8f")
#let c-plain = rgb("#6a4c93")
#let c-exact = rgb("#3b5b92")
#let c-skim = rgb("#8a8f98")
#let plain(title: "In plain words", body) = box-base(title, c-plain, body)
#let app(title: "Company situation → pipeline", body) = box-base(title, c-app, body)
#let exact(title: "Exact list (write these names)", body) = box-base(title, c-exact, body)
#let skim(title: "Recall-only (skim)", body) = box-base(title, c-skim, body)
#let breakit(title: "Break it", body) = box-base(title, c-trap, body)
#let check(title: "Check yourself", body) = box-base(title, c-tip, body)
#let look(title: "Now look in the PPT", body) = box-base(title, c-muted, body)
#let c-skip = rgb("#9a9a9a")
#let skip(title: "SKIP: not in the ESE", body) = box-base(title, c-skip, text(fill: luma(90), body))

// ---- viva / project-handbook additions ----
#let c-probe = rgb("#9a5a1c")
#let c-why = rgb("#2f7a4a")
#let probe(title: "Examiner may probe", body) = box-base(title, c-probe, body)
#let why(title: "Why it is done this way", body) = box-base(title, c-why, body)
