## 📘 Documentazione Concettuale – Tabella `vendite.fatture_rettifiche`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — i due documenti del legame
> * [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe) — il legame di riga, da cui questo si ricava
>
> Approfondimento funzioni:
>
> * [vendite.fn_popola_fatture_rettifiche](/dbzero/vendite/funzioni/fn_popola_fatture_rettifiche) — la funzione che la scrive
> * [vendite.fn_lotto_natura_dal_segno](/dbzero/vendite/funzioni/fn_lotto_natura_dal_segno) — la nota di credito che nasce da uno storno
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — la nota di credito, il documento che torna indietro
> * [Legami della fattura](/guide/legami-della-fattura) — che cosa ferma chi tocca una fattura

---

### 🎯 Scopo Principale

`vendite.fatture_rettifiche` dice quali fatture corregge una nota di credito: una riga per ogni coppia
di documenti.

Una nota può correggere più fatture, e una fattura può avere più note. `fattura_id` è il documento che
corregge, `rettificata_id` quello corretto. La tabella non porta importi: stanno nelle righe della nota.

---

### ⭐ È un indice, non il fatto

Il fatto è il legame di riga, `fatture_righe.riga_rettificata_id`. Questa tabella ne è la proiezione fra
documenti, e si può ricostruire dalle righe in ogni momento. Serve a chi legge il documento: i passaggi, e
i dati delle fatture collegate che la nota di credito deve citare.

La nota nata dallo storno di un canone è l'eccezione: le sue righe non citano una riga di fattura. Le
fatture si trovano risalendo dallo storno al periodo addebitato.

---

### ⚠️ Prima della numerazione è vuota

La scrive il giro di fatturazione, dopo la numerazione, e la riscrive la chiusura di una correzione. Chi ha bisogno del legame prima legge le righe.

---

### Chi la scrive e chi la cancella

* La scrive solo `vendite.fn_popola_fatture_rettifiche`. Rilanciarla non crea doppioni: la coppia è unica.
* La funzione non toglie mai una coppia. Il legame se ne va con uno dei due documenti (le due chiavi
  cancellano in cascata), o quando una fattura si svuota per il recupero del numero o per la correzione.

---

### Chi la vede

È sotto RLS, con lo stesso perimetro della fattura: l'operatore vede i legami delle sue aziende, il cliente
quelli delle sue fatture.

---

### ⚠️ Che cosa oggi non copre

* **Una fattura che corregge se stessa** non la ferma un vincolo: la esclude la funzione che scrive.

---

### Test

* `db/pgtap/vendite/test-lotto-natura-dal-segno-v1.sql` — la nota nata da uno storno cita la fattura del
  periodo, e rilanciare la funzione non aggiunge niente.
* `db/pgtap/vendite/test-pipeline-definitiva-numerazione-stampa-v1.sql` — il legame si scrive fra la
  numerazione e la stampa.
* `db/pgtap/rls/test-rls-fatture-residuo.sql` — il perimetro dell'operatore.

---

{% include-markdown "signature-core.md" %}
