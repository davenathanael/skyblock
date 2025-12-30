import gleam/erlang/process
import pog

pub type Database =
  pog.Connection

pub fn connect(pool_name: process.Name(pog.Message), database_url: String) {
  let assert Ok(url_config) = pog.url_config(pool_name, database_url)

  url_config
  |> pog.supervised
}

pub fn get_connection(pool_name: process.Name(pog.Message)) -> Database {
  pog.named_connection(pool_name)
}
