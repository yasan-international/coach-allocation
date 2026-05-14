# coach-allocation

Rails API backend for coach allocations across Mumbai zones and time slots.

## Endpoints

### `GET /health`

Checks whether the API is running.

```sh
curl http://127.0.0.1:3000/health
```

Expected response:

```json
{"status":"ok"}
```

### `GET /coach_allocations/weekly_available_slots`

Returns weekly 90-minute available slots for all coaches in the zone matching
the student's latitude and longitude. Slots are calculated between `10:00` and
`19:00` for each day and exclude overlapping `active` coach allocations.

Input is passed as query params:

```sh
curl "http://127.0.0.1:3000/coach_allocations/weekly_available_slots?student_id=1&week_start=2026-05-15"
```

`week_start` is optional. If omitted, the API uses the current week.

### `POST /coach_allocations`

Creates a `pending` coach allocation for the first available coach in the
student's zone. Pending allocations do not block future availability checks;
only `active` allocations block overlapping slots.

Input is passed as JSON:

```sh
curl -X POST http://127.0.0.1:3000/coach_allocations \
  -H "Content-Type: application/json" \
  -d '{
    "coach_allocation": {
      "student_id": 1,
      "day": "2026-05-15",
      "start_time": "2026-05-15T10:00:00+05:30",
      "end_time": "2026-05-15T11:30:00+05:30"
    }
  }'
```

### `PATCH /coaches/:coach_id/coach_allocations/accept`

Accepts a pending allocation for the given coach by changing its status from
`pending` to `active`.

Input is passed as JSON:

```sh
curl -X PATCH http://127.0.0.1:3000/coaches/1/coach_allocations/accept \
  -H "Content-Type: application/json" \
  -d '{
    "coach_allocation": {
      "id": 1
    }
  }'
```

## Local Setup

Use this path if Ruby, Rails dependencies, and PostgreSQL are already installed
on your machine.

```sh
bundle config --local path vendor/bundle
bundle install
```

Make sure PostgreSQL is running:

```sh
brew services start postgresql@15
```

Create the databases and run migrations:

```sh
bin/rails db:create
bin/rails db:migrate
```

The migrations create the schema and insert initial test data:

- 7 Mumbai zones
- 1 coach per zone
- 1 student per zone

Start the server:

```sh
bin/rails server -b 127.0.0.1 -p 3000
```

The API will be available at `http://127.0.0.1:3000`.

If your local PostgreSQL setup uses a custom username, password, host, port, or
database name, set these environment variables before running Rails:

```sh
POSTGRES_HOST=localhost
POSTGRES_PORT=5432
POSTGRES_USER=<your_postgres_user>
POSTGRES_PASSWORD=<your_postgres_password>
POSTGRES_DB=coach_allocation_development
```

For the default Homebrew PostgreSQL setup, `POSTGRES_USER` usually matches your
macOS username and `POSTGRES_PASSWORD` can be left blank.

## Testing

Run the server, then use the curl examples in the endpoint section above.

If you want to recreate the database from scratch during testing:

```sh
bin/rails db:drop db:create db:migrate
```

## Structure

- `src/main.rb`: application-level entry module.
- `src/modules/coach_allocations`: allocation endpoint and orchestration logic.
- `src/modules/coaches`: coach lookup by zone and coach allocation acceptance logic.
- `src/modules/students`: student lookup and lat/long zone resolution via the `zones` table.
- `db/migrate`: PostgreSQL-backed schema migrations.

## Docker

Docker setup is available if you prefer a containerized Postgres and API:

```sh
docker compose up --build
```
