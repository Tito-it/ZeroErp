## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_fatture_guard_stato`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la tabella su cui è montato
> * [config.stati_doc_fiscale](/dbzero/config/tabelle/stati_doc_fiscale) — quali stati si applicano alla fattura
> * [config.stati_doc_fiscale_transizioni](/dbzero/config/tabelle/stati_doc_fiscale_transizioni) — i passaggi ammessi
>
> Approfondimento funzioni:
>
> * [script.fn_check_fattura_emettibile](/dbzero/script/funzioni/fn_check_fattura_emettibile) — i motivi che fermano l'emissione
> * [vendite.fn_fattura_proietta_stato](/dbzero/vendite/funzioni/fn_fattura_proietta_stato) — il verbo della pipeline che scrive lo stato
> * [vendite.trgfn_fatture_guard_uscita_draft](/dbzero/vendite/funzioni/trgfn_fatture_guard_uscita_draft) — il guard che viene dopo, sulla completezza
> * [vendite.trgfn_fatture_numerata_non_annulabile](/dbzero/vendite/funzioni/trgfn_fatture_numerata_non_annulabile) — una fattura numerata non si annulla

---

### 🎯 Scopo Principale

Giudica ogni **cambio di stato** di una fattura: lo stato d'arrivo deve valere per una fattura, il passaggio deve essere nella matrice, e per
entrare in EMESSA non ci devono essere motivi che fermano l'emissione.

---

### I tre controlli, nell'ordine

1. **Lo stato d'arrivo si applica alla fattura** (`config.stati_doc_fiscale.applica_fattura`). La regola sta sulla destinazione, quindi
   copre ogni strada, anche una futura. Lo stato annullato, per esempio, è del lotto e non della fattura.
2. **Il passaggio è una riga ammessa della matrice**, fra quelle della fattura. Le righe del solo lotto non valgono.
3. **Entrando in EMESSA**, da qualunque stato, la fattura non deve avere motivi di `script.fn_check_fattura_emettibile`.

Un salvataggio che riscrive lo stesso stato non si giudica.

La nascita non è un cambio di stato: il primo stato lo mette un altro trigger, e un vincolo del vocabolario garantisce che si applichi
alla fattura.

---

### ⭐ Il cancello all'emissione

Oggi i motivi sono due, e si solleva il primo:

* **il cliente è da verificare**: nato da un'iscrizione, non riceve documenti fiscali finché un operatore non lo verifica;
* **una riga è senza codice IVA**, con la riga nel messaggio.

⛔ **La bozza resta libera**: il vincolo è all'emissione, non al salvataggio della riga, come su DDT, ordini e preventivi.

⚠️ Lo stato di emissione qui è riconosciuto dal suo codice: il vocabolario fiscale non ha ancora una colonna che dica quale stato è.

---

### I ritorni in bozza

Una fattura emessa, definitiva o inviata torna in bozza: nella matrice sono passaggi **manuali**, del recupero dei numeri. Il guard
controlla che il passaggio esista; il permesso lo chiede il verbo.

---

### Codici errore

* `E_LOTTO_PARAMETRO_NON_COERENTE` — lo stato non si applica alla fattura, o il passaggio non è ammesso.
* `E_FATTURA_SOGGETTO_DA_VERIFICARE`, `E_FATTURA_RIGA_IVA_MANCANTE` — i motivi che fermano l'emissione.

---

### Test

* `db/pgtap/vendite/test-fattura-cancello-iva-v1.sql` — la riga senza codice IVA.
* `db/pgtap/anagrafiche/test-soggetto-da-verificare-v1.sql` — il cliente da verificare.
* `db/pgtap/vendite/test-fattura-lotto-al-modello-v1.sql` — la matrice di lotto e fattura.
* `db/pgtap/vendite/test-fattura-guard-uscita-draft-v1.sql` — l'ordine fra questo guard e quello della completezza.

---

### Note di migrazione

* 2026-10-22 — nasce il cancello all'emissione; prima una riga senza codice IVA fermava il ricalcolo del riepilogo.
* 2026-12-23 — la matrice della fattura ammette i ritorni in bozza del recupero dei numeri.

---

{% include-markdown "signature-core.md" %}
