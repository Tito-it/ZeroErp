## 📘 Documentazione Concettuale – Funzione `vendite.fn_check_contratto_provenienza`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti](/dbzero/vendite/tabelle/contratti) — il contratto citato
> * [vendite.commesse](/dbzero/vendite/tabelle/commesse) — la commessa della riga, col suo billing account
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_attivita_guard_contratto](/dbzero/vendite/funzioni/trgfn_attivita_guard_contratto) — il guard che la legge e solleva
> * [vendite.fn_check_listino_provenienza](/dbzero/vendite/funzioni/fn_check_listino_provenienza) — l'altra metà della provenienza del prezzo (versione e riga di listino)
> * [vendite.fn_get_contratto_attivo](/dbzero/vendite/funzioni/fn_get_contratto_attivo) — come il prezzo sceglie il contratto
>
> Guide:
>
> * [Linee guida SQL](/linee-guida-sql) — check e guard (§5)

---

### 🎯 Scopo Principale

Dice se il contratto che una riga di commessa cita come provenienza del suo prezzo è ammesso. Restituisce il codice del motivo per cui non lo è, oppure niente se va bene.

Vale anche per l'attività fatturabile che nasce da quella riga.

---

### La regola: il contratto è del cliente della commessa

Il contratto citato deve essere dello stesso **billing account** della commessa (`E_ATTIVITA_CONTRATTO_INCOERENTE`). Il prezzo di contratto si cerca fra i contratti di quel billing account: una riga che cita il contratto di
un altro cliente porta un prezzo che il sistema non avrebbe mai potuto calcolare.

---

### Perché basta il billing account

* **Utility e fornitura seguono da sole**: il contratto è legato alla terna del suo billing account, che ha una utility sola.
* **L'azienda segue da sola**: un billing account ha una sola azienda emittente, e il contratto è già controllato rispetto al suo.
* ⛔ **La regola non confronta l'azienda**: l'azienda «di» un billing account non ancora collegato dipende da chi sta lavorando; l'uguaglianza fra due billing account no. Così il contratto di un altro cliente **della stessa
  azienda** è rifiutato.

Il billing account si legge dalla commessa per tutte e due le tabelle: il prezzo è stato calcolato per quello, e l'emissione lo copia sull'attività fatturabile.

---

### Quando non c'è niente da giudicare

Nessun contratto citato: va bene. È il prezzo che viene dal listino, dalla categoria, da una promozione o scritto a mano, e sono gli oneri e le rettifiche.

---

### ⭐ Perché gira coi diritti del proprietario

Contratti e commesse hanno la sicurezza per riga, per azienda. Letto coi permessi di chi scrive, il contratto di un'altra azienda tornerebbe vuoto, e la regola giudicherebbe un'assenza invece di un valore. La funzione
restituisce solo un codice: del contratto non rivela niente.

È una check e non un guard: non solleva. Solleva chi la legge.

---

### Test

* `db/pgtap/vendite/test-guard-contratto-provenienza-v1.sql` — il contratto giusto, quello di un altro cliente, anche della stessa azienda, e l'assenza.

---

### Note di migrazione

* 2026-10-21 — nasce su richiesta del backend, col raggruppamento delle fatture per contratto.

---

{% include-markdown "signature-core.md" %}
