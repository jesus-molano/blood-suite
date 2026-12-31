#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
bindir="${BINDIR:-$HOME/.local/bin}"
wgpu_version="v29.0.1.1"
wgpu_url="https://github.com/gfx-rs/wgpu-native/releases/download/${wgpu_version}/wgpu-linux-x86_64-release.zip"
wgpu_sha256="95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a"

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

ensure_wgpu() {
	if [[ -n "${BLOOD_CC:-}" ]]; then
		return 0
	fi
	if has_system_wgpu; then
		return 0
	fi

	local wgpu_prefix="${WGPU_PREFIX:-$HOME/.local/wgpu-native}"
	if [[ ! -f "$wgpu_prefix/include/webgpu/webgpu.h" \
		|| ! -f "$wgpu_prefix/include/webgpu/wgpu.h" \
		|| ! -f "$wgpu_prefix/lib/libwgpu_native.so" ]]; then
		if [[ "$(uname -m)" != "x86_64" ]]; then
			printf 'ERROR: automatic wgpu-native %s install supports x86_64 only (got %s).\n' "$wgpu_version" "$(uname -m)" >&2
			exit 1
		fi
		command -v curl >/dev/null 2>&1 || { printf 'ERROR: curl is required to download wgpu-native.\n' >&2; exit 1; }
		command -v sha256sum >/dev/null 2>&1 || { printf 'ERROR: sha256sum is required to verify wgpu-native.\n' >&2; exit 1; }
		command -v unzip >/dev/null 2>&1 || { printf 'ERROR: unzip is required to extract wgpu-native.\n' >&2; exit 1; }

		local tmp_dir zip_path extract_dir webgpu_h wgpu_h lib_so lib_a
		tmp_dir="$(mktemp -d)"
		trap 'rm -rf -- "$tmp_dir"' RETURN
		zip_path="$tmp_dir/wgpu.zip"
		extract_dir="$tmp_dir/extract"
		mkdir -p -- "$extract_dir"

		printf '· Downloading wgpu-native %s to %s...\n' "$wgpu_version" "$wgpu_prefix"
		curl -fsSL "$wgpu_url" -o "$zip_path"
		printf '%s  %s\n' "$wgpu_sha256" "$zip_path" | sha256sum -c -
		unzip -oq "$zip_path" -d "$extract_dir"

		webgpu_h="$(find "$extract_dir" -type f -name 'webgpu.h' | head -n1)"
		wgpu_h="$(find "$extract_dir" -type f -name 'wgpu.h' | head -n1)"
		lib_so="$(find "$extract_dir" -type f -name 'libwgpu_native.so' | head -n1)"
		lib_a="$(find "$extract_dir" -type f -name 'libwgpu_native.a' | head -n1)"

		if [[ -z "$webgpu_h" || -z "$wgpu_h" || -z "$lib_so" ]]; then
			printf 'ERROR: wgpu-native archive is missing expected headers or libwgpu_native.so.\n' >&2
			exit 1
		fi

		mkdir -p -- "$wgpu_prefix/include/webgpu" "$wgpu_prefix/lib"
		install -m 644 -- "$webgpu_h" "$wgpu_prefix/include/webgpu/webgpu.h"
		install -m 644 -- "$wgpu_h" "$wgpu_prefix/include/webgpu/wgpu.h"
		install -m 755 -- "$lib_so" "$wgpu_prefix/lib/libwgpu_native.so"
		if [[ -n "$lib_a" ]]; then
			install -m 644 -- "$lib_a" "$wgpu_prefix/lib/libwgpu_native.a"
		fi
	fi

	export WGPU_PREFIX="$wgpu_prefix"
	export BLOOD_CC="$repo_root/scripts/wgpu-clang"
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
		if ! grep -q 'libwgpu_native' < <(ldd "$out"); then
			printf 'ERROR: %s was built without libwgpu_native (check wgpu-native and BLOOD_CC).\n' "$out" >&2
			exit 1
		fi
	fi
	tmp="$(mktemp "$bindir/.$bin.XXXXXX")"
	install -m 755 -- "$out" "$tmp"
	mv -f -- "$tmp" "$bindir/$bin"
	printf 'installed %s -> %s/%s\n' "$bin" "$bindir" "$bin"
done
