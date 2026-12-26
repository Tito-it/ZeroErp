## 📘 Documentazione Concettuale – Funzione `script.fn_get_ba_emittente_sr_id_installazione`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.emittenti_fiscali_billing_account](/dbzero/anagrafiche/tabelle/emittenti_fiscali_billing_account) — il collegamento del billing account e l'azienda predefinita
>
> Approfondimento funzioni:
>
> * [script.fn_get_ba_emittente_sr_id](/dbzero/script/funzioni/fn_get_ba_emittente_sr_id) — la stessa domanda, ma per chi agisce
> * [anagrafiche.fn_guard_cliente_chiave_unica](/dbzero/anagrafiche/funzioni/fn_guard_cliente_chiave_unica) — chi la usa: l'azienda nella chiave del cliente manuale
> * [anagrafiche.fn_check_ba_padre](/dbzero/anagrafiche/funzioni/fn_check_ba_padre) — chi la usa: un solo padre per cliente e per azienda
> * [anagrafiche.fn_guard_ba_reseller_azienda](/dbzero/anagrafiche/funzioni/fn_guard_ba_reseller_azienda) — chi la usa: il reseller della stessa azienda del cliente
>
> Guide:
>
> * [Emittenti fiscali](/guide/emittenti-fiscali) — l'azienda di un billing account

---

### 🎯 Scopo Principale

Dice di quale azienda è un billing account per l'installazione, senza guardare chi sta lavorando: l'azienda del suo collegamento, oppure l'azienda predefinita del sistema.

È la risposta che vale anche quando nessuno è
collegato: un job notturno, un altro utente, un'altra azienda. Ogni billing
account ha sempre il suo collegamento, e la risposta è quello; il ripiego sulla
predefinita riguarda solo l'istante della nascita, prima che il collegamento
sia scritto.

---

### Perché esiste accanto a `fn_get_ba_emittente_sr_id`

[`script.fn_get_ba_emittente_sr_id`](/dbzero/script/funzioni/fn_get_ba_emittente_sr_id)
risponde a tre livelli: il collegamento, poi **l'azienda di chi sta agendo**, poi
la predefinita. Il livello di mezzo serve nell'istante in cui un billing account
nasce: il trigger che lo collega non ha ancora scritto, e il billing account
«è» di chi lo sta creando.

Per le regole che devono valere uguali per tutti quella domanda è sbagliata:
la chiave del cliente manuale (due operatori di aziende diverse devono vedere la
stessa chiave), la catena delle istanze, il padre unico di un cliente per azienda e
il reseller della stessa azienda del cliente non possono dipendere
da chi sta lavorando. Per loro serve la domanda senza chi agisce: è questa
funzione. Con ogni billing account collegato le due risposte coincidono; la
differenza resta nel principio, e nell'istante della nascita.

Non è una copia del risolutore: le due funzioni rispondono a due domande
diverse («per chi agisce» e «per l'installazione»), e condividono solo le due
letture di riga.

---

### Le risposte

| Billing account | Risposta |
| --- | --- |
| con un collegamento | l'azienda del collegamento |
| senza collegamento (solo nell'istante della nascita) | l'azienda predefinita |
| senza collegamento, e nessuna predefinita | nulla (chi confronta lo tratta come «diverso»); senza nessuna azienda, del resto, il billing account non nasce |
| nullo | nulla: «nessun billing account» non è «non collegato» |

---

### Test

* `db/pgtap/anagrafiche/test-billing-account-sempre-collegato-v1.sql` — spostata
  l'azienda predefinita, il billing account resta all'azienda del suo
  collegamento.
* `db/pgtap/anagrafiche/test-guard-albero-ba-omogeneo-v1.sql` — spostata la
  predefinita, padre e figlio restano sulla stessa azienda.

---

### Note di migrazione

* 2026-10-10 — nasce per i guard dello spostamento della predefinita, ritirati
  il 2026-11-26 quando ogni billing account ha avuto sempre il suo
  collegamento.

---

{% include-markdown "signature-core.md" %}
