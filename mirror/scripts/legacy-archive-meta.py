#!/usr/bin/env python3
"""归档 CharlesPikachu/musicdl 的全部 Issue/PR/评论/评审/Release 元数据到 mirror/ 目录。"""
import json, os, subprocess, sys, time
from concurrent.futures import ThreadPoolExecutor

UP = "CharlesPikachu/musicdl"
ROOT = "/home/user/musicdl-mirror-20261231/work/mirror"
GH = "gh"

def api(path, extra=None):
    """调用 gh api，手工翻页；返回 list 或 dict。失败重试 3 次。"""
    for attempt in range(4):
        try:
            out = subprocess.run([GH, "api", path], capture_output=True, text=True, timeout=180)
            if out.returncode == 0:
                txt = out.stdout.strip()
                return json.loads(txt) if txt else None
            err = out.stderr.strip()
            if "rate limit" in err.lower():
                time.sleep(20)
                continue
            print(f"ERR {path}: {err[:200]}", file=sys.stderr)
            return None
        except Exception as e:
            print(f"EXC {path}: {e}", file=sys.stderr)
            time.sleep(2)
    return None

def api_paged(path, per=100):
    items, page = [], 1
    sep = "&" if "?" in path else "?"
    while True:
        chunk = api(f"{path}{sep}per_page={per}&page={page}")
        if not isinstance(chunk, list) or not chunk:
            break
        items.extend(chunk)
        if len(chunk) < per:
            break
        page += 1
    return items

def save(rel, obj):
    p = os.path.join(ROOT, rel)
    os.makedirs(os.path.dirname(p), exist_ok=True)
    with open(p, "w", encoding="utf-8") as f:
        json.dump(obj, f, ensure_ascii=False, indent=2, sort_keys=False)
    return p

def one_issue(iss):
    n = iss["number"]
    is_pr = "pull_request" in iss and bool(iss.get("pull_request"))
    kind = "pulls" if is_pr else "issues"
    bundle = {"issue": iss, "comments": api_paged(f"repos/{UP}/issues/{n}/comments")}
    if is_pr:
        bundle["pull"] = api(f"repos/{UP}/pulls/{n}")
        bundle["reviews"] = api_paged(f"repos/{UP}/pulls/{n}/reviews")
        bundle["review_comments"] = api_paged(f"repos/{UP}/pulls/{n}/comments")
        bundle["files"] = api_paged(f"repos/{UP}/pulls/{n}/files")
        bundle["commits"] = api_paged(f"repos/{UP}/pulls/{n}/commits")
    save(f"{kind}/{n:04d}-{'pr' if is_pr else 'issue'}.json", bundle)
    print(f"  archived {kind} #{n}", flush=True)
    return (kind, n, iss.get("title", ""), iss.get("state", ""),
            iss.get("user", {}).get("login", ""), iss.get("created_at", ""), len(bundle["comments"]))

def main():
    os.makedirs(ROOT, exist_ok=True)
    repo = api(f"repos/{UP}")
    save("metadata/repo.json", repo)
    save("metadata/releases.json", api_paged(f"repos/{UP}/releases"))
    save("metadata/tags-github.json", api_paged(f"repos/{UP}/tags"))
    save("metadata/contributors.json", api_paged(f"repos/{UP}/contributors"))
    save("metadata/languages.json", api(f"repos/{UP}/languages"))
    save("metadata/events-recent.json", api_paged(f"repos/{UP}/events"))

    issues = api_paged(f"repos/{UP}/issues?state=all&sort=created&direction=asc")
    save("metadata/issues-index.json",
         [{k: i.get(k) for k in ("number", "title", "state", "created_at", "closed_at", "user")} |
          {"is_pr": bool(i.get("pull_request"))} for i in issues])
    print(f"total threads: {len(issues)}")

    rows = []
    with ThreadPoolExecutor(max_workers=6) as ex:
        for res in ex.map(one_issue, issues):
            rows.append(res)
    rows.sort(key=lambda r: r[1])

    with open(os.path.join(ROOT, "INDEX.md"), "w", encoding="utf-8") as f:
        f.write("# CharlesPikachu/musicdl 协作记录归档索引\n\n")
        f.write(f"上游仓库：https://github.com/{UP}\n\n")
        f.write(f"归档条目：{len(rows)}（Issue 与 PR 合计），评论逐条保存在对应 JSON 中。\n\n")
        f.write("| # | 类型 | 标题 | 状态 | 作者 | 创建时间 | 评论数 |\n|---|---|---|---|---|---|---|\n")
        for kind, n, title, state, user, created, ncom in rows:
            t = str(title).replace("|", "\\|")
            f.write(f"| {n} | {'PR' if kind == 'pulls' else 'Issue'} | {t} | {state} | {user} | {created} | {ncom} |\n")

if __name__ == "__main__":
    main()
