## 📘 Documentazione Concettuale – Funzione `script.fn_sorgente_documento`

> **Ultimo aggiornamento**: 21 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — il catalogo: tabella del documento, colonna del numero (`label_selector`) e della data (`data_selector`)
>
> Approfondimento funzioni:
>
> * [config.fn_sorgente_livelli](/dbzero/config/funzioni/fn_sorgente_livelli) — dove sta il documento di un tipo
> * [script.fn_sorgente_documento_da_chiave](/dbzero/script/funzioni/fn_sorgente_documento_da_chiave) — il ponte per una chiave in testo
> * [script.fn_sorgente_chiave](/dbzero/script/funzioni/fn_sorgente_chiave) — chi scrive, e solleva dove questa tace
> * [script.trgfn_guard_sorgente](/dbzero/script/funzioni/trgfn_guard_sorgente) — il guard, che la usa per la verifica d'esistenza
>
> Guide:
>
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — il modello della provenienza: tipo, documento, riga

---

### 🎯 Scopo Principale

Il building block che **risolve** la provenienza: dal tipo e da una chiave del documento, l'id, l'uid,
il numero leggibile e la data del documento d'origine, in una sola lettura della sua tabella. Risponde sempre con
una riga e non solleva mai.

Chi deve sapere «che documento è» non scrive un join verso la tabella del documento: chiede qui, perché
solo il catalogo sa dove sta il documento, quale chiave lo cita e quali colonne ne portano il numero e
la data.

---

### ⭐ Una riga sempre, mai un errore

È la domanda di una lista: una provenienza che non si risolve deve far sparire un'azione o lasciare
vuota una colonna, non rompere la pagina. Per questo la funzione restituisce sempre una riga, tutta
vuota quando:

* manca il tipo, oppure mancano tutte e due le chiavi;
* il tipo non esiste o non dichiara la tabella del documento;
* il catalogo dichiara la colonna del numero o della data ma la tabella non ce l'ha, oppure quella della
  data non è un giorno (`date`);
* arriva un uid per un tipo la cui tabella non ha la colonna `uid` (una commessa);
* il documento non c'è, o chi chiede non lo vede.

Chi scrive e il guard, al contrario, sollevano: la stessa domanda fatta da loro è un controllo, non una
lettura.

---

### Legge la chiave che riceve

La funzione accetta l'id, l'uid o tutti e due, qualunque sia la chiave che il tipo dichiara: con l'id
cerca per id, con il solo uid cerca per uid. Con tutte e due le vuole **coerenti**: devono indicare lo
stesso documento, altrimenti la riga resta vuota.

Il numero e la data vengono dalle colonne che il catalogo dichiara per il tipo; se il tipo non ne dichiara
una, quel valore è vuoto e il resto della riga c'è.

⚠️ Se il catalogo dichiara una di queste colonne e la tabella non ce l'ha, cade **tutta** la riga, id
compreso. È voluto: un refuso di catalogo deve vedersi subito, non tradursi in un valore mancante che
nessuno nota.

---

### Gira con il perimetro di chi chiede

La funzione è `SECURITY INVOKER`. Sotto la row security delle tabelle dei documenti, una riga vuota
vuol dire anche «non visibile a chi chiede»: la funzione non distingue il documento che non esiste da
quello fuori perimetro, e non lo deve distinguere.

---

### Test

* `db/pgtap/script/test-sorgente-documento-e-chiave-v1.sql` — la risoluzione per id e per uid, le due
  chiavi coerenti e incoerenti, la data di tipi diversi, i casi che danno la riga vuota.
* `db/pgtap/config/test-grammatica-catalogo-sorgenti-entita-v1.sql` — le colonne del numero e della
  data che il catalogo dichiara esistono nella tabella di ogni tipo: senza, la funzione risponderebbe vuoto.

---

### Note di migrazione

* 2026-11-06 — nasce come sede unica della risoluzione della provenienza, al posto dei join scritti a
  mano verso le tabelle dei documenti.
* 2026-12-21 — rende anche la data del documento.

---

{% include-markdown "signature-core.md" %}
