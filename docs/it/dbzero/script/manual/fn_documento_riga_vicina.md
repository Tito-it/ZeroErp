## 📘 Documentazione Concettuale – Funzione `script.fn_documento_riga_vicina`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_riga_sezione_documento](/dbzero/script/funzioni/fn_riga_sezione_documento) — le due sezioni del documento
> * [script.fn_check_documento_riga_scambiabile](/dbzero/script/funzioni/fn_check_documento_riga_scambiabile) — perché una freccia è spenta
> * [vendite.fn_documento_riga_scambia](/dbzero/vendite/funzioni/fn_documento_riga_scambia) — il verbo delle frecce
>
> Guide:
>
> * [Le righe del documento di vendita](/guide/righe-del-documento#3-il-posto-della-riga) — il posto della riga e le frecce

---

### 🎯 Scopo Principale

Trova la riga che, nel documento come si vede e si stampa, sta subito sopra o subito sotto un'altra. Il risultato è assente se la riga è al bordo.

---

### ⭐ Vicina a video, non per numero

Il documento mostra prima gli articoli e poi gli oneri, ciascuno in ordine di posizione. La riga col numero successivo può
quindi stare in un'altra sezione: spostarsi al suo posto non cambierebbe niente a video. La vicina è la prima della
**stessa sezione** nel verso chiesto.

* I buchi nella numerazione non contano: dopo la 1 può venire la 5.
* Contano tutte le righe, anche quelle spente, che nel documento si vedono.

---

### Quali documenti

Preventivo, ordine, bolla e reso. La fattura non c'è: le sue righe le genera il lotto, e nessuno le sposta.

Legge le righe con gli occhi di chi chiede.

---

### Codici errore

* `E_DOC_TIPO_NON_GESTITO`: il documento non è fra i quattro.
* `E_DBOPS_CHIAMATA_NON_VALIDA`: manca la testata, la posizione o la sezione, o la direzione non è `SU` o `GIU`.

---

### Test

* `db/pgtap/vendite/test-righe-scambio-vicina-v1.sql` — la vicina nelle due sezioni, la riga spenta, i bordi.
* `db/pgtap/vendite/test-righe-scambio-buchi-v1.sql` — la vicina quando la numerazione ha dei buchi.

---

{% include-markdown "signature-core.md" %}
