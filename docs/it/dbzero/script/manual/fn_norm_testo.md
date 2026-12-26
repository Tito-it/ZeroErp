## 📘 Documentazione Concettuale – Funzione `script.fn_norm_testo`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_norm_via](/dbzero/script/funzioni/fn_norm_via) — la normalizzazione delle vie, che parte da questa
> * [config.trgfn_stradario_generale_normalize](/dbzero/config/funzioni/trgfn_stradario_generale_normalize) — il trigger dello stradario, che scrive la forma normalizzata
> * [script.fn_like_letterale](/dbzero/script/funzioni/fn_like_letterale) — il passo dopo, nelle ricerche dello stradario

---

### 🎯 Scopo Principale

Normalizza un testo per il **confronto**: toglie gli accenti, porta tutto in minuscolo, sostituisce con uno spazio ogni
carattere che non è una lettera, una cifra, un trattino basso o uno spazio, collassa gli spazi e ripulisce i bordi.

Un testo assente diventa la stringa vuota.

---

### Serve a confrontare, non a mostrare

Il testo normalizzato non si mostra all'utente e non si salva **al posto** dell'originale: si tiene il testo vero e,
accanto, la sua forma normalizzata, su cui si cerca e si confronta.

La usa lo stradario, dai due lati del confronto. In scrittura `script.fn_norm_via` parte da questa normalizzazione e
aggiunge le regole delle vie, e la chiama il trigger `config.trgfn_stradario_generale_normalize`, che scrive la forma
normalizzata in colonna. In lettura `script.fn_search_stradario` e `script.fn_search_stradario_generale` normalizzano
così il termine cercato, prima di renderlo letterale con `script.fn_like_letterale`.

---

### ⚠️ Che cosa oggi non copre

* **È dichiarata immutabile, ma non lo è del tutto.** Toglie gli accenti con `unaccent`, che è stabile (dipende dal
  dizionario installato) e che la funzione chiama senza schema e senza fissare il proprio percorso di ricerca: la trova
  finché `public` sta nel percorso di chi la esegue. La dichiarazione di immutabilità servirebbe a un indice di
  espressione, ma **nessun indice** usa questa funzione né `fn_norm_via`: la forma normalizzata sta in una colonna
  scritta dal trigger.

---

{% include-markdown "signature-core.md" %}
