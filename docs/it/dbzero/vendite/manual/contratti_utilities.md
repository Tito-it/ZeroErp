## 📘 Documentazione Concettuale – Tabella `vendite.contratti_utilities`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti](/dbzero/vendite/tabelle/contratti) — il contratto
> * [vendite.offerte_commerciali_utilities](/dbzero/vendite/tabelle/offerte_commerciali_utilities) — la scheda gemella dell'offerta
> * [anagrafiche.istanze_dati_precontrattuali](/dbzero/anagrafiche/tabelle/istanze_dati_precontrattuali) — i dati del contatore da cui la scheda nasce
> * [config.classi_utenze](/dbzero/config/tabelle/classi_utenze) — le classi d'utenza
> * [config.tipi_utenze](/dbzero/config/tabelle/tipi_utenze) — i tipi d'uso
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_contratti_snapshot_precontrattuali](/dbzero/vendite/funzioni/trgfn_contratti_snapshot_precontrattuali) — la scheda alla nascita del contratto
> * [vendite.fn_doc_fornitura_da_anagrafica](/dbzero/vendite/funzioni/fn_doc_fornitura_da_anagrafica) — la regola che la prende dall'anagrafica
> * [vendite.trgfn_doc_fornitura_segue_cliente](/dbzero/vendite/funzioni/trgfn_doc_fornitura_segue_cliente) — la scheda quando cambia il contatore
> * [vendite.trgfn_doc_fornitura_guard_coppia](/dbzero/vendite/funzioni/trgfn_doc_fornitura_guard_coppia) — la scheda è della fornitura del contratto
> * [vendite.trgfn_contratti_utilities_guard_tipo_classe](/dbzero/vendite/funzioni/trgfn_contratti_utilities_guard_tipo_classe) — tipo d'uso e classe vanno d'accordo
> * [vendite.fn_create_contratto](/dbzero/vendite/funzioni/fn_create_contratto) — le correzioni dell'operatore alla creazione
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — la scheda nel contratto
> * [Gestione delle istanze utility](/guide/gestione-delle-istanze-utility) — il contatore e i suoi dati

---

### 🎯 Scopo Principale

La scheda di fornitura del contratto: classe d'utenza, tipo d'uso e parametri tecnici del contatore, come valgono per questo contratto. Al più una per contratto.

È ciò che il prezzo e l'aliquota leggono del contatore: la classe per il listino, il tipo d'uso per l'IVA.

---

### ⭐ Una copia, perché il contratto resti fermo

I dati del contatore in anagrafica possono cambiare. Il contratto tiene i suoi: una correzione fatta domani in anagrafica non cambia le condizioni di un contratto attivo.
Il riferimento al record d'origine resta scritto, per sapere da dove i dati vengono.

Tipo d'uso e classe si scrivono tutti e due, anche se il tipo si ricava dalla classe: chi cerca un prezzo legge la scheda senza rifare la deduzione, e il
contratto resta com'era se domani la classe cambia tipo.

---

### Da dove viene, e quando cambia

| Momento | Che cosa succede |
| --- | --- |
| Nascita del contratto | la scheda si copia dai dati precontrattuali del contatore, se ci sono |
| Creazione con la scheda compilata | le voci scritte dall'operatore **correggono** quelle dell'anagrafica; se l'anagrafica non ne ha, la scheda nasce da quelle |
| Passaggio da un'offerta | la scheda dell'offerta **sovrascrive** quella dell'anagrafica: sono i dati negoziati |
| In bozza | la scheda si corregge |
| In bozza, cambio di contatore | la scheda si rifà da capo dai dati del contatore nuovo, e le correzioni a mano si perdono: valevano per l'altro |
| Fuori bozza | la scheda è ferma (`E_DOC_DATI_COLLEGATI_NON_BOZZA`) |

Un contratto può non avere la scheda: succede quando il contatore non ha dati e nessuno li ha scritti. La sua fornitura dev'essere quella della testata
(`E_DOC_FORNITURA_FUORI_TESTATA`).

---

### Tipo d'uso e classe: o tutti e due, o nessuno

* Su una utility **che ha i tipi d'uso** (energia, gas) sono obbligatori entrambi, e la classe deve appartenere a quel tipo.
* Su una utility **che non li ha** (commercio) devono essere vuoti entrambi.

---

### ⚠️ Che cosa oggi non copre

* La scheda non se ne va con il contratto: la chiave esterna ferma la cancellazione di una bozza che ne ha una, anche se la bozza è vuota. Sull'offerta la stessa
  scheda segue invece la testata.

---

### Codici errore

* `E_DOC_DATI_COLLEGATI_NON_BOZZA` — la scheda si tocca fuori bozza.
* `E_DOC_FORNITURA_FUORI_TESTATA` — la scheda è di un'altra fornitura.
* `E_CONTRATTO_UTILITY_TIPO_CLASSE_OBBLIGATORI`, `E_CONTRATTO_CLASSE_TIPO_INCOERENTE`, `E_CONTRATTO_UTILITY_SENZA_DIMENSIONE_TIPO_CLASSE_VIETATI` — tipo d'uso e
  classe mancanti, in disaccordo o di troppo.

---

### Test

* `db/pgtap/vendite/test-fornitura-documento-segue-cliente-v1.sql` — la nascita, la correzione dell'operatore, il cambio di contatore.
* `db/pgtap/vendite/test-contratti-utilities-snapshot.sql` — la copia dall'anagrafica.
* `db/pgtap/vendite/test-contratti-utilities-guard-tipo-classe-v1.sql` — tipo d'uso e classe.
* `db/pgtap/rls/test-rls-contratti-satelliti.sql` — il perimetro.

---

### Note di migrazione

* 2026-04-14 — arriva il tipo d'uso accanto alla classe; sulle schede esistenti è stato ricavato dalla classe.
* 2026-10-12 — la scheda segue il contatore in bozza, e le voci dell'operatore correggono quella dell'anagrafica invece di scontrarsi con lei
  (brief-db-indirizzi-documento-seguono-il-cliente).

---

{% include-markdown "signature-core.md" %}
