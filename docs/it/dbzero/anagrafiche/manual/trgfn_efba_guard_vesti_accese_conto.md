## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_efba_guard_vesti_accese_conto`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.emittenti_fiscali_billing_account](/dbzero/anagrafiche/tabelle/emittenti_fiscali_billing_account) — la tabella su cui è montato
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — le vesti che guarda
>
> Approfondimento funzioni:
>
> * [script.fn_conti_soggetto_ruolo_azienda](/dbzero/script/funzioni/fn_conti_soggetto_ruolo_azienda) — i conti di un ruolo con un'azienda
> * [anagrafiche.trgfn_identita_digitali_guard_conto_azienda](/dbzero/anagrafiche/funzioni/trgfn_identita_digitali_guard_conto_azienda) — lo stesso rifiuto dal lato della veste
> * [anagrafiche.trgfn_efba_guard_storia_emittente](/dbzero/anagrafiche/funzioni/trgfn_efba_guard_storia_emittente) — gli altri cancelli del cambio d'azienda
>
> Guide:
>
> * [Emittenti fiscali](/guide/emittenti-fiscali) — il cambio d'azienda di un cliente
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — la revoca di una veste

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_efba_guard_vesti_accese_conto` è il cancello per cui un cliente non cambia azienda lasciando
dietro di sé un accesso acceso che non vedrebbe più niente. Quando l'azienda sul collegamento di un billing account
cambia, e il billing account era l'ultimo conto del suo ruolo con l'azienda di prima, lì non deve restare una veste
`CLIENTE` accesa di quel ruolo.

---

### Solo le vesti accese

Una veste spenta o revocata non ferma lo spostamento: le vesti non si cancellano, e un cliente invitato una volta
non potrebbe più cambiare azienda. La veste rimasta sull'azienda di prima la ferma il guard della veste quando si
riaccende, col link dell'invito o con la conferma di un'iscrizione.

Chi deve spostare un cliente con un accesso acceso revoca prima l'accesso, oppure gli apre prima un altro conto
con l'azienda di prima.

---

### Differito, e solo sul cambio d'azienda

Il trigger scatta solo quando cambia l'azienda sul collegamento di un billing account, non sulla riga
dell'azienda predefinita: spostarla non cambia l'azienda di nessun cliente. Le altre strade che toglierebbero un
conto a un'azienda sono già chiuse: il collegamento non si cancella e non passa a un altro conto, il billing account
non si cancella e non cambia ruolo.

Giudica al COMMIT: nella stessa transazione si può spostare il conto e aprirne un altro, o riportarlo indietro. Gira
come proprietario: le vesti stanno sotto la row level security, e non vederle vorrebbe dire tacere.

---

### Codici errore

* `E_VESTE_AZIENDA_SENZA_CONTO` — sull'azienda di prima resterebbe una veste `CLIENTE` accesa senza conti; il campo
  è l'azienda, nel contesto il billing account e la veste.

---

### Test

* `db/pgtap/anagrafiche/test-veste-cliente-conto-che-cambia-v1.sql` — con la veste accesa il collegamento non
  cambia azienda; revocata la veste, sì; nessuna veste accesa resta su un'azienda senza conti.

---

{% include-markdown "it/dbzero/anagrafiche/_emittente-del-billing-account.md" %}

---

{% include-markdown "signature-core.md" %}
