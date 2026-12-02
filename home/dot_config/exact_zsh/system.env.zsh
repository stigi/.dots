# Neovim is the editor. Without Neovim (for example on a new Linux machine), use vim.
# git and other tools use $EDITOR; some tools read $VISUAL first.
if (( $+commands[nvim] )); then
  export EDITOR="nvim"
else
  export EDITOR="vim"
fi
export VISUAL="$EDITOR"
