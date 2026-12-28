#!/bin/sh

set -e

. ./library_scripts.sh

VERSION="${VERSION:-latest}"
REPO="reglint/reglint"

# Ensure a downloader exists up front so clean_download never has to install
# and purge wget per call: each apt cycle is slow (and has flaked in CI), and
# both the tag resolution and the asset download would otherwise trigger one.
if ! type curl >/dev/null 2>&1 && ! type wget >/dev/null 2>&1; then
    if [ -x /usr/bin/apt-get ]; then
        apt-get update -y
        apt-get install -y --no-install-recommends wget ca-certificates
    elif [ -x /sbin/apk ]; then
        apk add --no-cache wget
    else
        echo "No downloader available and no supported package manager" >&2
        exit 1
    fi
fi

map_reglint_arch() {
    case "$(uname -m)" in
        x86_64|amd64)
            echo "amd64"
            ;;
        aarch64|arm64)
            echo "arm64"
            ;;
        *)
            echo "Unsupported architecture: $(uname -m)" >&2
            exit 1
            ;;
    esac
}

resolve_latest_version() {
    # Resolve "latest" without the GitHub API (which rate-limits
    # unauthenticated requests): the releases/latest page redirects to the
    # tagged release, and the tag is embedded in the page HTML.
    tmp_file=$(mktemp)
    clean_download "https://github.com/${REPO}/releases/latest" "$tmp_file"
    tag=$(grep -oE 'releases/tag/v?[0-9]+\.[0-9]+\.[0-9]+' "$tmp_file" | head -n 1 | sed 's#releases/tag/##; s/^v//')
    rm -f "$tmp_file"
    if [ -z "$tag" ]; then
        echo "Failed to resolve latest reglint release tag" >&2
        exit 1
    fi
    echo "$tag"
}

sha256_of() {
    if type sha256sum >/dev/null 2>&1; then
        sha256sum "$1" | cut -d ' ' -f1
    elif type shasum >/dev/null 2>&1; then
        shasum -a 256 "$1" | cut -d ' ' -f1
    else
        echo "sha256sum or shasum is required to verify the reglint release" >&2
        exit 1
    fi
}

VERSION=$(printf '%s' "$VERSION" | sed 's/^v//')
if [ "$VERSION" = "latest" ]; then
    VERSION=$(resolve_latest_version)
fi

TAG="v${VERSION}"
ARCH=$(map_reglint_arch)
ASSET_NAME="reglint_${VERSION}_linux_${ARCH}.tar.gz"
BASE_URL="https://github.com/${REPO}/releases/download/${TAG}"

tmp_dir=$(mktemp -d)
trap 'rm -rf "$tmp_dir"' 0

clean_download "${BASE_URL}/${ASSET_NAME}" "${tmp_dir}/${ASSET_NAME}"
clean_download "${BASE_URL}/checksums.txt" "${tmp_dir}/checksums.txt"

expected=$(grep -F "  ${ASSET_NAME}" "${tmp_dir}/checksums.txt" | head -n 1 | cut -d ' ' -f1)
if [ -z "$expected" ]; then
    echo "No checksum entry for ${ASSET_NAME} in checksums.txt" >&2
    exit 1
fi

actual=$(sha256_of "${tmp_dir}/${ASSET_NAME}")
if [ "$actual" != "$expected" ]; then
    echo "Checksum mismatch for ${ASSET_NAME}" >&2
    exit 1
fi

tar -xzf "${tmp_dir}/${ASSET_NAME}" -C "$tmp_dir"
if [ ! -f "${tmp_dir}/reglint" ]; then
    echo "Archive did not contain the reglint binary" >&2
    exit 1
fi
install -m 0755 "${tmp_dir}/reglint" /usr/local/bin/reglint

reglint version
