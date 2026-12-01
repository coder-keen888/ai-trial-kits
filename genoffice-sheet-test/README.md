# 乱表格测试题 + GenOffice 隔离运行配置

公众号「AI试工记」实测 [GenOffice](https://github.com/genspark-ai/genoffice)（Genspark 开源的 AI 办公套件）时用的材料。

## 1. 乱表格测试题（拿去测任何 AI 表格工具）

- `11月门店销售登记.xlsx`：两张表、18 行，模拟"各店长各填各的"（虚构数据）。日期 5 种写法、金额带"元/¥/万/约"、门店名不统一、有重复、有退款、有空值、第二张表列顺序不同
- `标准答案.md`：整理后应该是什么样，每个坑怎么判分，还有一个"净销售额"的陷阱
- `make_messy.py`：生成这份表的脚本，想改数据就改它（需要 `pip install openpyxl`）

用法：把表丢给你在用的 AI 工具，说一句"帮我整理成一张干净的表：统一日期格式、金额都变成数字、门店名统一、去掉重复的，退款和有问题的单独标出来，最后按门店汇总销售额"，然后对照标准答案。

实测 GenOffice（豆包 seed-2.1-pro）：整理部分全对，约 5 分钟；但多算的"净销售额"把退款扣了两次，它的"AI 校验"还判为正确；指出后 1 分多钟改对。

## 2. GenOffice 隔离运行（docker/）

**普通用户直接下[官方安装包](https://github.com/genspark-ai/genoffice/releases)就行**（Mac / Windows / Linux）。这个目录是给想把它关在 Docker 里跑的人：

- 官方 Linux x86_64 .deb，下载后校验 sha256
- 补上官方包漏写的依赖 `libgbm1`、`libasound2`（否则启动报 `libgbm.so.1` 找不到）
- 首次启动前就关闭使用统计（官方默认开启、首启即发送到 Google Analytics 4），并在容器里屏蔽统计域名
- 网页远程桌面只绑 127.0.0.1；文件放 Docker 命名卷，不挂你电脑上的目录
- 可选：`.env` 里填火山方舟（豆包）key，启动时写进应用自己的设置文件；不填就在界面里登录 Genspark 或自己填

```bash
git clone https://github.com/coder-keen888/ai-trial-kits.git
cd ai-trial-kits/genoffice-sheet-test/docker
./setup.sh
# 浏览器打开 http://127.0.0.1:6080/vnc.html?autoconnect=1&resize=scale
```

把文件放进去：`docker compose cp 你的文件.xlsx desktop:/home/office/文件/`，再在 GenOffice 里「打开本地文件」。

注意：

- 官方只有 x86_64 的 Linux 包，Apple Silicon Mac 上会走转译，界面慢一些
- 远程桌面本身没有密码，所以端口只绑本机，别改成 0.0.0.0
- 测试版本 v0.13.886（2026-11-24）；GenOffice 自称还在 alpha 阶段
- 停止：`docker compose down`；连文件和设置一起删：`docker compose down -v`

---

本目录文件以 MIT 许可发布；GenOffice 为 Apache-2.0，版权归 Genspark，本目录不包含其代码，`setup.sh` 从官方 Release 下载。
