## 📘 Documentazione Concettuale – Funzione `script.fn_guard_azienda_di_lavoro`

> **Ultimo aggiornamento**: 28 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_resolve_emittente_for_user](/dbzero/script/funzioni/fn_resolve_emittente_for_user) — l'azienda di lavoro di un utente
> * [script.fn_get_ba_nuovo_emittente_sr_id](/dbzero/script/funzioni/fn_get_ba_nuovo_emittente_sr_id) — la domanda gemella del billing account, che ripiega sulla predefinita
> * [anagrafiche.fn_crea_fornitore](/dbzero/anagrafiche/funzioni/fn_crea_fornitore), [anagrafiche.fn_crea_reseller](/dbzero/anagrafiche/funzioni/fn_crea_reseller), [pratiche.fn_invia_richiesta_amministratore](/dbzero/pratiche/funzioni/fn_invia_richiesta_amministratore), [pratiche.fn_salva_evento_agenda](/dbzero/pratiche/funzioni/fn_salva_evento_agenda) — chi la chiama
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — come nascono fornitore e reseller

---

### 🎯 Scopo Principale

Una riga che è di un'azienda nasce per l'azienda su cui lavora chi la crea. `script.fn_guard_azienda_di_lavoro` rende
quell'azienda, come ruolo dell'emittente, o rifiuta se non c'è.

---

### Quando rifiuta

Rifiuta senza una sessione e per chi non ha un'azienda di lavoro, come il super admin che non l'ha scelta. L'azienda
predefinita dell'installazione non è un ripiego: non è l'azienda di nessuno.

---

### Parametri

* `p_porta` — il verbo che chiama, per il log.
* `p_tabella` — schema e nome della tabella in cui nasce la riga, per il log.

---

### Codici errore

* `E_EMITTENTE_NON_RISOLTO` — chi agisce non ha un'azienda di lavoro; campo `emittente_soggetto_ruolo_id`.

---

### Test

* `db/pgtap/anagrafiche/test-fornitore-per-azienda-v1.sql` — l'azienda di chi agisce, e il rifiuto senza sessione.


---

{% include-markdown "signature-core.md" %}
