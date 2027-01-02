## 📘 Documentazione Concettuale – Funzione `vendite.fn_lotto_da_emit_batch`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — il lotto, e il suo marchio `lock_batch_id`
> * [vendite.attivita_fatturabili](/dbzero/vendite/tabelle/attivita_fatturabili) — le righe che portano il marchio del giro che le ha consegnate
>
> Approfondimento funzioni:
>
> * [vendite.fn_classe_emittibilita_per_giro](/dbzero/vendite/funzioni/fn_classe_emittibilita_per_giro) — usa il lotto per dire «trattenuta da me»
> * [vendite.fn_list_commesse_emittibili](/dbzero/vendite/funzioni/fn_list_commesse_emittibili) — la scoperta delle commesse da prelevare
> * [vendite.fn_emit_attivita_fatturabili_da_commessa](/dbzero/vendite/funzioni/fn_emit_attivita_fatturabili_da_commessa) — il prelievo
> * [script.fn_check_attivita_riportabile_da_emettere](/dbzero/script/funzioni/fn_check_attivita_riportabile_da_emettere) — se il giro che ha marcato un'attività è ancora vivo

---

### 🎯 Scopo Principale

Dal **marchio del giro** risale al **lotto** che lo porta. Il marchio è quello che il prelievo dalle commesse scrive su ogni riga che
consegna, ed è unico per lotto: la risposta è al più una.

---

### ⭐ Perché è una funzione

È una lettura sola, ma deve essere identica in più posti. Chi scopre le commesse e chi le preleva devono riconoscere lo stesso lotto:
se una delle due parti non lo riconosce, al rilancio il giro scarta i propri documenti credendoli di un altro.

Serve due domande: «questa riga è trattenuta **da me**?», nel prelievo, e «il giro che ha marcato questa attività è ancora in gioco?»,
quando si chiede di riportarla da emettere.

---

### ⭐ Il vuoto è la risposta prudente

| Che cosa si passa | Che cosa torna | Che cosa vuol dire |
| --- | --- | --- |
| il marchio di un lotto | il lotto | il giro ha un'identità: i propri documenti non contano come trattenuti |
| niente | niente | chi chiama è fuori dalla pipeline: nessuna eccezione per sé |
| un marchio senza lotto | niente | il lotto non c'è più: stessa risposta |
| il marchio di un lotto **fuori dal perimetro** | niente | chi non vede il lotto non ne ottiene l'identità |

Gira coi permessi di chi la chiama, ed è ciò che rende vera l'ultima riga.

---

### Note di migrazione

* 2026-09-12 — nasce. Prima la lettura stava dentro il prelievo e mancava nella scoperta.

---

{% include-markdown "signature-core.md" %}
