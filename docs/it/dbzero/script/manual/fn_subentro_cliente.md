## 📘 Documentazione Concettuale – Funzione `script.fn_subentro_cliente`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.clienti](/dbzero/anagrafiche/tabelle/clienti) — il cliente uscente, che si chiude
> * [anagrafiche.pdp](/dbzero/anagrafiche/tabelle/pdp) — il punto di prelievo che cambia intestatario
> * [config.stati_cliente](/dbzero/config/tabelle/stati_cliente) — lo stato chiuso
> * [config.transizioni_stati_cliente](/dbzero/config/tabelle/transizioni_stati_cliente) — il grafo che il guard della tabella applica alla chiusura
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_ricalcola_catena_istanze_pdp](/dbzero/anagrafiche/funzioni/fn_ricalcola_catena_istanze_pdp) — la catena dei subentri sul punto di prelievo: un'altra domanda, da guardare insieme
> * [anagrafiche.fn_check_pdp_occupato](/dbzero/anagrafiche/funzioni/fn_check_pdp_occupato) — se un cliente occupa il punto di prelievo in un giorno
> * [anagrafiche.fn_cliente_del_pdp](/dbzero/anagrafiche/funzioni/fn_cliente_del_pdp) — il cliente del punto di prelievo in un giorno
> * [script.fn_disdetta_cliente](/dbzero/script/funzioni/fn_disdetta_cliente) — la chiusura senza subentro
>
> Guide:
>
> * [Generazione di un cliente](/guide/generazione-cliente) — subentro e disdetta nel ciclo di vita del cliente
> * [Gestione delle istanze utility](/guide/gestione-delle-istanze-utility) — l'istanza nuova che nasce col subentro

---

### 🎯 Scopo Principale

Il subentro su un punto di prelievo: chiude il cliente uscente il giorno prima dell'attivazione del cliente nuovo, così il
nuovo può nascere senza che i due periodi si sovrappongano.

Restituisce il cliente chiuso, oppure niente se sul punto di prelievo non c'era nessuno da chiudere (la prima attivazione).

---

### Fa spazio, non crea

La funzione chiude soltanto. L'istanza nuova, il billing account e il cliente nuovo li crea il chiamante, nella stessa
transazione e dopo questa chiamata: se un passo fallisce, il cliente uscente torna aperto con tutto il resto.

---

### Chi è il cliente uscente

Sul punto di prelievo indicato, il cliente uscente è il più recente che:

* non è annullato;
* ha una data di attivazione, ed è **strettamente prima** di quella del cliente nuovo;
* ha il periodo ancora aperto a quella data: nessuna chiusura, o una chiusura dal giorno dell'attivazione nuova in poi.

A parità di data d'attivazione vince la riga più recente. La riga si blocca in scrittura prima di chiuderla, perché due subentri
contemporanei sullo stesso punto non chiudano lo stesso cliente due volte.

È una domanda diversa da quella della catena delle istanze (`anagrafiche.fn_ricalcola_catena_istanze_pdp`, che ragiona sugli
stati di fornitura): se cambia che cosa vuol dire «cliente in fornitura», si guardano tutte e due.

---

### ⭐ Il giorno prima, compreso

La data di chiusura del cedente è il giorno prima dell'attivazione nuova, ed è il suo ultimo giorno di fornitura: il cedente
copre fino a quel giorno, il subentrante dal giorno dopo. Il punto di prelievo non resta mai senza cliente, e i due periodi non
si toccano (lo stesso giorno a due clienti lo rifiuterebbe il vincolo di non sovrapposizione sul punto di prelievo).

Lo stato chiuso si trova per codice interno, non per id. Periodo, storico e audit li aggiornano i trigger del cliente.

---

### ⚠️ Che cosa oggi non copre

* Oggi nessun oggetto del database né il backend la chiama: la provano solo i test. È il verbo del subentro descritto dalla guida
  del cliente, e aspetta il suo chiamante.
* Il cliente uscente si sceglie escludendo soltanto gli annullati, non leggendo il grafo degli stati. Rientrano così anche un
  cliente che ha già disdetto con una chiusura futura, uno chiuso per morosità o per switch, uno chiuso e fatturato, uno in
  richiesta di sospensione: per nessuno di questi il grafo ammette il passaggio a chiuso, o la data di chiusura si può spostare.
  Il subentro allora non risponde con un codice suo: muore sul guard della tabella (`E_CLIENTE_STATO_TRANSIZIONE_INVALIDA` o
  `E_CLIENTE_DATA_CHIUSURA_IMMUTABILE`). Che cosa debba succedere in questi casi (anticipare la chiusura, rifiutare il subentro
  con un codice suo, non considerare il cliente) è una decisione di modello ancora aperta.
* Gli errori dei parametri mancanti portano nel contesto delle frasi al posto dei nomi dei campi.

---

### Codici errore

* `E_ERRORE_PARAMETRI` — punto di prelievo o data di attivazione mancanti.
* `E_CONFIG_MANCANTE` — lo stato chiuso non c'è in `config.stati_cliente`.
* Dalla tabella, alla chiusura: `E_CLIENTE_STATO_TRANSIZIONE_INVALIDA` e `E_CLIENTE_DATA_CHIUSURA_IMMUTABILE` (vedi sopra).

---

### Test

* `db/pgtap/anagrafiche/test-simula-subentro.sql` — il subentro completo: chiusura del cedente, istanza e cliente nuovi sullo
  stesso punto di prelievo, catasto clonato.
* La chiamano anche, come passo di una fixture, i test della catena delle istanze, dell'allineamento del punto di prelievo, della
  chiusura inclusiva e del presidio sugli stati in join.

---

{% include-markdown "signature-core.md" %}
