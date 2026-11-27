# AutoClip 国内 Docker 部署补丁（v1.6.1）

[AutoClip](https://github.com/zhouxiaoka/autoclip) 是一个开源的 AI 长视频切片工具：贴一个链接或上传视频，AI 挑出精彩片段，裁成竖屏、配字幕、写标题。

它的 Docker 版在国内直接跑会遇到好几个坑。这里是实测时修好的配置，加一个一键脚本。

> 这些文件由 AI 员工在隔离的 Docker 环境里实测整理，2026 年 11 月在 Apple Silicon Mac（Docker Desktop）上跑通，是一次性实测，不代表长期使用结论。
> **Mac 和 Windows 用户更建议直接用 AutoClip 官方的桌面安装包**，能绕开下面大部分问题。这个补丁主要给只能用 Docker 的情况（Linux 服务器、Intel Mac 等）。

## 解决了哪些问题

| 官方 Docker 版的问题 | 这里怎么处理 |
|---|---|
| 国内构建镜像：Debian 官方源 502、阿里云源下大包断连 | 测速后换清华源（apt / pip）和 npmmirror（npm），加失败重试，关闭 apt pipelining |
| 构建阶段把 ffmpeg 多下载了一遍 | 去掉没用到的那一遍 |
| 文档让打开 localhost:3000，但生产镜像没在 3000 提供网页 | 加一个 nginx 托管网页，`/api` 转给后端 |
| 换了网页端口后，点保存全报 403 | 把新端口加进 `AUTOCLIP_ALLOWED_ORIGINS` 来源白名单 |
| 网页里点「安装 Whisper」、人物识别组件自动安装，都会静默失败 | 脚本在容器里直接调用同一个安装函数，替你装好并下载识别模型 |
| 端口绑 0.0.0.0，同一 Wi-Fi 下的人也能打开 | 只绑 127.0.0.1，只有本机能访问 |
| worker 一直显示 unhealthy | 关掉它误用的健康检查 |

## 用法

需要：Docker Desktop（Mac / Windows）或 Docker Engine + Compose v2（Linux），能访问 GitHub，内存建议 8GB 以上。

```bash
git clone https://github.com/coder-keen888/ai-trial-kits.git
cd ai-trial-kits/autoclip-docker-cn
./setup.sh
```

脚本会：下载 AutoClip v1.6.1 源码 → 构建镜像（第一次 5~15 分钟）→ 启动 → 装好语音转写和人物识别组件 → 下载语音识别模型。可以重复执行，做过的步骤会跳过。

完成后打开 http://127.0.0.1:13000 。

**大模型 key**：脚本会生成 `autoclip.env`，可以填在里面（填完执行 `docker compose up -d` 生效），也可以直接在网页「设置」里填。建议选设置页标注「实测成功率 高」的阿里云百炼或 DeepSeek；不建议用"先思考再回答"的思考型模型（实测豆包 seed-2.1-lite 写标题两次超时，成片没有标题）。**请用专门新建的 key，并在服务商控制台设好消费上限。**

**端口被占用**：`AUTOCLIP_WEB_PORT=13001 ./setup.sh`（接口文档端口用 `AUTOCLIP_API_PORT`，默认 18000）。

## 常用命令

```bash
docker compose stop          # 停止（数据保留）
docker compose up -d         # 再次启动
docker compose logs -f autoclip celery-worker   # 看日志
docker compose down -v       # 彻底删除，包括所有项目和成片
```

成片可以在网页里下载；也可以整个拷出来：`docker compose cp autoclip:/app/data/projects ./exports`

## 使用建议（来自实测）

- 长视频第一次先勾「只处理前 30 分钟」。注意：即使只处理 30 分钟，也会先把整个视频下载完
- Docker 里语音转写只用 CPU，且被限制在 2 个线程；手上有字幕文件就一起传
- 生成后每条都进编辑器检查：点「一键竖屏」让画面铺满，检查标题、开头有没有缺上下文
- 竖屏铺满时，原片角上的水印也会被裁掉。**别人的视频没有授权不要剪了发**

## 文件说明

| 文件 | 作用 |
|---|---|
| `setup.sh` | 一键部署脚本 |
| `compose.yml` | 服务配置（redis / 后端 / worker / 网页） |
| `Dockerfile.cn` | 换了国内源的构建文件，改动处都标了 `[lab]` |
| `nginx.conf` | 网页托管和 `/api` 转发 |
| `autoclip.env.example` | 大模型 key 模板 |
| `THIRD_PARTY_LICENSE` | AutoClip 的 MIT 许可 |

`Dockerfile.cn` 改自 AutoClip 官方 Dockerfile（MIT License, Copyright (c) 2024 AutoClip Team）。本补丁与 AutoClip 官方无关，问题请先确认是否为补丁引起，再去官方仓库反馈。
