# shellcheck shell=bash
# debian-apt.sh - shared by download-sources.sh and download-compilers.sh.
# Not run directly: those scripts load it with "source".
#
# Sets up a PRIVATE apt configuration, in a temporary folder, that can only
# use the distribution's official archive and security repositories for this
# machine's release, and trusts them ONLY through the distribution's archive
# signing keyring ("Signed-By"). The machine's own apt sources (third-party
# repositories, backports, a deb-src setting or not) play no part, and
# nothing on the machine is changed. No root needed.
#
# Defaults come from /etc/os-release (Debian or Ubuntu). Override with
# environment variables CR_RELEASE, CR_MIRROR, CR_SECURITY_MIRROR,
# CR_COMPONENTS, CR_KEYRING (prefixed so an unrelated variable left in the
# environment cannot change what is trusted). A warning is printed for each
# override in effect.

apt_private_setup() {       # $1 = "deb" (binary packages) or "deb-src" (source)
    local types="$1" id v
    for v in CR_RELEASE CR_MIRROR CR_SECURITY_MIRROR CR_COMPONENTS CR_KEYRING; do
        [[ -n "${!v:-}" ]] && echo "WARNING: override in effect: $v=${!v}" >&2
    done
    id="$(. /etc/os-release && echo "${ID:-}")"
    RELEASE="${CR_RELEASE:-$(. /etc/os-release && echo "${VERSION_CODENAME:-}")}"
    MIRROR="${CR_MIRROR:-}" SECURITY_MIRROR="${CR_SECURITY_MIRROR:-}"
    COMPONENTS="${CR_COMPONENTS:-}" KEYRING="${CR_KEYRING:-}"
    case "$id" in
        debian)
            MIRROR="${MIRROR:-http://deb.debian.org/debian}"
            SECURITY_MIRROR="${SECURITY_MIRROR:-http://deb.debian.org/debian-security}"
            COMPONENTS="${COMPONENTS:-main}"
            KEYRING="${KEYRING:-/usr/share/keyrings/debian-archive-keyring.gpg}" ;;
        ubuntu)
            MIRROR="${MIRROR:-http://archive.ubuntu.com/ubuntu}"
            SECURITY_MIRROR="${SECURITY_MIRROR:-http://security.ubuntu.com/ubuntu}"
            COMPONENTS="${COMPONENTS:-main universe}"
            KEYRING="${KEYRING:-/usr/share/keyrings/ubuntu-archive-keyring.gpg}" ;;
        *)
            [[ -n "$MIRROR" && -n "$SECURITY_MIRROR" && -n "$KEYRING" && -n "$COMPONENTS" ]] \
                || { echo "error: not Debian or Ubuntu; set CR_MIRROR, CR_SECURITY_MIRROR, CR_COMPONENTS and CR_KEYRING" >&2; exit 1; } ;;
    esac
    [[ -n "$RELEASE" ]] || { echo "error: cannot tell this machine's release; set CR_RELEASE" >&2; exit 1; }
    [[ -s "$KEYRING" ]] || { echo "error: archive keyring not found: $KEYRING (install debian-archive-keyring)" >&2; exit 1; }

    APT_DIR="$(mktemp -d)"
    chmod 755 "$APT_DIR"          # readable by apt's own "_apt" user if run as root
    mkdir -p "$APT_DIR"/{lists/partial,cache/archives/partial,sources.list.d,preferences.d}
    : >"$APT_DIR/sources.list"
    cat >"$APT_DIR/sources.list.d/official.sources" <<EOF
Types: $types
URIs: $MIRROR
Suites: $RELEASE $RELEASE-updates
Components: $COMPONENTS
Signed-By: $KEYRING

Types: $types
URIs: $SECURITY_MIRROR
Suites: $RELEASE-security
Components: $COMPONENTS
Signed-By: $KEYRING
EOF

    APT_OPTS=(
        -o Dir::Etc::sourcelist="$APT_DIR/sources.list"          # ignore the machine's sources...
        -o Dir::Etc::sourceparts="$APT_DIR/sources.list.d"       # ...and use only the file above
        -o Dir::Etc::preferences="$APT_DIR/preferences"          # ignore local pinning
        -o Dir::Etc::preferencesparts="$APT_DIR/preferences.d"
        -o Dir::State::lists="$APT_DIR/lists"                    # private package lists
        -o Dir::Cache="$APT_DIR/cache"
        -o Dir::State::status=/dev/null                          # pretend nothing is installed
        -o Debug::NoLocking=1                                    # no root needed
        -o APT::Architectures="$(dpkg --print-architecture)"
        -o Acquire::AllowInsecureRepositories=false              # never accept unsigned repositories,
        -o Acquire::AllowDowngradeToInsecureRepositories=false   # whatever the machine's apt
        -o APT::Get::AllowUnauthenticated=false                  # configuration says
        -o Acquire::Languages=none
        -o APT::Install-Recommends=false
    )

    echo "==> Private apt setup: $id $RELEASE ($COMPONENTS) from $MIRROR"
    echo "    trusted only via $KEYRING"
    apt-get -q "${APT_OPTS[@]}" update >"$APT_DIR/update.log" 2>&1 \
        || { cat "$APT_DIR/update.log" >&2; echo "error: apt-get update failed" >&2; exit 1; }
    # apt prints signature problems as warnings (W:) or errors (E:): treat both as fatal.
    if grep -qE '^(W|E):' "$APT_DIR/update.log"; then
        cat "$APT_DIR/update.log" >&2; echo "error: apt-get update reported problems" >&2; exit 1
    fi
}


apt_private_cleanup() {
    [[ -n "${APT_DIR:-}" && -d "$APT_DIR" ]] && rm -rf "$APT_DIR"
}
