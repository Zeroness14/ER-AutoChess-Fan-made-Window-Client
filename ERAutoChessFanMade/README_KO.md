# ER AutoChess Fan made

ER AutoChess 웹사이트를 Windows 데스크톱 창에서 실행하는 비공식 팬 제작 클라이언트입니다.

## 기능
- 전용 Windows 창 및 전체 화면(F11)
- 새로고침(Ctrl+R), 확대/축소(Ctrl++, Ctrl+-, Ctrl+0)
- 뒤로/앞으로 이동 및 홈 버튼
- WebView2 사용자 프로필을 %LOCALAPPDATA% 아래에 저장하여 로그인 상태와 사이트 데이터 유지
- .NET 10 자체 포함(single-file) Windows x64 빌드

## 빌드
Windows 10/11 x64에서 PowerShell을 열고 다음을 실행합니다.

```powershell
.\build.ps1
```

출력: `publish\win-x64\ER AutoChess Fan made.exe`

Microsoft Edge WebView2 Evergreen Runtime이 필요합니다:
https://developer.microsoft.com/microsoft-edge/webview2/

이 프로그램은 ER AutoChess 웹사이트를 별도 창으로 실행하는 팬 제작 런처입니다. 게임 서버나 게임 로직을 변경하지 않으며, 원 사이트 운영자와 제휴·공식 관계가 없습니다. 웹사이트 자체의 성능 또는 서버 지연을 해결한다고 보장하지 않습니다.
