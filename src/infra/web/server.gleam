import infra/web/router
import mist
import wisp.{type Request, type Response}
import wisp/wisp_mist

pub fn start() -> Result(Nil, Nil) {
  let handler = fn(req: Request) -> Response {
    use <- wisp.log_request(req)
    use <- wisp.rescue_crashes
    router.route(req)
  }

  let secret_key_base = wisp.random_string(64)

  let assert Ok(_) =
    wisp_mist.handler(handler, secret_key_base)
    |> mist.new
    |> mist.port(8000)
    |> mist.start

  Ok(Nil)
}
