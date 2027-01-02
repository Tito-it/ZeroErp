## 📘 Documentazione Concettuale – Tabella `vendite.ordini_indirizzi`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ordini](/dbzero/vendite/tabelle/ordini) — l'ordine
> * [config.tipi_indirizzi](/dbzero/config/tabelle/tipi_indirizzi) — i tipi di indirizzo
> * [config.tipi_indirizzi_allowed](/dbzero/config/tabelle/tipi_indirizzi_allowed) — quali tipi ammette ogni documento
> * [anagrafiche.indirizzi](/dbzero/anagrafiche/tabelle/indirizzi) — l'indirizzo d'anagrafica da cui viene la copia
> * [vendite.ddt_indirizzi](/dbzero/vendite/tabelle/ddt_indirizzi) — la gemella della bolla
> * [vendite.fatture_indirizzi](/dbzero/vendite/tabelle/fatture_indirizzi) — la gemella della fattura
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_tipi_indirizzi_only_allowed](/dbzero/vendite/funzioni/trgfn_tipi_indirizzi_only_allowed) — i tipi ammessi
> * [vendite.trgfn_doc_indirizzi_guard_cliente](/dbzero/vendite/funzioni/trgfn_doc_indirizzi_guard_cliente) — l'indirizzo è del cliente dell'ordine
> * [vendite.trgfn_doc_righe_lock_fuori_bozza](/dbzero/vendite/funzioni/trgfn_doc_righe_lock_fuori_bozza) — si scrive solo in bozza
>
> Guide:
>
> * [Gestione ordini](/guide/gestione-ordini) — l'ordine e i suoi dati

---

### 🎯 Scopo Principale

Gli indirizzi di un ordine, copiati com'erano quando si sono scelti: al più uno per tipo.

Sono una **copia**, non un rimando: la conferma d'ordine stampata resta uguale qualunque cosa cambi dopo in anagrafica.

---

### Consegna e fatturazione

L'ordine ammette due tipi: la **consegna** (`CON`), che è quello proposto per primo, e la **fatturazione** (`FATT`). Nessuno dei due è obbligatorio: un ordine si conferma anche senza.

Quali tipi valgono lo dice la configurazione (`config.tipi_indirizzi_allowed`, per l'ambito `ORDINE_VENDITA`), non il codice. La stessa configurazione serve a tutti i documenti.

---

### Che cosa porta una riga

* **La copia** (`snapshot`): intestazione, via, CAP, città, provincia, stato, e i recapiti che servono, come e-mail, telefono e note di consegna. Per un indirizzo estero anche le righe in più e la regione o contea.
* **Da dove viene**: l'indirizzo d'anagrafica e il soggetto nel suo ruolo. Vuoti se l'indirizzo è scritto a mano per questo ordine solo.

Un indirizzo d'anagrafica citato da un ordine non si cancella: la chiave esterna lo ferma.

---

### ⭐ L'indirizzo è del cliente dell'ordine

Un indirizzo preso dall'anagrafica deve essere del cliente dell'ordine, e della sua fornitura se è legato a una (`E_INDIRIZZO_DOC_NON_DEL_CLIENTE`). Un indirizzo scritto a mano non ha un padrone, e passa.

Il controllo guarda la provenienza, non la copia: correggere un dato della copia non la rimette in discussione. E non serve un seguito al cambio di cliente, come sulla bolla: il cliente di un ordine non cambia.

---

### Si scrive solo in bozza

Fuori bozza gli indirizzi non si aggiungono, non si cambiano e non si tolgono (`E_DOC_DATI_COLLEGATI_NON_BOZZA`). Cancellando una bozza vuota se ne vanno con lei.

---

### Da dove arrivano, e dove vanno

* L'ordine nato da un preventivo copia i suoi indirizzi, solo dei tipi che l'ordine ammette. Quello nato da un'offerta prende l'indirizzo predefinito del cliente. Quello del negozio porta la consegna scelta dal cliente.
* La bolla generata dall'ordine copia a sua volta i tipi che **lei** ammette, cioè la consegna.

---

### Codici errore

* `E_TIPO_INDIRIZZO` — il tipo non è ammesso sull'ordine.
* `E_INDIRIZZO_DOC_NON_DEL_CLIENTE` — l'indirizzo d'anagrafica è di un altro cliente, o di un'altra fornitura.
* `E_DOC_DATI_COLLEGATI_NON_BOZZA` — l'ordine non è più in bozza.

---

### Test

* `db/pgtap/vendite/test-indirizzi-documento-seguono-cliente-v1.sql` — l'indirizzo di un altro cliente, quello scritto a mano.
* `db/pgtap/vendite/test-indirizzi-documenti-simmetria-v1.sql` — la stessa forma su tutti i documenti.
* `db/pgtap/rls/test-rls-ordini-satelliti.sql` — il perimetro.

---

{% include-markdown "signature-core.md" %}
