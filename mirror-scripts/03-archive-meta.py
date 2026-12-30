#!/usr/bin/env python3
"""阶段3：归档 Issue/PR 评论、评审、改动文件与仓库元数据到 work/mirror/。"""
import json, os, subprocess, sys, time
from concurrent.futures import ThreadPoolExecutor
UP = os.environ.get("UP", "CharlesPikachu/musicdl")
ROOT = os.path.join(os.environ.get("TREE", os.path.expanduser("~/musicdl-mirror/work")), "mirror")

def api(path):
    for _ in range(4):
        r = subprocess.run(["gh", "api", path], capture_output=True, text=True, timeout=180)
        if r.returncode == 0:
            t = r.stdout.strip(); return json.loads(t) if t else None
        if "rate limit" in r.stderr.lower(): time.sleep(20); continue
        print("ERR", path, r.stderr[:200], file=sys.stderr); return None
    return None

def paged(path):
    items, page, sep = [], 1, ("&" if "?" in path else "?")
    while True:
        c = api(f"{path}{sep}per_page=100&page={page}")
        if not isinstance(c, list) or not c: break
        items += c
        if len(c) < 100: break
        page += 1
    return items

def save(rel, obj):
    p = os.path.join(ROOT, rel); os.makedirs(os.path.dirname(p), exist_ok=True)
    json.dump(obj, open(p, "w", encoding="utf-8"), ensure_ascii=False, indent=2)

def one(iss):
    n = iss["number"]; is_pr = bool(iss.get("pull_request"))
    b = {"issue": iss, "comments": paged(f"repos/{UP}/issues/{n}/comments")}
    if is_pr:
        b["pull"] = api(f"repos/{UP}/pulls/{n}")
        b["reviews"] = paged(f"repos/{UP}/pulls/{n}/reviews")
        b["review_comments"] = paged(f"repos/{UP}/pulls/{n}/comments")
        b["files"] = paged(f"repos/{UP}/pulls/{n}/files")
        b["commits"] = paged(f"repos/{UP}/pulls/{n}/commits")
    kind = "pulls" if is_pr else "issues"
    save(f"{kind}/{n:04d}-{'pr' if is_pr else 'issue'}.json", b)
    return (kind, n, iss.get("title", ""), iss.get("state", ""), (iss.get("user") or {}).get("login", ""),
            iss.get("created_at", ""), len(b["comments"] or []))

os.makedirs(ROOT, exist_ok=True)
for rel, path in (("metadata/repo.json", f"repos/{UP}"), ("metadata/languages.json", f"repos/{UP}/languages")):
    save(rel, api(path))
for rel, path in (("metadata/releases.json", f"repos/{UP}/releases"), ("metadata/tags-github.json", f"repos/{UP}/tags"),
                  ("metadata/contributors.json", f"repos/{UP}/contributors")):
    save(rel, paged(path))
issues = paged(f"repos/{UP}/issues?state=all&sort=created&direction=asc")
rows = []
with ThreadPoolExecutor(max_workers=6) as ex:
    for r in ex.map(one, issues): rows.append(r)
rows.sort(key=lambda r: r[1])
with open(os.path.join(ROOT, "INDEX.md"), "w", encoding="utf-8") as f:
    f.write(f"# {UP} 协作记录归档索引\n\n上游：https://github.com/{UP}\n\n")
    f.write(f"归档 {len(rows)} 条线程。\n\n| # | 类型 | 标题 | 状态 | 作者 | 创建时间 | 评论数 |\n|---|---|---|---|---|---|---|\n")
    for k, n, t, s, u, c, nc in rows:
        f.write(f"| {n} | {'PR' if k=='pulls' else 'Issue'} | {str(t).replace('|','\\|')} | {s} | {u} | {c} | {nc} |\n")
print("threads:", len(rows))
