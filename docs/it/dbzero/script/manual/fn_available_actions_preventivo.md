## 📘 Documentazione Concettuale – Funzione `script.fn_available_actions_preventivo`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi](/dbzero/vendite/tabelle/preventivi) — il documento
> * [config.stati_doc_preventivi](/dbzero/config/tabelle/stati_doc_preventivi) — il vocabolario degli stati: i significati, la fase, il PDF, la nota di stato
> * [config.transizioni_stati_preventivi](/dbzero/config/tabelle/transizioni_stati_preventivi) — la matrice dei passaggi
>
> Approfondimento funzioni:
>
> * [script.fn_doc_azioni_permesse](/dbzero/script/funzioni/fn_doc_azioni_permesse) — i passaggi manuali che l'utente può fare dallo stato corrente
> * [vendite.trgfn_preventivi_guard_transizione](/dbzero/vendite/funzioni/trgfn_preventivi_guard_transizione) — il guard che rifiuta il passaggio, con le stesse check
> * [script.fn_check_preventivo_annullabile](/dbzero/script/funzioni/fn_check_preventivo_annullabile), [script.fn_check_preventivo_emettibile](/dbzero/script/funzioni/fn_check_preventivo_emettibile), [script.fn_check_preventivo_accettabile](/dbzero/script/funzioni/fn_check_preventivo_accettabile) — i motivi che spengono annullo, emissione e accettazione
> * [script.fn_check_prezzi_in_attesa](/dbzero/script/funzioni/fn_check_prezzi_in_attesa) — il motivo che spegne «Crea revisione»
> * [vendite.fn_preventivo_in_smistamento](/dbzero/vendite/funzioni/fn_preventivo_in_smistamento) — lo stato da cui il preventivo si smista
> * [script.fn_doc_testata_in_stato](/dbzero/script/funzioni/fn_doc_testata_in_stato) — che cosa della testata si modifica nello stato
>
> Guide:
>
> * [Gestione preventivi](/guide/gestione-preventivi) — il ciclo di vita del preventivo e lo smistamento
> * [Modello del documento di vendita](/guide/modello-documento-di-vendita#6-chi-puo-il-permesso-sul-passaggio) — chi può: il permesso sul passaggio
> * [Linee guida SQL](/linee-guida-sql) — §12: la capability e le sue regole

---

### 🎯 Scopo Principale

La capability del preventivo per il dettaglio dell'API: quali passaggi di stato proporre, quali spegnere e perché, se il preventivo si smista verso la commessa o verso un ordine, se si crea una revisione, e che cosa si può ancora modificare.

Il drawer la legge e disegna barra e campi senza ricalcolare stati e passaggi; il passaggio lo valida, all'esecuzione, il guard del preventivo.

---

### Le azioni vengono dalla matrice, filtrate dal permesso

Le azioni di stato sono i passaggi **manuali** della matrice dallo stato corrente, letti da `script.fn_doc_azioni_permesse`: righe vive, `manuale`, con `action_key` e `label_key` nel `meta`. Un passaggio automatico, come la scadenza fatta dal job notturno, non diventa un pulsante.

Un passaggio che porta un'azione di processo sulla sua riga della matrice si **nasconde** a chi non ha l'azione. Uno stato che non lo permette, invece, **spegne** l'azione e dice perché: l'azione resta nell'elenco con `enabled` falso, il primo motivo (`reason`, `reason_key`) e l'elenco intero (`reasons`).

Ogni azione porta anche la destinazione col suo codice e la sua descrizione leggibile, se chiede conferma e l'aspetto. Le azioni sono in ordine di destinazione, come le ordina il vocabolario.

---

### I motivi, per destinazione

I motivi si sommano, in quest'ordine:

1. verso lo stato **d'annullo**: i motivi di `script.fn_check_preventivo_annullabile`;
2. verso lo stato di **emissione**: i motivi di `script.fn_check_preventivo_emettibile`, che comprendono i prezzi non autorizzati;
3. verso lo stato di **accettazione**: i motivi di `script.fn_check_preventivo_accettabile`, cioè la validità finita e i prezzi non autorizzati;
4. su qualunque passaggio che nel `meta` chiede le righe, se il preventivo non ha righe attive: il motivo `DOCUMENTO_SENZA_RIGHE`.

Sono le check che il guard usa per rifiutare. Quali stati sono l'annullo, l'emissione e l'accettazione lo dice il vocabolario, non il codice dello stato.

---

### Le azioni che non cambiano stato

Si aggiungono in coda ai passaggi:

* **«Crea revisione»** — sullo stato di emissione o di scadenza. È spenta col motivo se il preventivo ha un prezzo in attesa, letto da `script.fn_check_prezzi_in_attesa`, la stessa check con cui il verbo della revisione rifiuta. `can_create_revisione` è vero solo se la revisione si può davvero creare.
* **`push_commessa`**, l'invio alla commessa — sullo stato di accettazione, se resta una parte di servizi da mandare alla commessa.
* **`genera_ordine`** — sullo stato di accettazione, se resta una parte di merce da mettere in un ordine.

Su un preventivo di sola merce compare quindi solo «Genera ordine», su uno di soli servizi solo l'invio alla commessa.

---

### Lo smistamento

* `in_smistamento` dice che lo stato corrente è uno da cui il preventivo si smista: lo calcola `vendite.fn_preventivo_in_smistamento`, la stessa risposta da cui parte la proiezione dello stato. Non dice che un invio si possa fare adesso.
* `can_push_commessa` e `can_genera_ordine` dicono se l'invio si fa adesso. Quando sono falsi portano il motivo e la chiave, in quest'ordine di verifica: il preventivo è in una fase chiusa (`PREVENTIVO_STATO_CHIUSO`), non è accettato (`PREVENTIVO_NON_ACCETTATO`), non ha più righe da mandare (`PREVENTIVO_NESSUNA_RIGA_COMMESSA`, `PREVENTIVO_NESSUNA_RIGA_ORDINE`). La fase chiusa la dice la colonna `fase` del vocabolario.

Il drawer apre il pannello dello smistamento da `in_smistamento` e accende i pulsanti dai due flag.

---

### Che cosa dice, oltre alle azioni

* `can_edit_testata` e `non_editable_fields` — dal lucchetto di colonna della tabella e dal montaggio del lucchetto di testata, letti insieme da `script.fn_doc_testata_in_stato`, comprese le colonne di una regola condizionale che vale per questo preventivo. Utility, emittente e numero sono fermi sempre, bozza compresa; fuori bozza si aggiungono le colonne che il montaggio ferma in quello stato.
* `can_edit_righe`, `can_edit_indirizzi` — se righe e indirizzi si scrivono nello stato, dal lucchetto montato sulle rispettive tabelle.
* `pdf` — che cosa offre il pulsante della stampa nello stato.
* `stato_info_key` — la nota che lo stato dichiara nel suo `meta`.
* `stato_codice` — il codice interno dello stato corrente.

Restituisce `NULL` se il preventivo non si legge: il «non trovato» lo dà il backend.

---

### ⚠️ Che cosa oggi non copre

* La risposta non ha la chiave `can_change_state`, che tutte le altre capability di vendita emettono.
* Il motivo «senza righe» porta il codice `E_PREV_NESSUNA_RIGA_ATTIVA`; nell'ordine lo stesso motivo ha un altro codice, nel contratto il codice vuoto. Anche la precedenza fra i motivi cambia da documento a documento, quindi il primo motivo mostrato non segue una regola comune.

---

### Test

* `db/pgtap/script/test-fn-available-actions-preventivo-v1.sql` — le azioni per stato e i motivi.
* `db/pgtap/script/test-fn-available-actions-preventivo-genera-ordine-v1.sql` — «Genera ordine» e i suoi motivi.
* `db/pgtap/vendite/test-preventivo-stati-dal-vocabolario-v1.sql` — gli stati letti dal vocabolario.
* `db/pgtap/vendite/test-preventivo-scadenza-v1.sql` — la validità finita che spegne l'accettazione.
* `db/pgtap/vendite/test-fn-preventivo-ha-residuo-commessa-v1.sql` — la parte di servizi da mandare alla commessa.
* `db/pgtap/script/test-available-actions-requires-righe-v1.sql` — il motivo «senza righe».

---

### Note di migrazione

* 2026-04-30 — nasce, per togliere al frontend il ricalcolo di stati e passaggi.
* 2026-05-28 — entrano le azioni che non cambiano stato, a partire da «Crea revisione».
* 2026-06-09, 2026-06-12 — «Genera ordine» e l'invio alla commessa, ciascuno sul proprio residuo.
* 2026-09-24 — «Accetta» spento finché un prezzo non è autorizzato; «Crea revisione» spento con un prezzo in attesa.
* 2026-10-10 — testata e colonne ferme lette dal montaggio del lucchetto.
* 2026-10-11 — entra `can_edit_indirizzi`.
* 2026-10-27 — i passaggi permessi arrivano da `script.fn_doc_azioni_permesse`, col permesso sul passaggio.
* 2026-12-06 — `non_editable_fields` comprende il lucchetto di colonna e le regole condizionali che valgono per il documento.

---

{% include-markdown "signature-core.md" %}
