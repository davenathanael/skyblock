insert into users (email, name, hashed_password)
values ($1, $2, $3)
returning *;