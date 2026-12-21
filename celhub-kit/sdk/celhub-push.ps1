<#
.SYNOPSIS
  Envia valores ou notificacoes para o painel CelHub no LG K500 via webhook local.
.EXAMPLE
  .\celhub-push.ps1 -Key openultron_status -Value "Online" -Sub "Pronto" -Level ok
  .\celhub-push.ps1 -Key openultron_progress -Value "100" -Progress 100 -Level ok
  .\celhub-push.ps1 -Notify -Title "OpenUltron" -Text "Build concluido!" -Level ok -Page openultron
#>
param(
    [string]$Key,
    [string]$Value,
    [string]$Sub,
    [ValidateSet('', 'ok', 'warn', 'error')]
    [string]$Level = '',
    [Nullable[int]]$Progress = $null,
    [switch]$Notify,
    [string]$Title = 'OpenUltron',
    [string]$Text = '',
    [string]$Page = '',
    [string]$BaseUrl = 'http://127.0.0.1:8765'
)

$ErrorActionPreference = 'Stop'

if ($Notify) {
    $body = @{ title = $Title; text = $Text }
    if ($Level) { $body.level = $Level }
    if ($Page) { $body.page = $Page }
    $json = $body | ConvertTo-Json -Compress
    Invoke-RestMethod -Method Post -Uri "$BaseUrl/api/notify" -ContentType 'application/json; charset=utf-8' -Body ([Text.Encoding]::UTF8.GetBytes($json)) | Out-Null
    Write-Host "OK  Notificacao enviada para o LG K500" -ForegroundColor Green
} elseif ($Key) {
    $body = @{ value = $Value }
    if ($Sub) { $body.sub = $Sub }
    if ($Level) { $body.level = $Level }
    if ($null -ne $Progress) { $body.progress = $Progress }
    $json = $body | ConvertTo-Json -Compress
    Invoke-RestMethod -Method Post -Uri "$BaseUrl/api/push/$Key" -ContentType 'application/json; charset=utf-8' -Body ([Text.Encoding]::UTF8.GetBytes($json)) | Out-Null
    Write-Host "OK  Chave '$Key' atualizada no CelHub" -ForegroundColor Green
} else {
    throw 'Informe -Key <chave> -Value <valor> ou use -Notify -Title <titulo> -Text <mensagem>.'
}
