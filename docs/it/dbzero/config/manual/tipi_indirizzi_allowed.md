## 📘 Documentazione Concettuale – Tabella `config.tipi_indirizzi_allowed`

> **Ultimo aggiornamento**: 25 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.tipi_indirizzi](/dbzero/config/tabelle/tipi_indirizzi) — i tipi d'indirizzo
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — i documenti: `ambito` è il loro codice interno
> * [config.tipi_ruolo_tipi_indirizzo](/dbzero/config/tabelle/tipi_ruolo_tipi_indirizzo) e [config.tipi_soggetto_dettaglio_tipi_indirizzo](/dbzero/config/tabelle/tipi_soggetto_dettaglio_tipi_indirizzo) — le regole dell'**anagrafica**, da non confondere con queste
>
> Approfondimento funzioni:
>
> * [script.fn_resolve_indirizzo_slot](/dbzero/script/funzioni/fn_resolve_indirizzo_slot) — riempie uno slot dal suo tipo, poi dal ripiego
> * [script.fn_indirizzi_obbligatori_mancanti](/dbzero/script/funzioni/fn_indirizzi_obbligatori_mancanti) — quali slot obbligatori mancano
> * [vendite.fn_doc_indirizzo_default](/dbzero/vendite/funzioni/fn_doc_indirizzo_default) — riempie lo slot di default
> * [vendite.fn_snapshot_indirizzi_fattura](/dbzero/vendite/funzioni/fn_snapshot_indirizzi_fattura) — riempie gli slot della fattura
>
> Guide:
>
> * [Gestione degli indirizzi](/guide/gestione-degli-indirizzi) — gli indirizzi congelati sui documenti

---

### 🎯 Scopo Principale

Dice quali **slot di indirizzo** ha ogni documento: quali tipi può portare, quali deve portare, quale si riempie da solo
e da dove si prende se il cliente non ha proprio quello.

Le matrici dell'anagrafica dicono quali indirizzi può avere un **soggetto** o un suo ruolo; questa dice quali ne porta un
**documento**. Un cliente può avere molti indirizzi e un documento accettarne due.

---

### Una riga per documento e tipo

| Colonna | Che cosa dice |
| --- | --- |
| `ambito` | il documento, col codice interno della sua sorgente: `FATTURA`, `ORDINE_VENDITA`, `DDT_VENDITA`, `PREVENTIVO`, `OFFERTA_COMMERCIALE`, `CONTRATTO`, `DDT_ACQUISTO` |
| `tipo_indirizzo_id` | il tipo dello slot |
| `obbligatorio` | il documento non si emette senza |
| `attivo` | lo slot è ammesso |
| `slot_default` | lo slot che il database riempie da sé dal cliente; al più uno per documento |
| `ripiego_tipo_indirizzo_id` | il tipo d'anagrafica da cui riempire lo slot se il cliente non ha il suo |

Un documento nuovo con indirizzi è un gruppo di righe, non codice.

---

### Lo slot di default e il ripiego sono due cose

**Lo slot di default** è la consegna, su preventivo, offerta, ordine, DDT di vendita e contratto. La fattura non ne ha
uno perché li riempie tutti; il DDT d'acquisto perché la sua consegna è il nostro magazzino.

**Il ripiego** si può dichiarare su qualunque slot:

* la consegna dei documenti di vendita ripiega sulla fatturazione;
* la fatturazione della fattura ripiega sul domicilio fiscale, come fa l'anagrafica del cliente.

È un tipo d'anagrafica, non uno slot: non deve essere ammesso sul documento, e l'indirizzo trovato si scrive nello slot
chiesto. Uno solo per slot, senza concatenarsi, e diverso dal tipo dello slot.

---

### Vincoli

* Una riga per documento e tipo (chiave primaria).
* Un solo slot di default per documento (`uq_tipi_indirizzi_allowed_slot_default`), anche se la riga è spenta: lo si
  sposta togliendo il flag.
* Il ripiego è diverso dal tipo dello slot (`chk_tipi_indirizzi_allowed_ripiego_diverso`).
* Un tipo non ammesso su un documento lo rifiuta il trigger `vendite.trgfn_tipi_indirizzi_only_allowed`.

---

### Test

* `db/pgtap/vendite/test-indirizzi-documento-seguono-cliente-v1.sql` — gli slot di default e i ripieghi seminati.
* `db/pgtap/vendite/test-snapshot-indirizzi-fattura-v1.sql` — gli slot della fattura.

---

{% include-markdown "signature-core.md" %}
