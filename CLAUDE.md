# Chess spec package: maintainer notes

This folder is a **specification package**. It is not an app. You are its **maintainer**: you change the spec, the test data and the tools. Another agent, the **builder**, gets a copy of this package as `spec/` in an empty project folder and builds the app from it.

This file is for you only. `kit/install.sh` copies only `BUILDER.md`, `app/`, `kit/`, `VERSION`, `CHANGES.md` and `LICENSE` to the builder. The maintainer tools in `tools/` are in the public repository, but the builder does not get them.

## Goal

The owner (Yuel, a React Native and frontend developer) wants to share **everything needed to build the app** (specs, logic, data, images, tests, tools), but never the app or its source code. The repository is on GitHub (`yuriydrobniy/chess-app`; GitHub, not GitLab, decided 2026-12-18). Anyone downloads it and gives it to an AI agent. Any AI agent on any Mac should build **almost the same app**: same rules, features, texts and computer moves; nearly the same look. The code inside may differ.

The structure must be a **reusable project architecture**, not a package for many apps. One repository holds one app. For a new app (for example weather), the owner makes a new repository with the same structure and only that app's files. The structure includes normal maintenance: versions, updates, change lists, tests.

## Decisions made with the owner

- Native macOS app: Swift + SwiftUI, works offline, macOS 14 or newer.
- **The app may use external libraries** only if the spec names each library and its exact version. A builder must not add a library on its own (decided 2026-12-14). From 0.6, the list is `app.json` `libraries`; it is empty for chess.
- Features: play the computer (one level) or two players on one Mac; click and drag; undo, flip, new game, move list, promotion, autosave. Nothing else.
- Computer opponent: fixed, deterministic algorithm in `engine-rules.md`. The same position gives the same move on every Mac.
- Fixed window 1000 × 720, no animations, no sounds. The owner accepted these choices.
- Ready-made tests and scripts are part of the package. Agents write all app code.
- **Agents must never control the screen, mouse or keyboard.** Script mode (`--script`) tests behaviour; the owner does `CHECKLIST.md` by hand. The owner prefers safe, limited access in general.
- Updates must be one command: `bash <repository>/kit/install.sh <project-folder>`. `VERSION` and `CHANGES.md` tell the builder what changed. The builder writes `Spec version: X` as the first line of `DECISIONS.md`.
- The architecture must be **reusable for other projects**: one repository per app, same structure in each (decided 2026-12-14).
- **No separate template repository (app-kit).** The shared parts live in `kit/` inside each app repository. A new app starts with a copy of `kit/`. Make app-kit only when several apps are maintained and kit fixes are copied often (decided 2026-12-14).
- **Tools may use libraries and any language.** Each tool states its own needs in its standard file (`package.json`, `requirements.txt`, ...). The spec stays language-neutral; nothing in it requires JS. The builder needs these tools only to change the spec, not to build the app. Scripts the builder runs (install, build, tests) use only tools that macOS includes.
- **License: PolyForm Noncommercial 1.0.0** for the whole repository, also for apps built from it (decided 2026-12-14). The repository is public. The owner plans a store later and will sell commercial licenses (dual licensing). `LICENSE` starts with the `Required Notice:` line; keep that line and the official text unchanged. `kit/install.sh` copies `LICENSE` into the builder's `spec/`. Accept outside contributions only if the contributor agrees to any license, also a commercial one. A change to a less strict license is possible later; a stricter one is not possible for copies already given.
- Write plain, simple English in all shared files.

## Current state (package version 0.6, published on GitHub 2026-12-28)

| Part | State |
|---|---|
| `app/SPEC.md`, `app/engine-rules.md`, `app/design-values.json` | Ready. All 25 decisions of the first build (0.3) and the 11 of the 0.5 update (0.5.3) are rules now |
| `app/assets/pieces/` | Ready, original images |
| `app/tests/` | 232 chess-tool tests and 13 behaviour scripts, all checked with the reference model |
| `app/design/` | Ready. 9 pictures from the reference build, approved by the owner on 2026-12-16 |
| All scripts and `kit/platform/macos-swift/compare-images.swift` | Work on a real Mac (2026-12-16). The picture test finds real differences (more than 2000 cells between two different pictures) |

**Reference build:** `/Users/ded/Work/1sandbox/chess-app-reference`. No git, by the owner's choice. Backup of the 0.2 state: `/Users/ded/Work/1sandbox/chess-app-reference-0.2-backup.tar.gz`. A builder session updated it from 0.2 to 0.5 on 2026-12-14. The owner did `CHECKLIST.md` on 2026-12-16 with the 0.5 code: all OK. It has package 0.6 now (updated 2026-12-18); the owner did `CHECKLIST.md` again with the 0.6 code: all OK (reported 2026-12-28). The builder added the `pointer-*` script commands on 2026-12-16; all tests pass, pictures included, and `DECISIONS.md` lists no decisions. The old 0.2 package files are in `old-package-files-20261214-141203/` there; the owner can delete them.

**Empty-folder build (2026-12-18), the first real test of the goal: passed.** `/Users/ded/Work/1sandbox/chess-app-v2`, built from package 0.5.3 by a new Claude Code session on Sonnet 5.5, with only the printed prompt. `spec/` unchanged, all tests pass (pictures included), same computer moves, 2848 lines of Swift (reference: 2549). It wrote 30 decisions; only one is visible to a user (title bar, below). Two differences to the reference build, **not fixed, by the owner's choice** (chess polish does not serve the main goal):
- **Scrim:** the new build gives the exact design value (black 0.6 over `#EBD9B8` = 94, 87, 74); the reference build and so `design/03` and `design/04` are lighter (111, 103, 86). SwiftUI mixes `Rectangle().fill(color.opacity(x))` differently from `color.opacity(x)` as a layer. Largest cell difference 19; the tolerance 24 hides it. Without the scrim pictures, the largest cell difference between the two builds is 7.9, so a tolerance of 12 would work.
- **Title bar:** the reference build forces dark appearance, the new build forces light (`NSAppearance(named: .aqua)`). The spec says only "looks the same in light and dark mode". Add one sentence ("dark title bar") when the spec is changed anyway.

The owner's saved game from 2026-12-09 is at `~/Library/Application Support/LocalChess/game.json.before-check`. The owner kept the new game from the manual check (2026-12-16). Before the next manual check, rename the current `game.json` the same way. Both builds use the same saved-game file.

## Progress of 0.6

Done (2026-12-18):
- Git tags `v0.5`, `v0.5.1`, `v0.5.2`, `v0.5.3` on the last commit of each version. Pushed on 2026-12-28.
- Plan item 5 (layout) and item 6 (`kit/install.sh`). `install.sh` writes `spec/changes/<old>-to-<new>.diff` when git and the tag `v<old>` exist. Projects from before 0.5 are refused.
- The kit is general: all app values (name, platform, executable, bundle id, resources, text tools, data file name) are in `app/app.json`. The kit reads them with `plutil`. Text-tool tests are every `app/tests/<tool>/*.in`.
- The general builder rules and "Finished means" moved from `SPEC.md` to `BUILDER.md`. `SPEC.md` keeps its section numbers, so references stay correct.
- Checked: a copy of the reference build code with the new `spec/` passes all tests, pictures included. A broken expected file still fails.
- Item 1 (structure), **required and checked** (owner's choice, 2026-12-18, although the lesson says "leave the inside free"): `kit/method/architecture.md` gives the general rules. `SPEC.md` section 8, Structure, maps them to chess: new library target `ChessAppCore` with one update function. `app.json` has `structure.core` and `structure.appCore`. The macOS `build.sh` checks their imports and a list of forbidden words (files, clock, threads, random numbers, environment), and skips comments. Tested with fake code. Both real builds now fail with "ChessAppCore is missing"; they need the refactor when the reference build is updated. **Structure test (2026-12-18), passed:** I refactored a copy of the reference build to the new structure, as a builder would (+141 lines). All tests pass, pictures with 0 different cells. A drag threshold broken in `ChessAppCore` makes script 02 fail, so the scripts reach AppCore. Two findings, both fixed in the spec: AppCore needs `import CoreGraphics` for `CGRect.contains`, `minX`, `offsetBy` (Foundation gives only the type names), so the check allows it in AppCore; snapshot mode needs AppCore functions that set the state directly (`selected:` on an empty square). The refactored code is in `/Users/ded/Work/1sandbox/chess-app-reference-0.6-structure.tar.gz` (`Package.swift`, `Sources/`). Use it for the reference build update at the release. Not done: the real window was not started; the owner checks it with `CHECKLIST.md`.

- Item 8 (libraries): the only list is `app.json` `libraries` (url, exact version, modules, `pure`, license, why); `SPEC.md` section 8 points to it, and it is empty for chess. The macOS `build.sh` checks every `.package(...)` call against it (exact version required, no path packages, no binary targets). Modules of `pure` libraries may be imported in Core and AppCore. `kit/method/libraries.md` says how to add one, with the license rule (MIT, BSD, Apache-2.0; no GPL family, because of the commercial licenses). Tested with 8 fake cases; the check does not see packages that a library itself needs.

- Item 3 (data files): `app/texts.json` (only the texts the spec already defined; no new accessibility labels, because of the lesson on chess polish) and `app/engine.json` (formulas stay in `engine-rules.md`, numbers by key). The app reads them at run time, like `design-values.json`; the kit also copies all resources to `build/Resources/` for the text tools. `SPEC.md` names texts by key, with the text of today next to it. The reference model and the cross-check read the same files. Checked: `regenerate --check` and the full cross-check (`best` included) give 0 differences; one changed number and one changed text make 15 expected files differ. The refactored copy reads both files and passes all tests; the archive is updated.

- Item 2 (rule IDs): 124 IDs in `SPEC.md` and `engine-rules.md`, added with a one-time script (bullet, numbered item or paragraph; tables belong to the paragraph before). Scripts name their rules in line 2; other tests in `app/tests/rules.tsv`; checklist steps in `(Rules: ...)`. `kit/check-rules.sh` (bash/awk) checks it: 124 rules, 17 in the honest `not-tested` line (hover, focus, pressed look, menus, accessibility, temporary file, speed, script argument errors, ...). `kit/method/rules.md` has the rules for IDs. Expected files changed only in `state at line N`.

- `kit/method/`: `README.md` (index), `maintaining.md` (change order, release steps, all method lessons in general words). The lessons in this file stay as the chess history.
- The builder now reads about 7173 words (`SPEC.md`, `engine-rules.md`, `BUILDER.md`, `architecture.md`, `libraries.md`) instead of 4988 in 0.5.3. Watch in the empty-folder build whether the longer text causes mistakes.

- **Release 0.6 (2026-12-18):** commit tagged `v0.6`, local only. The reference build is updated in place with the tested refactor (`chess-app-reference-0.6-structure.tar.gz`); all tests pass, pictures with 0 different cells. Backup of its 0.5.3 state: `/Users/ded/Work/1sandbox/chess-app-reference-0.5.3-backup.tar.gz`. Not done yet: the owner's `CHECKLIST.md` check of the real window (the code changed inside), the empty-folder build, and the push of the commits and tags.

- **Empty-folder build of 0.6 (2026-12-21): passed.** `/Users/ded/Work/1sandbox/chess-app-v3`, a new Claude Code session on Sonnet 5.5, with only the printed prompt (same company and model as the 0.5.3 test, so not yet the planned agent from another company). I checked it myself, not only its report: `spec/` unchanged, clean build OK, all tests pass, `check-rules.sh` OK, 2800 lines of Swift in the required targets `ChessCore`, `ChessAppCore`, `LocalChess`, `chess-tool`, no libraries. Largest cell difference to the reference pictures: 8 (6 to 8 without the scrim), 20 in the two scrim pictures (the known scrim difference; v3 gives the same colour as v2). 15 decisions; none goes against the spec, and none is visible to a user except the dark title bar, which matches the reference build. The longer spec (7173 words) caused no mistakes that the tests or I found.

- **Published (2026-12-28):** the owner pushed `main` and the tags `v0.5` to `v0.6`. Checked: the tags on GitHub are the same as the local ones, and `install.sh` from a fresh GitHub clone updates a 0.5.3 project and writes the diff. An agent's shell has no GitHub sign-in; the owner pushes.

- **Manual check of 0.6:** the owner did `CHECKLIST.md` on the reference build: all OK (reported 2026-12-28). Release 0.6 is complete.

Still to do, if possible: an empty-folder build by an agent from another company.

## Next steps

1. Version 0.6, restructure, as described below. The owner agreed to the plan on 2026-12-14. Put the lessons marked **(method)** below into `kit/method/`, so every new app gets them.
2. After 0.6, build again from an empty folder, if possible with an agent from another company. This is the next real test.

## Planned for 0.6

1. **Fixed internal structure in the spec**, general for any app: `Core` (domain logic, no UI), `AppCore` (all app state; one function *state + event → new state + effects*), `Effects` and adapters (storage, computer opponent; for other apps network, clock, location), `UI` (draws state, turns input into events, no logic), `Tools` (`chess-tool`, `--snapshot`, `--script`).
2. **Rule IDs** such as `R-UNDO-2`. Every test script lists the rules it checks. `CHANGES.md` lists changed IDs.
3. **More data files:** `texts.json` (all visible texts) and `engine.json` (piece values, bonuses, depth).
4. **git** with a tag per version, stored on GitHub. The install script gives the builder the exact diff since its version (read from the first line of `DECISIONS.md`), for example `spec/changes/0.5-to-0.6.diff`.
5. **Repository layout:** `app/` holds what to build (chess only). `kit/` holds how to build (the same in every app repository). `tools/` holds the maintainer tools, now shared.

   ```
   chess-app/
     README.md           for people: what this is, one command to start
     BUILDER.md          for the AI builder: start prompt and rules
     VERSION, CHANGES.md
     app/                SPEC.md (rule IDs), texts.json, design-values.json,
                         engine.json, engine-rules.md, assets/pieces/, design/, tests/
     kit/                KIT_VERSION, method/ (architecture, update rules),
                         platform/macos-swift/ (build, tests, pictures), install.sh
     tools/              reference model, cross-check, generators, previews;
                         each with its own README and dependency file
   ```

6. **Builder flow:** clone the repository (or download a GitHub release ZIP), run `bash chess-app/kit/install.sh <project-folder>`, give the printed prompt to the AI. Update: `git pull`, then the same command. `install.sh` replaces `update-project.sh`. It copies `app/` and `kit/` into `<project>/spec/`; `tools/` stays in the repository.
7. **Two kinds of builds:** the reference build is updated in place; each release is also built from an empty folder.

Dropped from the earlier plan: the weather app skeleton inside this repository, and a separate app-kit repository. The weather app will be its own repository later, started from a copy of `kit/`. That is the real test that the kit is general.

8. **Allowed libraries:** `SPEC.md` gets a rule section that lists the allowed app libraries with exact versions (empty for chess now), and says that a builder must not add others. `kit/method/` explains how to add a library to an app spec.

## How to change the package

Follow this order for every behaviour or rule change:

1. Change the rule in `app/SPEC.md` (or `app/engine-rules.md`), or the value in `app/texts.json`, `app/engine.json` or `app/design-values.json`.
2. Change the reference model in `tools/ref/` the same way. A change only to a value in `texts.json` or `engine.json` needs no model change, because the models read these files.
3. Add or change tests: inputs in `app/tests/chess-tool/*.in`, scripts in `app/tests/scripts/`.
4. `node tools/regenerate.mjs`, then read every changed expected file and make sure the change is what the rule says.
5. For chess results, also run `bash tools/crosscheck/run.sh` (second, independent implementation; `best` takes minutes).
6. Give a new rule the next free ID, and name it in a test (or in `not-tested`). Run `bash kit/check-rules.sh`.
7. Raise `VERSION` and add an entry to `CHANGES.md` that names the changed rule IDs.

Check a test really catches its bug: break the reference model on purpose (see `tools/README.md`) and confirm `kit/run-tests.sh` fails.

## Lessons so far

- Two independent engine implementations caught real mistakes, including two wrong repetition examples. Keep cross-checking.
- **Focus on the main goal (method).** The goal is a reusable method to build apps from a spec, not a perfect chess app. Chess is the first example. Before each piece of work, ask: does it make the method better, or only chess? The owner stopped chess polish twice (2026-12-16, 2026-12-18).
- **Not every builder decision needs a rule (method).** Add a rule only if two builds differ in something a user can see or feel, or if the tests cannot pass without it. Leave free what only the test tools or the inside of the code see. Every rule makes the spec longer and harder to follow. (Replaces the older lesson "every decision is a gap, turn it into a rule"; that led to 0.5.3, which was more than the goal needed.)
- **A second build from an empty folder finds what one build never finds (method).** The reference build had a wrong scrim, and the owner approved its pictures by eye. Only a second, independent build showed it. Do one for every release, with a different model or agent.
- **Approved reference pictures can be wrong (method).** Check them also against the design values with numbers (for example a few pixel colours), not only by eye.
- **Measure before you trust a tolerance (method).** Compare two good builds to find the normal difference (here 7.9 per cell), then set the tolerance just above it (here 12, not 24).
- The picture test (8 × 8 pixel cells, tolerance 24, at most 12 different cells) misses very small differences such as one wrong letter. The scripts cover text.
- Scripts use only tools that macOS includes. `kit/install.sh` uses `tar`, not `rsync`. Read JSON with `plutil -extract KEY raw -o - FILE`; it ends each value with a newline. For a time limit use `perl -e 'alarm shift; exec @ARGV' N cmd` (exit code 142), because macOS has no `timeout`.
- A test checked only against the reference model cannot find a format mistake in the model. The first real build found that the model left out the empty line after the last `state` (fixed in 0.5.1). Read expected files against the exact words of `SPEC.md`, not only against the model.
- A builder that stops and reports a conflict inside `spec/` is right. Check the report against the package before you blame the build.
