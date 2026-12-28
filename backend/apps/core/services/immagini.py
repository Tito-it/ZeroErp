# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le immagini a punti, in una sede sola: la miniatura di un file che
#        c'e' gia' (`miniatura_png`), il formato vero di un file in arrivo
#        (`formato_dai_byte`) e la sua riscrittura prima di conservarlo
#        (`ricodifica`).
# Note: ⭐ Regola del 2 (brief-db-be-fe-immagine-del-soggetto §4.1): la
#       miniatura stava in `documenti/services/template_service.py`; la usano
#       gli asset dei modelli e l'immagine del soggetto.
#       ⚠️ Qui non c'e' nessun codice d'errore: un file che non si legge e'
#       `ImmagineNonLeggibile`, e il codice lo decide chi chiama (per un asset
#       gia' salvato e' un guasto, per un caricamento e' un dato errato).
# ------------------------------------------------------------

from __future__ import annotations

import struct
import threading
from collections.abc import Iterator
from contextlib import contextmanager
from io import BytesIO

from PIL import Image, ImageFile, ImageOps

# I pixel oltre i quali un file in arrivo non si apre. Il peso non basta: un
# PNG di pochi KB puo' dichiarare un'immagine che da aperta occupa gigabyte.
# 40 milioni coprono la foto di un telefono e tengono l'apertura sotto i 200 MB.
MAX_PIXEL = 40_000_000

# Le eccezioni con cui Pillow dice «questo file non lo leggo»: `SyntaxError` e
# `struct.error` arrivano dai PNG rovinati, non da un difetto del codice.
_NON_LEGGIBILE = (
    OSError, ValueError, SyntaxError, EOFError, struct.error, Image.DecompressionBombError,
)


_LETTURA_SEVERA = threading.Lock()


# Scopo: legge i punti pretendendo il file intero.
# ⚠️ WeasyPrint, appena importato, accende `LOAD_TRUNCATED_IMAGES` per tutto il
#    processo: dopo la prima stampa un file tagliato a meta' si leggerebbe senza
#    errore, col resto grigio, e si conserverebbe cosi'. Pillow non ha
#    un'opzione per singola lettura, quindi si spegne qui e si rimette com'era;
#    il lucchetto evita che due letture insieme si rimettano il valore sbagliato.
@contextmanager
def _file_intero() -> Iterator[None]:
    with _LETTURA_SEVERA:
        prima = ImageFile.LOAD_TRUNCATED_IMAGES
        ImageFile.LOAD_TRUNCATED_IMAGES = False
        try:
            yield
        finally:
            ImageFile.LOAD_TRUNCATED_IMAGES = prima


# Scopo: il file non e' un'immagine che si riesce a leggere.
class ImmagineNonLeggibile(ValueError):
    pass


# Scopo: l'immagine dichiara piu' pixel di quanti se ne aprono.
class ImmagineTroppoGrande(ValueError):
    pass


# Scopo: il formato Pillow con cui si riscrive un'immagine. `MPO` e' il JPEG
#        dei telefoni che nel file mettono piu' fotogrammi: e' un JPEG, e di
#        fotogrammi se ne tiene uno.
def _formato(immagine: Image.Image) -> str:
    return "JPEG" if immagine.format == "MPO" else (immagine.format or "")


# Scopo: un grigio a 16 bit portato a 8, tenendo il byte alto. La conversione di
#        Pillow taglia a 255 invece di scalare: un'immagine diventerebbe bianca.
#        Il grigio dichiarato trasparente si scala allo stesso modo.
def _a_otto_bit(immagine: Image.Image) -> Image.Image:
    if not immagine.mode.startswith("I;16"):
        return immagine
    # Pillow applica una tabella da 65536 valori solo partendo da `I`.
    ridotta = immagine.convert("I").point([valore >> 8 for valore in range(65536)], "L")
    if isinstance(immagine.info.get("transparency"), int):
        ridotta.info["transparency"] = immagine.info["transparency"] >> 8
    return ridotta


# Scopo: l'immagine dritta (orientamento EXIF applicato), ridotta a `lato` px
#        sul lato lungo e mai ingrandita, in RGB o RGBA, e SENZA i metadati
#        dell'originale: si copiano i soli punti in un'immagine nuova.
def _ridotta(originale: Image.Image, lato: int, *, trasparenza: bool) -> Image.Image:
    originale.draft("RGB", (lato, lato))
    immagine = _a_otto_bit(ImageOps.exif_transpose(originale))
    # La conversione viene PRIMA della riduzione: una tavolozza si riduce solo
    # per punto piu' vicino, e un logo ne esce scalettato.
    modo = "RGBA" if trasparenza and immagine.has_transparency_data else "RGB"
    if immagine.mode != modo:
        immagine = immagine.convert(modo)
    immagine.thumbnail((lato, lato))
    pulita = Image.new(modo, immagine.size)
    pulita.paste(immagine)
    return pulita


# Scopo: il profilo colore dell'originale, che si conserva: senza, i colori di
#        una foto a gamma larga cambiano. Vale solo se i punti erano gia' RGB.
def _profilo_colore(originale: Image.Image) -> bytes | None:
    return originale.info.get("icc_profile") if originale.mode in ("RGB", "RGBA", "P") else None


# Scopo: riduce un'immagine a un PNG di lato al massimo `lato`, conservando
#        proporzioni e trasparenza. Di un'animazione prende il primo fotogramma.
# Risultato: i byte del PNG; `ImmagineNonLeggibile` se il file non si legge.
def miniatura_png(contenuto: bytes, *, lato: int) -> bytes:
    try:
        with _file_intero(), Image.open(BytesIO(contenuto)) as originale:
            profilo = _profilo_colore(originale)
            uscita = BytesIO()
            _ridotta(originale, lato, trasparenza=True).save(
                uscita, format="PNG", optimize=True, icc_profile=profilo,
            )
    except _NON_LEGGIBILE as exc:
        raise ImmagineNonLeggibile(f"{type(exc).__name__}: {exc}") from exc
    return uscita.getvalue()


# Scopo: il tipo MIME di un'immagine letto dai BYTE, mai dal nome o dal tipo
#        dichiarato da chi carica. Legge la sola testata del file.
# Risultato: il MIME, o None se non e' un'immagine a punti riconosciuta (un
#        SVG, un PDF, un HEIC). `ImmagineTroppoGrande` se Pillow si rifiuta di
#        aprirla per i suoi pixel: il formato c'e', e «non riconosciuta»
#        sarebbe falso.
def formato_dai_byte(contenuto: bytes) -> str | None:
    try:
        with Image.open(BytesIO(contenuto)) as immagine:
            return Image.MIME.get(_formato(immagine))
    except Image.DecompressionBombError as exc:
        raise ImmagineTroppoGrande(str(exc)) from exc
    except _NON_LEGGIBILE:
        return None


# Scopo: riscrive un'immagine in arrivo nel suo stesso formato, dritta, ridotta
#        a `lato` px sul lato lungo e senza metadati.
# ⛔ I metadati si tolgono per riservatezza: la foto di un telefono porta la
#    posizione in cui e' stata scattata. Per questo il file originale non si
#    conserva mai, nemmeno quando e' gia' piccolo.
# Risultato: i byte da conservare; `ImmagineTroppoGrande` oltre `max_pixel`
#        (controllato prima di aprire i punti), `ImmagineNonLeggibile` se il
#        file e' rovinato.
def ricodifica(contenuto: bytes, *, lato: int, max_pixel: int = MAX_PIXEL) -> bytes:
    try:
        with _file_intero(), Image.open(BytesIO(contenuto)) as originale:
            larghezza, altezza = originale.size
            if larghezza * altezza > max_pixel:
                raise ImmagineTroppoGrande(f"{larghezza}x{altezza} px, massimo {max_pixel}")
            formato = _formato(originale)
            profilo = _profilo_colore(originale)
            pulita = _ridotta(originale, lato, trasparenza=formato != "JPEG")
            uscita = BytesIO()
            pulita.save(
                uscita, format=formato, icc_profile=profilo,
                **({"optimize": True} if formato == "PNG" else {"quality": 88}),
            )
    except ImmagineTroppoGrande:
        raise
    except Image.DecompressionBombError as exc:
        raise ImmagineTroppoGrande(str(exc)) from exc
    except _NON_LEGGIBILE as exc:
        raise ImmagineNonLeggibile(f"{type(exc).__name__}: {exc}") from exc
    return uscita.getvalue()
