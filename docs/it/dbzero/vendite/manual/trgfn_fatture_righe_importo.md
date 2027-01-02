## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_fatture_righe_importo`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe) — la tabella su cui è montato
>
> Approfondimento funzioni:
>
> * [script.fn_imponibile_riga](/dbzero/script/funzioni/fn_imponibile_riga) — l'imponibile pieno: quantità per prezzo, meno lo sconto
> * [script.fn_arrotonda_importo](/dbzero/script/funzioni/fn_arrotonda_importo) — l'arrotondamento
> * [vendite.fn_ricalcola_totali_fattura](/dbzero/vendite/funzioni/fn_ricalcola_totali_fattura) — l'arrotondamento configurabile, sul solo totale a pagare

---

### 🎯 Scopo Principale

Calcola l'importo di ogni riga di fattura, a ogni scrittura: l'importo esiste sempre ed è coerente con quantità, prezzo e sconto della riga
stessa.

---

### ⭐ Sempre ai centesimi

L'importo è a due decimali, col metodo `HALF_UP`. Né i parametri dell'azienda né le regole dell'articolo li cambiano. L'arrotondamento
configurabile vale solo sul **totale a pagare**, dove lo scarto si riporta sulla fattura successiva: su una riga i centesimi tolti
uscirebbero dall'imponibile, e nessun riporto li vedrebbe.

La riga non legge la configurazione, quindi non rifiuta una fattura senza utility: la ferma il ricalcolo dei totali.

---

### ⚠️ Un valore passato da fuori sparisce in silenzio

Chi scrive la riga non decide l'importo: un valore passato dall'esterno viene sovrascritto, senza un errore. Il risultato è giusto, ma
nessuno segnala che qualcuno ha provato a imporlo. Un test lo compensa: verifica che un valore imposto non sopravviva, e tiene oneste le
fixture.

---

### Perché un trigger e non una colonna generata

Una colonna generata la calcola il motore e non si può disabilitare: sarebbe il presidio più forte. Può usare però solo dati della propria
riga, e quando il trigger è nato i decimali venivano da fuori. Oggi sono fissi e quel limite non c'è più; il trigger resta, perché fa lo
stesso lavoro per **ogni** scrittore.

---

### Che cosa non fa

**Non tocca la quantità.** Arriva già pronta da chi scrive la riga, ed è la somma **esatta** delle attività che la riga aggrega. Arrotondare
la somma perderebbe precisione dove nessuno la cerca.

---

### Viene dopo il congelamento

Il guard di congelamento scatta prima: un'operazione respinta non arriva mai al calcolo. Il trattamento IVA della riga si deriva dopo, in
un altro trigger, e non dipende dall'importo.

---

### Test

* `db/pgtap/vendite/test-fatture-righe-importo-e-kit-v1.sql` — l'importo calcolato, e il valore imposto che non sopravvive.
* `db/pgtap/script/test-fn-imponibile-riga-v1.sql` — la formula dell'imponibile pieno.

---

### Note di migrazione

* 2026-07-28 — nasce il calcolo. La colonna esisteva da sempre e nessuno la scriveva: il ricalcolo dei riepiloghi trasformava il vuoto in
  zero, e le fatture uscivano a 0,00 €. La prima versione era una colonna generata, sostituita dal trigger.
* 2026-09-28 — l'imponibile pieno viene da `script.fn_imponibile_riga`.
* 2026-12-26 — l'importo è sempre ai centesimi. Dal 21 ottobre i decimali venivano dalla regola dell'articolo o dai parametri
  dell'azienda per l'utility: con un'azienda a zero decimali 1000,33 diventava 1000.

---

{% include-markdown "signature-core.md" %}
