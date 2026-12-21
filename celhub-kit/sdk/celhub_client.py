"""Cliente leve (zero dependencias) para enviar metricas e alertas ao CelHub (LG K500)."""

from __future__ import annotations

import json
import urllib.request
from typing import Any

DEFAULT_URL = "http://127.0.0.1:8765"


def _post(path: str, payload: dict[str, Any], base_url: str = DEFAULT_URL, timeout: float = 3.0) -> None:
    data = json.dumps(payload, ensure_ascii=False).encode("utf-8")
    req = urllib.request.Request(
        f"{base_url.rstrip('/')}{path}",
        data=data,
        headers={"Content-Type": "application/json; charset=utf-8"},
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=timeout):
        pass


def push(
    key: str,
    value: Any,
    *,
    sub: str | None = None,
    level: str | None = None,
    progress: float | None = None,
    ttl: int | None = None,
    base_url: str = DEFAULT_URL,
) -> None:
    payload: dict[str, Any] = {"value": value}
    if sub is not None:
        payload["sub"] = sub
    if level is not None:
        payload["level"] = level
    if progress is not None:
        payload["progress"] = progress
    if ttl is not None:
        payload["ttl"] = ttl
    _post(f"/api/push/{key}", payload, base_url=base_url)


def notify(
    title: str,
    text: str,
    *,
    level: str = "ok",
    page: str | None = None,
    vibrate: bool = True,
    base_url: str = DEFAULT_URL,
) -> None:
    payload: dict[str, Any] = {"title": title, "text": text, "level": level, "vibrate": vibrate}
    if page is not None:
        payload["page"] = page
    _post("/api/notify", payload, base_url=base_url)


def goto(page: str, *, countdown: int = 0, base_url: str = DEFAULT_URL) -> None:
    req = urllib.request.Request(
        f"{base_url.rstrip('/')}/api/goto/{page}?countdown={countdown}",
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=3.0):
        pass


if __name__ == "__main__":
    push("openultron_status", "Online", sub="LG K500 conectado", level="ok")
    push("openultron_task", "Pronto", sub="Aguardando comandos", level="ok")
    push("openultron_progress", 100, progress=100, level="ok")
    notify("CelHub otimizado", "Todas as melhorias aplicadas no LG K500!", level="ok")
    print("OK: valores de teste enviados ao CelHub.")
