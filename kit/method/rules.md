# Rule IDs

Every rule in an app's specification has an ID, for example `R-UNDO-2`. Tests, the manual checklist and the change list name rules by their IDs. Thus everybody can see which test checks a rule, which rules have no test, and what changed between two versions.

## 1. Where a rule is defined

- A rule is defined where its ID starts a bullet, a numbered item or a paragraph in a `.md` file of `app/` (not `CHECKLIST.md`): `` - `R-UNDO-2` **Computer:** takes back ... ``.
- The form is `R-<NAME>-<number>`. `<NAME>` is a short name for the part of the spec, in capital letters (for example `UNDO`, `SAVE`, `EVAL`). The number counts from 1 within that name.
- A table belongs to the rule in the paragraph just before it.
- Text that only introduces a list, or a definition, needs no ID.

## 2. IDs never change their meaning

- Do not give an existing ID to a different rule. Do not renumber when you remove a rule; the ID stays unused.
- A new rule gets the next free number for its name.
- A small change in the words of a rule keeps its ID. Name it in `CHANGES.md`.

## 3. Tests name their rules

| Test | Where it names its rules |
|---|---|
| Behaviour script `tests/scripts/*.script` | Line 2: `# Rules: R-A-1 R-B-2` |
| Other tests (text-tool suites, pictures, the build check) | `tests/rules.tsv`: `<test><TAB><IDs>` |
| Manual check | `CHECKLIST.md`: `(Rules: R-A-1)` at the end of the step |
| Rules that no test can check | `tests/rules.tsv`, test name `not-tested` |

A test names a rule only if it fails when the rule is broken. Do not name every rule that a test touches on the way.

## 4. The check

`bash kit/check-rules.sh` (in the repository; in a project, `bash spec/kit/check-rules.sh spec/app`) fails if an ID is defined twice, if a test or step names an unknown ID, if a script has no rules line, or if a rule is named nowhere. Run it after every change to the spec or the tests.

The `not-tested` line is the honest list of gaps. Keep it short. When a rule there gets a test, move the ID to that test.

## 5. Change list

Each version in `CHANGES.md` names the IDs of new, changed and removed rules, for example: "Changed: `R-UNDO-2`. New: `R-UNDO-6`."
