#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
bindir="${BINDIR:-$HOME/.local/bin}"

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

cd -- "$repo_root"
blood pkg fetch
for entry in "${apps[@]}"; do
	pkg="${entry%%:*}"
	bin="${entry##*:}"
	out="apps/$bin/$bin"
	blood build --frozen "$pkg.main" -o "$out"
	tmp="$(mktemp "$bindir/.$bin.XXXXXX")"
	install -m 755 -- "$out" "$tmp"
	mv -f -- "$tmp" "$bindir/$bin"
	printf 'installed %s -> %s/%s\n' "$bin" "$bindir" "$bin"
done
