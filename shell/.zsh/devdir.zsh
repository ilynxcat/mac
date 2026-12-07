devdir() {
	local dev_root="$HOME/Developer"
	local target="$dev_root/${1:?argument missing: <target_dir>}"

	if [[ ! -d "$target" ]]; then
		echo "$target does not exist!" >&2
		return 1
	fi

	cd -- "$target"
}

_devdir() {
  _files -W "$HOME/Developer" -/
}
compdef _devdir devdir
