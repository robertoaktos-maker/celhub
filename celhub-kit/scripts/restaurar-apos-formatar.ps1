<#
.SYNOPSIS
  Restaura o PhoneBox a partir de E:\LGK500(phonebox) apos formatar o Windows.
  Recria as junctions em %LOCALAPPDATA%\PhoneBox e %APPDATA%\PhoneBox,
  adiciona platform-tools (adb) e tools\gh\bin (GitHub CLI) ao PATH do usuario,
  recria os atalhos e inicia o agente.
#>
$ErrorActionPreference = 'Stop'

$Root = $PSScriptRoot
$AppDir = Join-Path $Root 'app'
$AgentExe = Join-Path $AppDir 'PhoneBoxAgent.exe'
$ConfigDir = Join-Path $Root 'config'
$PlatformTools = Join-Path $Root 'platform-tools'
$GhBin = Join-Path $Root 'tools\gh\bin'

if (-not (Test-Path $AgentExe)) {
    throw "PhoneBoxAgent.exe nao encontrado em $AgentExe"
}
New-Item -ItemType Directory -Force -Path $ConfigDir | Out-Null

function Set-Junction([string]$LinkPath, [string]$TargetPath) {
    if (Test-Path -LiteralPath $LinkPath) {
        $item = Get-Item -LiteralPath $LinkPath -Force
        if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
            cmd /c "rmdir `"$LinkPath`"" | Out-Null
        } else {
            $backup = "$LinkPath.backup-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
            Move-Item -LiteralPath $LinkPath -Destination $backup -Force
            Write-Host "Pasta existente movida para: $backup" -ForegroundColor Yellow
        }
    }
    $parent = Split-Path $LinkPath -Parent
    New-Item -ItemType Directory -Force -Path $parent | Out-Null
    cmd /c "mklink /J `"$LinkPath`" `"$TargetPath`"" | Out-Null
    Write-Host "OK  $LinkPath -> $TargetPath" -ForegroundColor Green
}

Write-Host "`nRestaurando PhoneBox a partir de $Root ..." -ForegroundColor Cyan

Get-Process PhoneBoxAgent -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep -Milliseconds 500

Set-Junction (Join-Path $env:LOCALAPPDATA 'PhoneBox') $Root
Set-Junction (Join-Path $env:APPDATA 'PhoneBox') $ConfigDir

$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
if (-not $userPath) { $userPath = '' }
$parts = @($userPath -split ';' | Where-Object { $_ })
$changed = $false
foreach ($dirToAdd in @($PlatformTools, $GhBin)) {
    if ((Test-Path $dirToAdd) -and ($parts -notcontains $dirToAdd)) {
        $parts = @($parts + $dirToAdd)
        $env:Path = "$dirToAdd;$env:Path"
        $changed = $true
        Write-Host "OK  Adicionado ao PATH do usuario: $dirToAdd" -ForegroundColor Green
    }
}
if ($changed) {
    [Environment]::SetEnvironmentVariable('Path', ($parts -join ';'), 'User')
}

$shell = New-Object -ComObject WScript.Shell
$programs = [Environment]::GetFolderPath('Programs')
$startup = [Environment]::GetFolderPath('Startup')
foreach ($folder in @($programs, $startup)) {
    if ($folder -and (Test-Path $folder)) {
        $lnk = $shell.CreateShortcut((Join-Path $folder 'PhoneBox.lnk'))
        $lnk.TargetPath = $AgentExe
        $lnk.WorkingDirectory = $AppDir
        $lnk.Description = 'PhoneBox agent (E:\LGK500(phonebox))'
        $lnk.Save()
        Write-Host "OK  Atalho atualizado em $folder\PhoneBox.lnk" -ForegroundColor Green
    }
}

Start-Process -FilePath $AgentExe -WorkingDirectory $AppDir
Write-Host "`nPhoneBox iniciado! Editor disponivel em http://127.0.0.1:8765" -ForegroundColor Cyan
