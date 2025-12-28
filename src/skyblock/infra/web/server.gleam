import gleam/erlang/process
import mist
import skyblock/infra/web/router
import wisp.{type Request, type Response}
import wisp/wisp_mist

pub fn start() {
  wisp.configure_logger()
  let handler = fn(req: Request) -> Response {
    let req = wisp.method_override(req)
    use <- wisp.log_request(req)
    use <- wisp.rescue_crashes
    use req <- wisp.handle_head(req)
    use req <- wisp.csrf_known_header_protection(req)
    router.route(req)
  }

  let secret_key_base = wisp.random_string(64)

  let assert Ok(_) =
    wisp_mist.handler(handler, secret_key_base)
    |> mist.new
    |> mist.port(8000)
    |> mist.start

  process.sleep_forever()
}
