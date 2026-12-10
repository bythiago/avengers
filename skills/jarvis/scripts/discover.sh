#!/usr/bin/env bash
# Descoberta compacta de contexto do Multica para a skill /jarvis.
# Em uma única chamada (executando a CLI a partir de /tmp para não colidir com
# .multica/daemon_task_context.json em projetos in_place), resolve workspace,
# Project, modo de execução (worktree/in_place), workflow automático, agentes
# ativos (somente papéis/skills, sem prompts gigantes) e issues abertas.
#
# Uso:
#   ~/.gemini/config/skills/jarvis/scripts/discover.sh [--workspace <id|slug|nome>] [--project <id|título>] [--cwd <dir>]
set -euo pipefail

RAW_WORKSPACE="${MULTICA_WORKSPACE_ID:-}"
RAW_PROJECT=""
TARGET_CWD="$(pwd)"

while (( $# > 0 )); do
  case "$1" in
    -w|--workspace) RAW_WORKSPACE="${2:?--workspace requer valor}"; shift 2 ;;
    --workspace=*) RAW_WORKSPACE="${1#*=}"; shift ;;
    -p|--project) RAW_PROJECT="${2:?--project requer valor}"; shift 2 ;;
    --project=*) RAW_PROJECT="${1#*=}"; shift ;;
    --cwd) TARGET_CWD="${2:?--cwd requer valor}"; shift 2 ;;
    --cwd=*) TARGET_CWD="${1#*=}"; shift ;;
    -h|--help)
      echo "Uso: discover.sh [--workspace <id|slug|nome>] [--project <id|título>] [--cwd <dir>]" >&2
      exit 0
      ;;
    *) echo "erro: opção desconhecida '$1'" >&2; exit 2 ;;
  esac
done

GIT_REMOTE=""
if [[ -d "$TARGET_CWD" ]]; then
  GIT_REMOTE="$(git -C "$TARGET_CWD" remote get-url origin 2>/dev/null || true)"
fi

cd /tmp

python3 - "$RAW_WORKSPACE" "$RAW_PROJECT" "$TARGET_CWD" "$GIT_REMOTE" <<'PY'
import json
import os
import subprocess
import sys

raw_ws, raw_proj, target_cwd, git_remote = sys.argv[1:5]
norm_cwd = os.path.realpath(target_cwd) if os.path.exists(target_cwd) else target_cwd.rstrip("/")

def norm_url(u):
    if not u:
        return ""
    u = u.strip().lower().rstrip("/")
    if u.endswith(".git"):
        u = u[:-4]
    if u.startswith("git@github.com:"):
        u = "https://github.com/" + u[len("git@github.com:"):]
    return u

norm_remote = norm_url(git_remote)

def run_cli(args, ws_id=None):
    env = os.environ.copy()
    if ws_id:
        env["MULTICA_WORKSPACE_ID"] = ws_id
    else:
        env.pop("MULTICA_WORKSPACE_ID", None)
    out = subprocess.check_output(["multica", *args, "--output", "json"], env=env, text=True)
    return json.loads(out)

workspaces = run_cli(["workspace", "list"])
if not workspaces:
    print(json.dumps({"status": "no_workspace"}, ensure_ascii=False, indent=2))
    sys.exit(0)

def project_matches_cwd(proj, resources):
    score = 0
    for r in resources:
        ref = r.get("resource_ref") or {}
        if r.get("resource_type") == "local_directory":
            lp = ref.get("local_path") or ""
            norm_lp = os.path.realpath(lp) if lp and os.path.exists(lp) else lp.rstrip("/")
            if norm_lp and (norm_cwd == norm_lp or norm_cwd.startswith(norm_lp + "/")):
                score = max(score, 3)
        elif r.get("resource_type") == "github_repo" and norm_remote:
            if norm_url(ref.get("url")) == norm_remote:
                score = max(score, 2)
    if score == 0 and norm_cwd:
        base = os.path.basename(norm_cwd).lower()
        if str(proj.get("title", "")).strip().lower() == base:
            score = 1
    return score

# 1. Resolver Workspace
ws = None
if raw_ws:
    t = raw_ws.strip().lower()
    matches = [w for w in workspaces if t in (str(w.get("id","")).lower(), str(w.get("slug","")).lower(), str(w.get("name","")).lower())]
    if len(matches) == 1:
        ws = matches[0]
elif len(workspaces) == 1:
    ws = workspaces[0]

ws_projects_cache = {}
ws_resources_cache = {}

if ws is None:
    candidates = []
    for w in workspaces:
        wid = w["id"]
        projs = [p for p in run_cli(["project", "list"], wid) if not p.get("archived_at")]
        ws_projects_cache[wid] = projs
        best = 0
        for p in projs:
            res = run_cli(["project", "resource", "list", p["id"]], wid)
            ws_resources_cache[(wid, p["id"])] = res
            best = max(best, project_matches_cwd(p, res))
        if best == 0 and norm_remote:
            repos = run_cli(["repo", "list"], wid)
            if any(norm_url(r.get("url")) == norm_remote for r in repos):
                best = 2
        if best > 0:
            candidates.append((best, w))
    if candidates:
        candidates.sort(key=lambda x: x[0], reverse=True)
        top_score = candidates[0][0]
        top = [w for s, w in candidates if s == top_score]
        if len(top) == 1:
            ws = top[0]

if ws is None:
    print(json.dumps({
        "status": "ambiguous_workspace",
        "cwd": norm_cwd,
        "git_remote": git_remote,
        "workspaces": [{"id": w["id"], "name": w.get("name"), "slug": w.get("slug")} for w in workspaces],
    }, ensure_ascii=False, indent=2))
    sys.exit(0)

wid = ws["id"]
ws_detail = run_cli(["workspace", "get", wid], wid)
projects = ws_projects_cache.get(wid)
if projects is None:
    projects = [p for p in run_cli(["project", "list"], wid) if not p.get("archived_at")]

# 2. Resolver Project
proj = None
proj_resources = []

if raw_proj:
    t = raw_proj.strip().lower()
    matches = [p for p in projects if t in (str(p.get("id","")).lower(), str(p.get("title","")).strip().lower())]
    if len(matches) == 1:
        proj = matches[0]
elif len(projects) == 1:
    proj = projects[0]
else:
    scored = []
    for p in projects:
        res = ws_resources_cache.get((wid, p["id"]))
        if res is None:
            res = run_cli(["project", "resource", "list", p["id"]], wid)
            ws_resources_cache[(wid, p["id"])] = res
        sc = project_matches_cwd(p, res)
        if sc > 0:
            scored.append((sc, p))
    if scored:
        scored.sort(key=lambda x: x[0], reverse=True)
        top_score = scored[0][0]
        top = [p for s, p in scored if s == top_score]
        if len(top) == 1:
            proj = top[0]

if proj is None:
    print(json.dumps({
        "status": "ambiguous_project",
        "workspace": {"id": wid, "name": ws_detail.get("name"), "slug": ws_detail.get("slug")},
        "projects": [{"id": p["id"], "title": p.get("title"), "status": p.get("status")} for p in projects],
    }, ensure_ascii=False, indent=2))
    sys.exit(0)

pid = proj["id"]
proj_resources = ws_resources_cache.get((wid, pid))
if proj_resources is None:
    proj_resources = run_cli(["project", "resource", "list", pid], wid)

# 3. Coletar Workflow, Agentes, Skills e Issues abertas
wf_resp = run_cli(["project", "workflow", "get", pid], wid)
wf = wf_resp.get("workflow") or {}
agents_raw = [a for a in run_cli(["agent", "list"], wid) if not a.get("archived_at")]
agent_names = {a["id"]: a.get("name") for a in agents_raw}
skills_raw = run_cli(["skill", "list"], wid)
issues_resp = run_cli(["issue", "list", "--project", pid, "--limit", "100", "--fields", "id,identifier,title,status,assignee_id,project_id,blocked_by"], wid)
all_issues = issues_resp.get("issues") or []
open_issues = [
    {
        "identifier": i.get("identifier"),
        "title": i.get("title"),
        "status": i.get("status"),
        "assignee": agent_names.get(i.get("assignee_id"), i.get("assignee_id")),
        "blocked_by": [b.get("identifier") for b in (i.get("blocked_by") or []) if not b.get("closed")],
    }
    for i in all_issues
    if i.get("status") not in ("done", "cancelled")
]

execution_mode = None
local_path = None
repo_url = None
for r in proj_resources:
    ref = r.get("resource_ref") or {}
    if r.get("resource_type") == "local_directory":
        execution_mode = ref.get("execution_mode")
        local_path = ref.get("local_path")
    elif r.get("resource_type") == "github_repo":
        repo_url = ref.get("url")

auto_steps = []
for s in wf.get("steps") or []:
    h = s.get("handler") or {}
    if h.get("type") and h.get("type") != "none":
        hid = h.get("id")
        auto_steps.append({
            "status": s.get("status_key"),
            "handler_type": h.get("type"),
            "handler_id": hid,
            "handler_name": agent_names.get(hid, hid),
            "next": s.get("next_status_key"),
            "back": s.get("back_status_key"),
        })

agents_summary = [
    {
        "id": a["id"],
        "name": a.get("name"),
        "description": a.get("description"),
        "model": a.get("model") or None,
        "max_concurrent_tasks": a.get("max_concurrent_tasks"),
        "skills": [sk.get("name") for sk in (a.get("skills") or []) if sk.get("enabled", True)],
    }
    for a in agents_raw
    if a.get("system_key") != "mika"
]

result = {
    "status": "ok",
    "cwd": norm_cwd,
    "git_remote": git_remote or None,
    "workspace": {
        "id": wid,
        "name": ws_detail.get("name"),
        "slug": ws_detail.get("slug"),
        "context": ws_detail.get("context"),
    },
    "project": {
        "id": pid,
        "title": proj.get("title"),
        "description": proj.get("description"),
        "execution_mode": execution_mode,
        "local_path": local_path,
        "repo_url": repo_url,
    },
    "workflow": {
        "id": wf.get("id"),
        "name": wf.get("name"),
        "auto_steps": auto_steps,
    },
    "agents": agents_summary,
    "workspace_skills": [s.get("name") for s in skills_raw],
    "open_issues": open_issues,
    "closed_issue_count": len(all_issues) - len(open_issues),
}

print(json.dumps(result, ensure_ascii=False, indent=2))
PY
