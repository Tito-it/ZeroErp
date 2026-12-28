## 📘 Documentazione Concettuale – Funzione `script.fn_stato_id_dichiarato`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.stati](/dbzero/config/tabelle/stati) — gli stati, col codice a due lettere
>
> Approfondimento funzioni:
>
> * [script.fn_stato_id_da_iso2](/dbzero/script/funzioni/fn_stato_id_da_iso2) — lo stato dal suo codice
> * [script.fn_stato_proposto_id](/dbzero/script/funzioni/fn_stato_proposto_id) — lo stato proposto
> * [anagrafiche.fn_crea_soggetto_pf](/dbzero/anagrafiche/funzioni/fn_crea_soggetto_pf) — la creazione di una persona fisica
> * [anagrafiche.fn_crea_soggetto_pg](/dbzero/anagrafiche/funzioni/fn_crea_soggetto_pg) — la creazione di una persona giuridica
> * [anagrafiche.fn_registra_iscrizione](/dbzero/anagrafiche/funzioni/fn_registra_iscrizione) — la domanda d'iscrizione
>
> Guide:
>
> * [Soggetti e Ruoli Anagrafici](/guide/soggetti-e-ruoli-anagrafici) — lo stato del soggetto, parte della sua chiave

---

### 🎯 Scopo Principale

Trova lo stato di un soggetto che nasce: quello che chi chiama ha detto col codice a due lettere, o quello proposto se non ha detto niente.

La usano tutte le strade da cui nasce un soggetto. Lo stato è parte della sua chiave fiscale: se due strade lo
scegliessero in modo diverso, la stessa persona potrebbe nascere due volte.

---

### ⛔ Il codice sbagliato non diventa quello proposto

Lo stato proposto vale solo per chi **tace**: codice assente, vuoto o di soli spazi. Un codice scritto che nessuno stato
porta è un errore. Maiuscole e spazi ai bordi non contano.

---

### Codici errore

* `E_CODICE`: nessuno stato ha quel codice.
* `E_STATO_ISO2_AMBIGUO`: più stati hanno lo stesso codice.
* `E_CONFIG_MANCANTE`, `E_DEFAULT_ERRATO`: lo stato proposto manca o è sbagliato. Li solleva
  [`script.fn_stato_proposto_id`](/dbzero/script/funzioni/fn_stato_proposto_id).

---

{% include-markdown "signature-core.md" %}
