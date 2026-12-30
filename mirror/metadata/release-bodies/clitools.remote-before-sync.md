Backup of some command-line tools.

- amdecrypt is a cli tool for decrypting Apple Music songs in conjunction with a [wrapper server](https://github.com/WorldObservationLog/wrapper).

- Bento4 is a cli tool required by amdecrypt to decrypt protected files.

- N_m3u8DL-RE is a powerful open-source command-line tool for downloading, decrypting, and muxing HLS/DASH (m3u8/mpd) streaming media into local video files, used for handling Apple Music audio streams in musicdl.

- Node.js is a fast, cross-platform JavaScript runtime that lets you run JavaScript outside the browser and powers many modern web and command-line tools, and in our setup it is mainly used by musicdl when downloading music files from YouTube.

---

## 镜像说明（Xihuan520/musicdl）

本 Release 与上游 [CharlesPikachu/musicdl](https://github.com/CharlesPikachu/musicdl) 的 `clitools` Release 一一对应：上游 5 个附件**逐字节原样**取回并重新上传（大小与上游 API 记录完全一致，SHA256 见 `SHA256SUMS.txt`），同时补充离线归档附件，便于在上游不可达时自行复原。

| 文件 | 说明 |
|---|---|
| `amdecrypt-v0.0.1.zip` | 上游原始附件 |
| `Bento4-v1.6.0-641.zip` | 上游原始附件 |
| `N_m3u8DL-RE_v0.5.1-beta.zip` | 上游原始附件 |
| `N_m3u8DL-RE_v0.6.0-beta.zip` | 上游原始附件 |
| `nodejs_v24.13.0.zip` | 上游原始附件 |
| `musicdl-all-refs-20261231.bundle` | 全部 45 个 Git 引用（heads/tags/pull refs）的 git bundle，可 `git clone` 直取 |
| `musicdl-upstream-bare-20261231.tar.gz` | 上游裸仓库完整副本（含全部历史对象） |
| `musicdl-source-master-00aa00a.tar.gz` | master 提交 `00aa00a` 的源码快照 |
| `musicdl-metadata-20261231.tar.gz` | 119 条 Issue/PR 线程归档、评论/评审/改动文件、仓库与 Release 元数据 |
| `SHA256SUMS.txt` | 以上全部附件的校验值 |

仓库内 `MIRROR.md` 记录了镜像范围、校验方式与已知差异。
