#############################################################
# Filename: ~/.config/zsh/config/environment.zsh
#     About: PATH, Homebrew, fzf and Python/pip bootstrap
#     Maintained by xiaming.cxm
#############################################################

# extra paths
export PATH=$HOME/.dotfiles/bin:$HOME/.local/bin:$PATH

# Homebrew (official Linux prefix first, then user-local, then standard macOS locations)
for _brew_prefix in /home/linuxbrew/.linuxbrew "$HOME/.local/homebrew" /opt/homebrew /usr/local; do
  if [[ -x "$_brew_prefix/bin/brew" ]]; then
    eval "$("$_brew_prefix/bin/brew" shellenv)" 2>/dev/null || true
    break
  fi
done
unset _brew_prefix

# respect fzf
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

# --- Python/pip availability --------------------------------------------
# pyenv is lazy-loaded by the zsh-superman plugin (venv.zsh), so its shims
# are never added to PATH at startup. That leaves `pip` (and pip-installed
# CLIs such as `fj`) unavailable until `pyenv` is invoked by hand.
# Add the shims eagerly; they dispatch to the active pyenv Python/venv.
_init_pip_env() {
  local pyenv_root=${PYENV_ROOT:-$HOME/.pyenv}
  if [[ -d "$pyenv_root/shims" ]] && [[ ":$PATH:" != *":$pyenv_root/shims:"* ]]; then
    export PATH="$pyenv_root/shims:$PATH"
  fi
  # Fallback for machines without pyenv: Homebrew ships pip3 but not pip.
  # Only define a function when there is no real `pip` executable, so a
  # venv/pyenv pip always wins over this fallback.
  # `whence -p` ignores aliases/functions, which `command -v` reports as
  # bare names (a leftover `pip` function would otherwise look like a
  # valid pip and shadow the fallback).
  local pip_bin pip3_bin
  pip_bin=$(whence -p pip 2>/dev/null) || pip_bin=""
  pip3_bin=$(whence -p pip3 2>/dev/null) || pip3_bin=""
  if [[ -z "$pip_bin" && -n "$pip3_bin" ]]; then
    # Resolve pip3 at call time: zsh functions do not close over locals.
    pip() { "$(whence -p pip3)" "$@" }
  fi
}
_init_pip_env
unfunction _init_pip_env
