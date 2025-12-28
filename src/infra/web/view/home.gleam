import lustre/element.{type Element}
import lustre/element/html
import infra/web/view/layout

pub fn home() -> Element(a) {
  layout.layout(
    html.section([], [
      html.h2([], [html.text("Welcome")]),
      html.p([], [html.text("This is the home page.")]),
    ]),
  )
}
