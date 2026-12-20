## 📘 Documentazione Concettuale – Funzione `script.fn_indirizzi_obbligatori_mancanti`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.tipi_indirizzi_allowed](/dbzero/config/tabelle/tipi_indirizzi_allowed) — i tipi d'indirizzo ammessi per documento, e quali sono obbligatori
> * [config.tipi_indirizzi](/dbzero/config/tabelle/tipi_indirizzi) — il vocabolario dei tipi
>
> Approfondimento funzioni:
>
> * [script.fn_check_ddt_emittibile](/dbzero/script/funzioni/fn_check_ddt_emittibile) — la check di emissione della bolla
> * [vendite.fn_snapshot_indirizzi_fattura](/dbzero/vendite/funzioni/fn_snapshot_indirizzi_fattura) — il congelamento degli indirizzi della fattura
> * [vendite.trgfn_fatture_guard_uscita_draft](/dbzero/vendite/funzioni/trgfn_fatture_guard_uscita_draft) — il guard che fa uscire la fattura dalla bozza
>
> Guide:
>
> * [Gestione degli indirizzi](/guide/gestione-degli-indirizzi) — gli indirizzi congelati sui documenti

---

### 🎯 Scopo Principale

Dato un documento e i tipi d'indirizzo che già porta, restituisce i codici interni dei tipi obbligatori per quel
documento che mancano. Non solleva: la decisione di rifiutare spetta a chi la chiama.

---

### Il documento si indica col codice della sua sorgente

L'ambito è il codice interno della sorgente del documento in `config.sorgenti` (per esempio `FATTURA`, `DDT_VENDITA`,
`ORDINE_VENDITA`, `PREVENTIVO`), lo stesso che `config.tipi_indirizzi_allowed` usa per dire quali tipi un documento
ammette. Obbligatori sono i tipi ammessi, attivi e marcati `obbligatorio` per quell'ambito; la funzione toglie quelli già
presenti e restituisce gli altri in ordine di codice. Se non manca niente, la risposta è un elenco vuoto; un elenco di
tipi presenti non indicato vale come vuoto.

Quali tipi sono obbligatori su quale documento è un dato del catalogo, non una regola scritta qui: un documento che
chiede un indirizzo in più è una riga di configurazione.
Gli indirizzi obbligatori di una **natura** di soggetto sono un'altra regola, con le sue funzioni nello schema
`anagrafiche`.

---

### La regola sta qui, l'errore in chi chiama

La funzione è la sede unica della domanda «che cosa manca», e ciascun chiamante decide che cosa farne:

* `script.fn_check_ddt_emittibile` la chiede per la bolla e ne fa un motivo di non emettibilità; il guard d'emissione
  del DDT legge la check;
* `vendite.fn_snapshot_indirizzi_fattura` la chiede dopo aver congelato gli indirizzi della fattura;
* `vendite.trgfn_fatture_guard_uscita_draft` la chiede prima di far uscire la fattura dalla bozza.

---

### Test

* `db/pgtap/vendite/test-indirizzi-documenti-simmetria-v1.sql` — la bolla senza consegna manca di `CON`, con la consegna
  non manca niente.
* `db/pgtap/script/test-fn-check-ddt-emittibile-v1.sql` — la bolla senza indirizzi ha il motivo
  `E_INDIRIZZO_DOC_OBBLIGATORIO`, attraverso la check.

---

### Note di migrazione

* 2026-10-20 — l'ambito è il codice della sorgente del documento; prima era un vocabolario a parte di aree al plurale
  (`DDT`, `ORDINI`, `FATTURE`).

---

{% include-markdown "signature-core.md" %}
