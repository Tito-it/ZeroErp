## 📘 Documentazione Concettuale – Tabella `vendite.fatture_indirizzi`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la testata
> * [config.tipi_indirizzi](/dbzero/config/tabelle/tipi_indirizzi) — i tipi di indirizzo
> * [config.tipi_indirizzi_allowed](/dbzero/config/tabelle/tipi_indirizzi_allowed) — quali tipi ammette la fattura, quali pretende, e il ripiego
>
> Approfondimento funzioni:
>
> * [vendite.fn_snapshot_indirizzi_fattura](/dbzero/vendite/funzioni/fn_snapshot_indirizzi_fattura) — l'unica funzione del database che li scrive
> * [vendite.trgfn_tipi_indirizzi_only_allowed](/dbzero/vendite/funzioni/trgfn_tipi_indirizzi_only_allowed) — rifiuta un tipo non ammesso
> * [vendite.trgfn_doc_indirizzi_guard_cliente](/dbzero/vendite/funzioni/trgfn_doc_indirizzi_guard_cliente) — l'indirizzo d'anagrafica è del cliente della fattura
> * [vendite.trgfn_fattura_satellite_guard_congelamento](/dbzero/vendite/funzioni/trgfn_fattura_satellite_guard_congelamento) — li ferma col documento
>
> Guide:
>
> * [Gestione degli indirizzi](/guide/gestione-degli-indirizzi)
> * [Fatturazione](/guide/fatturazione) — i passi della bozza

---

### 🎯 Scopo Principale

Gli **indirizzi del cliente fotografati sulla fattura**, al massimo uno per tipo: la fattura si ristampa uguale anche quando l'anagrafica è
cambiata.

Stampe e invii leggono la fotografia, mai l'anagrafica di oggi.

---

### Quando si scrivono, e da dove vengono

Li scrive un passo della **bozza**, non l'emissione. Gli indirizzi si risolvono dall'anagrafica del cliente del billing account di testata,
che in una gerarchia è il padre, e mai dai documenti d'origine: una fattura ne aggrega molti.

Rieseguire il passo riallinea la fotografia all'anagrafica finché la fattura è viva. Se non cambia niente, non scrive niente.

---

### Quali tipi, e quali obbligatori

Lo dice la configurazione (`config.tipi_indirizzi_allowed`, ambito `FATTURA`), non il codice: quali tipi la fattura ammette, quali sono
obbligatori, e quale altro indirizzo prende il posto di uno che manca. Un tipo non ammesso è rifiutato.

* **Un tipo facoltativo** che il cliente non ha non lascia una riga né un errore.
* **Un tipo obbligatorio** che manca, ripiego compreso, ferma la fattura: il passo della bozza lo segnala, e la fattura non lascia la bozza.

---

### La provenienza accanto alla fotografia

`origine_indirizzo_id` e `origine_soggetto_ruolo_id` dicono da quale indirizzo e da quale ruolo è stata presa la fotografia. Sono
provenienza: il contenuto che vale è quello copiato.

⛔ Un indirizzo preso dall'anagrafica deve essere **del cliente della fattura**: uno di un altro cliente è rifiutato.

---

### 🔒 Si ferma col documento

Su una fattura congelata gli indirizzi non si inseriscono, non si modificano e non si cancellano.

L'indirizzo di chi emette non sta qui: la sede legale è nell'intestazione congelata sulla testata.

---

### ⚠️ Che cosa oggi non copre

* **Lo spostamento di un indirizzo su un'altra fattura.** In modifica il congelamento guarda la fattura d'arrivo, non quella di
  partenza (FA-5).

---

### Codici errore

* `E_FATTURA_SATELLITE_CONGELATO` — la fattura è congelata.
* `E_INDIRIZZO_DOC_NON_DEL_CLIENTE` — l'indirizzo è di un altro cliente, o di un'altra sua fornitura.
* `E_INDIRIZZO_FATTURA_MANCANTE` — lo solleva la funzione che li scrive, quando manca un tipo obbligatorio.

---

### Test

* `db/pgtap/vendite/test-snapshot-indirizzi-fattura-v1.sql` — la scrittura, per una fattura.
* `db/pgtap/vendite/test-fattura-satelliti-lock-congelamento-v1.sql` — il congelamento.
* `db/pgtap/vendite/test-indirizzi-documento-seguono-cliente-v1.sql` — l'indirizzo del cliente del documento.

---

{% include-markdown "signature-core.md" %}
