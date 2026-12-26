## 📘 Documentazione Concettuale – Funzione `script.fn_data_consegna_ammessa`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_doc_date_consegna_anteriori](/dbzero/script/funzioni/fn_doc_date_consegna_anteriori) — quali colonne sono date di consegna, e il lettore dei due guard
> * [script.trgfn_doc_righe_guard_data_consegna](/dbzero/script/funzioni/trgfn_doc_righe_guard_data_consegna) — il rifiuto sulla riga
> * [script.trgfn_doc_testata_guard_data_consegna_righe](/dbzero/script/funzioni/trgfn_doc_testata_guard_data_consegna_righe) — il rifiuto sulla testata
> * [vendite.fn_push_preventivo_a_ordine](/dbzero/vendite/funzioni/fn_push_preventivo_a_ordine) — la copia del preventivo in ordine, che azzera la data non ammessa
> * [vendite.fn_crea_revisione_preventivo](/dbzero/vendite/funzioni/fn_crea_revisione_preventivo) — la copia del preventivo in revisione, che azzera la data non ammessa
>
> Guide:
>
> * [Gestione ordini](/guide/gestione-ordini) — le date di consegna della riga d'ordine
> * [Gestione preventivi](/guide/gestione-preventivi) — la data di consegna richiesta

---

### 🎯 Scopo Principale

Dice se una data di consegna è ammessa rispetto alla data del documento che la prevede: una consegna non viene prima
del documento.

È la regola scritta una volta per le righe di ordine e di preventivo di vendita, dove si salvavano date di consegna
anteriori alla data del documento, dal form di riga e dall'aggiornamento delle date in blocco.

---

### La regola

| Data di consegna | Data del documento | Risposta |
| --- | --- | --- |
| vuota | qualsiasi | ammessa: vuol dire «nessuna data» |
| uguale | — | ammessa: consegna in giornata |
| successiva | — | ammessa |
| **anteriore** | — | **non ammessa** |
| qualsiasi | vuota | ammessa: senza riferimento non c'è confronto |

L'ultima riga non è un caso delle testate, la cui data è obbligatoria: esiste per chi chiama senza un documento. La
funzione non legge tabelle, quindi la risposta dipende solo dalle due date.

---

### 🧭 Chi la legge, e che cosa fa con la risposta

| Chi | Con una data non ammessa |
| --- | --- |
| il guard di **riga** (ordini, preventivi), attraverso il lettore delle date di consegna | rifiuta il salvataggio della riga |
| il guard di **testata** (ordini, preventivi), attraverso lo stesso lettore | rifiuta lo spostamento della data del documento oltre le consegne delle righe |
| la copia del preventivo in ordine | copia la data **vuota** sulla riga d'ordine |
| la copia del preventivo in revisione | copia la data **vuota** sulla riga della revisione |

⭐ **Perché una funzione per un confronto.** Il confronto è banale, il significato no: quattro posti rispondono alla
stessa domanda. Se la regola cambia (un margine di giorni, la consegna in giornata vietata), cambia qui, e i quattro
rispondono uguale.

---

### ⚖️ Perché le copie azzerano

Un preventivo chiede la consegna per il 5 ottobre e diventa un ordine il 10. Tre strade:

* **rifiutare**: il preventivo è fuori bozza e la data lì non si correggerebbe più; lo smistamento resterebbe fermo, e
  l'operatore senza rimedio;
* **portarla alla data dell'ordine**: nella colonna «richiesta dal cliente» finirebbe una richiesta che il cliente non
  ha fatto;
* **azzerarla** ✅: la richiesta vera resta sul documento di partenza, la copia nasce in bozza e l'operatore la
  riscrive.

---

### ⛔ Che cosa non fa

* Non confronta le due date di una riga fra loro: confermare prima di quanto il cliente ha chiesto è una buona
  notizia, e resta ammesso.
* Non vieta la retrodatazione: si retrodata il documento, e le consegne vengono dopo.
* Non è un vincolo di tabella: risponderebbe muto, senza dire quale data e rispetto a cosa. La regola parla dai guard,
  con una frase.

---

### Codici errore

Non solleva. I guard che la leggono sollevano `E_DOC_RIGA_DATA_CONSEGNA_ANTERIORE` (la riga) ed
`E_DOC_DATA_OLTRE_CONSEGNA_RIGHE` (la testata).

---

### Test

* `db/pgtap/vendite/test-data-consegna-vs-data-documento-v1.sql` — i guard di riga e di testata, e le copie che
  azzerano.

---

### Note di migrazione

* 2026-10-13 — nasce dal collaudo delle date di consegna, con la decisione che le copie azzerano la data non ammessa.

---

{% include-markdown "signature-core.md" %}
