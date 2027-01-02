## 📘 Documentazione Concettuale – Funzione `vendite.fn_chiudi_preventivi_scaduti`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi](/dbzero/vendite/tabelle/preventivi) — i preventivi che scadono
> * [dbops.automazione_chiusura_scadenze](/dbzero/dbops/tabelle/automazione_chiusura_scadenze) — il registro che la dichiara come verbo di chiusura
>
> Approfondimento funzioni:
>
> * [dbops.fn_apply_chiusura_scadenze](/dbzero/dbops/funzioni/fn_apply_chiusura_scadenze) — chi la chiama
> * [script.fn_validita_finita](/dbzero/script/funzioni/fn_validita_finita) — quando una validità è finita
> * [script.fn_stato_scadenza_id](/dbzero/script/funzioni/fn_stato_scadenza_id) — lo stato di arrivo
> * [vendite.fn_cessa_contratti_scaduti](/dbzero/vendite/funzioni/fn_cessa_contratti_scaduti) — la gemella dei contratti
>
> Guide:
>
> * [Gestione preventivi](/guide/gestione-preventivi) — stati e scadenza
> * [Processi pgAgent funzionali](/guide/processi-pgagent-funzionali) — il giro notturno delle chiusure

---

### 🎯 Scopo Principale

È la scadenza automatica dei preventivi: un preventivo emesso a cui il cliente non ha risposto entro la sua validità diventa `SCADUTO`.

La chiama la chiusura per scadenza, che la trova dichiarata nella riga del preventivo del registro delle chiusure. Serve un verbo perché lo
stato del preventivo sta dietro la porta dei documenti, e solo un verbo lo può scrivere. Restituisce quanti preventivi ha portato allo
stato di scadenza.

---

### Quali preventivi scadono

* Solo quelli nello **stato di emissione** con «Valido al» prima di oggi.
* «Valido al» è l'**ultimo giorno valido**: un preventivo che scade oggi resta emesso fino a domani.
* Senza «Valido al» un preventivo **non scade mai**.

Il confronto è quello di `script.fn_validita_finita`, lo stesso dell'emissione e dell'accettazione.

Gli stati di partenza e di arrivo sono quelli che il vocabolario marca di emissione e di scadenza, non codici scritti nella funzione.

---

### ⭐ Nessun parametro, nessun permesso

Chiunque la chiami chiude solo ciò che la chiusura per scadenza chiuderebbe: la causa è la data, non una scelta dell'operatore. Per questo
non chiede azioni.

Il perimetro è quello dell'utente della sessione. Nel giro notturno è l'utente tecnico dell'azienda; senza utente non chiude niente.

---

### Prima del passaggio del giro notturno

Fra la fine della validità e il giro il preventivo è ancora `EMESSO`, ma non si accetta lo stesso: lo rifiuta il guard di transizione, con
`E_PREV_VALIDITA_SCADUTA`. La regola non dipende dall'ora del giro.

Un preventivo scaduto si ripropone con una revisione, dove si scrive una validità nuova.

---

### Codici errore

* `E_CONFIG_MANCANTE` — il vocabolario degli stati non dichiara lo stato di emissione o quello di scadenza.

---

### Test

* `db/pgtap/vendite/test-preventivo-scadenza-v1.sql` — la riga del registro, chi scade e chi no, la seconda corsa che non cambia niente,
  l'accettazione rifiutata a validità finita.
* `db/pgtap/dbops/test-fn-apply-chiusura-scadenze-v1.sql` — la chiusura per scadenza che la chiama.

---

### Note di migrazione

* 2026-10-31 — nasce insieme allo stato di scadenza del preventivo (brief-db-scadenza-preventivi).

---

{% include-markdown "signature-core.md" %}
