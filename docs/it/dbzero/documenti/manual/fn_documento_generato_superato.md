## 📘 Documentazione Concettuale – Funzione `documenti.fn_documento_generato_superato`

> **Ultimo aggiornamento**: 26 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [documenti.documenti_generati_eventi](/dbzero/documenti/tabelle/documenti_generati_eventi) — la cronologia della stampa, dove sta l'evento
>
> Approfondimento funzioni:
>
> * [vendite.fn_recupera_numeri_fatture](/dbzero/vendite/funzioni/fn_recupera_numeri_fatture) — scrive l'evento, e chiede qui se c'è già
> * [vendite.fn_apri_correzione_fattura](/dbzero/vendite/funzioni/fn_apri_correzione_fattura) — lo scrive anche lei, sulla fattura che si corregge
> * [script.fn_motivo_stampa_non_spedibile](/dbzero/script/funzioni/fn_motivo_stampa_non_spedibile) — ne fa il motivo che ferma la mail
>
> Guide:
>
> * [Documenti e stampe](/guide/documenti-e-stampe)

---

### 🎯 Scopo Principale

Dice se una stampa è **superata**: il file c'è ancora, ma porta un dato che il documento di origine non ha più. È la
sede unica di questa regola.

---

### La regola

Una stampa è superata se nella sua cronologia c'è l'evento `SUPERATO`.

Lo scrivono due procedure, tutte e due sulle stampe di una fattura:

* il **recupero dei numeri**, che le toglie il numero: quel PDF porta un numero che il registro può ridare a un'altra
  fattura;
* l'**apertura di una correzione**, che il numero lo tiene: quel PDF porta il numero giusto col contenuto vecchio.

⭐ Una stampa superata lo resta. Un evento non si modifica e non si cancella, e la fattura, quando torna definitiva,
si stampa di nuovo: è la stampa nuova quella buona.

---

### Che cosa ne segue

Una stampa superata resta in archivio e si può aprire, ma **non si spedisce per email**.

---

### Codici errore

Nessuno: risponde vero o falso. Documento assente o senza eventi: falso.

---

### Test

* `db/pgtap/documenti/test-stampa-non-spedibile-v1.sql` — prima e dopo l'evento.

---

### Note di migrazione

* 2026-12-24 — nasce quando la regola serve a un secondo lettore, la mail. Il verbo del recupero, che la scriveva
  per conto suo, la chiede qui.
* 2026-12-26 — l'evento lo scrive anche l'apertura di una correzione.

---

{% include-markdown "signature-core.md" %}
