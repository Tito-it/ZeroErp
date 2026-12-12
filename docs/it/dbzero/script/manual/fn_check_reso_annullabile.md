## 📘 Documentazione Concettuale – Funzione `script.fn_check_reso_annullabile`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.resi](/dbzero/vendite/tabelle/resi) — il documento di cui si chiede l'annullo
> * [vendite.resi_righe_riconsegne](/dbzero/vendite/tabelle/resi_righe_riconsegne) — la ri-spedizione, primo motivo
> * [vendite.resi_righe_accrediti](/dbzero/vendite/tabelle/resi_righe_accrediti) — l'accredito, secondo motivo
> * [magazzino.movimenti](/dbzero/magazzino/tabelle/movimenti) — i carichi del reso, terzo motivo
>
> Approfondimento funzioni:
>
> * [vendite.fn_annulla_reso](/dbzero/vendite/funzioni/fn_annulla_reso) — il verbo che ne **solleva** il primo motivo
> * [script.fn_available_actions_reso](/dbzero/script/funzioni/fn_available_actions_reso) — la capability che **spegne** «Annulla» con lo stesso motivo
> * [script.fn_check_disponibilita_uscita](/dbzero/script/funzioni/fn_check_disponibilita_uscita) — la domanda sulla merce, la stessa che la primitiva fa a uno storno
> * [magazzino.fn_storna_movimenti_sorgente](/dbzero/magazzino/funzioni/fn_storna_movimenti_sorgente) — lo storno che il verbo scrive
> * le gemelle: [script.fn_check_ordine_annullabile](/dbzero/script/funzioni/fn_check_ordine_annullabile), [script.fn_check_preventivo_annullabile](/dbzero/script/funzioni/fn_check_preventivo_annullabile)

---

### 🎯 Scopo Principale

Elenca i motivi, **ordinati**, che impediscono di **annullare** un reso. Risponde `[]` quando
si può. Il verbo e il pulsante la leggono tutti e due: il pulsante «Annulla» si spegne col primo
motivo, il verbo lo solleva. Prima di questa funzione il pulsante guardava solo gli accrediti, e
il reso ri-spedito o con la merce già ripartita veniva rifiutato al clic, col pulsante acceso.

---

### I motivi, nell'ordine che è il contratto

| # | `reason` | Quando | `codice` | `valori` |
| --- | --- | --- | --- | --- |
| 1 | `RESO_RISPEDITO` | una riga ha una ri-spedizione: lo storno di una ri-spedizione emessa è fuori perimetro | `E_RESO_ANNULLO_CON_RICONSEGNE` | — |
| 2 | `RESO_CON_ACCREDITI` | una riga ha un accredito: si annulla prima l'accredito | `E_RESO_ANNULLO_CON_ACCREDITO` | — |
| 3 | `RESO_MERCE_USCITA` | la merce che il reso ha caricato non è più tutta dove l'ha messa | `E_RESO_ANNULLO_MERCE_USCITA` | articolo, magazzino, pezzi presenti, pezzi che l'annullo toglierebbe |

Le `reason_key` sono `vendite.reso.annulla_reason.{rispedito, con_accrediti, merce_uscita}`.

Tutti e tre sono stati che **cambiano** (si annulla l'accredito, si riporta la merce): il
pulsante resta a video, grigio, col motivo, e l'array intero va in `reasons`. Lo stato e il
permesso non sono qui: li dicono la matrice dei passaggi e il verbo.

---

### ⭐ La merce si giudica sui movimenti del reso

Lo storno esce dalle stesse posizioni dei carichi. La funzione somma per posizione (magazzino,
articolo, lotto, seriale, ubicazione) i movimenti del reso, storni già fatti compresi, e chiede
per ognuna se la posizione ha **adesso** almeno quella merce: la domanda è quella che la
primitiva fa a uno storno, il fisico **senza i blocchi**. Si ferma alla prima posizione che non
regge: la frase parla di una.

* **Un reso senza carichi** (in bozza, o di articoli non gestiti a magazzino) non ha motivi di
  merce: si annulla anche a magazzino ritirato.
* **Il ritiro non è un motivo a sé.** Un magazzino si ritira solo vuoto: se un reso coi carichi
  lo trova ritirato, la sua merce è già ripartita, e il motivo è la merce.
* **Il registro chiuso da un inventario non è un motivo.** Lo storno è datato adesso, e un
  inventario si registra solo a giorno finito.

---

### ⚠️ Gira con i permessi di chi la chiama

`STABLE` e `SECURITY INVOKER`, eseguibile dall'applicazione come le gemelle. Dal pulsante gira
sotto la sicurezza di riga dell'operatore; dal verbo, che è `SECURITY DEFINER`, da proprietario.
Un reso che non si legge solleva `E_RESO_NOT_FOUND`, mai `[]`: «si può annullare» detto di una
cosa che non si vede sarebbe falso.

---

### Codici errore

* `E_RESO_ANNULLO_CON_RICONSEGNE`, `E_RESO_ANNULLO_CON_ACCREDITO`, `E_RESO_ANNULLO_MERCE_USCITA` —
  i tre motivi, nell'array; li solleva il verbo.
* `E_VENDITE_CHIAMATA_NON_VALIDA` — il reso manca o non è un identificativo valido (sollevato).
* `E_RESO_NOT_FOUND` — il reso non si legge (sollevato).

---

### Test

* `db/pgtap/vendite/test-check-reso-annullabile-v1.sql` — la merce ripartita: la check, il
  pulsante e il verbo; la merce che torna; il magazzino ritirato, col reso coi carichi e con
  quello senza.
* `db/pgtap/vendite/test-annulla-reso-gate-accredito-v1.sql` — l'accredito, dal verbo e dal
  pulsante.
* `db/pgtap/script/test-rubinetto-primo-motivo-v1.sql` — il verbo fra chi solleva il primo motivo.

---

### Note di migrazione

* 2026-12-12 — nasce con `brief-db-revisione-magazzino` (Q25 (c)): i due `EXISTS` del verbo e
  quello della capability si ritirano, e entra il motivo della merce.

---

{% include-markdown "signature-core.md" %}
