# banana-slides（蕉幻）国内 Docker 配置：豆包直连 + 只允许本机访问

[banana-slides](https://github.com/Anionex/banana-slides) 是一个开源的 AI PPT 生成工具：一句话、大纲或文档 → 自动出整套幻灯片，还能用一句话或框选区域修改。

它主推谷歌的生图模型。这里是用**豆包（火山方舟）**跑通的配置，国内直连。

> 2026 年 11 月在 Apple Silicon Mac（Docker Desktop）上实测跑通，是一次性实测，不代表长期使用结论。
> 不想折腾 Docker 的，可以看官方 README 里的其他安装方式。

## 和官方配置的区别

| 官方默认 | 这里 |
|---|---|
| 网页和后端端口绑 0.0.0.0，且**默认不设访问口令**：同一 Wi-Fi 下的人能打开，用你的 key 生成 PPT | 网页只绑 127.0.0.1，后端不对外开端口；`setup.sh` 自动生成随机访问口令 |
| 多开一个 1455 端口（OpenAI 授权回调） | 用豆包用不到，去掉了 |
| `CORS_ORIGINS=*` | 只放行本机网页地址 |
| 文档里的豆包模型名有的已过期 | 换成实测能用的型号，另附 `check_models.sh` 查你的 key 现在能用哪个 |

构建用的国内源（清华 apt/pypi、npmmirror）是官方 Dockerfile 自带的参数，这里只是填上。实测一次构建成功，约 5 分半。

## 用法

需要：Docker Desktop（或 Linux 上的 Docker），一个火山方舟的**普通** API Key（不是 Agent/Coding Plan 专属 Key），并在控制台「开通管理」里开通豆包的文字模型和生图模型。

```bash
git clone https://github.com/coder-keen888/ai-trial-kits.git
cd ai-trial-kits/banana-slides-doubao
./setup.sh                 # 第一次：拉源码、生成 .env 和访问口令，然后提示你填 key
# 打开 .env，填 DOUBAO_API_KEY
./check_models.sh          # 可选：看你的 key 能调哪个生图模型（每个能用的会真实生成 1 张图）
./setup.sh                 # 第二次：构建并启动
```

浏览器打开 http://127.0.0.1:3011 ，输入 `.env` 里的 `ACCESS_CODE`。

想换端口：`WEB_PORT=18011 ./setup.sh`，同时把 `.env` 里 `CORS_ORIGINS` 的端口改成一样的。

停止：`docker compose down`；连数据一起删：`docker compose down -v`。

## 生图模型怎么选

- **别用 Seedream 4.0**：实测它会把预设风格说明里的"Roboto Bold""思源黑体 Heavy"、色号当成正文画到页面上，数字也会画错
- 实测 `doubao-seedream-5-0-flash-260915` 效果好：中文清楚，给的数字都画对了，16 页 22 秒，按第三方标价每张约 0.018 美元（以火山账单为准）
- 火山方舟的型号会更新，控制台显示"已开通"不代表你的 key 一定调得到（我遇到过 404），以 `check_models.sh` 的结果为准

## 用之前要知道

- "一句话生成"会自己编数据（增长率、活动场次、拉新人数……），给老板汇报的数字一定要自己写进大纲
- 默认导出的 PPTX 每页是一整张图片，字改不了；"可编辑导出"还需要 MinerU token 和百度 OCR key（这里没测）
- 用豆包生图，每页右下角会有"AI生成"的标识

---

这些文件（compose.yml、env.example、setup.sh、check_models.sh）以 MIT 许可发布；banana-slides 本体是 AGPL-3.0，版权归原作者，本目录不包含它的代码，`setup.sh` 从官方仓库拉取。
