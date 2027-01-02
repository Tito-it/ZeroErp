## 📘 Documentazione Concettuale – Funzione `vendite.fn_dichiara_lotto_inviato`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti_fatture](/dbzero/vendite/tabelle/fatturazione_lotti_fatture) — le fatture del lotto, fra cui il verbo sceglie
> * [vendite.fatture_sdi](/dbzero/vendite/tabelle/fatture_sdi) — i tentativi di invio, dove resta la dichiarazione
>
> Approfondimento funzioni:
>
> * [vendite.fn_dichiara_fatture_inviate](/dbzero/vendite/funzioni/fn_dichiara_fatture_inviate) — il verbo delle fatture, l'unico che scrive
> * [script.fn_check_lotto_dichiarabile_inviato](/dbzero/script/funzioni/fn_check_lotto_dichiarabile_inviato) — che cosa ferma il gesto sul lotto
> * [script.fn_check_fattura_dichiarabile_inviata](/dbzero/script/funzioni/fn_check_fattura_dichiarabile_inviata) — il giudizio su una fattura
> * [script.fn_guard_azione](/dbzero/script/funzioni/fn_guard_azione) — il permesso
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — «Dichiarare inviata una fattura», da sola e dal lotto

---

### 🎯 Scopo Principale

L'operatore dichiara inviate, in un gesto solo, le fatture di un lotto che si possono ancora dichiarare: documenti usciti
dall'azienda per una strada che il programma non vede.

---

### ⭐ Quali fatture lo sceglie il verbo

Chi chiama indica il lotto, non le fatture. Il verbo prende quelle a cui la regola della fattura non oppone nessun motivo:

* **le già inviate si saltano.** «Già inviata» è lo stato a cui il gesto vuole arrivare: sul lotto non è un rifiuto. Così il
  lotto si dichiara anche dopo che una sua fattura è stata dichiarata da sola, o è partita verso lo SDI;
* **ogni altro motivo ferma il lotto intero**: una fattura senza numero, in correzione, scartata, con un invio in corso. Esce
  il motivo di quella fattura, con la sua frase;
* **se non resta niente da dichiarare**, perché il lotto è vuoto o le fatture sono già tutte inviate, il gesto è rifiutato.

La regola sta in `script.fn_check_lotto_dichiarabile_inviato`, la stessa che accende o spegne il pulsante.

---

### Tutte o nessuna

La scrittura è di `vendite.fn_dichiara_fatture_inviate`, chiamato una volta con le fatture scelte: il tentativo di invio, la
traccia che è una dichiarazione a mano, di chi e quando, e tutto ciò che ne segue. Se una sola non passa, non ne passa
nessuna.

Il verbo rende una riga per ogni fattura dichiarata. ⚠️ **Non tocca lo stato del lotto.**

---

### Chi può, e in che ordine si controlla

Gira come proprietario, per leggere le fatture del lotto per conto di chi ha l'azione. Perciò i controlli li fa lui, in
quest'ordine:

1. il permesso, l'azione `dichiara_fatture_inviate`;
2. il perimetro sul lotto: il lotto di un'altra azienda risponde come quello che non c'è, prima di dire qualunque cosa sul suo
   contenuto;
3. i lucchetti sulle fatture del lotto, in ordine di id, come il verbo delle fatture e il recupero dei numeri: chi arriva
   secondo aspetta e rilegge. Da qui il giudizio non cambia più;
4. il motivo del lotto.

Il perimetro su ogni singola fattura lo controlla poi il verbo delle fatture.

---

### ⚠️ Che cosa oggi non copre

* La porta del recupero dei numeri la spegne il verbo delle fatture. La GUC del reset del lotto non la spegne nessuno dei due: se
  chi chiama la porta accesa, resta accesa mentre i verbi scrivono da proprietario (LO-1).

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — lotto nullo o non positivo.
* `E_PERMESSO_NEGATO` — manca l'azione.
* `E_LOTTO_NON_TROVATO` — il lotto non c'è, o è fuori dal perimetro.
* `E_LOTTO_NIENTE_DA_DICHIARARE_INVIATO` — non resta niente da dichiarare.
* I motivi della fattura: `E_DICHIARA_INVIATA_SENZA_NUMERO`, `E_DICHIARA_INVIATA_IN_CORREZIONE`,
  `E_DICHIARA_INVIATA_SCARTATA`, `E_DICHIARA_INVIATA_INVIO_IN_CORSO`.

---

### Test

* `db/pgtap/vendite/test-dichiara-lotto-inviato-v1.sql` — la scelta delle fatture, le già inviate saltate, i motivi che
  fermano il lotto, permesso e perimetro, il pulsante che dice la stessa cosa del verbo.

---

{% include-markdown "signature-core.md" %}
