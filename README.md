# Powerset

Windows에서 PowerShell 7, Windows Terminal, Oh My Posh, Yazi, Neovim을 하나의 흐름으로 사용하는 개인 개발환경 설정입니다.

## 빠른 설치 및 업데이트

[Powerset-Setup.exe 다운로드](https://github.com/kimdeokha-project/Powerset/releases/latest/download/Powerset-Setup.exe)

다운로드한 `Powerset-Setup.exe`를 실행하고 첫 화면에서 설치 또는 업데이트를 선택합니다. 진행 상황과 결과는 같은 창에서 확인하고 복사할 수 있습니다. PowerShell 7과 외부 도구는 WinGet(App Installer)으로 설치하므로 인터넷 연결이 필요합니다. 전체 기록은 화면에 표시된 `%LOCALAPPDATA%\Powerset\Setup\...\setup.log`에 남습니다.

설치 완료 후 같은 EXE를 다시 실행하면 마지막으로 설치한 버전과 최신 GitHub 릴리스를 비교합니다. 새 버전이 있으면 버전 번호를 표시하고 승인 후 다운로드합니다. 최신 상태라면 설정과 패키지를 그대로 두고 종료합니다. 설치에 실패한 버전은 다시 실행할 수 있습니다.

이미 설치된 패키지의 재설치를 테스트하려면 설치 후 PowerShell에서 `& "$env:LOCALAPPDATA\Powerset\Installer\Powerset.bat" --reinstall-packages`를 실행하고 `1`을 선택합니다. 재설치에는 WinGet이 제공하는 최신 버전이 사용될 수 있습니다.

| 상황 | 선택 | 동작 |
|---|---|---|
| 처음 설치 | Install Powerset | 필요한 도구를 준비하고 환경을 구성 |
| 기존 설치 업데이트 | Update an existing installation | 빠진 도구만 설치하고 프로젝트 설정을 갱신 |

1. 설치 프로그램은 WinGet 실행을 확인합니다. WinGet이 없으면 App Installer 등록을 시도하고, 필요한 경우 관리자 권한 확인 후 Microsoft의 WinGet 복구 도구를 실행합니다. 이후 `winget` 원본을 갱신하고 PowerShell 7, Windows Terminal, Oh My Posh, Git for Windows 중 빠진 패키지를 설치합니다.
2. PowerShell 7 실행을 확인한 뒤 설치 프로그램에 포함된 `install.ps1`과 설정 파일을 사용합니다. 단독 BAT를 실행하면 GitHub에서 설치 파일을 내려받습니다.
3. PowerShell 7에서 프로필과 Git 트리 도구를 구성한 뒤 Yazi와 검색 도구, Windows Terminal 단축키와 글꼴, Neovim과 LazyVim 설정을 차례대로 적용합니다.
4. 설치가 완료되면 Windows Terminal을 다시 열고 PowerShell 7 탭에서 `nvim`을 한 번 실행합니다. LazyVim 플러그인과 Tree-sitter 파서는 이때 설치됩니다.

WinGet 원본 갱신이 실패하면 기존 원본으로 설치를 시도합니다. 패키지 설치에 실패하면 한 번 재시도하고, 그래도 실패하면 나머지 패키지와 설정을 계속 처리합니다. PowerShell 7을 실행할 수 없으면 PowerShell 설정 단계는 건너뜁니다. 마지막에 완료하지 못한 항목을 CMD에 표시하므로 원인을 해결한 뒤 같은 CMD를 다시 실행할 수 있습니다. ZIP을 이미 풀었다면 설치는 `Install-Powerset.cmd`, 업데이트는 `Update-Powerset.cmd`로 시작할 수 있습니다.

업데이트는 PowerShell·Windows Terminal·Yazi·Neovim 설정을 백업하고 프로젝트가 관리하는 항목을 갱신합니다. 이미 설치된 패키지의 버전은 유지합니다. 직접 편집한 구버전 PowerShell 프로필 본문은 보존합니다. 저장소에서 제공하는 Neovim·Yazi 파일이나 powerset 단축키를 직접 수정했다면 백업에서 변경분을 확인할 수 있습니다.

완료 후 Windows Terminal의 PowerShell 7 탭을 다시 열고 다음 명령을 사용합니다.

```powershell
powerset --help
powerset keys       # Windows Terminal에 적용된 단축키
powerset doctor     # 주요 실행 파일이 현재 탭에서 보이는지 확인
```

## 포함 기능

- PowerShell 7용 Oh My Posh 프롬프트
- PSReadLine 자동완성 및 히스토리 검색
- `ll`, `touch`, `mkcd` 등 Unix 스타일 보조 명령
- Git 단축 명령
- Git 상태가 표시되는 디렉터리 트리와 커밋 그래프
- Yazi 터미널 파일 관리자
- 고대비 Yazi 테마와 넓은 미리보기 레이아웃
- LazyVim 기반 Neovim 코드 편집 환경
- Yazi ↔ Neovim 양방향 파일 탐색 연동
- Pyright와 다중 언어 LSP, Treesitter 문법 강조, Tab 자동완성
- zoxide 디렉터리 빠른 이동
- Windows Terminal 탭 및 Vim 스타일 패널 조작
- 변경 전 PowerShell 프로필과 Windows Terminal 설정 자동 백업

## 요구 사항

- Windows 10 또는 Windows 11
- [PowerShell 7](https://learn.microsoft.com/powershell/scripting/install/installing-powershell-on-windows)
- [Windows Terminal](https://learn.microsoft.com/windows/terminal/install)
- `winget`
- Git for Windows

PowerShell 7과 Windows Terminal이 없다면 먼저 설치합니다.

```powershell
winget source update
winget install --id Microsoft.PowerShell --exact --source winget
winget install --id Microsoft.WindowsTerminal --exact --source winget
winget install --id JanDeDobbeleer.OhMyPosh --exact --source winget
```

설치 후 Windows Terminal의 PowerShell 7 탭에서 나머지 명령을 실행합니다.

설치와 업데이트는 현재 사용자에게 Microsoft의 `Cascadia Code NF`를 설치하고 Windows Terminal의 PowerShell 7 프로필에 11pt로 적용합니다. 설치 후 Windows Terminal을 완전히 닫았다 다시 엽니다. 새 글꼴이 아직 보이지 않으면 Windows에서 로그아웃한 뒤 다시 로그인합니다.

## 설치 문제 해결: 도구가 없거나 프롬프트가 기본 모양일 때

CMD 마지막에 표시되는 실패 항목을 확인하세요. `$PROFILE` 파일이 생성된 뒤에도 eza, Yazi, Neovim 등의 패키지는 추가 설치가 필요할 수 있습니다.

### 1. 현재 환경 확인

PowerShell 7 탭에서 실행합니다.

```powershell
$PSVersionTable.PSVersion
$PROFILE
Test-Path $PROFILE
'git','winget','oh-my-posh','eza','yazi','zoxide','nvim','lazygit','fd','rg' | ForEach-Object {
    $cmd = Get-Command $_ -ErrorAction SilentlyContinue
    if ($cmd) { "[OK] $_" } else { "[MISSING] $_" }
}
'gst','gtree','gfiles','y','z','reload' | ForEach-Object {
    $cmd = Get-Command $_ -ErrorAction SilentlyContinue
    if ($cmd) { "[OK] $_" } else { "[MISSING] $_" }
}
```

### 2. winget의 msstore 인증서 오류 우회

`0x8a15005e` 또는 `원본을 검색하는 동안 실패함: msstore`가 표시되면 패키지 ID를 지정할 때 **`--source winget`**을 사용해 Store 원본 검색을 피합니다. 네트워크 인증서 검증을 비활성화하지 마세요.

```powershell
winget install --id JanDeDobbeleer.OhMyPosh --exact --source winget
winget install --id eza-community.eza --exact --source winget
winget install --id sxyazi.yazi --exact --source winget
winget install --id sharkdp.fd --exact --source winget
winget install --id BurntSushi.ripgrep.MSVC --exact --source winget
winget install --id junegunn.fzf --exact --source winget
winget install --id ajeetdsouza.zoxide --exact --source winget
winget install --id 7zip.7zip --exact --source winget
winget install --id jqlang.jq --exact --source winget
winget install --id Neovim.Neovim --exact --source winget
winget install --id JesseDuffield.lazygit --exact --source winget
winget install --id tree-sitter.tree-sitter-cli --exact --source winget
winget install --id BrechtSanders.WinLibs.POSIX.UCRT --exact --source winget
winget install --id OpenJS.NodeJS.LTS --exact --source winget
```

스크립트는 이제 공통 `scripts/install-winget-package.ps1` 함수를 사용하며, `--source winget`을 지정하고 이미 설치된 패키지를 확인합니다.

### 3. 설치 상태와 프로필 적용 점검

새 PowerShell 7 터미널을 연 뒤 도구를 다시 점검합니다. `$PROFILE`이 실제로 가리키는 파일을 확인하고, 기존 프로필을 덮어쓰기 전에 백업 상태를 검토하세요.

```powershell
Test-Path $PROFILE
Get-Command oh-my-posh,eza,yazi,zoxide,nvim -ErrorAction SilentlyContinue
Get-Command gst,gtree,gfiles,y,z -ErrorAction SilentlyContinue
```

PowerShell의 현재 호스트 프로필과 스크립트의 대상 경로가 다른 경우 사용자 설정이 반영되지 않을 수 있습니다. Windows Terminal 설정 경로는 설치 방식에 따라 달라질 수 있으므로 `settings.json` 존재 여부도 확인하세요.

## PowerShell에서 직접 설치

저장소를 복제합니다.

```powershell
git clone https://github.com/kimdeokha-project/Powerset.git
cd Powerset
```

전체 환경을 한 번에 설치합니다. PowerShell 7에서 실행해야 하며, 기존 프로필과 터미널 설정은 백업됩니다.

```powershell
pwsh -NoProfile -File .\install.ps1
```

이미 설치한 환경에 최신 설정을 적용하는 명령은 다음과 같습니다.

```powershell
pwsh -NoProfile -File .\install.ps1 -Update
```

아래 개별 설치 명령은 필요한 구성만 다시 적용할 때 사용합니다.

현재 PowerShell 프로필을 구성합니다.

```powershell
pwsh -NoProfile -File .\scripts\setup-powershell.ps1
```

Yazi와 검색 도구를 설치하고 Windows Terminal을 구성합니다.

```powershell
pwsh -NoProfile -File .\scripts\setup-terminal-workspace.ps1
```

완료되면 Windows Terminal을 완전히 닫았다가 다시 실행합니다.

Neovim과 LazyVim 설정을 설치합니다.

```powershell
pwsh -NoProfile -File .\scripts\setup-neovim.ps1
```

터미널을 다시 시작한 뒤 `nvim`을 처음 실행하면 LazyVim이 플러그인을 내려받고 Tree-sitter가 문법 파서를 빌드합니다. 설치가 끝날 때까지 Neovim을 열어 둡니다.

## 단축키

| 기능 | 단축키 |
|---|---|
| 새 탭 | `Ctrl+T` |
| 좌우 분할 | `Alt+\` |
| 상하 분할 | `Alt+-` |
| 패널 닫기 | `Ctrl+W` |
| 패널 이동 | `Alt+H/J/K/L` |
| 패널 크기 조절 | `Alt+Shift+H/J/K/L` |
| 자동 방향 분할 | `Alt+Shift+D` |
| 현재 패널 확대/복원 | `Ctrl+Shift+Enter` |

`H/J/K/L` 방향은 Vim과 동일하게 왼쪽/아래/위/오른쪽입니다.
Windows Terminal이 이 키를 먼저 처리하므로 PowerShell에서 `Alt+H`, `Alt+L`, `Alt+-`에 배정된 PSReadLine 기능은 해당 키로 호출할 수 없습니다.

## 파일 탐색과 디렉터리 이동

```powershell
y
```

Yazi가 현재 디렉터리에서 열립니다. `q`로 종료하면 Yazi에서 선택한 디렉터리가 PowerShell의 현재 경로가 됩니다. 경로를 변경하지 않고 종료하려면 `Q`를 사용합니다.

최근 방문한 디렉터리는 zoxide로 빠르게 이동할 수 있습니다.

```powershell
z project
```

## Git 트리 보기

현재 폴더의 파일 구조와 각 파일의 Git 상태를 함께 표시합니다. 기본 깊이는 3단계입니다.

```powershell
tree
tree . 2
tree src 5
```

브랜치와 커밋 이력을 그래프로 표시합니다.

```powershell
gtree
```

변경된 파일만 간단히 확인합니다.

```powershell
gfiles
```

이 기능만 설치하거나 다시 적용하려면 다음을 실행합니다.

```powershell
pwsh -NoProfile -File .\scripts\setup-git-tree.ps1
```

## Neovim 통합

PowerShell에서 파일이나 프로젝트를 엽니다.

```powershell
nvim README.md
nvim .
```

Yazi에서 텍스트 또는 코드 파일에 Enter를 누르면 같은 터미널에서 Neovim으로 열립니다. Neovim에서는 다음 키를 사용합니다.

| 기능 | Neovim 단축키 |
|---|---|
| 현재 파일 위치에서 Yazi | `<Space>e` |
| 현재 작업 폴더에서 Yazi | `<Space>E` |
| 마지막 Yazi 세션 복귀 | `<Space>-` |
| 창 이동 | `Ctrl+H/J/K/L` |
| 창 크기 조절 | `Alt+Shift+H/J/K/L` |
| 저장 | `Ctrl+S` |
| 버퍼 닫기 | `<Space>q` |

Neovim 안에서 열린 Yazi는 `F1`로 전체 키 도움말을 확인할 수 있습니다. 선택 파일을 세로 분할로 열려면 `Ctrl+V`, 가로 분할은 `Ctrl+X`, 새 탭은 `Ctrl+T`를 사용합니다.

### 지원 언어와 편집 기능

| 언어/형식 | 기본 지원 |
|---|---|
| Python | Pyright, Ruff 연동, 타입 진단, 자동완성 |
| C/C++ | clangd, 헤더 이동, 진단, 자동완성 |
| C#/.NET | Roslyn 기반 기능, 프로젝트 탐색, 진단 |
| JavaScript/TypeScript | TypeScript 언어 서버, 자동 import, 진단 |
| Lua | lua-language-server 및 Neovim API 완성 |
| PowerShell | PowerShell Editor Services |
| JSON/YAML/TOML | 스키마 기반 완성 및 검증 |
| Markdown | 문법 강조와 문서 편집 지원 |

입력 중 자동완성 메뉴가 나타나며 `Tab`으로 선택 항목을 확정하고 `Shift+Tab`으로 이전 항목을 선택합니다. 함수 설명과 매개변수 도움말도 자동 표시됩니다. Treesitter와 Tokyo Night 테마가 키워드, 문자열, 함수, 타입, 주석 등을 색상으로 구분합니다.

Neovim 안에서 설치 및 연결 상태를 확인할 수 있습니다.

```vim
:Mason
:LspInfo
:checkhealth
```

### Yazi 화면만 다시 적용

선택 위치, 폴더, 파일 종류와 팝업의 대비를 높인 테마만 다시 적용할 수 있습니다.

```powershell
pwsh -NoProfile -File .\scripts\apply-yazi-appearance.ps1
```

적용 후 실행 중인 Yazi를 종료하고 `y`로 다시 실행합니다. 기존 Yazi 설정은 `.bak`으로 백업됩니다.

## 단축키만 다시 적용

전체 도구를 다시 설치하지 않고 Windows Terminal 단축키만 갱신하려면 다음을 실행합니다.

```powershell
pwsh -NoProfile -File .\scripts\update-terminal-keybindings.ps1
```

## Neovim 첫 실행 오류 해결

- `setup-neovim.ps1`은 `tree-sitter` CLI를 설치합니다. `gcc`나 `cl`이 없으면 WinLibs GCC를 설치하고, `npm`이 없으면 Pyright 및 다른 언어 서버 설치에 필요한 Node.js LTS를 설치합니다. .NET 개발에 Mason의 .NET 도구를 사용하려면 [.NET SDK](https://dotnet.microsoft.com/download)도 설치합니다.
- 설치 후 Windows Terminal을 완전히 닫았다가 다시 엽니다. `tree-sitter --version`으로 CLI를 확인하고 Neovim에서 `:checkhealth lazyvim nvim-treesitter`를 실행합니다.
- 이전 설치에서 업그레이드할 때는 `:Lazy sync`로 플러그인을 동기화하고 Neovim을 다시 열어 `:TSUpdate`를 실행합니다. 언어 도구 설치 상태는 `:Mason`에서 확인합니다.

## Codex CLI 입력 문제 해결 (Windows)

Codex 화면에서 입력이 안 되거나 붙여넣기가 실패하는 현상은 PowerShell 프로필과 무관한 Codex/터미널 TUI 문제일 수도 있습니다. 먼저 아래처럼 PowerShell 7의 프로필을 제외하고 재현 여부를 확인합니다.

```powershell
codex --version
pwsh -NoProfile
codex
```

- 직접 타이핑은 되지만 붙여넣기만 실패하면 `Ctrl+Shift+V` 또는 우클릭 붙여넣기를 시험합니다. 일부 Codex CLI 버전은 `Ctrl+V`를 이미지 붙여넣기로 해석합니다.
- 타이핑한 글자만 보이지 않으면 Windows Terminal 창 크기를 변경하여 TUI 다시 그리기 문제인지 확인합니다.
- `pwsh -NoProfile`에서도 동일하면 PowerShell 프로필을 무작정 지우지 말고 Codex 버전과 터미널 환경을 점검합니다. 정상 작동하는 버전이 있는 경우 변경 이력을 검토하세요.

## 백업과 복구

스크립트는 파일을 변경하기 전에 같은 디렉터리에 타임스탬프가 포함된 `.bak` 파일을 만듭니다.

- PowerShell 프로필: `Documents\PowerShell\Microsoft.PowerShell_profile.ps1.*.bak`
- Windows Terminal: `%LOCALAPPDATA%\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json.*.bak`

복구하려면 터미널을 종료하고 원하는 백업 파일을 원래 파일명으로 복사합니다.

## 새 릴리스 만들기

배포할 커밋을 체크아웃하고 아래 명령으로 `Powerset.zip`을 만듭니다.

```powershell
git archive --format=zip --output="$env:TEMP\Powerset.zip" HEAD README.md Powerset.bat Install-Powerset.cmd Update-Powerset.cmd install.ps1 config modules scripts
```

`main`에서 `.github/release-version`을 갱신하면 GitHub Actions가 Inno Setup으로 `Powerset-Setup.exe`를 만들고 기존 BAT·ZIP 파일과 함께 [GitHub Releases](https://github.com/kimdeokha-project/Powerset/releases)에 게시합니다.

## 저장소 구조

```text
Powerset/
├─ README.md
├─ Powerset.bat
├─ Powerset.cmd
├─ Install-Powerset.cmd
├─ Update-Powerset.cmd
├─ install.ps1
├─ modules/Powerset/
├─ config/
│  ├─ nvim/
│  └─ yazi/
└─ scripts/
   ├─ setup-powershell.ps1
   ├─ setup-git-tree.ps1
   ├─ setup-terminal-workspace.ps1
   ├─ apply-yazi-appearance.ps1
   ├─ setup-neovim.ps1
   └─ update-terminal-keybindings.ps1
```

## 참고

- Windows Terminal 설정은 사용자별 `settings.json`을 수정합니다.
- `Ctrl+W`는 PowerShell의 단어 삭제 기능보다 Windows Terminal의 패널 닫기 기능이 우선합니다.
- Yazi 파일 형식 감지를 위해 Git for Windows의 `file.exe`를 사용합니다.
- 스크립트는 개인 설정 파일을 포함하지 않으며 토큰이나 비밀번호를 저장하지 않습니다.
