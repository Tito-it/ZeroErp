## 📘 Documentazione Concettuale – Trigger function `pagamenti.trgfn_vendite_movimenti_sync_contabile_from_riga`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_movimenti](/dbzero/pagamenti/tabelle/vendite_movimenti) — la tabella su cui il trigger è montato
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — la riga da cui copia i riferimenti
> * [pagamenti.vendite_contabili_righe_stati](/dbzero/pagamenti/tabelle/vendite_contabili_righe_stati) — lo stato alla registrazione, che dice se fattura e cliente vuoti si ammettono
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_registra_distinta_interna](/dbzero/pagamenti/funzioni/fn_registra_distinta_interna) — la registrazione, che scrive il movimento nominando la riga
> * [pagamenti.trgfn_vendite_movimenti_guard_immutabile](/dbzero/pagamenti/funzioni/trgfn_vendite_movimenti_guard_immutabile) — l'aggiornamento del movimento, che si ferma prima di arrivare qui
> * [script.trgfn_guard_emittente_scope](/dbzero/script/funzioni/trgfn_guard_emittente_scope) — il guard di scope del movimento, che gira dopo questo

---

### 🎯 Scopo Principale

Tiene i riferimenti di un movimento coerenti con la sua riga contabile: quando il movimento
nomina una riga (`contabile_riga_id`), ne copia testata, fattura, billing account e rata, e
rifiuta un valore passato dal chiamante, o un importo, che dica un'altra cosa.

---

### Il movimento non racconta una storia diversa dalla sua riga

Se il movimento porta `contabile_riga_id`, il trigger legge dalla riga i quattro riferimenti
(`contabile_id`, `fattura_id`, `billing_account_id`, `scadenza_id`) e l'importo:

* un riferimento passato dal chiamante e **diverso** da quello della riga è rifiutato;
* un riferimento lasciato vuoto, o uguale, passa;
* l'importo dev'essere quello della riga: un importo diverso è rifiutato come un riferimento;
* alla fine i quattro valori sono quelli della riga.

L'aggiornamento di un movimento non arriva fin qui: il movimento è immutabile, e lo ferma prima
[trgfn_vendite_movimenti_guard_immutabile](/dbzero/pagamenti/funzioni/trgfn_vendite_movimenti_guard_immutabile)
(fase `a05`). Il trigger lavora di fatto sull'inserimento.

⭐ Per questo i riferimenti del movimento non sono una seconda sorgente di verità: chi scrive il
movimento non li decide, li riceve.

⚠️ La rata segue la stessa regola degli altri tre: se la riga non ha rata, anche il movimento
resta senza, e un chiamante che ne passa una è rifiutato.

⚠️ **Chi legge quei riferimenti gira dopo.** Il guard di scope del movimento
(`trg_vendite_movimenti_z10_guard_emittente_scope_ins_upd`) giudica la fattura che questo
trigger scrive: per questo è montato in `z10`, dopo tutti gli `a10`. Se girasse prima, su un
movimento scritto senza fattura la vedrebbe vuota e lascerebbe passare: sotto la row security
non si vedrebbe, dentro una funzione `SECURITY DEFINER` sì. Il gemello sulla distinta
(`trg_vendite_movimenti_z10_guard_scope_conto_ins_upd`) gira in `z10` per la stessa ragione: il
`contabile_id` lo scrive questo trigger, e sul movimento da attribuire, senza fattura, è l'unico
perimetro che c'è.

---

### ⭐ Da una riga non abbinata non nasce un movimento, salvo il denaro da attribuire

È il rifiuto centrale della registrazione: una riga senza fattura o senza billing account non è
attribuita a un documento, e da lei non si deriva un movimento.

L'eccezione è il denaro **da attribuire**: fattura e billing account **tutti e due** vuoti si
accettano se lo stato della riga si registra in uno stato che non chiede l'abbinamento (il suo
`codice_interno_alla_registrazione` porta a uno stato con `richiede_abbinamento` falso: oggi
`SOSPESA → DA_ATTRIBUIRE`). Uno solo dei due vuoto, o uno stato senza esito alla registrazione
(una scartata), resta un rifiuto.

---

### ⚠️ Vale solo per i movimenti che nominano una riga

`contabile_riga_id` è facoltativo. Un movimento scritto senza riga non incontra questo trigger,
e deve portare la fattura: lo dicono i vincoli della tabella (un movimento senza fattura nasce
solo da una riga; fattura e billing account mancano insieme o non mancano). Non è il percorso
della registrazione, è il percorso di chi scrive a mano.

---

### Codici errore

* `E_RIGA_CONTABILE_NON_TROVATA` (`NON_TROVATO`) — la riga nominata non esiste.
* `E_RIGA_CONTABILE_SENZA_ABBINAMENTO` (`CONFLITTO_STATO`) — la riga non ha fattura o billing
  account, e non è denaro da attribuire.
* `E_MOVIMENTO_RIFERIMENTO_INCOERENTE` (`DATO_ERRATO`) — uno dei quattro riferimenti passati, o
  l'importo, è diverso da quello della riga; il contesto dice quale.

---

### Test

* `db/pgtap/pagamenti/test-vendite-movimenti-contabile-riga.sql` — la testata derivata dalla
  riga, un valore manuale coerente accettato, uno incoerente rifiutato.
* `db/pgtap/pagamenti/test-abbinamento-rata.sql` — il posting copia la rata sul movimento, e un
  movimento che nomina un'altra rata è rifiutato.
* `db/pgtap/pagamenti/test-registrazione-presidi-v1.sql` — un movimento senza fattura e senza
  riga è rifiutato dal vincolo; un movimento per una scartata senza fattura è
  `E_RIGA_CONTABILE_SENZA_ABBINAMENTO`; un importo diverso da quello della riga è
  `E_MOVIMENTO_RIFERIMENTO_INCOERENTE`.
* `db/pgtap/pagamenti/test-fn-posta-contabile.sql` — il movimento della sospesa nasce senza
  fattura né cliente.

---

### Note di migrazione

* 2026-02-13 — prima stesura, sui tre riferimenti testata, fattura e billing account.
* 2026-08-21 — i rifiuti, fino ad allora `E_GENERICO`, passano ai codici registrati. Nessun
  predicato è cambiato.
* 2026-08-22 — si copia anche `scadenza_id`: da tre riferimenti a quattro, stesso meccanismo e
  stesso rifiuto.
* 2026-12-14 — revisione pagamenti, giro 2b: si ammette il denaro da attribuire (fattura e
  cliente vuoti se lo stato d'arrivo della riga non li pretende), si confronta anche l'importo,
  e l'aggiornamento del movimento lo ferma prima il guard dell'immutabilità; cadono i tre buchi
  che riguardavano l'aggiornamento e l'importo.

---

{% include-markdown "signature-core.md" %}
