#!/bin/bash
set -e

bare_install() {
	sudo dnf install nodejs npm --allowerasing -y

	sudo npm install -g @openai/codex

	codex --version
}
