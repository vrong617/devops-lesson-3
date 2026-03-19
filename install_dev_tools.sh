#!/bin/bash

set -e

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

warn() {
    echo -e "${YELLOW}[SKIP]${NC} $1"
}

# ---- Docker ----
install_docker() {
    if command -v docker &>/dev/null; then
        warn "Docker is already installed: $(docker --version)"
        return
    fi

    info "Installing Docker..."
    sudo apt-get update
    sudo apt-get install -y ca-certificates curl gnupg

    sudo install -m 0755 -d /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
    sudo chmod a+r /etc/apt/keyrings/docker.gpg

    echo \
      "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
      $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
      sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

    sudo apt-get update
    sudo apt-get install -y docker-ce docker-ce-cli containerd.io

    sudo systemctl start docker
    sudo systemctl enable docker

    info "Docker installed: $(docker --version)"
}

# ---- Docker Compose ----
install_docker_compose() {
    if command -v docker-compose &>/dev/null || docker compose version &>/dev/null 2>&1; then
        warn "Docker Compose is already installed: $(docker compose version 2>/dev/null || docker-compose --version)"
        return
    fi

    info "Installing Docker Compose..."
    sudo apt-get update
    sudo apt-get install -y docker-compose-plugin

    info "Docker Compose installed: $(docker compose version)"
}

# ---- Python 3.9+ ----
install_python() {
    if command -v python3 &>/dev/null; then
        PYTHON_VERSION=$(python3 --version | awk '{print $2}')
        MAJOR=$(echo "$PYTHON_VERSION" | cut -d. -f1)
        MINOR=$(echo "$PYTHON_VERSION" | cut -d. -f2)

        if [ "$MAJOR" -ge 3 ] && [ "$MINOR" -ge 9 ]; then
            warn "Python is already installed: Python $PYTHON_VERSION"
            return
        fi
    fi

    info "Installing Python 3.9+..."
    sudo apt-get update
    sudo apt-get install -y python3 python3-pip python3-venv

    info "Python installed: $(python3 --version)"
}

# ---- Django ----
install_django() {
    if python3 -m django --version &>/dev/null 2>&1; then
        warn "Django is already installed: $(python3 -m django --version)"
        return
    fi

    info "Installing Django via pip..."
    pip3 install django

    info "Django installed: $(python3 -m django --version)"
}

# ---- Main ----
info "Starting installation of DevOps tools..."
echo "========================================"

install_docker
install_docker_compose
install_python
install_django

echo "========================================"
info "All tools have been installed successfully!"
