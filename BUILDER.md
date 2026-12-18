# Builder guide

**You are the coding agent. Build the complete app from this package. You write all the app's source code.**

Read this file first. Then read `spec/app/SPEC.md`. It describes the app and names the other app files.

## 1. The project folder

The package is in a folder named `spec` inside the project folder. Your work goes in the project folder itself:

```text
project/
  spec/                the package, read-only for you
    BUILDER.md         this file
    VERSION            the package version
    CHANGES.md         what changed in each version
    changes/           after an update: the exact changes since your last version
    app/               what to build: SPEC.md and the files it names
    kit/               how to build and check: build.sh, run-tests.sh,
                       method/ (general rules for every app)
    LICENSE
  DECISIONS.md         you write this
  ...                  your code, as spec/app/SPEC.md says
  build/               made by spec/kit/build.sh
  test-output/         made by spec/kit/run-tests.sh
```

| Command | What it does |
|---|---|
| `bash spec/kit/build.sh` | Builds the app into `build/`. Ends with `BUILD OK` |
| `bash spec/kit/run-tests.sh` | Checks the built app. Ends with `ALL TESTS OK` |
| `bash spec/kit/make-pictures.sh` | For the person who manages the package, not for you |

## 2. Rules

1. Do not change anything in `spec/`.
2. Do not add features, texts or settings that are not in the specification.
3. Use no library that `spec/app/app.json` does not list under `libraries`. Use the exact version from that list. `spec/kit/build.sh` checks it.
4. Do not ask about things the package already decides. If something is missing, choose the simplest solution and write it in `DECISIONS.md`. Name the rule ID it belongs to, if there is one.
5. The first line of `DECISIONS.md` is `Spec version: X`, the content of `spec/VERSION` you built for.
6. If something in the package is wrong or impossible, stop and report it. Do not work around it.
7. Give the app the structure in `spec/kit/method/architecture.md`. `spec/app/SPEC.md` names the targets. `spec/kit/build.sh` checks a part of it.
8. Do not control the screen, the mouse or the keyboard, and do not use computer use or Accessibility to operate apps. The tests in `spec/kit/run-tests.sh` replace this. A person does the final manual check.
9. You are finished only when every point in section 4 is true.

## 3. Updates

When the package is updated, the person gives you a prompt that names the old and the new version. Read `spec/CHANGES.md` for every version after the old one. It names the IDs of the changed rules, for example `R-UNDO-2`; find each ID in `spec/app/`. If `spec/changes/` has a `.diff` file, it shows every changed line. Change the existing code; do not start again from nothing.

## 4. Finished means

1. `bash spec/kit/build.sh` ends with `BUILD OK`.
2. `bash spec/kit/run-tests.sh` ends with `ALL TESTS OK`.
3. You did not control the screen. A person does the checks in `spec/app/CHECKLIST.md`.
4. `DECISIONS.md` lists every decision you made that the package does not define. If there are none, it says so.
5. Every extra point in the "Finished means" section of `spec/app/SPEC.md` is true.

Final report, at most 10 lines: the result of each point, the location of the app, and what you could not check.
