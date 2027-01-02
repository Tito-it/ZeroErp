## 📘 Documentazione Concettuale – Funzione `vendite.fn_get_or_create_commessa`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse](/dbzero/vendite/tabelle/commesse) — la commessa trovata o creata
> * [vendite.stati_commessa](/dbzero/vendite/tabelle/stati_commessa) — dice quali commesse sono chiuse
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il cliente, con la sua utility
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_get_emittente_fiscale_id](/dbzero/anagrafiche/funzioni/fn_get_emittente_fiscale_id) — l'azienda del cliente
> * [vendite.fn_assegna_numero_documento](/dbzero/vendite/funzioni/fn_assegna_numero_documento) — il codice della commessa
> * [vendite.trgfn_commesse_guard_chiave_immutabile](/dbzero/vendite/funzioni/trgfn_commesse_guard_chiave_immutabile) — protegge una parte della chiave
>
> Guide:
>
> * [Gestione commesse](/guide/gestione-commesse) — come i documenti si raccolgono in commessa
> * [Numerazione documenti e codici](/guide/numerazione-documenti-e-codici) — il codice della commessa

---

### 🎯 Scopo Principale

Trova la commessa aperta che può accogliere un lavoro con quelle caratteristiche, o ne crea una nuova. Restituisce la commessa, senza
dire se c'era già.

---

### ⭐ La chiave: che cosa fa la stessa commessa

Una commessa si riusa solo se coincidono **tutti** e undici gli elementi:

* il billing account, l'utility e l'azienda emittente;
* il tipo di commessa, la politica di fatturazione, la fatturazione immediata, la priorità operativa;
* l'inizio e la fine della competenza;
* il termine e la modalità di pagamento.

Un valore assente è uguale a un altro valore assente, non a uno qualsiasi.

Le condizioni di pagamento stanno nella chiave perché due documenti con termini diversi devono finire in fatture diverse. Così la
differenza si vede quando il documento va in commessa, e non a valle, sulla fattura.

Lo stato deve essere uno di quelli che non chiudono la commessa. Se ce n'è più di una, vince la più recente. Chi chiama può chiedere una
commessa nuova in ogni caso.

⚠️ Gli undici elementi sono scritti tre volte nella funzione: nel blocco, nella ricerca e nella creazione. Chi ne aggiunge uno lo
aggiunge a tutte e tre.

---

### Due chiamate insieme

Prima di cercare, la funzione prende un blocco sulla chiave. Due documenti dello stesso contesto che arrivano insieme non aprono due
commesse: il secondo aspetta, e trova quella appena nata.

---

### L'azienda si deriva, non si passa

L'azienda emittente è quella del billing account, e non c'è modo di indicarne un'altra. Il blocco, la ricerca e la creazione usano lo
stesso valore.

L'utility chiesta deve essere quella del billing account: è ciò che permette alla fatturazione di fidarsi dell'utility della commessa.

---

### Come nasce la commessa nuova

* **Il codice** lo compone il registro della famiglia `COMMESSA`: il prefisso, la sigla dell'azienda, l'anno e il progressivo. La sigla
  ci sta perché il codice è unico in tutto il database e ogni azienda ha il suo contatore. L'anno è quello della data operativa: la
  commessa non ha una data documento. Senza un registro attivo la commessa non nasce.
* **Registro, anno e progressivo** si salvano anche nelle loro colonne: sono dati da interrogare, non solo pezzi di una stringa.
* **Lo stato** lo mette il trigger della nascita, `script.trgfn_doc_stato_iniziale`, ed è quello iniziale del vocabolario.

---

### ⚠️ Che cosa oggi non copre

* **Il cliente che non c'è o non si vede** risponde `E_BILLING_ACCOUNT_UTILITY_NULL`, «billing account senza utility»: il controllo
  sull'esistenza non scatta mai. Chi legge andrebbe a correggere l'utility di un cliente che non vede (CO-5).
* **Solo due elementi della chiave restano fermi** quando la commessa ha delle attività: termine e modalità di pagamento. Gli altri si
  possono ancora cambiare, e la commessa non corrisponde più alla chiave che l'ha generata (CO-10).

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — manca il billing account o l'utility.
* `E_DATA_AL_MINORE_DAL` — la competenza finisce prima di cominciare.
* `E_BILLING_ACCOUNT_UTILITY_NULL` — di fatto, il billing account non si trova: l'utility è obbligatoria, e vuota non può essere.
* `E_CLIENTE_UTILITY_MISMATCH_BA` — l'utility chiesta non è quella del billing account.
* `E_CONFIG_MANCANTE` — l'azienda non ha un registro attivo per le commesse.

---

### Note di migrazione

* 2026-08-26 — l'azienda non si passa più come parametro.
* 2026-08-31 — il codice viene dal registro: prima era una data con sei caratteri casuali, e l'unicità era solo probabile.
* 2026-09-02 — registro e anno si salvano nelle colonne; dal 2026-12-25 anche il progressivo.

---

{% include-markdown "signature-core.md" %}
