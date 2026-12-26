## 📘 Documentazione Concettuale – Funzione `script.fn_available_actions_contratto`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti](/dbzero/vendite/tabelle/contratti) — il documento
> * [config.stati_doc_contratti](/dbzero/config/tabelle/stati_doc_contratti) — il vocabolario degli stati: i significati, il PDF, la nota di stato
> * [config.transizioni_stati_contratti](/dbzero/config/tabelle/transizioni_stati_contratti) — la matrice dei passaggi
>
> Approfondimento funzioni:
>
> * [script.fn_doc_azioni_permesse](/dbzero/script/funzioni/fn_doc_azioni_permesse) — i passaggi manuali che l'utente può fare dallo stato corrente
> * [vendite.trgfn_contratti_guard_transizione_stato](/dbzero/vendite/funzioni/trgfn_contratti_guard_transizione_stato) — il guard che rifiuta il passaggio, con le stesse check
> * [script.fn_check_contratto_sovrapposto](/dbzero/script/funzioni/fn_check_contratto_sovrapposto) — il motivo del periodo sovrapposto
> * [script.fn_doc_testata_in_stato](/dbzero/script/funzioni/fn_doc_testata_in_stato) — che cosa della testata si modifica nello stato
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — il ciclo di vita del contratto
> * [Modello del documento di vendita](/guide/modello-documento-di-vendita#6-chi-puo-il-permesso-sul-passaggio) — chi può: il permesso sul passaggio
> * [Linee guida SQL](/linee-guida-sql) — §12: la capability e le sue regole

---

### 🎯 Scopo Principale

La capability del contratto per il dettaglio dell'API: quali passaggi di stato proporre, quali spegnere e perché, che cosa della testata e delle parti collegate si può ancora modificare, e le marche dello stato corrente.

È di sola lettura: il drawer la legge per disegnare la barra dei pulsanti e i campi, senza ricalcolare stati e passaggi.

---

### Le azioni vengono dalla matrice, filtrate dal permesso

Le azioni sono i passaggi **manuali** della matrice dallo stato corrente, letti da `script.fn_doc_azioni_permesse`: righe vive, `manuale`, con `action_key` e `label_key` nel `meta`.

Un passaggio che porta un'azione di processo sulla sua riga della matrice si **nasconde** a chi non ha l'azione. Uno stato che non lo permette, invece, **spegne** l'azione e dice perché: l'azione resta nell'elenco con `enabled` falso, il primo motivo (`reason`, `reason_key`) e l'elenco intero (`reasons`).

Ogni azione porta anche la destinazione col suo codice e la sua descrizione leggibile, se chiede conferma, se chiede una data e l'aspetto. Le azioni sono in ordine di destinazione, come le ordina il vocabolario.

---

### «Attiva» si spegne coi motivi del guard

Verso lo stato di **emissione** (l'attivazione) i motivi sono, in quest'ordine:

1. il listino non si può congelare alla data di inizio;
2. un prezzo non è autorizzato (in attesa o rifiutato);
3. un indirizzo del documento non è in regola col cliente;
4. dallo stato iniziale, mancano le righe richieste;
5. il periodo si sovrappone a un contratto vincolante (attivo o cessato) dello stesso cliente, punto di fornitura, utility e ambito.

Sono le check che il guard di transizione usa per rifiutare, nello stesso ordine: pulsante e database non possono dissentire. Un contratto vincolante che l'operatore non vede, perché fuori dal suo perimetro, non dà motivo: il pulsante resta acceso e alla conferma risponde il vincolo di esclusione.

Su qualunque passaggio che nel `meta` chiede le righe, un documento senza righe aggiunge in coda il motivo `DOCUMENTO_SENZA_RIGHE`. Il contratto ha righe se ha un listino o almeno un'eccezione attiva di aggiunta con un prezzo.

---

### Il passaggio che chiede una data

Un'azione che nel `meta` chiede una data (la cessazione) riceve due valori del contratto: la data proposta, che è la data operativa, e la data minima, che è l'inizio di validità del contratto. La regola si aggancia al segno «chiede una data», non al nome dell'azione.

La capability non distingue la cessazione programmata da quella immediata: è il guard, all'esecuzione, a chiedere la data di fine e a rifiutarla nel passato.

---

### Che cosa dice, oltre alle azioni

* `can_change_state` — vero se c'è almeno un'azione, anche spenta: la barra compare per mostrare il pulsante grigio col suo motivo.
* `can_edit_testata` e `non_editable_fields` — dal montaggio del lucchetto di testata, letto da `script.fn_doc_testata_in_stato`: le colonne ferme sempre, quelle di una regola condizionale che vale per questo contratto, e quelle che lo stato blocca.
* `can_edit_righe`, `can_edit_utility`, `can_edit_indirizzi` — se righe, fornitura e indirizzi si scrivono nello stato, dal lucchetto montato sulle rispettive tabelle.
* `pdf` — che cosa offre il pulsante della stampa nello stato.
* `stato_info_key` — la nota che lo stato dichiara nel suo `meta`.
* `stato_codice_interno` e `stato_codice` — il codice interno e il codice dello stato corrente.
* `stato_iniziale`, `stato_emissione`, `stato_cessazione`, `stato_terminale` — le marche dello stato corrente, una per colonna del vocabolario. Non si escludono e nessuna si deduce dalle altre: chi legge guarda le marche, non i codici.

Restituisce `NULL` se il contratto non si legge: il «non trovato» lo dà il backend.

---

### ⚠️ Che cosa oggi non copre

* La chiave `stato_codice` porta il **codice** dello stato, mentre nelle altre capability di vendita porta il codice interno; qui il codice interno sta in `stato_codice_interno`.
* Il motivo «senza righe» ha il codice d'errore vuoto, mentre ordine e preventivo ci mettono il loro; e la sua posizione fra i motivi cambia da documento a documento, quindi il primo motivo mostrato non segue una regola comune.
* `can_change_state` conta anche le azioni spente, come la regola delle capability chiede; commessa e lotto contano solo quelle accese e il preventivo non emette la chiave: la stessa chiave ha tre significati fra i documenti.

---

### Test

* `db/pgtap/vendite/test-contratto-al-modello-v1.sql` — il contratto sul modello del documento: la matrice, il permesso sul passaggio, la capability.
* `db/pgtap/vendite/test-contratto-stati-dal-vocabolario-v1.sql` — le marche dello stato corrente.
* `db/pgtap/vendite/test-contratto-attiva-spento-se-sovrapposto-v1.sql` — «Attiva» spento sopra un contratto vincolante.
* `db/pgtap/script/test-fn-check-prezzi-autorizzati-v1.sql` — i motivi dei prezzi non autorizzati.

---

### Note di migrazione

* 2026-04-30 — nasce, con un'azione sola letta dal `meta` dello stato.
* 2026-05-28 — le azioni passano alla matrice dei passaggi.
* 2026-09-24 — «Attiva» spento finché un prezzo non è autorizzato; le azioni passano all'elenco dei motivi.
* 2026-10-10 — testata e colonne ferme lette dal montaggio del lucchetto, non più scritte nel corpo.
* 2026-10-11 — entrano `can_edit_utility` e `can_edit_indirizzi`.
* 2026-10-20 — «Attiva» spento sopra un contratto vincolante.
* 2026-10-27 — i passaggi permessi arrivano da `script.fn_doc_azioni_permesse`, col permesso sul passaggio.
* 2026-12-06 — `non_editable_fields` comprende le regole condizionali che valgono per il documento.

---

{% include-markdown "signature-core.md" %}
