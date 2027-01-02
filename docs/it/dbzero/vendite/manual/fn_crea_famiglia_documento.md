## 📘 Documentazione Concettuale – Funzione `vendite.fn_crea_famiglia_documento`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.famiglie_documento](/dbzero/vendite/tabelle/famiglie_documento) — il catalogo in cui nasce la famiglia
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — i registri che nascono con lei
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — la sorgente di cui la famiglia è il lato numerato
>
> Approfondimento funzioni:
>
> * [vendite.fn_provision_registri_famiglia](/dbzero/vendite/funzioni/fn_provision_registri_famiglia) — la seconda scrittura: un registro per ogni azienda
> * [vendite.trgfn_famiglie_documento_guard_riferimenti](/dbzero/vendite/funzioni/trgfn_famiglie_documento_guard_riferimenti) — controlla i nomi dichiarati mentre la riga nasce
>
> Guide:
>
> * [Numerazione documenti e codici](/guide/numerazione-documenti-e-codici) — registri, serie e la chiave del contatore

---

### 🎯 Scopo Principale

Crea una famiglia di documento e le dà i suoi registri di numerazione, come una cosa sola. Restituisce la famiglia creata e quanti
registri sono nati.

È la porta del verbo «crea» nell'amministrazione delle famiglie. ⛔ Una famiglia non si crea con un inserimento diretto nella tabella.

---

### ⭐ Due scritture che stanno insieme

La riga di catalogo e i registri sono due scritture. Fatte in sequenza da fuori, se la seconda fallisce resta una famiglia
senza registri: una riga che promette un documento che non si numererà mai, e nessun vincolo dice che è monca.

Dentro una sola funzione l'effetto è tutto o niente: con un riferimento sbagliato la creazione si rifiuta **e non lascia dietro
la famiglia**.

---

### La famiglia è quella di una sorgente

Il codice interno è quello di una riga di `config.sorgenti`, e da lì viene la tabella in cui vivono i documenti: chi crea la
famiglia non la indica. Dichiara invece come si chiamano, in quella tabella, la colonna del numero e, se ci sono, quelle del
billing account e della serie.

---

### I campi obbligatori si guardano sul valore

Sono tre: il codice interno, la descrizione e la colonna del numero. Che la colonna della tabella non ammetta il vuoto non basta: una
stringa vuota passerebbe, e un codice interno vuoto sarebbe un riferimento che non si riesce più a nominare. Si controllano in
quest'ordine e il rifiuto porta nel contesto il **primo** campo mancante, così la maschera accende quello giusto. Il messaggio resta generico: la
frase utile la compone la maschera, che sa come si chiama quel campo a video.

Gli altri campi si possono lasciare vuoti, e il vuoto è una dichiarazione:

* senza colonna del **billing account**, la controparte del documento non è un cliente;
* senza colonna della **serie**, la famiglia una serie non ce l'ha;
* senza **prefisso**, i registri nascono senza prefisso; senza lunghezza, con quella di partenza della funzione.

Una stringa vuota si salva come «nessuno», non come testo vuoto: altrimenti «non c'è» e «si chiama così» sarebbero
indistinguibili.

---

### Zero registri non è sempre un errore

Il conteggio dei registri creati serve a chi chiama, e non si ignora:

* **zero su una famiglia accesa** vuol dire che non c'è nessuna azienda a cui dare un registro, e quel documento non nascerà;
* **zero su una famiglia creata spenta** è normale: si prepara prima e si accende dopo.

---

### Che cosa non fa, ed è voluto

* **Non controlla i riferimenti**: che la tabella e le colonne nominate esistano, e che la serie distingua il numero, lo
  verifica il guard della tabella.
* **Non scrive i campi di tracciamento**: lo fanno i trigger.
* **Non decide se la famiglia ammette le regole fiscali**: è una proprietà del modello, e una famiglia creata da qui nasce senza.

Rifare qui quei controlli sarebbe un secondo elenco che prima o poi diverge dal primo.

---

### ⛔ Non c'è una funzione gemella per modificare o spegnere

Sono scritture singole: si fa un aggiornamento diretto, e rispondono i guard della tabella. Una funzione dove non c'è niente da
tenere insieme è solo un passaggio in più da attraversare per capire che cosa succede.

---

### Con i privilegi di chi chiama

La funzione scrive coi privilegi del chiamante: il catalogo non è diviso per azienda e l'applicazione può già inserirci. La
creazione dei registri usa privilegi propri, e il perché sta nella sua scheda.

---

### Codici errore

* `E_VENDITE_VALIDATION` — manca uno dei tre campi obbligatori; il campo è nel contesto.
* Dai guard della tabella, mentre la riga nasce: `E_FAMIGLIA_DOCUMENTO_RIFERIMENTO_INESISTENTE`,
  `E_FAMIGLIA_DOCUMENTO_TABELLA_GIA_NUMERATA`, `E_FAMIGLIA_DOCUMENTO_SERIE_NON_DISCRIMINA`.

---

### Test

* `db/pgtap/vendite/test-famiglie-documento-crud-v1.sql` — la creazione con i suoi registri, e quella rifiutata che non lascia
  la famiglia.

---

### Note di migrazione

* 2026-10-20 — la tabella dei documenti viene dalla sorgente e non si indica più: i campi obbligatori diventano tre.
* 2026-09-14 — la colonna del billing account diventa facoltativa, per il primo documento la cui controparte non è un cliente:
  l'ordine di acquisto.
* 2026-09-01 — nasce con l'amministrazione delle famiglie.

---

{% include-markdown "signature-core.md" %}
