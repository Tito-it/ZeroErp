## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_guard_istanza_pdp_con_cliente`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.istanze_utilities](/dbzero/anagrafiche/tabelle/istanze_utilities) — la tabella della colonna `parent_istanza_id`
> * [anagrafiche.clienti](/dbzero/anagrafiche/tabelle/clienti) — i clienti da cui si fanno gli anelli
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_istanze_utilities_guard_pdp_con_cliente](/dbzero/anagrafiche/funzioni/trgfn_istanze_utilities_guard_pdp_con_cliente) — il trigger che la chiama
> * [anagrafiche.trgfn_istanze_utilities_ricalcola_catena](/dbzero/anagrafiche/funzioni/trgfn_istanze_utilities_ricalcola_catena) — il trigger delle istanze
> * [anagrafiche.trgfn_clienti_sync_pdp](/dbzero/anagrafiche/funzioni/trgfn_clienti_sync_pdp) — la copia del PDP dall'istanza sul cliente
>
> Guide:
>
> * [Generazione del cliente](/guide/generazione-cliente) — un'istanza con un cliente non cambia PDP

---

### 🎯 Scopo Principale

`anagrafiche.fn_guard_istanza_pdp_con_cliente` controlla che un'istanza con almeno un cliente non cambi punto
di prelievo e non lo perda (`E_ISTANZA_PDP_CON_CLIENTE`).

---

### Prima e dopo come parametri

Il PDP di prima e quello di dopo entrano come parametri, e la funzione non legge l'istanza per saperli: il
trigger li ha già. Non giudica niente quando i due coincidono, né quando prima non c'era un PDP: il primo
PDP passa. Altrimenti basta un cliente dell'istanza, in qualunque stato, per rifiutare. Il rifiuto porta il
codice dell'istanza e i due PDP; un'istanza senza codice si nomina col suo id.

---

### Su quale oggetto

Il rifiuto porta come bersaglio l'istanza che chi agisce sta modificando, mai un oggetto di un'altra azienda. Da lì parte la
richiesta all'amministratore, quando il motivo è riservato ([Gestione pratiche](/guide/gestione-pratiche)).

---

### Codici errore

* `E_ISTANZA_PDP_CON_CLIENTE` — campo `pdp_id`: il PDP di un'istanza con clienti cambia o si toglie.
* `E_MODIFICA_RISERVATA_AMMINISTRATORE` — la stessa cosa, quando chi agisce non vede nessuno di quei clienti ([script.fn_motivo_fuori_perimetro](/dbzero/script/funzioni/fn_motivo_fuori_perimetro)).

---

### Test

* `db/pgtap/anagrafiche/test-catena-istanze-v1.sql` (18, 18-bis) — il PDP dell'istanza di un cliente non cambia,
  e un'altra azienda non legge perché.
* `db/pgtap/anagrafiche/test-catena-istanze-v1.sql` (21) — il primo PDP di un'istanza con un cliente passa.

---

### Note di migrazione

* 2026-12-01 — nasce con il ricalcolo intero della catena delle istanze.

---

{% include-markdown "it/dbzero/anagrafiche/_pdp-in-servizio.md" %}

---

{% include-markdown "signature-core.md" %}
