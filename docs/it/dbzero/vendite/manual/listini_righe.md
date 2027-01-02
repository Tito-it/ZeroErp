## 📘 Documentazione Concettuale – Tabella `vendite.listini_righe`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) — la versione che dà alla riga il suo periodo
> * [vendite.listini_righe_componenti](/dbzero/vendite/tabelle/listini_righe_componenti) — i prezzi dei componenti dei kit
> * [vendite.listini_kit](/dbzero/vendite/tabelle/listini_kit) — la periodicità dei kit
> * [catalogo.articoli](/dbzero/catalogo/tabelle/articoli) — l'articolo
> * [catalogo.unita_misura](/dbzero/catalogo/tabelle/unita_misura) — l'unità del prezzo
>
> Approfondimento viste:
>
> * [vendite.vw_listini_righe_azioni](/dbzero/vendite/views/vw_listini_righe_azioni) — perché una riga non si modifica o non si rettifica
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_listini_righe_guard_stato](/dbzero/vendite/funzioni/trgfn_listini_righe_guard_stato) — si scrive solo in bozza
> * [vendite.fn_rettifica_riga_listino](/dbzero/vendite/funzioni/fn_rettifica_riga_listino) — la sola scrittura fuori dalla bozza
> * [vendite.fn_listino_periodicita_articolo](/dbzero/vendite/funzioni/fn_listino_periodicita_articolo) — la periodicità di un articolo sul listino
> * [vendite.trgfn_listini_righe_guard_uom_periodo](/dbzero/vendite/funzioni/trgfn_listini_righe_guard_uom_periodo) — l'unità che si converte per tutto il periodo
> * [vendite.fn_resolve_prezzo_listino_v2](/dbzero/vendite/funzioni/fn_resolve_prezzo_listino_v2) — il risolutore che le legge
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — le righe nel listino
> * [Le unità di misura](/guide/unita-di-misura) — le conversioni e i listini

---

### 🎯 Scopo Principale

Una riga di `vendite.listini_righe` è il prezzo di un articolo semplice, in un'unità di misura, dentro una versione di listino.

La riga non dice per chi vale: il cliente, l'utility e l'azienda non ci sono. Quale listino usare lo decidono il contratto del cliente o la
sua categoria; trovata la versione, il prezzo è uno solo. Non c'è un ripiego da una riga «specifica» a una «generica».

---

### Una riga accesa per versione, articolo e unità

Lo tiene l'indice unico `uq_listini_righe_key_attiva`, che conta le sole righe accese. Lo stesso articolo può avere due righe in due unità
diverse. Il prezzo è zero o più: il prezzo zero è un prezzo.

Il prezzo ha dieci decimali, e la riga di commessa li conserva tutti. Ciò che viene dopo ne tiene meno: l'attività fatturabile, e ancora meno la
riga di fattura.

---

### ⭐ Articolo, unità e versione sono l'identità della riga

Dopo l'inserimento non cambiano (`E_LISTINO_RIGA_IDENTITA_IMMUTABILE`): per cambiarli si elimina la riga e se ne crea una nuova. È
l'altro lato della regola sulla provenienza del prezzo: chi cita una riga di listino (una riga di documento, di commessa, un'attività
fatturabile) deve avere il suo stesso articolo e la sua stessa unità. Se la riga cambiasse articolo, chi la cita resterebbe incoerente.

---

### Un kit non ha una riga qui

Il prezzo di un kit è la somma dei prezzi dei suoi componenti, che stanno in `vendite.listini_righe_componenti`. La sua periodicità sta in
`vendite.listini_kit`.

---

### La periodicità

È facoltativa. Su una quota fissa è il ritmo con cui **ogni contratto** del listino la paga; sulle altre voci è la periodicità proposta a chi
la prende con un'adesione. Chi la vuole, per una riga o per un kit, la chiede a `vendite.fn_listino_periodicita_articolo`.

Una quota fissa a canone senza periodicità ferma l'attivazione della versione. Dopo l'attivazione non la può perdere, perché la riga non si
tocca più.

---

### ⭐ Le righe si scrivono solo in bozza

In una versione attivata, anche finita, le righe non si aggiungono, non si modificano e non si eliminano. Fuori dalla bozza c'è una sola
scrittura, la **rettifica** del prezzo di una riga della versione in vigore, col motivo: la traccia resta nella riga, in
`meta.rettifiche_controllate[]`.

---

### ⭐ L'unità di un prezzo si converte per tutto il periodo della versione

In ogni giorno del periodo della versione l'unità della riga deve avere un fattore per l'articolo: è l'unità base, oppure c'è una
mappatura o una conversione generale in vigore quel giorno. Altrimenti il listino offrirebbe, da un certo giorno, un prezzo in un'unità
che non si sa convertire.

La regola si può rompere da tre lati, e ognuno ha il suo guard:

| Che cosa cambia | Chi lo controlla |
| --- | --- |
| un prezzo nuovo, o uno riacceso | `vendite.trgfn_listini_righe_guard_uom_periodo` |
| il periodo della versione, che si allunga o si sposta | [vendite.trgfn_listini_versioni_guard_uom_periodo](/dbzero/vendite/funzioni/trgfn_listini_versioni_guard_uom_periodo) |
| il catalogo, sotto una versione attivata e non finita | [catalogo.trgfn_uom_guard_listini_attivi](/dbzero/catalogo/funzioni/trgfn_uom_guard_listini_attivi) |

Una bozza rotta dal catalogo resta rotta finché nessuno la guarda: la ferma
[l'attivazione](/dbzero/script/funzioni/fn_check_versione_listino_attivabile).

---

### Codici errore

* `E_LISTINO_RIGA_IDENTITA_IMMUTABILE` — cambia l'articolo, l'unità o la versione di una riga che c'è.
* `E_RIGA_LISTINO_VERSIONE_NON_IN_BOZZA`, `E_RIGA_LISTINO_VERSIONE_CHIUSA` — una scrittura fuori dalla bozza.
* `E_LISTINO_UOM_NON_CONVERTIBILE` — l'unità non si converte in un giorno del periodo.

---

### Test

* `db/pgtap/vendite/test-listino-riga-scrivibile-v1.sql` — si scrive solo in bozza.
* `db/pgtap/vendite/test-listino-rettifica-riga-v1.sql` — la rettifica.
* `db/pgtap/vendite/test-listino-uom-periodo-v1.sql` — l'unità e il periodo, sui tre lati.
* `db/pgtap/vendite/test-guard-listino-riga-coerente-v1.sql` — l'identità della riga e chi la cita.
* `db/pgtap/vendite/test-listini-righe-guard-tipologia-v1.sql` — l'articolo della tipologia del listino.

---

### Note di migrazione

* 2026-10-15 — articolo, unità e versione diventano immutabili anche nel database; prima lo faceva solo il backend.
* 2026-11-10 — la regola dell'unità vale per tutto il periodo; prima si guardava il solo giorno di decorrenza.

---

{% include-markdown "signature-core.md" %}
