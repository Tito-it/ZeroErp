## 📘 Documentazione Concettuale – Funzione `vendite.fn_check_listino_provenienza`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse](/dbzero/vendite/tabelle/commesse) — la commessa, da cui si ricava l'azienda
> * [vendite.listini_righe](/dbzero/vendite/tabelle/listini_righe) — la riga di listino, e perché non cambia identità
>
> Approfondimento funzioni:
>
> * [vendite.fn_check_listino_provenienza_emittente](/dbzero/vendite/funzioni/fn_check_listino_provenienza_emittente) — la regola, per qualunque azienda
> * [vendite.trgfn_attivita_guard_listino_riga](/dbzero/vendite/funzioni/trgfn_attivita_guard_listino_riga) — il guard che la legge e solleva
> * [vendite.fn_check_contratto_provenienza](/dbzero/vendite/funzioni/fn_check_contratto_provenienza) — l'altra metà: il contratto citato per il prezzo
>
> Guide:
>
> * [Gestione commesse](/guide/gestione-commesse) — la provenienza del prezzo sulla riga di commessa

---

### 🎯 Scopo Principale

Dice se la provenienza del prezzo di una riga di **commessa**, o della sua attività fatturabile, è ammessa. Restituisce il codice del primo
motivo per cui non lo è, oppure niente se va bene.

La provenienza è la **versione** di listino sotto cui la riga è registrata e la **riga di listino** che ha dato il prezzo.

---

### La regola sta altrove

Questa funzione aggiunge una cosa sola: ricava l'azienda dalla commessa. Le tre regole (riga coerente con articolo, unità e versione; listino
dell'azienda; versione non in bozza), i loro codici e il loro perché stanno in `vendite.fn_check_listino_provenienza_emittente`, che vale
anche per le righe dei documenti.

Valgono anche per la riga che ha la sola versione, come quella che viene da un kit, e per l'attività fatturabile, che cita la riga di listino
ma non porta la versione.

Né riga né versione: niente da giudicare. È il prezzo scritto a mano, l'onere, la rettifica.

---

### ⭐ Legge oltre il perimetro di chi scrive

Le commesse si vedono per azienda. Letta coi permessi di chi scrive, una commessa fuori perimetro sembrerebbe senza azienda. La funzione legge
coi permessi del proprietario e restituisce solo un codice.

Non solleva: è una domanda. Solleva il guard che la legge.

---

### Codici errore

Restituisce, senza sollevarli, i tre codici della regola: `E_ATTIVITA_LISTINO_RIGA_INCOERENTE`, `E_ATTIVITA_LISTINO_EMITTENTE_DIVERSO`,
`E_ATTIVITA_LISTINO_VERSIONE_BOZZA`.

---

### Test

* `db/pgtap/vendite/test-guard-listino-riga-coerente-v1.sql` — le tre regole sulla riga di commessa e sull'attività fatturabile.

---

### Note di migrazione

* 2026-10-16 — prende il posto di un controllo che rispondeva solo sì o no: con tre regole non avrebbe detto quale era violata.
* 2026-11-13 — le regole passano nella funzione per azienda, quando servono anche sulle righe dei documenti.

---

{% include-markdown "signature-core.md" %}
