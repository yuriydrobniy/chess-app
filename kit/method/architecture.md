# App structure

Every app built from a package of this kind has the same five parts. The app's `SPEC.md` names the targets for each part and lists the app's events and effects. This document gives the general rules.

The goal: two builds from the same package have the same parts in the same places. A change in the spec then goes to a known part of the code, and the tests reach the app's logic without a screen.

## 1. The parts

| Part | What it contains | What it must not contain |
|---|---|---|
| **Core** | The domain logic: rules, calculations, formats. For example chess rules and the computer opponent | User interface, files, network, clock, threads, random numbers |
| **AppCore** | All app state in one value, and one update function: *state + event → new state + effects*. Also the values the screen shows that come from the state: texts, enabled controls, hit tests from the design values | The same as Core |
| **Effects** | Code that does the effects: read and write files, start and stop background work, wait for time, read the environment. It sends the results back to AppCore as events | Rules or decisions that belong in Core or AppCore |
| **UI** | Views that draw the state, and code that turns real input (mouse, keyboard, menu, accessibility) into events | Rules or decisions. A view only reads the state and sends events |
| **Tools** | Test modes and text tools, for example a command-line tool that calls Core, and the `--script` and `--snapshot` modes of the app | A second, simpler copy of the logic |

Dependencies go in one direction only: Core ← AppCore ← Effects and UI ← the app and its tools. A lower part never imports a higher one.

## 2. The update function

- AppCore has one function that takes the current state and one event, and returns the new state and a list of effects. It does nothing else. The same state and event always give the same result.
- **Events** are everything that happens to the app: user input (pointer down, moved and up with a position, key presses, control actions), and results of effects (a file was read, a calculation is finished).
- **Effects** are everything the app does to the outside: save, start a calculation, wait. An effect is a value. AppCore describes it; the Effects part does it.
- Background work carries a number from the state that started it. If the number in the result is not the current one, AppCore ignores the result. Thus an old result never changes a newer state.
- The design values and other read-only data are given to AppCore as values. AppCore does not read files.

## 2a. Data files

Every text the app shows, every design value and every number that sets behaviour (for example the values of a game opponent) is in a data file in `app/`, for example `texts.json`, `design-values.json`, `engine.json`. The app reads these files at run time from its resources; the code never contains a copy. Thus a change to a text or a number changes only the data file, and a builder cannot copy a value wrong. Core and AppCore get the values from the Effects part, as values. The `resources` list in `app.json` names the files; the kit copies them into the app and next to the text tools.

## 3. Test modes use the same code

- **Script mode** sends each script command as an event to the same update function. Its own runner does the effects at once and in order, so a script always gives the same result. Effects that depend on time (for example a minimum wait) are skipped. Background work is held until a script command asks for it.
- **Snapshot mode** makes a state with AppCore and draws it with the same UI views as the window. Some states in pictures cannot be reached with events (for example a selected empty square). For these, AppCore can have functions that set the state directly. Only snapshot mode uses them. Snapshot mode does no effects.
- A text tool calls Core directly.

## 4. How the kit checks it

`spec/app/app.json` names the Core and AppCore targets under `structure`. `spec/kit/build.sh` stops with `BUILD FAILED` before it compiles, if:

- a named target does not exist;
- a file in Core imports anything other than `Foundation`;
- a file in AppCore imports anything other than `Foundation`, `CoreGraphics` and the Core target. AppCore needs `CoreGraphics` for the geometry of points and rectangles in hit tests (`contains`, `minX`, `offsetBy`); `Foundation` alone gives only the type names;
- a file in Core or AppCore uses files, user defaults, the clock, threads, timers, random numbers or the process environment (`FileManager`, `UserDefaults`, `Date()`, `DispatchQueue`, `Thread`, `Task`, `Timer`, `.random(`, `SystemRandomNumberGenerator`, `arc4random`, `ProcessInfo`, `NSApplication`).

The check reads only the source text. It does not prove that the code is pure. It finds the common mistakes early, and the rules above still apply.
