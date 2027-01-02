## 📘 Documentazione Concettuale – Funzione `vendite.fn_annulla_accredito_riga_reso`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.resi_righe_accrediti](/dbzero/vendite/tabelle/resi_righe_accrediti) — gli accrediti registrati, che cancella
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — le rettifiche, che annulla
> * [vendite.commesse_attivita_log](/dbzero/vendite/tabelle/commesse_attivita_log) — dove resta il motivo
> * [vendite.resi_righe](/dbzero/vendite/tabelle/resi_righe) — la riga di reso
>
> Approfondimento funzioni:
>
> * [vendite.fn_accredita_riga_reso](/dbzero/vendite/funzioni/fn_accredita_riga_reso) — il verbo di cui è lo specchio
> * [script.fn_check_accredito_annullabile](/dbzero/script/funzioni/fn_check_accredito_annullabile) — quando l'accredito si può annullare
> * [script.fn_check_rinuncia_reversibile](/dbzero/script/funzioni/fn_check_rinuncia_reversibile) — torna a dire sì dopo l'annullo
> * [script.fn_check_reso_annullabile](/dbzero/script/funzioni/fn_check_reso_annullabile) — torna a dire sì dopo l'annullo
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — il reso e l'accredito

---

### 🎯 Scopo Principale

Annulla l'accredito di una riga di reso: cancella ciò che era stato registrato come accreditato e porta ad annullate le rettifiche che ne erano nate in commessa.

È lo specchio di `vendite.fn_accredita_riga_reso`. Restituisce gli accrediti rimossi nella stessa forma in cui il verbo li aveva creati, così chi la chiama può dire che cosa ha disfatto.

---

### Tutto l'accredito, o niente

Un accredito può essere fatto di più rettifiche: una per componente su un kit, una per riga di fattura quando la quota ne tocca più d'una. L'unità è **l'accredito intero**: basta una rettifica che non si può più disfare per rifiutare tutto.

Un annullo a metà lascerebbe in coda un residuo che nessuno può più chiudere.

---

### ⛔ Non è l'annullo del documento

La nota di credito già generata si disfa col **reset del lotto**. Dopo un reset la rettifica c'è ancora, e la nota di credito rinasce al giro successivo.

Qui si torna **prima del verbo**: la riga del reso rientra nella coda degli accrediti, e nessun giro produce niente finché qualcuno non accredita di nuovo. Confondere le due cose è il modo per ritrovarsi la nota di credito che si voleva eliminare.

---

### Quando si può

Lo dice `script.fn_check_accredito_annullabile`, la stessa che spegne il pulsante: qui si solleva il suo primo motivo.

* Non c'è nessun accredito. «Mai accreditato» e «già annullato» sono lo stesso caso: l'annullo cancella, e non resta niente che li distingua.
* Qualche rettifica è fuori dal perimetro di chi agisce.
* Almeno una rettifica è già emessa, o è agganciata a una fattura o a un lotto in corso.

Dopo il reset di un lotto l'annullo torna possibile. La riga da fatturare resta, ma senza fattura e senza blocco: conta questo, non la sua esistenza.

---

### Il motivo è obbligatorio

L'annullo cancella, quindi il perché resta solo nel registro degli eventi della commessa (`ACCREDITO_ANNULLATO`). Ogni evento dice anche di quante parti era fatto l'accredito: senza, si leggerebbe che cosa è stato tolto ma non che era un'operazione sola.

---

### La rettifica si annulla, non si cancella

La riga in commessa resta, col suo importo e la sua storia, in stato di emissione `ANNULLATA`: nessuna strada la porta più in fattura. L'approvazione non si tocca: è un'altra informazione.

Se le righe toccate non sono quante erano attese la funzione si ferma e la transazione torna indietro (`E_ACCREDITO_ANNULLO_INCOMPLETO`).

---

### 🔒 Il lucchetto

Blocca la riga di reso prima di leggere l'insieme. È lo stesso appiglio che prende il controllo degli accrediti a ogni scrittura: annullo e accredito della stessa riga si mettono in fila.

---

### ⚠️ Cancella davvero, e altri due controlli ci contano

| Chi | Che cosa torna a permettere |
| --- | --- |
| `script.fn_check_rinuncia_reversibile` | riaprire la riconsegna chiusa |
| `script.fn_check_reso_annullabile` | annullare il reso |

Nessuno dei due sa niente di questa funzione: tornano a dire sì solo perché la riga **sparisce**.

⛔ Se un giorno l'annullo marcasse la riga invece di cancellarla, quei due controlli direbbero di no per sempre, in silenzio, e nessuno dei tre sarebbe sbagliato preso da solo. **I tre posti si cambiano insieme.**

---

### Il permesso lo controlla il backend

La funzione non ha un controllo suo, per scelta: resta usabile da un processo autorizzato. Nel database chiunque possa collegarsi la può eseguire, e sotto vale solo il perimetro delle tabelle. (RE-3)

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — riga di reso mancante o non valida.
* `E_ACCREDITO_MOTIVO_OBBLIGATORIO` — motivo vuoto.
* `E_VALORE_MANCANTE` — la riga di reso non c'è, o non si vede.
* `E_ACCREDITO_NON_TROVATO` — nessun accredito da annullare.
* `E_ACCREDITO_ANNULLO_NON_AMMESSO` — almeno una rettifica è già emessa o agganciata.
* `E_ACCREDITO_ANNULLO_INCOMPLETO` — rettifiche fuori dal perimetro, o meno righe toccate di quelle attese.

---

### Test

* `db/pgtap/vendite/test-annulla-accredito-riga-reso-v1.sql` — i rifiuti, il tutto o niente, la coda che risale, il motivo nel registro, il percorso con emissione e reset.
* `db/pgtap/vendite/test-rinuncia-gate-accredito-v1.sql` — dopo l'annullo la rinuncia si riapre.
* `db/pgtap/vendite/test-annulla-reso-gate-accredito-v1.sql` — dopo l'annullo il reso si annulla.
* `db/pgtap/vendite/test-accredita-riga-spezzata-plafond-v1.sql` — l'annullo toglie le due parti di una riga spezzata dal plafond.

---

### Note di migrazione

* 2026-08-18 — nasce con la nota di credito dei resi.
* 2026-08-25 — le condizioni passano a `script.fn_check_accredito_annullabile`, letta anche dal pulsante.

---

{% include-markdown "signature-core.md" %}
