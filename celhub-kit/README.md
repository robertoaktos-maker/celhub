# CelHub Kit

**Desenvolvido por Roberto Félix Vieira**

Conjunto de utilitários portáteis, presets, sensores e SDKs de webhook do **CelHub**.

## Conteúdo
- `presets/celhub-lgk500-preset.json`: configuração pronta para celulares antigos (Android 6.0 / LG K500), páginas **Audio Deck** e **OpenUltron**, tela sempre acesa com PC ligado + standby ao desligar e regras automáticas.
- `scripts/aplicar-preset-celhub.py`: aplica o preset no agente rodando em `http://127.0.0.1:8765`.
- `scripts/instalar-no-lgk500.bat` / `.ps1`: instala WebView 106 + APK + otimizações no LG K500 via ADB.
- `scripts/restaurar-apos-formatar.bat` / `.ps1`: restaura junctions, `PATH` (`adb` + `gh`) e atalhos do Windows após formatação.
- `sensors/LibreHardwareMonitor.config`: habilita o servidor local do LibreHardwareMonitor em `127.0.0.1:8085` minimizado na bandeja.
- `sdk/celhub_client.py` & `sdk/celhub-push.ps1`: SDKs leves (zero dependências) para enviar métricas e notificações ao painel.
