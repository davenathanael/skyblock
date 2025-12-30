import argus
import formal/form
import gleam/http.{Get, Post}
import gleam/option
import gleam/string
import lustre/element
import skyblock/core/core
import skyblock/infra/pg/pg
import skyblock/infra/pg/sql
import skyblock/infra/web/view/auth as auth_view
import skyblock/infra/web/view/home as home_view
import skyblock/infra/web/web
import wisp

pub fn route(req: wisp.Request, ctx: web.Context) -> wisp.Response {
  case wisp.path_segments(req), req.method {
    ["auth", "signin"], Get -> sign_in_get(req, ctx)
    ["auth", "signin"], Post -> sign_in_post(req, ctx)
    ["auth", "signup"], Get -> sign_up_get(req, ctx)
    ["auth", "signup"], Post -> sign_up_post(req, ctx)
    [], _ -> home(req, ctx)
    _, _ -> wisp.not_found()
  }
}

fn sign_in_post(req: wisp.Request, ctx: web.Context) -> wisp.Response {
  use formdata <- wisp.require_form(req)
  let values = sign_in_form() |> form.add_values(formdata.values)

  case form.run(values) {
    Error(values) -> values |> echo |> auth_view.sign_in_page |> render_html
    Ok(core.SignIn(email:, password:)) -> {
      case sql.get_user_by_email(ctx.get_db(), email) |> pg.get_one {
        Error(_) -> wisp.bad_request("Invalid email or password")
        Ok(option.None) -> wisp.bad_request("User not found")
        Ok(option.Some(user)) -> {
          case argus.verify(user.hashed_password, password) {
            Ok(True) -> wisp.ok() |> wisp.string_body("Signed in successfully!")
            Ok(False) -> wisp.bad_request("Invalid credentials")
            Error(err) -> {
              wisp.log_error(err |> string.inspect)
              wisp.bad_request("Unexpected error during authentication")
            }
          }
        }
      }
    }
  }
}

fn sign_up_post(req: wisp.Request, ctx: web.Context) -> wisp.Response {
  use formdata <- wisp.require_form(req)
  let values = sign_up_form() |> form.add_values(formdata.values)

  case form.run(values) {
    Error(values) -> values |> auth_view.sign_up_page |> render_html
    Ok(core.SignUp(email:, name:, password:, repeat_password: _)) -> {
      case argus.hash(argus.hasher(), password, argus.gen_salt()) {
        Ok(argus.Hashes(encoded_hash:, raw_hash: _)) -> {
          case
            sql.insert_user(ctx.get_db(), email, name, encoded_hash)
            |> pg.get_one
          {
            Error(err) -> {
              wisp.log_error(err |> string.inspect)
              wisp.bad_request("Error creating user")
            }
            Ok(option.None) -> wisp.bad_request("Failed to create user")
            Ok(option.Some(_user)) ->
              wisp.ok() |> wisp.string_body("User created successfully!")
          }
        }
        Error(err) -> {
          wisp.log_error(err |> string.inspect)
          wisp.bad_request("Error hashing password")
        }
      }
    }
  }
}

fn sign_in_get(_req: wisp.Request, _ctx: web.Context) -> wisp.Response {
  sign_in_form() |> auth_view.sign_in_page |> render_html
}

fn sign_up_get(_req: wisp.Request, _ctx: web.Context) -> wisp.Response {
  sign_up_form() |> auth_view.sign_up_page |> render_html
}

fn home(req: wisp.Request, _ctx: web.Context) -> wisp.Response {
  use <- wisp.require_method(req, Get)

  let html = home_view.home() |> element.to_string
  wisp.html_response(html, 200)
}

fn render_html(content) {
  content |> element.to_string |> wisp.html_response(200)
}

fn sign_in_form() -> form.Form(core.SignIn) {
  form.new({
    use email <- form.field("email", { form.parse_email })
    use password <- form.field("password", {
      form.parse_string
      |> form.check_string_length_more_than(8)
    })
    core.SignIn(email:, password:)
    |> form.success
  })
}

fn sign_up_form() -> form.Form(core.SignUp) {
  form.new({
    use email <- form.field("email", { form.parse_email })
    use name <- form.field("name", { form.parse_string })
    use password <- form.field("password", {
      form.parse_string
      |> form.check_string_length_more_than(8)
    })
    use repeat_password <- form.field("repeat_password", {
      form.parse_string
      |> form.check_confirms(password)
    })

    core.SignUp(email:, name:, password:, repeat_password:)
    |> form.success
  })
}
