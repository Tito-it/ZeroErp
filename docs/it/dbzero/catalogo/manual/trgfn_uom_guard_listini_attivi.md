## 📘 Documentazione Concettuale – Funzione `catalogo.trgfn_uom_guard_listini_attivi`

> **Ultimo aggiornamento**: 26 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [vendite.fn_listini_attivi_uom_non_convertibili](/dbzero/vendite/funzioni/fn_listini_attivi_uom_non_convertibili) — i prezzi che resterebbero scoperti
> * [catalogo.trgfn_uom_guard_storia](/dbzero/catalogo/funzioni/trgfn_uom_guard_storia) — la storia della stessa riga
> * [vendite.trgfn_listini_righe_guard_uom_periodo](/dbzero/vendite/funzioni/trgfn_listini_righe_guard_uom_periodo) — la stessa regola, dal lato della riga

---

### 🎯 Scopo Principale

Una mappatura o una conversione generale **non si chiude, non si spegne e non si toglie** se lascia
un prezzo di una versione di listino attivata e non ancora finita in un'unità che, in un giorno del
periodo, non si converte più.

---

### Il terzo lato

La regola «l'unità vale per tutto il periodo della versione» si rompe da tre lati: la riga scritta,
il periodo allungato, il catalogo che cambia sotto. Questo è il terzo. Tid ha scelto il rifiuto: la
riga di listino non ha un periodo suo, e «sistemarla» vorrebbe dire chiudere la versione intera.
Il rimedio è chiudere prima quelle versioni.

---

### A fine transazione

È un constraint trigger differito: «chiudi e inserisci» chiude la riga vecchia e apre la nuova, e
un giudizio immediato rifiuterebbe la chiusura prima che la nuova esista. Contano solo le versioni
attivate e non finite: una bozza la ferma l'attivazione, una finita la ferma la riapertura.

---

### Le altre aziende

Il catalogo è di tutte le aziende, i listini no. Il messaggio conta i soli prezzi di listini che chi
agisce vede, e il primo giorno è il loro. Quando restano scoperti solo prezzi di altre aziende la
chiusura si ferma lo stesso, e il motivo passa da [script.fn_motivo_fuori_perimetro](/dbzero/script/funzioni/fn_motivo_fuori_perimetro):
un operatore legge `E_MODIFICA_RISERVATA_AMMINISTRATORE`.

---

### Test

* `db/pgtap/vendite/test-listino-uom-periodo-v1.sql` — chiusura di una mappatura e di una conversione, «chiudi e inserisci» differito, un listino di un'altra azienda, una mappatura usata solo da una bozza.

---

### Note di migrazione

* 2026-11-10 — nasce (brief-db-revisione-catalogo, giro 2-bis).
* 2026-12-26 — i prezzi di altre aziende non si contano più nel messaggio.

---

{% include-markdown "signature-core.md" %}
