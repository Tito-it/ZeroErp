## 📘 Documentazione Concettuale – Funzione `vendite.fn_versioni_listino_da_chiudere`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) — le versioni dello stesso listino
>
> Approfondimento funzioni:
>
> * [vendite.fn_attiva_versione_listino](/dbzero/vendite/funzioni/fn_attiva_versione_listino) — il verbo che le chiude
> * [script.fn_validita_finita](/dbzero/script/funzioni/fn_validita_finita) — quando una fine è passata
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — l'attivazione di una versione

---

### 🎯 Scopo Principale

Elenca le versioni che l'attivazione di una versione di listino chiuderebbe, con la fine che prenderebbero.

---

### ⭐ Quello che si mostra è quello che si fa

La leggono il verbo dell'attivazione, per chiuderle, e il backend, per l'anteprima del dialogo di conferma. Con due regole, il dialogo potrebbe
promettere una cosa e il verbo farne un'altra.

---

### Quali versioni

Quelle dello stesso listino che sono insieme:

* accese e attivate: una bozza non si chiude;
* **non ancora finite** alla data operativa;
* cominciate prima della decorrenza nuova, con un periodo che la tocca o va oltre.

Prendono la fine al giorno prima della decorrenza nuova, anche quando quel giorno è già passato. Escono in ordine di decorrenza.

⚠️ Una versione **già finita** non si accorcia e non compare. Se il suo periodo tocca la decorrenza nuova, l'attivazione si ferma sul divieto di due
versioni nello stesso giorno (`E_VENDITE_LISTINO_VERSIONE_OVERLAP`).

Legge col perimetro di chi chiede.

---

### Test

* `db/pgtap/vendite/test-listino-versione-al-modello-v1.sql` — l'anteprima e l'attivazione dicono la stessa cosa.
* `db/pgtap/vendite/test-listino-versione-finita-dalle-date-v1.sql` — la versione in corso si chiude, quella già finita no.

---

### Note di migrazione

* 2026-10-28 — nasce insieme al verbo dell'attivazione.

---

{% include-markdown "signature-core.md" %}
