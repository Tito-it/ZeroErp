## 📘 Documentazione Concettuale – Funzione `vendite.fn_chiudi_contratto_per_successione`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti](/dbzero/vendite/tabelle/contratti) — il contratto che si accorcia
>
> Approfondimento funzioni:
>
> * [vendite.fn_contratto_sovrapposto](/dbzero/vendite/funzioni/fn_contratto_sovrapposto) — trova il contratto in conflitto
> * [vendite.fn_push_offerta_a_contratto](/dbzero/vendite/funzioni/fn_push_offerta_a_contratto) — la chiama dopo la conferma dell'operatore
> * [vendite.fn_cessa_contratto](/dbzero/vendite/funzioni/fn_cessa_contratto) — la cessazione chiesta a mano, con altre regole
> * [vendite.fn_cessa_contratti_scaduti](/dbzero/vendite/funzioni/fn_cessa_contratti_scaduti) — porta a cessato il contratto accorciato
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — la successione fra contratti

---

### 🎯 Scopo Principale

Accorcia un contratto per fare posto a quello che gli succede: la sua fine diventa il giorno prima dell'inizio del nuovo. Restituisce quella data.

È la seconda metà della successione: la prima, `vendite.fn_contratto_sovrapposto`, trova il contratto in conflitto.

---

### Il giorno prima, compreso

La data di fine è l'ultimo giorno del contratto. Il vecchio copre fino al giorno prima, il nuovo dal suo inizio: i due periodi si toccano senza buchi e senza sovrapporsi, e il nuovo si
potrà attivare.

---

### Accorcia, non annulla e non cessa

Cambia solo la data di fine. Il contratto resta attivo anche se la data è già passata: a cessato lo porta la chiusura per scadenze, come ogni contratto che finisce. I canoni già addebitati
oltre la fine nuova si stornano al giro successivo.

La data di fine si può cambiare su un contratto attivo; su uno cessato o annullato la ferma il lucchetto della testata (`E_DOC_CHIUSO`).

---

### ⭐ Succede solo su conferma

Nessuna strada accorcia un contratto di propria iniziativa: chi chiama lo fa dopo che l'operatore ha visto il conflitto e ha confermato.

---

### Un contratto che comincia dopo non si accorcia

Se il contratto esistente comincia lo stesso giorno del nuovo, o dopo, accorciarlo darebbe un periodo che finisce prima di cominciare. La funzione lo rifiuta con
`E_CONTRATTO_SUCCESSIONE_DATA_INVALIDA` e il numero del contratto. Anche la tabella rifiuterebbe date rovesciate (`E_DATA_AL_MINORE_DAL`), ma parlerebbe delle date e non della
successione.

---

### ⚠️ Che cosa oggi non copre

* **Una fine nel passato.** La funzione non confronta la data con oggi, mentre la cessazione a mano la rifiuta: un nuovo contratto con l'inizio nel passato accorcia all'indietro un contratto
  attivo, e i suoi canoni si stornano (OC-6).
* **Il permesso.** Non chiede l'azione `emetti_contratto`, che la cessazione a mano chiede anche quando è programmata (OC-6).
* **Il ritorno.** Se il contratto nuovo non si attiva mai, la fine scritta qui resta: nessuno la toglie e nessun legame la ricorda (OC-5).

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — manca il contratto o la data.
* `E_CONTRATTO_NON_TROVATO` — il contratto non c'è, o chi chiama non lo vede.
* `E_CONTRATTO_SUCCESSIONE_DATA_INVALIDA` — il contratto esistente comincia insieme al nuovo, o dopo. Non si scrive niente.

---

### Test

* `db/pgtap/vendite/contratti/test_fn_successione_contratti.sql` — la data scritta, lo stato che non cambia, la data che non si può.
* `db/pgtap/vendite/offerte_commerciali/test_fn_push_offerta_successione.sql` — la successione dal passaggio dell'offerta.

---

### Note di migrazione

* 2026-05-31 — nasce con la successione dei contratti (brief-db-offerta-push-successione-contratto-overlap).
* 2026-08-07 — il contratto che non c'è ha il suo codice; prima era un parametro non valido.

---

{% include-markdown "signature-core.md" %}
