## First run
The first start builds the image, creates the database and loads sample data (books, readers, active and returned borrowings, with due dates relative to the current day).

```bash
docker compose up
```

## Code quality checks
Tests, linting and security checks run in the container:
```bash
docker compose run --rm api bundle exec rspec    # tests
docker compose run --rm api bin/rubocop          # code style
docker compose run --rm api bin/brakeman         # static security analysis of the app code
docker compose run --rm api bin/bundler-audit    # known vulnerabilities in the gems (Gemfile.lock)
```

The suite fails if line coverage drops below 95% (SimpleCov). Request specs validate every response against the OpenAPI document (`docs/openapi.yaml`).

## How to use
### API
The API is documented with Swagger, and you can send test requests from there:
http://localhost:8080/

### Reminders
The seeds mentioned above are set up so that on the day they are loaded, a few borrowings already qualify for reminders. To enqueue the reminders, run:
```bash
docker compose exec api bin/rails runner "DueSoonReminderJob.perform_later; DueTodayReminderJob.perform_later"
```
Note: if the jobs have already run automatically that day, there is no need to enqueue them by hand.

You can see the sent emails here:
http://localhost:3000/letter_opener

## Decisions
### Starting assumption
All decisions below are based on the assumption that the requirements are complete and precise. Some missing information could suggest that something was forgotten, but I treated it as a deliberate omission. I didn't add those things, to stay precise about the scope. In day-to-day work I would ask for clarification in cases like this. For example, I took the lack of any mention of editing books to mean that the API is not expected to support it. I also took the lack of clear information about an API for readers to mean that reader management deliberately lives outside this system. More on this below.

### No API for readers
The requirements list what the API lets staff do, and all of it is about books. Readers are only described as data. I didn't add reader management, to stay within that scope. The assumed scenario: readers are managed in another system and reach this one through an export/import. Locally the seeds stand in for that import.

### No editing of books
The requirements let staff add, delete, list and show books and change their status (borrow/return), but not edit their data. Leaving out editing is a deliberate choice to stay within that scope, not an oversight. A `PATCH /books/:id` would be a small addition if needed.

### Serial numbers and card numbers come from the client
Both are six-digit strings (leading zeros allowed, e.g. `000123`): the number already on a book's label and on a reader's card, which staff scan or type in. The system validates their format and uniqueness and doesn't generate them. The database enforces both too (a check constraint and a unique index).

### One active borrowing per book is enforced by the database
A book can have only one active borrowing. Besides the model validation, a partial unique index on active borrowings (`book_id WHERE returned_at IS NULL`) enforces this in the database, so two simultaneous borrow requests can't both succeed.

### The due date is stored when a book is borrowed
`due_on` is saved with the borrowing (borrow date + loan period) rather than computed. Reminder queries are simple and indexed, and changing `LOAN_PERIOD_DAYS` affects new borrowings only: we don't change a loan's terms while it runs.

### Deleting: the history belongs to the book
The API is built around books, so their borrowing history is kept:
- Deleting a book deletes its history too. There is no reason to keep records of who had a book that no longer exists.
- Readers can be deleted by the system that manages them. Their borrowings then stay in the books' history with `"reader": null`. A reader leaving the library doesn't mean we stop wanting to know the book was borrowed at the time. This also suits GDPR: the personal data is gone and the history is anonymised. A book still borrowed by a deleted reader stays borrowed until it is returned, and no reminders are sent for it.

### Reminders run on Solid Queue
I considered Solid Queue, Sidekiq, and a rake task run by cron.
- Sidekiq was ruled out because it needs an extra Redis service, which we wouldn't need for anything else at the moment.
- Since right now we only have scheduled jobs, a rake task with cron would be fine. But without a queue we couldn't send emails asynchronously. The rake task would have to send them one after another, which would make error handling harder.
- I chose Solid Queue because it can schedule jobs at a given time and it can also send emails asynchronously. A failed delivery affects only the job for that one email and doesn't block the others. The failed email stays in Solid Queue's failed jobs and can be retried from there. Solid Queue also keeps jobs in the same PostgreSQL database and is the default job backend in Rails 8.

### Reminder timestamps make the jobs idempotent
Each borrowing has a timestamp per reminder. A job sets it with a single atomic `UPDATE ... WHERE <timestamp> IS NULL` and enqueues the email only if that update changed the row. So running a job again, or twice at the same time, never sends a duplicate. A failed delivery stays in Solid Queue's failed jobs and can be retried from there. It doesn't block the other emails. The timestamps also show when each reminder went out.

### "Due soon" uses a date range, "due today" an exact date
The "due soon" job picks every borrowing due within the next `REMINDER_DAYS_BEFORE` days, not only the ones due exactly that many days ahead. A reminder isn't lost when the worker was down on the day, and increasing `REMINDER_DAYS_BEFORE` doesn't skip anyone. "Due today" matches today only, because a late "return it today" would not be true.

## Limitations and ideas

### Authentication and authorization
The API is open. Staff accounts and roles would have to come first before real use.

### Separate controller and API for borrowings
Because of the requirements, `GET /books/{id}` currently returns the book details together with the full list of borrowings. Depending on the client, the book view could load the history lazily from a separate endpoint with pagination. This would affect performance. With a separate controller for `borrowings`, I would consider moving the `borrow` and `return` logic there.

### Filters
Lists are paginated but can't be filtered (e.g. `GET /books?status=borrowed`).

### Overdue handling
There are no reminders after the due date and no "overdue" flag in the API. The system could send a reminder every few days.

### Production deployment
Docker Compose runs the app in development mode. A production image and deployment setup are out of scope.

### Real email delivery
Production needs an SMTP or email API provider configured.

### CI
Tests and RuboCop are run locally. There is no CI pipeline.
