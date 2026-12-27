## 📘 Documentazione Concettuale – Trigger function `script.trgfn_righe_default_posizione_descrizione`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [catalogo.articoli](/dbzero/catalogo/tabelle/articoli) — la descrizione di partenza
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — montato per la sola descrizione
> * [vendite.attivita_fatturabili](/dbzero/vendite/tabelle/attivita_fatturabili) — montato per la sola descrizione
>
> Approfondimento funzioni:
>
> * [script.fn_riga_posizione_in_coda](/dbzero/script/funzioni/fn_riga_posizione_in_coda) — il primo posto libero
> * [script.trgfn_righe_guard_posizione](/dbzero/script/funzioni/trgfn_righe_guard_posizione) — chi ferma i cambi dopo la nascita
>
> Guide:
>
> * [Le righe del documento di vendita](/guide/righe-del-documento#3-il-posto-della-riga) — il posto della riga

---

### 🎯 Scopo Principale

Completa una riga di documento che nasce: la mette in fondo e, se non ha una descrizione, le dà quella dell'articolo.

---

### La posizione la decide sempre il database

Un numero passato da chi scrive si **ignora**, non si rifiuta: la riga va in coda comunque. Vale per le righe di
preventivo, ordine, bolla, reso e fattura.

Le righe di commessa e le attività fatturabili non hanno una posizione, perché non si stampano in un ordine scelto: per
loro resta la sola descrizione. Quale dei due casi valga lo dice la tabella, non chi monta il trigger: dimenticare
l'argomento su una tabella con la posizione è un errore, non una scelta.

---

### La descrizione scritta resta

Vuota o di soli spazi vale come assente. È una copia fatta alla nascita: se la descrizione dell'articolo cambia
dopo, la riga tiene la sua.

---

### Codici errore

* `E_TRIGGER_ARGOMENTI_INVALIDI`: il trigger è montato male.

---

### Test

* `db/pgtap/vendite/test-righe-posizione-in-coda-v1.sql` — la coda, la descrizione, i montaggi giusti e quelli sbagliati.

---

{% include-markdown "signature-core.md" %}
