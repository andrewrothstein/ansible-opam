#!/usr/bin/env sh
set -e
MIRROR=https://github.com/ocaml/opam/releases/download

DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT

dl()
{
    ver=$1
    arch=$2
    os=$3
    dotexe=${4:-""}
    platform="${arch}-${os}"
    file="opam-${ver}-${platform}${dotexe}"
    lfile="${DIR}/${file}"
    url="${MIRROR}/${ver}/${file}"
    if ! curl -fsSL --proto '=https' --tlsv1.2 -o "$lfile" "$url"; then
        echo "failed to download ${url}" >&2
        exit 1
    fi
    sum=$(sha256sum "$lfile" | awk '{ print $1 }')
    if ! printf '%s' "$sum" | grep -Eq '^[0-9a-f]{64}$'; then
        echo "invalid sha256 for ${url}: '${sum}'" >&2
        exit 1
    fi
    rm -f "$lfile"
    printf "    # %s\n" "$url"
    printf "    %s: sha256:%s\n" "$platform" "$sum"
}

dl_ver() {
    ver=$1
    printf "  '%s':\n" "$ver"
    dl "$ver" arm64 linux
    dl "$ver" armhf linux
    dl "$ver" i686 linux
    dl "$ver" ppc64le linux
    dl "$ver" riscv64 linux
    dl "$ver" s390x linux
    dl "$ver" x86_64 linux
    dl "$ver" arm64 macos
    dl "$ver" x86_64 netbsd
    dl "$ver" x86_64 macos
    dl "$ver" x86_64 openbsd
    dl "$ver" x86_64 windows .exe
}

for v in "${@:-2.6.1}"; do
    dl_ver "$v"
done
