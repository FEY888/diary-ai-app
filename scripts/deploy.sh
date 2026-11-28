#!/usr/bin/env bash
# EC2 서버에서 실행한다: 최신 main 받기 → 빌드 → 마이그레이션 → 서버 재시작
# 사용법: bash ~/diary-ai-app/scripts/deploy.sh
set -euo pipefail

cd "$(dirname "$0")/.."

# 배포가 잘못되면 이 커밋으로 코드만 되돌린다(git checkout <커밋> 후 빌드·재시작).
# DB 마이그레이션은 되돌리지 않으므로, 컬럼 삭제·이름 변경 같은 마이그레이션은 배포 전에 RDS 스냅샷을 찍는다.
echo "[deploy] 배포 전 버전: $(git log --oneline -1)"

# 서버에서 직접 고친 커밋이 있으면 병합하지 않고 멈춘다
git pull --ff-only origin main
echo "[deploy] 배포할 버전: $(git log --oneline -1)"

# shortcut: npm ci와 build가 기존 node_modules·dist를 지운다. 실행 중인 서버는 메모리에 올라간 코드로 계속 돌지만,
# 이 사이 서버가 죽으면 다시 못 뜬다. 서버를 여러 대로 늘리거나 무중단 배포가 필요해지면 별도 폴더에서 빌드 후 전환한다.
npm ci
npm run build

# 서버를 재시작하기 전에 실행한다. 마이그레이션이 실패하면 여기서 멈추고 기존 서버는 계속 돈다
npm run migration:run:prod

# 떠 있는 서버가 있을 때만 끈다. 끄기에 실패하면 set -e로 멈춘다
if forever list 2>/dev/null | grep -q "dist/main.js"; then
  forever stop dist/main.js
fi
npm run start:prod

