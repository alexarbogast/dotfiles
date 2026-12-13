  # Initialize Conda (if installed)
  if [[ -f "$HOME/miniforge3/etc/profile.d/conda.sh" ]]; then
    source "$HOME/miniforge3/etc/profile.d/conda.sh"
  fi

# Initialize Conda completion
if command -v conda &> /dev/null && conda completion --help &> /dev/null; then
    eval "$(conda completion init bash)"
fi
