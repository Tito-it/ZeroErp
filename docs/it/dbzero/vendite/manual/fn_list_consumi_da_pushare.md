## 📘 Documentazione Concettuale – Funzione `vendite.fn_list_consumi_da_pushare`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.attivita_consumi](/dbzero/vendite/tabelle/attivita_consumi) — i consumi da mandare in commessa
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il conto di fatturazione
>
> Approfondimento funzioni:
>
> * [script.fn_get_stato_push_segment](/dbzero/script/funzioni/fn_get_stato_push_segment) — dice se il consumo è già stato mandato
> * [script.fn_segment_key](/dbzero/script/funzioni/fn_segment_key) — compone la chiave del push
> * [vendite.fn_get_or_create_commessa](/dbzero/vendite/funzioni/fn_get_or_create_commessa) — la commessa del push
> * [vendite.fn_upsert_commessa_attivita](/dbzero/vendite/funzioni/fn_upsert_commessa_attivita) — la madre che scrive le righe, e traduce la chiave del documento
>
> Guide:
>
> * [Gestione commesse](/guide/gestione-commesse) — il push dei documenti in commessa
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — il modello della provenienza

---

### 🎯 Scopo Principale

Elenca i consumi utility pronti da mandare in commessa, uno per riga, con i dati che servono a scrivere la riga di commessa.

---

### Un consumo, una riga di commessa

Il consumo non ha righe: la provenienza è il documento intero, e la riga di commessa porta la quantità totale del consumo. Non porta
un articolo né un prezzo, che la misura non conosce.

⚠️ La scomposizione di un consumo nelle sue componenti (fasce, quote fisse, oneri, accise) non c'è. Il giorno che nascerà, ogni
componente dovrà stare nella chiave del push col suffisso `#CMP:`: è l'unico che il classificatore del già mandato riconosce. Con un
altro suffisso il consumo sembrerebbe sempre da mandare.

---

### Quali consumi

* il calcolo è riuscito (`stato_calcolo` uguale a `OK`): un avviso o un errore lo lascia fuori;
* non è già legato a una fattura (`fattura_id` vuoto);
* non è già in commessa. Lo dice `script.fn_get_stato_push_segment`: passa solo il consumo `LIBERA`. Una riga di commessa viva lo
  esclude, emessa o no; una riga annullata non lo occupa, e il consumo torna da mandare.

I filtri facoltativi si sommano: mese di competenza, billing account, un consumo solo, e un tetto al numero di righe. L'ordine è
per competenza e poi per consumo.

Un identificativo di consumo zero o negativo è un errore di chi chiama, non un elenco vuoto.

---

### ⭐ I consumi seguono sempre la corsia differita

Le altre liste del push (ordini, contratti, bolle, preventivi) leggono `fatturazione_immediata` dal documento. **Questa dice sempre
no, ed è voluto**: un consumo è una **misura**, una lettura di contatore, non un accordo commerciale. La scelta «questo cliente si
fattura subito» appartiene al **contratto** che governa la fornitura. Un flag anche qui sarebbe lo stesso interruttore in **due
posti**, che potrebbero dire cose opposte, senza una regola su chi vince.

La corsia immediata si ottiene, dove serve, marcando il contratto. `vendite.attivita_consumi` non ha la colonna, e un test verifica
che continui a non averla: chi la aggiungesse «per simmetria» deve prima ridiscutere la decisione.

Anche `prezzo_bloccato` è sempre no, ma per una ragione sua: un consumo non porta prezzo dalla sorgente, quindi non c'è niente da
bloccare. Per lo stesso motivo le dieci colonne della provenienza del prezzo (da `origine_prezzo` a `classe_utenza_id_snapshot`),
che la firma comune delle cinque liste prevede, escono vuote: le scriverà chi darà il prezzo. Le condizioni di pagamento sono vuote
perché un consumo non ne ha.

---

### La chiave del documento

La chiave esce in testo, ed è l'uid del consumo. La madre `vendite.fn_upsert_commessa_attivita` la traduce nella colonna di
provenienza giusta, che per questo tipo è l'id.

---

### ⚠️ Che cosa oggi non copre

* **Un consumo senza inizio o fine del periodo** esce con la competenza vuota, mentre la riga di commessa la pretende: l'invio di
  quel consumo fallisce con un errore grezzo del database. Per la data dell'attività il ripiego sul mese di competenza c'è, per la
  competenza no (CO-8).
* **Il mese va passato come primo del mese.** La funzione lo confronta com'è: con un altro giorno l'elenco è vuoto, senza un errore
  (CO-9).

---

### Codici errore

* `E_PUSH_SORGENTE_ID_INVALIDO` — l'identificativo del consumo è zero o negativo.
* `E_CODICE` — il tipo `ATTIVITA_CONSUMI` manca da `config.sorgenti`, o è spento.

---

### Test

* `db/pgtap/vendite/test-fn-list-consumi-da-pushare-v1.sql` — chi entra e chi no, la forma della chiave, l'articolo vuoto.
* `db/pgtap/vendite/test-fn-list-consumi-da-pushare-v2.sql` — il consumo singolo e la sorgente cercata per codice interno.
* `db/pgtap/vendite/test-fatturazione-immediata-simmetria-sorgenti-v1.sql` — i consumi senza la colonna della corsia.
* `db/pgtap/vendite/test-provenienza-prezzo-push-v1.sql` — la provenienza del prezzo nelle liste del push.

---

### Note di migrazione

* 2026-07-27 — le altre liste leggono la corsia dal documento; i consumi restano sulla differita per scelta
  (brief-db-emissione-fattura-per-documento-sorgente, D-6).
* 2026-10-20 — la chiave del push prende il codice del tipo, al posto del prefisso `CONS:`.
* 2026-11-08 — l'uscita `sorgente_uid` diventa `sorgente_chiave`, in testo (brief-db-sorgente-documento-e-riga).

---

{% include-markdown "signature-core.md" %}
