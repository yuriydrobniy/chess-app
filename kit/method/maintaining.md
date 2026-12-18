# Maintaining an app package

For the maintainer of an app repository. The builder does not need this file.

## 1. The goal

The package lets any AI agent on any Mac build almost the same app from an empty folder: the same rules, features, texts and behaviour, and nearly the same look. The code inside may differ. Before each piece of work, ask: does it make builds more alike, or does it only polish this one app? Do the first.

## 2. Change a rule

1. Change the rule in `app/SPEC.md` (or another rule file), or the value in a data file (`texts.json`, `design-values.json`, ...). Keep its ID, or give a new rule the next free ID (`rules.md`).
2. Change the reference model in `tools/` the same way. A change only to a value in a data file needs no model change, if the model reads that file.
3. Add or change tests. Each test names the rules it checks.
4. Make the expected files again with the model. Read every changed expected file against the exact words of the spec, not only against the model.
5. Run the second, independent implementation, if the app has one.
6. Run `bash kit/check-rules.sh`.
7. Raise `VERSION`. In `CHANGES.md`, write what the builder must change, with the rule IDs.

Check that a new test catches its bug: break the model on purpose and confirm that the test fails.

## 3. Release

1. All checks pass. Commit.
2. Tag the commit `v<version>`. `kit/install.sh` uses the tags to give builders the exact diff.
3. Update the reference build in place with the printed prompt. All tests pass.
4. Build again from an empty folder, with a different agent or model, with only the printed prompt. Compare: tests, computer or app results, pictures, and the decisions in `DECISIONS.md`.
5. Only then publish the tag.

## 4. Lessons

These come from the first app (chess). Each one cost real work to learn.

- **Not every builder decision needs a rule.** Add a rule only if two builds differ in something a user can see or feel, or if the tests cannot pass without it. Leave free what only the inside of the code sees. Every rule makes the spec longer and harder to follow.
- **A second build from an empty folder finds what one build never finds.** The reference build had a wrong colour that the owner approved by eye. Only a second, independent build showed it. Do one for every release, with a different model or agent.
- **Approved reference pictures can be wrong.** Check them also against the design values with numbers (for example a few pixel colours), not only by eye.
- **Measure before you trust a tolerance.** Compare two good builds to find the normal difference, then set the tolerance just above it.
- **Two independent implementations find real mistakes**, also mistakes in the worked examples of the spec. Keep a second one for the hard logic.
- **A model cannot find its own format mistakes.** A test that is checked only against the reference model accepts the model's mistakes. Read expected files against the words of the spec.
- **Test a new contract as a builder before the release.** Change a copy of the reference build to the new rules yourself. It finds gaps early (for example a module that the structure check must allow).
- **A builder that stops and reports a conflict in the package is right.** Check the report against the package before you blame the build.
- **Agents must not control the screen.** Test behaviour through a script mode that uses the same code as the app; a person does a short manual check.
- **Scripts for the builder use only tools that the platform includes.** On macOS: no `timeout` (use `perl -e 'alarm shift; exec @ARGV' N cmd`, exit code 142), no `rsync` (use `tar`), JSON with `plutil -extract KEY raw -o - FILE`.
