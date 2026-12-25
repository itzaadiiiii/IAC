#!/bin/bash
set -euo pipefail

ZIP_URL="https://www.tooplate.com/zip-templates/2166_ivory_flow.zip"
ZIP_FILE="2166_ivory_flow.zip"
EXTRACT_DIR="2166_ivory_flow"

sudo apt-get update -y
sudo apt-get install -y unzip curl

curl -fsSL "$ZIP_URL" -o "$ZIP_FILE"
unzip -qo "$ZIP_FILE" -d "$EXTRACT_DIR"
rm -f "$ZIP_FILE"

# If the archive has a single top-level folder, copy its contents; otherwise copy directly
TOP_DIR=$(find "$EXTRACT_DIR" -mindepth 1 -maxdepth 1 -type d | head -n1 || true)
sudo mkdir -p /var/www/html
if [ -n "$TOP_DIR" ]; then
  sudo cp -r "$TOP_DIR"/* /var/www/html/
else
  sudo cp -r "$EXTRACT_DIR"/* /var/www/html/
fi

rm -rf "$EXTRACT_DIR"