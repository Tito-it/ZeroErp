## 📘 Documentazione Concettuale – Trigger function `script.trgfn_doc_stato_solo_dal_verbo`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_doc_scrivi_stato](/dbzero/script/funzioni/fn_doc_scrivi_stato) — la scrittura dello stato dal verbo, che accende la variabile di transazione
> * [script.fn_is_proprietario_tabella](/dbzero/script/funzioni/fn_is_proprietario_tabella) — chi scrive è il proprietario della tabella
> * [script.fn_doc_stato_modello](/dbzero/script/funzioni/fn_doc_stato_modello) — la mappa: la colonna di stato della testata
> * [script.trgfn_doc_stato_iniziale](/dbzero/script/funzioni/trgfn_doc_stato_iniziale) — la nascita, l'altra metà della regola sullo stato
>
> Guide:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita#5-chi-cambia-lo-stato-il-verbo) — §5, chi cambia lo stato: il verbo
> * [Architettura dei permessi e delle autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — §7.4, i verbi che girano coi diritti del proprietario

---

### 🎯 Scopo Principale

La porta dello stato: la colonna di stato di un documento del modello si cambia solo dalla scrittura del suo verbo.

Il verbo protegge solo se non si può aggirare. Una testata l'applicazione la scrive anche per i campi ordinari, quindi non le si toglie la scrittura sulla tabella: si chiude la sola colonna di stato, e con un trigger, perché un permesso sulla singola colonna non regge al giro dei permessi di ogni rilascio, che rimette quelli di tabella.

---

### Due condizioni insieme

Un cambio della colonna di stato passa solo se sono vere **tutte e due**:

* la variabile di transazione `zeroerp.doc_cambio_stato` porta questa testata e questo documento: la accende `script.fn_doc_scrivi_stato`;
* chi scrive è il proprietario della tabella: un verbo che gira coi diritti del proprietario, non l'applicazione che accende la variabile da sé.

Altrimenti `E_DOC_STATO_SOLO_DAL_VERBO`, di classe tecnica: nessuna maschera cambia lo stato con una modifica diretta. Un aggiornamento che riscrive lo stesso stato passa.

---

### Dove è montato

Su ogni testata della mappa del modello: i documenti di vendita, fatture e lotti di fatturazione compresi, e la versione di listino. Il trigger è `BEFORE UPDATE OF` la colonna di stato, fascia `_a05_`, il rifiuto che parla per primo. Non ha argomenti: la colonna di stato la dice la mappa, e una testata fuori dalla mappa si ferma con `E_SCRIPT_CHIAMATA_NON_VALIDA`.

`UPDATE OF` è la forma giusta perché nessun altro trigger `BEFORE` scrive la colonna di stato di queste testate. I documenti interni di magazzino non sono nella mappa e hanno una porta loro.

---

### Codici errore

* `E_DOC_STATO_SOLO_DAL_VERBO` — lo stato cambia fuori dal verbo (tecnico).
* `E_SCRIPT_CHIAMATA_NON_VALIDA` — montato su una testata fuori dalla mappa.

---

### Test

* `db/pgtap/script/test-doc-verbo-comune-e-porta-v1.sql` — il montaggio dal catalogo, il rifiuto dell'aggiornamento diretto (anche con la variabile accesa dall'applicazione), il verbo con e senza l'azione.
* I test «al modello» dei singoli documenti (`db/pgtap/vendite/test-*-al-modello-v1.sql`) — la porta su ogni testata.

---

### Note di migrazione

* 2026-10-25 — nasce su bolla e reso, al posto delle due porte del registro di magazzino che chiudevano solo i passaggi che muovono merce (`E_DDT_STATO_SOLO_DA_VERBO`, `E_RESO_STATO_SOLO_DA_VERBO`, ritirati). Gli altri documenti la ricevono quando sono portati al modello.

---

{% include-markdown "signature-core.md" %}
