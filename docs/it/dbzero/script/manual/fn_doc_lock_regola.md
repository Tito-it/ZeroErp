## 📘 Documentazione Concettuale – Funzione `script.fn_doc_lock_regola`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — dal tipo documento alla sua testata
>
> Approfondimento funzioni:
>
> * [script.fn_doc_lock_montaggi](/dbzero/script/funzioni/fn_doc_lock_montaggi) — il lettore del montaggio, dove sta il quadro intero
> * [script.fn_doc_lock_colonna_bloccata](/dbzero/script/funzioni/fn_doc_lock_colonna_bloccata) — la decisione, che legge la regola restituita qui
> * [script.fn_doc_stato_modello](/dbzero/script/funzioni/fn_doc_stato_modello) — dalla testata al vocabolario degli stati
> * [script.fn_stato_iniziale_id](/dbzero/script/funzioni/fn_stato_iniziale_id) — lo stato iniziale, cioè la bozza
> * [script.fn_doc_lock_condizione_vale](/dbzero/script/funzioni/fn_doc_lock_condizione_vale) — la condizione che limita il blocco alle note da stampare
>
> Guide:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — fuori dalla bozza il documento è fermo

---

### 🎯 Scopo Principale

È la grammatica dei due blocchi «si tocca solo in bozza»: dagli argomenti di un trigger restituisce la regola che dicono.

La chiamano i due blocchi, dagli argomenti del trigger che scatta, e il lettore del montaggio, dagli argomenti registrati nel catalogo: nessuno dei due interpreta gli argomenti da sé.

---

### Che cosa dicono gli argomenti

* **Righe**: il tipo di documento, la colonna che porta al padre, il livello (testata se manca), le colonne che si cambiano fuori bozza e gli stati in cui si cambiano (vanno insieme), il codice d'errore da sollevare (se manca, quello delle righe; i satelliti del documento e le note montano il loro, perché la frase delle righe su un indirizzo direbbe una cosa falsa) e la colonna della condizione, per cui il blocco vale solo se è vera prima o dopo la scrittura (le note da stampare). La regola porta anche le colonne tecniche, che scrive l'audit.
* **Testata**: il tipo di documento e una serie di terne (colonna, codice d'errore, stati in cui la colonna resta aperta fuori bozza). Stati vuoti: la colonna è ferma fuori bozza. Le colonne che il montaggio non nomina sono libere.

Gli argomenti sono contati da uno, qualunque sia il primo indice dell'elenco ricevuto.

---

### ⭐ La bozza la dice il vocabolario del documento

Lo stato bozza della regola è lo stato in cui il documento nasce: dal tipo documento alla testata in `config.sorgenti`, al vocabolario della mappa del modello, allo stato con `iniziale`. L'argomento dello stato bozza resta nella grammatica, nella sua posizione, e non si legge: se il vocabolario sposta lo stato iniziale, il blocco lo segue, e con lui la capability, che legge la stessa regola.

---

### Un montaggio sbagliato non solleva qui

Argomenti mancanti o in eccesso, colonne senza stati (o il contrario), una terna incompleta, un `-` fra gli stati, un tipo documento che non porta a uno stato iniziale: la regola porta la frase dell'errore, e la solleva chi la usa. Un `-` letto come uno stato lascerebbe la colonna aperta in bozza senza dirlo: le colonne ferme sempre si dichiarano nel lucchetto di colonna.

---

### ⚠️ Che cosa oggi non copre

La funzione si dichiara sicura per l'esecuzione parallela, ma chiama la mappa del modello e il lettore dello stato iniziale, che non lo sono; il secondo, in caso d'errore, scrive il registro degli errori. Oggi la chiamano solo funzioni e trigger che non girano in parallelo, quindi il caso non si presenta.

---

### Codici errore

* `E_DOC_RIGHE_LOCK_MONTAGGIO` — non lo solleva lei: lo solleva il blocco che riceve una regola con l'errore.

---

### Test

* `db/pgtap/script/test-doc-lock-montaggio-v1.sql` — la grammatica di righe e testata, i montaggi sbagliati, la bozza dal vocabolario.
* `db/pgtap/vendite/test-note-lock-in-stampa-v1.sql` — la condizione delle note da stampare.

---

### Note di migrazione

* 2026-10-10 — nasce con la testata ferma dopo l'emissione; gli argomenti della testata diventano terne con gli stati in cui la colonna resta aperta.
* 2026-10-11 — il blocco delle righe legge il codice d'errore da sollevare, per i satelliti del documento.
* 2026-12-06 — si ritira il `-` («ferma sempre») della testata: le colonne ferme sempre passano al lucchetto di colonna.

---

{% include-markdown "signature-core.md" %}
