import skyblock/infra/db

/// Module for web-related helpers or utilities.
pub type Context {
  Context(get_db: fn() -> db.Database)
}
