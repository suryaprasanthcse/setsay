# Goldens (C-U2)

`components_golden_test.dart` screenshots each base-component gallery in light
and dark, at text scales 1.0 and 2.0, at 360 × 800 and 412 × 915 dp
(ORRERY_SPEC.md §10.2). Images live in `goldens/<gallery>/<config>.png`.

Goldens are generated and compared **only on the Linux CI runner**. On
Windows and macOS the tests are skipped. Never commit images made elsewhere.

`flutter_test_config.dart` loads Roboto and the Material icon font from the
pinned Flutter SDK, so the images show real text for review.

## CI job `member-goldens`

| Mode | When | What it does |
|---|---|---|
| verify | committed goldens exist | `flutter test --tags golden`; any diff fails and uploads `member-golden-failures-<sha>` |
| bootstrap | no committed goldens yet | generates them, uploads `member-goldens-<sha>`, marks C-U2 `[unmeasured]` (`missing-input`) |
| update | dispatched with `update_goldens=true` | regenerates them and uploads `member-goldens-<sha>` |

## Getting and reviewing a baseline

1. Push the branch and open a pull request (bootstrap runs by itself), or
   dispatch an update:
   `gh workflow run ci --ref <branch> -f update_goldens=true`
2. Find the run: `gh run list --workflow ci --branch <branch> --limit 1`
3. Download the images into place, from the repository root:
   `gh run download <run-id> -n member-goldens-<sha> -D apps/member/test/golden/goldens`
4. Review every image (MASTER_BLUEPRINT.md R14). `git status` lists the new
   and changed ones.
5. Commit them in a pull request labelled `goldens`. The next CI run
   compares against them.
