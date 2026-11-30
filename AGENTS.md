# Project guidance

## App

This repository contains an iPhone task app for capturing tasks, assigning them to dates, setting reminders, and repeating tasks daily. The intended feel is cute, calm, clean, and minimalist, using familiar iOS patterns.

## Stack and platform

- Native iOS app built with Swift and SwiftUI.
- Minimum deployment target: iOS 17.
- SwiftData stores tasks and people reminders locally on the device.
- UserNotifications schedules local reminders; reminders should work without a server or internet connection and require notification permission.
- No backend or account system is currently part of the app.

## Project layout

- `NotesBloom.xcodeproj/` is the Xcode project. Open it in Xcode to build and run the app.
- `NotesBloom/` contains the Swift app source files.
- `README.md` contains concise setup and usage notes.
- Keep app source files in `NotesBloom/`; keep project-level documentation at the repository root.

## Existing code

- `NotesBloomApp.swift` is the app entry point and configures the SwiftData model container.
- `Note.swift` defines the persisted task model, including its scheduled day, reminder, completion, and daily recurrence fields (the type name can be renamed in a coordinated refactor).
- `NotesHomeView.swift` provides the Habits, Tasks, People, and blank More tabs.
- `HabitsView.swift` lists daily recurring tasks; `TasksView.swift` lists one-time tasks for today; `MoreView.swift` is the blank fourth tab.
- `PeopleView.swift`, `PeopleReminder.swift`, `PeopleReminderRow.swift`, and `PersonReminderEditorView.swift` implement locally stored people details and optional dated or yearly reminders.
- `TaskListView.swift` contains shared list layout and add-task presentation; `TaskRow.swift` contains the reusable task row.
- `NoteEditorView.swift` creates and edits tasks and schedules reminders.

## Change guidance

- Prefer native SwiftUI controls and platform conventions. Keep the visual design warm and restrained.
- Keep tasks stored locally. Do not add a server, analytics, or account requirements without an explicit product decision.
- When changing persisted model fields, consider existing on-device data and SwiftData migration behavior.
- Keep notification identifiers stable for a task, and remove or replace pending notifications when a reminder is changed or cleared.
- Daily tasks track completion separately for each calendar day; a daily reminder uses a repeating local notification at the chosen time.
- Request notification permission only when the user enables a reminder.
- Preserve the project’s Xcode file references when moving or adding Swift files.
- Do not commit personal Xcode workspace state under `NotesBloom.xcodeproj/**/xcuserdata/`.

## Running

Open `NotesBloom.xcodeproj` in Xcode, select an iPhone simulator or a connected iPhone, and run the `NotesBloom` scheme. A physical-device build needs signing configured with the developer’s Apple Account.
