# Regenerates the member app's Dart theme and the coach desk's CSS variables
# from packages/design_tokens/tokens.json (MASTER_BLUEPRINT.md WP02).
#   tool/tokens.ps1           write the generated files
#   tool/tokens.ps1 --check   exit 1 if they are out of date (CI job tokens-check)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
Push-Location (Join-Path $root 'packages/design_tokens')
try {
    dart pub get | Out-Null
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    dart run bin/generate.dart --root $root @args
    exit $LASTEXITCODE
}
finally {
    Pop-Location
}
