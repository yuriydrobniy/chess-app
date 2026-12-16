# Changes

The newest version is first. When the package is updated, the agent applies every change after the version it last built.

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
