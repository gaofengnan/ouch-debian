#!/bin/bash
# Build the ouch binary packages (.deb), one per architecture for every suite,
# from upstream's release tarballs.
#
# Upstream's glibc builds are used: they need glibc 2.34 and libstdc++ from
# GCC 11 (GLIBCXX_3.4.29), which every suite has (jammy is 2.35 / GCC 12).
#
# Produces: ouch_<ver>-<build>~griffo_<arch>.deb
#
# Usage: ./build_debian.sh <ouch_version> <build_version> [amd64|arm64|armhf|all]
set -euo pipefail

ouch_VERSION="${1:-}"
BUILD_VERSION="${2:-}"
ARCH="${3:-all}"

if [ -z "$ouch_VERSION" ] || [ -z "$BUILD_VERSION" ]; then
    echo "Usage: $0 <ouch_version> <build_version> [architecture]" >&2
    echo "Example: $0 0.8.3 1 all" >&2
    echo "Supported architectures: amd64, arm64, armhf, all" >&2
    exit 1
fi

# Debian architecture -> upstream release target
get_target() {
    case "$1" in
        amd64) echo "x86_64-unknown-linux-gnu" ;;
        arm64) echo "aarch64-unknown-linux-gnu" ;;
        armhf) echo "armv7-unknown-linux-gnueabihf" ;;
        *) echo "" ;;
    esac
}

build_architecture() {
    local build_arch=$1
    local target release
    target=$(get_target "$build_arch")
    if [ -z "$target" ]; then
        echo "❌ Unsupported architecture: $build_arch (ouch-debian ships amd64, arm64, armhf)" >&2
        return 1
    fi
    release="ouch-${target}"

    echo "Building for architecture: $build_arch using $release"
    rm -rf "$release" "${release}.tar.gz"

    if ! wget -q "https://github.com/ouch-org/ouch/releases/download/${ouch_VERSION}/${release}.tar.gz"; then
        echo "❌ Failed to download ${release}.tar.gz" >&2
        return 1
    fi
    # The tarball nests everything in ouch-<target>/ (binary, man/, completions/)
    tar -xzf "${release}.tar.gz"
    rm -f "${release}.tar.gz"
    for f in ouch man/ouch.1 completions/ouch.bash completions/ouch.fish completions/_ouch; do
        if [ ! -f "$release/$f" ]; then
            echo "❌ Unexpected tarball layout: $release/$f not found" >&2
            return 1
        fi
    done

    # One package for every suite; ~griffo keeps it below a distro's own build.
    FULL_VERSION="${ouch_VERSION}-${BUILD_VERSION}~griffo_${build_arch}"
    echo "  Building $FULL_VERSION"

    docker build . -t "ouch-$build_arch" \
        --build-arg ouch_VERSION="$ouch_VERSION" \
        --build-arg BUILD_VERSION="$BUILD_VERSION" \
        --build-arg FULL_VERSION="$FULL_VERSION" \
        --build-arg ARCH="$build_arch" \
        --build-arg OUCH_RELEASE="$release"

    id="$(docker create "ouch-$build_arch")"
    docker cp "$id:/ouch_$FULL_VERSION.deb" - > "./ouch_$FULL_VERSION.deb"
    docker rm "$id" > /dev/null
    # docker cp streams a tar; unpacking it leaves the real .deb in place (trap 5)
    tar -xf "./ouch_$FULL_VERSION.deb"

    rm -rf "$release"
    echo "✅ Successfully built for $build_arch"
}

if [ "$ARCH" = "all" ]; then
    # Upstream publishes x86_64, aarch64 and armv7 (hard-float) Linux builds.
    for build_arch in amd64 arm64 armhf; do
        echo "==========================================="
        echo "Building for architecture: $build_arch"
        echo "==========================================="
        build_architecture "$build_arch"
        echo ""
    done
    echo "🎉 All architectures built successfully!"
    ls -la ouch_*.deb
else
    build_architecture "$ARCH"
fi
