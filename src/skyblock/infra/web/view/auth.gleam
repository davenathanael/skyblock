import formal/form
import gleam/list
import lustre/attribute as attr
import lustre/element
import lustre/element/html
import skyblock/core/core
import skyblock/infra/web/view/layout

pub fn sign_in_page(form: form.Form(core.SignIn)) -> element.Element(a) {
  html.main([], [
    html.h2([], [html.text("Sign In")]),
    html.form(
      [
        attr.attribute("method", "post"),
        attr.attribute("action", "/auth/signin"),
      ],
      [
        field_input(form, name: "email", kind: "email", label: "Email"),
        field_input(form, name: "password", kind: "password", label: "Password"),

        html.button([attr.attribute("type", "submit")], [html.text("Sign in")]),
      ],
    ),
  ])
  |> layout.layout
}

pub fn sign_up_page(form: form.Form(core.SignUp)) -> element.Element(a) {
  html.main([], [
    html.h2([], [html.text("Sign Up")]),
    html.form(
      [
        attr.attribute("method", "post"),
        attr.attribute("action", "/auth/signup"),
      ],
      [
        field_input(form, name: "email", kind: "email", label: "Email"),
        field_input(form, name: "name", kind: "text", label: "Name"),
        field_input(form, name: "password", kind: "password", label: "Password"),
        field_input(
          form,
          name: "repeat_password",
          kind: "password",
          label: "Repeat Password",
        ),

        html.button([attr.attribute("type", "submit")], [html.text("Sign up")]),
      ],
    ),
  ])
  |> layout.layout
}

fn field_input(
  form: form.Form(t),
  name name: String,
  kind kind: String,
  label label: String,
) -> element.Element(a) {
  let errors = form.field_error_messages(form, name)
  html.label([], [
    html.text(label <> ": "),
    html.input([
      attr.type_(kind),
      attr.name(name),
      attr.value(form.field_value(form, name)),
      case errors {
        [] -> attr.none()
        _ -> attr.aria_invalid("true")
      },
    ]),
    ..list.map(errors, fn(msg) { html.small([], [html.text(msg)]) })
  ])
}
