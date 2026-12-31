# 镜像离线归档 20261231（补齐版）

本 Release 是本仓库 `master`（含上游 `00aa00a` 全部历史 + 全部 43 条 PR 分支 + 2 个标签）在 2026-12-31 的完整快照，用于上游或本仓库不可达时离线复原。

| 文件 | 内容 |
|---|---|
| `musicdl-all-refs-20261231-full.bundle` | 46 个引用（44 heads + 2 tags）的 git bundle，可 `git clone` 直接复原全部分支与标签 |
| `musicdl-metadata-20261231-full.tar.gz` | `mirror/` 全量归档：Issue 87 / PR 32 线程、188 条评论、40 个正文附件、**Discussions 11（10 评论 5 回复）**、**Actions 135 次运行**、**119 条线程时间线共 693 事件**、**Fork 1169**、元数据与探测结论 |
| `SHA256SUMS.txt` | 以上两个文件的校验值 |

复核基线：43/43 PR 引用 SHA 与上游一致；PyPI 208 个文件与上游逐一对应无缺失；上游源码零改动（差异全部为新增文档与归档）。

用法：

```bash
sha256sum -c SHA256SUMS.txt
git clone musicdl-all-refs-20261231-full.bundle musicdl
cd musicdl && git branch -a && git tag
tar tzf musicdl-metadata-20261231-full.tar.gz | head
```

此 Release 只新增内容；`mirror-archive-20261230` 与 `clitools` 两个 Release 的历史附件全部保留，未删除任何资产。
