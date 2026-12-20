## 📘 Documentazione Concettuale – Trigger function `script.trgfn_doc_guard_emittente_ba`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il conto del cliente, che dice per quale azienda fattura
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_get_emittente_fiscale_pk](/dbzero/anagrafiche/funzioni/fn_get_emittente_fiscale_pk) — il risolutore dal billing account all'azienda, per la colonna `emittente_fiscale_id`
> * [anagrafiche.fn_get_emittente_fiscale_id](/dbzero/anagrafiche/funzioni/fn_get_emittente_fiscale_id) — lo stesso, per la colonna `emittente_soggetto_ruolo_id`
> * [script.trgfn_default_emittente_fiscale](/dbzero/script/funzioni/trgfn_default_emittente_fiscale) — chi riempie l'emittente quando il chiamante non lo dice, prima di questo controllo
> * [vendite.trgfn_commesse_default_emittente](/dbzero/vendite/funzioni/trgfn_commesse_default_emittente) — lo stesso, per la commessa
> * [anagrafiche.fn_guard_ba_cambio_emittente](/dbzero/anagrafiche/funzioni/fn_guard_ba_cambio_emittente) — l'altra metà: un cliente che ha già documenti non cambia azienda
> * [vendite.trgfn_doc_testata_lock_fuori_bozza](/dbzero/vendite/funzioni/trgfn_doc_testata_lock_fuori_bozza) — fuori bozza l'emittente non si cambia proprio, e quel rifiuto parla prima di questo
>
> Guide:
>
> * [Emittenti fiscali](/guide/emittenti-fiscali) — i billing account: per quale azienda fattura un cliente

---

### 🎯 Scopo Principale

Controlla che un documento sia emesso dall'azienda del suo cliente: l'emittente scritto sul documento deve essere quello che il suo billing account risolve.

Ogni cliente, attraverso il suo billing account, appartiene a un'azienda: quella che lo serve, che numera i suoi documenti sul proprio registro e gli fattura. Ogni documento intestato a quel cliente deve essere emesso da **quella** azienda.

---

### Un building block, un montaggio per documento

La regola sta in una funzione sola, montata sulle testate dei documenti di vendita (preventivo, offerta, contratto, ordine, bolla, reso, commessa, fattura) e sul seriale di magazzino. Il montaggio dice quattro cose:

* come chiamare il documento nella frase che legge l'operatore;
* la colonna che lo identifica (il numero, o il codice dove il documento non ha numero);
* la colonna dell'emittente: la chiave dell'azienda (`emittente_fiscale_id`) o quella del suo ruolo di soggetto (`emittente_soggetto_ruolo_id`, su commessa e fattura); la funzione sceglie il risolutore giusto;
* il codice d'errore.

Un montaggio con argomenti mancanti o sbagliati, o su una tabella senza le colonne dette, si ferma con `E_DOC_RIGHE_LOCK_MONTAGGIO`.

---

### La frase parla di nomi, non di id

L'errore nomina il documento, l'azienda indicata e quella del cliente con la ragione sociale, e il billing account col suo codice. Il codice del billing account entra solo se chi agisce lo può vedere: dentro un verbo che gira coi diritti del proprietario la visibilità non filtra, e la frase direbbe il codice di un cliente di un'altra azienda. Fuori dal perimetro esce il numero interno.

---

### 🏢 La commessa: stessa regola, un errore tecnico

La commessa non la scrive una persona: nasce dal push della fatturazione, e la sua azienda si deriva sempre dal billing account. Un valore diverso può arrivare solo da un programma che sbaglia. Per questo il suo codice è `E_COMMESSA_EMITTENTE_BA_INCOERENTE`, di classe tecnica, e il contesto non porta un campo da accendere nel form.

Per la commessa il controllo conta più che altrove: la sua azienda è la chiave con cui il sistema decide chi la vede. Una commessa con l'azienda sbagliata non dà errore a video: sparisce, e il lavoro non viene fatturato.

---

### 🔀 Quando gira, e perché solo su due colonne

Scatta alla creazione e quando si toccano il cliente o l'azienda, non a ogni modifica. Se girasse a ogni modifica, il giorno in cui un cliente cambiasse azienda tutti i suoi documenti diventerebbero intoccabili; quel caso ha il suo presidio altrove: si impedisce di spostare il cliente.

**Su bolla e reso gira dopo la normalizzazione** (fascia `_z10_`; sugli altri documenti `_a10_`): lì il billing account spesso lo eredita il normalize, dall'ordine o dalla bolla d'origine, e un controllo anticipato vedrebbe il campo vuoto.

**Senza billing account non controlla niente.** Dove il billing account è obbligatorio parla il vincolo della colonna; su bolla e reso un documento senza cliente non ha un'azienda con cui confrontarsi.

I risolutori possono sollevare `E_EMITTENTE_DEFAULT_MISSING`: è un difetto di configurazione, e il controllo non lo maschera.

---

### ⚠️ Che cosa oggi non copre

* Sulla bolla il montaggio passa come nome del documento il codice della sorgente, `DDT_VENDITA`, invece di un'etichetta leggibile come fanno gli altri documenti: la frase che legge l'operatore comincia con quel codice seguito dal numero della bolla.

---

### Codici errore

* `E_DOC_EMITTENTE_BA_INCOERENTE` — l'emittente del documento non è quello del billing account (tutti i documenti tranne la commessa).
* `E_COMMESSA_EMITTENTE_BA_INCOERENTE` — lo stesso sulla commessa, di classe tecnica.
* `E_DOC_RIGHE_LOCK_MONTAGGIO` — montaggio sbagliato.
* `E_EMITTENTE_DEFAULT_MISSING` — propagato dai risolutori.

---

### Test

* `db/pgtap/vendite/test-guard-emittente-ba-unico-v1.sql` — il montaggio sui documenti, l'azienda sbagliata, la frase, la bolla senza cliente, il montaggio errato.
* `db/pgtap/vendite/test-fatture-guard-emittente-ba-v1.sql` — la fattura.
* `db/pgtap/magazzino/test-assets-guard-emittente-ba-v1.sql` — il seriale di magazzino.
* `db/pgtap/dbops/test-punti-canale-campo-v1.sql` — il campo del form nel contesto, solo dove l'errore non è tecnico.

---

### Note di migrazione

* 2026-10-10 — prende il posto di sette funzioni, una per tabella, che ripetevano la stessa regola con sei codici d'errore diversi e frasi che mostravano nomi di colonna; i sei codici dei documenti diventano `E_DOC_EMITTENTE_BA_INCOERENTE`.
* 2026-10-19 — con la grammatica unica dei codici dei documenti, l'argomento del montaggio della bolla passa da `DDT` a `DDT_VENDITA`, anche se lì è un'etichetta e non un codice.
* 2026-11-22 — si aggiunge il seriale di magazzino, e il codice del billing account entra nella frase solo se è nel perimetro di chi agisce.
* 2026-11-26 — si aggiunge la fattura, sulla chiave del ruolo dell'emittente.

---

{% include-markdown "signature-core.md" %}
