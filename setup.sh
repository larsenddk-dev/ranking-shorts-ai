#!/usr/bin/env bash
# macOS / Linux setup: installs Python 3, ffmpeg, yt-dlp and Pillow, then checks each one.
# Run from this folder:  bash setup.sh
set -u

have() { command -v "$1" >/dev/null 2>&1; }
OS="$(uname -s)"

if [ "$OS" = "Darwin" ]; then
  if ! have brew; then
    echo "Homebrew not found. Install it from https://brew.sh, then run this again."
    exit 1
  fi
  have python3 || brew install python
  have ffmpeg  || brew install ffmpeg
  have yt-dlp  || brew install yt-dlp
elif [ "$OS" = "Linux" ]; then
  if have apt-get; then
    sudo apt-get update
    have python3 || sudo apt-get install -y python3
    have pip3    || sudo apt-get install -y python3-pip
    have ffmpeg  || sudo apt-get install -y ffmpeg
    have yt-dlp  || sudo apt-get install -y yt-dlp || python3 -m pip install --user yt-dlp
  elif have dnf; then
    have python3 || sudo dnf install -y python3 python3-pip
    have ffmpeg  || sudo dnf install -y ffmpeg
    have yt-dlp  || python3 -m pip install --user yt-dlp
  else
    echo "Unknown package manager. Install python3, ffmpeg and yt-dlp yourself, then run this again."
    exit 1
  fi
else
  echo "Unsupported OS: $OS"; exit 1
fi

# Pillow (some systems need --break-system-packages or a venv; try the plain way first)
python3 -m pip install --user --upgrade pillow 2>/dev/null \
  || python3 -m pip install --user --upgrade --break-system-packages pillow

echo
echo "--- check ---"
ok=1
for t in python3 ffmpeg yt-dlp; do
  if have "$t"; then echo "OK   $t"; else echo "FAIL $t"; ok=0; fi
done
if python3 -c "import PIL" 2>/dev/null; then echo "OK   Pillow"; else echo "FAIL Pillow"; ok=0; fi
[ "$ok" = 1 ] && echo && echo "All set. Open this folder in Claude Code and say: make me a ranking video."
echo "Optional: a voice tool such as ElevenLabs. Not needed to run the workflow."
