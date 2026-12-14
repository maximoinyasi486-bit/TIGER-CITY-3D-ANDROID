#!/data/data/com.termux/files/usr/bin/bash
set -u

ROOT="$HOME/projects/TIGER-CITY-3D-ANDROID"
BRANCH="termux/tiger-city-sync"
REMOTE="origin"
LOG="$ROOT/logs/tiger-city-auto-sync.log"
STATE="$ROOT/.git/tiger-city-sync-state"
LOCK="$ROOT/.git/tiger-city-sync-lock"

cd "$ROOT" || exit 1
mkdir -p logs

log() {
    printf '[%s] %s\n' "$(date '+%F %T')" "$*" >> "$LOG"
}

if ! mkdir "$LOCK" 2>/dev/null; then
    echo "Auto-Sync tayari inaendelea."
    exit 1
fi

cleanup() {
    rmdir "$LOCK" 2>/dev/null || true
}
trap cleanup EXIT INT TERM

if [ "$(git branch --show-current)" != "$BRANCH" ]; then
    log "STOP: branch si sahihi."
    exit 1
fi

while true; do
    if [ "$(git branch --show-current)" != "$BRANCH" ]; then
        log "STOP: branch imebadilika."
        exit 1
    fi

    if [ -d .git/rebase-merge ] || [ -d .git/rebase-apply ] ||
       [ -f .git/MERGE_HEAD ] || [ -f .git/CHERRY_PICK_HEAD ]; then
        log "Git operation inaendelea; nasubiri."
        sleep 60
        continue
    fi

    if ! git fetch "$REMOTE" "+refs/heads/$BRANCH:refs/remotes/$REMOTE/$BRANCH" >> "$LOG" 2>&1; then
        log "FETCH imeshindwa."
        sleep 60
        continue
    fi

    if [ -z "$(git status --porcelain)" ]; then
        git merge --ff-only "$REMOTE/$BRANCH" >> "$LOG" 2>&1 ||
            log "FAST-FORWARD imeshindwa."
        sleep 60
        continue
    fi

    if ! git diff --cached --quiet; then
        log "STOP AUTO-COMMIT: kuna mabadiliko yaliyowekwa staging na mtumiaji."
        sleep 60
        continue
    fi

    SNAPSHOT="$(git status --porcelain --untracked-files=all | cksum)"
    OLD="$(cat "$STATE" 2>/dev/null || true)"

    if [ "$SNAPSHOT" != "$OLD" ]; then
        printf '%s\n' "$SNAPSHOT" > "$STATE"
        log "Mabadiliko mapya; nasubiri yawe stable."
        sleep 60
        continue
    fi

    if ! git add -A >> "$LOG" 2>&1; then
        log "STAGE imeshindwa."
        sleep 60
        continue
    fi

    if git diff --cached --quiet; then
        sleep 60
        continue
    fi

    if ! git diff --cached --check >> "$LOG" 2>&1; then
        log "DIFF CHECK imeshindwa."
        git reset --quiet
        sleep 60
        continue
    fi

    if git diff --cached --name-only |
       grep -Ei '(^|/)(\.env($|\.)|credentials\.json$|secrets\.json$)|\.(keystore|jks|p12|pem|key)$'; then
        log "SECURITY BLOCK: faili linaloweza kuwa siri limepatikana."
        git reset --quiet
        sleep 60
        continue
    fi

    log "Godot haipo Termux: validation ya engine haijathibitishwa."

    if ! git commit -m "chore: automatic Termux checkpoint" >> "$LOG" 2>&1; then
        log "COMMIT imeshindwa."
        sleep 60
        continue
    fi

    log "LOCAL CHECKPOINT imehifadhiwa."

    if ! git fetch "$REMOTE" "+refs/heads/$BRANCH:refs/remotes/$REMOTE/$BRANCH" >> "$LOG" 2>&1; then
        log "FETCH baada ya commit imeshindwa."
        sleep 60
        continue
    fi

    if ! git rebase "$REMOTE/$BRANCH" >> "$LOG" 2>&1; then
        git rebase --abort >> "$LOG" 2>&1 || true
        log "REBASE imeshindwa; hakuna push."
        sleep 60
        continue
    fi

    if git push "$REMOTE" "HEAD:refs/heads/$BRANCH" >> "$LOG" 2>&1; then
        log "SUCCESS: checkpoint imetumwa kwenye branch ya Termux."
        rm -f "$STATE"
    else
        log "PUSH imeshindwa; local checkpoint imehifadhiwa."
    fi

    sleep 60
done
