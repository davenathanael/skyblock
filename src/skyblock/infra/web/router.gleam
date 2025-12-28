import gleam/http.{Get}
import lustre/element
import skyblock/infra/web/view/home as home_view
import wisp

pub fn route(req: wisp.Request) -> wisp.Response {
  case wisp.path_segments(req), req.method {
    [], _ -> home(req)
    _, _ -> wisp.not_found()
  }
}

fn home(req: wisp.Request) -> wisp.Response {
  use <- wisp.require_method(req, Get)
  let html = home_view.home() |> element.to_string
  wisp.html_response(html, 200)
}
