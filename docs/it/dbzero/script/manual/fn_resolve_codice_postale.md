## 📘 Documentazione Concettuale – Funzione `script.fn_resolve_codice_postale`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.stradario](/dbzero/config/tabelle/stradario) — la via, col suo CAP
> * [config.codici_postali](/dbzero/config/tabelle/codici_postali) — i CAP di un comune
>
> Approfondimento funzioni:
>
> * [script.fn_search_stradario](/dbzero/script/funzioni/fn_search_stradario) — la ricerca delle vie, che restituisce già il CAP della via
>
> Guide:
>
> * [Gestione degli indirizzi](/guide/gestione-degli-indirizzi) — stradario e CAP

---

### 🎯 Scopo Principale

Propone il CAP di un indirizzo: quello della via, se la via è data; altrimenti l'unico CAP del
comune, se il comune ne ha uno solo; altrimenti nessuno, e il CAP lo sceglie l'utente.

---

### Dalla via, poi dal comune, poi nessuno

1. **La via**: se è indicata, restituisce il CAP scritto sulla via di `config.stradario`.
2. **Il comune**: se la via non è indicata o non esiste, e il comune ha **un solo** CAP, restituisce
   quello.
3. Altrimenti nulla: un comune con più CAP non si indovina.

Un id nullo, zero o negativo vale come «non indicato»: la funzione non solleva errori.

---

### ⚠️ Che cosa oggi non copre

* **Oggi nessuno la usa**: nessun oggetto del database, nessun pgTAP e nessun punto del backend o
  del frontend la chiama. Il commento interno del corpo dice che la usano il frontend e l'import
  batch: non è vero. Il CAP oggi arriva dalla via scelta con `script.fn_search_stradario`, che lo
  restituisce insieme alla via.
* Ogni via di `config.stradario` ha il CAP obbligatorio: il passaggio al comune scatta solo quando
  la via non è indicata o non esiste.

---

{% include-markdown "signature-core.md" %}
