#!/usr/bin/env zsh
set -euo pipefail

die() {
	print -u2 -- "$1"
	exit "${2:-1}"
}

confirm() {
	[[ -t 0 ]] || die confirm: confirmation required but no terminal is available

	local question=$1 default=${2:-y} answer hint
	if [[ "$default" == y ]];
		then hint='[Y/n]';
		else hint='[y/N]';
	fi

	read -r "answer?$question $hint " || return 1

	[[ -z "$answer" ]] && answer="$default"
	[[ "$answer" == [yY] ]]
}

has_package() {
  local needle=$1; shift
  local p
  for p in "$@"; do
    [[ $p == "$needle" ]] && return 0
  done
  return 1
}

[[ "$(uname -s)" == Darwin ]] || die "Unsupported operating system: $(uname -s)"

command -v git &>/dev/null || die '`git` not found.' 2

# Package managers
brew_available=0
port_available=0
command -v brew &>/dev/null && brew_available=1
command -v port &>/dev/null && port_available=1

# Check for Stow, it's required to apply packages
if ! stow_bin=$(command -v stow); then
	print -u2 '`stow` command not found.'
	if (( brew_available )); then
		print -u2 'Install it with Homebrew:\n  brew install stow'
	fi
	if (( port_available )); then
		print -u2 'Install it with MacPorts:\n  sudo port install stow'
	fi
	if (( !brew_available && !port_available )); then
		print -u2 'No supported package manager found.'
		print -u2 'Install Homebrew (https://brew.sh/) or MacPorts (https://www.macports.org/).'
	fi
	exit 2
fi

bash_profile="$HOME/.profile"
repo_dir="$HOME/.profile"
repo_url="https://github.com/iLynxcat/mac.git"

if [[ -f "$bash_profile" ]]; then
	print -u2 "File (probably Bash config) exists at $bash_profile"
	confirm "Move to $bash_profile.bak?" y \
		|| die "Cannot clone while $bash_profile is a file!"
	mv -i "$bash_profile" "$bash_profile.bak"
	[[ ! -e "$bash_profile" ]] || die "$bash_profile was not moved!"
fi

if [[ ! -d "$repo_dir/.git" ]]; then
	[[ -d "$repo_dir" ]] || die "Directory exists at $repo_dir but is not a git repository. Move it and rerun."

	confirm "Profile repository not found at $repo_dir. Clone from $repo_url? " y \
		|| die "Repository clone declined. Cancelling"

	git clone -- "$repo_url" "$repo_dir"
fi

available_packages=("$repo_dir"/*(/N:t))
(( ${#available_packages} )) || die "No packages found in $repo_dir" 2

# Read requested package names, fall back to all available
if (( $# )); then
	packages=("$@")
else
	print "Available packages:\n  ${available_packages[*]}"
	confirm "Continue with all?" y || die "Please rerun specifying which packages to install!"

	packages=("${available_packages[@]}")
fi

for package in "${packages[@]}"; do
	if ! has_package "$package" "${available_packages[@]}"; then
		print -u2 "Error: unknown package: $package"
		print -u2 "Available packages:\n  ${available_packages[*]}"
		exit 2
	fi
done

mkdir -p "$HOME/.local/bin"
mkdir -p "$HOME/.local/state"
if has_package "shell" "${packages[@]}"; then
	mkdir -p "$HOME/.local/state/zsh"
fi

print 'Previewing Stow changes for:'
print "  ${packages[*]}"
"$stow_bin" --no-folding --simulate --verbose --target="$HOME" --dir="$repo_dir" "${packages[@]}"

confirm 'Apply these symlinks?' n || die 'Aborted.'
"$stow_bin" --no-folding --target="$HOME" --dir="$repo_dir" "${packages[@]}"

print 'Done'
