## 📘 Documentazione Concettuale – Tabella `vendite.fatturazione_lotti_fatture`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — il lotto
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la fattura
> * [vendite.fatture_log](/dbzero/vendite/tabelle/fatture_log) — le segnalazioni, da cui deriva lo stato d'esecuzione
>
> Approfondimento funzioni:
>
> * [vendite.fn_sync_lotto_fatture_stato](/dbzero/vendite/funzioni/fn_sync_lotto_fatture_stato) — allinea le fatture al lotto e riscrive le righe
> * [vendite.fn_sync_fatture_log_critical_lotto](/dbzero/vendite/funzioni/fn_sync_fatture_log_critical_lotto) — riporta qui le critiche della fattura
> * [vendite.fn_lotto_sgancia_fatture](/dbzero/vendite/funzioni/fn_lotto_sgancia_fatture) — toglie una fattura dal lotto senza cancellarla
> * [vendite.trgfn_lotto_fatture_guard_stato_coerente](/dbzero/vendite/funzioni/trgfn_lotto_fatture_guard_stato_coerente) — il presidio sugli stati
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — il lotto e le sue fatture

---

### 🎯 Scopo Principale

Lega una fattura al lotto che l'ha prodotta, e dice com'è andata l'ultima lavorazione di quella fattura dentro il
lotto.

---

### ⭐ Una fattura sta in un lotto solo

Lo garantisce un vincolo univoco sulla fattura. Dalla fattura si arriva sempre a un lotto, o a nessuno: le fatture
nate fuori da un giro non hanno una riga qui.

---

### Lo stato d'esecuzione

| Stato | Che cosa dice |
| --- | --- |
| `PENDING` | la fattura è appena nata nel lotto, o è tornata una bozza vuota |
| `RUNNING` | il lotto è in esecuzione |
| `COMPLETED` | la lavorazione è finita senza critiche |
| `ERRORE` | la fattura ha una critica viva, o la sua lavorazione è fallita: **ferma il lotto** |

Si riscrive da sé quando cambia il registro delle segnalazioni della fattura, e quando il lotto si riallinea alle sue
fatture. Una riga in `ERRORE` è uno dei tre motivi per cui un lotto risulta fermo.

---

### Le copie degli stati non decidono

La riga porta una copia dello stato fiscale della fattura, scritta dal riallineamento. Lo stato vero è quello della
fattura, e l'invariante fra lotto e fatture si controlla su quello. Alla nascita, e dopo il ritorno in bozza, la copia
è vuota. C'è anche il posto per lo stato SDI.

---

### Come si esce

* **La fattura si cancella**: se ne va anche la riga.
* **La fattura esce dal lotto vuota**: è il caso di quella passata da un recupero dei numeri e già stampata. Resta una
  bozza fuori da ogni lotto, e il giornale del lotto lo registra.

La tabella **non ha storico**: è lavoro del lotto. Ciò che resta di una fattura cancellata è la sua versione nello
storico delle fatture.

---

### ⚠️ Che cosa oggi non copre

* **`ERRORE` può comparire su una fattura senza critiche.** Se il job del lotto è in errore e il lotto è ancora aperto,
  una qualunque scrittura sul registro della fattura porta qui `ERRORE` (LF-3).

---

### Test

* `db/pgtap/vendite/test-sync-lotto-fatture-stato.sql` — lo stato d'esecuzione e la copia dello stato fiscale.
* `db/pgtap/vendite/test-guard-lotto-fatture-stato-coerente.sql` — l'invariante col lotto.
* `db/pgtap/rls/test-rls-lotti-satelliti.sql` — il perimetro.

---

{% include-markdown "signature-core.md" %}
