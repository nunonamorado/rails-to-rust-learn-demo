# Helpdesk (Rails)

A small helpdesk built to be converted to Laravel Rust, then compared with it on speed, memory and hosting cost. It sticks to Rails defaults and stays small on purpose.

Rails 8.1, Ruby 4.0, PostgreSQL, Hotwire, Tailwind, Solid Queue.

## What it does

- **Login** with email and password (the stock Rails authentication generator, without password reset). There is no sign-up; accounts come from the seeds.
- **Customers** open tickets and see, edit and comment on their own.
- **Agents** see every ticket, set its status, priority and assignee, and can delete it.
- **Comments** send an email, through a background job, to the ticket's requester and assignee, except whoever wrote the comment.

## Run it

Needs Ruby (see `.ruby-version`) and PostgreSQL.

```sh
bin/setup --skip-server   # gems and database, including demo data
bin/dev                   # web server, CSS watcher and job worker
```

Open http://localhost:3000 and sign in with password `password`:

| Email | Role |
| --- | --- |
| ana@example.com, rui@example.com | agent |
| carla@example.com, diogo@example.com | customer |

Development emails are written to `tmp/mails`.

`bin/ci` runs the tests, linter and security checks. `bin/rails test` runs only the tests.

## Where things are, in conversion order

| Piece | Files | What to carry over |
| --- | --- | --- |
| 1. Tickets | `app/models/ticket.rb`, `app/controllers/tickets_controller.rb` | validations, string enums, `visible_to`, 25 per page |
| 2. Comments | `app/models/comment.rb`, `app/controllers/comments_controller.rb` | nested route, same visibility rule |
| 3. Login | `app/controllers/concerns/authentication.rb`, `app/controllers/sessions_controller.rb` | bcrypt passwords, database sessions, rate limit |
| 4. Email job | `app/mailers/comment_mailer.rb`, `Comment#notify_participants_later` | one queued email per recipient |

The tests in `test/` describe the behaviour the Rust version has to match. Enums are stored as strings, so both versions can use the same database schema.

## Production

The `Dockerfile` builds the image. App data and jobs share one PostgreSQL database. Set:

| Variable | Purpose |
| --- | --- |
| `SECRET_KEY_BASE` | from `bin/rails secret` |
| `DATABASE_URL` | PostgreSQL connection |
| `APP_HOST` | host used in email links |
| `SMTP_ADDRESS`, `SMTP_PORT`, `SMTP_USERNAME`, `SMTP_PASSWORD` | outgoing email |
| `MAIL_FROM` | sender address |
| `SOLID_QUEUE_IN_PUMA=1` | run jobs inside the web process, or run `bin/jobs` separately |
| `SEED_PASSWORD` | required only to run `bin/rails db:seed` |
