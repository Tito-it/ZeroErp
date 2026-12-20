## 📘 Documentazione Concettuale – Funzione `script.fn_check_registro_serie_ammessa`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.famiglie_documento](/dbzero/vendite/tabelle/famiglie_documento) — la famiglia, che dichiara se il documento registra la serie
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — il registro che vuole portare una serie
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_registri_fatturazione_guard_serie_ammessa](/dbzero/vendite/funzioni/trgfn_registri_fatturazione_guard_serie_ammessa) — il guard, che la chiama e solleva il primo motivo
> * [script.fn_check_famiglia_documento_struttura_modificabile](/dbzero/script/funzioni/fn_check_famiglia_documento_struttura_modificabile) — tiene ferma la colonna della serie quando la famiglia ha registri
> * [script.fn_check_registro_forma_modificabile](/dbzero/script/funzioni/fn_check_registro_forma_modificabile) — l'altro divieto sul registro, che lascia fuori la serie
>
> Guide:
>
> * [Numerazione dei documenti e codici](/guide/numerazione-documenti-e-codici) — registri, serie e contatori

---

### 🎯 Scopo Principale

Dice se un registro di una famiglia di documento può portare una serie; se può, o se la serie non è valorizzata,
risponde con un elenco vuoto.

La chiama il **guard** sui registri, in inserimento e quando cambiano la serie o la famiglia, e rifiuta col primo
motivo.

---

### ⛔ Perché una serie può essere vietata

La serie entra nella chiave del contatore: cambiarla apre un contatore nuovo che riparte da 1. Se il documento della
famiglia registra la serie e la tiene nel proprio vincolo di unicità del numero, i due blocchi di numeri restano
distinguibili, ed è il modo legittimo di aprire una serie nuova.

Se invece il documento la serie non la registra, il numero 1 del contatore nuovo collide con un numero già emesso: il
vincolo di unicità rifiuta, l'annullamento riporta indietro anche il contatore, e da quel momento il documento non si
numera più. La serie su quelle famiglie va quindi vietata prima che esista.

---

### ⭐ La fonte è la colonna della serie dichiarata dalla famiglia

La famiglia dichiara in `colonna_serie` il **nome** della colonna del documento che porta la serie; vuota vuol dire
che quella famiglia una serie non ce l'ha, e allora l'unico motivo, `SERIE_NON_GESTITA`, si presenta. Il nome e non un
semplice sì o no, così un controllo può verificare che la colonna esista davvero sul documento.

Il motivo porta il codice `E_REGISTRO_SERIE_NON_AMMESSA`, la reason_key
`amministrazione.registri_fatturazione.serie_blocco.non_gestita`, i **valori** della frase (prima la famiglia, poi la
serie) e un dettaglio con le stesse due informazioni.

---

### ⭐ Si interroga per famiglia e serie, non per registro

Il guard deve rispondere anche in inserimento, quando il registro non esiste ancora: una check che partisse dal suo
identificativo sarebbe muta proprio nel momento in cui si crea la riga sbagliata.

* Una serie vuota o di soli spazi è un'assenza, ed è ammessa: è ciò che la maschera manda a campo non compilato.
* Una famiglia non indicata non produce motivi.
* Una famiglia che non si trova non produce motivi, ed è voluto: in esercizio la chiave esterna del registro garantisce
  che esista, e a rifiutare sarebbe lei. Il ramo serve solo alla ricostruzione di un database da zero, quando il file dei
  registri si carica prima di quello delle famiglie.

---

### Gira coi privilegi di chi chiama

Legge la sola tabella delle famiglie, che non ha la RLS. Non solleva errori: nemmeno un parametro mancante, che porta
semplicemente a un elenco vuoto.

---

### Codici errore

* `E_REGISTRO_SERIE_NON_AMMESSA` — non lo solleva: è il codice che porta nel motivo, e che il guard solleva.

---

### Test

* `test-chiave-contatore-assi-dichiarati-v1.sql` — ogni famiglia che dichiara una serie ha davvero quella colonna, e la
  colonna sta nel vincolo di unicità del numero; nessun registro di una famiglia senza serie ne porta una; il guard
  rifiuta la serie su una famiglia che non la gestisce e la lascia passare su una che la gestisce.

---

### Note di migrazione

* 2026-09-01 — nasce quando la serie entra nella chiave del contatore e il mese ne esce.

---

{% include-markdown "signature-core.md" %}
