import envoy
import gleam/erlang/process
import gleam/otp/actor
import gleam/otp/static_supervisor as supervisor
import gleam/result
import mist
import skyblock/infra/db
import skyblock/infra/web/router
import skyblock/infra/web/web
import wisp.{type Request, type Response}
import wisp/wisp_mist

pub fn start() {
  wisp.configure_logger()
  let handler = fn(req: Request, ctx: web.Context) -> Response {
    let req = wisp.method_override(req)
    use <- wisp.log_request(req)
    use <- wisp.rescue_crashes
    use req <- wisp.handle_head(req)
    use req <- wisp.csrf_known_header_protection(req)
    router.route(req, ctx)
  }

  let secret_key_base = wisp.random_string(64)
  let db_pool_name = process.new_name("skyblock_db_pool")
  let db_supervisor =
    db.connect(db_pool_name, envoy.get("DATABASE_URL") |> result.unwrap(""))

  let ctx = web.Context(get_db: fn() { db.get_connection(db_pool_name) })

  let mist_supervisor =
    wisp_mist.handler(handler(_, ctx), secret_key_base)
    |> mist.new
    |> mist.port(8000)
    |> mist.supervised

  let assert Ok(actor.Started(pid: _, data: _root_supervisor)) =
    supervisor.new(supervisor.RestForOne)
    |> supervisor.add(db_supervisor)
    |> supervisor.add(mist_supervisor)
    |> supervisor.start

  process.sleep_forever()
}
