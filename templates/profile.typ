#import "page.typ": is-dark-theme, is-web-target, is-html-target, main-font, label-font, main-color, dash-color, muted-color, rule-color

#let profile-colors = if is-web-target {
  (blue: muted-color, teal: muted-color, amber: muted-color, plum: muted-color)
} else if is-dark-theme {
  (blue: rgb("8fc9ef"), teal: rgb("8fd4c5"), amber: rgb("e2bc7d"), plum: rgb("c8b1e8"))
} else {
  (blue: rgb("215c88"), teal: rgb("196b61"), amber: rgb("8a551e"), plum: rgb("725394"))
}

#let profile(body) = {
  set par(justify: false, leading: 0.75em, spacing: 0.9em) if not is-web-target
  show heading.where(level: 1): it => {
    set text(font: main-font, fill: main-color, weight: "semibold") if is-web-target
    set text(font: "Libertinus Serif", fill: profile-colors.blue) if not is-web-target
    it
  }
  if is-html-target { html.elem("article", attrs: (class: "profile-page"), body) } else { body }
}

#let profile-label(body, color: profile-colors.blue) = if is-html-target {
  html.elem("span", attrs: (class: "publication-label"), body)
} else { box(
  inset: if is-web-target { (y: 2pt) } else { (x: 7pt, y: 4pt) },
  radius: if is-web-target { 0pt } else { 3pt },
  fill: if not is-web-target { color.transparentize(90%) },
  text(
    font: if is-web-target { label-font } else { ("BlexMono Nerd Font Mono", "DejaVu Sans Mono") },
    size: 0.7em,
    fill: color,
    body,
  ),
) }

#let profile-panel(body, color: profile-colors.blue) = if is-html-target {
  html.elem("section", attrs: (class: "profile-section"), body)
} else { block(
  width: 100%,
  breakable: false,
  inset: if is-web-target { (top: 12pt, bottom: 4pt) } else { 13pt },
  radius: if is-web-target { 0pt } else { 6pt },
  fill: if not is-web-target { color.transparentize(94%) },
  stroke: if is-web-target { (top: 0.75pt + rule-color) } else { 0.6pt + color.transparentize(65%) },
  above: 0.9em,
  below: 0.9em,
  body,
) }

#let profile-entry(title, destination, description, color: profile-colors.blue) = profile-panel(color: color)[
  #text(font: if is-web-target { main-font } else { "Libertinus Serif" }, size: 1.12em, weight: "bold", fill: color)[
    #link(destination)[#title #sym.arrow.r]
  ]
  #v(0.35em)
  #text(size: 0.9em)[#description]
]
