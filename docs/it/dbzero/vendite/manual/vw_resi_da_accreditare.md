## 📘 Documentazione Concettuale – Vista `vendite.vw_resi_da_accreditare`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.resi_righe](/dbzero/vendite/tabelle/resi_righe) — la riga di reso
> * [vendite.resi_righe_rinunce](/dbzero/vendite/tabelle/resi_righe_rinunce) — ciò che rende dovuto un accredito facoltativo
> * [config.tipi_reso](/dbzero/config/tabelle/tipi_reso) — se la merce deve tornare al cliente
>
> Approfondimento viste:
>
> * [vendite.vw_partite_merce](/dbzero/vendite/views/vw_partite_merce) — il conto della merce
> * [vendite.vw_resi_righe_effettive](/dbzero/vendite/views/vw_resi_righe_effettive) — la merce davvero tornata
> * [vendite.vw_resi_da_riconsegnare](/dbzero/vendite/views/vw_resi_da_riconsegnare) — l'altra coda dei resi
> * [vendite.vw_dash_backlog_documenti](/dbzero/vendite/views/vw_dash_backlog_documenti) — l'arretrato, che ne prende la parte dovuta
>
> Approfondimento funzioni:
>
> * [vendite.fn_resi_da_accreditare](/dbzero/vendite/funzioni/fn_resi_da_accreditare) — dove sta la regola, e la coda di un solo documento
> * [vendite.fn_accredita_riga_reso](/dbzero/vendite/funzioni/fn_accredita_riga_reso) — il verbo che lavora la coda
> * [script.fn_check_accredito_annullabile](/dbzero/script/funzioni/fn_check_accredito_annullabile) — perché l'accredito non si annulla
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — il reso e l'accredito
> * [Fatturazione](/guide/fatturazione) — la nota di credito

---

### 🎯 Scopo Principale

La coda degli accrediti: le righe di merce resa che al cliente risulta ancora fatturata.

Una riga della vista è una riga di reso. Dice che cosa è successo («fatturati 10, tenuti 7») e quanto si deve accreditare; il verbo è `vendite.fn_accredita_riga_reso`.

---

### La vista è tutta la coda

La regola sta nella funzione `vendite.fn_resi_da_accreditare`, e la vista ne è la proiezione senza filtro. Chi lavora **un** documento chiama la funzione con quel documento: qui pagherebbe il conto di tutti i resi. Chi vuole tutto, la lista della coda e l'arretrato, legge la vista.

⚠️ La vista elenca le colonne per nome e ridà ai testi la loro lunghezza: il risultato di una funzione la perde, e il contratto cambierebbe in silenzio.

---

### ⭐ Decide il conto, non il tipo di reso

La domanda è «il conto è in rosso?»: entra la merce **fatturata per più di quanto il cliente tenga**, e l'accredito dovuto è la differenza.

* Una riga a credito su merce mai fatturata **non entra**: non c'è niente da accreditare.
* Una riga per riconsegna su merce già fatturata **entra**: finché la merce non riesce, il cliente ha pagato pezzi che non ha.

---

### La partita è la riga di bolla

Il conto si tiene per riga di bolla, che ogni riga di reso ha. La riga d'ordine è facoltativa: serve a risalire all'ordine quando c'è, e non è la chiave. Ne segue che:

* la merce resa da una bolla senza ordine è in coda come le altre, con la riga d'ordine vuota;
* i kit ci sono, con la quantità contata in kit;
* su un ordine evaso con più bolle l'accredito sta sulla bolla da cui la merce è tornata. Un reso di merce non fatturata di una bolla non diluisce l'accredito dovuto su un'altra.

---

### Più resi sulla stessa riga di bolla

L'accredito della partita si divide fra le righe di reso **in ordine di arrivo**, ciascuna fino alla quantità che ha reso e che non è ancora stata accreditata. Chi non riceve niente non è in coda.

⭐ Si toglie il **già accreditato**, ed è ciò che tiene giusta la divisione nel tempo. Senza, una riga accreditata tornerebbe a chiedere la quota della riga che viene dopo, e quella uscirebbe dalla coda senza che nessuno possa più accreditarla.

Per la stessa ragione una riga accreditata per tutto ciò che ha reso esce dalla coda **nel momento del verbo**, non quando nasce la nota di credito.

---

### `DOVUTA` e `FACOLTATIVA`

| Etichetta | Quando | Natura |
| --- | --- | --- |
| `DOVUTA` | reso a credito, oppure reso per riconsegna di cui non resta niente da rispedire | un obbligo: è arretrato |
| `FACOLTATIVA` | reso per riconsegna di cui resta ancora qualcosa | una scelta: la merce può ancora tornare al cliente |

Il tipo di reso da solo non basta: se la riconsegna è stata chiusa con una rinuncia la merce non torna, e l'accredito non è più una scelta.

⚠️ **Una rinuncia cambia l'etichetta, mai l'importo.** Il conto della merce non guarda le rinunce. Se dopo una chiusura l'importo cambiasse, o la riga uscisse dalla coda, vorrebbe dire che le rinunce sono state tolte nel posto sbagliato.

La riga rispedita per intero esce da sé: la merce è di nuovo dal cliente, e il conto torna in pari.

Nell'arretrato dei cruscotti va solo la `DOVUTA` (motivo `MERCE_RESA_GIA_FATTURATA`, da recuperare).

---

### I blocchi dei due pulsanti

Le liste spengono i pulsanti coi codici che hanno in riga:

* **accredita**: `blocco_codice` vale `GIA_ACCREDITATO` se sulla riga c'è già un accredito. Accanto sta la quantità già accreditata, in unità di merce;
* **annulla l'accredito**: `annullo_blocco_codice`, dalla stessa check che ferma il verbo. Vuoto vuol dire ammesso.

---

### Ordinare per numero

La stringa del numero non dà l'ordine giusto quando le cifre del registro aumentano. Per questo la vista porta, per il reso e per la bolla, l'anno e il progressivo (per la bolla anche la serie). Il progressivo è il numero nudo del contatore: è vuoto senza numero, o se il numero non viene dal registro.

---

### Perimetro

Vale la policy di chi legge, attraverso la funzione e le tabelle sotto. L'azienda è esposta anche come colonna, per il filtro dell'applicazione. ⚠️ Chi ricrea la vista deve ridichiarare `security_invoker`.

---

### ⚠️ Che cosa oggi non copre

**Quando il dovuto è meno di ciò che è stato reso, fra l'accredito e l'emissione la coda offre ancora una quota già impegnata.** Il conto della merce scende solo quando la rettifica diventa una riga da fatturare. Nel frattempo la
divisione toglie dalla riga accreditata i pezzi già accreditati, ma riparte dal dovuto intero della partita.

Un esempio: dovuto 3, due resi da 4 e da 3. Il primo prende 3 e il secondo è fuori. Accreditato il primo, e prima dell'emissione, la coda mostra il primo con 1 (col pulsante spento) e il secondo con 2, **senza blocco**. Dopo l'emissione la
coda è vuota, com'è giusto.

Il verbo legge la stessa coda, e guarda se c'è un dovuto, non se la riga è già stata accreditata. Il caso in cui ogni riga si accredita per tutto ciò che ha reso è a posto.

---

### Test

* `db/pgtap/vendite/test-vw-resi-da-accreditare-contatore-v1.sql` — chi entra e chi no, le due etichette, la divisione fra più resi, la merce senza ordine, due bolle dello stesso ordine.
* `db/pgtap/vendite/test-fn-resi-da-accreditare-chiusura-v1.sql` — la vista come proiezione della funzione, e la lunghezza dei testi.
* `db/pgtap/vendite/test-resi-rinunce-scenario-v1.sql` — la rinuncia cambia l'etichetta a importo invariato.
* `db/pgtap/vendite/test-vw-dash-backlog-resi-v1.sql` — la parte che va nell'arretrato.

---

### Note di migrazione

* 2026-07-18 — la coda chiede se il conto è in rosso; prima elencava tutte le righe a credito confermate (brief-db-fatturazione-ddt-resi).
* 2026-07-26 — l'etichetta guarda se resta qualcosa da riconsegnare.
* 2026-08-17 — la partita diventa la riga di bolla; prima era la riga d'ordine, e la merce senza ordine usciva dal conto senza errore.
* 2026-08-18 — la divisione fra i resi toglie il già accreditato; arrivano i codici di blocco.
* 2026-09-21 — la regola passa in `vendite.fn_resi_da_accreditare` (brief-db-partita-merce-per-documento).

---

{% include-markdown "signature-core.md" %}
