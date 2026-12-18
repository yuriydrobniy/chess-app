# Computer opponent: exact rules

Used together with `SPEC.md`. The numbers are in `engine.json`; this file names them by their keys, for example `knight.base`. The worked examples in section 6 use the numbers in `engine.json` today.

Do not copy the numbers into the code. `ChessCore` gets them as a value, which the app and `chess-tool` read from `engine.json` (`SPEC.md` section 8).

The computer has one level. It uses no randomness, no clock and no opening book. **The same game must give the same computer move on every Mac.**

This file defines the *result*. You may make the search faster in any way that never changes the chosen move or its score.

## 1. General rules

- `R-EGEN-1` Use whole numbers (integers) only.
- `R-EGEN-2` `f` is the file: a = 0, b = 1, ... h = 7.
- `R-EGEN-3` `r` is the rank **seen from the piece's own side**, from 0 to 7. For White, rank 1 is `r = 0`. For Black, rank 8 is `r = 0`.
- `R-EGEN-4` `c = min(f, 7 - f) + min(r, 7 - r)`. It is 0 in a corner and 6 in the centre.
- `R-EGEN-5` Moves are written as from-square, to-square and, for promotion, a letter: `e2e4`, `a7a8q`. Castling is the king's move: `e1g1`.

## 2. Evaluation: how good is a position?

`R-EVAL-1` Add the points of all White pieces and subtract the points of all Black pieces. Nothing else counts.

| Piece | Points |
|---|---|
| Pawn | `pawn.base` + `pawn.rankBonus[r]` + (`pawn.centreBonus` if f is 3 or 4 **and** r is 3 or 4) |
| Knight | `knight.base` + `knight.centreFactor` × c |
| Bishop | `bishop.base` + `bishop.centreFactor` × c |
| Rook | `rook.base`, + `rook.seventhRankBonus` if r = 6, + `rook.centreFileBonus` if f is 3 or 4 |
| Queen | `queen.base` + `queen.centreFactor` × c |
| King | see below |

`R-EVAL-2` `[r]` and `[f]` are the item with that number in a list, counted from 0.

**King**

- `R-EVAL-3` If the **opponent** has at least one queen:
  - r = 0: `king.withQueen.backRankByFile[f]`
  - r ≥ 1: −`king.withQueen.advancePenalty` × r
- `R-EVAL-4` If the opponent has no queen: `king.withoutQueen.centreFactor` × c

`R-EVAL-5` `evaluation` is always from White's side. `evaluationForSideToMove` is the same number if White is to move, and its negative if Black is to move.

## 3. Search: value of a position

`R-SEARCH-1` `value(position, depth, ply)` is the score for the side to move. `ply` is the number of half-moves from the position where the computer must choose.

Do these steps in this order:

1. `R-SEARCH-2` No legal moves and the king is in check: return `-(mateScore - ply)`.
2. `R-SEARCH-3` No legal moves and the king is not in check: return `0`.
3. `R-SEARCH-4` The position is a draw by insufficient material, repetition or the 50-move rule, as defined in `SPEC.md` section 4: return `0`.
4. `R-SEARCH-5` If `depth > 0`: return the largest `-value(next, depth - 1, ply + 1)` over **all** legal moves.
5. `R-SEARCH-6` If `depth = 0`: start with `evaluationForSideToMove`. Then look only at legal moves that are a capture, an en passant capture or a promotion (all four promotion pieces). Return the largest of the starting number and every `-value(next, 0, ply + 1)`.

Notes:

- `R-SEARCH-7` Step 5 has no depth limit. It always ends, because captures and promotions run out.
- `R-SEARCH-8` Step 5 works the same way when the king is in check.
- `R-SEARCH-9` For repetition, count the real game positions **and** the positions on the current search path.

## 4. Choosing the move

1. `R-CHOOSE-1` For every legal move, calculate `score = -value(next, searchDepth - 1, 1)`. This looks `searchDepth` half-moves ahead (3 today), plus captures and promotions.
2. `R-CHOOSE-2` Choose the move with the highest score.
3. `R-CHOOSE-3` If several moves have the same highest score, choose the one whose text comes first in alphabetical order. Example: `b1c3` comes before `g1f3`.

## 5. Speed

`R-SPEED-1` A plain search is too slow. Use alpha-beta pruning and try captures first.

`R-SPEED-2` **Common mistake:** with alpha-beta, a move that only *looks* equal to the best move may really be worse. There are two safe ways to handle equal scores:

- `R-SPEED-3` Search the moves of the current position in alphabetical order and replace the best move only when the new score is **strictly higher**; or
- `R-SPEED-4` use any order, but search each move with a window that starts one point below the best score.

`R-SPEED-5` The order of moves deeper in the search does not matter.

`R-SPEED-6` Do not use a transposition table, null-move pruning, late-move reductions or a time limit. They can change the result.

`R-SPEED-7` Build in release mode. Target: at most 2 seconds for a move on an Apple Silicon Mac.

## 6. Worked examples

Use these to check your work. `start` means `rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1`.

### Evaluation (from White's side)

| Position | Evaluation |
|---|---|
| `start` | 0 |
| `rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1` | 25 |
| `rnbqkbnr/pppp1ppp/8/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R b KQkq - 1 2` | 24 |
| `r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1` | 54 |
| `4k3/8/8/3pP3/8/8/8/4K3 w - d6 0 2` | 10 |
| `8/P6k/8/8/8/8/8/K7 w - - 0 1` | 160 |

### Chosen move and score (score for the side to move)

| What it checks | Position | Moves played first | Move | Score |
|---|---|---|---|---|
| First move | `start` | none | `b1c3` | 24 |
| Reply to 1.e4 | `start` | `e2e4` | `d7d5` | 0 |
| Reply to 1.d4 | `start` | `d2d4` | `d7d5` | 0 |
| Normal opening | `start` | `e2e4 e7e5 g1f3 b8c6 f1c4 g8f6` | `b1c3` | 10 |
| Mate in 1 | `6k1/5ppp/8/8/8/8/5PPP/3R2K1 w - - 0 1` | none | `d1d8` | 99999 |
| Mate in 2 | `7k/8/8/8/8/8/R7/1R4K1 w - - 0 1` | none | `a2a7` | 99997 |
| Mate in 1 as Black | `start` | `f2f3 e7e5 g2g4` | `d8h4` | 99999 |
| Promotion | `8/P6k/8/8/8/8/8/K7 w - - 0 1` | none | `a7a8q` | 945 |
| King helps the pawn | `8/5P1k/8/6K1/8/8/8/8 w - - 0 1` | none | `g5f6` | 924 |
| En passant is possible but not best | `4k3/8/8/3pP3/8/8/8/4K3 w - d6 0 2` | none | `e1d2` | 20 |
| 50-move rule: a pawn move avoids the draw | `7k/8/8/8/8/P7/R7/K7 w - - 99 80` | none | `a3a4` | 605 |
| Takes a free queen | `rnb1kbnr/pppp1ppp/8/4p1q1/4P3/3P4/PPP2PPP/RNBQKBNR w KQkq - 1 3` | none | `c1g5` | 946 |
| Repetition (1) | `7N/R7/6P1/p3P3/4P3/1k6/6P1/3K4 b - - 0 39` | `b3c3 a7g7 c3b3 g7a7 b3c3 a7g7 c3b3` | `g7c7` | 1235 |
| Repetition (2) | `7N/1k6/8/p3P3/4P3/8/Q5P1/3K4 b - - 0 43` | `b7c7 a2g8 c7b7 g8a2 b7c7 a2g8 c7b7` | `g8d5` | 1556 |

In the two repetition examples, the game history changes the answer. Without history, the computer would choose `g7a7` in (1) and `g8a2` in (2), and the game would end in a draw by repetition.
