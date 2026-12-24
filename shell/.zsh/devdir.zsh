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

		local answer
		read -r "answer?create '$target' now? [Y/n] " || return 1

		[[ -z "$answer" || "$answer" == [Yy] ]] || return 1
		mkdir -p -- "$target" || return
	fi

	cd -- "$target"
}

_devdir() {
  _files -W "$HOME/Developer" -/
}
compdef _devdir devdir
