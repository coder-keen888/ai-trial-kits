#!/usr/bin/env bash
# 一键：拉官方源码 → 生成 .env（随机访问口令）→ 国内源构建 → 启动
set -euo pipefail
cd "$(dirname "$0")"
REF=${BANANA_REF:-f689448}   # 实测版本（2026-11-24 main）；想用最新改成 main
if [ ! -d src ]; then
  git clone https://github.com/Anionex/banana-slides.git src
fi
git -C src fetch -q --depth 50 origin main || true
git -C src checkout -q "$REF"
if [ ! -f .env ]; then
  cp env.example .env
  code=$(python3 -c "import secrets; print(secrets.token_urlsafe(9))")
  sk=$(python3 -c "import secrets; print(secrets.token_hex(24))")
  sed -i.bak -e "s/^ACCESS_CODE=.*/ACCESS_CODE=$code/" -e "s/^SECRET_KEY=.*/SECRET_KEY=$sk/" .env && rm -f .env.bak
  echo "已生成 .env，访问口令：$code"
fi
grep -qE '^DOUBAO_API_KEY=.+' .env || { echo "请先在 .env 里填 DOUBAO_API_KEY，再运行一次 ./setup.sh"; exit 1; }
docker compose up -d --build
port=${WEB_PORT:-3011}
for i in $(seq 1 60); do curl -sf "http://127.0.0.1:$port/health" >/dev/null && break; sleep 2; done
curl -sf "http://127.0.0.1:$port/health" >/dev/null && echo "好了：浏览器打开 http://127.0.0.1:$port ，口令见 .env 里的 ACCESS_CODE" || { echo "后端没起来，看日志：docker compose logs backend"; exit 1; }
