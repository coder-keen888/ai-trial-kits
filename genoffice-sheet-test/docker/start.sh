#!/bin/bash
set -u
CONF="$HOME/.config/GenOffice"
mkdir -p "$CONF" && chmod 700 "$CONF"
# 使用统计：官方默认开启且首次启动就会发；这里在首次启动前写成关闭
[ -f "$CONF/app-settings.json" ] || echo '{"analyticsEnabled": false}' > "$CONF/app-settings.json"
# 可选：用环境变量里的豆包 key 预配 AI（写进应用自己的设置文件，权限 0600）；不填就在界面里登录 Genspark 或自己填
if [ ! -f "$CONF/ai-settings.json" ] && [ -n "${DOUBAO_API_KEY:-}" ]; then
  python3 - <<'PY'
import json, os
p = os.path.expanduser("~/.config/GenOffice/ai-settings.json")
s = {"provider": "doubao",
     "providers": {"doubao": {"apiKey": os.environ["DOUBAO_API_KEY"], "model": os.environ.get("DOUBAO_MODEL") or "doubao-seed-2-1-pro-260628"}},
     "gskToolsEnabled": False}
fd = os.open(p, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
with os.fdopen(fd, "w") as f: json.dump(s, f)
PY
fi
Xvfb :1 -screen 0 1600x1000x24 -nolisten tcp >/tmp/xvfb.log 2>&1 &
sleep 1
fluxbox >/tmp/fluxbox.log 2>&1 &
x11vnc -display :1 -localhost -nopw -forever -shared -rfbport 5900 -quiet >/tmp/x11vnc.log 2>&1 &
websockify --web /usr/share/novnc 6080 localhost:5900 >/tmp/novnc.log 2>&1 &
sleep 1
while true; do
  /opt/GenOffice/genoffice --no-sandbox >/tmp/genoffice.log 2>&1
  sleep 3
done
