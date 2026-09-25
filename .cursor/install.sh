#!/usr/bin/env bash
# Idempotent environment bootstrap for the Gollum wiki.
set -euo pipefail

GOLLUM_VERSION="6.1.0"

# System packages required for Ruby and Gollum's native gem extensions
# (rugged -> cmake/libssl, charlock_holmes/nokogiri -> libicu). apt-get
# install is idempotent, so this is safe to run repeatedly.
export DEBIAN_FRONTEND=noninteractive
sudo apt-get update -qq
sudo apt-get install -y --no-install-recommends \
  ruby ruby-dev make cmake pkg-config \
  zlib1g-dev libicu-dev libssl-dev build-essential git

# Skip rdoc/ri generation to keep gem installs fast and deterministic.
echo "gem: --no-document" | sudo tee /etc/gemrc >/dev/null

# Install Gollum only when the pinned version is missing.
if ! gem list -i gollum -v "${GOLLUM_VERSION}" >/dev/null 2>&1; then
  sudo gem install gollum -v "${GOLLUM_VERSION}"
fi

echo "Gollum $(gollum --version) ready."
