## 📘 Documentazione Concettuale – Funzione `script.fn_available_actions_reso`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.resi](/dbzero/vendite/tabelle/resi) — il documento
> * [config.stati_doc_reso](/dbzero/config/tabelle/stati_doc_reso) — il vocabolario degli stati: i significati, la nota di stato
> * [config.transizioni_stati_reso](/dbzero/config/tabelle/transizioni_stati_reso) — la matrice dei passaggi
>
> Approfondimento funzioni:
>
> * [script.fn_doc_azioni_permesse](/dbzero/script/funzioni/fn_doc_azioni_permesse) — i passaggi manuali che l'utente può fare dallo stato corrente
> * [vendite.trgfn_resi_guard_transizione](/dbzero/vendite/funzioni/trgfn_resi_guard_transizione) — il guard che rifiuta il passaggio
> * [script.fn_check_reso_annullabile](/dbzero/script/funzioni/fn_check_reso_annullabile) — i motivi che spengono l'annullo, gli stessi del verbo
> * [script.fn_check_reso_merce](/dbzero/script/funzioni/fn_check_reso_merce) — i motivi della merce che spengono la conferma
> * [script.fn_doc_testata_in_stato](/dbzero/script/funzioni/fn_doc_testata_in_stato) — che cosa della testata si modifica nello stato
> * [script.fn_available_actions_ddt](/dbzero/script/funzioni/fn_available_actions_ddt) — la capability della bolla, da cui il reso prende la forma
>
> Guide:
>
> * [Modello del documento di vendita](/guide/modello-documento-di-vendita#6-chi-puo-il-permesso-sul-passaggio) — chi può: il permesso sul passaggio
> * [Linee guida SQL](/linee-guida-sql) — §12: la capability e le sue regole

---

### 🎯 Scopo Principale

La capability del reso di vendita per il dettaglio dell'API: quali passaggi di stato proporre, quali spegnere e perché, se il reso si riconsegna, e che cosa si può ancora modificare.

È il lato lettura del guard dei passaggi del reso: uno valida, l'altra espone, sulla stessa matrice.

---

### Le azioni vengono dalla matrice, filtrate dal permesso

Le azioni sono i passaggi **manuali** della matrice dallo stato corrente, letti da `script.fn_doc_azioni_permesse`: righe vive, `manuale`, con `action_key` e `label_key` nel `meta`.

Un passaggio che porta un'azione di processo sulla sua riga della matrice si **nasconde** a chi non ha l'azione. Uno stato che non lo permette, invece, **spegne** l'azione e dice perché: l'azione resta nell'elenco con `enabled` falso e il primo motivo (`reason`, `reason_key`).

Ogni azione porta anche la destinazione col suo codice e la sua descrizione leggibile, se chiede conferma e l'aspetto. Le azioni sono in ordine di destinazione, come le ordina il vocabolario.

---

### I motivi, per destinazione, con una precedenza

La funzione non nomina i codici degli stati: ogni significato viene da una colonna del vocabolario. Un'azione è spenta da **una** sola famiglia di motivi, scelta in quest'ordine:

1. verso lo stato **d'annullo** (`is_abortito`): i motivi di `script.fn_check_reso_annullabile`, la stessa check da cui il verbo d'annullo solleva. Sono il reso già ri-spedito, il reso accreditato e la merce già ripartita, nell'ordine che la check dichiara;
2. su qualunque passaggio che nel `meta` chiede le righe, se il reso non ha righe attive: il motivo `DOCUMENTO_SENZA_RIGHE`;
3. verso lo stato di **emissione** (la conferma): i motivi di `script.fn_check_reso_merce`, ciascuno coi suoi valori (la riga, i pezzi indicati, quelli attesi), così il tooltip dice il dato invece di mostrare i segnaposti.

Per l'annullo e per la merce l'azione porta anche l'elenco intero in `reasons`, e il primo motivo si ricava dallo stesso elenco.

**Perché spenta e non nascosta.** Un accredito, una ri-spedizione, una merce mancante sono stati che cambiano: si disfa l'accredito e l'annullo torna possibile. Nascondere l'azione non direbbe perché; lasciarla accesa manderebbe l'operatore a prendersi il rifiuto.

⚠️ La check gira con i permessi di chi chiama, come la capability. Le tabelle che guarda hanno la sicurezza di riga dell'azienda, la stessa del reso: chi legge il reso legge anche ciò che la check guarda.

---

### Che cosa dice, oltre alle azioni

* `can_change_state` — vero se c'è almeno un'azione, anche spenta: la barra compare per mostrare il pulsante grigio col suo motivo.
* `can_edit_testata` e `non_editable_fields` — le colonne ferme sempre, poi quelle del montaggio del lucchetto di testata, lette da `script.fn_doc_testata_in_stato`, comprese quelle di una regola condizionale che vale per questo reso.
* `can_edit_righe` — dal lucchetto delle righe, la stessa risposta del trigger.
* `can_riconsegna` — lo stato corrente è quello di emissione. È la porta dei tre verbi della riconsegna, che fuori da quello stato rifiutano: il drawer accende la ri-spedizione da questa chiave, non dal codice dello stato.
* `stato_info_key` — la nota che lo stato dichiara nel suo `meta`.
* `stato_codice` — il codice interno dello stato corrente.

Rispetto alla bolla mancano il push verso la commessa e il blocco `pdf`: il reso non va alla commessa e non passa dal motore di stampa.

Restituisce `NULL` se il reso non si legge.

---

### ⚠️ Che cosa oggi non copre

* `reasons` vale nullo quando a spegnere l'azione è la mancanza di righe e quando l'azione è accesa, invece di un elenco (vuoto o col motivo). Nelle capability di ordine, preventivo, contratto e offerta `reasons` è sempre un elenco.
* La precedenza fra i motivi (annullo, righe, merce) è diversa da quella di ordine e preventivo (annullo, emissione, righe), quindi il primo motivo mostrato non segue una regola comune.
* `can_change_state` conta anche le azioni spente, come la regola delle capability chiede; commessa e lotto contano solo quelle accese e il preventivo non emette la chiave: la stessa chiave ha tre significati fra i documenti.

---

### Test

* `db/pgtap/vendite/test-reso-stati-dal-vocabolario-v1.sql` — gli stati letti dal vocabolario, con le marche `iniziale` ed `emissione` spostate.
* `db/pgtap/vendite/test-annulla-reso-gate-accredito-v1.sql`, `db/pgtap/vendite/test-check-reso-annullabile-v1.sql` — il pulsante e il verbo d'annullo, nello stesso file.
* `db/pgtap/script/test-available-actions-requires-righe-v1.sql` — il motivo «senza righe».

---

### Note di migrazione

* 2026-07-13 — nasce, sul modello della capability della bolla, senza push né stampa.
* 2026-08-20 — l'annullo si spegne col motivo dell'accredito.
* 2026-10-10 — testata e colonne ferme lette dal montaggio del lucchetto.
* 2026-10-14 — la conferma porta i motivi della merce interi, coi loro valori.
* 2026-10-27 — i passaggi permessi arrivano da `script.fn_doc_azioni_permesse`, col permesso sul passaggio.
* 2026-12-06 — `non_editable_fields` comprende le regole condizionali che valgono per il documento.
* 2026-12-12 — l'annullo legge la stessa check del verbo, al posto di una copia della sua condizione.

---

{% include-markdown "signature-core.md" %}
