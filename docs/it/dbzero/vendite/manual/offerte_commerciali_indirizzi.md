## 📘 Documentazione Concettuale – Tabella `vendite.offerte_commerciali_indirizzi`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.offerte_commerciali](/dbzero/vendite/tabelle/offerte_commerciali) — l'offerta
> * [config.tipi_indirizzi_allowed](/dbzero/config/tabelle/tipi_indirizzi_allowed) — quali tipi ammette ogni documento
> * [anagrafiche.indirizzi](/dbzero/anagrafiche/tabelle/indirizzi) — l'indirizzo d'anagrafica da cui viene la copia
> * [vendite.contratti_indirizzi](/dbzero/vendite/tabelle/contratti_indirizzi) — gli indirizzi del contratto che ne nasce
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_tipi_indirizzi_only_allowed](/dbzero/vendite/funzioni/trgfn_tipi_indirizzi_only_allowed) — i tipi ammessi
> * [vendite.trgfn_doc_indirizzi_guard_cliente](/dbzero/vendite/funzioni/trgfn_doc_indirizzi_guard_cliente) — l'indirizzo è del cliente dell'offerta
> * [vendite.trgfn_doc_indirizzi_seguono_cliente](/dbzero/vendite/funzioni/trgfn_doc_indirizzi_seguono_cliente) — gli indirizzi quando il cliente cambia
> * [script.fn_snapshot_indirizzo](/dbzero/script/funzioni/fn_snapshot_indirizzo) — la forma della copia
>
> Guide:
>
> * [Gestione offerte commerciali](/guide/gestione-offerte-commerciali) — l'offerta e il suo ciclo

---

### 🎯 Scopo Principale

Gli indirizzi di un'offerta commerciale, copiati com'erano quando si sono scelti: al più uno per tipo.

Sono una **copia**, non un rimando: se l'anagrafica cambia, l'offerta tiene i suoi.

---

### Quali tipi

Fatturazione (`FATT`), consegna (`CON`), fornitura (`FORNITURA`) e residenza (`RES`). Nessuno è obbligatorio. Li dice la configurazione, per l'ambito `OFFERTA_COMMERCIALE`, e non il codice. Il posto predefinito è la consegna, con la fatturazione
come ripiego.

---

### ⭐ L'indirizzo è del cliente dell'offerta

Un indirizzo preso dall'anagrafica dev'essere del cliente dell'offerta e della sua fornitura (`E_INDIRIZZO_DOC_NON_DEL_CLIENTE`). Uno scritto a mano non ha origine, e passa.

Quando in bozza cambia il cliente, gli indirizzi d'anagrafica che non sono del nuovo **si tolgono da soli**, e il posto predefinito rimasto vuoto si riempie col suo. Quelli scritti a mano restano. L'emissione ricontrolla.

---

### Si scrive solo in bozza

Dopo l'emissione gli indirizzi sono fermi (`E_DOC_DATI_COLLEGATI_NON_BOZZA`). Cancellando la bozza se ne vanno con lei.

Se un indirizzo d'anagrafica viene cancellato, la copia resta e perde solo il riferimento all'origine.

---

### Dove vanno

* **Nella revisione**, tutti, con la loro origine: è la stessa offerta.
* **Nel contratto**, quelli dei tipi che il contratto ammette: la residenza non passa.
* **Nell'ordine**, nessuno: l'ordine prende l'indirizzo predefinito dall'anagrafica del cliente.

---

### Codici errore

* `E_TIPO_INDIRIZZO` — il tipo non è ammesso sull'offerta.
* `E_INDIRIZZO_DOC_NON_DEL_CLIENTE` — l'indirizzo d'anagrafica è di un altro cliente, o di un'altra fornitura.
* `E_DOC_DATI_COLLEGATI_NON_BOZZA` — l'offerta non è più in bozza.

---

### Test

* `db/pgtap/vendite/test-indirizzi-documento-seguono-cliente-v1.sql` — il cliente che cambia, l'indirizzo di un altro, la copia nella revisione.
* `db/pgtap/vendite/test-indirizzi-documenti-simmetria-v1.sql` — la stessa struttura su tutti i documenti.
* `db/pgtap/rls/test-rls-offerte-satelliti.sql` — il perimetro.

---

### Note di migrazione

* 2026-07-11 — nasce, perché ogni documento di vendita abbia i suoi indirizzi.
* 2026-10-11 — gli indirizzi seguono il cliente, e passano nella revisione (brief-db-indirizzi-documento-seguono-il-cliente).
* 2026-10-20 — l'ambito si chiama `OFFERTA_COMMERCIALE`; prima `OFFERTE` (brief-db-grammatica-unica-documenti).

---

{% include-markdown "signature-core.md" %}
