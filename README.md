# Homebrew tap for [CompressO](https://github.com/codeforreal1/compressO)

## Stable

```sh
brew install --cask codeforreal1/tap/compresso
brew upgrade --cask codeforreal1/tap/compresso
```

## Beta

Once a beta is published and added to this tap, install or upgrade it explicitly.

```sh
brew install --cask codeforreal1/tap/compresso@beta
brew upgrade --cask codeforreal1/tap/compresso@beta
```

Both casks install the same app and CLI and share settings. Quit CompressO and uninstall the current cask before switching. Avoid `--zap` to keep your data. Back up your settings before trying a beta.

## Maintaining the tap

After publishing on GitHub, run **Actions → Update CompressO**. Leave **Beta** unchecked for stable releases. Check **Beta** to update only `compresso@beta` from a published prerelease tagged like `5.0.0-beta.1`. Leave the version blank to select the latest release in that channel, or enter an exact tag. Drafts and mismatched tags are rejected.

Normal updates come from the CompressO release listener when a draft is published.
The manual workflow is also available for retries. The listener needs Actions write
access to this tap. The tap uses its own workflow token to commit the generated files.
