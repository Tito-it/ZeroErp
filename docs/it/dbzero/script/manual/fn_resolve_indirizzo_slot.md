## 📘 Documentazione Concettuale – Funzione `script.fn_resolve_indirizzo_slot`

> **Ultimo aggiornamento**: 25 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.tipi_indirizzi_allowed](/dbzero/config/tabelle/tipi_indirizzi_allowed) — gli slot di ogni documento, col ripiego
>
> Approfondimento funzioni:
>
> * [script.fn_resolve_indirizzo_documento](/dbzero/script/funzioni/fn_resolve_indirizzo_documento) — la risoluzione di un tipo solo
> * [vendite.fn_doc_indirizzo_default](/dbzero/vendite/funzioni/fn_doc_indirizzo_default) — lo slot di default dei documenti
> * [vendite.fn_snapshot_indirizzi_fattura](/dbzero/vendite/funzioni/fn_snapshot_indirizzi_fattura) — tutti gli slot della fattura
>
> Guide:
>
> * [Gestione degli indirizzi](/guide/gestione-degli-indirizzi) — gli indirizzi congelati sui documenti

---

### 🎯 Scopo Principale

Risolve uno **slot** di indirizzo di un documento: cerca nell'anagrafica del cliente il tipo dello slot e, se non c'è a
nessun livello, il ripiego dichiarato per quello slot.

---

### Slot e tipo d'anagrafica sono due cose

Lo slot è il posto sul documento (la consegna, la fatturazione). Il ripiego è un tipo **d'anagrafica** da cui riempirlo:
una consegna presa dall'indirizzo di fatturazione resta la consegna del documento. Per questo il tipo di ripiego può non
essere ammesso sul documento.

| Slot | Ripiego |
| --- | --- |
| Consegna di preventivo, offerta, ordine, DDT, contratto | Fatturazione |
| Fatturazione della fattura | Domicilio fiscale |

Il ripiego è uno solo e non si concatena.

---

### Che cosa restituisce

La fotografia dell'indirizzo e la sua origine, nella forma di `script.fn_resolve_indirizzo_documento`. Zero righe se il
cliente non ha né il tipo dello slot né il ripiego: se lo slot sia obbligatorio lo sa chi chiama.

---

### Codici errore

* `E_CONFIG_MANCANTE` — il documento non ammette quello slot, o la sua riga è spenta. Zero righe direbbe «il cliente non
  ha l'indirizzo», che è un'altra cosa.
* Gli errori sul ruolo e sull'istanza sono quelli di `script.fn_trova_indirizzo`.

---

### Test

* `db/pgtap/script/test-catena-indirizzo-unica-v1.sql` — lo slot non ammesso, il tipo che vince sul ripiego.
* `db/pgtap/vendite/test-snapshot-indirizzi-fattura-v1.sql` — il ripiego sulla fattura.
* `db/pgtap/vendite/test-indirizzi-documento-seguono-cliente-v1.sql` — il ripiego sugli altri documenti.

---

{% include-markdown "signature-core.md" %}
