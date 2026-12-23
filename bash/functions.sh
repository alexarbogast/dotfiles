hm-switch() {
  local flake="$HOME/.dotfiles"

  if [[ $# -gt 0 && "$1" != -* ]]; then
    flake+="#$1"
    shift
  fi

  home-manager switch --flake "$flake" "$@"
}

local_aliases() {
  local file="$HOME/.config/bash/local_aliases.sh"

  if [[ ! -f "$file" ]]; then
    mkdir -p "$(dirname "$file")"

    cat > "$file" <<'EOF'
# This script provides a method for sourcing local aliases that are not tracked
# by version control

# =========== Add local (machine dependent) aliases below ===========

EOF
  fi

  nvim "$file"
}

nvim-reset() {
    echo "WARNING: This will remove plugins and data."
    read -p "Continue? [y/N] " confirm

    if [[ "$confirm" == "y" || "$confirm" == "Y" ]]; then
        rm -rf ~/.cache/nvim
        rm -rf ~/.local/state/nvim
        rm -rf ~/.local/share/nvim
        echo "Neovim fully reset."
    else
        echo "Cancelled."
    fi
}

build_compile_commands() {
    cmake -B build . --fresh -DCMAKE_EXPORT_COMPIPLE_COMMANDS=1
    cp ./compile_commands.json .
}
alias bcc=build_compile_commands

git-vim() {
    if [[ $# -ne 1 ]]; then
        echo "Usage: git-vim <repository-url>"
        return 1
    fi

    local repo="$1"
    local tmp_dir

    tmp_dir=$(mktemp -d) || return 1

    # Clean up on exit or interruption.
    trap 'rm -rf "$tmp_dir"' EXIT INT TERM

    echo "Cloning $repo..."
    if ! git clone "$repo" "$tmp_dir/repo"; then
        return 1
    fi

    (
        cd "$tmp_dir/repo" || exit 1
        nvim
    )

    # Cleanup temporary clone.
    rm -rf "$tmp_dir"
    trap - EXIT INT TERM
}
