## 📘 Documentazione Concettuale – Tabella `vendite.articoli_descrizioni_aggiuntive`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [catalogo.articoli](/dbzero/catalogo/tabelle/articoli) — l'articolo a cui il testo appartiene
>
> Approfondimento funzioni:
>
> * [catalogo.fn_scrivi_testo_articolo](/dbzero/catalogo/funzioni/fn_scrivi_testo_articolo) · [catalogo.fn_togli_testo_articolo](/dbzero/catalogo/funzioni/fn_togli_testo_articolo) — i verbi che li scrivono
> * [shop.fn_articolo](/dbzero/shop/funzioni/fn_articolo) — la scheda dell'articolo nel negozio, che li mostra
>
> Guide:
>
> * [Negozio e area clienti](/guide/negozio-area-clienti) — che cosa vede il cliente

---

### 🎯 Scopo Principale

I testi di un articolo oltre alla sua descrizione: quanti ne servono, in ordine. Sono ciò che la scheda del negozio dell'area clienti
mostra al cliente.

Come l'articolo, sono comuni a tutte le aziende.

---

### ⛔ Non vanno sulla riga di un documento

Una riga di preventivo, ordine o fattura prende la descrizione dell'articolo, non questi testi. Chi vuole cambiare ciò che si legge su un
documento cambia la descrizione dell'articolo, o quella della riga.

---

### Si scrivono dai loro verbi

Un testo si aggiunge, si modifica e si toglie con `catalogo.fn_scrivi_testo_articolo` e `catalogo.fn_togli_testo_articolo`. L'ordine di
visualizzazione è un numero della riga; un testo spento resta scritto, e nel negozio non esce.

---

### Non rendono l'articolo «usato»

Un articolo già usato, per esempio su un documento, non si cancella. Un testo aggiuntivo non conta come uso: è anagrafica dell'articolo,
come la sua descrizione.

---

### Test

* `db/pgtap/catalogo/test-articolo-immagini-e-testi-v1.sql` — i verbi che scrivono e tolgono un testo.

---

{% include-markdown "signature-core.md" %}
