#!/usr/bin/env bash
# Run from the tap root. Only the workflow commits generated files.
set -euo pipefail
repo=codeforreal1/compressO
stable_re='^[0-9]+\.[0-9]+\.[0-9]+$'
beta_re='^[0-9]+\.[0-9]+\.[0-9]+-beta\.[0-9]+$'
case "${BETA:-false}" in
  true) token=compresso@beta; pattern=$beta_re; other=compresso ;;
  false) token=compresso; pattern=$stable_re; other=compresso@beta ;;
  *) echo "BETA must be true or false" >&2; exit 1 ;;
esac

if [[ -n "${INPUT_VERSION:-}" ]]; then
  [[ "$INPUT_VERSION" =~ $pattern ]] || { echo "Tag does not match $token" >&2; exit 1; }
  release=$(gh api "repos/$repo/releases/tags/$INPUT_VERSION")
elif [[ "$token" == compresso@beta ]]; then
  release=$(gh api --paginate --slurp "repos/$repo/releases?per_page=100" |
    jq -ce --arg pattern "$pattern" '[.[][] | select(.draft == false and .prerelease == true and (.tag_name | test($pattern)))] | max_by(.published_at) // error("No published beta")')
else
  release=$(gh api "repos/$repo/releases/latest")
fi

version=$(jq -er --argjson beta "${BETA:-false}" '
  select(.draft == false and .prerelease == $beta) | .tag_name' <<<"$release") ||
  { echo "Release is a draft or belongs to the wrong channel" >&2; exit 1; }
[[ "$version" =~ $pattern && "$version" == "${INPUT_VERSION:-$version}" ]] ||
  { echo "Unexpected tag for $token" >&2; exit 1; }

checksum() {
  local name="CompressO_${version}_$1.dmg" digest
  digest=$(jq -er --arg name "$name" '
    .assets[] | select(.name == $name and .state == "uploaded" and .size > 0) |
    .digest // "none"' <<<"$release") || { echo "Missing $name" >&2; return 1; }
  if [[ "$digest" == none ]]; then
    # Older GitHub assets may lack a digest.
    digest="sha256:$(gh release download "$version" -R "$repo" -p "$name" -O - | sha256sum | cut -d' ' -f1)"
  fi
  [[ "$digest" =~ ^sha256:[0-9a-f]{64}$ ]] || { echo "Invalid checksum for $name" >&2; return 1; }
  echo "${digest#sha256:}"
}

arm64=$(checksum aarch64)
x64=$(checksum x64)
sed -e "s/{{TOKEN}}/$token/g" -e "s/{{OTHER}}/$other/g" -e "s/{{VERSION}}/$version/g" \
  -e "s/{{ARM64_SHA256}}/$arm64/g" -e "s/{{X64_SHA256}}/$x64/g" \
  templates/compresso.rb.template > "Casks/$token.rb"
ruby -c "Casks/$token.rb"
if [[ "$token" == compresso ]]; then
  sed "s/cask \"compresso\"/cask \"compresso@$version\"/" Casks/compresso.rb > "Casks/compresso@$version.rb"
  ruby -c "Casks/compresso@$version.rb"
fi
echo "Updated $token to $version"
if [[ -n "${GITHUB_ENV:-}" ]]; then echo "VERSION=$version" >> "$GITHUB_ENV"; fi
