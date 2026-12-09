# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Sanitizzazione HTML "trusted preview" per anteprime template
#        email e altri contenuti HTML editabili da utenti privilegiati.
#        Whitelist-based via bleach (no <script>, no event handler, no
#        protocolli pericolosi). Defense-in-depth con iframe sandbox FE.
# ------------------------------------------------------------

from __future__ import annotations

import re

import bleach


# Pre-pulizia: rimuove l'intero blocco <script>...</script> e <style>...</style>.
# Bleach con strip=True elimina i tag ma preserva il testo interno, che per
# <script>/<style> e' codice eseguibile/CSS — va eliminato del tutto.
_SCRIPT_BLOCK_RE = re.compile(r"<script\b[^>]*>.*?</script\s*>", re.IGNORECASE | re.DOTALL)
_STYLE_BLOCK_RE = re.compile(r"<style\b[^>]*>.*?</style\s*>", re.IGNORECASE | re.DOTALL)


# Whitelist tag ammessi nelle anteprime template email.
# Coerente con i tag consentiti dai principali client di posta
# (Gmail, Outlook, Apple Mail) — niente form, iframe, object, embed.
_ALLOWED_TAGS: frozenset[str] = frozenset({
    "p", "div", "span", "br", "hr",
    "strong", "b", "em", "i", "u", "s", "small",
    "h1", "h2", "h3", "h4", "h5", "h6",
    "ul", "ol", "li",
    "table", "thead", "tbody", "tfoot", "tr", "td", "th",
    "a", "img", "blockquote", "pre", "code",
})

# Attributi ammessi per tag. Per-tag whitelist — niente attributi globali
# permissivi (nessun on*, niente style globale).
_ALLOWED_ATTRIBUTES: dict[str, list[str]] = {
    "a": ["href", "title", "target", "rel"],
    "img": ["src", "alt", "title", "width", "height"],
    "td": ["colspan", "rowspan", "align"],
    "th": ["colspan", "rowspan", "align", "scope"],
    "table": ["border", "cellpadding", "cellspacing", "width"],
    "*": ["class", "id", "title"],
}

# Protocolli ammessi negli URL (href, src). Esclusi `javascript:`, `data:`
# (eccetto immagini base64 — non necessarie nelle anteprime), `file:`, ecc.
_ALLOWED_PROTOCOLS: frozenset[str] = frozenset({"http", "https", "mailto"})


# Scopo: Sanifica una stringa HTML proveniente da contenuto editabile
#        (template email, note libere) restituendo HTML innocuo per
#        rendering server-side. Usa bleach con whitelist stretta:
#        rimuove <script>, gli event handler `on*`, i protocolli non
#        ammessi (javascript:, data:, ecc.) ed escapa tutto cio` che
#        non e` in whitelist. Pensato per "trusted preview" interna,
#        sempre da abbinare a iframe sandbox lato client.
def sanitize_email_html(html: str | None) -> str:
    if not html:
        return ""
    # Step 1: elimina i blocchi <script>/<style> con il loro contenuto.
    cleaned = _SCRIPT_BLOCK_RE.sub("", html)
    cleaned = _STYLE_BLOCK_RE.sub("", cleaned)
    # Step 2: bleach con whitelist tag/attr/protocol. strip=True rimuove i
    # tag fuori whitelist; il loro contenuto testuale (innocuo dopo lo
    # step 1) puo' restare come testo.
    return bleach.clean(
        cleaned,
        tags=_ALLOWED_TAGS,
        attributes=_ALLOWED_ATTRIBUTES,
        protocols=_ALLOWED_PROTOCOLS,
        strip=True,
        strip_comments=True,
    )


# I tag che il Markdown di una nota puo' portare sulla carta (Q-LD-4 (a) di
# brief-db-righe-documento-posizione-descrizione-note, Tid 2026-12-09): titoli,
# elenchi, grassetto, corsivo, a capo. Nessun attributo: niente classi o stili
# scritti da chi compila la nota, che sulla carta comanderebbero il layout del
# modello.
# ⛔ Niente `a` e niente `img`: un link non ha senso su un PDF, e un'immagine
#    sarebbe una risorsa che il render andrebbe a prendere. Il testo del link
#    resta, il tag no.
_MARKDOWN_TAGS: frozenset[str] = frozenset({
    "p", "br",
    "strong", "b", "em", "i",
    "h1", "h2", "h3", "h4", "h5", "h6",
    "ul", "ol", "li",
})

# `nl2br`: un a capo scritto nella nota e' un a capo sulla carta, come per il
# testo semplice (che il modello stampa con `white-space: pre-line`).
_MARKDOWN_ESTENSIONI: tuple[str, ...] = ("nl2br", "sane_lists")


# Scopo: Il Markdown di una nota scritta da un utente, trasformato in HTML
#        innocuo da mettere in un documento stampato. Prima la trasformazione,
#        poi la stessa pulizia a lista chiusa di `sanitize_email_html` (i
#        blocchi <script>/<style> col loro contenuto, poi bleach con
#        `strip=True`): l'HTML grezzo scritto dentro il Markdown non arriva
#        al modello, e del tag fuori lista resta il solo testo.
#        Un testo vuoto o `None` da' stringa vuota.
def markdown_in_html_sicuro(testo_md: str | None) -> str:
    if not testo_md:
        return ""
    # Import qui: il modulo serve anche dove il Markdown non c'e' (anteprime
    # email), e la libreria si carica solo quando una nota lo chiede.
    import markdown

    html = markdown.markdown(testo_md, extensions=list(_MARKDOWN_ESTENSIONI))
    html = _SCRIPT_BLOCK_RE.sub("", html)
    html = _STYLE_BLOCK_RE.sub("", html)
    return bleach.clean(
        html,
        tags=_MARKDOWN_TAGS,
        attributes={},
        protocols=frozenset(),
        strip=True,
        strip_comments=True,
    ).strip()
