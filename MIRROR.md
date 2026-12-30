# Musicdl 完整镜像说明

本仓库是 [`CharlesPikachu/musicdl`](https://github.com/CharlesPikachu/musicdl)（Musicdl：轻量级无损音乐下载器，纯 Python，支持网易云、QQ、酷狗、酷我、汽水、Bilibili、YouTube、Apple Music、Spotify、TIDAL 等数十个平台）在 `Xihuan520` 账号下的完整镜像。

镜像制作时间：2026-12-31（UTC+8）
上游快照提交：`00aa00a8c817f7f7533c25cc9711e0ae6aa83971`（master，提交信息 `fix #134`）
上游仓库体积：约 121 MB，Python，star 10276 / fork 1184

## 一、镜像范围

| 项目 | 上游 | 本仓库 | 说明 |
|---|---|---|---|
| 分支 | 1（`master`） | `master` | 全部历史对象完整 |
| 标签 | 1（`clitools`） | `clitools` | 指向同一提交 |
| PR 引用 | 43 条 `refs/pull/*`（head + merge） | 映射为 `pr/<编号>`、`pr/<编号>-merge` 分支 | GitHub 不允许写入 `refs/pull/*`，故以分支形式保留全部 PR 提交，共 44 个分支 |
| Issue 线程 | 87 | `mirror/issues/` 87 个 JSON + `mirror/INDEX.md` | 含正文、标签、里程碑、时间线状态、逐条评论 |
| PR 线程 | 32 | `mirror/pulls/` 32 个 JSON | 额外含 review、review 评论、改动文件清单、提交列表 |
| Release | 1（`clitools`），5 个附件 | 同名 Release，附件 9 个 | 上游 5 个附件逐字节原样重新上传，另加 4 个离线归档附件 + 校验清单 |
| 仓库元数据 | — | `mirror/metadata/` | 仓库信息、Release、标签、贡献者、语言构成、近期事件、Issue 索引 |
| 话题标签（topics） | 20 个 | 已同步 | 见仓库首页 |

Issue/PR 合计 119 条线程，按状态：Issue 开 19 / 关 68，PR 开 10 / 关 22。全部归档评论 188 条。

## 二、Release 附件

`clitools` Release 共 9 个附件，其中上游 5 个与上游 API 记录的字节数完全一致：

| 附件 | 字节数 | 来源 |
|---|---|---|
| `amdecrypt-v0.0.1.zip` | 9,829,534 | 上游原样 |
| `Bento4-v1.6.0-641.zip` | 36,853,530 | 上游原样 |
| `N_m3u8DL-RE_v0.5.1-beta.zip` | 88,943,861 | 上游原样 |
| `N_m3u8DL-RE_v0.6.0-beta.zip` | 55,094,094 | 上游原样 |
| `nodejs_v24.13.0.zip` | 363,489,007 | 上游原样 |
| `musicdl-all-refs-20261231.bundle` | 124,812,179 | 自制：45 个引用的 git bundle |
| `musicdl-upstream-bare-20261231.tar.gz` | 124,946,061 | 自制：上游裸仓库完整副本 |
| `musicdl-source-master-00aa00a.tar.gz` | 44,692,337 | 自制：master 源码快照 |
| `musicdl-metadata-20261231.tar.gz` | 718,377 | 自制：协作记录与元数据归档 |
| `SHA256SUMS.txt` | — | 以上 9 个附件的 SHA256 |

校验方法：

```bash
gh release download clitools --repo Xihuan520/musicdl --dir musicdl-clitools
cd musicdl-clitools && sha256sum -c SHA256SUMS.txt
```

仅用 `git` 复原全部引用（不需要 GitHub 在线）：

```bash
git clone musicdl-all-refs-20261231.bundle musicdl
cd musicdl && git branch -a && git tag
```

## 三、自动化脚本

镜像流程已脚本化放在 `mirror-scripts/`，可在任意机器重跑（增量、不删除已有内容）：

- `01-clone-push.sh`：裸仓库克隆 → 推送 heads/tags → PR 引用转分支
- `02-fetch-assets.sh`：Release 附件断点续传下载（`curl -C -`，5 次重试）
- `03-archive-meta.py`：Issue/PR 评论、评审、改动文件、元数据归档
- `04-verify-fix.py`：用上游计数校验归档完整性并补抓缺失项
- `05-build-archive.sh`：生成 bundle / 裸仓库 tar / 源码快照 / 元数据包 / SHA256SUMS
- `06-release.sh`：创建 Release 并用 `--clobber` 上传全部附件

## 四、已知差异与说明

1. **Issue 评论计数与原位取回数不完全相等**：`#13` 上游计数 2 / 可取回 1，`#36` 计数 23 / 可取回 19，`#37` 计数 2 / 可取回 1。时间线（timeline）里同样只有可回取的条数，差额为上游已删除或不可见（被隐藏/标记）的评论，属于 GitHub 计数与可见性差异，未做任何编造填充。
2. **PR 的 review 总数无法用 REST 计数**：PR 对象不返回 `reviews` 总数，本镜像以实际取回的 review 列表为准。
3. **上游 wiki 为空**：`musicdl.wiki.git` 不存在（仓库虽开启 wiki，但没有创建过页面）。
4. **事件流（events）仅 300 条**：GitHub 对 `/events` 翻页有 422 限制，最多拿到最近 300 条，已如实记录在 `mirror/metadata/events-recent.json`。
5. 本仓库为**只读镜像**，未在上游开 Issue/PR，也未删除任何上游内容；新增内容仅为本说明、归档目录与脚本。
6. 未迁移的内容：GitHub Actions 运行历史、Packages、Discussions（上游未启用）、fork 网络。
7. **`master` 顶端多一个纯文档提交**：上游原始提交 `00aa00a` 之上追加了本镜像的说明/归档/脚本提交（只新增文件，不改上游任何源码行）。`musicdl-upstream-bare-*.tar.gz` 与 `musicdl-all-refs-*.bundle` **保持上游原样**，其中 `master` 仍指向 `00aa00a`。
8. **PR 的 `merge` 引用会被上游重新生成**：首次镜像时有 7 条 `refs/pull/N/merge`（#120、#123、#127、#128、#130、#131、#132）在上游被重新生成、哈希已变，已按最新哈希强制同步到 `pr/N-merge` 分支；其余 36 条 head/merge 引用与上游 SHA 一一相同。这是镜像过程中的正常同步（分支未删除，只更新指针）。

9. **上游 Issue/PR 未在本仓库重建为 Issue**：GitHub 无法保留原编号与时间戳重建，故全部 119 条线程以 `mirror/issues`、`mirror/pulls` 的原始 JSON（含编号、标题、正文、标签、状态、逐条评论、review、改动文件、提交列表）离线归档，`mirror/INDEX.md` 提供总览表。

## 五、许可与署名

上游仓库 LICENSE 为 `NOASSERTION`（仓库内 `LICENSE` 文件原样保留），版权与署名归原作者 CharlesPikachu 及贡献者所有。本镜像仅作存档与可复现分发，不改变任何原始署名与许可声明。

上游项目主页：https://github.com/CharlesPikachu/musicdl
上游文档：https://musicdl.readthedocs.io/
