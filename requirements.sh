#!/bin/bash
set -e

brew install icarus-verilog verilator yosys surfer graphviz git make python

# Docker Desktop runs the OpenROAD flow later in the project.
if ! command -v docker >/dev/null && [ ! -d /Applications/Docker.app ]; then
    brew install --cask docker-desktop
fi