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

# ---- Root check ----
if [ "$(id -u)" -ne 0 ]; then
    echo "This script must be run as root. Use: sudo $0"
    exit 1
fi

# ---- Docker ----
install_docker() {
    if command -v docker &>/dev/null; then
        warn "Docker is already installed: $(docker --version)"
        return
    fi

    info "Installing Docker..."
    apt-get update
    apt-get install -y ca-certificates curl gnupg

    install -m 0755 -d /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
    chmod a+r /etc/apt/keyrings/docker.gpg

    echo \
      "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
      $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
      tee /etc/apt/sources.list.d/docker.list > /dev/null

    apt-get update
    apt-get install -y docker-ce docker-ce-cli containerd.io

    systemctl start docker
    systemctl enable docker

    info "Docker installed: $(docker --version)"
}

# ---- Docker Compose ----
install_docker_compose() {
    if command -v docker-compose &>/dev/null || docker compose version &>/dev/null 2>&1; then
        warn "Docker Compose is already installed: $(docker compose version 2>/dev/null || docker-compose --version)"
        return
    fi

    info "Installing Docker Compose..."
    apt-get update
    apt-get install -y docker-compose-plugin

    info "Docker Compose installed: $(docker compose version)"
}

# ---- Python 3.9+ ----
install_python() {
    if command -v python3 &>/dev/null; then
        PYTHON_VERSION=$(python3 --version | awk '{print $2}')
        MAJOR=$(echo "$PYTHON_VERSION" | cut -d. -f1)
        MINOR=$(echo "$PYTHON_VERSION" | cut -d. -f2)

        if [ "$MAJOR" -gt 3 ] || ([ "$MAJOR" -eq 3 ] && [ "$MINOR" -ge 9 ]); then
            warn "Python is already installed: Python $PYTHON_VERSION"
            return
        fi
    fi

    info "Installing Python 3.9+..."
    apt-get update
    apt-get install -y python3 python3-pip python3-venv

    info "Python installed: $(python3 --version)"
}

# ---- Django ----
VENV_DIR="/opt/django-venv"

install_django() {
    if [ -d "$VENV_DIR" ] && "$VENV_DIR/bin/python" -m django --version &>/dev/null 2>&1; then
        warn "Django is already installed: $($VENV_DIR/bin/python -m django --version) (venv: $VENV_DIR)"
        return
    fi

    info "Creating virtual environment at $VENV_DIR..."
    python3 -m venv "$VENV_DIR"

    info "Installing Django via pip in venv..."
    "$VENV_DIR/bin/pip" install django

    info "Django installed: $($VENV_DIR/bin/python -m django --version) (venv: $VENV_DIR)"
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
