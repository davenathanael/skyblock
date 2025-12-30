import gleam/option
import pog

pub type DatabaseError {
  QueryError(pog.QueryError)
  NotFoundError
}

pub fn get_one(
  returned: Result(pog.Returned(a), pog.QueryError),
) -> Result(option.Option(a), DatabaseError) {
  case returned {
    Ok(pog.Returned(rows:, count: _)) -> {
      case rows {
        [first, ..] -> Ok(option.Some(first))
        [] -> Ok(option.None)
      }
    }
    Error(e) -> Error(QueryError(e))
  }
}

pub fn must_get_one(
  returned: Result(pog.Returned(a), pog.QueryError),
) -> Result(a, DatabaseError) {
  case
    returned
    |> get_one
  {
    Ok(option.Some(v)) -> Ok(v)
    Ok(option.None) -> Error(NotFoundError)
    Error(e) -> Error(e)
  }
}

pub fn get_all(
  returned: Result(pog.Returned(a), pog.QueryError),
) -> Result(List(a), DatabaseError) {
  case returned {
    Ok(pog.Returned(rows:, count: _)) -> Ok(rows)
    Error(e) -> Error(QueryError(e))
  }
}
