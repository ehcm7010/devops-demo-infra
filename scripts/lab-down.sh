#!/usr/bin/env bash
set -euo pipefail
k3d cluster delete demo
k3d cluster list
