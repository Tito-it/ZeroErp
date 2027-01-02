## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_listini_versioni_guard_per_stato`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) — la tabella su cui è montato
>
> Approfondimento funzioni:
>
> * [vendite.fn_listino_versione_ferma](/dbzero/vendite/funzioni/fn_listino_versione_ferma) — quando non cambia più niente
> * [script.fn_check_versione_listino_eliminabile](/dbzero/script/funzioni/fn_check_versione_listino_eliminabile) — se una versione si elimina
> * [vendite.fn_programma_chiusura_versione_listino](/dbzero/vendite/funzioni/fn_programma_chiusura_versione_listino) — «Chiudi», che apre la porta della fine
> * [vendite.fn_attiva_versione_listino](/dbzero/vendite/funzioni/fn_attiva_versione_listino) — l'attivazione, che la apre sulle precedenti
> * [vendite.fn_elimina_versione_listino](/dbzero/vendite/funzioni/fn_elimina_versione_listino) — «Elimina»
> * [vendite.trgfn_listini_versioni_guard_transizione_stato](/dbzero/vendite/funzioni/trgfn_listini_versioni_guard_transizione_stato) — i passaggi di stato
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — che cosa si cambia in ogni stato

---

### 🎯 Scopo Principale

Decide che cosa si può cambiare di una versione di listino nello stato in cui è, e se si può eliminare.

---

### La regola, stato per stato

| La versione è | Si cambia | Si elimina |
| --- | --- | --- |
| in bozza (lo stato iniziale del vocabolario) | tutto | sì, se nessun documento la usa |
| attivata: in vigore, futura, o finita e ultima del listino | la sola fine, e solo dai due verbi che la scrivono | no |
| ferma: finita, con una versione successiva | niente | no |

I due verbi sono «Chiudi» (la chiusura programmata, o la riapertura) e l'attivazione di una versione nuova, che chiude le precedenti.

Per decidere se la versione è ferma conta la fine di **prima** della modifica: un'attivazione può dare alla precedente una fine già passata, e non deve
fermarsi da sé.

Lo stato non è un campo di questa regola: lo scrive solo un verbo, e i suoi passaggi li giudica il guard di transizione. Non contano nemmeno le colonne
tecniche e quelle generate.

---

### ⭐ La porta della fine

Una modifica diretta della fine, fuori dai due verbi, è rifiutata. Altrimenti la regola di «Chiudi», la fine non sta nel passato, si aggirerebbe con una
scrittura qualunque.

Ogni verbo apre una porta per la versione che scrive, con la variabile di transazione `zeroerp.listino_versione_fine`. La porta vale solo se chi scrive è
il proprietario della tabella: l'applicazione da sola non la apre.

---

### L'eliminazione

Se una versione si elimina lo dice `script.fn_check_versione_listino_eliminabile`, la stessa regola del verbo «Elimina» e del pulsante; il guard ne solleva
il primo motivo. Una versione attivata è stata usata per i prezzi, e resta. Una bozza resta se un documento la usa.

---

### ⚠️ Che cosa oggi non copre

* Il messaggio sul campo che non si cambia porta la parola che l'operatore vede («in vigore», «futura», «finita»), ma è scritta in italiano nella
  funzione che la dà: chi lavora in un'altra lingua la trova in italiano (LI-8).

---

### Codici errore

* `E_LISTINO_VERSIONE_CAMPO_NON_MODIFICABILE` — un campo che lo stato non lascia cambiare. Nomina il primo, nell'ordine delle colonne.
* `E_LISTINO_VERSIONE_FINE_SOLO_DAL_VERBO` — la fine cambiata da una modifica diretta.
* `E_LISTINO_VERSIONE_NON_ELIMINABILE` — la versione non è in bozza.
* `E_LISTINO_VERSIONE_CITATA` — una bozza che un documento usa.

---

### Test

* `db/pgtap/vendite/test-listino-versione-al-modello-v1.sql` — campi, eliminazione e fine, stato per stato.
* `db/pgtap/vendite/test-listino-versione-finita-dalle-date-v1.sql` — la versione ferma, e la porta che è dei verbi.
* `db/pgtap/vendite/test-listino-stati-dal-vocabolario-v1.sql` — la bozza è quella che dice il vocabolario.

---

### Note di migrazione

* 2026-10-28 — nasce col modello del documento portato sulla versione di listino.
* 2026-10-29 — la fine di una versione attivata si cambia solo dai verbi.
* 2026-12-16 — una versione finita che è l'ultima del listino non è più ferma.

---

{% include-markdown "signature-core.md" %}
