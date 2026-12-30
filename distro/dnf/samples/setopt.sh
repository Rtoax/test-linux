#!/bin/bash
set -e

sudo dnf install --setopt tsflags=test -y xorg-x11-server-Xwayland
