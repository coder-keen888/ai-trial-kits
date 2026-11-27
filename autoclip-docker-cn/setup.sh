#!/usr/bin/env bash
# AutoClip v1.6.1 国内一键部署：拉源码 → 构建 → 启动 → 预装语音转写和人物识别组件
# 用法：./setup.sh          （可重复执行，已完成的步骤会跳过）
set -euo pipefail
cd "$(dirname "$0")"

VERSION=v1.6.1
REPO=https://github.com/zhouxiaoka/autoclip.git
WEB_PORT="${AUTOCLIP_WEB_PORT:-13000}"
WHISPER_MODEL="${AUTOCLIP_WHISPER_MODEL:-base}"

say() { printf '\n==> %s\n' "$*"; }
die() { printf '\n[失败] %s\n' "$*" >&2; exit 1; }

command -v docker >/dev/null || die "没找到 docker，请先安装 Docker Desktop（Mac/Windows）或 Docker Engine（Linux）"
docker compose version >/dev/null 2>&1 || die "需要 Docker Compose v2（能执行 docker compose 命令）"
docker info >/dev/null 2>&1 || die "Docker 没在运行，先把 Docker 打开"

# 1. 源码（固定在实测过的 v1.6.1）
if [ ! -d src ]; then
  say "下载 AutoClip $VERSION 源码"
  git clone --depth 1 --branch "$VERSION" "$REPO" src
fi

# 2. key 文件
if [ ! -f autoclip.env ]; then
  cp autoclip.env.example autoclip.env
  chmod 600 autoclip.env
  say "已生成 autoclip.env：key 可以现在填进去，也可以稍后在网页「设置」里填"
fi

# 3. 构建并启动
say "构建镜像（第一次 5~15 分钟，看网速）"
docker compose build autoclip
say "启动服务"
docker compose up -d

wait_healthy() {
  local s=starting
  for _ in $(seq 1 60); do
    s=$(docker inspect -f '{{.State.Health.Status}}' "$(docker compose ps -q autoclip)" 2>/dev/null || echo starting)
    [ "$s" = healthy ] && return 0
    sleep 5
  done
  die "后端 5 分钟内没起来，看日志：docker compose logs autoclip"
}
say "等后端就绪"
wait_healthy

# 4. 预装两个本地组件。
#    v1.6.1 在 Docker 里从网页点「安装」会静默失败（pip 秒退、界面不提示），
#    但在容器里直接调用同一个安装函数是成功的，所以这里替你装好。
app_py() { docker compose exec -T -w /app autoclip python -c "$1" 2>&1 | grep -v -E '^(--- )?Logging error|^Traceback|^  File|^    |^[A-Za-z]*Error: |^Call stack|^Message: |^Arguments: ' || true; }

say "安装语音转写组件 faster-whisper（约 220MB）"
app_py "
from backend.services import whisper_runtime as w
if not w.is_installed(): w._do_install(None)
print('语音转写组件:', '已安装' if w.is_installed() else '失败')
"
say "安装人物识别组件 opencv（竖屏跟拍说话人用）"
app_py "
from backend.services.studio import framing as f
if not f.is_installed(): f._do_install(None)
print('人物识别组件:', '已安装' if f.is_installed() else '失败')
"

say "重启服务，让组件生效"
docker compose restart autoclip celery-worker >/dev/null
wait_healthy

# 5. 下载语音识别模型（默认 base，约 145MB；会自动选 hf-mirror 等国内能连的源）
say "下载语音识别模型 $WHISPER_MODEL"
docker compose exec -T autoclip curl -fsS -X POST http://localhost:8000/api/v1/whisper-models/download \
  -H 'Content-Type: application/json' -d "{\"model\":\"$WHISPER_MODEL\"}" >/dev/null \
  || die "模型下载请求失败，可以稍后在网页「设置 → 语音识别」里点下载"
for _ in $(seq 1 120); do
  st=$(docker compose exec -T autoclip curl -fsS "http://localhost:8000/api/v1/whisper-models/$WHISPER_MODEL/status" 2>/dev/null || true)
  case "$st" in *'"downloaded"'*|*'"installed"'*) echo "模型已就绪"; break ;; esac
  sleep 5
done

cat <<MSG

完成。打开 http://127.0.0.1:$WEB_PORT
- 还没填 key 的话：网页右上「设置」里选服务商、填 key
- 第一次处理长视频，先勾「只处理前 30 分钟」试一遍
- 停止：docker compose stop      彻底删除（含所有数据）：docker compose down -v
MSG
