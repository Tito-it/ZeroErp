## 📘 Documentazione Concettuale – Tabella `vendite.fatture_riepiloghi_iva`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la testata, i cui totali vengono da qui
> * [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe) — le righe che si aggregano
> * [config.iva](/dbzero/config/tabelle/iva) — il codice IVA
> * [config.iva_natura](/dbzero/config/tabelle/iva_natura) — la natura delle operazioni senza imposta
>
> Approfondimento funzioni:
>
> * [vendite.fn_ricalcola_riepilogo_iva_fattura](/dbzero/vendite/funzioni/fn_ricalcola_riepilogo_iva_fattura) — l'unica funzione del database che li scrive
> * [vendite.fn_ricalcola_totali_fattura](/dbzero/vendite/funzioni/fn_ricalcola_totali_fattura) — ne fa i totali di testata
> * [vendite.fn_fattura_incoerenze](/dbzero/vendite/funzioni/fn_fattura_incoerenze) — controlla che tornino con le righe e con la testata
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — il passo della pipeline che li calcola

---

### 🎯 Scopo Principale

Lo **specchietto IVA** di una fattura: una riga per ogni combinazione fiscale delle sue righe, con imponibile, aliquota e imposta.

⭐ **È qui che si calcola l'imposta.** L'IVA si liquida per aliquota, non per riga: la riga di fattura non ha un'imposta sua, e i
totali di testata, le stampe e i controlli di coerenza leggono l'imposta da questa tabella.

---

### La combinazione fiscale

Le righe si raggruppano per codice IVA, natura, esigibilità e scissione dei pagamenti (split payment). Su ogni fattura una
combinazione compare una volta sola: lo tiene un indice univoco, che tratta un campo vuoto come un valore.

* **Con un'aliquota maggiore di zero** la natura è vuota.
* **Con aliquota zero** la natura dice quale zero è.
* **Esigibilità e scissione** sono nella chiave perché separano l'imposta differita e quella versata dal cliente.

La tabella non impone queste regole con un vincolo: i valori arrivano dalle righe, dove li deriva il trigger di normalizzazione.

⚠️ **L'aliquota non è nella chiave.** Dentro una combinazione è una sola per costruzione, perché dipende dal codice IVA e dallo
stato dell'emittente, che sulla fattura sono costanti.

---

### Come si calcolano imponibile, imposta e arrotondamento

```text
somma delle righe = Σ imponibile delle righe della combinazione
imponibile        = somma delle righe, a 2 decimali
imposta           = imponibile × aliquota ÷ 100, a 2 decimali
arrotondamento    = somma delle righe − imponibile
```

⛔ **L'imposta non è una somma di imposte di riga**: si calcola una volta sola, sull'imponibile della combinazione già a due
decimali.

`arrotondamento` è ciò che l'imponibile ha perso andando ai centesimi. Le righe di fattura sono già ai centesimi, quindi vale
zero: non è un difetto. ⚠️ Non c'entra con l'arrotondamento della testata, che riguarda il solo totale a pagare.

Le somme dei riepiloghi danno `imponibile_tot` e `imposta_tot` della testata, e insieme il totale del documento.

---

### ⭐ L'aliquota congelata accanto all'imposta

`aliquota_iva` è la percentuale con cui quell'imposta è stata calcolata, compresa l'eccezione per lo stato dell'emittente
(`config.iva_stati`).

⛔ **Chi ristampa un documento la legge da qui, non dal catalogo.** Il catalogo dice la percentuale di **oggi**: su una fattura di
anni prima stamperebbe un numero che non torna con l'imposta scritta accanto.

⚠️ Vuota vuol dire due cose: la combinazione è delle righe **senza codice IVA**, oppure il riepilogo è più vecchio della colonna.

---

### Si rigenerano interi, finché il documento è vivo

Il ricalcolo cancella i riepiloghi della fattura e li riscrive dalle righe: rieseguirlo dà lo stesso risultato. Si rifà ogni volta
che cambiano righe o trattamenti IVA, e prima della numerazione.

* **Una riga senza codice IVA** in bozza è legittima: entra in un riepilogo con l'aliquota vuota e l'imposta a zero. La fattura
  però non si emette (`E_FATTURA_RIGA_IVA_MANCANTE`).
* **Riepilogo e righe possono divergere** se una riga cambia dopo il ricalcolo. Lo scopre
  `vendite.fn_fattura_incoerenze`, codice IVA per codice IVA, prima che la fattura prenda il numero.

---

### ⚠️ Che cosa oggi non copre

* **Il congelamento non è sulla tabella.** Righe, rate e indirizzi di una fattura congelata li ferma un trigger; i riepiloghi no. La
  soglia è dentro `vendite.fn_ricalcola_riepilogo_iva_fattura`, quindi vale per chi passa da lì. L'applicazione ha comunque il
  diritto di scrivere la tabella direttamente, e una scrittura diretta su una fattura congelata non si ferma.

---

### Test

* `db/pgtap/vendite/test-ricalcola-riepiloghi-iva.sql` — l'imposta dall'imponibile, l'eccezione di stato, la riesecuzione.
* `db/pgtap/vendite/test-fatture-righe-esigibilita-split.sql` — una combinazione sola, coi valori delle righe.
* `db/pgtap/vendite/test-numerazione-guard-coerenza-v1.sql` — riepilogo contro testata e contro righe, prima del numero.
* `db/pgtap/rls/test-rls-fatture-satelliti-functional.sql` — il perimetro di chi legge.

---

### Note di migrazione

* 2026-07-28 — si ritira l'imposta di riga, che nessuno scriveva: l'imposta esiste solo qui.
* 2026-08-29 — arriva `aliquota_iva`; i riepiloghi dei documenti già congelati non si sono toccati.

---

{% include-markdown "signature-core.md" %}
