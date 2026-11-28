#!/bin/bash
cd "$(dirname "$0")"
SRC5110="$HOME/Library/Mobile Documents/com~apple~CloudDocs/University/CUHK ITM MSc/20261_Statistical Analysis (DOTE51101I)"
mkdir -p slides
for f in Lesson1.pdf "Lesson2(1).pdf" Lesson3.pdf Lesson4.pdf Lesson5.pdf Lesson6.pdf Lesson7.pdf Lesson8.pdf "Sample Question-2025.pdf"; do
  if [ -f "$SRC5110/$f" ]; then
    ln -sfn "$SRC5110/$f" "slides/$f"
  fi
done
SRC6756="$HOME/Library/Mobile Documents/com~apple~CloudDocs/University/CUHK ITM MSc/20261_ML_Business (DOTE6756I)"
ln -sfn "$SRC6756/W4/W4.pdf" W4.pdf
ln -sfn "$SRC6756/W5/W5.pdf" W5.pdf
ln -sfn "$SRC6756/W6/W6.pdf" W6.pdf
ln -sfn "$SRC6756/W7/W7-1.pdf" W7-1.pdf
ln -sfn "$SRC6756/W7/W7-2.pdf" W7-2.pdf
ln -sfn "$SRC6756/W8/W8.pdf" W8.pdf
PORT=8765
if lsof -nP -iTCP:"$PORT" -sTCP:LISTEN >/dev/null 2>&1; then
  open "http://127.0.0.1:${PORT}/index.html"
  exit 0
fi
python3 -m http.server "$PORT" >/tmp/dote5110-notes.log 2>&1 &
SERVER_PID=$!
sleep 0.4
open "http://127.0.0.1:${PORT}/index.html"
echo "Revision notes are open. Leave this window open while you revise."
wait "$SERVER_PID"
