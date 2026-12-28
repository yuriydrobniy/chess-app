# Chess spec package: maintainer notes

This folder is a **specification package**. It is not an app. You are its **maintainer**: you change the spec, the test data and the tools. Another agent, the **builder**, gets a copy of this package as `spec/` in an empty project folder and builds the app from it.

This file is for you only. `kit/install.sh` copies only `BUILDER.md`, `app/`, `kit/`, `VERSION`, `CHANGES.md` and `LICENSE` to the builder.

## Goal

Share **everything needed to build the app** (specs, logic, data, images, tests, tools), but never the app or its source code. Any AI agent on any Mac should build **almost the same app**: same rules, features, texts and computer moves; nearly the same look. The code inside may differ.

The real goal is the **reusable method**. Chess is only the first example. Before each piece of work, ask: does it make the method better, or only chess? Do not polish chess.

## Decisions

- **One repository holds one app.** A new app gets its own repository with the same structure and a copy of `kit/`. There is no separate template repository; make one only when several apps are maintained and kit fixes are copied often.
- **App:** native macOS, Swift + SwiftUI, offline, macOS 14 or newer. Fixed window 1000 × 720, no animations, no sounds.
- **Features:** play the computer (one level) or two players on one Mac; click and drag; undo, flip, new game, move list, promotion, autosave. Nothing else.
- **Computer opponent:** fixed, deterministic algorithm in `app/engine-rules.md`. The same position gives the same move on every Mac.
- **Structure:** required, and checked by the build (`kit/method/architecture.md`).
- **App libraries:** only those in `app/app.json` `libraries`, with exact versions. The list is empty for chess. A builder must not add one (`kit/method/libraries.md`).
- **Tools:** maintainer tools in `tools/` may use any language and libraries. Scripts that the builder runs use only tools that macOS includes. The spec is language-neutral.
- **Agents write all app code.** The tests and scripts are part of the package.
- **Agents must never control the screen, mouse or keyboard.** Script mode (`--script`) tests behaviour; the owner does `app/CHECKLIST.md` by hand.
- **Updates are one command:** `bash <repository>/kit/install.sh <project-folder>`. It uses the git tags `v<version>` to write the exact diff.
- **License:** PolyForm Noncommercial 1.0.0 for the repository and for apps built from it. Commercial licenses are separate. Keep the `Required Notice:` line and the official text in `LICENSE` unchanged. Accept an outside contribution only if the contributor agrees to any license, also a commercial one.
- Write plain, simple English in all shared files.
- Do not push. The owner pushes commits and tags.

## Current state

Version 0.6 is released and published. All tests pass, and the owner's manual check is OK.

The builds are in folders next to this repository. They are not published.

| Folder | What it is |
|---|---|
| `../chess-app-reference` | Reference build, package 0.6, updated in place for each release. No git. `app/design/` comes from it |
| `../chess-app-v2` | Empty-folder build from 0.5.3 (Claude Sonnet 5.5): passed |
| `../chess-app-v3` | Empty-folder build from 0.6 (Claude Sonnet 5.5): passed |

All builds use the same saved-game file, `~/Library/Application Support/LocalChess/game.json`. The owner renames it before a manual check.

**Known differences, not fixed by the owner's choice:**
- **Scrim:** the reference build, and so `app/design/03` and `04`, is a little lighter than the design value. The two empty-folder builds agree with each other. SwiftUI mixes `Rectangle().fill(color.opacity(x))` differently from `color.opacity(x)` as a layer. The largest cell difference is 20; the picture tolerance of 24 hides it. In the other pictures it is 8, so a tolerance of 12 would work there.
- **Title bar:** the spec does not say that it is dark. The reference build and v3 make it dark, v2 makes it light. Add one sentence when the spec is changed anyway.

**Next:**
1. An empty-folder build by an agent from another company.
2. A second app (for example weather) in its own repository, started from a copy of `kit/`. This is the real test that the kit is general.

## How to change the package

`kit/method/maintaining.md` has the general order, the release steps and the lessons. Read it first. For chess:

1. Change the rule in `app/SPEC.md` or `app/engine-rules.md`, or the value in `app/texts.json`, `app/engine.json` or `app/design-values.json`.
2. Change the reference model in `tools/ref/` the same way. A change only to a value in `texts.json` or `engine.json` needs no model change, because the models read these files.
3. Add or change tests: inputs in `app/tests/chess-tool/*.in`, scripts in `app/tests/scripts/`.
4. Run `node tools/regenerate.mjs`. Read every changed expected file against the exact words of the spec.
5. For chess results, also run `bash tools/crosscheck/run.sh` (second, independent implementation; `best` takes minutes).
6. Give a new rule the next free ID, and name it in a test or in the `not-tested` line of `app/tests/rules.tsv`. Run `bash kit/check-rules.sh`.
7. Raise `VERSION` and add an entry to `CHANGES.md` that names the changed rule IDs.

Check that a test really catches its bug: break the reference model on purpose (see `tools/README.md`) and confirm that `kit/run-tests.sh` fails.

## Limits of the checks

- The picture test (8 × 8 pixel cells, tolerance 24, at most 12 different cells) misses very small differences, such as one wrong letter. The scripts cover text.
- The library check does not see packages that a library itself needs.
- 17 rules have no test. They are in the `not-tested` line.
