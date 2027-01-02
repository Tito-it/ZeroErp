## 📘 Documentazione Concettuale – Funzione `vendite.fn_imposta_data_documento_lotto`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — dove resta la data dichiarata
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — le fatture che la prendono
> * [vendite.fatture_scadenze](/dbzero/vendite/tabelle/fatture_scadenze) — i piani rate che la seguono
>
> Approfondimento funzioni:
>
> * [vendite.fn_get_pavimento_lotto](/dbzero/vendite/funzioni/fn_get_pavimento_lotto) — la data minima, e quale regola l'ha decisa
> * [vendite.fn_get_data_minima_numerabile_lotto](/dbzero/vendite/funzioni/fn_get_data_minima_numerabile_lotto) — la stessa data, per il calendario
> * [vendite.fn_calcola_data_documento](/dbzero/vendite/funzioni/fn_calcola_data_documento) — la data di una fattura che nasce
> * [vendite.fn_genera_scadenze_fattura](/dbzero/vendite/funzioni/fn_genera_scadenze_fattura) — rifà il piano rate
> * [vendite.trgfn_fatture_guard_data_numerata](/dbzero/vendite/funzioni/trgfn_fatture_guard_data_numerata) — una fattura numerata non cambia data
> * [vendite.fn_get_next_progressivo](/dbzero/vendite/funzioni/fn_get_next_progressivo) — il cancello vero, quando si numera
>
> Guide:
>
> * [Numerazione dei documenti e codici](/guide/numerazione-documenti-e-codici) — perché una data non può tornare indietro
> * [Fatturazione](/guide/fatturazione) — la pipeline a lotti

---

### 🎯 Scopo Principale

Dichiara la data documento di un lotto: *«questo lotto lo dato al 31 luglio»*. La scrive sul lotto, la porta sulle fatture non ancora
numerate e rifà i loro piani rate.

---

### ⭐ Una cosa sola, non quattro

Nell'ordine: controlla la data minima, scrive la data **sul lotto**, la porta sulle fatture **non ancora numerate**, **rifà i piani
rate** di quelle fatture. Sta tutto in una funzione perché farlo a pezzi lascerebbe uno stato intermedio con **una data nuova e le rate
vecchie**.

La data sul lotto si scrive anche se nessuna fattura si muove: vale per i documenti che il lotto produrrà dopo.

---

### ⛔ Le rate seguono la data

Le scadenze si calcolano **dalla data della fattura** nello step EMESSA, cioè **prima** del numero. Il controllo sulle rate verifica che
la loro **somma** torni col totale, e la somma non cambia quando cambia la data: cambiano i giorni. Una data nuova con le rate vecchie
passerebbe **in silenzio**, con un piano di pagamento sbagliato.

⚠️ **Si rifanno solo dove un piano esiste già.** Su una bozza senza totali il generatore solleverebbe
`E_SCADENZE_BASE_NON_PRONTA`, e farebbe fallire la dichiarazione su un caso legittimo. Se il piano non c'è, lo creerà lo step EMESSA con
la data nuova.

---

### ⚠️ Le fatture già numerate si saltano, e si contano

Non fanno fallire il lotto. Un lotto numerato a metà è un caso che il modello ammette: rifiutarlo per intero renderebbe irrisolvibile
proprio la situazione per cui questa funzione esiste.

⛔ **Il filtro è il numero, non lo stato.** Una fattura viene numerata *mentre* è in EMESSA: una soglia scritta sugli stati lascerebbe
passare una fattura già numerata, e il guard della data la rifiuterebbe facendo fallire tutto. Lo stato serve per un'altra cosa: non
toccare i documenti **congelati**, letto dal vocabolario e non da un elenco di codici.

---

### Due pavimenti, due frasi

La data minima arriva già composta da `vendite.fn_get_pavimento_lotto`, che dice anche l'origine. Qui non si riscrive nessuna regola: si
sceglie la frase.

| Origine | Codice | Come si rimedia |
| --- | --- | --- |
| `SEQUENZA` | `E_FATTURA_DATA_ANTERIORE_ULTIMO_NUMERO` | si risale alla fattura che porta quel numero |
| `EMISSIONE` | `E_FATTURA_DATA_OLTRE_LIMITE_EMISSIONE` | si avvicina la data a oggi |

Dire la prima quando vale la seconda manda a cercare la cosa sbagliata. Sulla sequenza il bersaglio dell'errore è il **lotto**, la cosa che
l'operatore ha davanti; sul limite di emissione non ce n'è nessuno, perché non c'è un documento da aprire.

⭐ **La data nella frase è sempre quella effettiva**: nominarne un'altra direbbe all'operatore di scegliere una data che verrebbe
rifiutata di nuovo.

---

### ⭐ Qui il controllo è più severo che alla numerazione, ed è voluto

Questa è la porta da cui una **persona** dichiara una data, e qui il sistema ha in mano il **lotto**, quindi la competenza vera. Quando si
assegna il numero il cancello può avere solo il documento e la sua data, e la competenza la **deduce** dalla data.

Il rifiuto qui è un'anticamera: arriva subito, invece che a metà del giro di numerazione. La soglia può uscire più bassa del vero se chi
opera non vede tutte le fatture: in quel caso rifiuta il cancello.

---

### I tre conteggi

| Conteggio | Che cosa dice |
| --- | --- |
| `aggiornate` | fatture che hanno preso la data nuova; chi l'aveva già non si conta |
| `saltate_numerate` | fatture già numerate, lasciate com'erano |
| `rate_rigenerate` | piani rate rifatti |

Il terzo c'è perché è la conseguenza *meno attesa* del gesto: chi dichiara una data non si aspetta di aver toccato le scadenze.

---

### Lo stato del lotto non conta

La funzione non guarda in che stato è il lotto, e non lo blocca: la data si scrive anche su un lotto chiuso o annullato. A restare ferme
sono le fatture numerate o congelate.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — manca il lotto o la data.
* `E_LOTTO_NON_TROVATO` — il lotto non esiste o non si vede.
* `E_FATTURA_DATA_ANTERIORE_ULTIMO_NUMERO`, `E_FATTURA_DATA_OLTRE_LIMITE_EMISSIONE` — la data è sotto il minimo.

---

### Test

* `db/pgtap/vendite/test-data-documento-v1.sql` — la data arriva sulle fatture, le rate si spostano con lei, le numerate si saltano.
* `db/pgtap/vendite/test-stato-fiscale-dal-vocabolario-v1.sql` — la funzione non nomina gli stati per codice.

---

### Note di migrazione

* 2026-08-26 — il controllo guarda due pavimenti e sceglie fra due errori; prima conosceva solo la sequenza.

---

{% include-markdown "signature-core.md" %}
