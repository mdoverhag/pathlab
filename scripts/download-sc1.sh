#!/bin/bash

# Download StarCraft 1 maps and scenarios from Moving AI Lab
# https://movingai.com/benchmarks/

set -e

RESOURCES_DIR="$(dirname "$0")/../resources/sc1"
BASE_URL="https://movingai.com/benchmarks/sc1"

mkdir -p "$RESOURCES_DIR"
cd "$RESOURCES_DIR"

echo "Downloading SC1 maps..."
curl -O "$BASE_URL/sc1-map.zip"
unzip -o sc1-map.zip
rm sc1-map.zip

echo "Downloading SC1 scenarios..."
curl -O "$BASE_URL/sc1-scen.zip"
unzip -o sc1-scen.zip
rm sc1-scen.zip

echo "Done. Maps and scenarios in: $RESOURCES_DIR"
ls -la
