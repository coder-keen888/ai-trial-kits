# AI试工记 · 实测交付物

每期挑一个 GitHub 上的 AI 项目，在隔离的 Docker 环境里装好、跑一遍真实任务，把过程写成文章。这里放每期修好的部署文件和脚本，拿走即用。

| 期 | 项目 | 交付物 |
|---|---|---|
| 2026-11 | [AutoClip](https://github.com/zhouxiaoka/autoclip) v1.6.1 · AI 长视频切片 | [国内 Docker 部署补丁 + 一键脚本](autoclip-docker-cn/) |
| 2026-11 | [banana-slides](https://github.com/Anionex/banana-slides)（蕉幻）· AI 生成 PPT | [豆包直连 + 只允许本机访问的 Docker 配置](banana-slides-doubao/) |
| 2026-12 | [GenOffice](https://github.com/genspark-ai/genoffice) · AI 办公套件 | [乱表格测试题 + 标准答案；隔离运行配置](genoffice-sheet-test/) |

说明：

- 每期都是一次性实测，只代表测试当时的版本和环境，不代表长期使用结论
- 涉及大模型的项目，请用专门新建的 key 并设好消费上限；key 文件不要提交到任何仓库
- 各项目版权归原作者，本仓库只放配置和脚本，改自原项目的文件都附了原许可
