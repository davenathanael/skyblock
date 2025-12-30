import gleam/option
import pog

pub fn get_one(
  returned: Result(pog.Returned(a), pog.QueryError),
) -> Result(option.Option(a), pog.QueryError) {
  case returned {
    Ok(pog.Returned(rows:, count: _)) -> {
      case rows {
        [first, ..] -> Ok(option.Some(first))
        [] -> Ok(option.None)
      }
    }
    Error(e) -> Error(e)
  }
}

pub fn get_all(
  returned: Result(pog.Returned(a), pog.QueryError),
) -> Result(List(a), pog.QueryError) {
  case returned {
    Ok(pog.Returned(rows:, count: _)) -> Ok(rows)
    Error(e) -> Error(e)
  }
}
