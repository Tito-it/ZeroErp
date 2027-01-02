## 📘 Documentazione Concettuale – Funzione `vendite.fn_annulla_reso`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.resi](/dbzero/vendite/tabelle/resi) — la testata
> * [vendite.resi_righe_riconsegne](/dbzero/vendite/tabelle/resi_righe_riconsegne) — ciò che è già stato rispedito
> * [vendite.resi_righe_accrediti](/dbzero/vendite/tabelle/resi_righe_accrediti) — ciò che è già stato accreditato
> * [config.stati_doc_reso](/dbzero/config/tabelle/stati_doc_reso) — quale stato è di annullo
> * [config.transizioni_stati_reso](/dbzero/config/tabelle/transizioni_stati_reso) — i passaggi ammessi, e il permesso che chiedono
>
> Approfondimento funzioni:
>
> * [vendite.fn_conferma_reso](/dbzero/vendite/funzioni/fn_conferma_reso) — il verbo opposto
> * [script.fn_check_reso_annullabile](/dbzero/script/funzioni/fn_check_reso_annullabile) — i motivi che lo impediscono
> * [script.fn_guard_passaggio](/dbzero/script/funzioni/fn_guard_passaggio) — il permesso del passaggio
> * [vendite.fn_annulla_accredito_riga_reso](/dbzero/vendite/funzioni/fn_annulla_accredito_riga_reso) — la strada da prendere prima, se c'è un accredito
> * [magazzino.fn_storna_movimenti_sorgente](/dbzero/magazzino/funzioni/fn_storna_movimenti_sorgente) — lo storno dei carichi
> * [vendite.fn_ordine_proietta_stato_evasione](/dbzero/vendite/funzioni/fn_ordine_proietta_stato_evasione) — lo stato dell'ordine
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — il reso della merce
> * [Gestione magazzino](/guide/gestione-magazzino) — lo storno del rientro
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — stati, verbi e permessi

---

### 🎯 Scopo Principale

Annulla un reso e disfa ciò che la conferma aveva fatto: storna i carichi di magazzino, ricalcola gli ordini e riporta la bolla a `CONSEGNATO`.

È il verbo opposto a `vendite.fn_conferma_reso`, in una transazione sola. Su una bozza cambia solo lo stato, perché non c'era nessun effetto.

---

### Chi può, e su quale reso

Gira coi permessi del proprietario, quindi controlla da sé:

* **il perimetro**: il reso si prende, e si blocca, fra quelli che chi agisce può vedere. Un reso di un'altra azienda risponde come uno che non c'è;
* **il permesso**: quello scritto nella riga del passaggio, prima di qualunque scrittura. Chi fa disfa: annullare un reso confermato chiede *Conferma reso*. Annullare una bozza non chiede un'azione sua: basta il permesso sul reso, che controlla il backend.

La destinazione è lo stato di annullo del vocabolario, e da dove ci si arriva lo dice la matrice dei passaggi: oggi dalla bozza e dal confermato. Un reso già annullato lo ferma il controllo del permesso (`E_DOC_GIA_NELLO_STATO`).

---

### ⛔ Quando non si può: un effetto è già partito

Il verbo solleva il primo motivo di `script.fn_check_reso_annullabile`, la stessa check che spegne il pulsante «Annulla».

1. **Il reso è già stato rispedito** (`E_RESO_ANNULLO_CON_RICONSEGNE`): una riga ha un legame con una bolla di riconsegna. Se quella bolla si annulla il legame sparisce, e il reso torna annullabile.
2. **Il reso è già stato accreditato** (`E_RESO_ANNULLO_CON_ACCREDITO`): la rettifica è in commessa e il giro di fatturazione la raccoglie da solo. Annullare il reso farebbe uscire una nota di credito per un reso che non esiste più. Si annulla prima l'accredito sulla riga, poi il reso.
3. **La merce è già ripartita** (`E_RESO_ANNULLO_MERCE_USCITA`): lo storno toglierebbe da una posizione più di quanto ha adesso. Vale anche a magazzino ritirato, che è vuoto: il motivo resta la merce.

---

### ⭐ Si rifiuta, non si trascina

L'annullo dell'accredito non parte da sé, perché pretende un **motivo** e qui nessuno lo ha dato. E se anche una sola rettifica è già uscita, l'annullo del reso non deve avvenire affatto, non avvenire a metà.

Il controllo guarda se **esiste** un accredito, non in che stato sono le rettifiche. Se è troppo tardi per disfarlo lo dice il verbo dell'accredito: ricalcolarlo qui sarebbe una seconda copia della stessa regola.

⚠️ **Tre posti che cambiano insieme**: questo motivo, `script.fn_check_rinuncia_reversibile` e `vendite.fn_annulla_accredito_riga_reso`. I primi due tornano a dire sì solo perché l'annullo dell'accredito **cancella** le righe. Se un giorno le marcasse soltanto, il reso non si annullerebbe più, in silenzio.

Il verso opposto è chiuso: un reso annullato esce dalla coda degli accrediti, e il verbo che accredita lo rifiuta.

---

### Che cosa si disfa

**Solo se il reso era confermato**, perché quegli effetti nascono lì:

* gli ordini delle righe per riconsegna si ricalcolano: la merce resa non riapre più il residuo;
* la bolla torna da `RESO` a `CONSEGNATO`, se i resi confermati rimasti non coprono più tutta la merce. Come alla conferma conta solo la merce, non gli oneri: le due funzioni cambiano insieme.

**Sempre**, da qualunque stato: i carichi si stornano. Che cosa c'è da stornare lo dice **il registro di magazzino**, non un nuovo calcolo su quel che il reso muoverebbe. Un reso mai confermato non ha movimenti, e uno senza carichi si annulla anche a magazzino ritirato.

La merce bloccata per altri non ferma lo storno.

Se manca dalla configurazione il tipo di sorgente del reso il verbo si ferma: un annullo che non storna lascerebbe in giacenza merce che non c'è.

---

### ⚠️ Che cosa oggi non copre

**La bolla non si blocca mai.** Il conto «non è più resa per intero» si fa senza lucchetto: due resi della stessa bolla annullati insieme non si vedono a vicenda. (RE-4)

---

### Codici errore

* `E_VALIDAZIONE` — reso mancante o non valido.
* `E_RESO_NOT_FOUND` — il reso non c'è, o è fuori dal perimetro.
* `E_PERMESSO_NEGATO` — manca l'azione chiesta dal passaggio.
* `E_DOC_GIA_NELLO_STATO` — il reso è già annullato.
* `E_RESO_STATO_NON_ANNULLABILE` — da quello stato non si annulla.
* `E_RESO_ANNULLO_CON_RICONSEGNE`, `E_RESO_ANNULLO_CON_ACCREDITO`, `E_RESO_ANNULLO_MERCE_USCITA` — i tre motivi della check.
* `E_CONFIG_MANCANTE` — manca il tipo di sorgente del reso.

---

### Test

* `db/pgtap/vendite/test-annulla-reso-gate-accredito-v1.sql` — il rifiuto col reso accreditato, e che cade dopo l'annullo dell'accredito.
* `db/pgtap/vendite/test-check-reso-annullabile-v1.sql` — la merce ripartita, il magazzino ritirato, il pulsante e il verbo che dicono la stessa cosa.
* `db/pgtap/vendite/test-resi-motore-v1.sql` — il rifiuto col reso rispedito, e l'annullo.
* `db/pgtap/vendite/test-bolla-onere-partita-reso-v1.sql` — la bolla con un onere torna a `CONSEGNATO`.
* `db/pgtap/magazzino/test-reso-carico-v1.sql` — lo storno dei carichi.

---

### Note di migrazione

* 2026-07-13 — nasce col reso di vendita (brief-db-resi-vendita).
* 2026-08-19 — arriva il rifiuto sul reso accreditato.
* 2026-09-28 — l'annullo storna i carichi (brief-db-magazzino-lotto-3-bis-carico-da-reso).
* 2026-11-03 — il ritorno della bolla conta solo la merce (brief-db-addebito-trasporto-ordine).
* 2026-11-14 — gli stati si leggono dal vocabolario (brief-db-stati-documento-dal-vocabolario).
* 2026-12-12 — i motivi passano a `script.fn_check_reso_annullabile`, con quello della merce ripartita.

---

{% include-markdown "signature-core.md" %}
