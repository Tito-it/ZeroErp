# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Test unitari per sanitize_email_html (Fase 6 amm-software).
#        Whitelist tag/attr/protocol — defense-in-depth con iframe sandbox FE.
#        E per markdown_in_html_sicuro: il Markdown di una nota sulla carta
#        (lotto D di brief-db-righe-documento-posizione-descrizione-note).
# ------------------------------------------------------------

"""
Indice test eseguiti:
 1) test_empty_input_returns_empty — None, '' → ''
 2) test_safe_html_preserved — HTML innocuo passa invariato (p, a, strong)
 3) test_script_tag_stripped — <script> rimosso completamente
 4) test_event_handler_stripped — onclick, onerror, onload rimossi
 5) test_javascript_protocol_stripped — href="javascript:..." rimosso
 6) test_data_protocol_stripped — src="data:..." rimosso (non in whitelist)
 7) test_iframe_object_embed_stripped — tag pericolosi rimossi
 8) test_style_attribute_stripped — style globale non whitelisted
 9) test_html_comment_stripped — commenti HTML rimossi
10) test_table_tags_preserved — table/tr/td/th preservati
11) test_mailto_protocol_allowed — href="mailto:..." passa
12) TestMarkdownInHtmlSicuro.test_vuoto — None, '' → ''
13) TestMarkdownInHtmlSicuro.test_titoli_elenchi_grassetto_corsivo — passano
14) TestMarkdownInHtmlSicuro.test_a_capo — un a capo e' un <br>
15) TestMarkdownInHtmlSicuro.test_html_grezzo_tolto — <script> col contenuto,
    <div style>, onclick: non arrivano alla carta
16) TestMarkdownInHtmlSicuro.test_link_e_immagini_senza_tag — resta il testo
    del link, nessun href; nessuna <img>
"""

from unittest import TestCase

from apps.core.services.html_sanitizer_service import (
    markdown_in_html_sicuro,
    sanitize_email_html,
)


class TestSanitizeEmailHtml(TestCase):
    """Whitelist sanitization per anteprime template email."""

    def test_empty_input_returns_empty(self) -> None:
        self.assertEqual(sanitize_email_html(None), "")
        self.assertEqual(sanitize_email_html(""), "")

    def test_safe_html_preserved(self) -> None:
        # Scopo: HTML coerente con whitelist passa invariato.
        html = '<p>Ciao <strong>mondo</strong>, vai a <a href="https://example.com">ex</a></p>'
        self.assertEqual(sanitize_email_html(html), html)

    def test_script_tag_stripped(self) -> None:
        # Scopo: <script> non e' nella whitelist → rimosso (strip=True).
        html = '<p>Hello</p><script>alert("xss")</script>'
        result = sanitize_email_html(html)
        self.assertNotIn("<script>", result)
        self.assertNotIn("alert", result)
        self.assertIn("<p>Hello</p>", result)

    def test_event_handler_stripped(self) -> None:
        # Scopo: onclick/onerror/onload non sono nella whitelist attributi → rimossi.
        html = '<p onclick="bad()">click</p><img src="x.png" onerror="bad()">'
        result = sanitize_email_html(html)
        self.assertNotIn("onclick", result)
        self.assertNotIn("onerror", result)
        self.assertNotIn("bad()", result)

    def test_javascript_protocol_stripped(self) -> None:
        # Scopo: javascript: non e' tra i protocols ammessi → href rimosso.
        html = '<a href="javascript:alert(1)">link</a>'
        result = sanitize_email_html(html)
        self.assertNotIn("javascript:", result)

    def test_data_protocol_stripped(self) -> None:
        # Scopo: data: URI non e' tra i protocols ammessi → src rimosso.
        html = '<img src="data:image/png;base64,AAA">'
        result = sanitize_email_html(html)
        self.assertNotIn("data:", result)

    def test_iframe_object_embed_stripped(self) -> None:
        # Scopo: tag fuori whitelist rimossi (strip=True elimina tag, mantiene contenuto).
        html = '<iframe src="https://evil.test"></iframe><object></object><embed>'
        result = sanitize_email_html(html)
        self.assertNotIn("<iframe", result)
        self.assertNotIn("<object", result)
        self.assertNotIn("<embed", result)

    def test_style_attribute_stripped(self) -> None:
        # Scopo: style globale non e' nella whitelist attributi → rimosso.
        html = '<p style="color:red">x</p>'
        result = sanitize_email_html(html)
        self.assertNotIn("style=", result)
        self.assertIn("<p>", result)

    def test_html_comment_stripped(self) -> None:
        # Scopo: i commenti HTML possono nascondere payload IE-conditional → rimossi.
        html = '<p>x</p><!-- pippo -->'
        result = sanitize_email_html(html)
        self.assertNotIn("<!--", result)

    def test_table_tags_preserved(self) -> None:
        # Scopo: i template email usano spesso <table> per layout → whitelistati.
        html = '<table><thead><tr><th>A</th></tr></thead><tbody><tr><td>1</td></tr></tbody></table>'
        result = sanitize_email_html(html)
        self.assertIn("<table>", result)
        self.assertIn("<thead>", result)
        self.assertIn("<th>A</th>", result)
        self.assertIn("<td>1</td>", result)

    def test_mailto_protocol_allowed(self) -> None:
        # Scopo: mailto e' nella whitelist protocols → href preservato.
        html = '<a href="mailto:a@b.it">scrivici</a>'
        result = sanitize_email_html(html)
        self.assertIn('href="mailto:a@b.it"', result)


class TestMarkdownInHtmlSicuro(TestCase):
    """Il Markdown di una nota diventa HTML a lista chiusa, senza attributi."""

    def test_vuoto(self) -> None:
        self.assertEqual(markdown_in_html_sicuro(None), "")
        self.assertEqual(markdown_in_html_sicuro(""), "")

    def test_titoli_elenchi_grassetto_corsivo(self) -> None:
        html = markdown_in_html_sicuro("## Condizioni\n\n- **uno**\n- *due*\n\n1. tre")
        self.assertIn("<h2>Condizioni</h2>", html)
        self.assertIn("<li><strong>uno</strong></li>", html)
        self.assertIn("<li><em>due</em></li>", html)
        self.assertIn("<ol>", html)

    def test_a_capo(self) -> None:
        # Un a capo scritto nella nota e' un a capo sulla carta (nl2br).
        self.assertEqual(markdown_in_html_sicuro("riga uno\nriga due"), "<p>riga uno<br>\nriga due</p>")

    def test_html_grezzo_tolto(self) -> None:
        html = markdown_in_html_sicuro(
            'testo <script>alert(1)</script> e <div style="color:red" onclick="x()">blocco</div>'
        )
        self.assertNotIn("script", html)
        self.assertNotIn("alert", html)
        self.assertNotIn("style", html)
        self.assertNotIn("onclick", html)
        self.assertNotIn("<div", html)
        self.assertIn("blocco", html)

    def test_link_e_immagini_senza_tag(self) -> None:
        html = markdown_in_html_sicuro("vedi [il sito](https://example.com) ![logo](file:///etc/passwd)")
        self.assertIn("il sito", html)
        self.assertNotIn("<a", html)
        self.assertNotIn("href", html)
        self.assertNotIn("<img", html)
        self.assertNotIn("passwd", html)
