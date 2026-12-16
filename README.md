# Local Chess: a specification for AI agents

This repository does not contain an app. It contains everything an AI coding agent needs to build one: the specification, the chess rules, the design values, the piece images and ready-made tests.

Give this package to any AI coding agent on any Mac. The agent writes all the source code. Every build gives almost the same app: the same rules, features, texts and computer moves, and nearly the same look. The code inside can be different.

**Version 0.5.1 (draft).** The reference pictures (`design/`) are missing. They will come from the first accepted build. Until then, the picture test cannot run.

## The app

Local Chess is a native macOS chess app (Swift and SwiftUI, macOS 14 or newer, works offline).

- Play against the computer as White or Black. The computer has one level.
- Play with two players on one Mac.
- Move pieces with a click or with a drag.
- Undo, flip the board, start a new game, see the list of moves, promote a pawn.
- The app saves the game and restores it at the next start.

The computer opponent uses a fixed algorithm (`engine-rules.md`). The same position gives the same move on every Mac.

## What you need

- A Mac with macOS 14 or newer.
- Swift. If it is missing, run `xcode-select --install`.
- An AI coding agent that can read files and run shell commands, for example Claude Code.

## Build the app

1. Download this repository:

   ```bash
   git clone https://github.com/yuriydrobniy/chess-app.git
   ```

2. Copy the package into a new, empty project folder. The script puts it in `spec/` inside that folder:

   ```bash
   bash chess-app/update-project.sh ~/Projects/local-chess
   ```

3. Open your AI agent in `~/Projects/local-chess`.
4. Give the agent the prompt that the script printed:

   ```text
   Read spec/SPEC.md and build the app exactly as specified.
   ```

The agent builds the app with `bash spec/build.sh`. It checks the app with `bash spec/run-tests.sh --no-pictures`. The app is `build/Local Chess.app` in the project folder.

The agent writes its own choices in `DECISIONS.md`. The first line of that file is the spec version that the agent built for.

## Check the app

The tests check the chess rules, the computer moves and the reactions of the app. They do not check real mouse and keyboard events or the look on a real screen. A person does that part.

Follow `CHECKLIST.md` after the tests pass. It takes about 5 minutes.

**Do not let the agent control the screen, the mouse or the keyboard.** The agent does not need computer use. The script mode of the app (`--script`) does those tests without the screen.

## Update a project

When a new version of this package is available:

1. Get the new version:

   ```bash
   git -C chess-app pull
   ```

2. Run the same command as before:

   ```bash
   bash chess-app/update-project.sh ~/Projects/local-chess
   ```

3. Give the agent the prompt that the script printed.

The script replaces only `spec/` in the project folder. It does not change your code. The agent reads `CHANGES.md` and applies every change after the version in `DECISIONS.md`.

## Contents

| Path | What it is |
|---|---|
| `SPEC.md` | The main specification: features, behaviour, texts, technical rules. Start here |
| `engine-rules.md` | How the computer chooses its move |
| `design-values.json` | Every position, size, colour and font size |
| `pieces/` | 12 original piece images |
| `test-data/` | Inputs and expected results for the tests, and 12 behaviour scripts |
| `build.sh` | Builds the app |
| `run-tests.sh`, `tools/` | Check the built app |
| `make-pictures.sh` | Makes the reference pictures from an accepted build |
| `CHECKLIST.md` | Manual check for a person |
| `VERSION`, `CHANGES.md` | The package version and the changes in each version |
| `update-project.sh` | Copies the package into a project folder |
| `LICENSE` | The license (see below) |
| `maintainer/` | Tools to change the package: a reference model, a second engine for cross-checks, test generators. See `maintainer/README.md`. Not needed to build the app |

## Change the specification

Every change to a rule also changes the reference model and the tests. Then the expected results are made again and checked against a second, independent engine. `maintainer/README.md` describes the tools. They need Node.js 18 or newer, and Python 3 for the cross-check.

## License

This package is under the [PolyForm Noncommercial License 1.0.0](LICENSE). The license also covers apps that you build from it.

- **Noncommercial use is free.** You may read the package, build the app, change it and share it for personal, educational or other noncommercial purposes. Keep the `LICENSE` file with every copy.
- **Commercial use needs a separate license.** This includes selling the package or an app built from it, and using it in a company. To get a commercial license, contact the author through [GitHub](https://github.com/yuriydrobniy).

**Contributions:** before you send a change, agree that the author may use it under any license, also a commercial one. A change without this agreement cannot be accepted.
