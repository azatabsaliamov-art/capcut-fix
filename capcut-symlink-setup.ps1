#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Настройка символической ссылки для CapCut.
.DESCRIPTION
    1. Завершает все процессы CapCut
    2. Переименовывает папку CapCut в CapCut_OLD
    3. Создаёт символическую ссылку на A:\CAPCUT
#>

$CapCutPath = "C:\Users\azata\AppData\Local\CapCut"
$CapCutOldPath = "C:\Users\azata\AppData\Local\CapCut_OLD"
$TargetPath = "A:\CAPCUT"

Write-Host "================================================" -ForegroundColor Cyan
Write-Host "   CapCut Symlink Setup Script" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""

# ── Шаг 1: Завершение процессов CapCut ──────────────────────────────────────
Write-Host "[1/3] Завершение процессов CapCut..." -ForegroundColor Yellow

$processes = Get-Process -Name "*CapCut*" -ErrorAction SilentlyContinue

if ($processes) {
    foreach ($proc in $processes) {
        try {
            $proc | Stop-Process -Force
            Write-Host "      OK  Процесс завершён: $($proc.Name) (PID $($proc.Id))" -ForegroundColor Green
        } catch {
            Write-Host "      ERR Не удалось завершить: $($proc.Name) (PID $($proc.Id)) — $($_.Exception.Message)" -ForegroundColor Red
        }
    }
    # Ждём полного завершения
    Start-Sleep -Seconds 2
} else {
    Write-Host "      INFO Запущенных процессов CapCut не найдено." -ForegroundColor Gray
}

Write-Host ""

# ── Шаг 2: Переименование существующей папки ────────────────────────────────
Write-Host "[2/3] Переименование папки CapCut в CapCut_OLD..." -ForegroundColor Yellow

if (Test-Path $CapCutPath) {
    # Если CapCut_OLD уже существует — удаляем её, чтобы не было конфликта
    if (Test-Path $CapCutOldPath) {
        try {
            Remove-Item -Path $CapCutOldPath -Recurse -Force
            Write-Host "      INFO Старая папка CapCut_OLD удалена." -ForegroundColor Gray
        } catch {
            Write-Host "      ERR  Не удалось удалить CapCut_OLD: $($_.Exception.Message)" -ForegroundColor Red
            exit 1
        }
    }

    try {
        Rename-Item -Path $CapCutPath -NewName "CapCut_OLD" -Force
        Write-Host "      OK  Папка переименована: $CapCutPath  ->  $CapCutOldPath" -ForegroundColor Green
    } catch {
        Write-Host "      ERR Не удалось переименовать папку: $($_.Exception.Message)" -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host "      INFO Папка '$CapCutPath' не найдена — переименование не требуется." -ForegroundColor Gray
}

Write-Host ""

# ── Шаг 3: Создание символической ссылки ────────────────────────────────────
Write-Host "[3/3] Создание символической ссылки..." -ForegroundColor Yellow
Write-Host "      Источник : $CapCutPath"
Write-Host "      Цель     : $TargetPath"

if (-not (Test-Path $TargetPath)) {
    Write-Host "      WARN Целевая папка '$TargetPath' не существует." -ForegroundColor Yellow
    Write-Host "           Символическая ссылка будет создана, но она может не работать" -ForegroundColor Yellow
    Write-Host "           до тех пор, пока диск A: не будет подключён и папка не создана." -ForegroundColor Yellow
}

try {
    # New-Item с ItemType SymbolicLink требует PowerShell 5.1+ и прав администратора
    $link = New-Item -ItemType SymbolicLink -Path $CapCutPath -Target $TargetPath -Force
    Write-Host "      OK  Символическая ссылка создана:" -ForegroundColor Green
    Write-Host "          $($link.FullName)  ->  $($link.Target)" -ForegroundColor Green
} catch {
    Write-Host "      ERR Не удалось создать ссылку через New-Item: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "      Попытка через cmd mklink..." -ForegroundColor Yellow
    try {
        $result = cmd /c mklink /D "`"$CapCutPath`"" "`"$TargetPath`"" 2>&1
        if ($LASTEXITCODE -eq 0) {
            Write-Host "      OK  $result" -ForegroundColor Green
        } else {
            Write-Host "      ERR mklink завершился с ошибкой: $result" -ForegroundColor Red
            exit 1
        }
    } catch {
        Write-Host "      ERR mklink тоже не удался: $($_.Exception.Message)" -ForegroundColor Red
        exit 1
    }
}

Write-Host ""
Write-Host "================================================" -ForegroundColor Cyan
Write-Host "   Готово! Все шаги выполнены успешно." -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan
