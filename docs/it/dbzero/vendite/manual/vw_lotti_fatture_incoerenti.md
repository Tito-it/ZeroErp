## 📘 Documentazione Concettuale – Vista `vendite.vw_lotti_fatture_incoerenti`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — il lotto
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la fattura
> * [vendite.fatturazione_lotti_fatture](/dbzero/vendite/tabelle/fatturazione_lotti_fatture) — il legame fra i due
> * [vendite.correzioni_fatture](/dbzero/vendite/tabelle/correzioni_fatture) — le correzioni aperte, che sono un'eccezione
>
> Approfondimento funzioni:
>
> * [vendite.fn_guard_lotto_fatture_stato_coerente](/dbzero/vendite/funzioni/fn_guard_lotto_fatture_stato_coerente) — il guard che legge da qui
> * [vendite.trgfn_lotto_fatture_guard_stato_coerente](/dbzero/vendite/funzioni/trgfn_lotto_fatture_guard_stato_coerente) — il dispatcher dei tre trigger
> * [vendite.fn_sync_lotto_fatture_stato](/dbzero/vendite/funzioni/fn_sync_lotto_fatture_stato) — il rimedio

---

### 🎯 Scopo Principale

Elenca le fatture il cui stato fiscale non coincide con quello del lotto che le contiene. È una lista di lavoro, non
una vista di presentazione: in condizioni normali è vuota.

⭐ È anche la **sede unica** della regola: il guard `vendite.fn_guard_lotto_fatture_stato_coerente` legge le fatture
incoerenti da qui, invece di ripetere il filtro. Vista e guard non possono dire cose diverse.

Serve a due cose:

* **diagnosticare**: l'invariante è presidiata da tre trigger differiti, che però falliscono al `COMMIT` e non dicono
  *quale* riga sia colpevole. Questa vista risponde a quella domanda;
* **misurare**: se contiene righe, sono incoerenze che i guard **non hanno intercettato**, arrivate prima che
  esistessero o entrate con i trigger disabilitati.

---

### Che cosa considera incoerente

Una fattura il cui stato è **diverso** da quello del lotto, con due eccezioni.

⭐ **La fattura con una correzione aperta** sta in bozza col suo numero dentro un lotto definitivo, finché la
correzione non si chiude: è il suo stato di lavoro, non un'incoerenza.

⭐ **La fattura `critical` rimasta indietro** è esclusa di proposito. È un'anomalia *già nota e già segnalata*: il suo
stato può legittimamente restare indietro rispetto al lotto, perché è stata messa da parte. Includerla riempirebbe la
lista di casi conosciuti, e una lista di lavoro vale finché è breve.

⛔ **Ma una fattura critica già congelata** (definitiva o oltre, non annullata) **dentro un lotto non congelato** è
incoerente ed entra in elenco: un documento definitivo non convive con uno in errore nello stesso lotto. Il
«congelato» si legge dal vocabolario degli stati (`congela_fiscale`, `is_abortito`). La colonna `fattura_critical`,
in coda, dice quale dei due casi è la riga.

---

### Il rapporto con i guard

I tre trigger differiti (sul lotto, sulla fattura e sul legame) **impediscono** che l'incoerenza si crei; questa
vista **trova** quelle già esistenti.

⚠️ Un elenco vuoto non prova che i guard funzionino, e un elenco pieno non prova che siano rotti: potrebbero essere
semplicemente più recenti dei dati.

---

### ⚠️ Vuota può voler dire «nessuna che io veda»

La vista segue la row security di chi interroga: il lotto, la fattura e il legame devono essere tutti nel suo
perimetro. È vuota anche quando le incoerenze ci sono ma stanno fuori da quel perimetro. Per una misura complessiva va
interrogata con una veste che veda tutto.

---

### Test

* `db/pgtap/vendite/test-guard-lotto-fatture-stato-coerente.sql` — l'eccezione della fattura critica non compare.
* `db/pgtap/vendite/test-correzione-fattura-v1.sql` — la fattura in correzione non compare.

---

### Note di migrazione

* 2026-10-24 — diventa la sede unica della regola, e la fattura critica già congelata entra in elenco
  (brief-modello-documento-vendita, R-1).

---

{% include-markdown "signature-core.md" %}
