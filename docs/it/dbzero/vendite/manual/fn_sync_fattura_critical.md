## 📘 Documentazione Concettuale – Funzione `vendite.fn_sync_fattura_critical`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — il segno `critical`
> * [vendite.fatture_log](/dbzero/vendite/tabelle/fatture_log) — le segnalazioni da cui deriva
>
> Approfondimento funzioni:
>
> * [vendite.fn_sync_fatture_log_critical_lotto](/dbzero/vendite/funzioni/fn_sync_fatture_log_critical_lotto) — la stessa regola, tenuta dai trigger del registro

---

### 🎯 Scopo Principale

Riallinea il segno `critical` di una fattura alle sue segnalazioni: è critica se ne ha almeno una di livello `C` non
ritirata. Gli avvisi non contano.

---

### ⭐ La regola la tengono i trigger

A ogni scrittura su `vendite.fatture_log` i trigger del registro chiamano
`vendite.fn_sync_fatture_log_critical_lotto`, che fa lo stesso calcolo e in più riporta l'esito sul lotto. Il segno è
quindi già allineato senza chiamare questa funzione.

Questa aggiorna la sola fattura, e non tocca lo stato d'esecuzione nel lotto. Riscrive il segno anche quando non cambia.

---

### ⚠️ Che cosa oggi non copre

* **Non la chiama nessuno.** Né il database né il backend: la provano solo i test (LF-28).

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — fattura non indicata o non positiva.

---

### Test

* `db/pgtap/vendite/test-fattura-utils-critical-termini.sql` — senza critiche, con una critica viva, dopo il ritiro.

---

{% include-markdown "signature-core.md" %}
