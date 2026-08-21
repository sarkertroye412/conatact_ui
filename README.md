# Contact Management App — Flutter CRUD Assignment

A clean Flutter Contact Management App using a local SQLite database.

## Assignment requirements covered

- Add a new contact
- View all saved contacts
- Update contact information
- Delete a contact
- Search contacts by name
- Contact fields: ID, Name, Phone Number, Email, Address
- Bonus: Favorite contacts + favorites-only filter

## Technology

- Flutter / Dart
- Material 3
- SQLite through `sqflite`
- `path` for database path handling

The current stable `sqflite` package is `2.4.3`; it requires Dart 3.12. If your Flutter installation uses an older Dart SDK, use `sqflite: ^2.4.2+1` instead (requires Dart 3.10).

## Project setup

The ZIP contains the complete application source (`lib/`, `pubspec.yaml`, and README).

### Option A — easiest

Create a new Flutter project:

```bash
flutter create contact_management_app
```

Then replace its `pubspec.yaml` and `lib/` folder with the files from this ZIP.

Run:

```bash
flutter pub get
flutter run
```

### Option B — use the included source folder

Open the project folder in VS Code/Android Studio and run:

```bash
flutter pub get
flutter run
```

If the generated platform folders are missing, run `flutter create .` once from the project root.

## Database design

SQLite table: `contacts`

| Column | Type | Constraint |
|---|---|---|
| id | INTEGER | PRIMARY KEY AUTOINCREMENT |
| name | TEXT | NOT NULL |
| phone | TEXT | NOT NULL |
| email | TEXT | NOT NULL |
| address | TEXT | NOT NULL |
| isFavorite | INTEGER | NOT NULL, default 0 |

`isFavorite` is the bonus feature and is stored as `0/1` in SQLite.

## App flow

Home Screen
→ Search / Favorites
→ Add Contact
→ Save to SQLite
→ Contact List
→ Edit / Update
→ Delete
→ Favorite toggle

## Submission checklist

- [ ] Run `flutter pub get`
- [ ] Test Add
- [ ] Test View/List
- [ ] Test Search
- [ ] Test Edit/Update
- [ ] Test Delete
- [ ] Test Favorite
- [ ] Test Favorites-only filter
- [ ] Take screenshots if required
- [ ] Push the project to GitHub
- [ ] Submit the GitHub repository link

## Notes

The database is local to the device. Closing and reopening the app does not remove saved contacts because SQLite persists them in the app's database directory.
