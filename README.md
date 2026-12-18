![Ranking Shorts AI](images/banner.png)

# Ranking Shorts AI

Make vertical ranking videos with Claude: it finds viral clips, checks them, writes the labels, builds the video, and reads your results. You say yes or no.

![The six steps](images/six-steps.png)

![Hours of editing vs one sentence](images/hours-vs-one-sentence.png)

## Get started

![One setup script for Windows, Mac and Linux](images/one-setup-script.png)

1. Install the free tools with one script:
   - **Windows:** `powershell -ExecutionPolicy Bypass -File setup.ps1`
   - **macOS / Linux:** `bash setup.sh`
2. Open this folder in Claude Code.
3. Say: **make me a ranking video about \<your trend\>.**

![You approve each step](images/you-approve.png)

You need Claude Code (paid plan). Everything else is installed by the setup script and is free. A voice tool such as ElevenLabs is optional: without it, use your own voice or captions only.

## What is in here

| File | What it is |
|---|---|
| `CLAUDE.md` | Instructions Claude follows in this folder |
| `rules.md` | Your own rules (empty on purpose, write yours) |
| `build.py` | Builds the video from `clips.json` |
| `examples/clips.example.json` | Template for `clips.json` |
| `setup.ps1`, `setup.sh` | Installers for Windows and macOS/Linux |

## Honest notes

- The clips you use belong to other people. Copyright claims can happen; know the rules of your platform.
- Results vary a lot. This workflow makes videos faster; it does not promise views.
- `build.py` is a simple starting point (title band, numbered list, labels). Ask Claude to add voice, captions and effects.

## How it looks

| | |
|---|---|
| ![Six steps](screenshots/1-six-steps.png) | ![First prompt](screenshots/2-first-prompt.png) |
| ![Check every frame](screenshots/3-check-every-frame.png) | ![Lines prompt](screenshots/4-lines-prompt.png) |
| ![Measure](screenshots/5-measure.png) | |
