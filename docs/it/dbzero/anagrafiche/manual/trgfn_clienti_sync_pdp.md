## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_clienti_sync_pdp`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.clienti](/dbzero/anagrafiche/tabelle/clienti) — la tabella di cui scrive `pdp_id`
> * [anagrafiche.istanze_utilities](/dbzero/anagrafiche/tabelle/istanze_utilities) — l'istanza da cui il PDP si copia
> * [anagrafiche.pdp](/dbzero/anagrafiche/tabelle/pdp) — il punto di prelievo
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_clienti_sync_utility_from_ba](/dbzero/anagrafiche/funzioni/trgfn_clienti_sync_utility_from_ba) — il PDP obbligatorio e della stessa utility
> * [anagrafiche.trgfn_clienti_guard_pdp_in_servizio](/dbzero/anagrafiche/funzioni/trgfn_clienti_guard_pdp_in_servizio) — il PDP copiato non è staccato né dismesso; legge la copia, quindi viene dopo
> * [anagrafiche.trgfn_istanze_utilities_ricalcola_catena](/dbzero/anagrafiche/funzioni/trgfn_istanze_utilities_ricalcola_catena) — porta ai clienti il primo PDP dell'istanza

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_clienti_sync_pdp` scrive sul cliente il PDP della sua istanza, a ogni nascita e a ogni
modifica. Il PDP del cliente è una copia: un valore passato da chi scrive è sostituito.

---

### ⭐ Una copia, perché i vincoli la leggano

Il PDP sta sull'istanza. Il cliente lo ripete perché le regole che lo riguardano sono regole **del cliente**:
un PDP ha un solo cliente alla volta (`ex_clienti_no_overlap_stesso_pdp`, sul periodo del cliente), il PDP è
obbligatorio per le utility che lo richiedono e dev'essere della stessa utility. Un vincolo di esclusione legge
solo le colonne della sua riga: senza la copia non si potrebbe scrivere.

Il trigger non giudica niente. Un'istanza senza PDP lascia il cliente senza PDP, e se la utility lo richiede il
rifiuto arriva da `anagrafiche.trgfn_clienti_sync_utility_from_ba`, che per nome viene dopo e quindi legge già la
copia. Un'istanza che non esiste lascia il PDP vuoto, e risponde la chiave esterna verso l'istanza.

L'istanza del cliente non cambia dopo la nascita: la copia si rifà a ogni scrittura per seguire il PDP
dell'istanza, non un'istanza diversa.

---

### Il PDP dell'istanza che cambia

Un'istanza con un cliente riceve solo il suo primo PDP (`E_ISTANZA_PDP_CON_CLIENTE`). Quando succede, il trigger delle
istanze (`anagrafiche.trgfn_istanze_utilities_ricalcola_catena`) scrive subito i suoi clienti: la copia non aspetta la
loro prossima scrittura. È l'unico momento in cui il PDP di un cliente cambia, e la catena la ricalcola quel trigger.

---

### Test

* `db/pgtap/anagrafiche/test-clienti-sync-utility-pdp-policy.sql` — il cliente col PDP dell'istanza e il
  cliente senza PDP.
* `db/pgtap/anagrafiche/test-fn-crea-cliente-v1.sql` — il cliente creato su un'istanza senza PDP.

---

{% include-markdown "signature-core.md" %}
