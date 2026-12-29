source ~/.antigen.zsh
source ~/.antigenrc
source ~/.custom_functions

bindkey '^[[A' up-line-or-search
bindkey '^[[B' down-line-or-search

# nvm
export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"

# Load nvm from common install locations (standard, Homebrew Apple Silicon/Intel, Arch)
_nvm_loaded=false
for _nvm_sh in \
  "$NVM_DIR/nvm.sh" \
  "/opt/homebrew/opt/nvm/nvm.sh" \
  "/usr/local/opt/nvm/nvm.sh" \
  "/usr/share/nvm/init-nvm.sh"; do
  if [ -s "$_nvm_sh" ]; then
    . "$_nvm_sh"
    _nvm_loaded=true
    break
  fi
done

if [ "$_nvm_loaded" = true ]; then
  for _nvm_comp in \
    "$NVM_DIR/bash_completion" \
    "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm" \
    "/usr/local/opt/nvm/etc/bash_completion.d/nvm"; do
    if [ -s "$_nvm_comp" ]; then
      . "$_nvm_comp"
      break
    fi
  done
fi
unset _nvm_loaded _nvm_sh _nvm_comp

export PATH="$HOME/.local/bin:$PATH"

# start ssh agent (only when keychain is installed, e.g. Linux)
if command -v keychain >/dev/null 2>&1; then
  eval "$(keychain --eval --quiet id_ed25519)"
fi

# opencode
export PATH=$HOME/.opencode/bin:$PATH
