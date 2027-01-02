## 📘 Documentazione Concettuale – Tabella `vendite.correzioni_fatture_attivita`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.correzioni_fatture](/dbzero/vendite/tabelle/correzioni_fatture) — la correzione a cui la riserva appartiene
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — le attività riservate
>
> Approfondimento viste:
>
> * [vendite.vw_commesse_attivita_emittibilita](/dbzero/vendite/views/vw_commesse_attivita_emittibilita) — dove la riserva trattiene le attività
>
> Approfondimento funzioni:
>
> * [vendite.fn_apri_correzione_fattura](/dbzero/vendite/funzioni/fn_apri_correzione_fattura) — scrive le attività che stavano sulla fattura
> * [vendite.fn_correzione_riprendi_attivita](/dbzero/vendite/funzioni/fn_correzione_riprendi_attivita) — aggiunge quelle nuove
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — «Correggere una fattura numerata, tenendo numero e data»

---

### 🎯 Scopo Principale

Dice quali attività di commessa appartengono a una fattura in correzione: è la riserva che impedisce agli altri lotti di
prenderle.

---

### ⭐ Perché serve una riserva

Aprendo la correzione la fattura si svuota, e le sue attività tornano modificabili: bisogna poterle correggere. Ma
un'attività libera è anche un'attività che il prossimo lotto fattura. Senza la riserva finirebbe su un'altra fattura, e
quella in correzione non la ritroverebbe.

Finché la correzione è aperta restano trattenute le attività elencate qui **e** le altre dello stesso documento che non
superano la sua competenza: chi aggiunge una riga all'ordine mentre corregge vuole che finisca lì. La riserva cade da
sola quando la correzione si chiude, senza toccare queste righe.

---

### Quando ci entra un'attività

* **All'apertura**: quelle che stavano sulle righe della fattura.
* **Alla ripresa**: le nuove dello stesso documento che la fattura rigenerata si porta dietro. Da lì la chiusura pretende
  di trovarle sulle righe, come le prime.

Una stessa attività compare una volta sola per correzione. Accanto c'è la chiave del documento da cui veniva quando è
entrata.

---

### Chi la scrive, e chi la vede

La scrivono i due verbi; l'applicazione la legge soltanto. La vede chi vede la sua correzione.

Se l'attività si cancella, la sua riserva cade con lei: non c'è più niente da riservare. Che cosa c'era sulla fattura
resta comunque nella traccia della correzione.

---

### Test

* `db/pgtap/vendite/test-correzione-fattura-v1.sql` — le attività riservate all'apertura, trattenute agli altri lotti, e
  quelle aggiunte alla ripresa.

---

{% include-markdown "signature-core.md" %}
