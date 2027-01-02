## 📘 Documentazione Concettuale – Funzione `vendite.fn_build_fattura_key`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.attivita_fatturabili](/dbzero/vendite/tabelle/attivita_fatturabili) — l'attività da cui si parte
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la testata che porta gli stessi elementi
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il conto, e il suo padre
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — il registro
>
> Approfondimento funzioni:
>
> * [vendite.fn_get_or_create_fattura_header](/dbzero/vendite/funzioni/fn_get_or_create_fattura_header) — usa la chiave per trovare o creare la testata
> * [vendite.fn_resolve_registro_documento](/dbzero/vendite/funzioni/fn_resolve_registro_documento) — registro, serie, emittente e utility
> * [vendite.fn_resolve_termini_pagamento](/dbzero/vendite/funzioni/fn_resolve_termini_pagamento) — le condizioni di pagamento
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — come le attività diventano fatture

---

### 🎯 Scopo Principale

Costruisce la **chiave del documento** di un'attività fatturabile: due attività con la stessa chiave finiscono sulla stessa fattura, due
con chiavi diverse su due fatture.

---

### Gli undici elementi

| Elemento | Da dove viene |
| --- | --- |
| billing account | il **padre**, se il conto dell'attività ne ha uno; altrimenti il conto stesso |
| tipo di documento, natura, valuta | dall'attività |
| utility | dal billing account **dell'attività** |
| emittente | dal billing account di fatturazione |
| registro e serie | dalla ricerca del registro, per tipo, natura, utility ed emittente |
| reseller | dal billing account di fatturazione |
| termine e modalità di pagamento | dalla catena unica delle condizioni di pagamento |

⛔ **Da qui in giù si usano tutti e undici.** Chi separa nella chiave e non separa nella ricerca della testata **annulla le due metà** e fa
tornare le attività nella stessa fattura.

⚠️ **Il conto di fatturazione e la utility vengono da due conti diversi**: il primo è il padre, la seconda è della riga. Scambiarli non
dà errore, dà un registro sbagliato in silenzio.

---

### ⭐ La nota di credito si separa da sé

Natura e serie sono nella chiave: due attività di natura diversa hanno chiavi diverse, quindi **testate diverse**, quindi registro e
numerazione diversi, senza codice scritto per la nota di credito.

⚠️ Per questo **un lotto può contenere documenti di natura diversa**: chi lo legge non deve assumere «sono tutte fatture», e la
numerazione li numera ciascuno sul suo registro.

---

### ⭐ Il registro si risolve in un posto solo

Registro, serie, emittente e utility arrivano da `vendite.fn_resolve_registro_documento`, la stessa funzione che usano le viste della
competenza per la «data prevista». La lista e il documento coincidono perché leggono la stessa risposta, non perché due copie si
comportano uguale.

Il registro dipende anche da utility ed emittente: un registro intestato a un'azienda si raggiunge solo passandoli.

---

### La ricerca non ferma, la chiave sì

La ricerca del registro risponde «vuoto» quando non trova, perché la usano anche delle viste. Qui si sta **costruendo un documento**, e un
buco di configurazione deve fermare. Quando manca l'emittente o il registro, la funzione richiama quelle che sollevano, così il messaggio
è il loro e non una copia.

⚠️ L'ordine conta: prima l'emittente, poi il registro. Al contrario, un conto senza emittente leggerebbe «registro non risolto».

---

### Il reseller

È quello del billing account di fatturazione, se c'è. Padre e figli hanno lo stesso reseller, quindi vale per ogni riga. Due conti con
reseller diversi hanno fatture diverse perché sono due conti.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — id dell'attività mancante o non positivo.
* `E_VALORE_MANCANTE` — l'attività o il suo billing account non ci sono, o non si vedono.
* Quelli dell'emittente, del registro e delle condizioni di pagamento, che passano di qui.

---

### Test

* `db/pgtap/vendite/test-chiave-fattura-tre-specchi-v1.sql` — gli undici elementi, nella ricerca e nella testata.
* `db/pgtap/vendite/test-registri-per-emittente-v1.sql` — i registri intestati a un emittente.
* `db/pgtap/anagrafiche/test-reseller-billing-account-v1.sql` — il reseller nella chiave.

---

### Note di migrazione

* 2026-08-18 — la chiave passa da nove a undici elementi, con natura e serie; il registro si cerca passando anche utility ed
  emittente. Prima si cercava per il solo tipo di documento, e un registro intestato a un'azienda non veniva mai scelto
  (brief-design-note-credito-resi).
* 2026-08-26 — la ricerca del registro passa alla funzione comune con le viste (brief-db-registro-e-data-prevista-in-competenza).

---

{% include-markdown "signature-core.md" %}
