## 📘 Documentazione Concettuale – Tabella `vendite.offerte_commerciali_utilities`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.offerte_commerciali](/dbzero/vendite/tabelle/offerte_commerciali) — l'offerta
> * [vendite.contratti_utilities](/dbzero/vendite/tabelle/contratti_utilities) — la scheda gemella del contratto
> * [anagrafiche.istanze_dati_precontrattuali](/dbzero/anagrafiche/tabelle/istanze_dati_precontrattuali) — i dati del contatore
> * [config.classi_utenze](/dbzero/config/tabelle/classi_utenze) — le classi d'utenza
> * [config.tipi_utenze](/dbzero/config/tabelle/tipi_utenze) — i tipi d'uso
>
> Approfondimento funzioni:
>
> * [vendite.fn_doc_fornitura_da_anagrafica](/dbzero/vendite/funzioni/fn_doc_fornitura_da_anagrafica) — la scheda dai dati del contatore
> * [vendite.trgfn_doc_fornitura_segue_cliente](/dbzero/vendite/funzioni/trgfn_doc_fornitura_segue_cliente) — la scheda quando cambia il contatore
> * [vendite.trgfn_doc_fornitura_guard_coppia](/dbzero/vendite/funzioni/trgfn_doc_fornitura_guard_coppia) — la scheda è della fornitura dell'offerta
> * [vendite.fn_push_offerta_a_contratto](/dbzero/vendite/funzioni/fn_push_offerta_a_contratto) — la copia nel contratto
>
> Guide:
>
> * [Gestione offerte commerciali](/guide/gestione-offerte-commerciali) — la scheda nell'offerta
> * [Gestione delle istanze utility](/guide/gestione-delle-istanze-utility) — il contatore e i suoi dati

---

### 🎯 Scopo Principale

La scheda di fornitura di un'offerta: classe d'utenza, tipo d'uso e parametri tecnici del contatore, come valgono per questa proposta. Al più una per offerta, perché un'offerta riguarda una fornitura sola.

È la gemella di quella del contratto: stesse voci, così il passaggio la copia senza conversioni.

---

### Una copia dei dati del contatore

I valori vengono dai dati precontrattuali del contatore, e il riferimento al record d'origine resta scritto. Da lì in poi sono dell'offerta: una correzione in anagrafica non la cambia.

⚠️ La compila chi crea l'offerta: il database non la fa nascere da sé, come fa invece sul contratto. La scheda può quindi mancare. Classe e tipo d'uso sono vuoti per una utility che non li ha, come il commercio.

---

### In bozza segue il contatore

Se in bozza cambia la fornitura dell'offerta, la scheda **si rifà da capo** dai dati del contatore nuovo: quella di prima descriveva l'altro. In bozza si corregge anche a mano.

Dopo l'emissione è ferma (`E_DOC_DATI_COLLEGATI_NON_BOZZA`): per cambiarla si fa una revisione, che se la porta dietro com'è.

La fornitura della scheda è sempre quella dell'offerta (`E_DOC_FORNITURA_FUORI_TESTATA`).

---

### ⭐ Tipo d'uso e classe si controllano al contratto

Sul contratto tipo d'uso e classe devono esserci entrambi e andare d'accordo. Qui **non** si controlla: durante la trattativa i dati possono essere ancora incompleti, e un rifiuto fermerebbe la proposta. Il conto arriva al passaggio: se la scheda è incoerente, è il
contratto a non nascere.

---

### Nel contratto vince su quella dell'anagrafica

Il contratto appena nato riceve la sua scheda dall'anagrafica, e quella dell'offerta la sovrascrive: sono i dati negoziati col cliente.

---

### Codici errore

* `E_DOC_DATI_COLLEGATI_NON_BOZZA` — la scheda si tocca fuori bozza.
* `E_DOC_FORNITURA_FUORI_TESTATA` — la scheda è di un'altra fornitura.

---

### Test

* `db/pgtap/vendite/test-fornitura-documento-segue-cliente-v1.sql` — il cambio di contatore.
* `db/pgtap/vendite/offerte_commerciali/test_offerte_commerciali_utilities_struttura.sql` — la struttura.
* `db/pgtap/vendite/offerte_commerciali/test_fn_push_offerta_a_contratto.sql` — la copia nel contratto.
* `db/pgtap/rls/test-rls-offerte-satelliti.sql` — il perimetro.

---

### Note di migrazione

* 2026-10-12 — la scheda segue il contatore in bozza (brief-db-indirizzi-documento-seguono-il-cliente).

---

{% include-markdown "signature-core.md" %}
