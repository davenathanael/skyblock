//// This module contains the code to run the sql queries defined in
//// `./src/skyblock/infra/pg/sql`.
//// > 🐿️ This module was generated automatically using v4.6.0 of
//// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
////

import gleam/dynamic/decode
import gleam/option.{type Option}
import gleam/time/timestamp.{type Timestamp}
import pog
import youid/uuid.{type Uuid}

/// A row you get from running the `get_user_by_email` query
/// defined in `./src/skyblock/infra/pg/sql/get_user_by_email.sql`.
///
/// > 🐿️ This type definition was generated automatically using v4.6.0 of the
/// > [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub type GetUserByEmailRow {
  GetUserByEmailRow(
    id: Uuid,
    email: String,
    name: Option(String),
    hashed_password: String,
    created_at: Timestamp,
    updated_at: Timestamp,
  )
}

/// Runs the `get_user_by_email` query
/// defined in `./src/skyblock/infra/pg/sql/get_user_by_email.sql`.
///
/// > 🐿️ This function was generated automatically using v4.6.0 of
/// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub fn get_user_by_email(
  db: pog.Connection,
  arg_1: String,
) -> Result(pog.Returned(GetUserByEmailRow), pog.QueryError) {
  let decoder = {
    use id <- decode.field(0, uuid_decoder())
    use email <- decode.field(1, decode.string)
    use name <- decode.field(2, decode.optional(decode.string))
    use hashed_password <- decode.field(3, decode.string)
    use created_at <- decode.field(4, pog.timestamp_decoder())
    use updated_at <- decode.field(5, pog.timestamp_decoder())
    decode.success(GetUserByEmailRow(
      id:,
      email:,
      name:,
      hashed_password:,
      created_at:,
      updated_at:,
    ))
  }

  "select * from users where email = $1;"
  |> pog.query
  |> pog.parameter(pog.text(arg_1))
  |> pog.returning(decoder)
  |> pog.execute(db)
}

/// A row you get from running the `get_user_exists_by_email` query
/// defined in `./src/skyblock/infra/pg/sql/get_user_exists_by_email.sql`.
///
/// > 🐿️ This type definition was generated automatically using v4.6.0 of the
/// > [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub type GetUserExistsByEmailRow {
  GetUserExistsByEmailRow(exists: Bool)
}

/// Runs the `get_user_exists_by_email` query
/// defined in `./src/skyblock/infra/pg/sql/get_user_exists_by_email.sql`.
///
/// > 🐿️ This function was generated automatically using v4.6.0 of
/// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub fn get_user_exists_by_email(
  db: pog.Connection,
  arg_1: String,
) -> Result(pog.Returned(GetUserExistsByEmailRow), pog.QueryError) {
  let decoder = {
    use exists <- decode.field(0, decode.bool)
    decode.success(GetUserExistsByEmailRow(exists:))
  }

  "select exists (select id from users where email = $1);"
  |> pog.query
  |> pog.parameter(pog.text(arg_1))
  |> pog.returning(decoder)
  |> pog.execute(db)
}

/// A row you get from running the `insert_user` query
/// defined in `./src/skyblock/infra/pg/sql/insert_user.sql`.
///
/// > 🐿️ This type definition was generated automatically using v4.6.0 of the
/// > [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub type InsertUserRow {
  InsertUserRow(
    id: Uuid,
    email: String,
    name: Option(String),
    hashed_password: String,
    created_at: Timestamp,
    updated_at: Timestamp,
  )
}

/// Runs the `insert_user` query
/// defined in `./src/skyblock/infra/pg/sql/insert_user.sql`.
///
/// > 🐿️ This function was generated automatically using v4.6.0 of
/// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub fn insert_user(
  db: pog.Connection,
  arg_1: String,
  arg_2: String,
  arg_3: String,
) -> Result(pog.Returned(InsertUserRow), pog.QueryError) {
  let decoder = {
    use id <- decode.field(0, uuid_decoder())
    use email <- decode.field(1, decode.string)
    use name <- decode.field(2, decode.optional(decode.string))
    use hashed_password <- decode.field(3, decode.string)
    use created_at <- decode.field(4, pog.timestamp_decoder())
    use updated_at <- decode.field(5, pog.timestamp_decoder())
    decode.success(InsertUserRow(
      id:,
      email:,
      name:,
      hashed_password:,
      created_at:,
      updated_at:,
    ))
  }

  "insert into users (email, name, hashed_password)
values ($1, $2, $3)
returning *;"
  |> pog.query
  |> pog.parameter(pog.text(arg_1))
  |> pog.parameter(pog.text(arg_2))
  |> pog.parameter(pog.text(arg_3))
  |> pog.returning(decoder)
  |> pog.execute(db)
}

// --- Encoding/decoding utils -------------------------------------------------

/// A decoder to decode `Uuid`s coming from a Postgres query.
///
fn uuid_decoder() {
  use bit_array <- decode.then(decode.bit_array)
  case uuid.from_bit_array(bit_array) {
    Ok(uuid) -> decode.success(uuid)
    Error(_) -> decode.failure(uuid.v7(), "Uuid")
  }
}
