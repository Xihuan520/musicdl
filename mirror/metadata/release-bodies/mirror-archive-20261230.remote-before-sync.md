本 Release 由自动化镜像脚本生成，包含：

- `musicdl-all-refs.bundle`：全部分支/标签/PR 引用的 Git bundle
- `musicdl-mirror-metadata-20261230.tar.gz`：Issue/PR/评论/元数据/索引
- `SHA256SUMS.txt`：全部离线文件的 SHA256
- PyPI 历史发行包补档（上游缺少对应 Release 时集中存放于此）
- 各版本源码包与原始 Release 附件见对应版本 Release。

重新生成可执行 `mirror/scripts/run.sh`，同名且校验一致的资产会跳过，不删除历史文件。

---
<!-- mirror-footer: v1 -->
本 Release 由 Xihuan520 自动镜像归档；上游原始说明如下，附件经 SHA256 校验。PyPI 补档与逐版本源码包见附件及 `mirror/metadata/release-assets-manifest.json`。