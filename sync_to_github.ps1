# KnowToDo -> arpes040506/KnowToDo Sync Script (Windows PowerShell)
# Works even from a downloaded ZIP folder (no .git needed) and handles missing Git cleanly.

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

$RepoUrl = "https://github.com/arpes040506/KnowToDo.git"
$UploadUrl = "https://github.com/arpes040506/KnowToDo/upload/main"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

function Find-GitExe {
    $cmd = Get-Command git -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }

    $candidates = @(
        "C:\Program Files\Git\cmd\git.exe",
        "C:\Program Files\Git\bin\git.exe",
        "C:\Program Files (x86)\Git\cmd\git.exe",
        "$env:LOCALAPPDATA\Programs\Git\cmd\git.exe"
    )
    foreach ($p in $candidates) {
        if (Test-Path $p) { return $p }
    }
    return $null
}

Write-Host ""
Write-Host "=====================================================" -ForegroundColor Cyan
Write-Host "  KnowToDo 기존 GitHub 저장소 동기화 도우미" -ForegroundColor Cyan
Write-Host "=====================================================" -ForegroundColor Cyan
Write-Host ""

$GitExe = Find-GitExe

if (-not $GitExe) {
    Write-Host "[안내] 이 PC에 Git이 아직 설치되어 있지 않습니다." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "  1) Git 설치 없이 바로 GitHub 웹에서 업로드 (추천 · 10초 완료)" -ForegroundColor Green
    Write-Host "  2) 지금 Git 자동 설치(winget) 후 자동 푸시 진행" -ForegroundColor White
    Write-Host ""
    $choice = Read-Host "원하는 번호를 입력하세요 (1 또는 2, 기본값 1)"

    if ($choice -eq "2") {
        $winget = Get-Command winget -ErrorAction SilentlyContinue
        if ($winget) {
            Write-Host "`n[설치 중] Git for Windows를 자동으로 설치하고 있습니다..." -ForegroundColor Yellow
            & winget install --id Git.Git -e --source winget --accept-package-agreements --accept-source-agreements
            $GitExe = Find-GitExe
        }
        if (-not $GitExe) {
            Write-Host "`n[안내] 자동 설치를 완료하지 못했습니다. Git 다운로드 페이지를 엽니다." -ForegroundColor Yellow
            Start-Process "https://git-scm.com/download/win"
            Write-Host "Git 설치 후 이 파일(sync_to_github.bat)을 다시 실행해 주세요." -ForegroundColor Cyan
            exit 0
        }
    } else {
        Write-Host "`n[안내] 브라우저에 GitHub 업로드 페이지와 현재 폴더를 함께 엽니다." -ForegroundColor Green
        Write-Host "       index.html, updates.json, ads.txt 3개 파일을 브라우저로 끌어다 놓고" -ForegroundColor Green
        Write-Host "       하단 [Commit changes] 버튼만 누르면 1~2분 내 사이트에 반영됩니다!" -ForegroundColor Green
        Start-Process $UploadUrl
        Start-Process "explorer.exe" $ScriptDir
        exit 0
    }
}

Write-Host "[1/4] 기존 저장소(arpes040506/KnowToDo)를 안전하게 불러오는 중..." -ForegroundColor Yellow
$TempRepo = Join-Path $env:TEMP ("knowtodo_sync_" + [Guid]::NewGuid().ToString("N").Substring(0, 8))

try {
    & $GitExe clone --depth 1 --branch main $RepoUrl $TempRepo
    if ($LASTEXITCODE -ne 0) {
        throw "저장소를 불러오지 못했습니다. 인터넷 연결 또는 GitHub 로그인 상태를 확인해 주세요."
    }

    Write-Host "[2/4] 최신 웹사이트 & iOS PWA 파일 복사 중..." -ForegroundColor Yellow
    $DestAssets = Join-Path $TempRepo "assets"
    if (Test-Path $DestAssets) {
        Remove-Item -Path $DestAssets -Recurse -Force -ErrorAction SilentlyContinue
    }
    Get-ChildItem -Path $TempRepo -Filter "workbox-*.js" -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue

    $ExcludeItems = @(".git", "sync_to_github.bat", "sync_to_github.ps1")
    Get-ChildItem -Path $ScriptDir -Force | Where-Object { $ExcludeItems -notcontains $_.Name } | ForEach-Object {
        Copy-Item -Path $_.FullName -Destination (Join-Path $TempRepo $_.Name) -Recurse -Force
    }

    Push-Location $TempRepo
    try {
        $userName = & $GitExe config user.name 2>$null
        $userEmail = & $GitExe config user.email 2>$null
        if (-not $userName) { & $GitExe config user.name "arpes040506" }
        if (-not $userEmail) { & $GitExe config user.email "arpes0506@gmail.com" }

        & $GitExe add -A
        $changes = & $GitExe status --porcelain
        if (-not $changes) {
            Write-Host "`n[완료] 이미 최신 상태입니다! 변경할 내용이 없습니다." -ForegroundColor Green
            exit 0
        }

        Write-Host "[3/4] 변경 사항 커밋 중..." -ForegroundColor Yellow
        & $GitExe commit -m "Update KnowToDo official website and installable iOS PWA (V3.0.3)"

        Write-Host "[4/4] GitHub(origin/main)으로 푸시 중... (로그인 창이 뜨면 승인해 주세요)" -ForegroundColor Yellow
        & $GitExe push origin main
        if ($LASTEXITCODE -ne 0) {
            throw "GitHub 푸시에 실패했습니다. GitHub 로그인 창에서 인증 후 다시 시도해 주세요."
        }

        Write-Host "`n[성공] 동기화가 완료되었습니다! 1~2분 후 https://arpes040506.github.io/KnowToDo/ 에 반영됩니다." -ForegroundColor Green
    } finally {
        Pop-Location
    }
} finally {
    if (Test-Path $TempRepo) {
        Remove-Item -Path $TempRepo -Recurse -Force -ErrorAction SilentlyContinue
    }
}
