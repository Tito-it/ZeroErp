## 📘 Documentazione Concettuale – Funzione `script.fn_check_lotto_fatture_demolibili`

> **Ultimo aggiornamento**: 22 dicembre 2026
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
> * [script.fn_check_lotto_annullabile](/dbzero/script/funzioni/fn_check_lotto_annullabile) — la chiama dopo il suo motivo sullo stato del lotto
> * [script.fn_check_lotto_riportabile_a_draft](/dbzero/script/funzioni/fn_check_lotto_riportabile_a_draft) — la chiama dopo il suo motivo sullo stato del lotto
> * [script.fn_check_fatture_con_rettifiche](/dbzero/script/funzioni/fn_check_fatture_con_rettifiche) — il terzo motivo
> * [script.fn_check_fatture_con_plafond_consumato](/dbzero/script/funzioni/fn_check_fatture_con_plafond_consumato) — il quarto motivo
> * [script.fn_raise_primo_motivo_se_presente](/dbzero/script/funzioni/fn_raise_primo_motivo_se_presente) — chi solleva il primo motivo, coi suoi `valori`
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — quando il documento si congela, le porte del reset

---

### 🎯 Scopo Principale

Dice se le fatture di un lotto si possono ancora cancellare. Risponde con un elenco vuoto se nessun motivo lo impedisce,
altrimenti con i motivi in ordine, ognuno con `codice`, `reason`, `reason_key`, `dettaglio` e `valori`.

È la sede dei motivi che guardano le **fatture** del lotto. La chiamano le due check del lotto che le cancellano,
l'annullamento e il ritorno in bozza: ognuna mette davanti il proprio motivo sullo stato del lotto e poi chiede questi.
Per loro tramite li leggono i due verbi e le azioni disponibili del lotto. La funzione non scrive e non solleva errori
di dominio.

---

### I quattro motivi, in quest'ordine

1. **Fatture oltre il pre-fiscale** (`E_LOTTO_FATTURE_NON_PRE_FISCALI`). Una fattura è pre-fiscale quando il suo stato
   ha `congela_fiscale` falso nel vocabolario `config.stati_doc_fiscale`: la fotografia fiscale non è presa e il numero
   non c'è. La funzione legge il flag, non i codici degli stati.
2. **Fatture già numerate** (`E_LOTTO_FATTURE_NUMERATE`). È ridondante col primo, e lo è di proposito: il primo si fida
   dello stato, questo guarda il numero. Una fattura numerata cancellata apre un buco nella numerazione fiscale, e quel
   danno non si ripara.
3. **Righe già rettificate**, da `script.fn_check_fatture_con_rettifiche`.
4. **Plafond IVA già consumato**, da `script.fn_check_fatture_con_plafond_consumato`.

Il terzo e il quarto il numero non li copre: l'accredito e il consumo del plafond avvengono prima della numerazione.

Nei primi due il `dettaglio` è quante fatture, e `valori` lo stesso numero come testo: è ciò che riempie la frase del
messaggio quando il verbo solleva il primo motivo.

---

### ⚠️ Una fattura di cui non si trova lo stato conta come congelata

Si contano le fatture del lotto per cui non esiste uno stato non congelato. Così una fattura con lo stato non
risolvibile finisce fra quelle che bloccano: la funzione è fail-closed. Un collegamento diretto al vocabolario la
perderebbe per strada, e il verdetto sarebbe «si può cancellare» proprio sulla fattura di cui non si sa niente.

---

### ⚠️ Che cosa non controlla

Non controlla che il lotto esista: lo fanno prima le due chiamanti, con `E_LOTTO_NON_TROVATO`. Su un lotto senza
fatture risponde con un elenco vuoto.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — lotto assente o non positivo.
* `E_LOTTO_FATTURE_NON_PRE_FISCALI`, `E_LOTTO_FATTURE_NUMERATE` — non li solleva: sono i codici dei suoi motivi, come
  quelli delle due funzioni a cui delega.

---

### Test

* `script/test-check-lotto-motivi-valori-v1.sql` — i motivi con i loro valori, le due check che li danno identici, la
  frase sollevata dal verbo.
* `vendite/test-stato-fiscale-dal-vocabolario-v1.sql` — la soglia letta dal vocabolario.
* `vendite/test-available-actions-lotto-v1.sql` — i motivi visti dalle azioni del lotto.

---

### Note di migrazione

* 2026-08-04 — nasce, come `script.fn_check_lotto_fatture_pre_fiscali`, per togliere la stessa conta, scritta due
  volte, dai verbi di annullamento e di ritorno in bozza del lotto.
* 2026-11-12 — la soglia si legge dal flag `congela_fiscale` invece che da un elenco di stati.
* 2026-12-22 — diventa la sede di tutti e quattro i motivi sulle fatture, che le due check del lotto ripetevano, e
  prende il nome che dice che cosa guarda; ogni motivo porta i suoi `valori`.

---

{% include-markdown "signature-core.md" %}
