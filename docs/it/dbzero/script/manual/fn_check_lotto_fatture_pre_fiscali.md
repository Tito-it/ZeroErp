## 📘 Documentazione Concettuale – Funzione `script.fn_check_lotto_fatture_pre_fiscali`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.stati_doc_fiscale](/dbzero/config/tabelle/stati_doc_fiscale) — il flag `congela_fiscale`, la soglia
> * [vendite.fatturazione_lotti_fatture](/dbzero/vendite/tabelle/fatturazione_lotti_fatture) — le fatture del lotto
>
> Approfondimento funzioni:
>
> * [script.fn_check_lotto_annullabile](/dbzero/script/funzioni/fn_check_lotto_annullabile) — la chiama per il suo motivo 2
> * [script.fn_check_lotto_riportabile_a_draft](/dbzero/script/funzioni/fn_check_lotto_riportabile_a_draft) — la chiama per il suo motivo 2
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — quando il documento si congela

---

### 🎯 Scopo Principale

Dice se le fatture di un lotto si possono ancora cancellare, cioè se nessuna ha superato lo stato pre-fiscale; se sono
tutte pre-fiscali risponde con un elenco vuoto, altrimenti con un motivo solo.

La chiamano le due check del lotto che cancellano le fatture, l'annullamento e il ritorno in bozza, e per loro tramite
i due verbi e le azioni disponibili del lotto. La funzione non scrive e non solleva errori di dominio.

---

### Pre-fiscale vuol dire «stato non ancora congelato»

Una fattura è pre-fiscale quando il suo stato ha `congela_fiscale` falso nel vocabolario `config.stati_doc_fiscale`:
la fotografia fiscale non è presa e il numero non c'è. La funzione legge il flag, non i codici degli stati: uno stato
nuovo prima del congelamento entra da solo, e il vocabolario resta l'unica sede della soglia.

Il motivo `FATTURE_NON_PRE_FISCALI`, col codice `E_LOTTO_FATTURE_NON_PRE_FISCALI`, porta nel dettaglio quante fatture
del lotto sono oltre la soglia.

---

### ⚠️ Una fattura di cui non si trova lo stato conta come congelata

Si contano le fatture del lotto per cui non esiste uno stato non congelato. Così una fattura con lo stato non
risolvibile finisce fra quelle che bloccano: la funzione è fail-closed. Un collegamento diretto al vocabolario la
perderebbe per strada, e il verdetto sarebbe «si può cancellare» proprio sulla fattura di cui non si sa niente.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — lotto assente o non positivo.
* `E_LOTTO_FATTURE_NON_PRE_FISCALI` — non lo solleva: è il codice che porta nel motivo.

---

### Test

* `test-stato-fiscale-dal-vocabolario-v1.sql` — la soglia letta dal vocabolario.
* `test-available-actions-lotto-v1.sql` — il motivo visto dalle azioni del lotto.

---

### Note di migrazione

* 2026-08-04 — nasce per togliere la stessa conta, scritta due volte, dai verbi di annullamento e di ritorno in bozza
  del lotto.
* 2026-11-12 — la soglia si legge dal flag `congela_fiscale` invece che da un elenco di stati.

---

{% include-markdown "signature-core.md" %}
