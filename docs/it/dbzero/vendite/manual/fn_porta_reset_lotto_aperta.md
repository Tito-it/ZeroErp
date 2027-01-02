## 📘 Documentazione Concettuale – Funzione `vendite.fn_porta_reset_lotto_aperta`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_is_proprietario_tabella](/dbzero/script/funzioni/fn_is_proprietario_tabella) — la seconda condizione: chi scrive è il proprietario della tabella
> * [vendite.fn_svuota_fatture_by_ids](/dbzero/vendite/funzioni/fn_svuota_fatture_by_ids) — il nucleo che svuota le fatture: accende la GUC, e la spegne prima di uscire
> * [vendite.fn_cleanup_fatture_by_ids](/dbzero/vendite/funzioni/fn_cleanup_fatture_by_ids) — la pulizia, che la riaccende per cancellare le testate, e la spegne prima di uscire
> * [vendite.trgfn_attivita_fatturabili_guard_fatturato](/dbzero/vendite/funzioni/trgfn_attivita_fatturabili_guard_fatturato) — lettore: l'attività già in fattura
> * [vendite.trgfn_attivita_fatturabili_guard_quantita_immutabile](/dbzero/vendite/funzioni/trgfn_attivita_fatturabili_guard_quantita_immutabile) — lettore: la quantità dell'attività fatturabile
> * [vendite.trgfn_commesse_attivita_guard_quantita_immutabile](/dbzero/vendite/funzioni/trgfn_commesse_attivita_guard_quantita_immutabile) — lettore: la quantità della riga di commessa emessa
> * [vendite.trgfn_commesse_guard_chiave_immutabile](/dbzero/vendite/funzioni/trgfn_commesse_guard_chiave_immutabile) — lettore: le condizioni di pagamento della commessa
> * [vendite.trgfn_fattura_satellite_guard_congelamento](/dbzero/vendite/funzioni/trgfn_fattura_satellite_guard_congelamento) — lettore: la fattura e i suoi satelliti
> * [vendite.trgfn_note_fatture_guard_riga_dalla_generazione](/dbzero/vendite/funzioni/trgfn_note_fatture_guard_riga_dalla_generazione) — lettore: le note di riga della fattura
> * [vendite.trgfn_fatturazione_lotti_guard_stato](/dbzero/vendite/funzioni/trgfn_fatturazione_lotti_guard_stato) — lettore: lo stato del lotto
> * [vendite.trgfn_logs_guard_delete](/dbzero/vendite/funzioni/trgfn_logs_guard_delete) — lettore: i log della fattura e del lotto
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — il reset del lotto, chi lo può fare e dove si apre la porta
> * [Architettura permessi](/guide/architettura-permessi-e-autorizzazioni) — le porte: la GUC e il proprietario

---

### 🎯 Scopo Principale

Risponde a una domanda sola: **la porta del reset del lotto è aperta per chi sta scrivendo su questa tabella?** La leggono le
funzioni di trigger che la pulizia di un lotto attraversa.

---

### La regola

La porta è aperta solo se valgono **tutte e due** le condizioni:

* la GUC `zeroerp.maintenance_reset_lotto_draft` è accesa: `on`, `true` o `1`. Assente, vuota o con qualunque altro valore, è
  spenta;
* chi scrive è il **proprietario** della tabella che il trigger giudica. La tabella la passa il trigger.

⭐ L'applicazione che accende la GUC da sé e **scrive diretta** su una delle tabelle del reset viene rifiutata, come se la GUC
non ci fosse.

---

### Chi la apre, e per quanto

La GUC la accendono due funzioni, tutte e due riservate al proprietario:

* il nucleo `vendite.fn_svuota_fatture_by_ids`, che svuota le fatture. Serve le uscite dal lotto, il recupero dei numeri e
  l'apertura di una correzione;
* la pulizia `vendite.fn_cleanup_fatture_by_ids`, che chiama il nucleo e poi riaccende la GUC per cancellare il legame col
  lotto e la testata.

Ognuna la spegne prima di uscire. Ci si arriva solo dai verbi, che girano come proprietario e controllano permesso e perimetro
all'ingresso. Così la porta resta aperta **solo mentre lavorano**: le scritture che i verbi fanno dopo, come lo stato del
lotto, le giudicano di nuovo i guard.

⚠️ **La GUC è un interruttore, non l'id di una riga.** Le altre porte di verbo portano nella GUC la chiave della riga che
aprono. Questa no, ed è un'eccezione voluta: i lettori stanno su molte tabelle, e ognuno dovrebbe risalire dalla sua riga al
lotto per una strada diversa. Qui il limite lo danno il proprietario e la durata.

---

### ⭐ Perché una funzione sola

Con una lettura per ogni funzione di trigger le copie divergono: una accetta un valore che l'altra rifiuta. Una lettura sola le
tiene uguali, e il controllo del proprietario sta in un posto solo.

`SECURITY INVOKER`: deve vedere chi scrive davvero. Una funzione che girasse come proprietario risponderebbe sempre «è il
proprietario».

---

### ⚠️ Che cosa oggi non copre

* **Un verbo del proprietario che non spegne la GUC all'ingresso la trova accesa, se l'ha accesa chi lo chiama.** Dentro il verbo
  chi scrive è il proprietario, quindi la porta risponde «aperta» anche fuori dalla pulizia. I verbi del reset la spengono
  per prima cosa; i due che scrivono lo stato del lotto, `vendite.fn_cambia_stato_lotto` e
  `vendite.fn_lotto_proietta_stato_step`, no (LO-1).

---

### Test

* `db/pgtap/vendite/test-porta-reset-lotto-e-fondo-v1.sql` — gira come l'applicazione: la GUC la legge solo questa funzione (a
  parte chi la salva, la spegne e la rimette com'era, senza deciderci niente) e la accendono solo il nucleo e la pulizia; con
  la GUC accesa dall'app la porta risponde no, e una riga viva del log del lotto non si cancella; dopo il verbo la GUC è vuota.

---

### Note di migrazione

* 2026-11-25 — nasce e prende il posto delle letture copiate nelle funzioni di trigger. Prima bastava la GUC, e la pulizia
  non la spegneva: restava accesa fino alla fine della transazione.
* 2026-12-24 — lo svuotamento diventa un nucleo a sé, in comune col recupero dei numeri, e accende la porta per conto suo.

---

{% include-markdown "signature-core.md" %}
