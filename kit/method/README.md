# The method

General rules for every app repository of this kind. They are the same in every app; only `app/` changes.

| File | For whom | What it says |
|---|---|---|
| `architecture.md` | builder and maintainer | The five parts of every app, the update function, data files |
| `libraries.md` | builder and maintainer | Allowed libraries with exact versions |
| `rules.md` | maintainer | Rule IDs, and how tests name them |
| `maintaining.md` | maintainer | How to change a rule, how to release, and the lessons so far |

A new app repository starts with a copy of `kit/`, an empty `app/`, and its own `BUILDER.md`, `VERSION`, `CHANGES.md` and `LICENSE`.
