## 📘 Documentazione Concettuale – Funzione `script.fn_scope_ef_whitelist_via_contabile`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — la distinta di cui risolve l'emittente
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — il satellite la cui policy la chiamava
>
> Approfondimento funzioni:
>
> * [script.fn_resolve_emittente_fiscale_id](/dbzero/script/funzioni/fn_resolve_emittente_fiscale_id) — il risolutore che legge l'emittente della distinta
> * [script.fn_check_user_emittente_scope](/dbzero/script/funzioni/fn_check_user_emittente_scope) — la domanda canonica a cui delega
> * [script.fn_scope_ef_perimetro](/dbzero/script/funzioni/fn_scope_ef_perimetro) — la forma che le policy del perimetro incassi usano oggi

---

### 🎯 Scopo Principale

Dice se un operatore ha in perimetro una distinta contabile: risolve l'emittente della distinta
e lo chiede alla domanda canonica sul perimetro dell'utente. Oggi non la chiama nessuna policy,
vista o funzione.

---

### Che cosa risponde

Legge l'emittente dalla colonna `emittente_soggetto_ruolo_id` della distinta, attraverso il
risolutore comune, e restituisce la risposta della domanda canonica per l'utente dato. Una
distinta interna, del fondo fattura o di una sistemazione, ha il suo emittente come ogni altra:
la risposta è vera per chi ha quell'emittente in perimetro e falsa per gli altri. Una distinta
nulla o inesistente non ha emittente, e la risposta non è vera.

⭐ È `SECURITY INVOKER`, e non legge la distinta da sé: la legge il risolutore, che gira come
proprietario e quindi fuori dalla row security, finché la row security delle tabelle non è
forzata.

---

### ⚠️ Nessuno la usa

Le policy del perimetro incassi, sulla testata, sulle righe e sui legami coi lotti, chiedono
il perimetro con [script.fn_scope_ef_perimetro](/dbzero/script/funzioni/fn_scope_ef_perimetro),
passandole l'emittente risolto dal risolutore comune. Questa funzione è rimasta senza chiamanti:
chi cerca come le policy decidono il perimetro delle distinte non lo trova qui.

---

### Note di migrazione

* 2026-08-22 — nasce per le policy dei satelliti della distinta, risalendo dal canale al conto
  e all'emittente.
* 2026-09-15 — l'emittente si legge dalla colonna della distinta, e le distinte interne
  smettono di rispondere falso per tutti.
* 2026-10-18 — le policy delle righe e dei legami coi lotti chiedono l'emittente direttamente al
  risolutore comune, e la funzione resta senza chiamanti.

---

{% include-markdown "signature-core.md" %}
