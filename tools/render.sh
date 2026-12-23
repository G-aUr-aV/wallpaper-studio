#!/bin/zsh
# render.sh <wallpaper> <query> <out>, e.g. render.sh monsoon-chai 'q=1' chai.png
W=${0:A:h:h}/wallpapers/$1/scene.html; P=$(mktemp -d)
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless=new --use-angle=metal --allow-file-access-from-files --user-data-dir="$P" --no-first-run --disable-gpu-watchdog --dump-dom "file://${W// /%20}?$2" 2>/dev/null | /usr/bin/python3 -c '
import sys,re,base64
s=sys.stdin.read();m=re.search(r"base64,([A-Za-z0-9+/=]+)",s)
if not m: print(re.sub(r"(?s)<script.*?</script>","",s)[:1500]);sys.exit(1)
open(sys.argv[1],"wb").write(base64.b64decode(m[1]))' "$3"
