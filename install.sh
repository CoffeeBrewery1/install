#!/usr/bin/env bash
set -euo pipefail

BOLD="\033[1m"
BLUE="\033[1;34m"
RESET="\033[0m"

ohai() {
  printf "${BLUE}==>${RESET} ${BOLD}%s${RESET}\n" "$1"
}

OS="$(uname -s)"
ARCH="$(uname -m)"

if [[ "$OS" == "Darwin" ]]; then
  if [[ "$ARCH" == "arm64" ]]; then
    COFFEE_PREFIX="/opt/coffeebrewery"
  else
    COFFEE_PREFIX="/usr/local/coffeebrewery"
  fi
else
  COFFEE_PREFIX="$HOME/.coffeebrewery"
fi

ohai "Installing CoffeeBrewery to ${COFFEE_PREFIX}..."

if [[ "$OS" == "Darwin" ]] && [[ ! -w "$(dirname "$COFFEE_PREFIX")" ]]; then
  sudo mkdir -p "$COFFEE_PREFIX"
  sudo chown -R "$(whoami)":staff "$COFFEE_PREFIX"
else
  mkdir -p "$COFFEE_PREFIX"
fi

mkdir -p "${COFFEE_PREFIX}/bin" \
         "${COFFEE_PREFIX}/Cellar" \
         "${COFFEE_PREFIX}/Caskroom" \
         "${COFFEE_PREFIX}/Library/Taps/coffeebrewery"

ohai "Cloning CoffeeBrewery CLI from GitLab..."
if [[ -d "${COFFEE_PREFIX}/Library/Coffee/.git" ]]; then
  git -C "${COFFEE_PREFIX}/Library/Coffee" pull --ff-only
else
  git clone https://gitlab.com "${COFFEE_PREFIX}/Library/Coffee"
fi

ohai "Setting up isolated Python virtual environment..."
python3 -m venv "${COFFEE_PREFIX}/Library/venv"
"${COFFEE_PREFIX}/Library/venv/bin/pip" install --quiet --upgrade pip
"${COFFEE_PREFIX}/Library/venv/bin/pip" install --quiet -e "${COFFEE_PREFIX}/Library/Coffee"
ln -sf "${COFFEE_PREFIX}/Library/venv/bin/coffee" "${COFFEE_PREFIX}/bin/coffee"

ohai "Tapping CoffeeBrewery/coffeebrewery-core and coffeebrewery-cask..."
"${COFFEE_PREFIX}/bin/coffee" tap CoffeeBrewery/coffeebrewery-core https://github.com/CoffeeBrewery1/coffeebrewery-core.git
if [[ "$OS" == "Darwin" ]]; then
  "${COFFEE_PREFIX}/bin/coffee" tap CoffeeBrewery/coffeebrewery-cask https://github.com/CoffeeBrewery1/coffeebrewery-cask.git
fi

ohai "Installation successful!"
echo "Add CoffeeBrewery to your PATH by running:"
echo "  echo 'export PATH=\"${COFFEE_PREFIX}/bin:\$PATH\"' >> ~/.bashrc && source ~/.bashrc"
echo "Run 'coffee doctor' to verify your setup."
