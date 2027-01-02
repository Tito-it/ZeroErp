## 📘 Documentazione Concettuale – Tabella `vendite.contratti_indirizzi`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti](/dbzero/vendite/tabelle/contratti) — il contratto
> * [config.tipi_indirizzi_allowed](/dbzero/config/tabelle/tipi_indirizzi_allowed) — quali tipi ammette ogni documento
> * [anagrafiche.indirizzi](/dbzero/anagrafiche/tabelle/indirizzi) — l'indirizzo d'anagrafica da cui viene la copia
> * [vendite.offerte_commerciali_indirizzi](/dbzero/vendite/tabelle/offerte_commerciali_indirizzi) — gli indirizzi dell'offerta, da cui questi possono venire
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_tipi_indirizzi_only_allowed](/dbzero/vendite/funzioni/trgfn_tipi_indirizzi_only_allowed) — i tipi ammessi
> * [vendite.trgfn_doc_indirizzi_guard_cliente](/dbzero/vendite/funzioni/trgfn_doc_indirizzi_guard_cliente) — l'indirizzo è del cliente del contratto
> * [vendite.trgfn_doc_indirizzi_seguono_cliente](/dbzero/vendite/funzioni/trgfn_doc_indirizzi_seguono_cliente) — gli indirizzi quando il cliente cambia
> * [vendite.fn_doc_indirizzo_default](/dbzero/vendite/funzioni/fn_doc_indirizzo_default) — l'indirizzo predefinito
> * [script.fn_snapshot_indirizzo](/dbzero/script/funzioni/fn_snapshot_indirizzo) — la forma della copia
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — il contratto e il suo ciclo

---

### 🎯 Scopo Principale

Gli indirizzi di un contratto, copiati com'erano quando si sono scelti: al più uno per tipo.

Sono una **copia**, non un rimando: se l'anagrafica cambia, il contratto tiene i suoi.

---

### Quali tipi

Fatturazione (`FATT`), consegna (`CON`) e fornitura (`FORNITURA`). Nessuno è obbligatorio. Li dice la configurazione, per l'ambito `CONTRATTO`, e non il codice: è la stessa tabella che serve a tutti i documenti.

Alla nascita del contratto il posto della consegna si riempie da solo con l'indirizzo del cliente, se ne ha uno; in mancanza, con quello di fatturazione.

---

### ⭐ L'indirizzo è del cliente del contratto

Ogni riga dice da dove viene: l'indirizzo d'anagrafica e il soggetto nel suo ruolo. Se c'è un'origine, dev'essere del cliente del contratto e della sua fornitura (`E_INDIRIZZO_DOC_NON_DEL_CLIENTE`). Un indirizzo scritto a mano non ha origine, e passa.

Quando in bozza cambia il cliente, gli indirizzi d'anagrafica che non sono del nuovo **si tolgono da soli**, e il posto predefinito rimasto vuoto si riempie col suo. Quelli scritti a mano restano.

L'attivazione ricontrolla: un indirizzo può essere passato a un'altra fornitura nel frattempo.

---

### Si scrive solo in bozza

Fuori bozza un indirizzo non si aggiunge, non si cambia e non si toglie (`E_DOC_DATI_COLLEGATI_NON_BOZZA`). Cancellando la bozza se ne vanno con lei.

Se un indirizzo d'anagrafica viene cancellato, la copia resta e perde solo il riferimento all'origine.

---

### Dall'offerta al contratto

Il contratto generato da un'offerta ne copia gli indirizzi, con la loro origine, per i soli tipi che il contratto ammette: la residenza, che l'offerta può avere, non passa.

---

### Codici errore

* `E_TIPO_INDIRIZZO` — il tipo non è ammesso sul contratto.
* `E_INDIRIZZO_DOC_NON_DEL_CLIENTE` — l'indirizzo d'anagrafica è di un altro cliente, o di un'altra fornitura.
* `E_DOC_DATI_COLLEGATI_NON_BOZZA` — il contratto non è più in bozza.

---

### Test

* `db/pgtap/vendite/test-indirizzi-documento-seguono-cliente-v1.sql` — il cliente che cambia, l'indirizzo di un altro, quello scritto a mano.
* `db/pgtap/vendite/test-indirizzi-documenti-simmetria-v1.sql` — la stessa struttura su tutti i documenti.
* `db/pgtap/rls/test-rls-contratti-satelliti.sql` — il perimetro.

---

### Note di migrazione

* 2026-07-11 — nasce, perché ogni documento di vendita abbia i suoi indirizzi.
* 2026-10-11 — gli indirizzi seguono il cliente (brief-db-indirizzi-documento-seguono-il-cliente).
* 2026-10-20 — l'ambito si chiama `CONTRATTO`; prima `CONTRATTI` (brief-db-grammatica-unica-documenti).

---

{% include-markdown "signature-core.md" %}
