import lustre/attribute as attr
import lustre/element.{type Element}
import lustre/element/html
import skyblock/infra/web/view/layout

pub fn home() -> Element(a) {
  html.section([], [
    html.h2([], [html.text("Welcome")]),
    html.nav([], [
      html.a([attr.href("/auth/signin")], [html.text("Sign In")]),
      html.text(" | "),
      html.a([attr.href("/auth/signup")], [html.text("Sign Up")]),
    ]),
    html.p([], [html.text("This is the home page.")]),
  ])
  |> layout.layout
}
