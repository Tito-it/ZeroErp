## 📘 Documentazione Concettuale – Funzione `vendite.fn_cessa_contratti_scaduti`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti](/dbzero/vendite/tabelle/contratti) — i contratti
> * [dbops.automazione_chiusura_scadenze](/dbzero/dbops/tabelle/automazione_chiusura_scadenze) — il registro che la nomina come verbo di chiusura
>
> Approfondimento funzioni:
>
> * [dbops.fn_apply_chiusura_scadenze](/dbzero/dbops/funzioni/fn_apply_chiusura_scadenze) — la chiusura per scadenze, che la chiama
> * [vendite.fn_cessa_contratto](/dbzero/vendite/funzioni/fn_cessa_contratto) — la cessazione chiesta a mano
> * [script.fn_validita_finita](/dbzero/script/funzioni/fn_validita_finita) — quando un periodo è finito
>
> Guide:
>
> * [Processi pgAgent funzionali](/guide/processi-pgagent-funzionali) — il giro delle scadenze
> * [Linee guida SQL](/linee-guida-sql) — il ciclo di stato con la finestra di validità (§7c)

---

### 🎯 Scopo Principale

Porta a cessato i contratti attivi la cui data di fine è passata, uno per uno, e restituisce quanti ne ha cessati.

È il verbo della scadenza: la chiusura per scadenze non può scrivere da sé lo stato di un documento, e chiama questo.

---

### L'ultimo giorno è compreso

Un contratto che finisce oggi resta attivo fino a domani: si cessa quando la sua data è **prima** di oggi, il giorno operativo dell'azienda.

Chiude anche le cessazioni programmate e i contratti accorciati da una successione: per questa funzione sono contratti finiti come gli altri.

---

### ⭐ Chiunque la chiami, cessa solo ciò che è scaduto

Non ha parametri. Non si può chiederle di cessare un contratto scelto, né di farlo prima: per questo non chiede nessuna azione. La causa è la data, non un operatore.

---

### Il perimetro è quello di chi gira

Lavora i contratti che l'utente della sessione può vedere. Nel giro automatico è l'utente tecnico di ciascuna azienda, quindi ogni azienda chiude i suoi. Senza un utente non cessa niente.

---

### Codici errore

* `E_CONFIG_MANCANTE` — il vocabolario degli stati non marca lo stato attivo o quello cessato.

---

### Test

* `db/pgtap/vendite/test-contratto-al-modello-v1.sql` — la scadenza, l'ultimo giorno, il perimetro.
* `db/pgtap/dbops/test-fn-apply-chiusura-scadenze-v1.sql` — la chiamata dal giro delle scadenze.

---

### Note di migrazione

* 2026-10-26 — nasce coi verbi del contratto: prima la chiusura per scadenze scriveva lo stato con un aggiornamento suo (brief-modello-documento-vendita).

---

{% include-markdown "signature-core.md" %}
