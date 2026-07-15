#!/bin/bash

# --- ClusterDash Offline Packager (Rocky Linux 9.6 Edition) ---
# Run this script on an INTERNET-CONNECTED Rocky Linux 9.6 machine.

clear
echo -e "\033[1;35m========================================================\033[0m"
echo -e "\033[1;36m   ClusterDash - OFFLINE PACKAGER (Rocky Linux 9.6)     \033[0m"
echo -e "\033[1;35m========================================================\033[0m"
echo ""

WHEELS_DIR="./offline-assets/wheels"
rm -rf "$WHEELS_DIR"
mkdir -p "$WHEELS_DIR"

echo -e "\033[1;33m[1/4] Downloading Linux x86_64 wheels for Backend (Python 3.9/Rocky Linux 9.6)...\033[0m"
# Download wheels for CPython 3.9 Linux x86_64 (including greenlet dependency)
python3 -m pip download -r backend/requirements.txt \
  --python-version "3.9" \
  --platform "manylinux2014_x86_64" \
  --platform "manylinux_2_17_x86_64" \
  --implementation "cp" \
  --abi "cp39" \
  --only-binary=:all: \
  -d "$WHEELS_DIR"

echo -e "\033[1;33m[2/4] Downloading Linux x86_64 wheels for Worker (Python 3.9/Rocky Linux 9.6)...\033[0m"
python3 -m pip download -r worker/requirements.txt \
  --python-version "3.9" \
  --platform "manylinux2014_x86_64" \
  --platform "manylinux_2_17_x86_64" \
  --implementation "cp" \
  --abi "cp39" \
  --only-binary=:all: \
  -d "$WHEELS_DIR"

echo -e "\033[1;33m[3/4] Downloading core Python packaging utilities (pip, setuptools, wheel)...\033[0m"
python3 -m pip download pip setuptools wheel -d "$WHEELS_DIR"

echo -e "\033[1;33m[4/4] Compiling static Frontend dashboard (Next.js export)... \033[0m"
cd frontend
if [ ! -d "node_modules" ]; then
    echo "Installing frontend Node.js dependencies..."
    npm install
fi
echo "Running Next.js static build export..."
npm run build
cd ..

echo -e "\033[1;32m[✔] All Rocky Linux 9.6 Python wheels downloaded and Frontend statically exported!\033[0m"
echo ""
echo -e "\033[1;32m========================================================\033[0m"
echo -e "\033[1;32m[✔] Packaging Completed Successfully!\033[0m"
echo -e "\033[1;37mNext Steps:\033[0m"
echo -e "1. Copy the entire 'linux-drop' folder to a USB drive."
echo -e "2. Transfer it to your offline Rocky Linux 9.6 machine."
echo -e "3. Start the Manager using ./start-offline-manager.sh."
echo -e "4. Run the Worker using worker/run-worker.sh."
echo -e "\033[1;35m========================================================\033[0m"
echo ""
