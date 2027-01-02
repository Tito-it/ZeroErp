## 📘 Documentazione Concettuale – Funzione `vendite.fn_applica_fondi_fattura`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la sorgente e la figlia, che si confrontano riga contro riga
> * [vendite.fatture_fondi_fattura_source](/dbzero/vendite/tabelle/fatture_fondi_fattura_source) — gli atti disponibili
> * [vendite.fatture_fondi_fattura](/dbzero/vendite/tabelle/fatture_fondi_fattura) — il fondo applicato, che qui nasce
> * [vendite.tipi_fondi_fattura](/dbzero/vendite/tabelle/tipi_fondi_fattura) — il tipo, facoltativo
>
> Approfondimento viste:
>
> * [vendite.vw_fondi_fattura_da_decidere](/dbzero/vendite/views/vw_fondi_fattura_da_decidere) — dove si vede il fondo che non si applica
>
> Approfondimento funzioni:
>
> * [vendite.fn_applica_fondi_lotto](/dbzero/vendite/funzioni/fn_applica_fondi_lotto) — il giro su tutte le fatture di un lotto
> * [vendite.fn_genera_fondi_fattura_source](/dbzero/vendite/funzioni/fn_genera_fondi_fattura_source) — la nascita degli atti
> * [vendite.fn_saldo_sorgente_fondo](/dbzero/vendite/funzioni/fn_saldo_sorgente_fondo) — il residuo della sorgente
> * [script.fn_check_importo_in_capienza](/dbzero/script/funzioni/fn_check_importo_in_capienza) — la regola della capienza
> * [vendite.fn_fattura_precede](/dbzero/vendite/funzioni/fn_fattura_precede) — quale fattura viene prima
> * [vendite.fn_build_fattura_key](/dbzero/vendite/funzioni/fn_build_fattura_key) — la chiave del documento
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — la fattura minima e il fondo che la riporta

---

### 🎯 Scopo Principale

Applica a una **fattura figlia** i fondi disponibili delle fatture precedenti: porta ogni atto ad `ASSEGNATO` e scrive sulla
figlia la riga del fondo, che entra nel suo totale a pagare. Restituisce quanti ne ha applicati.

---

### ⭐ Da qui un fondo automatico comincia a muovere denaro

Finché è disponibile, l'atto non cambia nessun documento. Applicato, entra nel totale della figlia: per questo i controlli
stanno qui. L'altra strada che applica un fondo è il riporto deciso da una persona
(`pagamenti.fn_conferma_sistemazione`), che ha i controlli suoi.

La funzione non ricalcola la figlia: il totale lo riprende il ricalcolo che viene dopo.

---

### Quali fondi guarda

Gli atti attivi, `DISPONIBILE` e senza una figlia. Con un tipo di fondo indicato, solo quelli di quel tipo; senza, tutti.

Due giri paralleli non si contendono lo stesso fondo: l'atto che un altro giro sta già assegnando si salta.

Ogni riga scritta sulla figlia nomina il suo atto e la fattura da cui il fondo viene.

---

### Primo controllo: sorgente e figlia hanno la stessa chiave

Due documenti che il sistema tiene **deliberatamente separati** non si passano un fondo. Un fondo nato da una fattura a 30
giorni non va su una figlia a 60: il termine è nella chiave proprio per non accorparle.

Il confronto è riga contro riga fra le due fatture, su nove elementi: billing account, tipo di documento, valuta, emittente,
registro, reseller, utility, termine e modalità di pagamento. Negli ultimi quattro il vuoto vale come un valore.

⚠️ **I cinque parametri di scope descrivono la figlia, non filtrano la sorgente.** Filtrare la sorgente sulle sue colonne
copiate farebbe saltare in silenzio un fondo la cui copia fosse rimasta indietro.

⚠️ **Parametri che non descrivono la figlia danno zero, non un errore**: la stessa risposta di «nessun fondo disponibile». Lo
stesso per una figlia inesistente o fuori dal perimetro. Chi chiama passa le colonne della figlia stessa.

---

### Secondo controllo: la sorgente è ancora capiente

Prima di assegnare si rilegge il residuo della sorgente, al netto del contributo già dato dal fondo stesso, e si verifica che
regga ancora l'importo. Se nel frattempo la sorgente è stata pagata **il fondo non si applica e resta disponibile**. Lo stesso
se il confronto non si può fare.

⭐ Non è un ricalcolo del fondo, che è vietato: è una **lettura nell'istante dell'atto**. Un fondo disponibile non si annulla
da solo quando la sorgente si copre: il controllo sta dove il denaro si muove.

⚠️ **La regola di capienza non è scritta qui.** La usa anche, negata, l'elenco dei fondi da decidere, per il motivo
`NON_PIU_CAPIENTE`. Due copie finirebbero per dire, senza errori e senza log, che un fondo è inapplicabile mentre il giro lo
applica. Il residuo si legge una volta per sorgente: segno e valore assoluto si giudicano sullo stesso numero.

---

### Terzo controllo: il fondo va alla fattura successiva

Se la figlia ha già il numero, cioè è in correzione, la sorgente deve venire **prima** di lei: per data, e nello stesso giorno
per numero dentro la stessa serie. Il fondo di una fattura nata dopo, o di cui non si può dire, resta `DISPONIBILE`.

Una figlia senza numero viene sempre dopo, perché la sorgente è definitiva e quindi numerata.

---

### Chi la può eseguire

Gira coi diritti di chi la chiama e **non chiede un permesso suo**: la row security limita atti e fatture al suo perimetro. È un
passo del giro di fatturazione.

---

### ⚠️ Che cosa oggi non copre

* **Non guarda lo stato della figlia.** Il fondo si applica anche a una fattura oltre la soglia fiscale. L'atto diventa
  `ASSEGNATO` e la riga nasce su un documento definitivo, il cui totale non cambia più. Da lì non si cancella, perché la soglia
  vale per togliere il fondo. Chi chiama deve passare una figlia ancora lavorabile (FO-1).
* **Natura e serie non si confrontano.** La chiave del documento ha undici elementi, e qui ne valgono nove: due fatture che la
  chiave separa per serie, o una nota di credito e una fattura sullo stesso registro, possono passarsi un fondo (FO-2).
* **Accetta qualunque tipo di fondo, ma il resto della catena ne conosce uno.** Un fondo di tipo diverso da `F_F_ADD_ACC` entra
  nel totale della figlia, e poi il sync non gli scrive la riga contabile: la sorgente non risulta mai saldata e l'atto non
  arriva mai a `ESEGUITO` (FO-3).

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — uno dei sei parametri obbligatori manca o non è positivo, o il tipo di fondo è indicato e non è
  positivo.

---

### Test

* `db/pgtap/vendite/test-fondi-fattura.sql` — l'atto va ad `ASSEGNATO` e la riga nasce sulla figlia.
* `db/pgtap/vendite/test-fondi-fattura-governo.sql` — il fondo con un termine di pagamento diverso resta disponibile.
* `db/pgtap/vendite/test-correzione-blocchi-v1.sql` — l'ordine fra sorgente e figlia numerata.
* `db/pgtap/script/test-fn-check-importo-in-capienza-v1.sql` — usa la regola condivisa di capienza, e un valore mancante vale
  «non ci sta».

---

### Note di migrazione

* 2026-08-15 — i cinque parametri di scope passano da filtro sulla sorgente a verifica sulla figlia; il confronto si allarga a
  reseller, registro, termine e modalità di pagamento; nasce il controllo di capienza
  (brief-db-fondo-fattura-ricalcolo-e-governo).

---

{% include-markdown "signature-core.md" %}
