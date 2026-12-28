## 📘 Documentazione Concettuale – Funzione `script.fn_check_fattura_correggibile`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la fattura che si giudica
> * [vendite.correzioni_fatture](/dbzero/vendite/tabelle/correzioni_fatture) — la traccia: una correzione già aperta ferma la seconda
> * [vendite.fatture_sdi](/dbzero/vendite/tabelle/fatture_sdi) — i tentativi di invio, da cui si legge l'ultimo
> * [vendite.tipi_legami_fattura](/dbzero/vendite/tabelle/tipi_legami_fattura) — il vocabolario dei legami, con quelli che fermano
>
> Approfondimento funzioni:
>
> * [vendite.fn_apri_correzione_fattura](/dbzero/vendite/funzioni/fn_apri_correzione_fattura) — il verbo che apre la correzione e solleva il primo motivo
> * [vendite.fn_fattura_precede](/dbzero/vendite/funzioni/fn_fattura_precede) — quale di due fatture viene prima
> * [vendite.fn_check_fondo_cancellabile](/dbzero/vendite/funzioni/fn_check_fondo_cancellabile) — il giudizio su un fondo ricevuto
> * [script.fn_motivo_fatture_legami_fermano](/dbzero/script/funzioni/fn_motivo_fatture_legami_fermano) — il motivo dei legami
>
> Guide:
>
> * [Fatturazione (processo end-to-end)](/guide/fatturazione#correggere-una-fattura-numerata-tenendo-numero-e-data) — le tre fasi della correzione, e quando si usa al posto del recupero
> * [I legami della fattura e i passaggi fra documenti](/guide/legami-della-fattura) — i legami e chi li scioglie

---

### 🎯 Scopo Principale

Dice che cosa ferma la correzione di una fattura numerata, quella che tiene numero e data: rende l'elenco dei motivi, vuoto quando la fattura si può correggere.

Non scrive niente e non apre niente. La leggono il verbo che apre la correzione e il backend, per la fattura a video:
chi guarda e chi agisce hanno la stessa risposta.

---

### Tre motivi parlano da soli

Quando la domanda non ha senso, il motivo è uno e gli altri non si cercano:

* la fattura **non si legge**: non esiste, o chi chiede non la vede. Gli altri controlli cercano righe, e di una fattura
  invisibile non ne troverebbero: sembrerebbe libera;
* la fattura **non ha un numero**: è una bozza, e non c'è niente da tenere;
* una **correzione è già aperta**.

---

### Gli altri si sommano

* **Lo stato.** Dev'essere congelato, di quelli che il lotto governa, e la fattura dev'essere in un lotto. Restano fuori la fattura
  numerata a metà di un passo e quella registrata in contabilità.
* **Lo SDI.** L'ultimo tentativo dev'essere ancora da inviare o scartato. La regola è per esclusione: uno stato aggiunto
  al vocabolario ferma, finché qualcuno non decide che cosa vuol dire.
* **Una fattura successiva.** Lo stesso cliente ha già, nello stesso registro, una fattura numerata che viene dopo: questa
  è chiusa, e si rettifica con una nota di credito.
* **Un fondo ricevuto già contabilizzato.** Lo svuotamento della fattura non lo toglierebbe.
* **I legami.** Un incasso, una distinta, un riporto, una nota di credito, un fondo dato a un'altra fattura. Quali
  fermano lo dice il vocabolario, con la regola del recupero dei numeri.

---

### ⭐ La scartata è la sola eccezione alla successiva

Per lo SDI una fattura scartata non è emessa: si rimanda con lo stesso numero, anche se il cliente ne ha già una dopo.
L'eccezione dura finché il tentativo nuovo non parte. Per questo conta l'ultimo tentativo **partito**, non quello
ancora da inviare.

---

### ⚠️ Che cosa non dice

Non giudica il permesso: chi può correggere lo chiede il verbo che apre. E la risposta vale per il momento in cui si
chiede: la gara con una numerazione in corso la risolve il verbo, che prende la fila della sequenza.

---

### Codici errore

I motivi portano questi codici, che il verbo solleva:

| Codice | Quando |
| --- | --- |
| `E_FATTURA_NON_TROVATA` | la fattura non si legge |
| `E_CORREZIONE_FATTURA_SENZA_NUMERO` | è una bozza |
| `E_CORREZIONE_GIA_APERTA` | una correzione è già aperta |
| `E_CORREZIONE_STATO_NON_AMMESSO` | lo stato non è congelato o non è del ciclo del lotto |
| `E_CORREZIONE_FATTURA_INVIATA_SDI` | l'ultimo tentativo è in viaggio o arrivato |
| `E_CORREZIONE_ESISTE_SUCCESSIVA` | il cliente ha una fattura numerata successiva |
| `E_CORREZIONE_FONDO_CONTABILIZZATO` | un fondo ricevuto è già contabilizzato |
| `E_FATTURE_LEGAMI_FERMANO` | un legame che il recupero non scioglie |

La funzione solleva solo `E_VENDITE_CHIAMATA_NON_VALIDA`, quando l'id della fattura manca o non è positivo.

---

### Test

* `db/pgtap/vendite/test-correzione-fattura-v1.sql` — la correzione per intero, dall'apertura alla chiusura.
* `db/pgtap/vendite/test-correzione-blocchi-v1.sql` — che cosa chiude una fattura numerata, e l'eccezione della scartata.

---

{% include-markdown "signature-core.md" %}
