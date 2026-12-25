## 📘 Documentazione Concettuale – Funzione `documenti.fn_documento_generato_superato`

> **Ultimo aggiornamento**: 24 dicembre 2026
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

Oggi lo scrive una sola procedura: il recupero dei numeri di fattura, sulle stampe delle fatture a cui toglie il
numero. Quel PDF porta un numero che il registro può ridare a un'altra fattura.

⭐ Una stampa superata lo resta. Un evento non si modifica e non si cancella, e la fattura, quando ha di nuovo un
numero, si stampa di nuovo: è la stampa nuova quella buona.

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

---

{% include-markdown "signature-core.md" %}
