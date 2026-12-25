## 1.0.91

- Fixed windows file CR issues.

## 1.0.8

- Fix SQLite database persistence by symlinking the correct database file (`rustdeskapi.db`) to `/data/api`.
- Set default API and Web Admin language to English (`RUSTDESK_API_LANG=en`).

## 1.0.7

- Fix SQLite persistence by symlinking `db.sqlite3` and restoring all files in `/data/api` into `/app/data` on startup so users, address books, and device logs survive add-on restarts.

## 1.0.6

- Persist SQLite database (`rustdesk.db`) to `/data/api` so users, address books, and device logs survive add-on restarts.

## 1.0.5

- Initial release of all-in-one RustDesk ID/Relay Server, API, Web Admin, and Web Client.
