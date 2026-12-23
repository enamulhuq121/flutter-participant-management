# Project 1: Name Save App

A minimal Flutter practice app. One screen: Name text field and Save button. A successful save clears the text field and briefly shows "Name saved". Saved names are not displayed. Project 2 will read the same SQLite table as a list.

## Run in VS Code
Open this folder in VS Code, select an Android emulator or phone, and press F5.

## Learning flow
1. TextField and Save button
2. Read input using TextEditingController
3. Reject blank input after trim
4. Create SQLite participants table (id, name)
5. Insert a new row on every valid Save
6. Clear field and confirm success
7. Test and build APK

## Tests and build
`flutter analyze`
`flutter test`
`flutter build apk --debug`

Existing records are preserved (same Android app ID, database file participants.db and table). Do not uninstall or clear app data when upgrading to Project 2. Use fictional names for practice. Widget tests use fake storage, while Android tests verify actual SQLite.
