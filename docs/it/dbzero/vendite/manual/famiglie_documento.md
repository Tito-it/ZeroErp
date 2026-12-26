## 📘 Documentazione Concettuale – Tabella `vendite.famiglie_documento`

> **Ultimo aggiornamento**: 26 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — la sorgente di cui la famiglia è il lato numerato: dice in quale tabella vivono i documenti
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — i registri di numerazione, uno per famiglia e per azienda
>
> Approfondimento funzioni:
>
> * [vendite.fn_crea_famiglia_documento](/dbzero/vendite/funzioni/fn_crea_famiglia_documento) — crea la famiglia insieme ai suoi registri
> * [vendite.fn_provision_registri_famiglia](/dbzero/vendite/funzioni/fn_provision_registri_famiglia) — dà alla famiglia un registro su ogni azienda che non ce l'ha
> * [vendite.fn_get_registro_documento](/dbzero/vendite/funzioni/fn_get_registro_documento) — il registro da cui un documento prende il numero
> * [anagrafiche.fn_ba_ha_storia_emittente](/dbzero/anagrafiche/funzioni/fn_ba_ha_storia_emittente) — la storia che chiude il cambio d'azienda del billing account, letta dalle famiglie
> * [anagrafiche.fn_get_storia_emittente_ba](/dbzero/anagrafiche/funzioni/fn_get_storia_emittente_ba) — la stessa storia, famiglia per famiglia, per la frase del rifiuto
> * [script.fn_check_famiglia_documento_disattivabile](/dbzero/script/funzioni/fn_check_famiglia_documento_disattivabile) — se la famiglia si può spegnere, e perché no
> * [script.fn_check_famiglia_documento_struttura_modificabile](/dbzero/script/funzioni/fn_check_famiglia_documento_struttura_modificabile) — se le colonne di struttura si possono cambiare
>
> Guide:
>
> * [Numerazione documenti e codici](/guide/numerazione-documenti-e-codici) — registri, serie e la chiave del contatore

---

### 🎯 Scopo Principale

`vendite.famiglie_documento` è il catalogo dei tipi di documento che prendono il numero da un registro: fattura,
documento di trasporto, ordine, commessa, reso, distinta d'incasso. Per ognuno dice dove il documento porta il
numero, il cliente e la serie, e con che forma nascono i suoi registri.

---

### ⭐ Un elenco da cui si deriva una regola

Il catalogo non decora un elenco di parole: altre regole lo leggono. Un billing account non cambia azienda quando ha
già un documento, di qualunque famiglia e anche in bozza, perché quel documento è dell'azienda che l'ha scritto. Per
rispondere bisogna guardare nelle tabelle di tutte le famiglie, e le due funzioni della storia
(`anagrafiche.fn_ba_ha_storia_emittente`, `anagrafiche.fn_get_storia_emittente_ba`) le scorrono da qui.

Così un tipo di documento nuovo entra nella regola il giorno in cui si registra la sua famiglia: non esiste un
elenco ricopiato che possa restare indietro e smettere, in silenzio, di guardare dove dovrebbe.

La regola è categorica: non c'è una casella «questa famiglia trattiene il cliente, questa no». Se un documento prende
il numero da un registro, quel numero appartiene a un'azienda.

---

### Dove vive il documento

La famiglia è il lato numerato di una sorgente di `config.sorgenti` (lo stesso `codice_interno`): la tabella dei
documenti è quella della sorgente, e non si scrive qui. Accanto, tre colonne dicono come leggere un documento della
famiglia, e non sono ripetute fra loro:

* **`colonna_numero`**, sempre dichiarata: il numero non si chiama allo stesso modo dappertutto (`numero` sulla
  fattura, `codice` sulla commessa e sulla distinta);
* **`colonna_billing_account`**: dove il documento porta il cliente. Vuota vuol dire che la famiglia **non ha** un
  cliente, come la distinta d'incasso: le funzioni della storia la saltano, perché non può trattenere nessun
  billing account;
* **`colonna_serie`**: dove il documento porta la serie. Vuota vuol dire che la famiglia **non ha** una serie, come
  reso, commessa e distinta.

Il **progressivo**, il numero nudo che il contatore consegna, non si dichiara: ogni famiglia accesa lo tiene come
intero, nella colonna `progressivo` oppure in `colonna_numero` quando quella è già un numero (la fattura). È ciò che
dà l'ordine: la stringa non lo dà quando le cifre del registro aumentano. Lo pretende il caso 1 di
`db/pgtap/vendite/test-progressivo-documenti-v1.sql`, che legge le famiglie da qui.

Sono nomi e non interruttori «ha il cliente», «ha la serie»: con un nome il database verifica che la colonna esista
davvero.

---

### ⛔ La serie deve distinguere il documento

La serie entra nella chiave del contatore: cambiare la serie di un registro apre un contatore nuovo, che riparte
dall'inizio. È legittimo solo se la serie distingue anche il documento, cioè se sta nel vincolo di unicità del numero insieme
al numero. Altrimenti il primo numero del contatore nuovo urta uno già emesso, e il documento non si numera più. È la regola generale della
numerazione: tutto ciò che distingue il contatore deve poter distinguere anche il documento.

Per questo una famiglia accesa che dichiara una serie la deve avere nel vincolo di unicità del numero, e un registro
di una famiglia senza serie non ne può avere una: si rifiuta, non si ignora.

---

### Una famiglia accesa nomina cose che esistono, una tabella per famiglia

Una famiglia accesa deve nominare colonne che esistono nella tabella della sua sorgente: quei nomi finiscono in
istruzioni costruite al momento, dentro la regola della storia, e un refuso resterebbe muto fino al primo cambio
d'azienda di un billing account.

Due famiglie accese non abitano la stessa tabella: la famiglia è il tipo di documento, e il tipo di documento è la
tabella in cui vive. Due famiglie sulla stessa tabella conterebbero gli stessi documenti due volte, sotto due nomi,
nella frase che spiega perché il cliente non si sposta. Il controllo sta nel guard, non in un indice: non è a prova
di due creazioni concorrenti.

Una famiglia spenta può nominare una tabella che non c'è più, ed è storia; e libera la sua tabella per un
successore.

---

### Quando una famiglia ha i registri, la sua struttura non cambia

`colonna_numero`, `colonna_billing_account` e `colonna_serie` non descrivono la famiglia: la fanno funzionare. Quando
la famiglia ha anche un solo registro non si cambiano più. Il caso peggiore è togliere la serie a una famiglia che
ce l'aveva: i suoi registri resterebbero con una serie che il documento non sa più distinguere, e nessun vincolo se
ne accorgerebbe.

`codice_interno` non si cambia mai: è la chiave a cui si agganciano sorgente e registri.

---

### Una famiglia si spegne solo quando non è più la regola di nessuno

Spegnere una famiglia non nasconde una voce: toglie un controllo. Le funzioni della storia scorrono le famiglie
accese, e i documenti di una famiglia spenta smettono di trattenere il cliente presso l'azienda che li ha numerati,
senza nessun errore. Una famiglia si spegne quindi solo quando non ha registri accesi né documenti numerati: prima si
spengono i registri, a cui si rimedia, poi conta che non ci siano documenti, a cui non si rimedia.

Una famiglia non si cancella: la sua riga è la traccia di documenti che esistono ancora.

---

### ⭐ Una famiglia nasce con i suoi registri

Creare la riga e darle un registro su ogni azienda sono una cosa sola (`vendite.fn_crea_famiglia_documento`): una
famiglia senza registri promette un documento che non si numererà mai. Il registro nasce con le colonne di forma
della famiglia, che sono **i valori di partenza** di ogni registro e non il suo valore effettivo: `prefisso_default`
(vuoto vuol dire nessun prefisso), `lunghezza_default` (le cifre), `anno_nel_numero_default`. Il registro di
un'azienda può poi averli diversi: è a questo che serve un sezionale.

La stessa regola vale al contrario: un'azienda nuova prende un registro per ogni famiglia, con la stessa funzione
(`vendite.fn_provision_registri_famiglia`).

Una famiglia creata spenta non prende registri: si prepara prima e si accende dopo. Una famiglia nata quando non c'è
nessuna azienda prende zero registri.

---

### Le regole sulla data e quelle fiscali

* **`presidia_data_documento`**: la famiglia ha un pavimento sulla sequenza delle date, cioè un documento non nasce
  con una data anteriore all'ultimo numerato. Nel catalogo lo ha la sola fattura; la distinta, per esempio, no: la
  distinta di ieri inserita oggi è un caso normale.
* **`ammette_regole_fiscali`**: il registro della famiglia ammette il limite di emissione e una data del documento
  diversa da oggi. Un vincolo la lega alla sola fattura, dove la regola vera già vive, sul vincolo del registro: una
  casella libera farebbe offrire alla maschera campi che il database rifiuta al salvataggio.

Sono due domande e non una: oggi hanno risposte simili, ma unirle vorrebbe dire che il giorno in cui una cambia si
scopre che comandava anche l'altra. Una famiglia creata dal programma nasce non fiscale.

---

### Il codice e il codice interno

| | codice interno | codice |
| --- | --- | --- |
| a chi serve | al programma: sorgente, registri, regole | a chi guarda l'elenco e cerca |
| si cambia | mai | sì |
| unico | sì | sì: due famiglie con lo stesso codice sarebbero indistinguibili a video |

Quando una famiglia nasce senza codice vale il codice interno; dopo, il codice è libero ma non si svuota: un codice
cancellato è un errore da segnalare, non da riempire in silenzio. L'elenco delle famiglie mostra e cerca il codice.
Per le famiglie del catalogo il codice lo scrive il seed.

---

### Codici errore

* `E_FAMIGLIA_DOCUMENTO_RIFERIMENTO_INESISTENTE` — una famiglia accesa nomina una colonna che la tabella della
  sorgente non ha. Il contesto porta il campo.
* `E_FAMIGLIA_DOCUMENTO_SERIE_NON_DISCRIMINA` — la colonna della serie esiste ma non sta nel vincolo di unicità del
  numero.
* `E_FAMIGLIA_DOCUMENTO_TABELLA_GIA_NUMERATA` — un'altra famiglia accesa abita già la stessa tabella.
* `E_FAMIGLIA_DOCUMENTO_CHIAVE_IMMUTABILE` — si cambia una colonna di struttura di una famiglia che ha registri.
* `E_ATTIVO_BLOCK_CHILDREN_ACTIVE`, `E_ATTIVO_BLOCK_CHILDREN_EXIST` — si spegne una famiglia con registri accesi o
  con documenti numerati.
* `E_CODICE_NON_MODIFICABILE` — si cambia il codice interno.

---

### Test

* `db/pgtap/vendite/test-famiglie-documento-guard-riferimenti.sql` — i riferimenti di una famiglia accesa, quella
  spenta che nomina una tabella morta, la famiglia senza cliente, il campo nel contesto del rifiuto.
* `db/pgtap/vendite/test-famiglie-documento-crud-v1.sql` — la serie che non esiste e quella che non distingue, lo
  spegnimento con e senza registri, la struttura bloccata, il codice interno, i registri della famiglia con la sua
  forma.
* `db/pgtap/vendite/test-famiglie-documento-codice-v1.sql` — il codice che nasce dal codice interno, si cambia e non si
  svuota.

---

### Note di migrazione

* 2026-10-20 — la tabella dei documenti non si scrive più sulla famiglia (`schema_tabella`, `nome_tabella`
  ritirate): è quella della sorgente, e il codice interno della famiglia è quello della sorgente. La regola «una
  famiglia accesa per tabella», che era un indice, passa al guard dei riferimenti.
* 2026-09-24 — la famiglia ha un `codice` suo, accanto al codice interno.
* 2026-09-15 — la sesta famiglia, la distinta d'incasso, la prima fuori da `vendite` e senza cliente.
* 2026-09-14 — `colonna_billing_account` diventa facoltativa.
* 2026-09-02 — `ammette_regole_fiscali` prende il posto del nome «FATTURA» scritto nel programma e nella maschera.
* 2026-09-01 — la tabella si modifica dall'amministrazione: nascono i guard di spegnimento, di struttura e la
  colonna della serie.
* 2026-08-31 — prefisso e cifre dei registri passano qui da `config.sistema_codici`: la funzione che crea i registri
  di un'azienda nuova li leggeva da lì.

---

{% include-markdown "signature-core.md" %}
