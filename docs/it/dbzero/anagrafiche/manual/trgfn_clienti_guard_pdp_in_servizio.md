## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_clienti_guard_pdp_in_servizio`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.clienti](/dbzero/anagrafiche/tabelle/clienti) — i clienti da cui si fanno gli anelli
> * [anagrafiche.pdp](/dbzero/anagrafiche/tabelle/pdp) — il punto di prelievo e il suo stato
> * [config.stati_cliente](/dbzero/config/tabelle/stati_cliente) — gli stati del cliente e i loro codici interni
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_guard_pdp_in_servizio](/dbzero/anagrafiche/funzioni/fn_guard_pdp_in_servizio) — il PDP è in esercizio
> * [anagrafiche.trgfn_clienti_sync_pdp](/dbzero/anagrafiche/funzioni/trgfn_clienti_sync_pdp) — la copia del PDP dall'istanza sul cliente
>
> Guide:
>
> * [Generazione del cliente](/guide/generazione-cliente) — i trigger del cliente

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_clienti_guard_pdp_in_servizio` è il trigger, prima della scrittura di un cliente, che
rifiuta un cliente che nasce, passa o si attiva su un PDP staccato o dismesso.

---

### Due momenti, due campi

* **Nascita, o cambio di PDP**, in uno stato che non è chiuso né annullato: il rifiuto indica
  `istanza_utility_id`, perché il PDP del cliente è la copia di quello della sua istanza. Chi nasce chiuso o
  annullato passa: racconta una fornitura passata.
* **Attivazione o riattivazione**: il passaggio ad attivo da uno stato che non è attivo né in richiesta di
  sospensione. Il rifiuto indica `stato_cliente_id`.

Senza PDP tace. Scatta dopo la copia del PDP dall'istanza, così giudica il PDP che il cliente avrà.

---

### Codici errore

* `E_PDP_FUORI_SERVIZIO` — dal guard.

---

### Test

* `db/pgtap/anagrafiche/test-pdp-in-servizio-e-occupazione-v1.sql` (14-16) — il cliente attivo che non nasce su un PDP dismesso, quello che nasce chiuso e passa, il sospeso che non si riattiva su un PDP staccato.

---

### Note di migrazione

* 2026-11-30 — nasce quando lo stato del PDP smette di seguire i clienti e si riduce a in esercizio, staccato, dismesso.

---

{% include-markdown "it/dbzero/anagrafiche/_pdp-in-servizio.md" %}

---

{% include-markdown "signature-core.md" %}
