## 📘 Documentazione Concettuale – Funzione `script.fn_gruppi_di_commessa_nel_lotto`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — le righe di commessa da cui si calcola la chiave del documento
> * [vendite.fatturazione_lotti_gruppi](/dbzero/vendite/tabelle/fatturazione_lotti_gruppi) — il perimetro dichiarato del lotto
> * [vendite.fatturazione_lotti_log](/dbzero/vendite/tabelle/fatturazione_lotti_log) — le segnalazioni, che dichiarano di quale documento parlano
>
> Approfondimento viste:
>
> * [vendite.vw_segnalazioni_con_documento_ignoto](/dbzero/vendite/views/vw_segnalazioni_con_documento_ignoto) — le segnalazioni appese a un documento che il lotto non lavorava
>
> Approfondimento funzioni:
>
> * [vendite.fn_gruppo_fatturabile_key_di_attivita](/dbzero/vendite/funzioni/fn_gruppo_fatturabile_key_di_attivita) — costruisce la chiave del documento da una riga di commessa
> * [vendite.fn_segna_esito_gruppo_lotto](/dbzero/vendite/funzioni/fn_segna_esito_gruppo_lotto) — la chiama per scrivere gli esiti di una commessa
> * [vendite.fn_log_pipeline_fase](/dbzero/vendite/funzioni/fn_log_pipeline_fase) — scrive la segnalazione col documento
> * [script.fn_gruppi_trascinati_da_uscita](/dbzero/script/funzioni/fn_gruppi_trascinati_da_uscita) — l'altra domanda sui documenti di un lotto
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — il giro dei lotti e chi può uscirne

---

### 🎯 Scopo Principale

Dice quali documenti di un lotto di fatturazione sono alimentati da una commessa: risponde con l'elenco ordinato, senza
doppioni, delle chiavi dei gruppi fatturabili, vuoto se non ne alimenta nessuno.

La chiamano la funzione che scrive gli esiti di una commessa nel lotto e il backend, quando un giro fallisce su una
commessa. La funzione non scrive.

---

### Chi fallisce ha in mano la commessa, la segnalazione vuole il documento

Quando un giro di fatturazione fallisce su una commessa, chi se ne accorge ha in mano la commessa: è il pull che si è
rotto, e il documento sarebbe stato il suo risultato. La segnalazione che ne nasce deve però dire di quale documento
parla, perché è quella dichiarazione che permette all'operatore di togliere il documento rotto dal giro e far ripartire
il lotto. Senza, la segnalazione è «del giro» e blocca tutto.

Serve una conversione dalla commessa ai documenti, e questa funzione ne è la sede: chi ne ha bisogno la chiama, invece
di rifarla.

---

### ⛔ La parte fragile è la tabella da cui si legge

La chiave del documento si calcola sulle **righe di commessa**, che portano la sorgente del documento (il preventivo,
l'ordine, la commessa manuale), con `vendite.fn_gruppo_fatturabile_key_di_attivita`: la stessa funzione che la calcola
per il cruscotto. Calcolata sulle attività fatturabili, la chiave verrebbe dalla commessa invece che dal documento, e
non aggancerebbe nessun perimetro: un errore che non fallisce e non segnala niente.

Per questo la conversione non si riscrive altrove, nemmeno nel backend: quello che si copierebbe non è un calcolo, è una
scelta facile da sbagliare.

---

### ⚠️ Una commessa, più documenti

Una commessa può alimentare più documenti, per esempio il preventivo, il contratto e gli oneri dello stesso cliente.
Per questo la risposta è un elenco e non un valore solo, e un fallimento produce **una segnalazione per documento**.

⛔ Scegliere «la prima chiave» è la scorciatoia che rompe: se la commessa ne alimenta tre e se ne dichiara una, le altre
due restano a bloccare il lotto senza che nessuno possa toglierle, perché il verbo d'uscita lavora sul documento
dichiarato.

---

### ⭐ Il perimetro del lotto fa parte della domanda

La domanda è «nel lotto», non «in generale»:

| Il lotto… | Che cosa torna |
| --- | --- |
| dichiara un perimetro | solo i documenti della commessa che stanno dentro quel perimetro |
| non lo dichiara (giri di massa) | tutti i documenti della commessa: li stava lavorando tutti |

Un documento fuori dal perimetro il lotto non lo stava lavorando: appendergli una segnalazione la renderebbe una
segnalazione con documento ignoto, un blocco che nessuno può togliere.

---

### ⭐ L'elenco vuoto è una risposta

Vuol dire «questo fallimento non ha un proprietario dentro questo lotto». Chi scrive la segnalazione allora ne scrive
una sola, senza documento, che vuol dire «è del giro» e blocca. ⛔ Non zero segnalazioni: un fallimento che non si
scrive da nessuna parte è un giro che riparte su un guasto.

---

### Regole

* Legge con i diritti di chi la chiama: le righe di commessa sono sotto le regole di visibilità per emittente, e chi
  chiama vede le commesse dei propri emittenti, lo stesso perimetro della funzione che la chiama.
* Solleva sui parametri: un lotto o una commessa assenti o non positivi sono un chiamante rotto, non una condizione di
  dominio. Un elenco vuoto silenzioso si confonderebbe con «nessun documento», che ha la conseguenza opposta.
* Chi non deve poter sollevare, come la funzione degli esiti che gira dentro un gestore d'eccezione, controlla i
  parametri prima di chiamarla.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — lotto o commessa assenti o non positivi.

---

### Test

* `test-gruppo-key-segnalazioni-v1.sql` — le segnalazioni di un fallimento al pull dichiarano i documenti giusti.

---

### Note di migrazione

* 2026-09-08 — nasce togliendo la conversione dall'interno di `vendite.fn_segna_esito_gruppo_lotto`, dove non era
  chiamabile.
* 2026-11-07 — la chiave si calcola con `vendite.fn_gruppo_fatturabile_key_di_attivita`, la stessa del cruscotto.

---

{% include-markdown "signature-core.md" %}
