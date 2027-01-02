## 📘 Documentazione Concettuale – Funzione `vendite.fn_create_fatturazione_lotto`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — il lotto che nasce
> * [config.utilities](/dbzero/config/tabelle/utilities) · [config.tipi_doc_fiscale](/dbzero/config/tabelle/tipi_doc_fiscale) — utility e tipo di documento
> * [vendite.tipi_doc_fiscale_registri](/dbzero/vendite/tabelle/tipi_doc_fiscale_registri) — il registro di quel tipo di documento
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — da cui l'utility, se è indicato
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — l'azienda del lotto
>
> Approfondimento funzioni:
>
> * [vendite.fn_get_or_create_lotto](/dbzero/vendite/funzioni/fn_get_or_create_lotto) — la porta da cui passa il giro
> * [vendite.fn_resolve_lotto_utility_emittente](/dbzero/vendite/funzioni/fn_resolve_lotto_utility_emittente) — utility ed emittente, decisi prima di arrivare qui
> * [script.trgfn_doc_stato_iniziale](/dbzero/script/funzioni/trgfn_doc_stato_iniziale) — lo stato con cui il lotto nasce
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — la pipeline a lotti

---

### 🎯 Scopo Principale

Crea un lotto di fatturazione con parametri coerenti: mese di competenza, utility, tipo di documento, emittente e, se c'è, billing
account. Restituisce l'id del lotto.

---

### Che cosa deve tornare

* **Il mese** è obbligatorio, e si porta al primo giorno.
* **L'utility** è obbligatoria. Col billing account è la sua; se il chiamante ne indica un'altra, la creazione è rifiutata.
* **Il tipo di documento** dev'essere attivo e avere il suo registro in `vendite.tipi_doc_fiscale_registri`: un lotto che non
  saprebbe dove numerare non nasce.
* **L'emittente** dev'essere attivo.

Il marchio del giro (`lock_batch_id`) si genera, se il chiamante non lo dà.

---

### Chi è l'emittente, se il chiamante non lo dice

Si prova in quest'ordine: l'emittente indicato; quello del billing account; **l'unico emittente attivo**, se ce n'è uno solo. Altrimenti
il lotto non nasce.

⚠️ È una regola diversa da quella del giro. `vendite.fn_get_or_create_lotto` arriva qui con l'emittente già deciso, e per un lotto
senza billing account il suo ripiego è l'emittente **predefinito**. La regola di questa funzione vale solo per chi la chiama
direttamente (LO-24).

---

### Lo stato non lo sceglie

Il lotto nasce nello stato iniziale del vocabolario, che mette il trigger della nascita. Che quello stato si applichi a un lotto lo
garantisce un vincolo del vocabolario, non questa funzione.

Nasce `MASSIVO`: il tipo giornaliero lo scrive subito dopo chi la chiama.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — manca il mese, il tipo di documento o l'utility, o un id non è positivo.
* `E_VALORE_MANCANTE` — dal billing account indicato non si ricava un'utility.
* `E_CLIENTE_UTILITY_MISMATCH_BA` — l'utility indicata non è quella del billing account.
* `E_EMITTENTE_DEFAULT_MISSING` — l'emittente non si determina.
* `E_CODICE` — l'emittente o il tipo di documento non è attivo.
* `E_CONFIG_MANCANTE` — il tipo di documento non ha un registro.

---

### Test

* `db/pgtap/vendite/test-fn-get-or-create-lotto-emittente.sql` — la creazione con un emittente esplicito.
* `db/pgtap/script/test-trgfn-doc-stato-iniziale-v1.sql` — lo stato alla nascita.

---

### Note di migrazione

* 2026-11-12 — lo stato iniziale passa dalla funzione al trigger della nascita.

---

{% include-markdown "signature-core.md" %}
