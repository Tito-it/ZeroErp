# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il BB `core/services/immagini`: Pillow VERO, le immagini si
#        costruiscono nel test. La miniatura come la chiede `documenti` ha i
#        suoi test in `documenti/tests/services/test_miniatura_asset.py`.
# Indice test (0..N):
#   0. ricodifica_toglie_exif_e_raddrizza
#   1. ricodifica_toglie_i_testi_del_png
#   2. ricodifica_riduce_e_non_ingrandisce
#   3. ricodifica_conserva_formato_e_trasparenza
#   4. ricodifica_conserva_il_profilo_colore
#   5. jpeg_a_piu_fotogrammi_e_un_jpeg
#   6. troppi_pixel_rifiutati
#   7. file_rovinato
#   8. formato_dai_byte_non_dal_nome
#   9. logo_a_tavolozza_trasparente
#  10. pixel_oltre_il_limite_di_pillow
#  11. grigio_a_16_bit_non_si_sbianca
#  12. file_rovinato_anche_dopo_una_stampa
# ------------------------------------------------------------
from __future__ import annotations

import struct
import zlib
from io import BytesIO
from unittest.mock import patch

from django.test import SimpleTestCase
from PIL import Image, ImageCms, ImageFile, PngImagePlugin

from apps.core.services.immagini import (
    ImmagineNonLeggibile,
    ImmagineTroppoGrande,
    formato_dai_byte,
    miniatura_png,
    ricodifica,
)

_ORIENTAMENTO = 0x0112
_GPS = 0x8825


def _byte(immagine: Image.Image, formato: str, **opzioni) -> bytes:
    uscita = BytesIO()
    immagine.save(uscita, format=formato, **opzioni)
    return uscita.getvalue()


def _apri(contenuto: bytes) -> Image.Image:
    return Image.open(BytesIO(contenuto))


class ImmaginiTests(SimpleTestCase):

    # 0. ⛔ La posizione dello scatto non si conserva, e la foto in verticale
    #    resta dritta anche senza il tag che la girava.
    def test_ricodifica_toglie_exif_e_raddrizza(self) -> None:
        exif = Image.Exif()
        exif[_ORIENTAMENTO] = 6
        exif.get_ifd(_GPS)[1] = "N"
        exif[0x010F] = "Telefono"
        originale = _byte(Image.new("RGB", (400, 200), "red"), "JPEG", exif=exif, comment=b"casa")
        self.assertTrue(_apri(originale).getexif())
        uscita = _apri(ricodifica(originale, lato=1024))
        self.assertEqual((uscita.format, uscita.size), ("JPEG", (200, 400)))
        self.assertFalse(uscita.getexif())
        self.assertNotIn("comment", uscita.info)

    # 1. I testi liberi di un PNG spariscono.
    def test_ricodifica_toglie_i_testi_del_png(self) -> None:
        testi = PngImagePlugin.PngInfo()
        testi.add_text("Autore", "Mario")
        originale = _byte(Image.new("RGB", (10, 10)), "PNG", pnginfo=testi)
        self.assertIn(b"Mario", originale)
        self.assertNotIn(b"Mario", ricodifica(originale, lato=1024))

    # 2. Il lato lungo si riduce, le proporzioni restano; il piccolo resta.
    def test_ricodifica_riduce_e_non_ingrandisce(self) -> None:
        grande = _byte(Image.new("RGB", (3000, 600)), "PNG")
        self.assertEqual(_apri(ricodifica(grande, lato=1000)).size, (1000, 200))
        piccolo = _byte(Image.new("RGB", (30, 60)), "PNG")
        self.assertEqual(_apri(ricodifica(piccolo, lato=1000)).size, (30, 60))

    # 3. PNG e WebP restano del loro formato, e trasparenti.
    def test_ricodifica_conserva_formato_e_trasparenza(self) -> None:
        for formato in ("PNG", "WEBP"):
            with self.subTest(formato):
                originale = _byte(Image.new("RGBA", (50, 50), (1, 2, 3, 0)), formato)
                uscita = _apri(ricodifica(originale, lato=100))
                self.assertEqual(uscita.format, formato)
                self.assertEqual(uscita.convert("RGBA").getpixel((0, 0))[3], 0)

    # 4. Il profilo colore non e' un dato personale, e senza i colori cambiano.
    def test_ricodifica_conserva_il_profilo_colore(self) -> None:
        profilo = ImageCms.ImageCmsProfile(ImageCms.createProfile("sRGB")).tobytes()
        for formato in ("JPEG", "PNG", "WEBP"):
            with self.subTest(formato):
                originale = _byte(Image.new("RGB", (20, 20)), formato, icc_profile=profilo)
                self.assertEqual(
                    _apri(ricodifica(originale, lato=100)).info.get("icc_profile"), profilo)

    # 5. Il JPEG a piu' fotogrammi dei telefoni (MPO) e' un JPEG.
    def test_jpeg_a_piu_fotogrammi_e_un_jpeg(self) -> None:
        originale = _byte(
            Image.new("RGB", (40, 40), "red"), "MPO",
            save_all=True, append_images=[Image.new("RGB", (40, 40), "blue")],
        )
        self.assertEqual(_apri(originale).format, "MPO")
        self.assertEqual(formato_dai_byte(originale), "image/jpeg")
        self.assertEqual(_apri(ricodifica(originale, lato=100)).format, "JPEG")

    # 6. I pixel si contano dalla testata, prima di aprire l'immagine.
    def test_troppi_pixel_rifiutati(self) -> None:
        originale = _byte(Image.new("RGB", (100, 100)), "PNG")
        with self.assertRaises(ImmagineTroppoGrande):
            ricodifica(originale, lato=50, max_pixel=9_999)

    # 7. Testata buona e corpo tagliato: `ImmagineNonLeggibile`, non un 500.
    def test_file_rovinato(self) -> None:
        for formato in ("PNG", "JPEG", "WEBP"):
            with self.subTest(formato):
                intero = _byte(Image.effect_noise((300, 300), 90).convert("RGB"), formato)
                tagliato = intero[: len(intero) // 2]
                for funzione in (ricodifica, miniatura_png):
                    with self.assertRaises(ImmagineNonLeggibile):
                        funzione(tagliato, lato=100)

    # 8. Il formato lo dicono i byte; cio' che non e' un'immagine a punti no.
    def test_formato_dai_byte_non_dal_nome(self) -> None:
        self.assertEqual(formato_dai_byte(_byte(Image.new("RGB", (5, 5)), "PNG")), "image/png")
        self.assertEqual(formato_dai_byte(_byte(Image.new("RGB", (5, 5)), "GIF")), "image/gif")
        for contenuto in (b"", b"non sono un'immagine", b"<svg xmlns='http://www.w3.org/2000/svg'/>"):
            self.assertIsNone(formato_dai_byte(contenuto))

    # 9. Un logo PNG a tavolozza con lo sfondo trasparente resta trasparente.
    def test_logo_a_tavolozza_trasparente(self) -> None:
        originale = _byte(Image.new("P", (400, 100), 0), "PNG", transparency=0)
        for uscita in (ricodifica(originale, lato=200), miniatura_png(originale, lato=200)):
            immagine = _apri(uscita)
            self.assertEqual(immagine.size, (200, 50))
            self.assertEqual(immagine.convert("RGBA").getpixel((0, 0))[3], 0)

    # 10. Oltre il limite di Pillow l'apertura solleva: sono troppi pixel, non
    #     un formato sconosciuto. La testata si scrive a mano, senza i punti.
    def test_pixel_oltre_il_limite_di_pillow(self) -> None:
        def blocco(tipo: bytes, dati: bytes) -> bytes:
            return struct.pack(">I", len(dati)) + tipo + dati + struct.pack(">I", zlib.crc32(tipo + dati))

        enorme = (
            b"\x89PNG\r\n\x1a\n"
            + blocco(b"IHDR", struct.pack(">IIBBBBB", 20_000, 20_000, 8, 2, 0, 0, 0))
            + blocco(b"IDAT", zlib.compress(b"\0"))
            + blocco(b"IEND", b"")
        )
        for funzione in (formato_dai_byte, lambda c: ricodifica(c, lato=50)):
            with self.assertRaises(ImmagineTroppoGrande):
                funzione(enorme)
        with self.assertRaises(ImmagineNonLeggibile):
            miniatura_png(enorme, lato=50)

    # 11. Un PNG grigio a 16 bit resta grigio: la conversione diretta di Pillow
    #     taglia a 255 e lo rende bianco.
    def test_grigio_a_16_bit_non_si_sbianca(self) -> None:
        originale = _byte(Image.new("I;16", (20, 20), 128 * 257), "PNG")
        self.assertEqual(_apri(originale).mode, "I;16")
        for uscita in (ricodifica(originale, lato=10), miniatura_png(originale, lato=10)):
            self.assertEqual(_apri(uscita).convert("RGB").getpixel((5, 5)), (128, 128, 128))
        # E il grigio dichiarato trasparente lo resta.
        bucato = _byte(Image.new("I;16", (20, 20), 128 * 257), "PNG", transparency=128 * 257)
        self.assertEqual(_apri(ricodifica(bucato, lato=10)).convert("RGBA").getpixel((5, 5))[3], 0)

    # 12. WeasyPrint accende la tolleranza di Pillow per tutto il processo: il
    #     file tagliato resta un rifiuto, e la tolleranza resta a chi l'ha accesa.
    def test_file_rovinato_anche_dopo_una_stampa(self) -> None:
        with patch.object(ImageFile, "LOAD_TRUNCATED_IMAGES", True):
            self.test_file_rovinato()
            self.assertTrue(ImageFile.LOAD_TRUNCATED_IMAGES)
