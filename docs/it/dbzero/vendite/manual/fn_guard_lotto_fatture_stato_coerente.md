## 📘 Documentazione Concettuale – Funzione `vendite.fn_guard_lotto_fatture_stato_coerente`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — il lotto
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — le sue fatture
>
> Approfondimento viste:
>
> * [vendite.vw_lotti_fatture_incoerenti](/dbzero/vendite/views/vw_lotti_fatture_incoerenti) — la sede della regola
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_lotto_fatture_guard_stato_coerente](/dbzero/vendite/funzioni/trgfn_lotto_fatture_guard_stato_coerente) — chi la chiama, dai tre trigger
> * [vendite.fn_sync_lotto_fatture_stato](/dbzero/vendite/funzioni/fn_sync_lotto_fatture_stato) — il rimedio: allinea le fatture al lotto
> * [vendite.trgfn_fatturazione_lotti_guard_stato](/dbzero/vendite/funzioni/trgfn_fatturazione_lotti_guard_stato) — l'altra metà della regola: il lotto fermo non diventa definitivo

---

### 🎯 Scopo Principale

Verifica che lo stato fiscale delle fatture di un lotto coincida con quello del lotto, e solleva un errore se
qualcuna diverge. Riceve un lotto: o passa in silenzio, o rifiuta.

Il dispatcher `vendite.trgfn_lotto_fatture_guard_stato_coerente` risolve quale lotto verificare e delega qui: i punti
da cui l'invariante può essere violata sono tre, la verifica è una.

---

### La sede della regola è la vista

Le fatture incoerenti si **leggono** da
[vendite.vw_lotti_fatture_incoerenti](/dbzero/vendite/views/vw_lotti_fatture_incoerenti): la funzione non riscrive il
filtro. Due copie dello stesso predicato, cambiandone una sola, direbbero cose diverse.

---

### Chi può divergere

* **La fattura `critical` rimasta indietro.** È un'anomalia già nota e già segnalata: il suo stato può
  legittimamente restare **indietro** rispetto al lotto, perché è stata messa da parte.
* **La fattura con una correzione aperta.** Sta in bozza col suo numero dentro un lotto definitivo finché la
  correzione non si chiude.

⛔ L'eccezione non vale per una fattura critica **già congelata** (definitiva o oltre, non annullata) dentro un lotto
che non lo è: un documento definitivo non convive con uno in errore nello stesso lotto. Il «congelato» si legge dal
vocabolario degli stati (`congela_fiscale`, `is_abortito`), non dall'ordine degli stati, che non è un asse del ciclo
di vita.

---

### ⚠️ Due uscite silenziose

1. **Lotto non indicato o non positivo**: a differenza delle altre funzioni del progetto esce e basta, perché il
   chiamante è un trigger e non una persona.
2. **Lotto non trovato**: la verifica è **differita**, e il lotto può essere stato cancellato nella stessa
   transazione. Sollevare qui farebbe fallire una cancellazione legittima.

Lo stato fiscale del lotto è obbligatorio: un lotto che esiste si verifica sempre.

---

### Il messaggio porta il dettaglio, ma troncato

Il conteggio riportato è **completo**; l'elenco delle fatture disallineate nel contesto si ferma alle prime **20**,
in ordine di identificativo.

⚠️ Su un lotto molto disallineato il numero e l'elenco possono quindi non tornare, ed è voluto. Per la lista
completa si usa la vista. Il contesto porta anche il rimedio: la sincronizzazione del lotto.

---

### Codici errore

* `E_LOTTO_FATTURE_STATO_INCOERENTE` — almeno una fattura diverge dal lotto a fine transazione.

---

### Test

* `db/pgtap/vendite/test-guard-lotto-fatture-stato-coerente.sql` — il lotto che avanza senza le sue fatture, la
  fattura critica rimasta indietro, il lotto vuoto, i tre trigger differiti.

---

### Note di migrazione

* 2026-10-24 — l'eccezione della fattura critica vale solo per chi resta indietro, e la regola si legge dalla vista
  (brief-modello-documento-vendita, R-1).

---

{% include-markdown "signature-core.md" %}
