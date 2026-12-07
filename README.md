# Set up Ghostty and zsh on a Mac

This repo carries Drew's Ghostty settings and shaders, plus the portable part of his zsh setup. On the work Mac, use the existing GitHub credentials if they can read `DrewHoo/ghostty-config`. If access fails, ask Drew to authorize access to the private repo before continuing.

## 1. Install the dependencies

Check what's installed first. With Homebrew, use `brew install --cask ghostty` for Ghostty and `brew install fnm direnv` for the zsh integrations. Use Ghostty 1.4.0 or newer. If the Mac uses managed app installs, use its approved install source.

Keep the existing Oh My Zsh installation if present. Otherwise install it without running its installer, which can replace `.zshrc`:

```sh
git clone https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
```

## 2. Set up Ghostty

```sh
ghostty_dir="${XDG_CONFIG_HOME:-$HOME/.config}/ghostty"
mkdir -p "$(dirname "$ghostty_dir")"
gh repo clone DrewHoo/ghostty-config "$ghostty_dir"
```

If that directory already contains this repo, reuse it. If it contains other files, inspect them and move the directory to a uniquely named backup before cloning. Check `~/Library/Application Support/com.mitchellh.ghostty/` for a nonempty `config.ghostty` or `config`, too. That location may override settings from the clone. Preserve any local settings Drew still needs and resolve conflicting values with him if the intended behavior isn't clear.

The checked-in `config` enables three shaders. `shaders/bettercrt.glsl` carries a noncommercial license notice. If that shader isn't appropriate for the work Mac, comment out its `custom-shader` line there and report the change. The other two can still load.

For a standard app install, verify with:

```sh
/Applications/Ghostty.app/Contents/MacOS/ghostty +validate-config
/Applications/Ghostty.app/Contents/MacOS/ghostty +show-config
```

Confirm `Catppuccin Mocha` and the intended shader paths in the output. Open Ghostty or reload its config with Cmd+Shift+Comma. The command-finished alerts need macOS notification permission.

## 3. Set up zsh

Check where interactive zsh reads its startup file. It defaults to `~/.zshrc`; an existing `ZDOTDIR` can change it. The commands below use the default.

On a fresh setup, link the repo's shell config:

```sh
ln -s "$ghostty_dir/zsh/.zshrc" "$HOME/.zshrc"
```

If `.zshrc` already exists and is not already linked or sourcing the repo file, back it up before editing. Preserve the work Mac's local settings. Source `"$ghostty_dir/zsh/.zshrc"` from the existing file using the actual checkout path, and reconcile any duplicate Oh My Zsh initialization, prompt, or `fnm` and `direnv` hooks. Keep the Mac's existing `.zprofile`.

The shared config uses the `robbyrussell` prompt, the `git` and `direnv` plugins, `fnm` directory switching, and Drew's `python`, `pip`, and `grab` shortcuts. It leaves Python package paths, language runtimes, and project-specific prompt hooks to each machine.

```sh
/bin/zsh -n "$HOME/.zshrc"
/bin/zsh -lic 'print -r -- "$ZSH_THEME"; whence grab fnm direnv; alias python pip'
```

Confirm the new shell starts without errors, prints `robbyrussell`, and shows the expected commands and aliases. If the Mac uses a custom `ZDOTDIR`, syntax-check the startup file you actually edited. Report what you installed, any backups or local changes, and anything that still needs Drew's input.

For future updates, run `git -C "$ghostty_dir" pull --ff-only`, then reload Ghostty and open a new shell.
