devdir() {
	local dev_root="$HOME/Developer"

	if [[ -z "${1:-}" ]]; then
		cd -- "$dev_root"
		return 0
	fi

	local target="$dev_root/$1"

	if [[ ! -d "$target" ]]; then
		echo "devdir: $target does not exist!" >&2
		return 1
	fi

	cd -- "$target"
}

_devdir() {
  _files -W "$HOME/Developer" -/
}
compdef _devdir devdir
