import argus
import formal/form
import gleam/http.{Get, Post}
import gleam/option
import gleam/result
import gleam/string
import lustre/element
import skyblock/core/core
import skyblock/infra/db
import skyblock/infra/pg/pg
import skyblock/infra/pg/sql
import skyblock/infra/web/session
import skyblock/infra/web/view/auth as auth_view
import skyblock/infra/web/view/home as home_view
import skyblock/infra/web/web
import wisp
import youid/uuid

pub fn route(req: wisp.Request, ctx: web.Context) -> wisp.Response {
  case wisp.path_segments(req), req.method {
    ["auth", "signin"], Get -> sign_in_get(req, ctx)
    ["auth", "signin"], Post -> sign_in_post(req, ctx)
    ["auth", "signup"], Get -> sign_up_get(req, ctx)
    ["auth", "signup"], Post -> sign_up_post(req, ctx)
    ["auth", "signout"], Get -> sign_out_get(req, ctx)
    [], _ -> home(req, ctx)
    _, _ -> wisp.not_found()
  }
}

fn sign_in_post(req: wisp.Request, ctx: web.Context) -> wisp.Response {
  use formdata <- wisp.require_form(req)
  let values = sign_in_form() |> form.add_values(formdata.values)

  let res = {
    let values_or_render_error =
      form.run(values)
      |> result.map_error(fn(values) {
        values |> auth_view.sign_in_page |> render_html
      })
    use core.SignIn(email:, password:) <- result.try(values_or_render_error)

    let user_by_email_or_error =
      sql.get_user_by_email(ctx.get_db(), email)
      |> pg.must_get_one
      |> result.map_error(fn(err) {
        wisp.log_error(err |> string.inspect)
        wisp.bad_request("Error retrieving user")
      })

    use user <- result.try(user_by_email_or_error)

    let password_verified_or_error = case
      argus.verify(user.hashed_password, password)
    {
      Ok(True) -> Ok(Nil)
      Ok(False) -> Error(wisp.bad_request("Invalid credentials"))
      Error(err) -> {
        wisp.log_error(err |> string.inspect)
        Error(wisp.bad_request("Unexpected error during authentication"))
      }
    }

    use _ <- result.try(password_verified_or_error)

    let user_id = uuid.to_string(user.id)
    wisp.log_info("User signed in: " <> user_id)

    wisp.ok()
    |> wisp.string_body("Signed in successfully!")
    |> session.set_user_id(req, user_id)
    |> Ok
  }

  case res {
    Ok(response) -> response
    Error(response) -> response
  }
}

fn sign_up_post(req: wisp.Request, ctx: web.Context) -> wisp.Response {
  use formdata <- wisp.require_form(req)
  let values = sign_up_form() |> form.add_values(formdata.values)

  let res = {
    let values_or_render_error =
      form.run(values)
      |> result.map_error(fn(values) {
        values |> auth_view.sign_up_page |> render_html
      })
    use core.SignUp(email:, name:, password:, repeat_password: _) <- result.try(
      values_or_render_error,
    )

    let db = ctx.get_db()

    let email_available_or_error =
      is_email_available_to_use(db, email)
      |> result.map_error(fn(err) {
        wisp.log_error(err |> string.inspect)
        wisp.bad_request("Email not available to use")
      })
    use _ <- result.try(email_available_or_error)

    let hashed_password_or_error =
      argus.hash(argus.hasher(), password, argus.gen_salt())
      |> result.map_error(fn(err) {
        wisp.log_error(err |> string.inspect)
        wisp.bad_request("Error hashing password")
      })

    use argus.Hashes(encoded_hash:, raw_hash: _) <- result.try(
      hashed_password_or_error,
    )

    let created_user_or_error =
      sql.insert_user(db, email, name, encoded_hash)
      |> pg.must_get_one
      |> result.map_error(fn(err) {
        wisp.log_error(err |> string.inspect)
        wisp.bad_request("Error creating user")
      })

    use user <- result.try(created_user_or_error)
    let user_id = uuid.to_string(user.id)

    wisp.log_info("User created: " <> user_id)

    wisp.ok()
    |> wisp.string_body("User created successfully!")
    |> session.set_user_id(req, user_id)
    |> Ok
  }

  case res {
    Ok(response) -> response
    Error(response) -> response
  }
}

fn sign_in_get(_req: wisp.Request, _ctx: web.Context) -> wisp.Response {
  sign_in_form() |> auth_view.sign_in_page |> render_html
}

fn sign_up_get(_req: wisp.Request, _ctx: web.Context) -> wisp.Response {
  sign_up_form() |> auth_view.sign_up_page |> render_html
}

fn sign_out_get(req: wisp.Request, _ctx: web.Context) -> wisp.Response {
  wisp.ok()
  |> wisp.string_body("Signed out successfully!")
  |> session.reset_session(req)
}

fn home(_req: wisp.Request, _ctx: web.Context) -> wisp.Response {
  home_view.home() |> render_html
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

fn is_email_available_to_use(db: db.Database, email: String) {
  let result =
    sql.get_user_exists_by_email(db, email)
    |> pg.get_one
    |> result.map_error(fn(err) {
      wisp.log_error(err |> string.inspect)
      // wisp.bad_request("Error checking email")
    })

  case result {
    Ok(option.None) -> Ok(True)
    Ok(option.Some(_)) -> Error("Email is not available to use")
    Error(err) -> Error(err |> string.inspect)
  }
}
