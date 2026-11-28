#!/bin/bash
cd "$(dirname "$0")"
SRC="$HOME/Library/Mobile Documents/com~apple~CloudDocs/University/CUHK ITM MSc/20261_Statistical Analysis (DOTE51101I)"
mkdir -p slides
for f in Lesson1.pdf "Lesson2(1).pdf" Lesson3.pdf Lesson4.pdf Lesson5.pdf Lesson6.pdf Lesson7.pdf Lesson8.pdf; do
  if [ -f "$SRC/$f" ]; then
    ln -sfn "$SRC/$f" "slides/$f"
  fi
done
PORT=8765
if lsof -nP -iTCP:"$PORT" -sTCP:LISTEN >/dev/null 2>&1; then
  open "http://127.0.0.1:${PORT}/revision.html"
  exit 0
fi
python3 -m http.server "$PORT" >/tmp/dote5110-notes.log 2>&1 &
SERVER_PID=$!
sleep 0.4
open "http://127.0.0.1:${PORT}/revision.html"
echo "DOTE 5110 notes are open. Leave this window open while you revise."
wait "$SERVER_PID"
