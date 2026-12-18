# Maintainer tools

Tools to change the package. `kit/install.sh` does not copy them to the builder, and the builder does not need them. Needs Node.js 18 or newer; the cross-check needs Python 3.

| Path | What it is |
|---|---|
| `regenerate.mjs` | Recomputes every `.expected` file in `app/tests/` from its input. `--check` only reports differences |
| `ref/a.mjs` | Reference chess rules and computer opponent (`engine-rules.md`). Reads `app/engine.json` |
| `ref/tool.mjs` | Reference `chess-tool`. Run: `node ref/tool.mjs < ../app/tests/chess-tool/play.in` |
| `ref/app.mjs` | Reference model of the app behaviour for script mode. Reads `app/texts.json` and `app/design-values.json` |
| `ref/runscript.mjs` | Runs one script: `node ref/runscript.mjs <script> <empty-data-folder>` |
| `crosscheck/` | Second, independent implementation in Python. `bash crosscheck/run.sh` |
| `preview/mock.py`, `preview/shot.py` | Draw a layout preview from `design-values.json` (needs Python Playwright) |
| `preview/cmp.py` | Python version of the picture comparison, for trying thresholds |
| `preview/pieces.mjs` | Redraws `app/assets/pieces/` (needs the npm package `sharp`) |
| `history/` | One-time generators of the first test data, with their intermediate files. Their paths refer to the original workspace. Kept only to show where the test positions came from |

## Checking that tests catch bugs

Copy `ref/` to a temporary folder, change one rule there, and point `kit/run-tests.sh` at it with stand-ins: `build/chess-tool` runs `node <copy>/tool.mjs`, and `LocalChess --script` runs `node <copy>/runscript.mjs`. Every deliberate bug should make at least one test fail. Bugs tried so far, all caught: no en passant, castling through an attacked square, repetition counted wrong, 50-move rule off by one, wrong knight value, wrong tie rule, search without game history, no promotions in the capture search, depth 2, undo always one half-move, drag threshold 3, click outside the promotion card ignored, New Game card keeps the selection, side option active for two players, Black not at the bottom, second press keeps the selection, control acting on a release anywhere or on another control, a short press that ends on the next square counted there, the promotion card cancelled by only a press or only a release outside it, tab not a word separator in scripts. Note: `ref/app.mjs` reads `../../app/design-values.json`, so keep the same relative path in the copy.
