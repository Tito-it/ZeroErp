## 📘 Documentazione Concettuale – Funzione `vendite.fn_calcola_data_documento`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — la politica della data, sul registro
>
> Approfondimento viste:
>
> * [vendite.vw_dash_competenza_attivita](/dbzero/vendite/views/vw_dash_competenza_attivita) — la data prevista, prima di fatturare
>
> Approfondimento funzioni:
>
> * [vendite.fn_get_or_create_fattura_header](/dbzero/vendite/funzioni/fn_get_or_create_fattura_header) — la fattura che nasce con questa data
> * [vendite.fn_get_pavimento_emissione](/dbzero/vendite/funzioni/fn_get_pavimento_emissione) — il limite di emissione
> * [vendite.fn_get_pavimento_sequenza](/dbzero/vendite/funzioni/fn_get_pavimento_sequenza) — l'ultima data già numerata
> * [vendite.fn_imposta_data_documento_lotto](/dbzero/vendite/funzioni/fn_imposta_data_documento_lotto) — dove l'operatore dichiara una data
> * [script.fn_data_operativa](/dbzero/script/funzioni/fn_data_operativa) — che giorno è, per l'azienda
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — le fatture immediate e differite

---

### 🎯 Scopo Principale

Dice che data porta una fattura emessa su un registro, già conforme alle due regole che limitano la data.

È la sede unica di quella decisione. La usano chi crea la fattura e la lista che mostra la data prevista: la previsione
non mente, perché è la stessa funzione.

---

### La regola, in ordine

1. C'è una data **dichiarata** dall'operatore: vince quella, e non si tocca.
2. Altrimenti decide la **politica del registro**: il giorno operativo, oppure l'ultimo giorno del mese di competenza.
3. Se la data calcolata è sotto il **limite di emissione**, si riparte da **oggi**.
4. Se è sotto l'**ultima data già numerata** su quella serie, sale a quella.

⭐ **Perché la dichiarata vince.** Un lotto può contenere documenti di registri diversi: la nota di credito va su un
sezionale suo. Se ognuno seguisse la propria politica, un atto unico produrrebbe date diverse.

---

### ⭐ Il documento nasce già conforme

Un lotto di luglio lavorato il 25 agosto non deve nascere con una fattura datata 31 luglio, cioè con una data che non si
può più trasmettere.

* ⛔ **Sotto il limite si riparte da oggi, non dal limite.** Un documento nato esattamente sul limite avrebbe margine
  zero: sarebbe intrasmissibile il giorno dopo. È la ragione per cui questa funzione compone le due regole da sé, e non
  passa da [vendite.fn_get_pavimento_data_documento](/dbzero/vendite/funzioni/fn_get_pavimento_data_documento).
* ⭐ **Sotto l'ultima data numerata si sale a quella.** Lì la data ammessa è proprio quella, e un documento nato sotto
  verrebbe rifiutato appena si prova a numerarlo.
* ⚠️ Con la politica «oggi» il limite non scatta mai, per costruzione: oggi è sempre sopra «oggi meno qualche giorno».
  Lì il limite vive come rifiuto di una data dichiarata.
* ⚠️ Se su quella serie c'è già un documento datato nel futuro, il nuovo nasce con quella data. Ci si arriva solo da una
  situazione già anomala.

---

### ⛔ Una data dichiarata non si sposta

Se un operatore sceglie il 31 luglio e la data non va, quella data si **rifiuta** a valle, e il messaggio lo dice. Non si
corregge in silenzio: l'aggiustamento vale per il valore calcolato, il rifiuto vale per la scelta di una persona.

---

### ⚠️ La data dipende dal giorno in cui si genera

Lo stesso lotto generato oggi e domani può nascere con due date diverse, e un lotto annullato e rigenerato cambia data. È
il prezzo di nascere conforme. È anche ciò che fa comparire un lotto lavorato in ritardo nel mese in cui è stato lavorato.

---

### La serie è obbligatoria da passare

L'ultima data numerata è per registro **e serie**: con la serie sbagliata si leggerebbe un altro contatore, e la risposta
sarebbe «nessun vincolo», la più permissiva proprio dove poi arriva un rifiuto. Il parametro non ha quindi un valore
predefinito: chi chiama deve decidere. Vuoto è legittimo, e vuol dire «la serie del registro».

---

### ⛔ Nessun ramo silenzioso

* **Competenza assente** con la politica di fine mese: si ferma, non ripiega su oggi.
* **Politica non riconosciuta**: si ferma e lo dice. Oggi il vincolo della colonna non lo permette; se un giorno si
  allargasse, la funzione non fingerebbe di aver capito.
* **Registro inesistente**: si legge sempre, anche quando la data è dichiarata e non servirebbe, perché è il punto in cui
  l'errore si fa notare.

Una data plausibile e sbagliata su un documento fiscale non la nota nessuno, e quando la si nota il numero è già stato
consumato.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — registro assente o non positivo, oppure competenza assente con la politica di fine
  mese.
* `E_CONFIG_MANCANTE` — registro inesistente, oppure politica non gestita.
* Dal limite di emissione: `E_CONFIG_MANCANTE`, se il parametro generale manca o non è un numero.

---

### Test

* `db/pgtap/vendite/test-data-documento-v1.sql` — le due politiche, la data dichiarata, la competenza che manca.
* `db/pgtap/vendite/test-limite-emissione-v1.sql` — la differita in ritardo che nasce oggi, quella in termine che nasce a
  fine mese, la dichiarata che non si sposta.
* `db/pgtap/vendite/test-registro-documento-previsto-v1.sql` — la data mostrata in lista è questa.

---

### Note di migrazione

* 2026-08-26 — la data calcolata entra nelle due regole, e la serie fra gli argomenti.

---

{% include-markdown "signature-core.md" %}
