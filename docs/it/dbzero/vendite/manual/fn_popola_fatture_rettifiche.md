## 📘 Documentazione Concettuale – Funzione `vendite.fn_popola_fatture_rettifiche`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_rettifiche](/dbzero/vendite/tabelle/fatture_rettifiche) — il legame fra documenti, che qui si scrive
> * [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe) — il legame di riga, da cui si ricava
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — lo storno di un canone, che nomina il pezzo stornato
> * [config.nature_doc_fiscale](/dbzero/config/tabelle/nature_doc_fiscale) — la natura «nota di credito»
>
> Approfondimento funzioni:
>
> * [vendite.fn_accredita_riga_reso](/dbzero/vendite/funzioni/fn_accredita_riga_reso) — l'accredito di un reso, da cui nascono le righe che rettificano
> * [vendite.fn_lotto_natura_dal_segno](/dbzero/vendite/funzioni/fn_lotto_natura_dal_segno) — la nota di credito che nasce da uno storno
> * [vendite.fn_chiudi_correzione_fattura](/dbzero/vendite/funzioni/fn_chiudi_correzione_fattura) — la chiusura di una correzione, che la richiama
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — la nota di credito, il documento che torna indietro

---

### 🎯 Scopo Principale

Scrive in `vendite.fatture_rettifiche` quali fatture corregge un documento, ricavandolo da ciò che le sue righe già dicono.
Restituisce quante coppie ha **aggiunto**: zero su un documento già fatto è un successo, non un errore.

---

### ⭐ Le righe sono il fatto, la tabella è l'indice

Il legame fra documenti è quello fra righe (`fatture_righe.riga_rettificata_id`), senza i doppioni. Così non ci sono due verità: ce
n'è una, e una sua proiezione che si può **ricostruire in qualunque momento**.

---

### Lo storno di un canone: il legame passa dalle attività

Le righe che stornano un canone restano normali: non rettificano una riga, perché quelle prendono prezzo e IVA dalla riga
rettificata. Sulla **nota di credito** le fatture si trovano allora per un'altra strada:

```text
la riga della nota → la sua attività di commessa, lo storno
                   → il pezzo di canone che storna (nel meta dello storno)
                   → la sua attività fatturabile → la sua riga → la fattura da citare
```

Un pezzo non ancora fatturato non dà niente da citare: lo storno si è compensato nella stessa fattura.

---

### ⭐ Perché una funzione e non un trigger

Un trigger sulle righe girerebbe **dentro la transazione che le genera**, il punto più caldo del giro di fatturazione, una volta per ogni
riga scritta.

E la proiezione **non ha bisogno di essere immediata**: serve a chi *legge* il documento, non a chi lo scrive. La chiedono il giro di
fatturazione, dopo la numerazione, e la chiusura di una correzione.

---

### A cosa serve davvero

La fattura elettronica di una nota di credito vuole **numero e data del documento rettificato**. Senza questo legame chi la costruisce
dovrebbe risalire riga per riga e togliere i doppioni da solo, cioè rifare qui il lavoro in un posto dove un errore diventa **un file
trasmesso**.

---

### Garanzie

* **Si può ripetere** quante volte si vuole: una coppia già presente non si riscrive.
* **Una fattura non rettifica se stessa**: quella coppia la esclude la funzione, perché nessun vincolo della tabella la vieterebbe.
* ⛔ **Non cancella mai.** Se una riga di nota di credito sparisse la coppia resterebbe. È voluto: **una proiezione che cancella diventa un
  secondo scrittore**, ed è lì che nascono due verità. Le coppie se ne vanno con uno dei due documenti, o quando una fattura si svuota.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — la fattura manca o non è positiva.

---

### Test

* `db/pgtap/vendite/test-lotto-natura-dal-segno-v1.sql` — la nota nata da uno storno cita la fattura del pezzo, e rilanciare la funzione
  non aggiunge niente.

---

### Note di migrazione

* 2026-08-18 — nasce: la tabella esisteva, e nessuno la scriveva (brief-design-note-credito-resi).
* 2026-10-31 — si aggiunge la strada dello storno di canone (brief-db-contratto-righe-periodiche-in-commessa).

---

{% include-markdown "signature-core.md" %}
