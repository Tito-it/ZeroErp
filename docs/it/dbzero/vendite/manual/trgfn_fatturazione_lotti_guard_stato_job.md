## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_fatturazione_lotti_guard_stato_job`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — la tabella su cui è montato
> * [config.stati_lotto_job](/dbzero/config/tabelle/stati_lotto_job) — gli stati della corsa
> * [config.transizioni_stati_lotto_job](/dbzero/config/tabelle/transizioni_stati_lotto_job) — la matrice dei passaggi
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_fatturazione_lotti_guard_completato](/dbzero/vendite/funzioni/trgfn_fatturazione_lotti_guard_completato) — l'altro guard della stessa colonna: completato solo se guadagnato
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — lo stato della corsa, in diagramma

---

### 🎯 Scopo Principale

È la sola regola dei passaggi dello stato del job di un lotto: un cambio è ammesso se la matrice ha la riga, attiva.

---

### Lo stato del job non è lo stato fiscale

Lo stato del job (in esecuzione, completato, errore) dice com'è andato il lavoro della pipeline, non a che punto fiscale è il
lotto. Lo scrive il runner del backend; i passaggi ammessi li dice la matrice in tabella, e questo guard li fa rispettare a
chiunque scriva.

* Riscrivere lo stesso stato passa.
* **Completato → errore** è ammesso: un lotto già completato e rilanciato male si marca.
* **Errore → completato** no: la conclusione si guadagna con un giro nuovo.

Uno stato fuori dal vocabolario lo rifiuta la chiave esterna. «Completato solo se il lotto non è fermo e non è annullato» è
dell'altro guard, `vendite.trgfn_fatturazione_lotti_guard_completato`.

---

### Codici errore

* `E_LOTTO_PARAMETRO_NON_COERENTE` — il passaggio non è nella matrice; il contesto porta lo stato di partenza e quello
  d'arrivo.

---

### Test

* `db/pgtap/vendite/test-fattura-lotto-al-modello-v1.sql` — la matrice, e i passaggi ammessi e rifiutati.
* `db/pgtap/vendite/test-annulla-lotto-non-riscrive-stato-v1.sql` — un lotto in errore e poi annullato resta in errore.

---

### Note di migrazione

* 2026-10-27 — nasce. Prima la regola era scritta due volte, in disaccordo: nel backend e in una funzione che nessuno chiamava
  più, `fn_set_fatturazione_lotto_stato`, ritirata.

---

{% include-markdown "signature-core.md" %}
