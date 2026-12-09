#!/bin/sh
# NAS 폴더 변경분을 GitHub에 자동 커밋/푸시합니다.
# 사용법: nas-git-sync.sh [저장소 경로]
# NAS 작업 스케줄러에 등록해 주기적으로 실행하세요.

set -eu

# 작업 스케줄러는 PATH가 짧아 Synology Git Server 경로를 직접 추가합니다.
export PATH="/usr/local/bin:/var/packages/Git/target/bin:$PATH"

REPO_DIR="${1:-${REPO_DIR:-/volume1/PJSCAP}}"   # Synology 예시 경로. QNAP는 /share/... 
BRANCH="${BRANCH:-main}"
REMOTE="${REMOTE:-origin}"
LOG_FILE="${LOG_FILE:-$REPO_DIR/.git/nas-git-sync.log}"
LOCK_DIR="${LOCK_DIR:-/tmp/nas-git-sync.lock}"

log() { echo "$(date '+%Y-%m-%d %H:%M:%S') $*" >> "$LOG_FILE"; }

# 동시 실행 방지
if ! mkdir "$LOCK_DIR" 2>/dev/null; then
  echo "이미 실행 중입니다: $LOCK_DIR" >&2
  exit 0
fi
trap 'rmdir "$LOCK_DIR"' EXIT INT TERM

cd "$REPO_DIR"
log "시작 ($REPO_DIR, $BRANCH)"

# GitHub는 100MB 넘는 파일을 거부하므로, 95MB 넘는 파일은 자동으로 제외합니다.
EXCLUDE_FILE=".git/info/exclude"
mkdir -p .git/info
touch "$EXCLUDE_FILE"
find . -path ./.git -prune -o -type f -size +97280k -print | while IFS= read -r f; do
  p="/${f#./}"
  if ! grep -qxF "$p" "$EXCLUDE_FILE"; then
    echo "$p" >> "$EXCLUDE_FILE"
    git rm -q --cached --ignore-unmatch -- "${f#./}" >/dev/null 2>&1 || true
    log "경고: 95MB 초과 파일 제외 $p"
  fi
done

git add -A
if git diff --cached --quiet; then
  log "변경 없음"
else
  git commit -q -m "NAS 자동 동기화: $(date '+%Y-%m-%d %H:%M')"
  log "커밋: $(git rev-parse --short HEAD)"
fi

# 원격 변경분을 먼저 받아 충돌을 줄입니다.
if ! git pull -q --rebase "$REMOTE" "$BRANCH" >> "$LOG_FILE" 2>&1; then
  git rebase --abort >/dev/null 2>&1 || true
  log "오류: pull 실패 (충돌 가능). 수동 확인 필요"
  exit 1
fi

if git push -q "$REMOTE" "HEAD:$BRANCH" >> "$LOG_FILE" 2>&1; then
  log "푸시 완료"
else
  log "오류: push 실패 (인증 또는 네트워크 확인)"
  exit 1
fi
