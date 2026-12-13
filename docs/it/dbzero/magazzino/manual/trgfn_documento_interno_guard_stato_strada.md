## 📘 Documentazione Concettuale – Trigger function `magazzino.trgfn_documento_interno_guard_stato_strada`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.inventari](/dbzero/magazzino/tabelle/inventari) — dove è montato
> * [magazzino.rettifiche](/dbzero/magazzino/tabelle/rettifiche) — dove è montato
> * [magazzino.trasferimenti](/dbzero/magazzino/tabelle/trasferimenti) — dove è montato
>
> Approfondimento funzioni:
>
> * [magazzino.trgfn_documento_interno_guard_transizione](/dbzero/magazzino/funzioni/trgfn_documento_interno_guard_transizione) — la matrice degli stati, che parla dopo
> * [magazzino.fn_posta_inventario](/dbzero/magazzino/funzioni/fn_posta_inventario) — chi apre la porta per l'inventario
> * [magazzino.fn_posta_rettifica](/dbzero/magazzino/funzioni/fn_posta_rettifica) — chi apre la porta per la rettifica
> * [magazzino.fn_posta_trasferimento](/dbzero/magazzino/funzioni/fn_posta_trasferimento) — chi apre la porta per il trasferimento
> * [script.fn_is_proprietario_tabella](/dbzero/script/funzioni/fn_is_proprietario_tabella) — «chi scrive è un verbo»

---

### 🎯 Scopo Principale

Tiene le due regole di stato e di strada dei documenti interni di magazzino (inventari, rettifiche e
trasferimenti): **il cestino** e **la porta `POSTED`**. Una funzione sola per le tre famiglie: ogni tabella le
passa il nome della propria colonna di stato e quello dell'impostazione di registrazione.

È montata coi trigger `trg_inventari_a05_guard_stato_strada_upd_dlt`,
`trg_rettifiche_a05_guard_stato_strada_upd_dlt` e `trg_trasferimenti_a05_guard_stato_strada_upd_dlt`, prima
della cancellazione e dell'aggiornamento della colonna di stato.

---

### ⭐ Chi parla prima

La fase a05 è quella delle regole di stato e di strada: parla prima della chiave inesistente e della matrice delle
transizioni ([magazzino.trgfn_documento_interno_guard_transizione](/dbzero/magazzino/funzioni/trgfn_documento_interno_guard_transizione),
a10). La conseguenza è voluta: chi scrive `POSTED` fuori dall'operazione riceve
`E_MAG_DOCUMENTO_POSTED_SOLO_DA_OPERAZIONE` **da qualunque stato di partenza**, anche da uno da cui la matrice non
ammetterebbe la transizione. La strada prima del valore.

---

### La porta `POSTED`

Un documento «registrato» senza movimenti dietro direbbe il falso. `POSTED` è ammesso solo se valgono **due
condizioni insieme**:

1. l'impostazione di registrazione della famiglia (per esempio `zeroerp.magazzino_posting_inventario`), valida
   per la sola transazione, porta l'id del documento. La impostano le funzioni di registrazione e la azzerano in
   coda. Dice **quale operazione e quale documento**;
2. chi esegue è il proprietario della tabella
   ([script.fn_is_proprietario_tabella](/dbzero/script/funzioni/fn_is_proprietario_tabella)). Dice **che la
   scrittura passa da un verbo**: i verbi girano con i privilegi del proprietario, l'applicazione no.

La seconda condizione serve perché l'impostazione l'applicazione può accenderla da sola: da sola non apre niente,
altrimenti si potrebbe segnare un documento come registrato senza movimenti e senza il permesso.

Un aggiornamento diretto a `POSTED` è `E_MAG_DOCUMENTO_POSTED_SOLO_DA_OPERAZIONE` (tecnico: nessuna interfaccia lo
produce). Nel contesto dell'errore `dentro_verbo` e `db_user` dicono quale delle due condizioni è mancata.

---

### Il cestino

Le righe cascano con la testata; cancellare un documento registrato lascerebbe i movimenti con una sorgente
sparita. Si elimina **solo una bozza** (`DRAFT`); un documento che non serve più e non è registrato si annulla
(`CANCEL`), anche questo dalla bozza: un confermato si riporta prima in `DRAFT`.

---

### Codici errore

* `E_MAG_DOCUMENTO_POSTED_SOLO_DA_OPERAZIONE` — `POSTED` senza l'impostazione dell'operazione, o fuori da un
  verbo, da qualunque stato di partenza.
* `E_MAG_DOCUMENTO_NON_ELIMINABILE` — cancellazione di un documento che non è in bozza.

---

### Test

* `db/pgtap/magazzino/test-documenti-interni-guard-v1.sql` — la porta e il cestino; il test 5: `DRAFT -> POSTED`
  riceve la porta, perché la strada parla prima della matrice.
* `db/pgtap/script/test-fn-is-proprietario-tabella-v1.sql` — la porta chiede il proprietario anche con
  l'impostazione accesa.
* `db/pgtap/dbops/test-immutabilita-parla-per-prima-v1.sql` — il presidio dell'ordine: ogni guard «non si tocca mai» è montato in a03, ogni guard di stato e di strada in a05, e nessun trigger di riga ordina prima di loro senza esserlo.

---

### Note di migrazione

* 2026-12-08 — nasce dalla divisione di `magazzino.trgfn_documento_interno_guard_transizione`: il cestino e la
  porta `POSTED` passano in fase a05, lì resta la matrice (a10). La storia delle due regole (la porta che dal
  2026-09-25 chiede anche il proprietario) sta nella pagina della matrice.

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
