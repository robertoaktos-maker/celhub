# CelHub

**CelHub** transforma um celular Android antigo (testado em produção no **LG K500 / Android 6.0.1**) em um **painel de mesa local-first, monitor de hardware, Control Deck touch e central de automação/IA** para Windows, Linux e macOS — **sem nuvem, sem conta, sem root e sem telemetria**.

> Baseado no projeto open-source [ersinkoc/phonebox](https://github.com/ersinkoc/phonebox), distribuído sob a [Licença MIT](LICENSE).

---

## Principais Recursos

* **100% Local & Privado:** conecta via cabo **USB (ADB reverse tunnel)** ou **Wi-Fi / Tailscale** com certificado TLS pinado.
* **Grid Flexível `12×6`:** mais de 160 widgets, 35+ templates e editor visual no navegador (`http://127.0.0.1:8765`).
* **Control Deck:** mixer de volume por aplicativo, botão de microfone em 1 toque, controle de mídia, macros e atalhos.
* **Central de Agentes de IA:** acompanha sessões, cotas e aprovações (`Allow` / `Deny`) de ferramentas como **Antigravity**, **Claude Code**, **Codex** e **OpenCode**.
* **Motor de Regras (`Rules Engine`):** troca automática de página quando uma IA aguarda aprovação, o microfone entra em uso, música começa a tocar, o PC fica ocioso ou a temperatura sobe.
* **Webhooks Locais:** `/api/push/<chave>`, `/api/notify` e `/api/goto/<página>` para integrar seus scripts e projetos em segundos.

---

## Diferenciais do CelHub (`celhub-kit/`)

Além do agente desktop (`.NET 10`) e do app Android (`Kotlin + WebView`), este repositório inclui o **`celhub-kit/`**, pronto para uso real em hardware antigo e instalações portáteis fora do disco `C:`:

| Pasta / Arquivo | O que faz |
|---|---|
| `celhub-kit/presets/celhub-lgk500-preset.json` | Preset otimizado para celulares antigos (`noShadows`, `idleDimMin`, acompanhamento de bloqueio do Windows, lembretes de carga 40–80%, páginas **Audio Deck** e **OpenUltron** + 6 regras automáticas). |
| `celhub-kit/scripts/aplicar-preset-celhub.py` | Aplica o preset completo via API local (`PUT /api/settings`) com validação em tempo real. |
| `celhub-kit/scripts/instalar-no-lgk500.ps1` / `.bat` | Instala em 1 clique o **Android System WebView 106.0.5249.126 (`armeabi-v7a`)** + APK do CelHub + otimizações (brilho 45%, Não Perturbe, animações `0.5x`) via ADB. |
| `celhub-kit/scripts/restaurar-apos-formatar.ps1` / `.bat` | Restauração pós-formatação do Windows: recria junctions (`%LOCALAPPDATA%` e `%APPDATA%`), adiciona `platform-tools` ao `PATH`, recria atalhos e sobe o agente a partir de outro disco (ex.: `E:`). |
| `celhub-kit/sensors/LibreHardwareMonitor.config` | Configuração pronta do **LibreHardwareMonitor** em `127.0.0.1:8085` (minimizado na bandeja) para leitura de temperaturas de CPU/GPU e ventoinhas. |
| `celhub-kit/sdk/celhub_client.py` & `celhub-push.ps1` | Clientes leves (zero dependências) em Python e PowerShell para enviar métricas, barras de progresso e alertas para o painel. |

---

## Como usar o SDK de Webhooks (`celhub-kit/sdk/`)

### Python
```python
from celhub_client import push, notify

push("openultron_status", "Online", sub="LG K500 conectado", level="ok")
push("openultron_progress", 85, progress=85, level="ok")
notify("CelHub", "Build concluído com sucesso!", level="ok", page="openultron")
```

### PowerShell
```powershell
.\celhub-kit\sdk\celhub-push.ps1 -Key openultron_status -Value "Online" -Sub "Pronto" -Level ok
.\celhub-kit\sdk\celhub-push.ps1 -Notify -Title "CelHub" -Text "Deploy finalizado!" -Level ok -Page openultron
```

---

## Guia rápido para celulares Android 6.0 (ex.: LG K500)

Celulares com **Android 6.0.1 (`API 23`, `armeabi-v7a`)** são nativamente suportados (`minSdk = 21`), mas costumam vir com WebView antigo (v55–v95). Para escala perfeita dos widgets (`Chromium 105+`):
1. Baixe a última versão oficial assinada pelo Google compatível com Android 6.0: **Android System WebView `106.0.5249.126` (`armeabi-v7a`, `minAPI 23`)**.
2. Salve o APK na pasta `apks/` e execute `celhub-kit/scripts/instalar-no-lgk500.bat` com o celular conectado via Depuração USB.

---

## Arquitetura

```text
celhub/
├── agent/          # Agente desktop (.NET 10 / C#) + testes unitários
├── android/        # App Android nativo (Kotlin + WebView, minSdk 21)
├── ios/            # Cliente iOS
├── celhub-kit/     # Scripts portáteis, presets LG K500, sensores LHM e SDK Python/PS1
├── docs/           # Documentação técnica, guia de widgets, regras e segurança
└── scripts/        # Scripts de build e empacotamento
```

---

## Créditos e Licença

Este projeto é derivado do **[PhoneBox](https://github.com/ersinkoc/phonebox)** criado por **Ersin KOÇ**, mantido sob a **Licença MIT**. Consulte o arquivo [LICENSE](LICENSE) para os termos completos.
