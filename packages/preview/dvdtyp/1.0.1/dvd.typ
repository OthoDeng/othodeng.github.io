#import "@preview/ctheorems:1.1.3": *
#import "@preview/showybox:2.0.4": showybox
#import "/templates/page.typ": is-web-target, is-html-target, web-font, main-color, dash-color, muted-color, rule-color, label-font

#let note-font = if is-web-target { web-font } else { "Charter" }

#let colors = (
  rgb("#9E9E9E"),
  rgb("#F44336"),
  rgb("#E91E63"),
  rgb("#9C27B0"),
  rgb("#673AB7"),
  rgb("#3F51B5"),
  rgb("#2196F3"),
  rgb("#03A9F4"),
  rgb("#00BCD4"),
  rgb("#009688"),
  rgb("#4CAF50"),
  rgb("#8BC34A"),
  rgb("#CDDC39"),
  rgb("#FFEB3B"),
  rgb("#FFC107"),
  rgb("#FF9800"),
  rgb("#FF5722"),
  rgb("#795548"),
  rgb("#9E9E9E"),
)

#let dvdtyp(
  title: "",
  subtitle: "",
  author: "",
  abstract: none,
  accent: if is-web-target { dash-color } else { colors.at(6) },
  body,
) = {
  set document(title: title) if not is-html-target

  show: thmrules

  // set page() removed — page layout handled by book template (Typst 0.14+ compat)

  set heading(numbering: "1.")
  show heading: it => {
    if is-html-target { return it }
    set text(font: note-font)
    set par(first-line-indent: 0em)

    if it.numbering != none {
      if not is-web-target { text(accent, weight: 500)[#sym.section] }

      text(accent)[#counter(heading).get().map(str).join(".")]
    }
    it.body
  }

  set text(font: note-font, lang: "en")

  show math.equation: set text(weight: 400)


  // Title row.
  if is-html-target {
    html.elem("header", attrs: (class: "article-header"), [
      #html.elem("h1", title)
      #if subtitle != none and subtitle != "" { html.elem("p", subtitle) }
      #if author != none and author != "" { html.elem("p", attrs: (class: "byline"), author) }
    ])
  } else { align(if is-web-target { left } else { center })[
    #set text(font: note-font)
    #block(text(weight: if is-web-target { 600 } else { 700 }, if is-web-target { 36pt } else { 25pt }, title))
    #v(0.4em, weak: true)
    #if subtitle != none [#text(18pt, weight: 500)[#subtitle]]
    #v(0.3em, weak: true)
    #if author != none [
      #set text(font: label-font, fill: muted-color) if is-web-target
      #text(14pt)[by #author]
    ]

  ] }

  if abstract != none {
    if is-html-target { html.elem("section", abstract) } else { align(center, abstract) }
  }

  set outline(indent: 1em)

  show outline: set heading(numbering: none)
  show outline: set par(first-line-indent: 0em)

  show outline.entry.where(level: 1): it => {
    text(font: note-font, accent)[#strong[#it]]
  }
  show outline.entry: it => {
    text(font: note-font, accent)[#it]
  }


  // Main body.
  set par(
    justify: not is-web-target,
    first-line-indent: if is-web-target { 0em } else { 1em },
  )

  body
}

#let thmtitle(t, color: rgb("#000000")) = {
  text(font: note-font, weight: "semibold", fill: if is-web-target { dash-color } else { color })[#t]
}
#let thmname(t, color: rgb("#000000")) = {
  text(font: note-font, fill: if is-web-target { main-color } else { color })[(#t)]
}

#let thmtext(t, color: rgb("#000000")) = {
  let a = t.children
  if (a.at(0) == [ ]) {
    a.remove(0)
  }
  t = a.join()

  text(font: if is-web-target { web-font } else { "Libertinus Serif" }, fill: if is-web-target { main-color } else { color })[#t]
}

#let thmbase(
  identifier,
  head,
  ..blockargs,
  supplement: auto,
  padding: (top: 0em, bottom: 0em),
  namefmt: x => [(#x)],
  titlefmt: strong,
  bodyfmt: x => x,
  separator: [#h(0.1em).#h(0.2em) \ ],
  base: "heading",
  base-level: none,
) = {
  if supplement == auto {
    supplement = head
  }
  let boxfmt(name, number, body, title: auto, ..blockargs_individual) = {
    if not name == none {
      name = [ #namefmt(name)]
    } else {
      name = []
    }
    if title == auto {
      title = head
    }
    if not number == none {
      title += " " + number
    }
    title = titlefmt(title)
    body = bodyfmt(body)
    if is-html-target {
      return html.elem("div", attrs: (class: "theorem"), [#strong[#title#name.] #body])
    }
    if is-web-target {
      return block(
        width: 100%,
        stroke: (left: 0.75pt + rule-color),
        inset: (left: 0.8em, y: 0.4em),
        [#title#name#titlefmt(separator)#body],
      )
    }
    pad(
      ..padding,
      showybox(
        width: 100%,
        radius: 0.3em,
        breakable: true,
        padding: (top: 0em, bottom: 0em),
        ..blockargs.named(),
        ..blockargs_individual.named(),
        [#title#name#titlefmt(separator)#body],
      ),
    )
  }

  let auxthmenv = thmenv(
    identifier,
    base,
    base-level,
    boxfmt,
  ).with(supplement: supplement)

  return auxthmenv.with(numbering: "1.1")
}

#let styled-thmbase = thmbase.with(titlefmt: thmtitle, namefmt: thmname, bodyfmt: thmtext)

#let builder-thmbox(color: rgb("#000000"), ..builderargs) = styled-thmbase.with(
  titlefmt: thmtitle.with(color: color.darken(30%)),
  bodyfmt: thmtext.with(color: color.darken(70%)),
  namefmt: thmname.with(color: color.darken(30%)),
  frame: (
    body-color: color.lighten(92%),
    border-color: color.darken(10%),
    thickness: 1.5pt,
    inset: 1.2em,
    radius: 0.3em,
  ),
  ..builderargs,
)

#let builder-thmline(color: rgb("#000000"), ..builderargs) = styled-thmbase.with(
  titlefmt: thmtitle.with(color: color.darken(30%)),
  bodyfmt: thmtext.with(color: color.darken(70%)),
  namefmt: thmname.with(color: color.darken(30%)),
  frame: (
    body-color: color.lighten(92%),
    border-color: color.darken(10%),
    thickness: (left: 2pt),
    inset: 1.2em,
    radius: 0em,
  ),
  ..builderargs,
)

#let problem-style = builder-thmbox(color: colors.at(16), shadow: (offset: (x: 2pt, y: 2pt), color: luma(70%)))

#let problem = problem-style("problem", "Problem")

#let theorem-style = builder-thmbox(color: colors.at(6), shadow: (offset: (x: 3pt, y: 3pt), color: luma(70%)))

#let theorem = theorem-style("theorem", "Theorem")

#let lemma = theorem-style("lemma", "Lemma")
#let corollary = theorem-style("corollary", "Corollary")

#let definition-style = builder-thmline(color: colors.at(8))

#let definition = definition-style("definition", "Definition")
#let proposition = definition-style("proposition", "Proposition")
#let remark = definition-style("remark", "Remark")
#let observation = definition-style("observation", "Observation")

#let example-style = builder-thmline(color: colors.at(16))

#let example = example-style("example", "Example").with(numbering: none)

#let proof(body, name: none) = {
  thmtitle[Proof]
  if name != none {
    [ #thmname[#name]]
  }
  thmtitle[.]
  body
  h(1fr)
  $square$
}
