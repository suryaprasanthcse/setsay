# design_tokens

`tokens.json` is the single source of SPOTTER's design values
(MASTER_BLUEPRINT.md WP02). It generates:

| Output | Used by |
|---|---|
| `apps/member/lib/src/design/tokens.g.dart` | the member app's theme (`SpotterTheme`) and base components |
| `apps/coach/app/tokens.css` | the coach desk, as CSS custom properties (`--color-primary`, `--space-lg`, …) |

Never edit the generated files. Edit `tokens.json`, then from the repository
root run `tool/tokens` (Linux, macOS) or `tool/tokens.ps1` (Windows), and
commit `tokens.json` with both outputs. CI job `tokens-check` fails when they
are out of sync.

## Rules the generator enforces

- Every Material 3 colour role and both status palettes (success, warning)
  are present in both themes, written `#RRGGBB`. Unknown roles fail.
- Text contrast is at least 4.5:1 (WCAG AA, the figure Flutter's
  `textContrastGuideline` uses) for every `onX` on `X`; for `onSurface`,
  `onSurfaceVariant` and the accent roles on every surface role. `outline`
  needs 3:1 on every surface role.
- The full Material 3 type scale is present; weights are 100–900 in steps
  of 100.
- The output depends only on the values, not on key order in the file.

## Commands

```sh
dart pub get
dart test                                 # generator tests
dart run bin/generate.dart                # write the outputs
dart run bin/generate.dart --check        # exit 1 if they are out of date
```

Exit codes follow ORRERY_SPEC.md §4.3: 0 pass, 1 fail, 2 missing input.
