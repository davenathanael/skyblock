import lustre/attribute as attr
import lustre/element.{type Element}
import lustre/element/html

pub fn layout(content: Element(a)) -> Element(a) {
  html.html([attr.lang("en")], [
    html.head([], [
      html.meta([attr.attribute("charset", "utf-8")]),
      html.title([], "Skyblock"),
    ]),
    html.body([], [
      html.header([], [
        html.h1([], [html.text("Skyblock")]),
      ]),
      html.main([], [content]),
      html.footer([], [
        html.p([], [html.text("© 2025 Skyblock")]),
      ]),
    ]),
  ])
}
