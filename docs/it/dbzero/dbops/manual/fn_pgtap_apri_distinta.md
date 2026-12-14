## 📘 Documentazione Concettuale – Funzione `dbops.fn_pgtap_apri_distinta`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — la distinta che apre o riusa
> * [pagamenti.vendite_contabili_lotti](/dbzero/pagamenti/tabelle/vendite_contabili_lotti) — il legame col lotto, quando lo riceve
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_get_or_create_vendite_contabile](/dbzero/pagamenti/funzioni/fn_get_or_create_vendite_contabile) — il building block che chiama, con la stessa firma
> * [pagamenti.fn_apri_distinta](/dbzero/pagamenti/funzioni/fn_apri_distinta) — il verbo dell'operatore, per la distinta manuale in bozza
> * [pagamenti.trgfn_vendite_contabili_guard_nascita](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_nascita) — il guard che giudica la nascita anche da qui
> * [dbops.fn_pgtap_scrivi_pagamenti](/dbzero/dbops/funzioni/fn_pgtap_scrivi_pagamenti) — la gemella, per una modifica diretta della testata o dei legami
> * [dbops.fn_dati_di_sviluppo_ammessi_su_valori](/dbzero/dbops/funzioni/fn_dati_di_sviluppo_ammessi_su_valori) — il cancello dell'ambiente
>
> Guide:
>
> * [pgTAP — come si scrive un test](/guide/pgtap-come-si-scrive-un-test) — dove si sceglie una fixture
> * [Architettura permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — le fixture senza guard, chiuse dall'ambiente

---

### 🎯 Scopo Principale

Fixture dei test (pgTAP e test Django sul database vero): apre o riusa la distinta contabile
di cui il caso ha bisogno e ne rende l'id.

Serve dove il caso vuole una distinta che l'operatore non apre: una `GENERATA` legata a un
lotto, una `VALIDATA` del fondo fattura. La distinta `MANUALE` dell'operatore si apre dal verbo
[pagamenti.fn_apri_distinta](/dbzero/pagamenti/funzioni/fn_apri_distinta).

---

### ⭐ La firma del building block

Ha la stessa firma di
[pagamenti.fn_get_or_create_vendite_contabile](/dbzero/pagamenti/funzioni/fn_get_or_create_vendite_contabile)
e lo chiama come proprietario: il building block non è eseguibile dall'applicazione, e la
testata è di sola lettura per lei. Adattare un test che chiamava il building block vuol dire
cambiare il nome della funzione.

---

### Giudicano il building block e la tabella

La fixture non aggiunge e non toglie regole. Chiave di riuso, azienda e codici sono quelli del
building block; la nascita in uno stato o da una strada che nessun processo produce resta
`E_CONTABILE_NASCITA_NON_AMMESSA` anche da qui. L'azienda la prende dal parametro, dal lotto o
dalla sessione, e il guard di perimetro della tabella la giudica sull'utente di sessione.

Per una modifica diretta della testata o dei legami, per esempio un cambio di stato da far
giudicare ai trigger, c'è la gemella
[dbops.fn_pgtap_scrivi_pagamenti](/dbzero/dbops/funzioni/fn_pgtap_scrivi_pagamenti).

---

### 🔐 Chi la esegue

È `SECURITY DEFINER` col `search_path` fissato, non eseguibile da `PUBLIC`, ed eseguibile
dall'applicazione. Non chiede un permesso: al posto del guard la chiude l'**ambiente**. Parte
solo dove sono ammessi i dati di sviluppo
([dbops.fn_dati_di_sviluppo_ammessi_su_valori](/dbzero/dbops/funzioni/fn_dati_di_sviluppo_ammessi_su_valori),
sull'ambiente dell'installazione), e in produzione rifiuta prima di ogni scrittura.

---

### Codici errore

* `E_DATI_DI_SVILUPPO_IN_PRODUZIONE` — l'installazione è di produzione.
* i codici del building block e dei trigger della testata.

---

### Test

Non ha un test suo: la presidiano i file che la usano, fra cui
`db/pgtap/pagamenti/test-distinta-giro-2a-v1.sql` (le nascite che il guard rifiuta e quella
che ammette).

---

### Note di migrazione

* 2026-12-14 — nasce quando il building block smette di essere eseguibile dall'applicazione e
  la testata della distinta diventa di sola lettura per lei: i pgTAP che aprivano la distinta
  chiamando il building block passano da qui.

---

{% include-markdown "it/dbzero/dbops/_fixture-pgtap.md" %}

---

{% include-markdown "signature-core.md" %}
