# Flutter concepts in Campus Connect

- `MaterialApp`, `ThemeData`, `Scaffold`, `AppBar` and `NavigationBar` define the shell and consistent screen styling.
- `StatelessWidget` renders reusable UI and `StatefulWidget` keeps form, filter, and asynchronous screen state. `setState` refreshes a local screen. Controllers are disposed when the route closes.
- Provider supplies `CampusSession`. Its Supabase Auth stream updates the session gate. Simple detail routes use `Navigator` and `MaterialPageRoute`.
- `FutureBuilder` represents loading, error, empty and loaded data from feature services. `async` and `await` let the UI stay responsive during database and Storage calls.
- Models convert database JSON into names, dates, IDs, and other Dart values. Nullable fields represent optional data such as an event poster or a first-login section.
- `Form` and `TextFormField` validate input before calls. File Picker and Image Picker supply bytes to the services. The server still enforces constraints, ownership and file permissions.
- Row, Column, Flexible, Wrap and constrained scrollable bodies control layout. The sections use `Asia/Karachi` for timetable calculations.
