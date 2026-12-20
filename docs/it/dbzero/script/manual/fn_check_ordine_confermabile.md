## 📘 Documentazione Concettuale – Funzione `script.fn_check_ordine_confermabile`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ordini_righe](/dbzero/vendite/tabelle/ordini_righe) — le righe su cui si cercano la merce e l'aliquota
> * [config.transizioni_stati_ordini](/dbzero/config/tabelle/transizioni_stati_ordini) — la matrice che dichiara quali passaggi chiedono righe
>
> Approfondimento viste:
>
> * [vendite.vw_ordini_righe_iva_base](/dbzero/vendite/views/vw_ordini_righe_iva_base) — il perimetro del riepilogo IVA che la riga senza aliquota sporcherebbe
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_ordini_guard_transizione](/dbzero/vendite/funzioni/trgfn_ordini_guard_transizione) — il guard che, entrando nello stato di conferma, solleva il primo motivo
> * [script.fn_available_actions_ordine](/dbzero/script/funzioni/fn_available_actions_ordine) — la capability che spegne «Conferma» e mostra il motivo
> * [script.fn_natura_e_merce](/dbzero/script/funzioni/fn_natura_e_merce) — dice se la natura congelata della riga è merce
> * [script.fn_check_ordine_annullabile](/dbzero/script/funzioni/fn_check_ordine_annullabile) — la gemella dell'annullo
> * [script.fn_check_preventivo_emettibile](/dbzero/script/funzioni/fn_check_preventivo_emettibile) — lo stesso cancello dell'aliquota sul preventivo
> * [script.fn_check_ddt_emittibile](/dbzero/script/funzioni/fn_check_ddt_emittibile) — lo stesso cancello sulla bolla
>
> Guide:
>
> * [Gestione ordini](/guide/gestione-ordini) — stati e transizioni dell'ordine
> * [IVA, il risolutore di riga](/guide/iva-risolutore-di-riga) — da dove arriva l'aliquota della riga

---

### 🎯 Scopo Principale

Elenca i motivi che impediscono di confermare un ordine di vendita; se si può confermare, risponde con un elenco vuoto.

La leggono il guard di transizione, che entrando nello stato di conferma solleva il primo motivo, e la capability
dell'ordine, che spegne «Conferma» e mostra lo stesso motivo: il pulsante e il rifiuto del database non possono
divergere.

---

### I motivi, in ordine

| Ordine | Motivo | Codice |
| --- | --- | --- |
| 1 | L'ordine ha righe attive ma nessuna è merce: solo oneri | `E_ORDINE_CONFERMA_SOLO_ONERI` |
| 2 | Una riga attiva porta un prezzo ma non l'aliquota | `E_ORDINE_RIGA_IVA_MANCANTE` |

Tutti e due portano nei `valori` il numero dell'ordine, e il secondo anche il numero della riga: sono gli argomenti della
frase del messaggio.

---

### Un ordine di soli oneri non si conferma

Un ordine senza merce non si evaderebbe mai, perché l'onere non si evade: un addebito senza merce si scrive in commessa.
Se una riga è merce lo dice la natura congelata sulla riga. È il primo motivo perché è la ragione di fondo.

Scatta solo quando ci sono righe attive: l'ordine **vuoto** non è questo motivo, altrimenti direbbe «solo oneri».

---

### ⛔ L'ordine vuoto non è un motivo di questa funzione

«Documento senza righe» non è una regola della conferma ma una precondizione dichiarata dalla matrice delle
transizioni: la capability la legge da lì per qualunque passaggio la chieda, e il guard la applica sul passaggio dallo
stato iniziale a quello di conferma, con un codice suo. Portarla qui dentro trasformerebbe un meccanismo guidato dalla
matrice in codice cablato.

---

### ⭐ La riga con prezzo porta l'aliquota

La vista che prepara il riepilogo IVA dell'ordine prende le righe attive con quantità positiva, senza guardare né il
prezzo né l'aliquota, e il riepilogo somma con aliquota zero quando manca. Una riga senza aliquota entrerebbe con
l'imponibile pieno e l'imposta a zero, su un ordine confermato e stampato: nessun errore, solo un numero sbagliato.

Oggi il prezzo della riga d'ordine è sempre presente, quindi di fatto la regola vale su ogni riga attiva; si scrive con
la condizione sul prezzo perché quella è la forma vera della regola: dove c'è un prezzo serve l'aliquota. Non è un
vincolo di colonna: la bozza resta libera, il vincolo è alla conferma.

La riga nominata è la prima nell'ordine del documento. Il dettaglio porta l'identificativo, per chi diagnostica, e il
numero di riga, che compone la frase: è la differenza con la gemella del preventivo, che nomina la riga con la sua
descrizione.

---

### ⚠️ Il perimetro è qualunque ingresso nello stato di conferma

Il guard la chiama quando la destinazione è lo stato che il vocabolario dichiara di conferma, non su una coppia di
stati cablata. La matrice ammette anche il rientro nello stato confermato da quelli di evasione, e un ordine che ci torna
con una riga senza aliquota produrrebbe lo stesso riepilogo storto: il vincolo ha il perimetro del riepilogo che
protegge, che non sa da dove si arriva.

I prezzi non autorizzati non sono un motivo di questa funzione: il guard li chiede a parte, sul solo passaggio dallo
stato iniziale a quello di conferma.

---

### Elenca, non rifiuta

La funzione non scrive e non solleva errori di dominio: a rifiutare è il guard. Un ordine che non esiste non ha motivi,
e decide il chiamante; un identificativo mancante o non positivo è un errore di programmazione e solleva.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — identificativo dell'ordine nullo o non positivo (sollevato).
* `E_ORDINE_CONFERMA_SOLO_ONERI`, `E_ORDINE_RIGA_IVA_MANCANTE` — non li solleva: sono i codici che porta nei motivi.

Il motivo dell'aliquota non porta un campo da accendere: la richiesta è «porta l'ordine nello stato di conferma», e non
c'è un campo di quella richiesta da correggere.

---

### Test

* `db/pgtap/vendite/test-ordini-guard-conferma-iva.sql` — la riga senza aliquota ferma la conferma.
* `db/pgtap/vendite/test-ordine-onere-evasione-v1.sql` — l'ordine di soli oneri non si conferma.

---

### Note di migrazione

* 2026-08-29 — nasce col motivo dell'aliquota, lo stesso difetto silenzioso chiuso sulla bolla il giorno prima.
* 2026-09-09 — i motivi portano i `valori` della frase: il codice e il messaggio escono dallo stesso posto.
* 2026-11-03 — il motivo dei soli oneri, primo in ordine; quello dell'aliquota diventa il secondo.

---

{% include-markdown "signature-core.md" %}
