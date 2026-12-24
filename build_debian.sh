TERRAGRUNT_VERSION=$1
BUILD_VERSION=$2
ARCH=${3:-amd64}  # Default to amd64 if no architecture specified

if [ -z "$TERRAGRUNT_VERSION" ] || [ -z "$BUILD_VERSION" ]; then
    echo "Usage: $0 <terragrunt_version> <build_version> [architecture]"
    echo "Example: $0 1.2.4 1 arm64"
    echo "Example: $0 1.2.4 1 all    # Build for all architectures"
    echo "Supported architectures: amd64, arm64, i386"
    exit 1
fi

# Upstream tags carry a "v" prefix (e.g. v1.2.4); the asset names don't carry
# a version at all.
UPSTREAM_URL="https://github.com/gruntwork-io/terragrunt/releases/download/v${TERRAGRUNT_VERSION}"

# Map a Debian architecture to upstream's asset name. All three Linux binaries
# are statically linked Go binaries, so they run on every suite we target and
# need no library dependencies.
get_terragrunt_release() {
    local arch=$1
    case "$arch" in
        "amd64") echo "terragrunt_linux_amd64" ;;
        "arm64") echo "terragrunt_linux_arm64" ;;
        "i386")  echo "terragrunt_linux_386" ;;
        *)       echo "" ;;
    esac
}

# Upstream publishes the bare binary (no archive); it goes into a directory
# named after the asset, as "terragrunt". The download is checked against
# upstream's SHA256SUMS file.
download_release() {
    local release=$1

    rm -rf "$release" || true
    mkdir -p "$release"

    if ! wget -q -O "$release/$release" "${UPSTREAM_URL}/${release}"; then
        echo "❌ Failed to download ${release}"
        return 1
    fi

    if ! wget -q -O "$release/SHA256SUMS" "${UPSTREAM_URL}/SHA256SUMS" \
        || ! (cd "$release" && grep " ${release}\$" SHA256SUMS | sha256sum -c --quiet -) \
        || [ "$(grep -c " ${release}\$" "$release/SHA256SUMS")" != 1 ]; then
        echo "❌ Checksum verification failed for ${release}"
        return 1
    fi

    mv "$release/$release" "$release/terragrunt"
    rm -f "$release/SHA256SUMS"
    chmod +x "$release/terragrunt"
}

# Function to build for a specific architecture
build_architecture() {
    local build_arch=$1
    local terragrunt_release

    terragrunt_release=$(get_terragrunt_release "$build_arch")
    if [ -z "$terragrunt_release" ]; then
        echo "❌ Unsupported architecture: $build_arch"
        echo "Supported architectures: amd64, arm64, i386"
        return 1
    fi

    echo "Building for architecture: $build_arch using $terragrunt_release"

    if ! download_release "$terragrunt_release"; then
        echo "❌ Failed to prepare terragrunt binary for $build_arch"
        return 1
    fi

    # One package for every suite: upstream ships one binary per architecture,
    # so only the old ~<suite> version suffix ever differed. The fixed ~griffo
    # keeps it below the distro's own build of the same version.
    FULL_VERSION="$TERRAGRUNT_VERSION-${BUILD_VERSION}~griffo_${build_arch}"
    echo "  Building $FULL_VERSION"

    if ! docker build . -t "terragrunt-$build_arch" \
        --build-arg TERRAGRUNT_VERSION="$TERRAGRUNT_VERSION" \
        --build-arg BUILD_VERSION="$BUILD_VERSION" \
        --build-arg FULL_VERSION="$FULL_VERSION" \
        --build-arg ARCH="$build_arch" \
        --build-arg TERRAGRUNT_RELEASE="$terragrunt_release"; then
        echo "❌ Failed to build Docker image for $build_arch"
        return 1
    fi

    id="$(docker create "terragrunt-$build_arch")"
    if ! docker cp "$id:/terragrunt_$FULL_VERSION.deb" - > "./terragrunt_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb package for $build_arch"
        return 1
    fi
    docker rm "$id" >/dev/null || true

    if ! tar -xf "./terragrunt_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb contents for $build_arch"
        return 1
    fi

    # Clean up extracted directory
    rm -rf "$terragrunt_release" || true

    echo "✅ Successfully built for $build_arch"
    return 0
}

# Main build logic
if [ "$ARCH" = "all" ]; then
    echo "🚀 Building terragrunt $TERRAGRUNT_VERSION-$BUILD_VERSION for all supported architectures..."
    echo ""

    # All supported architectures
    ARCHITECTURES=("amd64" "arm64" "i386")

    for build_arch in "${ARCHITECTURES[@]}"; do
        echo "==========================================="
        echo "Building for architecture: $build_arch"
        echo "==========================================="

        if ! build_architecture "$build_arch"; then
            echo "❌ Failed to build for $build_arch"
            exit 1
        fi

        echo ""
    done

    echo "🎉 All architectures built successfully!"
    echo "Generated packages:"
    ls -la terragrunt_*.deb
else
    # Build for single architecture
    if ! build_architecture "$ARCH"; then
        exit 1
    fi
fi
