## 📘 Documentazione Concettuale – Trigger function `pagamenti.trgfn_enti_incasso_emittente`

> **Ultimo aggiornamento**: 16 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.enti_incasso](/dbzero/pagamenti/tabelle/enti_incasso) — la tabella su cui è montata
> * [anagrafiche.soggetti_ruoli_conti_bancari](/dbzero/anagrafiche/tabelle/soggetti_ruoli_conti_bancari) — il conto
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — le nostre aziende
>
> Approfondimento funzioni:
>
> * [script.trgfn_guard_emittente_scope](/dbzero/script/funzioni/trgfn_guard_emittente_scope) — il guard di perimetro, che giudica la colonna scritta qui
> * [pagamenti.trgfn_enti_incasso_guard_conto_incasso](/dbzero/pagamenti/funzioni/trgfn_enti_incasso_guard_conto_incasso) — il conto dev'essere d'incasso
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — il canale, la sua identità e il ritiro

---

### 🎯 Scopo Principale

Scrive l'azienda del canale (`emittente_soggetto_ruolo_id`): il titolare del conto. La riscrive a ogni
scrittura del conto o dell'azienda, anche se chi scrive ne ha indicata una.

⚠️ L'ordine regge sul nome: `a10_emittente` viene prima di `a10_guard_emittente_scope`, che giudica
il perimetro su questa colonna.

---

### Codici errore

* `E_ENTE_INCASSO_CONTO_NON_DI_EMITTENTE` (`DATO_ERRATO`) — il titolare del conto non è una nostra azienda.

---

### Test

* `db/pgtap/pagamenti/test-enti-incasso-verbi-e-ritiro-v1.sql` — i casi 2 e 4.

---

{% include-markdown "signature-core.md" %}
