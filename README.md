# Name Save App - Save and Display

Version v0.2.0 (save-and-display branch): Name TextBox, Save Button, and the latest saved name below the button. On launch, the last stored row is read from SQLite. Each successful save adds a new row. No list or CRUD yet.

Earlier version v0.1.0 (main): only Name and Save; no saved data shown.

## Run
Open the folder in Android Studio or VS Code. Select an Android emulator or phone, then Run / F5. Use Android (the sqflite database uses Android SQLite). Run flutter pub get if needed.

## Test
`flutter analyze`
`flutter test`
`flutter build apk --debug`

The same Android app ID and participants.db are used in both versions. Update on the same Android device and signing identity without uninstalling or clearing app data, to retain earlier dummy rows. Project 2 will list all rows.
