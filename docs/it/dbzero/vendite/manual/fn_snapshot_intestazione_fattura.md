## 📘 Documentazione Concettuale – Funzione `vendite.fn_snapshot_intestazione_fattura`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — le due colonne che scrive, `emittente_snapshot` e `cliente_snapshot`
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) · [anagrafiche.dati_societari](/dbzero/anagrafiche/tabelle/dati_societari) — da dove legge
>
> Approfondimento funzioni:
>
> * [vendite.fn_snapshot_indirizzi_fattura](/dbzero/vendite/funzioni/fn_snapshot_indirizzi_fattura) — la **sorella**, per gli indirizzi del cliente
> * [vendite.fn_snapshot_fattura_lotto](/dbzero/vendite/funzioni/fn_snapshot_fattura_lotto) — le chiama tutte e due, per un lotto
> * [script.fn_resolve_indirizzo_documento](/dbzero/script/funzioni/fn_resolve_indirizzo_documento) — risolve la sede legale
> * [vendite.trgfn_fatture_guard_uscita_draft](/dbzero/vendite/funzioni/trgfn_fatture_guard_uscita_draft) — pretende ciò che qui si scrive
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — i passi della bozza

---

### 🎯 Scopo Principale

Congela sulla testata della fattura l'**identità fiscale delle due parti**, chi emette e il cliente, com'è quando la fattura nasce.

Serve alla **ristampa conforme**: una fattura emessa si ristampa identica anche dopo che l'anagrafica è cambiata.

---

### Che cosa congela

* **Di chi emette**: denominazione, codici fiscali, regime fiscale, dati societari, forma giuridica e **sede legale**.
* **Del cliente**: denominazione, codici fiscali, billing account e **instradamento SDI**. A chi la fattura è stata trasmessa è un fatto del
  documento, non dell'anagrafica.

Il cliente è quello del billing account di testata, che in una gerarchia è il padre. I suoi indirizzi non stanno qui: sono in
`vendite.fatture_indirizzi`.

---

### ⛔ Gli id sono provenienza, non contenuto

Di ogni cosa citata si congela il **valore**, con l'id accanto solo per dire da dove viene. Una fotografia che portasse il solo id della forma
giuridica non sarebbe una fotografia: se domani cambia la descrizione, la ristampa cambia di nuovo.

---

### ⭐ È una sorella, non un'estensione

Poteva essere un pezzo in più della fotografia degli indirizzi. Non lo è per i **contatori**: quella conta gli indirizzi scritti, e aggiungerci
l'intestazione farebbe mentire il numero. Il giro del lotto conta le intestazioni a parte.

---

### La sede legale usa la stessa catena del cliente

Si cerca sul ruolo e, in mancanza, sul soggetto, con la stessa funzione degli altri indirizzi di un documento. I due livelli servono: la sede di
un'azienda sta di norma sul soggetto.

Se la sede non c'è, la fotografia si scrive lo stesso, senza: a fermare la fattura è il guard di uscita dalla bozza.

---

### ⚠️ La fotografia non contiene chiavi vuote, ed è una promessa

Il guard di uscita dalla bozza ci si appoggia: uno snapshot senza dati arriva come un oggetto vuoto, e il guard controlla quello. Chi facesse
scrivere le chiavi vuote romperebbe un guard che sta altrove.

Anche i testi si ripuliscono: un campo di soli spazi è un campo che manca.

---

### Rieseguire non riscrive

Se non è cambiato niente la funzione non scrive, e lo dice. Se l'anagrafica è cambiata e la fattura è ancora viva, la fotografia si riallinea.
Su una fattura congelata la scrittura la rifiuta il guard di congelamento.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — id della fattura mancante o non positivo.
* `E_FATTURA_NON_TROVATA` — la fattura non c'è, o non si vede.
* `E_FATTURA_SATELLITE_CONGELATO` — dal guard, se la fattura è congelata e la fotografia cambierebbe.

---

### Test

* `db/pgtap/vendite/test-snapshot-intestazione-fattura-v1.sql` — il contenuto, le chiavi mai vuote, la sede dal soggetto, la riesecuzione, il
  congelamento.

---

{% include-markdown "signature-core.md" %}
