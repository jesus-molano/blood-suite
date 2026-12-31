#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
bindir="${BINDIR:-$HOME/.local/bin}"
wgpu_version="v29.0.1.1"
wgpu_url="https://github.com/gfx-rs/wgpu-native/releases/download/${wgpu_version}/wgpu-linux-x86_64-release.zip"
wgpu_sha256="95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a"

wgpu_prefix="/usr/local"
tmp_dir=""

cleanup() {
	if [[ -n "$tmp_dir" ]]; then
		rm -rf -- "$tmp_dir"
	fi
}
trap cleanup EXIT

mkdir -p -- "$bindir"

apps=(
	"agent_hub:agent-hub"
	"dotf_studio:dotf-studio"
	"cachy_cockpit:cachy-cockpit"
	"keybind_hud:keybind-hud"
	"context_deck:context-deck"
	"blood_type:blood-type"
	"clip_vault:clip-vault"
	"desk_pad:desk-pad"
	"hyper_wheel:hyper-wheel"
)

has_system_wgpu() {
	local inc lib
	for inc in /usr/include/webgpu /usr/local/include/webgpu; do
		[[ -f "$inc/webgpu.h" && -f "$inc/wgpu.h" ]] || continue
		for lib in /usr/lib /usr/local/lib; do
			if [[ -f "$lib/libwgpu_native.so" ]]; then
				return 0
			fi
		done
	done
	return 1
}

run_privileged() {
	if ((EUID == 0)); then
		"$@"
	elif command -v pkexec >/dev/null 2>&1 && [[ -n "${WAYLAND_DISPLAY:-}${DISPLAY:-}" ]]; then
		printf '· Polkit will install wgpu-native %s into %s and /etc/ld.so.conf.d/wgpu-native.conf.\n' "$wgpu_version" "$wgpu_prefix"
		pkexec "$@"
	elif command -v sudo >/dev/null 2>&1; then
		printf '· Graphical Polkit is unavailable; using sudo to install wgpu-native %s into %s.\n' "$wgpu_version" "$wgpu_prefix"
		if sudo -n true 2>/dev/null; then
			sudo -n "$@"
		else
			sudo "$@"
		fi
	else
		printf 'ERROR: root privileges (pkexec or sudo) are required to install wgpu-native into %s.\n' "$wgpu_prefix" >&2
		return 1
	fi
}

ensure_wgpu() {
	if [[ -n "${BLOOD_CC:-}" ]]; then
		return 0
	fi
	if has_system_wgpu; then
		return 0
	fi

	# Blood's C-header sandbox for external packages (`ui`) only allows headers
	# inside the package root or system include paths (/usr/include, /usr/local/include).
	if [[ "$(uname -m)" != "x86_64" ]]; then
		printf 'ERROR: automatic wgpu-native %s install supports x86_64 only (got %s).\n' "$wgpu_version" "$(uname -m)" >&2
		exit 1
	fi
	command -v curl >/dev/null 2>&1 || { printf 'ERROR: curl is required to download wgpu-native.\n' >&2; exit 1; }
	command -v sha256sum >/dev/null 2>&1 || { printf 'ERROR: sha256sum is required to verify wgpu-native.\n' >&2; exit 1; }
	command -v unzip >/dev/null 2>&1 || { printf 'ERROR: unzip is required to extract wgpu-native.\n' >&2; exit 1; }

	local zip_path
	tmp_dir="$(mktemp -d)"
	zip_path="$tmp_dir/wgpu.zip"

	printf '· Downloading wgpu-native %s for %s...\n' "$wgpu_version" "$wgpu_prefix"
	curl -fsSL "$wgpu_url" -o "$zip_path"
	printf '%s  %s\n' "$wgpu_sha256" "$zip_path" | sha256sum -c -

	local install_script
	IFS='' read -r -d '' install_script <<'EOF' || true
prefix="$1"
src_zip="$2"
expected_sha="$3"
root_tmp="$(mktemp -d)"
trap 'rm -rf -- "$root_tmp"' EXIT
cp -- "$src_zip" "$root_tmp/wgpu.zip"
printf '%s  %s\n' "$expected_sha" "$root_tmp/wgpu.zip" | sha256sum -c - >/dev/null
mkdir -p -- "$root_tmp/extract"
unzip -oq "$root_tmp/wgpu.zip" -d "$root_tmp/extract"
webgpu_h="$(find "$root_tmp/extract" -type f -name 'webgpu.h' | head -n1)"
wgpu_h="$(find "$root_tmp/extract" -type f -name 'wgpu.h' | head -n1)"
lib_so="$(find "$root_tmp/extract" -type f -name 'libwgpu_native.so' | head -n1)"
lib_a="$(find "$root_tmp/extract" -type f -name 'libwgpu_native.a' | head -n1)"
if [ -z "$webgpu_h" ] || [ -z "$wgpu_h" ] || [ -z "$lib_so" ]; then
	printf 'ERROR: wgpu-native archive is missing expected headers or libwgpu_native.so.\n' >&2
	exit 1
fi
install -d -m 755 -- "$prefix/include/webgpu" "$prefix/lib"
install -m 644 -- "$webgpu_h" "$prefix/include/webgpu/webgpu.h"
install -m 644 -- "$wgpu_h" "$prefix/include/webgpu/wgpu.h"
install -m 755 -- "$lib_so" "$prefix/lib/libwgpu_native.so"
if [ -n "$lib_a" ]; then
	install -m 644 -- "$lib_a" "$prefix/lib/libwgpu_native.a"
fi
if [ -d /etc/ld.so.conf.d ]; then
	printf '%s/lib\n' "$prefix" >/etc/ld.so.conf.d/wgpu-native.conf
	chmod 644 /etc/ld.so.conf.d/wgpu-native.conf
fi
ldconfig
EOF

	run_privileged /bin/sh -eu -c "$install_script" _ "$wgpu_prefix" "$zip_path" "$wgpu_sha256"
}

cd -- "$repo_root"
ensure_wgpu
blood pkg fetch
for entry in "${apps[@]}"; do
	pkg="${entry%%:*}"
	bin="${entry##*:}"
	out="apps/$bin/$bin"
	blood build --frozen "$pkg.main" -o "$out"
	if [[ "$bin" == "hyper-wheel" ]]; then
		ldd_out="$(ldd "$out" 2>&1 || true)"
		if ! grep -q 'libwgpu_native' <<<"$ldd_out" || grep -q 'libwgpu_native.*not found' <<<"$ldd_out"; then
			printf 'ERROR: %s failed libwgpu_native link/resolution check (check wgpu-native and ldconfig).\n' "$out" >&2
			exit 1
		fi
	fi
	tmp="$(mktemp "$bindir/.$bin.XXXXXX")"
	install -m 755 -- "$out" "$tmp"
	mv -f -- "$tmp" "$bindir/$bin"
	printf 'installed %s -> %s/%s\n' "$bin" "$bindir" "$bin"
done
