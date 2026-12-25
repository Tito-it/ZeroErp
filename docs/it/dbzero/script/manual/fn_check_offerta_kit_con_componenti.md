## 📘 Documentazione Concettuale – Funzione `script.fn_check_offerta_kit_con_componenti`

> **Ultimo aggiornamento**: 25 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.offerte_commerciali_eccezioni](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni) — le eccezioni dell'offerta, cioè i kit col prezzo negoziato
> * [vendite.offerte_commerciali_eccezioni_componenti](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni_componenti) — i componenti che il kit deve avere
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_offerte_commerciali_guard_transizione](/dbzero/vendite/funzioni/trgfn_offerte_commerciali_guard_transizione) — all'emissione rifiuta col primo motivo
> * [script.fn_available_actions_offerta](/dbzero/script/funzioni/fn_available_actions_offerta) — spegne «Emetti» con lo stesso motivo
> * [vendite.fn_tipo_eccezione_porta_prezzo](/dbzero/vendite/funzioni/fn_tipo_eccezione_porta_prezzo) — quali tipi di eccezione portano un prezzo negoziato
> * [script.fn_ricalcola_prezzo_padre_da_componenti](/dbzero/script/funzioni/fn_ricalcola_prezzo_padre_da_componenti) — il prezzo del kit dalla somma dei componenti
>
> Guide:
>
> * [Gestione Offerte Commerciali](/guide/gestione-offerte-commerciali) — l'emissione dell'offerta
> * [La distinta dei kit](/guide/distinta-dei-kit) — come la distinta arriva nei documenti

---

### 🎯 Scopo Principale

Elenca i kit col prezzo negoziato di un'offerta che non hanno componenti attivi. Un'offerta con un kit così non si
emette.

---

### ⭐ Un kit col prezzo negoziato vuole i suoi componenti

Un kit forzato o aggiunto in un'offerta vale la somma dei suoi componenti. Senza componenti, il prezzo negoziato non
ha da dove ricomporsi, e l'ordine o il contratto generati dall'offerta non lo ritroverebbero.

La check guarda le eccezioni accese dell'offerta che sono kit, di tipo forzatura (`OVERRIDE`) o aggiunta
(`AGGIUNTA`), e cerca quelle senza nessun componente acceso. L'adesione e l'esclusione non portano un prezzo proprio,
e restano fuori. È esente anche il kit a consumo, senza quantità: i componenti non li ha per costruzione.

---

### Un motivo per kit

La risposta è un elenco di motivi, uno per eccezione, nell'ordine delle righe dell'offerta; vuoto se non ce ne sono.
Il motivo nomina l'offerta e il codice dell'articolo, e il dettaglio porta il campo `componenti`, l'eccezione,
l'articolo e il tipo d'eccezione.

La leggono il guard di transizione dell'offerta, all'emissione dalla bozza, e la superficie delle azioni, che spegne
«Emetti» con la stessa frase (`reason` `KIT_SENZA_COMPONENTI`). È `STABLE` e non scrive.

---

### Codici errore

* `E_OFFERTA_EMISSIONE_KIT_SENZA_COMPONENTI` — il codice del motivo, sollevato dal guard di transizione
  all'emissione.

---

### Test

* `db/pgtap/vendite/test-offerta-emissione-kit-con-componenti-v1.sql` — il kit forzato coi componenti passa, senza
  componenti dà un motivo, e così il kit aggiunto; «Emetti» spento e l'emissione rifiutata col codice; rimessi i
  componenti, l'emissione passa.

---

### Note di migrazione

* 2026-11-20 — nasce: il kit col prezzo negoziato senza componenti ferma l'emissione dell'offerta.

---

{% include-markdown "signature-core.md" %}
