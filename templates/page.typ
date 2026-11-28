// This is important for shiroa to produce a responsive layout
// and multiple targets.
#import "@preview/shiroa:0.3.1": (
  get-page-width, is-html-target, is-pdf-target, is-web-target, plain-text, shiroa-sys-target, templates, x-url-base,
)
#import templates: *

/// The site theme to use.
#let web-theme = "mdbook"
#let is-starlight-theme = web-theme == "starlight"

// Metadata
#let page-width = get-page-width()
#let static-html = is-html-target(exclude-wrapper: true)
#let is-html-target = is-html-target()
#let is-pdf-target = is-pdf-target()
#let is-web-target = is-web-target() or is-html-target
#let sys-is-html-target = ("target" in dictionary(std))

// Theme (Colors)
#let themes = theme-box-styles-from(toml("theme-style.toml"), read: it => read(it))
#let (
  default-theme: (
    style: theme-style,
    is-dark: is-dark-theme,
    is-light: is-light-theme,
    main-color: main-color,
    dash-color: dash-color,
    code-extra-colors: code-extra-colors,
  ),
) = themes;
#let (
  default-theme: default-theme,
) = themes;
#let theme-box = theme-box.with(themes: themes)
#let muted-color = if is-dark-theme { rgb("b1b8c3") } else { rgb("6b7280") }
#let rule-color = if is-dark-theme { rgb("48505a") } else { rgb("e5e7eb") }
#let note-fill = if is-dark-theme { rgb("303640") } else { rgb("f3f4f6") }

// Fonts — use only fonts from downloaded assets + embedded
#let web-font = ("Charter", "Source Han Serif SC")
#let label-font = ("Source Han Sans", "Source Han Serif SC")
#let main-font = if is-web-target { web-font } else { (
  "Charter",
  "Source Han Serif SC",
  "Libertinus Serif",
) }
#let code-font = (
  "BlexMono Nerd Font Mono",
  "DejaVu Sans Mono",
)

// Sizes
#let main-size = if is-web-target {
  16pt
} else {
  10.5pt
}
#let heading-sizes = if is-web-target {
  (36pt, 28pt, 21pt, 18pt, 16pt, 16pt, 16pt)
} else {
  (26pt, 22pt, 14pt, 12pt, main-size)
}
#let list-indent = 0.5em

/// The project show rule that is used by all pages.
///
/// - title (str): The title of the page.
/// - description (auto): The description of the page.
/// - authors (array | str): The author(s) of the page.
/// - kind (str): The kind of the page.
/// - plain-body (content): The plain body of the page.
#let project(title: "Typst Book", description: auto, authors: (), kind: "page", plain-body) = {
  // set basic document metadata
  set document(
    author: authors,
    title: title,
  ) if not is-pdf-target

  // set web/pdf page properties
  set page(
    numbering: none,
    number-align: center,
    width: page-width,
  ) if not (sys-is-html-target or is-html-target)

  // remove margins for web target
  set page(
    margin: (
      top: 28pt,
      x: 24pt,
      bottom: 20pt,
      rest: 0pt,
    ),
    height: auto,
  ) if is-web-target and not is-html-target

  let common = (
    web-theme: web-theme,
  )

  // 静态 HTML 已包含正文与公式。保留 mdBook 调用的主题和目录回调。
  show html.elem.where(tag: "script"): it => {
    let src = it.attrs.at("src", default: "")
    let prefix = "data:application/javascript;base64,"
    if static-html and it.attrs.at("id", default: "") == "shiroa-js" { none }
    else if static-html and src.starts-with(prefix) {
      import "@preview/based:0.2.0": base64
      if str(base64.decode(src.slice(prefix.len()))).contains("var rendererWasmModule = fetch(") {
        html.elem("script", "window.typstRerender = window.typstChangeTheme = () => {};")
      } else { it }
    } else { it }
  }
  show: template-rules.with(
    extra-assets: if is-html-target and web-theme == "mdbook" {
      let scripts = ("elasticlunr.min.js", "mark.min.js", "searcher.js", "chapter-tree.js")
      (html.elem("link", attrs: (rel: "stylesheet", href: x-url-base + "internal/reader.css")), raw(lang: "js",
        "if (localStorage.getItem('shiroa-sidebar') === null) localStorage.setItem('shiroa-sidebar', 'hidden');",
      )) + scripts.map(file => html.elem(
        "script", attrs: (src: x-url-base + "internal/" + file, defer: ""),
      ))
    } else { () },
    book-meta: include "/book.typ",
    title: title,
    description: if description == auto { "" } else { description },
    plain-body: plain-body,
    ..common,
  )

  // Set main text
  set text(
    font: main-font,
    size: main-size,
    fill: main-color,
    lang: "en",
  )

  // markup setting
  show: markup-rules.with(
    ..common,
    themes: themes,
    heading-sizes: heading-sizes,
    list-indent: list-indent,
    main-size: main-size,
  )
  // math setting
  show: equation-rules.with(..common, theme-box: theme-box)
  // code block setting
  show: code-block-rules.with(..common, themes: themes, code-font: code-font)

  // Main body.
  set par(justify: not is-web-target)
  set par(leading: 0.95em, spacing: 1.4em, first-line-indent: 0pt) if is-web-target
  show heading: set text(weight: "semibold") if is-web-target
  set highlight(fill: dash-color.transparentize(88%)) if is-web-target
  show figure.caption: set text(font: label-font, size: 0.8em, fill: muted-color) if is-web-target
  set figure(gap: 0.75em) if is-web-target
  set table(stroke: none, inset: (x: 0.5em, y: 0.35em)) if is-web-target
  show table: set text(size: 0.88em, number-width: "tabular") if is-web-target
  set table.cell(stroke: none) if is-web-target
  show table: it => if is-web-target {
    block(stroke: (y: 1.2pt + main-color), it)
  } else { it }
  set table.hline(stroke: 0.6pt + main-color) if is-web-target
  show table.cell.where(y: 0): set table.cell(stroke: (bottom: 0.6pt + main-color)) if is-web-target
  show cite: set text(fill: dash-color) if is-web-target
  if is-html-target {
    show grid: it => context if target() == "html" {
      html.frame(block(width: 660pt, fill: white, text(fill: rgb("1f2933"), it)))
    } else { it }
    show rect: it => context if target() == "html" {
      html.elem("div", attrs: (class: "note-inset"), it.body)
    } else { it }
    show table: it => html.elem("div", attrs: (class: "table-wrapper"), it)
    plain-body
  } else { plain-body }
}

#let part-style = heading
