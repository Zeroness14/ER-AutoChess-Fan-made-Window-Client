# ER AutoChess Fan made

기존 저장소의 현재 소스 트리를 ER AutoChess 전용 Windows 클라이언트로 교체했습니다.

- 프로젝트 소스: [ERAutoChessFanMade](ERAutoChessFanMade/)
- Windows x64 자동 빌드: GitHub Actions의 **Build and self-sign ER AutoChess Fan made**
- 자동 실행: main 브랜치에 push 또는 Actions에서 수동 실행
- 결과물: ER-AutoChess-Fan-made-win-x64 Artifact

각 실행은 GitHub Actions 임시 Windows 러너에서 .NET 10 단일 실행 파일을 빌드하고, 일회성 RSA-3072 자체 서명 코드 서명 인증서를 생성해 EXE에 SHA-256 Authenticode 서명을 적용합니다. 서명 검증 후 EXE, 공개 CER, 인증서 신뢰 등록 스크립트, SHA256 체크섬을 Artifact로 올리고 개인 키는 러너에서 폐기합니다.

주의: 자체 서명 인증서는 Windows에서 기본 신뢰되지 않습니다. EXE와 CER의 출처를 확인한 뒤에만 본인 PC에 공개 인증서를 설치하세요. SmartScreen 경고가 사라진다는 보장은 없습니다. Microsoft Edge WebView2 Runtime도 필요합니다.

이 프로그램은 ER AutoChess 웹사이트를 WebView2 창에서 실행하는 비공식 팬 제작 런처입니다. 원 사이트 운영자와 제휴·공식 관계가 없습니다.

🔗 바로가기

👉 게임 플레이 (PC · 모바일): https://erautochess.erworlds.app/

💬 공식 디스코드: https://discord.gg/s8reUarf9C

📺 제작자(량립님) 유튜브: https://www.youtube.com/@Ryanrip
