devdir() {
	local dev_root="$HOME/Developer"

	if [[ -z "${1:-}" ]]; then
		cd -- "$dev_root"
		return
	fi

	local target="$dev_root/$1"

	if [[ ! -d "$target" ]]; then
		print -u2 "devdir: $target does not exist!"
		[[ -t 0 ]] || return 1

		read -q "?create '$target' now? [y/N] " || { print; return 1; }

		print
		mkdir -p -- "$target" || return
	fi

	cd -- "$target"
}

_devdir() {
  _files -W "$HOME/Developer" -/
}
compdef _devdir devdir
