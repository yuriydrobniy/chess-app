# Libraries in an app

An app may use an external library only if the app's package allows it, with its exact version. The builder never adds a library on its own. Thus every build uses the same code from outside, and the build gives the same result next year.

This rule is for the app only. The maintainer tools in `tools/` may use any library and any language; each tool states its needs in its own dependency file.

## 1. Where the list is

The list is in `app/app.json` under `libraries`. It is the only list: `SPEC.md` points to it and does not repeat it. An empty list means: no library.

```json
"libraries": [
  {
    "url": "https://github.com/apple/swift-collections.git",
    "version": "1.1.4",
    "modules": ["Collections"],
    "pure": true,
    "license": "Apache-2.0",
    "why": "Ordered dictionary for the move list"
  }
]
```

| Field | Meaning |
|---|---|
| `url` | The package's git URL, exactly as the builder writes it |
| `version` | The exact version. Never a range |
| `modules` | The modules that the app may import from it |
| `pure` | `true` if the modules have no user interface, files, clock or threads. Only then may Core and AppCore import them (`architecture.md`) |
| `license` | The library's license, for the maintainer's check |
| `why` | One line: what the app needs it for |

## 2. What the kit checks

For the macOS Swift platform, `spec/kit/build.sh` stops with `BUILD FAILED` before it compiles, if:

- `Package.swift` has a binary target;
- a `.package(...)` call has no URL, or no `exact:` version;
- a URL and version pair is not in the list.

The builder must write each package as `.package(url: "<url>", exact: "<version>")`. The structure check adds the modules of `pure` libraries to the imports that Core and AppCore may use.

The check does not see the packages that a library itself needs. Choose libraries with few or no dependencies of their own.

## 3. How to add a library to an app

1. Ask: is a library really necessary? Every library is code that nobody in the project wrote or reviewed. Prefer the platform's own frameworks.
2. Check the license. The package and the apps built from it are under PolyForm Noncommercial 1.0.0, and the owner sells commercial licenses. The library's license must allow both, for example MIT, BSD or Apache-2.0. Do not use GPL, LGPL or AGPL libraries.
3. Choose one exact version, normally the newest release. Write the entry in `app/app.json`.
4. Write the rules that use the library in `SPEC.md`, as for any other rule.
5. Build the reference app with the library, and run all tests.
6. In `CHANGES.md`, name the library, its version and what the builder must change.

To change a version later, change only `version`, test again, and name the change in `CHANGES.md`.
