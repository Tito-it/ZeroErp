## 📘 Documentazione Concettuale – Funzione `script.fn_norm_via`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.stradario_generale](/dbzero/config/tabelle/stradario_generale) — la colonna `indirizzo_normalizzato` che riempie
>
> Approfondimento funzioni:
>
> * [script.fn_norm_testo](/dbzero/script/funzioni/fn_norm_testo) — la regola di normalizzazione del testo, a cui delega
> * [config.trgfn_stradario_generale_normalize](/dbzero/config/funzioni/trgfn_stradario_generale_normalize) — il trigger che la chiama
> * [script.fn_search_stradario](/dbzero/script/funzioni/fn_search_stradario) — la ricerca delle vie che legge la colonna
>
> Guide:
>
> * [Gestione degli indirizzi](/guide/gestione-degli-indirizzi) — la normalizzazione automatica (R8)

---

### 🎯 Scopo Principale

Compone toponimo e nome di una via in un'unica stringa normalizzata, delegando la regola a
`script.fn_norm_testo`: minuscole, accenti tolti, punteggiatura sostituita da uno spazio, spazi
ridotti a uno.

---

### Riempie la colonna di ricerca delle vie

La chiama il trigger di `config.stradario_generale` a ogni inserimento e a ogni cambio di toponimo
o di nome: il risultato va nella colonna `indirizzo_normalizzato`, che è la colonna su cui le
ricerche delle vie confrontano il testo (con un indice trigram). Quando cambia il nome di un
toponimo, un trigger di `config.toponomastica` riscrive le vie che lo usano.

⭐ Toponimo e nome mancanti valgono come testo vuoto: senza questa regola un toponimo nullo
renderebbe nulla l'intera stringa, e la via non si troverebbe più con nessuna ricerca.

---

### ⚠️ Che cosa oggi non copre

* È dichiarata immutabile, come la funzione a cui delega; ma `script.fn_norm_testo` usa
  `unaccent`, che non è immutabile, e la chiama senza schema e senza un `search_path` fissato.
  La normalizzazione funziona solo se chi scrive la via ha `public` nel `search_path`: oggi lo
  hanno tutti i ruoli, ma una funzione con un `search_path` senza `public` che scrivesse una via
  fermerebbe il trigger.
* Le ricerche delle vie non passano il testo cercato dalla stessa regola: vedi la pagina di
  `script.fn_search_stradario`.

---

### Test

* `db/pgtap/config/test-toponomastica-stradario-generale.sql` — la colonna normalizzata della via
  contiene il toponimo, anche dopo il cambio di toponimo.

---

{% include-markdown "signature-core.md" %}
