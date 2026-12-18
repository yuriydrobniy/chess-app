# Changes

The newest version is first. When the package is updated, the agent applies every change after the version it last built.

## 0.6 (in progress)

New package layout. The app's behaviour does not change. Your code needs no change; only the commands and the paths in `spec/` change.

- `spec/` has a new layout: `BUILDER.md` (how you work), `app/` (what to build), `kit/` (how to build and check). See `spec/BUILDER.md` section 1.
- New commands: `bash spec/kit/build.sh` and `bash spec/kit/run-tests.sh`. The old `spec/build.sh` and `spec/run-tests.sh` are gone.
- The general rules for the agent and the general "Finished means" points moved from `SPEC.md` sections 1, 2 and 9 to `BUILDER.md`. The rules themselves are the same.
- Paths: `pieces/` is now `app/assets/pieces/`. `test-data/*.in` and `*.expected` are now `app/tests/chess-tool/`. `test-data/scripts/` and `test-data/pictures/` are now `app/tests/scripts/` and `app/tests/pictures/`. In the app bundle, the folder is still `Contents/Resources/pieces/`.
- New: `app/app.json`, with the app name, targets and resources for the kit scripts.
- After an update, `spec/changes/<old>-to-<new>.diff` can show every changed line.
- **Code change needed:** new data files `app/texts.json` (every visible text, and the accessibility texts for squares) and `app/engine.json` (the numbers of the computer opponent). The app reads both from its `Contents/Resources` folder; `chess-tool` reads `engine.json` from `build/Resources/`, where `spec/kit/build.sh` copies it. Remove the texts and the engine numbers from the code. `ChessCore` gets the engine values and `ChessAppCore` gets the texts as values (`SPEC.md` sections 1, 7 and 8, `engine-rules.md` sections 2 to 4). The texts and the numbers are the same as before, so all expected results stay the same.
- **Rule IDs:** every rule in `SPEC.md` and `engine-rules.md` starts with an ID, for example `R-UNDO-2`. From now on, this list names the changed rules by their IDs. Each script names its rules in its second line (`# Rules: ...`); thus every `state at line N` in the expected files is one line later. The results are the same.
- Rules with a new or changed meaning in 0.6: `R-BASE-1`, `R-LIB-1` (libraries); `R-STRUCT-1` to `R-STRUCT-6` (structure, resources); `R-SCRIPT-2`, `R-SNAP-1` (test modes use AppCore); `R-LOOK-1`, `R-CARD-1`, `R-KEY-2`, `R-A11Y-1`, `R-STATUS-1` (texts from `texts.json`); `R-TOOL-1` (`chess-tool` reads `engine.json`); `R-EVAL-1` to `R-EVAL-4`, `R-SEARCH-2`, `R-CHOOSE-1` (numbers from `engine.json`).
- Libraries: `app.json` has a list `libraries` with exact versions (`SPEC.md` section 8, Libraries). For this app the list is empty, so nothing changes for you. `spec/kit/build.sh` stops if `Package.swift` uses a package that is not in the list.
- `kit/install.sh` replaces `update-project.sh`. It does not update projects from before 0.5.
- **Code change needed:** the app has a fixed structure now: Core, AppCore, Effects, UI and Tools (`spec/kit/method/architecture.md`, and `SPEC.md` section 8, Structure). Move all app state and its logic into a new library target `ChessAppCore`, with one update function: state + event → new state + effects. `ChessAppCore` imports only Foundation, CoreGraphics and `ChessCore`. Saving and the computer calculation become effects. Script mode sends its commands as events to the same function. `spec/kit/build.sh` stops if `ChessCore` or `ChessAppCore` imports other modules or uses files, the clock, threads or random numbers.

## 0.5.3

The 11 decisions of the reference build are rules now. An app that already made these choices needs only the new script commands.

- New script commands `pointer-down X Y`, `pointer-move X Y` and `pointer-up X Y` (section 8). They call the same input layer as the other commands.
- New script `13-pointer-and-controls` and one new `errors` test.
- Section 6, Moving: a short press on a piece that ends on a neighbouring square, before the pointer moved 4 points, is a click on the pressed piece. The promotion card is cancelled only if the press starts and ends outside it.
- Section 6, new part Controls: a control acts only if the press and the release are inside the same control. It looks pressed only while the pointer is down and inside it.
- Section 6, Keyboard and menu: Enter on the numeric keypad acts as Return. The `Game` menu items do exactly what their keys do.
- Section 8, chess-tool: a half-move number below 0 is an error.
- Section 8, Pictures: `selected:` accepts any square. `promotion:` with a move that is not a legal promotion is an unknown state.
- Section 8, Script mode: spaces at the start and end of a line are ignored, and words are separated by spaces or tabs. A line with too many or too few words, or a number that is not a whole number, is an error. Wrong `--script` arguments or an unreadable script exit with code 1.

## 0.5.2

The package is complete. The app's behaviour does not change.

- New: `design/` with the 9 reference pictures. Run the full tests now: `bash spec/run-tests.sh`, without `--no-pictures`.
- Move list (section 5, side panel): when the rows do not fit, the newest row is completely visible at the bottom, and the row at the top can be partly cut. `design/09-long-draw.png` shows it.

## 0.5.1

No change to the app's behaviour or rules. Only the tests changed.

- The 12 files `test-data/scripts/*.expected` now end with the empty line after the last `state`, as `SPEC.md` section 8 says. Before, that last empty line was missing. If your app follows section 8, it needs no change.
- `run-tests.sh` stops each `--script` call after 60 seconds and each `--snapshot` call after 30 seconds, and reports it. An app that opens a window in these modes no longer makes the tests wait forever.
- `make-pictures.sh` makes all pictures it can, names each picture that failed, and has the same time limit.

## 0.5

- The package lives in a folder named `spec` inside the project folder. Your code stays in the project folder. Run `bash spec/build.sh` and `bash spec/run-tests.sh`.
- The first line of `DECISIONS.md` is `Spec version: X`, the version from `spec/VERSION` that the app was last built for.
- New: `VERSION`, `CHANGES.md`, `update-project.sh`, `make-pictures.sh`.

## 0.4

- New script mode (`--script`, section 8) with 12 test scripts in `test-data/scripts/`. All input goes through one input layer.
- The agent must not control the screen, mouse or keyboard. A person does `CHECKLIST.md`.
- Opening the New Game card clears the selection.
- Cancelling a promotion clears the selection. A click inside the promotion card but not on a piece does nothing.

## 0.3

- The 25 decisions of the first build became rules in `SPEC.md`.
- A snapshot with a missing or damaged game file, or an unknown state, exits with code 1 and writes no picture.
- `design-values.json`: pressed colours for card options.
- 9 new chess-tool tests: FEN checks and castling rights.

## 0.2

- First complete package without reference pictures.
