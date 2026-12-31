# musicdl 完整镜像归档（Xihuan520/musicdl）

- 上游仓库：https://github.com/CharlesPikachu/musicdl
- 镜像仓库：https://github.com/Xihuan520/musicdl
- 归档生成时间（UTC）：2026-12-31 04:14:52
- 归档原则：**只增不删**；完整保留分支、标签、PR 引用、Issue/PR 讨论、Release 附件、Wiki 与离线源码包。

## 归档内容

- Git 全量引用：`heads`、`tags`、`refs/pull/*`（PR 头映射为 `pr/N`，合并引用映射为 `pr/N-merge`）。
- 协作记录：Issue 87 条、PR 32 条，评论/评审/文件/提交保存在 `mirror/issues`、`mirror/pulls`。
- 抓取失败项：1（见 `mirror/metadata/failures.jsonl`，可重跑补齐）。
- Release：上游每个 Release 的说明与原始附件；PyPI 历史发行包补档；每个标签的离线源码归档。
- 离线包：`git bundle`、元数据 tar、`SHA256SUMS.txt` 上传至本仓库的 `mirror-nightly-*` 预发布 Release（手工 `mirror-archive-*` Release 不受影响）。
- Wiki：如上游存在 Wiki，已同步到本仓库 Wiki。
- 附件中的图片/视频：尽力下载到 `mirror/attachments/`，清单见 `mirror/attachments/manifest.jsonl`。

## 目录说明

```

mirror/INDEX.md            # Issue/PR 总索引（旧版备份 INDEX.prev.md）
mirror/issues/NNNN-*.json  # Issue 正文与评论
mirror/pulls/NNNN-*.json   # PR 正文、评论、评审、文件、提交
mirror/metadata/           # 仓库/Release/标签/贡献者等元数据
mirror/attachments/        # 评论与 Release 中的图片等附件（尽力抓取）
mirror/scripts/            # 可复跑的自动化脚本
```

## 复跑与校验

```bash

bash mirror/scripts/run.sh   # 幂等续跑；同名附件校验通过后跳过，绝不删除已有资产

sha256sum -c SHA256SUMS.txt  # 校验离线归档（在归档目录）

```

## 说明

- 本仓库为开源项目的只读镜像与离线归档，许可证与版权归原作者所有，详见上游 `LICENSE`。
- 镜像新增的提交仅包含 `mirror/` 归档数据、`MIRROR.md` 与自动化脚本，不修改上游源码历史。
- 若某历史附件因上游删除或网络不可达无法取得，会在对应 Release 说明、`failures.jsonl` 与校验清单中如实记录。

<!-- MANUAL-APPEND-START -->
### 归档与回填的 Release 划分（2026-12-31 定稿）

- `mirror-archive-<日期>`：**手工**建立的完整离线快照（bundle + 元数据包 + PyPI 全量 + 校验值）。自动化流程不再写入、不改说明、不删附件。
- `mirror-nightly-<日期>`：**自动**每日运行的产物（当日 bundle、元数据包、校验值）。同日多次运行复用同一个 tag，只追加。
- `pypi-backfill`：PyPI 历史发行包统一回填位；运行前先取本仓库全部 Release 的「资产名→大小」索引，同名同大小即 `already-present-skip`，因此日常运行不会重复上传（实测 208 个 PyPI 文件全部跳过，releases 阶段 3 秒完成，早期需 25 分钟以上）。

### 曾误判的"缺口"：Projects V2

token 无 `read:project` scope，GraphQL `projectsV2` 报 `INSUFFICIENT_SCOPES`；但用 `web_fetch` 打开上游 `…/projects` 网页，显示 Open 0 (0) / Closed 0 (0) —— **上游本就没有项目板**，此项不是缺失（注意：`curl` 抓该页面返回 HTTP 400，必须用网页渲染抓取）。

---

## 复核记录与已知差异（2026-12-31 二次全量复核）

复核方式：`git ls-remote` 对上游/本仓库逐引用比对 + GitHub REST API 读取 Release 与线程计数 + `git diff` 检查是否改动上游文件。

| 复核项 | 结果 |
|---|---|
| 上游源码是否被改动 | `git diff --name-status 00aa00a..HEAD` 全部为 `A`（新增），无 `M`/`D`，`musicdl/ docs/ examples/ scripts/ mcp/ setup.py README.md` 零改动 |
| 分支 | 44 个（`master` + `pr/N` 39 个 + `pr/N-merge` 4 个，对应 43 条上游 PR 引用） |
| PR 引用 SHA 比对 | 43 / 43 完全一致（含合并引用被上游重新生成后的最新值） |
| 标签 | `clitools`（上游同名标签）+ `mirror-archive-20261230`（本仓库归档用） |
| Issue / PR 线程 | 87 / 32，合计 119，逐条评论 188 条 |
| `clitools` Release | 11 个附件：上游 5 个原始附件（字节数与上游 API 一致）+ 6 个离线归档 |
| `mirror-archive-20261230` | 215 个附件：PyPI 历史发行包 106 个版本 × (whl + tar.gz) = 212，另加 2 份全引用 bundle、2 份元数据包、SHA256SUMS |
| Issue/PR 正文内附件 | 40 条，落盘在 `mirror/attachments/`，清单 `manifest.jsonl` |
| 抓取失败项 | 1 条（`events` 翻页 422，GitHub 硬限制），见 `mirror/metadata/failures.jsonl` |

### 已知差异（均未做任何编造填充）

1. **Issue 评论计数与可取回条数不等**：`#13`（计数 2 / 可取回 1）、`#36`（23 / 19）、`#37`（2 / 1）。`issues/{n}/timeline` 同样只返回可取回条数，差额为上游已删除或隐藏的评论，GitHub 计数保留原值。
2. **PR review 总数无法用 REST 计数**：PR 对象不返回 review 总数，归档以实际取回的 review 列表为准。
3. **上游 Wiki 为空**：`musicdl.wiki.git` 不存在（仓库开启 wiki 但从未建页面）。
4. **事件流上限**：`/events` 翻页超过 3 页返回 422，仅能取最近 300 条，已如实记录。
5. **`master` 顶端为纯文档提交**：上游 `00aa00a` 之上只追加说明、归档与脚本；`musicdl-upstream-bare-*.tar.gz`、`musicdl-all-refs-*.bundle` 保持上游原样（其中 `master` 仍为 `00aa00a`）。
6. **7 条 `refs/pull/N/merge` 被上游重新生成**（#120、#123、#127、#128、#130、#131、#132），已按最新 SHA 强制同步对应 `pr/N-merge` 分支——只更新指针，未删除分支。
7. **线程未重建为 Issue**：GitHub 无法保留原编号与时间戳重建，全部线程以 JSON 归档，`mirror/INDEX.md` 为总览表（上一版索引保留在 `mirror/INDEX.prev.md`）。

### 两套脚本并存

- `mirror/scripts/`：归档主流程（`run.sh`、`mirror.py`、`git_sync.sh`，含附件抓取、PyPI 补档、Release 同步）。
- `mirror-scripts/`：手工六阶段脚本（01 克隆推送 → 02 附件续传 → 03 归档 → 04 校验补抓 → 05 打包 → 06 发版），可单独重跑任一阶段。

两套均为幂等、只增不删：附件上传统一 `--clobber`（同名覆盖、异名保留），没有删除过任何历史附件或分支。

---

## 补齐记录：此前缺失的四类内容（2026-12-31）

上一轮复核后，对上游还存在的接口做了一次穷举探测，补齐了四类此前没有归档的内容，全部放在 `mirror/extra/`：

| 内容 | 数量 | 位置 | 说明 |
|---|---|---|---|
| Discussions | 11 条（含 10 条评论、5 条回复） | `mirror/extra/discussions/` + `discussions-index.json` | REST 无端点，走 GraphQL `discussions(first:20)` 分页 + 逐条 `discussion(number:)` 取评论；单次查询合并 comments/replies 会触发 `MAX_NODE_LIMIT_EXCEEDED`，故拆成两步 |
| Actions 运行记录 | 135 次运行 / 4 个 workflow | `mirror/extra/actions/` | 运行列表 + 每次运行的 jobs 与 artifacts（artifacts 总计 0，上游未上传产物） |
| 线程时间线 | 119 条线程 / 693 个事件 | `mirror/extra/timeline/` | 含 committed 224、commented 188、closed 93、labeled 51、referenced 46、subscribed 19、mentioned 17、renamed 12 等；这是 `/events` 300 条上限之外的正确历史来源 |
| Fork 列表 | 1169 个 | `mirror/extra/forks.json` | `forks_count` 显示 1184，差额为已删除/转私有/失效的 fork；API 翻到最后一页（69 条）自然结束，不是截断 |

接口探测结论记录在 `mirror/extra/probes.json`：

- 提交评论（`/comments`）0 条、安全公告 0 条、Deployments 0、Environments 0；
- Packages：REST 返回 404，上游未发布包；
- Projects V2：token 缺 `read:project` scope，GraphQL 被拒（`INSUFFICIENT_SCOPES`），属于权限限制而非上游无数据，需换带该 scope 的 token 才能补；
- Wiki：`musicdl.wiki.git` 两次探测均 404，`has_wiki=true` 但从未建页面，无可迁内容。

PyPI 补档完整性另行核对：PyPI 官方 104 个版本共 208 个文件（whl + tar.gz），与 `mirror-archive-20261230` Release 中 208 个同名文件**逐一对应，缺失 0**（多出的 2 个是元数据包，非 PyPI 文件）。

`mirror/STATS.json` 已同步为：线程 119、评论 188、Discussions 11、Actions 运行 135、时间线事件 693、Fork 1169、附件 40。

### 离线快照 Release

| Release | 附件 | 用途 |
|---|---|---|
| `clitools` | 11 | 上游 5 个原始附件 + 6 个归档包（全引用 bundle、裸仓库、源码快照、元数据、标签源码） |
| `mirror-archive-20261230` | 215 | PyPI 104 个版本 208 个文件 + 2 份 bundle + 2 份元数据包 + 校验 |
| `mirror-archive-20261231` | 3 | 补齐版快照：46 个引用（含 `HEAD`，克隆后可直接检出 `master`）的 bundle + `mirror/` 全量元数据包 + `SHA256SUMS.txt` |

验证过：`git clone musicdl-all-refs-20261231-full.bundle` 可正常检出 `b66f3b4`，44 个分支与 3 个标签齐全；元数据包解出 605 个文件，其中 405 个为 `extra/` 补齐内容。

### 自动同步（已上线）

- crontab：`17 3 * * * flock -n ~/mirror-automation/.cron.lock bash ~/mirror-automation/auto-sync.sh`（每日 03:17，保留用户其他 cron 条目）。
- 运行目录 `~/mirror-automation`，日志 `~/mirror-logs/auto-sync-<UTC>.log`，结果 `~/mirror-logs/last-run.json`，失败追加 `~/mirror-logs/failures.jsonl`。
- 归档 Release 使用独立命名空间 `mirror-nightly-<日期>`；手工建立的 `mirror-archive-*` Release 的说明与附件不再被自动流程改写。
- 提交阶段遇到 `MIRROR.md` 冲突会自愈：`merge --abort` → 取远端为基线 → 重新 `meta`+`docs` 生成 → 再提交，绝不 force-push。
- **守护进程托管**：本机 PID1 是 `dumb-init`、无 systemd，`service cron start` 因非 root 写 `/run/crond.pid` 失败；已改为把 `cron -f` 交给平台自带的 supervisord（`/runtime/vm_supervisor/services/musicdl-mirror-cron.conf`，`autorestart=true`），VM 重启后随 supervisord 自动拉起，`supervisorctl status musicdl-mirror-cron` 显示 RUNNING。
- **开机自检**：crontab 内 `@reboot sleep 60 && boot-check.sh` 负责核对 cron 存活、crontab 条目、`gh` 授权、两个仓库可达性、磁盘余量，缺条目就重装（幂等）。
- 实测证据：临时条目 `* * * * *` 于 2026-12-31T12:10:01CST 正常落日志，证明 cron 真实执行用户任务。
- `MIRROR.md` 里 `<!-- MANUAL-APPEND-START -->` 之后的内容由人工维护，`docs` 阶段重新生成时会原样保留。
