## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_stati_cliente_chiusi`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.stati_cliente](/dbzero/config/tabelle/stati_cliente) — gli stati del cliente, col codice interno
> * [anagrafiche.clienti](/dbzero/anagrafiche/tabelle/clienti) — chi porta lo stato
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_clienti_guard_stato_date](/dbzero/anagrafiche/funzioni/trgfn_clienti_guard_stato_date) — uno stato chiuso pretende la data di chiusura
> * [anagrafiche.trgfn_clienti_guard_data_chiusura_ferma](/dbzero/anagrafiche/funzioni/trgfn_clienti_guard_data_chiusura_ferma) — da chiuso la data di chiusura non cambia
> * [anagrafiche.fn_stati_cliente_fornitura](/dbzero/anagrafiche/funzioni/fn_stati_cliente_fornitura) — la sede gemella: gli stati di fornitura

---

### 🎯 Scopo Principale

Dice quali sono gli **stati chiusi** di un cliente: chiuso, chiuso per morosità, chiuso per switch, chiuso e
fatturato. Da uno stato chiuso il cliente non si riapre: va solo a «chiuso e fatturato», che è chiuso anch'esso.

È la sede unica dell'elenco. Prima lo ripetevano due guard; ora lo leggono:

* il guard degli stati del cliente (`anagrafiche.trgfn_clienti_guard_stato_date`), per cui uno stato chiuso
  pretende la data di chiusura;
* il guard della data di chiusura ferma (`anagrafiche.trgfn_clienti_guard_data_chiusura_ferma`), per cui da uno
  stato chiuso quella data non cambia più;
* la madre del cliente (`anagrafiche.fn_crea_cliente`), che non scrive su una fornitura chiusa l'indirizzo dato per tutte e non conta un
  cliente chiuso fra quelli che dividono l'istanza;
* la fixture dei test `dbops.fn_pgtap_crea_cliente`, che dà a un cliente chiuso le date che lo stato pretende.

---

### ⭐ Per codice interno, non per gruppo

Gli stati si riconoscono dal **codice interno** di `config.stati_cliente` (`CH`, `CM`, `CW`, `CF`), che il
lucchetto della tabella ferma, e non dal gruppo (`config.stati_cliente.codice`), che il pannello di
configurazione scrive. Un gruppo rinominato non cambia quali stati sono chiusi.

La sede gemella, `anagrafiche.fn_stati_cliente_fornitura`, che dice quali stati pretendono l'attivazione, legge
invece una colonna del catalogo (`config.stati_cliente.fornitura`), che non cambia più quando lo stato ha
clienti.

---

### Test

* `db/pgtap/anagrafiche/test-cliente-manuale-chiave-unica-v1.sql` — il chiuso che pretende la data, il chiuso
  che non torna attivo, la data di chiusura ferma (18, 18b).
* `db/pgtap/anagrafiche/test-fn-crea-cliente-v1.sql` — l'indirizzo per tutte le forniture: l'attivo con la chiusura futura sì,
  il chiuso no (27-ter-bis).

---

### Note di migrazione

* 2026-12-08 — nasce: l'elenco degli stati chiusi esce dal corpo dei guard del cliente e della fixture.

---

{% include-markdown "signature-core.md" %}
