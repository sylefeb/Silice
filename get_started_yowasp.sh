#!/bin/bash
echo "--------------------------------------------------------------------"
echo "This script installs all necessary python packages locally"
echo "Requirements: python and pip"
echo ""
echo "Please refer to the script source code to see the list of packages"
echo "--------------------------------------------------------------------"

read -p "Please type 'y' to go ahead, any other key to exit: " -n 1 -r
if [[ ! $REPLY =~ ^[Yy]$ ]]
then
	echo
	echo "Exiting."
	exit
fi

# -------------- python environment -------------------------
mkdir -p "$HOME"/.local/share/silice/
cp tools/setup-python-env.sh "$HOME"/.local/share/silice/
chmod 755 "$HOME"/.local/share/silice/setup-python-env.sh
cp tools/requirements.txt "$HOME"/.local/share/silice/
cp -R tools/yowasp "$HOME"/.local/share/silice/
echo 'silice' >> "$HOME"/.local/share/silice/yowasp/wrappers.txt
chmod +x "$HOME"/.local/share/silice/yowasp/generate_wrappers.sh
cd "$HOME"/.local/share/silice/yowasp ; ./generate_wrappers.sh  "$HOME"/.local/share/silice/ ; rm generate_wrappers.sh wrappers.txt ; cd -

# -------------- activate python environment -------------------------
VENV_DIR="$HOME/.local/share/silice/.venv"
SETUP_SCRIPT="$HOME/.local/share/silice/"
cd "$HOME"/.local/share/silice ; ./setup-python-env.sh ; cd -

# -------------- install yowasp packages -----------------------------
$VENV_DIR/bin/pip install "yowasp-yosys<=0.69"
$VENV_DIR/bin/pip install yowasp-nextpnr-ice40
$VENV_DIR/bin/pip install yowasp-nextpnr-ecp5
$VENV_DIR/bin/pip install yowasp-nextpnr-himbaechel-gowin
$VENV_DIR/bin/pip install yowasp-nextpnr-himbaechel-gatemate
$VENV_DIR/bin/pip install requests
$VENV_DIR/bin/pip install yowasp-silice
$VENV_DIR/bin/pip install yowasp-silixel

# -------------- produce a python script for openFPGAloader  ---------------------------
cat << EOF > ~/.local/share/silice/yowasp/openFPGALoader
#!$HOME/.local/share/silice/.venv/bin/python3
import yowasp_silice
import sys
if len(sys.argv) < 4:
  sys.exit("Error: -b <board> <bitstream file> is expected")
yowasp_silice.serve_openFPGALoader(sys.argv[2],sys.argv[3])
EOF
chmod +x ~/.local/share/silice/yowasp/openFPGALoader

# -------------- silice tool chain ---------------------------
mkdir -p "$HOME"/.local/share/silice/bin
cp bin/silice-make.sh "$HOME"/.local/share/silice/bin/
cp bin/silice-make.py "$HOME"/.local/share/silice/bin/
cp bin/report-cycles.py "$HOME"/.local/share/silice/bin/
chmod +x "$HOME"/.local/share/silice/bin/silice-make.sh
chmod +x "$HOME"/.local/share/silice/bin/silice-make.py
chmod +x "$HOME"/.local/share/silice/bin/report-cycles.py

# -------------- silice framework ---------------------------
cp -R projects ~/.local/share/silice/
cp -R frameworks ~/.local/share/silice/
mkdir -p ~/.local/share/silice/src/libs
cp -R src/libs/LibSL-small ~/.local/share/silice/src/libs

# -------------- paths  ---------------------------
echo 'export PATH=$PATH:~/.local/share/silice/yowasp/' >> ~/.bashrc
echo 'export PATH=$PATH:~/.local/share/silice/bin/' >> ~/.bashrc
