## 📘 Documentazione Concettuale – Funzione `vendite.fn_push_offerta_a_contratto`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.offerte_commerciali](/dbzero/vendite/tabelle/offerte_commerciali) — l'offerta accettata, il documento d'origine
> * [vendite.offerte_commerciali_eccezioni](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni) — le eccezioni, che diventano righe del contratto
> * [vendite.contratti](/dbzero/vendite/tabelle/contratti) — il contratto generato
> * [vendite.contratti_righe](/dbzero/vendite/tabelle/contratti_righe) — le righe, con la provenienza dall'eccezione
> * [vendite.contratti_righe_componenti](/dbzero/vendite/tabelle/contratti_righe_componenti) — i componenti copiati
> * [vendite.contratti_utilities](/dbzero/vendite/tabelle/contratti_utilities) — la scheda di fornitura del contratto
> * [vendite.contratti_indirizzi](/dbzero/vendite/tabelle/contratti_indirizzi) — gli indirizzi del contratto
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — il catalogo dei tipi di documento d'origine
> * [pratiche.pratiche_sorgenti](/dbzero/pratiche/tabelle/pratiche_sorgenti) — l'aggancio facoltativo alla pratica
>
> Approfondimento funzioni:
>
> * [vendite.fn_offerta_documenti_vivi](/dbzero/vendite/funzioni/fn_offerta_documenti_vivi) — i documenti vivi generati da un'offerta, sede unica del controllo
> * [script.fn_sorgente_provenienza](/dbzero/script/funzioni/fn_sorgente_provenienza) — la provenienza da scrivere, con la chiave del tipo
> * [vendite.fn_genera_ordine_da_offerta](/dbzero/vendite/funzioni/fn_genera_ordine_da_offerta) — il verbo gemello, che genera l'ordine
> * [vendite.fn_contratto_sovrapposto](/dbzero/vendite/funzioni/fn_contratto_sovrapposto) — il rilevamento della sovrapposizione
> * [vendite.fn_chiudi_contratto_per_successione](/dbzero/vendite/funzioni/fn_chiudi_contratto_per_successione) — la chiusura per successione
> * [vendite.trgfn_contratti_snapshot_precontrattuali](/dbzero/vendite/funzioni/trgfn_contratti_snapshot_precontrattuali) — la scheda di fornitura dall'anagrafica
> * [script.fn_available_actions_offerta](/dbzero/script/funzioni/fn_available_actions_offerta) — le azioni disponibili sull'offerta
>
> Guide:
>
> * [Gestione offerte commerciali](/guide/gestione-offerte-commerciali) — il passaggio a contratto nel ciclo dell'offerta
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — il modello della provenienza

---

### 🎯 Scopo Principale

Genera un contratto in bozza da un'offerta commerciale accettata, con le sue eccezioni, i componenti, gli indirizzi e la scheda di fornitura, e ne restituisce l'id.

Se per la stessa fornitura c'è già un contratto che si sovrappone, si ferma e lo dice; con la conferma dell'operatore accorcia prima quello. È tutto in una
transazione.

---

### Un'offerta genera al più un documento vivo

* **Solo da un'offerta accettata**: ogni altro stato è rifiutato (`E_OFFERTA_PUSH_STATO_NON_AMMESSO`).
* **Contratto e ordine sono alternativi.** Se l'offerta ha già un contratto o un ordine vivo il verbo si ferma, e l'errore porta **il documento già generato**, non
  l'offerta: è lì che l'operatore deve andare.
* **Un documento annullato non consuma l'offerta**: conserva la provenienza, ma non conta. Dopo l'annullo l'offerta può generarne un altro.
* **La rete**: due indici unici rendono impossibile un secondo documento vivo dello stesso tipo. Un vincolo che incroci contratti e ordini non c'è: quella gara la
  chiudono i due verbi.
* ⭐ **I due verbi si mettono in fila sull'offerta**: la bloccano prima di cercarne i documenti vivi. Se due operatori generano insieme un contratto e un ordine, il
  secondo aspetta, vede il documento del primo e riceve l'errore di dominio.

---

### La provenienza: sul contratto e su ogni riga

Il contratto dichiara di nascere dall'offerta: il tipo `OFFERTA_COMMERCIALE` e la chiave che quel tipo vuole. Ogni riga porta la stessa provenienza e in più
**l'eccezione** da cui è stata copiata. È l'unico legame fra i due documenti: lo leggono il controllo dei documenti vivi, la genealogia e le liste.

---

### Che cosa passa al contratto

* **Testata**: cliente, fornitura, azienda, listino, variazione globale, regole del canone (anticipato o normale, mese di partenza), `meta`. La validità
  dell'offerta diventa il periodo del contratto.
* **Prezzi bloccati**: la scelta passa sempre; la versione di listino che il cliente ha firmato solo se i prezzi sono bloccati. Altrimenti il contratto segue il
  listino.
* **Eccezioni**: una riga ciascuna, anche quelle spente, ognuna coi suoi componenti, anche spenti. Prezzi, quantità e provenienza del prezzo restano uguali.
* **Approvazioni del prezzo**: stato e pratica passano com'erano, sulle righe e sui componenti. Ciò che è stato approvato in offerta non si riapprova.
* **Scheda di fornitura**: il contratto appena nato ne ha già una dall'anagrafica; quella dell'offerta la sovrascrive, perché sono i dati negoziati.
* **Indirizzi**: quelli dei tipi che il contratto ammette.
* **La pratica**, se chi chiama la indica: il contratto entra fra i documenti collegati. L'evento sul giornale della pratica lo registra l'applicazione.

**Non passano** le note, né di testata né di riga. Data, numero, categoria del cliente e valuta li decide il contratto, come per ogni contratto nuovo.

---

### La successione: il contratto in corso si accorcia

Prima di scrivere il contratto, il verbo prende un lucchetto sulla combinazione di billing account, istanza, utility e ambito, così due operatori non lavorano
insieme sulla stessa fornitura, e cerca un contratto vincolante (né bozza né annullato) che si sovrapponga alla validità dell'offerta.

* **Nessuno**: si crea il contratto.
* **Uno, senza conferma**: `E_CONTRATTO_OVERLAP_ESISTENTE` col suo numero, e non si scrive niente. È il caso con cui il frontend mostra il conflitto e chiede.
* **Uno, con la conferma**: quel contratto si accorcia al giorno prima dell'inizio del nuovo, poi si crea il nuovo. Non si annulla e resta attivo: lo cesserà la chiusura
  per scadenze quando la data arriva.

⚠️ La ricerca usa l'ambito `COMMODITY`, lo stesso che il contratto prende per default perché il verbo non lo scrive. Le due cose vanno cambiate insieme.

---

### ⚠️ Che cosa oggi non copre

* **La valuta non passa.** Il contratto la ricalcola da capo: se l'offerta ne aveva una diversa dal default, gli importi restano e la moneta cambia, senza un errore
  (OC-1).
* **Il contratto in corso si accorcia subito**, per far nascere una bozza. Una bozza però può sovrapporsi, e non ne avrebbe bisogno fino all'attivazione. Se poi la
  bozza si annulla, il contratto accorciato resta accorciato, e niente lo segnala (OC-5).
* **Se l'offerta copre due contratti**, la conferma ne accorcia uno solo: l'altro si scopre all'attivazione. La traduzione dell'errore del vincolo, che il verbo
  tiene come rete, non scatta mai, perché una bozza non entra nel vincolo (OC-9).
* **La data della chiusura non si confronta con oggi** e non si chiede l'azione che la cessazione chiede: un'offerta con l'inizio nel passato accorcia un contratto
  attivo all'indietro (OC-6).
* **Un listino cambiato dopo l'emissione può fermare il passaggio** col pulsante acceso. L'azione si accende giudicando le righe sulla versione congelata
  nell'offerta; senza prezzi bloccati il contratto le giudica su quella di oggi, e può rifiutare un'aggiunta ormai a listino o un'eccezione su un articolo uscito (OC-7).
* **Due messaggi mostrano l'id** dell'offerta invece del suo codice: «ha già generato il contratto» e «ha già generato un ordine» (OC-10).

---

### Codici errore

| Codice | Quando |
| --- | --- |
| `E_PARAMETRO_INVALIDO` | l'offerta non è indicata |
| `E_OFFERTA_NON_TROVATA` | l'offerta non c'è, o è fuori perimetro |
| `E_OFFERTA_PUSH_STATO_NON_AMMESSO` | l'offerta non è accettata |
| `E_OFFERTA_CONTRATTO_GIA_GENERATO` | l'offerta ha già un contratto vivo |
| `E_OFFERTA_ORDINE_GIA_GENERATO` | l'offerta ha già un ordine vivo |
| `E_CONTRATTO_OVERLAP_ESISTENTE` | c'è un contratto vincolante sovrapposto e non si è confermata la successione |
| `E_CONTRATTO_SUCCESSIONE_DATA_INVALIDA` | il contratto da accorciare comincia insieme al nuovo, o dopo |
| `E_SORG_CONF` | il tipo di documento non è nel catalogo delle sorgenti |

Passano col loro codice anche i rifiuti delle regole del contratto e delle sue righe.

---

### Test

* `db/pgtap/vendite/offerte_commerciali/test_fn_push_offerta_a_contratto.sql` — il contratto in bozza, la doppia invocazione, gli stati non ammessi, l'offerta che
  ha già un ordine.
* `db/pgtap/vendite/offerte_commerciali/test_fn_push_offerta_successione.sql` — la sovrapposizione, con e senza conferma.
* `db/pgtap/vendite/offerte_commerciali/test-push-offerta-lucchetti-v1.sql` — i due verbi bloccano l'offerta prima di cercarne i documenti, e il lucchetto sulla
  combinazione viene prima della ricerca.
* `db/pgtap/vendite/test-contratto-prezzi-bloccati-v1.sql` — la versione firmata.
* `db/pgtap/vendite/test-provenienza-prezzo-copie-v1.sql` — la provenienza del prezzo.

---

### Note di migrazione

* 2026-05-31 — arriva la successione dei contratti. Allora anche le bozze entravano nel vincolo di sovrapposizione, da cui sono uscite poco dopo.
* 2026-06-08 — contratto e ordine dalla stessa offerta si escludono.
* 2026-10-11 — contano solo i documenti vivi: un annullato non consuma l'offerta.
* 2026-11-06 — la provenienza prende il posto della colonna `offerta_id` del contratto, e le righe dichiarano l'eccezione d'origine
  (brief-db-sorgente-documento-e-riga).
* 2026-12-15 — il verbo blocca l'offerta. Prima la leggeva soltanto, e un push e una generazione d'ordine insieme potevano lasciare due documenti vivi
  (brief-db-revisione-anagrafiche-fix).
* 2026-12-17 — la versione di listino passa solo a prezzi bloccati (brief-db-listino-versione-chiusa-dalle-date).

---

{% include-markdown "signature-core.md" %}
