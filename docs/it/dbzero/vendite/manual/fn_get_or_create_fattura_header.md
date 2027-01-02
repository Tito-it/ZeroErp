## 📘 Documentazione Concettuale – Funzione `vendite.fn_get_or_create_fattura_header`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la testata che cerca o crea
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — il lotto, che porta competenza e data dichiarata
> * [vendite.fatturazione_lotti_fatture](/dbzero/vendite/tabelle/fatturazione_lotti_fatture) — il legame fra lotto e fattura
> * [vendite.attivita_fatturabili](/dbzero/vendite/tabelle/attivita_fatturabili) — l'attività da cui si parte
>
> Approfondimento funzioni:
>
> * [vendite.fn_build_fattura_key](/dbzero/vendite/funzioni/fn_build_fattura_key) — la chiave del documento
> * [vendite.fn_calcola_data_documento](/dbzero/vendite/funzioni/fn_calcola_data_documento) — la data proposta dal registro, o quella dichiarata sul lotto
> * [vendite.fn_imposta_data_documento_lotto](/dbzero/vendite/funzioni/fn_imposta_data_documento_lotto) — chi riscrive la data dopo la nascita
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — la pipeline a lotti

---

### 🎯 Scopo Principale

Trova la testata della fattura a cui un'attività fatturabile appartiene dentro un lotto, o la crea in bozza, e ne restituisce
l'id.

Due attività con la stessa chiave di documento, nello stesso lotto, finiscono sulla stessa fattura. La fattura nuova si aggancia
subito al lotto.

---

### ⛔ Chiave, ricerca e scrittura nominano gli stessi undici elementi

La chiave di `vendite.fn_build_fattura_key` ha undici elementi: billing account di fatturazione, tipo di documento, natura, valuta,
emittente, reseller, utility, registro, serie, termine e modalità di pagamento. La ricerca della testata esistente li confronta
tutti, e la creazione li scrive tutti.

* **Una chiave che separa con una ricerca che non separa** annulla le due metà: le attività tornano nella stessa fattura.
* **Una serie calcolata e non scritta** darebbe alla nota di credito un numero valido nella serie delle fatture, perché la
  numerazione ripiega sulla serie del registro. Non solleva nulla, e si scopre guardando un registro IVA.

⚠️ **Gli elementi che possono mancare si confrontano trattando il vuoto come un valore.** Reseller, serie e modalità di pagamento
sono spesso vuoti: con un confronto normale il vuoto non combacia mai, e ogni giro aprirebbe una fattura nuova. La **natura**
invece si confronta in modo stretto, perché non può mancare, e un confronto permissivo nasconderebbe il difetto.

---

### Una chiave incompleta si ferma

Billing account, tipo di documento, natura, valuta, emittente, utility e registro devono esserci: senza, la chiave è rotta
(`E_VALORE_MANCANTE`).

Gli altri quattro possono mancare, e non è una dimenticanza:

* la **modalità di pagamento** non ha un default inventato, perché finirebbe sulla fattura elettronica;
* il **termine** ha già il default della catena; se manca lo dice la generazione delle rate;
* la **serie** vuota vuol dire «vale la serie del registro»;
* il **reseller** c'è solo se il billing account ne ha uno.

---

### La data si chiede, non si decide qui

La data della fattura viene da `vendite.fn_calcola_data_documento`, che riceve il registro e la **serie** della chiave, la
competenza del lotto e la data dichiarata sul lotto. La serie conta: il calcolo guarda il contatore di (registro, serie), e senza
leggerebbe quello di un'altra sequenza.

⭐ **Perché non la data del giorno.** La data del documento è una decisione, non l'orario di un processo: se un lotto resta indietro,
la sua data non deve restare indietro con lui. E «oggi» dipende dal fuso della sessione: lo stesso oggetto, chiamato da due canali,
scriverebbe due date diverse a cavallo della mezzanotte.

**Chi scrive `vendite.fatture.data`**: questa funzione, alla nascita della testata, e
`vendite.fn_imposta_data_documento_lotto`, quando l'operatore la ridichiara. Nessun altro.

---

### La competenza si scrive alla nascita e non si insegue

La testata prende `competenza_mese` dal lotto in cui nasce. Se più tardi entrasse in un altro lotto con un'altra competenza, la
colonna resterebbe quella di nascita: la competenza di un documento è decisa quando il documento nasce, non da chi lo raccoglie
dopo.

Questa funzione è la sola del prodotto che crea righe in `vendite.fatture`: per questo la competenza ha un solo scrittore.

Lo stato iniziale non lo scrive lei: lo mette il trigger della nascita, leggendolo dal vocabolario degli stati.

---

### ⭐ Il lotto si legge dopo la ricerca, non in testa

La funzione gira una volta per **attività**, e quasi sempre trova la testata già creata. Leggere il lotto all'inizio aggiungerebbe
una lettura per ogni attività, per un valore che serve solo alla prima.

⚠️ Un lotto fuori dal perimetro di chi opera si legge come «non c'è», ed esce `E_LOTTO_NON_TROVATO`. È la risposta giusta: non si
crea una testata dentro un lotto che non si può vedere.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — lotto o attività mancanti, o non positivi: uno per parametro.
* `E_VALORE_MANCANTE` — chiave del documento incompleta.
* `E_LOTTO_NON_TROVATO` — il lotto non c'è, o non si vede.
* Quelli di `vendite.fn_build_fattura_key` e del calcolo della data, che passano di qui.

---

### Test

* `db/pgtap/vendite/test-chiave-fattura-tre-specchi-v1.sql` — ogni elemento della chiave è nella ricerca e nella testata creata; la
  seconda chiamata ritrova la fattura della prima.
* `db/pgtap/vendite/test-data-documento-v1.sql` — la data secondo la politica del registro.

---

### Note di migrazione

* 2026-08-18 — la chiave passa a undici elementi, con natura e serie. La serie non era mai stata scritta da qui
  (brief-design-note-credito-resi).
* 2026-08-25 — la data viene dal calcolo della politica del registro; prima era la data del giorno della generazione, nel fuso della
  sessione (brief-db-numerazione-data-documento-e-sequenza).
* 2026-08-26 — la serie entra fra gli argomenti della data, e la testata porta la competenza
  (brief-db-limite-emissione-e-data-verificata).
* 2026-10-24 — lo stato iniziale passa al trigger della nascita.

---

{% include-markdown "signature-core.md" %}
