## 📘 Documentazione Concettuale – Funzione `script.fn_id_fiscale_univoco_cf_piva`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — la colonna generata `id_fiscale_univoco_cf_piva` e l'indice unico
>
> Approfondimento funzioni:
>
> * [script.fn_identificativo_fiscale_forma](/dbzero/script/funzioni/fn_identificativo_fiscale_forma) — la forma dei valori che la chiave compone
> * [anagrafiche.fn_registra_iscrizione](/dbzero/anagrafiche/funzioni/fn_registra_iscrizione) — la domanda d'iscrizione, che compone la stessa chiave
> * [anagrafiche.fn_applica_conferma_iscrizione](/dbzero/anagrafiche/funzioni/fn_applica_conferma_iscrizione) — la conferma, che cerca il soggetto con la stessa chiave
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — l'identificativo fiscale del soggetto

---

### 🎯 Scopo Principale

Compone la chiave fiscale di un soggetto dal codice fiscale e dalla partita IVA: tutti e due, separati da uno spazio, quando ci sono entrambi e sono diversi; altrimenti quello dei due che c'è.

Con lo stato, la chiave fa l'indice unico dei soggetti. È un building block: la colonna generata
`anagrafiche.soggetti.id_fiscale_univoco_cf_piva` e la conferma di una domanda d'iscrizione la compongono nello
stesso modo, così il soggetto che la conferma cerca è quello che l'indice riconosce.

---

### La chiave è la coppia

* Il privato (solo codice fiscale) e la sua ditta individuale (lo stesso codice fiscale e una partita IVA) hanno
  chiavi diverse: sono due soggetti.
* Codice fiscale e partita IVA uguali, come per molte società, danno una chiave sola, non il valore ripetuto.
* Senza codice fiscale e senza partita IVA la chiave è vuota, e il soggetto non urta nessuno.

La funzione compone e non normalizza: i valori arrivano già nella forma del soggetto, che dà
[`script.fn_identificativo_fiscale_forma`](/dbzero/script/funzioni/fn_identificativo_fiscale_forma).

È immutabile perché lo pretende la colonna generata: cambiare la regola vuol dire ricalcolare la colonna di tutti i
soggetti.

---

### Test

* `db/pgtap/anagrafiche/test-iscrizione-conferme-insieme-v1.sql` — la conferma cerca il soggetto con la chiave
  composta da questa funzione.
* `db/pgtap/anagrafiche/test-soggetto-natura-identificativo-ruoli-v1.sql` — la ditta individuale di chi è già
  privato nasce; il doppione del privato urta l'indice sulla chiave.

---

{% include-markdown "it/dbzero/anagrafiche/_identificativo-fiscale.md" %}

---

{% include-markdown "signature-core.md" %}
