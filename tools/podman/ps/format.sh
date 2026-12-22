#!/bin/bash
set -e

sudo podman ps --all --format "{{.ID}}"
sudo podman ps --all --format "{{.Names}}"
sudo podman ps --all --format "{{.Image}}"
