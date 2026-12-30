#!/usr/bin/env python3
"""阶段4：用上游计数校验归档，缺失则补抓（只补不删）。"""
import glob, json, os, subprocess, time
UP = os.environ.get("UP", "CharlesPikachu/musicdl")
ROOT = os.path.join(os.environ.get("TREE", os.path.expanduser("~/musicdl-mirror/work")), "mirror")

def api(path):
    for _ in range(5):
        r = subprocess.run(["gh", "api", path], capture_output=True, text=True, timeout=180)
        if r.returncode == 0:
            t = r.stdout.strip(); return json.loads(t) if t else None
        time.sleep(5)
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

fixed = 0
for p in sorted(glob.glob(f"{ROOT}/issues/*.json")) + sorted(glob.glob(f"{ROOT}/pulls/*.json")):
    d = json.load(open(p)); iss = d["issue"]; n = iss["number"]; ch = []
    if len(d["comments"]) != iss.get("comments", 0):
        d["comments"] = paged(f"repos/{UP}/issues/{n}/comments"); ch.append("comments")
    if "pull" in d and d.get("pull"):
        pr = d["pull"]
        if len(d["review_comments"]) != pr.get("review_comments", 0):
            d["review_comments"] = paged(f"repos/{UP}/pulls/{n}/comments"); ch.append("review_comments")
        if len(d["files"]) != pr.get("changed_files", 0):
            d["files"] = paged(f"repos/{UP}/pulls/{n}/files"); ch.append("files")
        if len(d["commits"]) != pr.get("commits", 0):
            d["commits"] = paged(f"repos/{UP}/pulls/{n}/commits"); ch.append("commits")
    if ch:
        json.dump(d, open(p, "w", encoding="utf-8"), ensure_ascii=False, indent=2)
        print("FIXED #%s: %s" % (n, ",".join(ch))); fixed += 1
print("fixed:", fixed)
