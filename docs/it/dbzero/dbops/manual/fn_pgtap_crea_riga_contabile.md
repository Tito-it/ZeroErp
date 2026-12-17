## 📘 Documentazione Concettuale – Funzione `dbops.fn_pgtap_crea_riga_contabile`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — la riga che crea
> * [pagamenti.vendite_contabili_righe_stati](/dbzero/pagamenti/tabelle/vendite_contabili_righe_stati) — `nascita_ammessa`, che decide se serve il secondo passo
>
> Approfondimento funzioni:
>
> * [dbops.fn_pgtap_scrivi_pagamenti](/dbzero/dbops/funzioni/fn_pgtap_scrivi_pagamenti) — la fixture con cui scrive, e il suo cancello
> * [dbops.fn_pgtap_apri_distinta](/dbzero/dbops/funzioni/fn_pgtap_apri_distinta) — la distinta che riceve la riga
> * [pagamenti.trgfn_vendite_contabili_righe_guard_nascita](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_nascita) — perché una riga sospesa non nasce sospesa
> * [pagamenti.fn_crea_riga_contabile](/dbzero/pagamenti/funzioni/fn_crea_riga_contabile) — il verbo dell'operatore
>
> Guide:
>
> * [pgTAP — come si scrive un test](/guide/pgtap-come-si-scrive-un-test) — dove si sceglie una fixture
> * [Architettura permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — le fixture senza guard, chiuse dall'ambiente

---

### 🎯 Scopo Principale

Fixture dei test: crea una riga contabile **nello stato che serve al caso**, e rende la riga
scritta. In `p_dati` le colonne, per nome.

---

### ⭐ Uno o due passi, come nel dominio

Se in quello stato una riga nasce (`DA_ABBINARE`, `ABBINATA`), o se lo stato manca, è una scrittura
sola. Altrimenti, per una `SOSPESA` o una `SCARTATA`, la riga nasce `DA_ABBINARE` e poi passa allo
stato chiesto. I trigger giudicano ogni passo: uno stato con movimento resta rifiutato.

Quando il soggetto del test è la nascita, o una modifica, si usa direttamente
[fn_pgtap_scrivi_pagamenti](/dbzero/dbops/funzioni/fn_pgtap_scrivi_pagamenti);
i gesti dell'operatore si provano dai loro verbi.

---

### 🔐 Chi la esegue

È `SECURITY DEFINER` col `search_path` fissato, non eseguibile da `PUBLIC`, ed eseguibile
dall'applicazione. Non chiede un permesso: la chiude l'**ambiente**, dalla fixture che chiama.

---

### Codici errore

* `E_DATI_DI_SVILUPPO_IN_PRODUZIONE` — l'installazione è di produzione.
* i codici dei trigger della riga.

---

### Test

Non ha un test suo: la presidiano i file che la usano, fra cui
`db/pgtap/pagamenti/test-fn-posta-contabile.sql`.

---

### Note di migrazione

* 2026-12-15 — nasce quando la riga prende un guard di nascita e diventa di sola lettura per
  l'applicazione.

---

{% include-markdown "it/dbzero/dbops/_fixture-pgtap.md" %}

---

{% include-markdown "signature-core.md" %}
