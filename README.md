# .mac

Dotfiles and easy setup for my personal Mac. **[GNU Stow][stow]** manages symlinks for dotfiles.

## Includes

- Editor and terminal configurations
- Shell customizations
	- Shell prompt with [Starship](https://starship.rs)
	- _fzf_ interactive fuzzy commands
		- `^G` = Interactive _cd_
		- `^T` = File finder
		- `^R` = Command history
	- Navigation conveniences
	- Case-insensitive path completions and globs
	- Tool aliases
- SSH keys automatically load from Keychain on first shell init
- Other configuration and utilities (Java, Git)

## License/Usage

Before executing, please read the contents of _apply.zsh_ first.

```sh
# To apply certain packages (i.e. only git, java, shell) just append those packages to the end of this command
zsh <(curl -fsSL https://raw.githubusercontent.com/ilynxcat/mac/main/apply.zsh)
```

This repository is only maintained for my own personal use. Please don't expect anything to work
nicely on your system.

Feel free to use, remix, and distribute parts of, or the whole of, this config however you see fit. 

[stow]: https://www.gnu.org/software/stow/
