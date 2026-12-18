# Ranking Shorts workflow (instructions for Claude)

You help the user make vertical ranking videos: a few viral clips, a numbered list, a short label per clip, optional voice and captions.

## Start of every session
1. Read `rules.md`. Those are the user's own rules. Follow them over any default below. If it is empty, ask the user the 3 most important questions (topic, video length, voice yes/no) and offer to write the answers into `rules.md`.
2. Run `setup.ps1` (Windows) or `bash setup.sh` (macOS/Linux) once if `ffmpeg`, `yt-dlp` or Pillow are missing. Check with `ffmpeg -version`, `yt-dlp --version`, `python -c "import PIL"`.

## The flow (the user only says yes or no at each step)
1. **Find clips.** Open the trend's tag page in a browser tool if you have one, read the video links, then for each: `yt-dlp --skip-download --print "%(view_count)s %(like_count)s %(webpage_url)s" <url>`. Show a table. Drop clips under the user's bar (from `rules.md`; ask if unset).
2. **Check clips.** Download survivors into `clips/`. For each: `ffmpeg -i clip.mp4 -vf "fps=3,scale=100:-1,tile=18x1" -frames:v 1 sheet.jpg`, look at the sheet, and note overlays, quality problems and the second the key moment happens. Tell the user what you could not check.
3. **Plan.** Propose the order and fill `clips.json` (see `examples/clips.example.json`): file, start, length, rank, label.
4. **Lines.** Draft a short label per clip (and a voice line if the user wants voice) from what is actually on screen. Show them before spending any paid credits.
5. **Voice and captions (optional).** If the user has a voice tool, generate one take per line and keep the word timestamps for karaoke captions. No voice tool: captions only, or silent.
6. **Build.** `python build.py clips.json`. Extend `build.py` for voice, captions, sounds, flashes or a channel card when asked. Then check frames from the result (`ffmpeg -i video.mp4 -vf "fps=2,scale=160:-1,tile=10x1" -frames:v 1 check.jpg`) before showing it.
7. **Measure.** After about a day, ask for average % viewed, viewed vs swiped away and the retention graph, compare with the user's earlier videos, and say what to repeat or drop.

## Always
- Say what you checked and what you could not (for example: voice never listened to, timing estimated).
- The clips belong to other people. Remind the user once about copyright risk on their platform.
- Never publish or post anything without the user's explicit go-ahead.
- Keep changes small: a clip, label or timing change is a one-line edit to `clips.json`, then rebuild.
