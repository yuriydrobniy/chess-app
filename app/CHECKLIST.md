# Manual check

For a person, after `bash spec/kit/build.sh` and `bash spec/kit/run-tests.sh` have passed. It takes about 5 minutes. The tests already cover the chess rules and the app's reactions. This check covers what they cannot: real mouse and keyboard events, timing and the look on a real screen.

Your saved game is in `~/Library/Application Support/LocalChess/game.json`. To start without it, rename the file for the check and rename it back afterwards.

1. Open `build/Local Chess.app`. The New Game card is open and `Cancel` is disabled. Click `Start`. (Rules: R-NEW-1 R-LOOK-1)
2. Click e2, then e4. The status shows `Computer is thinking…` for at least half a second, then the computer answers. (Rules: R-COMP-1 R-COMP-2)
3. Drag a piece slowly to an illegal square and release it. It returns to its square. (Rules: R-MOVE-3)
4. Drag a piece to a legal square. While the computer is thinking, drag the window around. The window reacts without a delay. (Rules: R-COMP-1)
5. Press Command-Z. Your move and the computer's move are taken back. (Rules: R-UNDO-2 R-KEY-1)
6. Press Command-F. Black is now at the bottom. (Rules: R-FLIP-1 R-KEY-1)
7. Press Command-Q and open the app again. The same game appears, still flipped. (Rules: R-SAVE-6 R-KEY-1)
8. Press Command-N, choose `Two Players` and press Return. Play `a4`, `b5`, `axb5`, `a6`, `bxa6`, `Bb7`, `axb7`, `h6`, then drag the b7 pawn to a8. Choose the knight. The move list ends with `bxa8=N`. (Rules: R-NEW-2 R-KEY-1 R-MOVE-3 R-MOVE-7 R-PANEL-2)
9. Compare the window with the pictures in `spec/app/design/`. Colours, sizes and positions look the same. (Rules: R-LOOK-2 R-LOOK-3)

If something is different, write down the step and what you saw.
