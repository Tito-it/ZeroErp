## 📘 Documentazione Concettuale – Funzione `script.fn_check_rinuncia_reversibile`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.resi_righe_rinunce](/dbzero/vendite/tabelle/resi_righe_rinunce) — le rinunce che la riapertura cancella
> * [vendite.resi_righe_accrediti](/dbzero/vendite/tabelle/resi_righe_accrediti) — le righe di ponte dell'accredito, che bloccano la riapertura
>
> Approfondimento viste:
>
> * [vendite.vw_resi_da_accreditare](/dbzero/vendite/views/vw_resi_da_accreditare) — la coda degli accrediti, da cui la riga esce quando è accreditata
>
> Approfondimento funzioni:
>
> * [vendite.fn_riapri_riconsegna_reso](/dbzero/vendite/funzioni/fn_riapri_riconsegna_reso) — il verbo che la chiama e rifiuta col primo motivo
> * [vendite.fn_annulla_accredito_riga_reso](/dbzero/vendite/funzioni/fn_annulla_accredito_riga_reso) — l'annullo dell'accredito, che riapre la strada
> * [script.fn_check_reso_annullabile](/dbzero/script/funzioni/fn_check_reso_annullabile) — l'annullo del reso, bloccato dallo stesso fatto

---

### 🎯 Scopo Principale

Elenca i motivi che impediscono di riaprire una rinuncia di ri-consegna di una riga di reso; se la rinuncia si può
riaprire, risponde con un elenco vuoto.

Riaprire una rinuncia vuol dire annullare la dichiarazione «questa merce non tornerà al cliente». La chiama il verbo
della riapertura, che rifiuta col primo motivo. La funzione non scrive e non solleva errori di dominio.

---

### I motivi, in ordine

| Ordine | `reason` | Codice | Quando |
| --- | --- | --- | --- |
| 1 | `RIGA_INESISTENTE` | `E_RESO_NOT_FOUND` | l'id passato non è una riga di reso |
| 2 | `ACCREDITO_ESEGUITO` | `E_RESO_RINUNCIA_ACCREDITO_ESEGUITO` | sulla riga è già stato registrato un accredito |

Ogni motivo porta i `valori` della frase: nessuno per il primo, il cui messaggio non ha segnaposti, e l'id della riga
per il secondo. Il verbo solleva il primo motivo con l'helper comune.

La riga inesistente è un motivo e non un'eccezione, per restare nel contratto delle check; riusa il codice del reso non
trovato invece di registrarne uno nuovo per un errore del chiamante. Quando c'è, la funzione risponde subito: è
l'identità della riga, non una sua condizione, e dire «già accreditata» a chi ha passato un id inventato lo manderebbe a
cercare un accredito che non esiste.

---

### ⚠️ La condizione è «accreditata», non «nota di credito emessa»

Basta che esista una riga di ponte dell'accredito: un accredito è fatto di più coppie, e una sola impegna già la quota.
La finestra pericolosa si apre al verbo dell'accredito, non all'emissione della nota di credito: fra l'accredito e la
fattura la quota è già impegnata e la riga è già uscita dalla coda degli accrediti. Aspettare l'emissione lascerebbe
scoperta la parte più lunga del giro.

---

### ⭐ Tre posti si riparano da soli, e si cambiano insieme

Questa check, `vendite.fn_annulla_accredito_riga_reso` e il motivo dell'accredito eseguito di
`script.fn_check_reso_annullabile`, da cui rifiuta l'annullo del reso, guardano lo stesso fatto: l'esistenza delle righe
di ponte. L'annullo dell'accredito le **cancella**, non le marca: annullato l'accredito, la rinuncia torna riapribile e
il reso torna annullabile, senza che nessuno dei due sappia niente di quella funzione.

⛔ È un pregio fragile: se un giorno l'annullo diventasse una marcatura invece di una cancellazione, questi controlli
continuerebbero a vedere la riga e vieterebbero per sempre una riapertura ormai lecita e un annullo ormai ammesso, in
silenzio, perché nessuno dei tre lati sarebbe sbagliato da solo. I tre posti si cambiano insieme.

---

### ⭐ Il punto d'innesto esiste prima del bisogno

La funzione è nata quando non vietava ancora niente: rispondeva sempre con l'elenco vuoto, e il verbo già sollevava il
primo motivo. Quando è arrivato l'accredito, il divieto è entrato qui e il verbo non è stato toccato. Una check che oggi
vieta poco non è codice morto: toglierla riporterebbe la regola a essere una nota in un commento che nessuno cerca.

---

### Chi legge la `reason_key`

Il verbo solleva il codice, e l'operatore legge il messaggio a catalogo, che è completo. Nessuna superficie oggi mostra
i motivi prima del tentativo: le chiavi tradotte ci sono, e serviranno il giorno in cui un'azione del reso li esporrà.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — riga di reso assente o non positiva.
* `E_RESO_NOT_FOUND`, `E_RESO_RINUNCIA_ACCREDITO_ESEGUITO` — non li solleva: sono i codici che porta nei motivi.

---

### Test

* `test-rinuncia-gate-accredito-v1.sql` — il divieto dopo l'accredito e il giro completo dell'auto-riparazione:
  accredito, riapertura rifiutata, annullo dell'accredito, riapertura ammessa.

---

### Note di migrazione

* 2026-07-26 — nasce con la chiusura definitiva della ri-consegna di un reso, senza ancora un divieto: il punto
  d'innesto per la nota di credito.
* 2026-08-19 — entra il motivo dell'accredito eseguito; il vincolo reciproco si estende all'annullo del reso.
* 2026-09-09 — i motivi portano i `valori`.
* 2026-12-12 — il controllo dell'annullo del reso passa nella sua check, `script.fn_check_reso_annullabile`.

---

{% include-markdown "signature-core.md" %}
