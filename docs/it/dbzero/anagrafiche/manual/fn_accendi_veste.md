## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_accendi_veste`

> **Ultimo aggiornamento**: 10 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — la veste che la funzione accende
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_accetta_invito_veste](/dbzero/anagrafiche/funzioni/fn_accetta_invito_veste) — il link dell'invito: la strada dell'applicazione
> * [anagrafiche.fn_invita_veste](/dbzero/anagrafiche/funzioni/fn_invita_veste) — l'invito: crea la veste esterna spenta
> * [anagrafiche.fn_crea_veste](/dbzero/anagrafiche/funzioni/fn_crea_veste) — la madre della veste esterna, spenta o accesa
> * [anagrafiche.fn_crea_operatore](/dbzero/anagrafiche/funzioni/fn_crea_operatore) — crea la veste OPERATORE, sempre spenta
> * [script.fn_veste_utilizzabile](/dbzero/script/funzioni/fn_veste_utilizzabile) — accesa non vuol dire ancora utilizzabile
> * [anagrafiche.trgfn_identita_digitali_sync_auth_user_active](/dbzero/anagrafiche/funzioni/trgfn_identita_digitali_sync_auth_user_active) — la credenziale segue le vesti
>
> Guide:
>
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — l'invito, la veste e la credenziale

---

### 🎯 Scopo Principale

`anagrafiche.fn_accendi_veste` accende una veste di una credenziale: quando la persona accetta l'invito, o quando il provisioning dei dati di sviluppo prepara i suoi utenti. Risponde se la veste c'era.

È la sede unica dell'accensione, ed è **riservata al proprietario**: non chiede il token né un permesso, quindi
l'applicazione non la esegue. La chiamano il verbo del link dell'invito, la conferma di una domanda d'iscrizione, la
nascita del primo amministratore e il provisioning dei dati di sviluppo.

---

### Si accende solo una veste di quella credenziale

La veste si indica col suo id **e** con la credenziale a cui deve appartenere; si può restringere anche ai tipi di
veste ammessi (vuoto vuol dire qualunque). Una veste che non c'è, che è di un'altra credenziale o che non è fra i
tipi ammessi non si accende, e la funzione risponde falso: così un token che porta l'id di una veste altrui non
accende niente, e chi chiama annulla.

Una veste già accesa resta com'è, senza scrittura, e la risposta è vero come per una veste appena accesa.

---

### Accesa non vuol dire utilizzabile

La funzione mette a vero lo stato della veste e basta: non tocca le date, il soggetto, né il rapporto di un
operatore. Se la veste è anche utilizzabile secondo `script.fn_veste_utilizzabile` (nelle sue date, sul soggetto
attivo, per un operatore umano col rapporto valido), i trigger della veste accendono anche la credenziale; se
non lo è, la credenziale resta com'era (vedi la scheda del trigger di sincronizzazione).

Accendere una veste può fallire per i controlli della tabella: per esempio una seconda veste accesa dello stesso
tipo sulla stessa credenziale o sullo stesso ruolo la ferma l'indice unico.

Il token e il permesso li controlla chi chiama.

---

### Codici errore

| Codice | Quando |
| --- | --- |
| `E_SCRIPT_CHIAMATA_NON_VALIDA` | manca la veste o la credenziale |

Più quelli dei trigger e degli indici della tabella.

---

### Test

* `db/pgtap/anagrafiche/test-veste-accensione-invito-fixture-v1.sql` — il link accende senza utente in sessione, e
  l'applicazione che chiama la funzione riceve il permesso negato.
* `db/pgtap/config/test-token-verbi-v1.sql` — l'accensione dal link, per un operatore e per un cliente.
* `db/pgtap/anagrafiche/test-fn-provisiona-dati-di-sviluppo-v1.sql` — tutte le vesti dei dati di prova accese, anche
  alla seconda corsa.
* Nessun test prova la risposta falsa (veste di un'altra credenziale, tipo non ammesso, veste inesistente), la
  veste già accesa senza scrittura, né gli argomenti mancanti.

---

### Note di migrazione

* 2026-10-18 — nasce come sede unica dell'accensione, che prima era scritta nel backend al consumo dell'invito e
  nella fixture pgTAP degli operatori.
* 2026-12-10 — riservata al proprietario: l'applicazione accende una veste solo dal link dell'invito
  (`brief-db-accessi-area-clienti`).

---

{% include-markdown "signature-core.md" %}
