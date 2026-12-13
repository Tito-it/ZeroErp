## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_guard_pdp_in_servizio`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.pdp](/dbzero/anagrafiche/tabelle/pdp) — il punto di prelievo e il suo stato
> * [config.stati_pdp](/dbzero/config/tabelle/stati_pdp) — in esercizio, staccato, dismesso
> * [anagrafiche.istanze_utilities](/dbzero/anagrafiche/tabelle/istanze_utilities) — la tabella della colonna `parent_istanza_id`
> * [anagrafiche.clienti](/dbzero/anagrafiche/tabelle/clienti) — i clienti da cui si fanno gli anelli
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_istanze_utilities_guard_pdp_in_servizio](/dbzero/anagrafiche/funzioni/trgfn_istanze_utilities_guard_pdp_in_servizio) — il trigger delle istanze
> * [anagrafiche.trgfn_clienti_guard_pdp_in_servizio](/dbzero/anagrafiche/funzioni/trgfn_clienti_guard_pdp_in_servizio) — il trigger dei clienti
>
> Guide:
>
> * [Gestione delle istanze utility](/guide/gestione-delle-istanze-utility) — lo stato tecnico del PDP
> * [Generazione del cliente](/guide/generazione-cliente) — il PDP e i trigger del cliente

---

### 🎯 Scopo Principale

`anagrafiche.fn_guard_pdp_in_servizio` controlla che un punto di prelievo sia in esercizio: su un PDP
staccato o dismesso risponde `E_PDP_FUORI_SERVIZIO`.

---

### Il campo lo dice chi chiama

Il controllo è uno solo, e lo chiamano i trigger delle istanze e dei clienti. Ciascuno passa il nome del
campo che il rifiuto deve indicare all'operatore: `pdp_id` per l'istanza, `istanza_utility_id` o
`stato_cliente_id` per il cliente, secondo che cosa ha chiesto la fornitura nuova. Il rifiuto porta il
codice del PDP e la descrizione del suo stato.

Senza PDP tace. Il PDP non è in RLS: la funzione non è privilegiata, e vede lo stesso ogni punto.

---

### Codici errore

* `E_PDP_FUORI_SERVIZIO` — il PDP è staccato (`DTEC`) o dismesso (`DISM`).

---

### Test

* `db/pgtap/anagrafiche/test-pdp-in-servizio-e-occupazione-v1.sql` (13-16) — l'istanza e il cliente su un PDP dismesso, il cliente che nasce chiuso, il sospeso su un PDP staccato.

---

### Note di migrazione

* 2026-11-30 — nasce quando lo stato del PDP smette di seguire i clienti e si riduce a in esercizio, staccato, dismesso.

---

{% include-markdown "it/dbzero/anagrafiche/_pdp-in-servizio.md" %}

---

{% include-markdown "signature-core.md" %}
