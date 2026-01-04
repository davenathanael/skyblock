import gleam/bit_array
import gleam/result
import snag
import wisp

const session_cookie_name = "skyblock_user_id"

fn session_cookie_age_seconds() -> Int {
  // 3 days
  60 * 60 * 24 * 3
}

pub fn get_user_id(request: wisp.Request) -> snag.Result(String) {
  use cookie_value <- result.try(
    wisp.get_cookie(request:, name: session_cookie_name, security: wisp.Signed)
    |> result.replace_error(snag.new("unable to get value from signed cookie")),
  )

  use verified <- result.try(
    wisp.verify_signed_message(request, cookie_value)
    |> result.replace_error(snag.new("unable to verify signed cookie value")),
  )

  use user_id <- result.try(
    bit_array.to_string(verified)
    |> result.replace_error(snag.new("unable to convert cookie value to string")),
  )

  Ok(user_id)
}

pub fn set_user_id(
  response: wisp.Response,
  request: wisp.Request,
  user_id: String,
) -> wisp.Response {
  wisp.set_cookie(
    response:,
    request:,
    name: session_cookie_name,
    value: user_id,
    security: wisp.Signed,
    max_age: session_cookie_age_seconds(),
  )
}

pub fn reset_session(
  response: wisp.Response,
  request: wisp.Request,
) -> wisp.Response {
  wisp.set_cookie(
    response:,
    request:,
    name: session_cookie_name,
    value: "-",
    security: wisp.Signed,
    max_age: 0,
  )
}
