# PJSCAP

NAS 폴더를 GitHub에 자동으로 커밋/푸시합니다.

## 준비 (한 번만)

1. NAS에 git 설치 (Synology: 패키지 센터 "Git Server", QNAP: App Center 또는 Entware)
2. NAS에서 저장소 클론: `git clone git@github.com:pjscap2sandeul-eng/PJSCAP.git /volume1/PJSCAP`
3. 인증: SSH 키를 GitHub에 등록하거나 개인 액세스 토큰 사용
4. 커밋 작성자 설정:
   ```sh
   git -C /volume1/PJSCAP config user.name "NAS"
   git -C /volume1/PJSCAP config user.email "nas@example.com"
   ```
5. 수동 실행으로 확인: `sh /volume1/PJSCAP/scripts/nas-git-sync.sh /volume1/PJSCAP`

## 자동 실행 등록

**Synology**: 제어판 > 작업 스케줄러 > 생성 > 예약된 작업 > 사용자 정의 스크립트
- 사용자: 저장소 소유자 (SSH 키가 있는 계정)
- 일정: 예) 매일 1시간마다
- 명령: `sh /volume1/PJSCAP/scripts/nas-git-sync.sh /volume1/PJSCAP`

**QNAP**: `crontab -e` 에 추가
```
0 * * * * sh /share/PJSCAP/scripts/nas-git-sync.sh /share/PJSCAP
```

## 로그

`<저장소>/.git/nas-git-sync.log` 에 실행 결과가 남습니다.

## 주의

- GitHub는 100MB 넘는 파일을 거부합니다. 큰 파일은 `.gitignore`에 추가하세요.
- 다른 곳에서도 같은 브랜치를 수정하면 충돌이 날 수 있습니다. 실패 시 로그를 확인하세요.
