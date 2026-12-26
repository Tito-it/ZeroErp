## 📘 Documentazione Concettuale – Funzione `script.fn_like_letterale`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_norm_testo](/dbzero/script/funzioni/fn_norm_testo) — la normalizzazione del termine, che nello stradario viene prima di questa
> * [script.fn_search_stradario](/dbzero/script/funzioni/fn_search_stradario) — ricerca nelle vie di un comune
> * [script.fn_search_stradario_generale](/dbzero/script/funzioni/fn_search_stradario_generale) — ricerca nello stradario generale
> * [script.fn_search_soggetti_universale](/dbzero/script/funzioni/fn_search_soggetti_universale) — ricerca dei soggetti

---

### 🎯 Scopo Principale

Prepara il termine digitato dall'utente per un `LIKE` o un `ILIKE`: mette la barra rovesciata davanti a `\`, `%` e `_`,
così che il pattern li legga come caratteri e non come jolly. Chi la chiama aggiunge poi i `%` che vuole ai bordi.

```sql
'%' || script.fn_like_letterale(btrim(p_search_term)) || '%'
```

Un testo assente resta assente.

---

### ⭐ Il termine è un testo, non un pattern

Senza questa funzione chi cerca `100%` trova tutto ciò che comincia con `100`, e chi cerca `via_roma` trova anche
`via roma` e `viaXroma`: il termine dell'utente diventerebbe un pezzo del linguaggio dei pattern. La barra rovesciata è
il carattere di escape di default di `LIKE`, e va raddoppiata per prima, altrimenti la si confonderebbe con gli escape
aggiunti dopo.

Il `%` ai bordi resta di chi chiama: la funzione non decide se la ricerca è per prefisso o per contenuto.

---

### ⛔ Dopo la normalizzazione, non prima

Dove il termine si normalizza (nello stradario con `script.fn_norm_testo`), la normalizzazione viene prima: è lei a
decidere quali caratteri restano, e gli escape aggiunti prima finirebbero tolti o trasformati.

---

{% include-markdown "signature-core.md" %}
