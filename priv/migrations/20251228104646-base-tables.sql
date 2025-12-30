--- migration:up
create or replace function set_updated_timestamp()
returns trigger as $$
begin
    new.updated_at = current_timestamp;
    return new;
end;
$$ language plpgsql;

create table users(
  id uuid primary key default uuidv7(),
  email text not null unique,
  name text,
  hashed_password text not null,
  created_at timestamp not null default current_timestamp,
  updated_at timestamp not null default current_timestamp
);
create trigger trigger_set_updated_timestamp before update on users
for each row execute function set_updated_timestamp();

--- migration:down
drop table if exists users;

--- migration:end