# Local Chess for macOS: specification

Version 0.5.3, 16 December 2026.

**You are the coding agent. Build the complete app from this package. You write all the app's source code.**

## 1. The package

The package is in a folder named `spec` inside the project folder. Your work goes in the project folder itself:

```text
project/
  spec/          the package, read-only for you
  Package.swift  you write this
  Sources/       you write this
  DECISIONS.md   you write this
  build/         created by spec/build.sh
```

Paths in this specification are relative to `spec/`, unless they belong to your work (`Package.swift`, `Sources/`, `build/`, `test-output/`).

| File | What it defines | Status |
|---|---|---|
| `SPEC.md` | Features, behaviour, texts, technical rules | ready for review |
| `engine-rules.md` | How the computer chooses its move | ready for review |
| `design-values.json` | Every position, size, colour and font size | ready for review |
| `pieces/` | 12 piece images, 240 × 240 pixels, transparent | ready for review |
| `test-data/` | Inputs and expected results for the tests | ready |
| `build.sh` | Builds `build/Local Chess.app` in the project folder | ready |
| `run-tests.sh`, `tools/` | Check the built app | ready |
| `design/` | Reference pictures of each screen state | ready |
| `CHECKLIST.md` | Short manual check for a person, not for you | ready |
| `VERSION`, `CHANGES.md` | Package version and what changed in each version | ready |
| `update-project.sh`, `make-pictures.sh` | For the person who manages the package, not for you | ready |

If two files disagree, this order decides: `SPEC.md`, `engine-rules.md`, `design-values.json`, `design/`.

## 2. Rules for the agent

1. Do not change anything in `spec/`. Write your code in `Sources/` and create `Package.swift` in the project folder.
2. Use only Swift and the frameworks included in macOS. No external packages, no downloaded code, no web view.
3. Do not add features, texts, animations, sounds or settings that are not in this specification.
4. Do not ask about things this package already decides. If something is missing, choose the simplest solution and write it in `DECISIONS.md`. Its first line is `Spec version: X`, the content of `spec/VERSION` you built for.
5. If something in the package is wrong or impossible, stop and report it. Do not work around it.
6. Do not control the screen, the mouse or the keyboard, and do not use computer use or Accessibility to operate apps. The tests in `run-tests.sh` replace this. A person does the final manual check.
7. You are finished only when every point in section 9 is true.

## 3. What the app does

**Included**

- A game against the computer (one level), as White or Black.
- A game for two players on one Mac.
- Moving by click and by drag.
- Marks for the selected piece, legal targets, the last move and check.
- Promotion to queen, rook, bishop or knight.
- Undo, flip board, new game, list of moves.
- Automatic saving and restoring of one game.

**Not included:** internet, accounts, clocks, levels, hints, analysis, opening names, PGN import or export, draw offers, resigning, sounds, animations, themes, settings, languages other than English.

## 4. Chess rules

All normal chess rules apply, including castling, en passant and promotion.

The game ends immediately in these cases. Check them in this order and use the first that is true:

| Order | Code | Condition |
|---|---|---|
| 1 | `checkmate` | No legal moves, king in check |
| 2 | `stalemate` | No legal moves, king not in check |
| 3 | `insufficient` | Only the two kings; or the kings and one knight; or the kings and one or more bishops (of either colour) that all stand on squares of the same colour |
| 4 | `repetition` | The current position has appeared for the third time in this game |
| 5 | `fifty-move` | 100 half-moves in a row without a pawn move or capture |

Two positions are the same when the pieces, the side to move, the castling rights and the en passant possibility are the same. En passant counts only if a legal en passant capture exists. FEN text follows the same rule: write the en passant square only if such a capture is legal.

**Move text** uses standard algebraic notation: `e4`, `Nf3`, `exd5`, `O-O`, `O-O-O`, `bxa8=N`, `Qh4#`, `Bb5+`. En passant is written like a normal capture. If two pieces of the same type can legally go to the square, add the file; if that is not enough, the rank; if that is not enough, both.

## 5. Screen

There is one window with the title `Local Chess`. Its content size is fixed and it cannot be resized or shown full screen. Closing the window quits the app.

Take all positions, sizes and colours from `design-values.json`. Colours are sRGB. The app always looks the same in macOS light and dark mode.

- Draw buttons, options and cards yourself with these values. Do not use the standard macOS look, because it changes between macOS versions.
- There is no hover effect. Controls have only a normal, pressed, disabled and keyboard-focus look.
- **Pressed:** a control with the background `control` or `lightSquare` uses `controlPressed`; one with `primary` uses `primaryPressed`.
- **Disabled:** the whole control, its text included, uses the `disabled` opacity. While a card is open, the `Undo`, `Flip` and `New Game` buttons also look disabled under the scrim.
- **Keyboard focus:** controls can get focus only when the macOS setting "Keyboard navigation" is on. Space activates the focused control. The focus ring is drawn outside the control, `focusRing.offset` points from its edge, with the control's corner radius plus the offset.
- Nothing is animated. A moved piece appears on its new square at once.

### Board

- a1 is a dark square.
- Normal direction: White at the bottom. Flipped: Black at the bottom.
- Draw each square from bottom to top in this order: square colour, last move, check, selected, coordinates, piece, legal marker.
- **Last move:** mark the from-square and the to-square.
- **Check:** mark the square of the king in check, also after checkmate.
- **Legal marker:** a filled dot on an empty target, a ring on a capture, including en passant. `legalRingDiameter` is the ring's outer diameter.
- **Coordinates:** the file letter is in the bottom-right corner of each square in the bottom row. The rank number is in the top-left corner of each square in the left column. They follow the board direction.

### Side panel

- **Status:** one text from section 7, vertically centred. It may use two lines.
- **Move list:** one row per full move, with the number (`1.`), White's move and Black's move. Text is vertically centred in its row. The first row is at the top of the list. It always scrolls to the newest move. Scroll bars are hidden. When the rows do not fit, the newest row is completely visible at the bottom of the list, and the row at the top can be partly cut (see `design/09-long-draw.png`).
- **Buttons:** `Undo`, `Flip`, `New Game`.

### New Game card

It appears over the whole window, with the scrim behind it. Clicking the scrim does nothing. Texts: title `New Game`; label `Opponent` with options `Computer` and `Two Players`; label `You play` with options `White` and `Black`; buttons `Cancel` and `Start`.

### Promotion card

It appears over the board, with the scrim over the whole window. It shows four pieces in the colour of the side that promotes. It has no text. Under the scrim, the pawn stays selected and its legal markers stay visible.

## 6. Behaviour

### New game

- On the first launch, the New Game card is open over the start position. `Cancel` is disabled.
- The card always opens with `Computer` and `White` selected.
- With `Two Players` selected, the `You play` label and its options look disabled, and the options cannot be clicked.
- `Start` begins the new game and replaces the old one. There is no extra question.
- `Cancel` closes the card and changes nothing else.
- Opening the card clears the selection.
- A new game starts with the human's side at the bottom; with two players, White.

### Moving

- A player can select only pieces of the side to move and, against the computer, only their own pieces.
- **Click:** click a piece to select it, then click a legal target to move. Clicking another own piece selects that one. Clicking the selected piece or any other square clears the selection.
- **Drag:** pressing on an own piece selects it. After the pointer has moved 4 points, the piece follows it, centred under the pointer, and its original square looks empty. Releasing on a legal target moves the piece. Releasing anywhere else puts it back and clears the selection.
- A press and release without a drag is one click: a piece that was not selected before stays selected, and a piece that was already selected is cleared. This is also true when the pointer moved less than 4 points and is released on a neighbouring square: it is a click on the pressed piece.
- A press on a square without a selectable piece does nothing. When the pointer is released on the same square, it counts as a click on that square.
- For castling, move the king two squares. Moving the king onto the rook does not castle.
- **Promotion:** the promotion card opens first, and the move is made after the choice. Until then the pawn stays on its old square. A click outside the card or pressing Escape cancels the move and clears the selection. It cancels only if the press starts and ends outside the card. A click inside the card but not on a piece does nothing.
- After the game ends, no piece can be selected.

### Controls

- Buttons, options and promotion pieces act when the pointer is released inside the same control where the press started. A release outside it, or on another control, does nothing.
- A control looks pressed only while the pointer is down and inside it.

### Computer

- The computer calculates in the background. The window must always react.
- Its move appears when the calculation is finished, but not earlier than 500 milliseconds after its turn began.
- While it calculates, `Undo`, `Flip` and `New Game` work.
- If the game changes during the calculation (`Undo` or `Start`), the old result must be thrown away.
- If the New Game card is open, the computer still makes its move in the current game.

### Undo

- **Two players:** takes back one half-move.
- **Computer:** takes back half-moves until the human's last move is also taken back. This is one half-move while the computer is calculating or if the human's move ended the game, otherwise two.
- It is disabled if there is no human move to take back.
- It works after the end of the game. The game then continues.
- It clears the selection. The last-move mark shows the move that is now the last one, if there is one.

### Flip

Turns the board around. It changes nothing else and keeps the selection.

### Keyboard and menu

| Key | Action |
|---|---|
| Command-N | New Game |
| Command-Z | Undo |
| Command-F | Flip |
| Return, or Enter on the numeric keypad | `Start`, when the New Game card is open |
| Escape | `Cancel` in the New Game card, if enabled; cancel promotion; otherwise clear the selection |
| Command-Q, Command-W | Quit at once, without a question |

The menu bar has the app menu (`About Local Chess`, `Quit Local Chess`) and a `Game` menu (`New Game`, `Undo`, `Flip`). Items that macOS adds by itself are allowed. The `Game` menu items do exactly what Command-N, Command-Z and Command-F do. While a card is open, `New Game`, `Undo` and `Flip` are disabled everywhere.

Every control and every square has an accessibility label. Squares use the form `e4, white pawn` or `e4, empty`. While a card is open, only the card can be reached with accessibility tools.

### Saving

- Save after every move, undo, flip and new game to `~/Library/Application Support/LocalChess/game.json`. If the environment variable `LOCAL_CHESS_DATA_DIR` is set, use that folder instead.
- Write to a temporary file first and then replace the old file.

```json
{ "version": 1, "mode": "computer", "humanSide": "white", "flipped": false, "moves": ["e2e4", "e7e5"] }
```

- On the first launch, nothing is saved until `Start` is clicked.
- `mode` is `computer` or `two-players`. With two players, the app writes `humanSide` as `white`, and when reading it ignores the value.
- `flipped` is `true` when Black is at the bottom.
- At launch, replay the moves to restore the game, including finished games. If it is the computer's turn, it starts calculating.
- If the file is missing or damaged, behave like the first launch. Damaged means: not valid JSON, a missing field, an unknown `version`, `mode` or `humanSide` value, an illegal move, or a move after the end of the game.

## 7. Status texts

Use exactly these texts. The first matching row applies.

| Situation | Text |
|---|---|
| Checkmate | `Checkmate. White wins.` or `Checkmate. Black wins.` |
| Stalemate | `Draw by stalemate.` |
| Insufficient material | `Draw by insufficient material.` |
| Repetition | `Draw by repetition.` |
| 50-move rule | `Draw by the 50-move rule.` |
| It is the computer's turn | `Computer is thinking…` |
| Check | `White to move. Check.` or `Black to move. Check.` |
| Otherwise | `White to move` or `Black to move` |

## 8. Technical rules

- macOS 14.0 or newer. Apple Silicon or Intel.
- Swift 5.9 or newer, from Xcode or the Command Line Tools. Start `Package.swift` with `// swift-tools-version:5.9`.
- SwiftUI for the interface. AppKit is allowed where SwiftUI cannot do something.
- The app must build with `swift build -c release`. There is no Xcode project.

| Target | Type | Content |
|---|---|---|
| `ChessCore` | library | Rules, notation and computer opponent. Imports only Foundation |
| `LocalChess` | executable | The app |
| `chess-tool` | executable | Text tool for the tests |

`spec/build.sh` creates `build/Local Chess.app` and copies `design-values.json` and `pieces/` into its `Contents/Resources` folder. The app reads both from there when it starts. **Do not copy the design values into the code.** If a file is missing, the app prints the file name to standard error and exits with code 1.

The bundle identifier is `local.chess.app`. Piece images are named `wK.png`, `wQ.png`, `wR.png`, `wB.png`, `wN.png`, `wP.png` and the same with `b`.

### chess-tool

It reads commands from standard input, one per line, with fields separated by a tab. It writes exactly one line per command. `moves` is a list such as `e2e4 e7e5`, separated by spaces, and may be empty. It is played from the FEN position before the command runs.

| Command | Output |
|---|---|
| `perft`, FEN, depth | Number of legal move sequences of this length |
| `eval`, FEN | Evaluation from White's side |
| `best`, FEN, moves | Computer's move, a space, its score. Example: `b1c3 24` |
| `play`, FEN, moves | Three fields separated by tabs: final FEN; result code from section 4, or `none`; all moves in standard notation, separated by spaces |

It writes `error` and continues in these cases:

- unknown command;
- FEN without six fields, with an unreadable field, or without exactly one king of each colour;
- a pawn on rank 1 or 8;
- an en passant square that is not on rank 6 with White to move, or on rank 3 with Black to move;
- a half-move number below 0, or a full-move number below 1;
- illegal move, or a move after the game has ended (section 4). A promotion move without its letter (`a7a8`) is illegal;
- `best` when the game has ended.

A missing moves field is the same as an empty one. A castling right in the FEN is kept only if the king and that rook are on their start squares; otherwise it is removed silently.

`perft` ignores draws. The history for repetition starts with the FEN position, which counts as its first appearance. The tool exits with code 0 at the end of the input.

### Pictures

`LocalChess --snapshot <game.json> <state> <output.png>` draws the window content without opening a window, saves it as a 2000 × 1440 pixel PNG (scale 2), and exits. It does not change the saved game, and the computer does not move. It uses the same views as the real app.

The picture must also contain the correct visible part of the move list. SwiftUI's `ImageRenderer` does not draw views that come from AppKit, and a scroll view can be one of them. If the list is empty in the picture, draw the window content with an off-screen `NSHostingView`, or lay out the visible rows yourself. Always use scale 2, whatever screen is connected.

| State | Shows |
|---|---|
| `normal` | The game as saved |
| `selected:e2` | The same, with the piece on e2 selected |
| `new-game` | The same, with the New Game card open and `Cancel` enabled |
| `promotion:a7a8` | The same, with the promotion card open for this move |

`selected:` accepts any square name. The square is shown as selected, also if it has no piece. `promotion:` is an unknown state if the move is not a legal promotion in the saved game.

If it is the computer's turn, the status is `Computer is thinking…`. If the game file is missing or damaged, or the state is unknown, the app writes the reason to standard error and exits with code 1 without writing a picture.

### Script mode

`LocalChess --script <script.txt> <data-folder>` runs a test script without opening a window and exits. It uses `<data-folder>` instead of the real save folder. It starts like a normal launch, so it reads `game.json` there if the file exists.

**Input must go through the app's own code.** Write all mouse, keyboard and button handling as one input layer: pointer down, pointer moved and pointer up with a position in window points, key presses, and control actions. The views translate real events into calls to this layer. Script mode calls the same layer. Do not write a second, simpler path for the tests.

Script lines are read in order. Spaces at the start and the end of a line are ignored. Empty lines and lines starting with `#` are ignored. Words are separated by one or more spaces or tabs.

| Command | What it does |
|---|---|
| `click e2` | Pointer down and up at the centre of the square, without movement |
| `drag e2 e4` | Pointer down at the centre of `e2`, 10 equal movements to the centre of `e4`, pointer up there |
| `drag-short e2` | Pointer down at the centre of `e2`, movement 3 points to the right, pointer up there |
| `click-point 20 20` | Pointer down and up at this window position in points, measured from the top-left corner |
| `pointer-down 20 20` | Pointer down at this window position |
| `pointer-move 20 20` | Pointer moved to this window position, with the pointer still down |
| `pointer-up 20 20` | Pointer up at this window position |
| `button undo` | Activates a control as a mouse click would. Names: `undo`, `flip`, `new-game`, `computer`, `two-players`, `white`, `black`, `cancel`, `start`, `queen`, `rook`, `bishop`, `knight`. A disabled or hidden control does nothing |
| `key cmd-z` | A key press. Names: `cmd-n`, `cmd-z`, `cmd-f`, `return`, `escape` |
| `wait-computer` | If it is the computer's turn, calculate its move and make it now. Otherwise nothing |
| `restart` | Throw away all app state and launch again from the data folder |
| `state` | Write the state, see below |

Square centres follow the current board direction and the positions in `design-values.json`.

Rules that make scripts repeatable:

- The computer's move is made only by `wait-computer`, never between other commands. The 500 millisecond minimum does not apply.
- Each command, including saving, is complete before the next command starts.
- An unknown command, a wrong name, a number that is not a whole number, or a line with too many or too few words writes `error at line N` to standard error and exits with code 1. Otherwise the exit code is 0.
- Wrong arguments for `--script`, or a script file that cannot be read, write a message to standard error and exit with code 1.

`state` writes `state at line N`, where N is the line number in the script, then these 11 lines, then one empty line:

```text
status: White to move
board: rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR
bottom: white
selected: e2
legal: e3 e4
last-move: e2 e4
check: -
moves: e4 e5
card: none
buttons: undo=on flip=on new-game=on
saved: two-players white false e2e4 e7e5
```

| Line | Content |
|---|---|
| `status` | Text exactly as on the screen |
| `board` | Pieces as shown, in the first field of FEN. During promotion, the pawn is still on its old square |
| `bottom` | `white` or `black` |
| `selected` | Selected square, or `-` |
| `legal` | Legal markers in alphabetical order separated by spaces, or `-` |
| `last-move` | From-square and to-square, or `-` |
| `check` | Square of the marked king, or `-` |
| `moves` | All moves in standard notation, or `-` |
| `card` | `none`, `promotion`, or `new-game opponent=computer side=white cancel=on`. The values are the selected options and whether `Cancel` is enabled (`on` or `off`) |
| `buttons` | Whether `Undo`, `Flip` and `New Game` are enabled (`on` or `off`) |
| `saved` | The game file as it is on disk now: `none` if it does not exist, `damaged` if it is damaged (section 6), otherwise `mode`, `humanSide`, `flipped` and the moves, separated by spaces |

## 9. Finished means

1. `bash spec/build.sh` ends with `BUILD OK`.
2. `bash spec/run-tests.sh` ends with `ALL TESTS OK`. It also runs the scripts in `test-data/scripts/`. The picture test does not notice very small differences, so also look at the pictures in `test-output/` yourself.
3. You did not control the screen. A person does the checks in `CHECKLIST.md`.
4. `DECISIONS.md` lists every decision you made that this package does not define. If there are none, it says so.

Final report, at most 10 lines: result of each point, the location of the app, and what you could not check.
