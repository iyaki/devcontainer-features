
# RegLint (reglint)

Installs RegLint, a regex-based linter for any codebase with rules written in YAML, from the reglint/reglint GitHub Releases as a self-contained binary.

## Example Usage

```json
"features": {
    "ghcr.io/iyaki/devcontainer-features/reglint:1": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| version | RegLint release version to install (for example: v1.1.2 or 1.1.2). Use 'latest' for the newest release. | string | latest |

# Notes

Installs RegLint from GitHub Releases as a self-contained Linux binary. Supports `x86_64` and `arm64` architectures.

The `version` option accepts `latest`, a release tag such as `v1.1.2`, or a bare version such as `1.1.2`.

The installer verifies the archive SHA-256 checksum from the release's `checksums.txt` before installing to `/usr/local/bin/reglint`.

Additional resources:

- [RegLint GitHub Repository](https://github.com/reglint/reglint)
- [RegLint Releases](https://github.com/reglint/reglint/releases)


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/iyaki/devcontainer-features/blob/main/src/reglint/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
