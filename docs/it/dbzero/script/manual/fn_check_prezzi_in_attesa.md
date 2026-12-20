## 📘 Documentazione Concettuale – Funzione `script.fn_check_prezzi_in_attesa`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_check_prezzi_autorizzati](/dbzero/script/funzioni/fn_check_prezzi_autorizzati) — il predicato di cui è un filtro
> * [vendite.fn_crea_revisione_preventivo](/dbzero/vendite/funzioni/fn_crea_revisione_preventivo) — rifiuta la revisione del preventivo
> * [vendite.fn_crea_revisione_offerta](/dbzero/vendite/funzioni/fn_crea_revisione_offerta) — rifiuta la revisione dell'offerta
> * [script.fn_available_actions_preventivo](/dbzero/script/funzioni/fn_available_actions_preventivo) — spegne «Crea revisione» sul preventivo
> * [script.fn_available_actions_offerta](/dbzero/script/funzioni/fn_available_actions_offerta) — spegne «Crea revisione» sull'offerta
>
> Guide:
>
> * [Gestione preventivi](/guide/gestione-preventivi) — le revisioni e i prezzi in attesa

---

### 🎯 Scopo Principale

Dice se un documento di vendita ha prezzi in attesa di approvazione. È la domanda che decide se se ne
può creare una revisione: finché un prezzo è in attesa, la revisione non si crea.

La chiamano le due madri che creano la revisione, del preventivo e dell'offerta, e le superfici che
propongono il pulsante.

---

### ⭐ Prima l'esito, poi la revisione

Una revisione ricopia le righe **con** il loro stato di approvazione e la loro pratica. Una riga in
attesa, ricopiata, resterebbe legata alla pratica della versione vecchia: l'esito arriverebbe sulla
riga vecchia, e sulla nuova l'attesa non finirebbe più. La riga non si potrebbe modificare e il
documento non si potrebbe emettere: resterebbe solo l'annullamento.

---

### Conta solo l'attesa

* Conta solo il prezzo **in attesa**, su righe e componenti attivi.
* Il prezzo **rifiutato** non blocca la revisione, ed è voluto: si ricopia, e sulla revisione
  l'operatore lo corregge. Azzerarlo farebbe nascere la revisione con lo stesso prezzo senza
  marca, cioè un prezzo rifiutato che passa.
* Anche l'**approvato** si ricopia com'era: il prezzo è lo stesso, e l'autorizzazione vale.

Il motivo è quello di
[fn_check_prezzi_autorizzati](/dbzero/script/funzioni/fn_check_prezzi_autorizzati), filtrato:
stesso codice `E_DOC_PREZZO_PENDENTE`, stessa `reason_key` `common.azione_reason.prezzo_pendente`.
Senza niente in attesa risponde un elenco vuoto, mai nullo: i chiamanti sommano gli elenchi.

---

### Test

* `db/pgtap/script/test-fn-check-prezzi-autorizzati-v1.sql` — la revisione con un prezzo in attesa.
* `db/pgtap/script/test-rubinetto-primo-motivo-v1.sql` — chi solleva il primo motivo.

---

### Note di migrazione

* 2026-09-24 — nasce per fermare la revisione che restava in attesa per sempre: la decisione è
  «prima l'esito, poi la revisione».

---

{% include-markdown "signature-core.md" %}
