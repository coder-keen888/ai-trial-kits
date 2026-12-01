#!/usr/bin/env bash
# 下载官方 .deb（校验 sha256）→ 构建 → 启动
set -euo pipefail
cd "$(dirname "$0")"
VERSION=${GENOFFICE_VERSION:-0.13.886}
SHA256=${GENOFFICE_SHA256:-9781c5f38a40464ed6a83c1b5a895e4701df65940162513e4fb55c8eccb199a8}
if [ ! -f genoffice.deb ]; then
  curl -fL --retry 3 -o genoffice.deb "https://github.com/genspark-ai/genoffice/releases/download/v${VERSION}/genoffice_${VERSION}_amd64.deb"
fi
got=$( (sha256sum genoffice.deb 2>/dev/null || shasum -a 256 genoffice.deb) | awk '{print $1}')
[ "$got" = "$SHA256" ] || { echo "sha256 不匹配：$got（换版本请同时设 GENOFFICE_VERSION 和 GENOFFICE_SHA256，值在 GitHub Release 页）"; rm -f genoffice.deb; exit 1; }
[ -f .env ] || cp env.example .env
docker compose up -d --build
port=${WEB_PORT:-6080}
for i in $(seq 1 60); do curl -sf "http://127.0.0.1:$port/vnc.html" >/dev/null && break; sleep 2; done
echo "好了：浏览器打开 http://127.0.0.1:$port/vnc.html?autoconnect=1&resize=scale"
