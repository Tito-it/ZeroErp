## 📘 Documentazione Concettuale – Tabella `vendite.ddt_indirizzi`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt](/dbzero/vendite/tabelle/ddt) — la bolla
> * [config.tipi_indirizzi](/dbzero/config/tabelle/tipi_indirizzi) — i tipi di indirizzo
> * [config.tipi_indirizzi_allowed](/dbzero/config/tabelle/tipi_indirizzi_allowed) — quali tipi ammette ogni documento, e quali pretende
> * [anagrafiche.indirizzi](/dbzero/anagrafiche/tabelle/indirizzi) — l'indirizzo d'anagrafica da cui viene la copia
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_tipi_indirizzi_only_allowed](/dbzero/vendite/funzioni/trgfn_tipi_indirizzi_only_allowed) — i tipi ammessi
> * [vendite.trgfn_doc_indirizzi_guard_cliente](/dbzero/vendite/funzioni/trgfn_doc_indirizzi_guard_cliente) — l'indirizzo è del cliente della bolla
> * [vendite.trgfn_doc_indirizzi_seguono_cliente](/dbzero/vendite/funzioni/trgfn_doc_indirizzi_seguono_cliente) — gli indirizzi quando il cliente cambia
> * [vendite.trgfn_ddt_guard_indirizzi_obbligatori](/dbzero/vendite/funzioni/trgfn_ddt_guard_indirizzi_obbligatori) — l'indirizzo che serve per emettere
> * [vendite.trgfn_doc_righe_lock_fuori_bozza](/dbzero/vendite/funzioni/trgfn_doc_righe_lock_fuori_bozza) — si scrive solo in bozza
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — l'indirizzo di consegna

---

### 🎯 Scopo Principale

Gli indirizzi di una bolla, copiati com'erano quando si sono scelti: al più uno per tipo.

Sono una **copia**, non un rimando: il luogo stampato sulla bolla resta quello usato per la spedizione, qualunque cosa cambi dopo in anagrafica.

---

### Sulla bolla serve solo la consegna

Il tipo ammesso è uno, `CON`: dove va la merce. È anche **obbligatorio all'emissione** (`E_INDIRIZZO_DOC_OBBLIGATORIO`), mentre una bozza può ancora non
averlo.

Il mittente, il vettore e i dati del trasporto stanno sulla testata, non qui.

Quali tipi valgono e quali servono lo dice la configurazione (`config.tipi_indirizzi_allowed`, per l'ambito `DDT_VENDITA`), non il codice. La stessa
configurazione serve a tutti i documenti.

---

### Che cosa porta una riga

* **La copia** (`snapshot`): intestazione, via, CAP, città, provincia, stato, e i recapiti che servono alla consegna.
* **Da dove viene**: l'indirizzo d'anagrafica e il soggetto nel suo ruolo. Vuoti se l'indirizzo è scritto a mano per questa bolla sola.

Un indirizzo d'anagrafica citato da una bolla non si cancella: la chiave esterna lo ferma.

---

### ⭐ L'indirizzo è del cliente della bolla

Un indirizzo preso dall'anagrafica deve essere del cliente della bolla, e della sua fornitura (`E_INDIRIZZO_DOC_NON_DEL_CLIENTE`). Un indirizzo scritto a mano
non ha un padrone, e passa.

Quando in bozza cambia il cliente o il destinatario, gli indirizzi d'anagrafica che non sono del nuovo cliente **si tolgono da soli**, e il posto rimasto
vuoto si riempie col suo indirizzo predefinito, se c'è. Quelli scritti a mano restano.

L'emissione ricontrolla: un indirizzo può essere passato a un'altra fornitura nel frattempo.

---

### Si scrive solo in bozza

Dopo l'emissione gli indirizzi non si aggiungono, non si cambiano e non si tolgono (`E_DOC_DATI_COLLEGATI_NON_BOZZA`): sono stampati sulla bolla. Cancellando una
bozza vuota se ne vanno con lei.

---

### Come nascono sulle bolle generate

La bolla da un ordine copia gli indirizzi dell'ordine, e la bolla di riconsegna quelli della bolla d'origine. In tutti e due i casi passano solo i tipi che la bolla
ammette oggi, con la loro provenienza.

---

### Codici errore

* `E_TIPO_INDIRIZZO` — il tipo non è ammesso sulla bolla.
* `E_INDIRIZZO_DOC_NON_DEL_CLIENTE` — l'indirizzo d'anagrafica è di un altro cliente, o di un'altra fornitura.
* `E_DOC_DATI_COLLEGATI_NON_BOZZA` — la bolla non è più in bozza.
* `E_INDIRIZZO_DOC_OBBLIGATORIO` — all'emissione manca la consegna: lo solleva la testata.

---

### Test

* `db/pgtap/vendite/test-indirizzi-documento-seguono-cliente-v1.sql` — il cliente che cambia, l'indirizzo di un altro, quello scritto a mano.
* `db/pgtap/rls/test-rls-ddt-satelliti.sql` — il perimetro.

---

### Note di migrazione

* 2026-07-11 — la bolla porta solo la consegna, obbligatoria all'emissione; il vecchio tipo `SPED` si ritira dai documenti.
* 2026-10-11 — gli indirizzi seguono il cliente (brief-db-indirizzi-documento-seguono-il-cliente).
* 2026-10-20 — l'ambito si chiama `DDT_VENDITA`; prima `DDT` (brief-db-grammatica-unica-documenti).

---

{% include-markdown "signature-core.md" %}
