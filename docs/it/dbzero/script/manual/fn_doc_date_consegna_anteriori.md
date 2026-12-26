## 📘 Documentazione Concettuale – Funzione `script.fn_doc_date_consegna_anteriori`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_data_consegna_ammessa](/dbzero/script/funzioni/fn_data_consegna_ammessa) — la regola del confronto, e perché esiste
> * [script.trgfn_doc_righe_guard_data_consegna](/dbzero/script/funzioni/trgfn_doc_righe_guard_data_consegna) — il guard di riga che la legge
> * [script.trgfn_doc_testata_guard_data_consegna_righe](/dbzero/script/funzioni/trgfn_doc_testata_guard_data_consegna_righe) — il guard di testata che la legge

---

### 🎯 Scopo Principale

Restituisce le date di consegna che vengono prima della data del documento, dalla riga che si scrive oppure da tutte le righe attive di una testata.

È il lettore dei due guard delle date di consegna. Zero righe vuol dire niente da dire; altrimenti una riga per colonna fuori regola, con la data di consegna, la data del documento usata e la posizione della colonna nell'elenco.

---

### Due domande, la stessa regola

* **Con la riga che si scrive**: le date di questa riga vengono prima della data della sua testata?
* **Senza la riga, con la data che la testata sta per prendere**: quali date delle sue righe attive restano prima? Per ogni colonna si restituisce la prima data fuori regola.

Il confronto lo fa `script.fn_data_consegna_ammessa`; questa funzione non ha una regola sua.

---

### ⭐ L'elenco delle date di consegna sta qui, e solo qui

Quali colonne delle righe sono date di consegna, per l'ordine di vendita e per il preventivo, lo dice solo questa funzione. Le due domande stanno insieme perché tutte e due devono saperlo: un elenco negli argomenti del trigger di riga e un altro nel guard di testata divergerebbero alla prima colonna nuova, e la regola si aggirerebbe dal lato dimenticato. Per questo i due guard non nominano nessuna colonna, e un test lo presidia.

Il documento si sceglie con il codice della sorgente (`config.sorgenti`); un codice che la funzione non conosce è un chiamante rotto.

---

### Quando una riga si giudica

* Una riga **spenta** non si giudica: non fa parte del documento.
* In una modifica si giudicano solo le date **cambiate**; tutte, se la riga torna attiva o cambia testata. Così una riga scritta prima della regola non blocca una modifica che non tocca le sue date: fuori bozza quelle date non si correggerebbero più, e il rifiuto sarebbe un vicolo cieco.
* Una testata assente, o un id non valido: niente da dire, parla la chiave esterna.

---

### ⛔ Perché gira coi diritti del proprietario

Testate e righe di ordini e preventivi hanno la RLS. Sotto quella di chi scrive, una riga fuori perimetro sparirebbe dal conto del guard di testata, e una testata non visibile spegnerebbe il guard di riga: il guard lascerebbe passare. Restituisce solo colonne e date, nessun dato del cliente.

---

### Codici errore

* `E_DOC_TIPO_NON_GESTITO` — il codice del documento non è uno di quelli che hanno date di consegna sulle righe (errore tecnico del chiamante).

---

### Test

* `db/pgtap/vendite/test-data-consegna-vs-data-documento-v1.sql` — le due domande sull'ordine e sul preventivo, la riga spenta, la modifica che non tocca le date, e il presidio che i due guard non nominino colonne.

---

### Note di migrazione

* 2026-10-13 — nasce dal collaudo delle date di consegna.
* 2026-10-19 — il documento si sceglie con il codice della sorgente (`ORDINE_VENDITA` al posto di `ORDINE`).

---

{% include-markdown "signature-core.md" %}
