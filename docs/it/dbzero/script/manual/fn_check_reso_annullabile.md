## 📘 Documentazione Concettuale – Funzione `script.fn_check_reso_annullabile`

> **Ultimo aggiornamento**: 22 dicembre 2026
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
> * [script.fn_check_ordine_annullabile](/dbzero/script/funzioni/fn_check_ordine_annullabile) — la gemella sull'ordine
> * [script.fn_check_preventivo_annullabile](/dbzero/script/funzioni/fn_check_preventivo_annullabile) — la gemella sul preventivo
>
> Guide:
>
> * [Gestione del magazzino](/guide/gestione-magazzino) — i carichi del reso e il loro storno

---

### 🎯 Scopo Principale

Elenca, in ordine, i motivi che impediscono di annullare un reso; se si può, risponde con un elenco vuoto.

Il verbo e il pulsante la leggono tutti e due: il pulsante «Annulla» si spegne col primo motivo, il verbo lo solleva.
Così un reso ri-spedito o con la merce già ripartita non viene rifiutato al clic col pulsante acceso.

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

### ⚠️ L'accredito si guarda per esistenza

Il secondo motivo guarda se la riga del reso ha ancora un legame con un accredito, non lo stato delle rettifiche. Si
scioglie da solo perché l'annullo dell'accredito cancella quel legame: se diventasse uno spegnimento, il reso non si
potrebbe più annullare, in silenzio. La stessa regola vive nella check della rinuncia reversibile e nell'annullo
dell'accredito della riga di reso: i tre posti si cambiano insieme.

---

### ⭐ La merce si giudica sui movimenti del reso

Lo storno esce dalle stesse posizioni dei carichi. La funzione somma per posizione (magazzino,
articolo, lotto, seriale, ubicazione) i movimenti del reso, storni già fatti compresi, e chiede
per ognuna se la posizione ha **adesso** almeno quella merce: la domanda è quella che la
primitiva fa a uno storno, il fisico **senza i blocchi**. Si ferma alla prima posizione che non
regge: la frase parla di una.

Il motivo ha il codice suo, perché la frase parla dell'annullo, e riempie i segnaposto coi valori della primitiva
(articolo, magazzino, pezzi presenti, pezzi da togliere). Nel dettaglio, accanto a quello della primitiva, stanno il
reso, il magazzino, l'articolo, il codice della primitiva (`causa`) e la sua ragione con la chiave (`riga_reason`,
`riga_reason_key`). Il vestito lo mette [script.fn_motivo_delegato](/dbzero/script/funzioni/fn_motivo_delegato).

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

* 2026-12-12 — nasce per riunire i motivi dell'annullo: prima il verbo controllava da sé ri-spedizioni e accrediti, e
  il pulsante guardava solo gli accrediti. Entra il motivo della merce.
* 2026-12-22 — il motivo della merce prende il vestito da `script.fn_motivo_delegato`, e il dettaglio porta anche la
  ragione della primitiva.

---

{% include-markdown "signature-core.md" %}
