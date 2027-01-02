## 📘 Documentazione Concettuale – Tabella `vendite.offerte_commerciali`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.offerte_commerciali_eccezioni](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni) — le eccezioni articolo per articolo
> * [vendite.offerte_commerciali_utilities](/dbzero/vendite/tabelle/offerte_commerciali_utilities) — la scheda di fornitura
> * [vendite.offerte_commerciali_indirizzi](/dbzero/vendite/tabelle/offerte_commerciali_indirizzi) — gli indirizzi
> * [vendite.note_offerte_commerciali](/dbzero/vendite/tabelle/note_offerte_commerciali) — le note
> * [vendite.contratti](/dbzero/vendite/tabelle/contratti) — il contratto che l'offerta può generare
> * [vendite.ordini](/dbzero/vendite/tabelle/ordini) — l'ordine che l'offerta può generare, in alternativa al contratto
> * [config.stati_doc_offerte](/dbzero/config/tabelle/stati_doc_offerte) — gli stati del documento
> * [config.stati_doc_offerte_transizioni](/dbzero/config/tabelle/stati_doc_offerte_transizioni) — la matrice dei passaggi
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — il catalogo dei tipi di documento, dove l'offerta è `OFFERTA_COMMERCIALE`
> * [vendite.listini](/dbzero/vendite/tabelle/listini) — il listino proposto
> * [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) — la versione congelata all'emissione
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — l'intestatario economico
> * [anagrafiche.istanze_utilities](/dbzero/anagrafiche/tabelle/istanze_utilities) — il punto di fornitura
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — l'azienda
>
> Approfondimento viste:
>
> * [vendite.vw_offerte_commerciali_lista](/dbzero/vendite/views/vw_offerte_commerciali_lista) — la lista delle offerte
>
> Approfondimento funzioni:
>
> * [vendite.fn_cambia_stato_offerta](/dbzero/vendite/funzioni/fn_cambia_stato_offerta) — il verbo di stato
> * [vendite.fn_annulla_offerta](/dbzero/vendite/funzioni/fn_annulla_offerta) — l'annullo, con la conferma dei legami
> * [vendite.fn_crea_revisione_offerta](/dbzero/vendite/funzioni/fn_crea_revisione_offerta) — la revisione
> * [vendite.fn_offerta_proietta_stato_revisione](/dbzero/vendite/funzioni/fn_offerta_proietta_stato_revisione) — il superamento e il rientro
> * [vendite.trgfn_offerte_commerciali_guard_transizione](/dbzero/vendite/funzioni/trgfn_offerte_commerciali_guard_transizione) — le condizioni dei passaggi
> * [vendite.fn_push_offerta_a_contratto](/dbzero/vendite/funzioni/fn_push_offerta_a_contratto) — il contratto
> * [vendite.fn_genera_ordine_da_offerta](/dbzero/vendite/funzioni/fn_genera_ordine_da_offerta) — l'ordine
> * [vendite.fn_offerta_documenti_vivi](/dbzero/vendite/funzioni/fn_offerta_documenti_vivi) — i documenti vivi nati dall'offerta
> * [vendite.fn_offerta_scaduta](/dbzero/vendite/funzioni/fn_offerta_scaduta) — la scadenza
>
> Guide:
>
> * [Gestione offerte commerciali](/guide/gestione-offerte-commerciali) — l'offerta dalla bozza al contratto
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — verbi, stati e legami comuni a tutti i documenti
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — il modello della provenienza

---

### 🎯 Scopo Principale

La testata dell'offerta commerciale: il documento che propone a un cliente le condizioni quadro di una fornitura, prima del contratto.

Il preventivo vende una cosa una volta; l'offerta propone un listino, con le sue eccezioni, per una fornitura. Una volta accettata diventa un contratto **oppure** un ordine.

---

### Una fornitura sola per offerta

Billing account, istanza e utility sono obbligatori, uno per offerta, e devono andare d'accordo fra loro. Chi propone due utility fa due offerte.

Azienda emittente e utility si scelgono alla creazione e non si cambiano, nemmeno in bozza. Billing account e istanza si cambiano in bozza: indirizzi d'anagrafica e
scheda di fornitura seguono allora il cliente nuovo.

---

### Gli stati, e chi li scrive

| Da | A | Chi lo fa | Che cosa succede |
| --- | --- | --- | --- |
| BOZZA | EMESSA | l'operatore, con l'azione `emetti_offerta` | la versione di listino si congela; si scrive `data_emissione` |
| BOZZA | ANNULLATA | l'operatore, con la motivazione | ritiro interno; `data_annullamento` |
| EMESSA | ACCETTATA | l'operatore | si può generare il contratto o l'ordine; `data_accettazione` |
| EMESSA | RIFIUTATA | l'operatore, con la motivazione | il no del cliente; `data_rifiuto` |
| ACCETTATA | ANNULLATA | l'operatore con `emetti_offerta`, con la motivazione | l'uscita quando l'offerta non si trasforma: solo senza un contratto o un ordine vivo |
| EMESSA | SUPERATA | il sistema | è nata una revisione |
| SUPERATA | EMESSA | il sistema | l'ultima revisione viva è stata annullata, o cancellata |

Un'offerta nasce sempre in bozza. Poi lo stato lo scrivono solo i verbi e, per gli ultimi due passaggi, la proiezione delle revisioni: un aggiornamento diretto
della colonna è rifiutato (`E_DOC_STATO_SOLO_DAL_VERBO`).

Da RIFIUTATA e ANNULLATA non si esce. ACCETTATA **non** è un punto d'arrivo: si trasforma, oppure si annulla.

L'emissione rifiuta un'offerta che non ha un listino coi prezzi, che ha prezzi non autorizzati, indirizzi che non sono del cliente, righe che le regole di oggi
non ammettono, o un kit col prezzo negoziato senza componenti. ⭐ Si giudica lì e non solo quando la riga si scrive, perché quelle regole dipendono da dati fuori
dalla riga, che nel frattempo cambiano.

`motivazione_rifiuto` è il motivo di ogni chiusura negativa, rifiuto e annullo. Le due date sono distinte perché il no del cliente e il ritiro interno si contano
separatamente. La motivazione ha una colonna sua, e non sta in `meta`, perché si legge in lista e si esporta.

---

### Il listino e i prezzi

* Il **listino** è obbligatorio, della stessa utility e della stessa azienda dell'offerta (`E_DOC_LISTINO_UTILITY_DIVERSA`, `E_DOC_LISTINO_EMITTENTE_DIVERSO`). Il
  controllo scatta alla nascita e quando uno dei tre cambia; le offerte già scritte non si rigiudicano. La tendina del form legge la stessa regola.
* La **versione** in bozza è di norma vuota: l'offerta vive su quella in vigore. L'emissione la **congela**: se è vuota scrive quella in vigore oggi, e si ferma solo
  se non ce n'è una. Una versione già indicata si tiene, purché non sia in bozza né finita.
* La **variazione globale** è una percentuale o un valore fisso sui prezzi del listino. Se c'è il tipo c'è il valore; senza tipo il valore è vuoto o zero.
* I **prezzi bloccati** (`listino_versione_bloccata`) sono una promessa al cliente: il contratto che nasce da qui tiene la versione firmata. Senza, il contratto
  segue il listino. Si sceglie in bozza.

Gli scostamenti articolo per articolo stanno nelle eccezioni.

---

### La valuta

Se chi crea non la indica la dà `vendite.fn_get_valuta_id`: quella del billing account, poi dell'azienda, poi del gestore. Se nessuno ne ha una l'offerta non nasce
(`E_CONFIG_MANCANTE`). È una fotografia alla nascita, e fuori bozza è ferma.

---

### Codice, uid e data

* Il **codice** (`OFC-` e un numero) lo dà il generatore dei codici, e non si cambia.
* L'**uid** è la chiave con cui l'offerta si riconosce come documento d'origine: chi nasce da lei, contratto o ordine, la scrive nella sua provenienza.
* La **data** è il giorno che l'offerta porta scritto. Se non si indica è oggi; si cambia in bozza e si ferma con l'emissione. Una revisione nasce con la data di
  oggi, non con quella della precedente.

⚠️ La data non è `data_emissione`, che è l'istante in cui l'offerta è passata a emessa ed è vuota in bozza: è un fatto di processo, e lo scrive il sistema.

---

### La scadenza è un avviso

`validita_dal` e `validita_al` sono la finestra proposta al cliente, e diventano il periodo del contratto. Un'offerta con la validità passata **resta accettabile**: la
lista la segnala come scaduta, ma nessun automatismo ne cambia lo stato.

---

### Le revisioni

Un'offerta emessa non si modifica: se ne fa una revisione. Ogni revisione è un'offerta con un suo codice, il numero successivo e il rimando alla precedente
(`revisione_padre_id`), che passa a superata.

`revisione_radice_id` è l'identità di tutta la catena: la prima offerta, uguale per tutte le sue revisioni. La scrive il database, e il valore che passa chi
crea non conta. La catena non si riscrive (`E_OFFERTA_REVISIONE_CATENA_IMMUTABILE`); una revisione di un'offerta che non c'è, o che chi crea non vede, non nasce
(`E_OFFERTA_REVISIONE_PADRE_NON_TROVATO`).

---

### Un'offerta genera al più un documento vivo

Un contratto o un ordine, non tutti e due. Lo dice `vendite.fn_offerta_documenti_vivi`, e due indici unici tengono la regola per ciascun tipo. Un documento
**annullato** non consuma l'offerta: si può generare di nuovo.

⭐ Offerta e contratto hanno la stessa struttura di proposito: le condizioni negoziate passano da una all'altro senza conversioni.

---

### Che cosa si cambia fuori bozza

Cliente, condizioni, validità, data e valuta sono fermi dall'emissione. `meta` e la motivazione si scrivono ancora in EMESSA e ACCETTATA, e poi si fermano
(`E_DOC_CHIUSO`). Eccezioni, componenti, indirizzi e scheda di fornitura si toccano solo in bozza.

Si cancella solo la bozza **vuota**, senza eccezioni attive. Un'offerta citata da un contratto o da un ordine non si cancella.

---

### ⚠️ Che cosa oggi non copre

* **La valuta scelta non si trasmette** né alla revisione né al contratto: tutti e due la ricalcolano da capo, e un'offerta in una valuta diversa dal default
  cambia moneta a importi invariati, senza un errore (OC-1). L'ordine invece la copia.
* **Due revisioni insieme.** Il verbo che crea la revisione non blocca l'offerta, e nessun vincolo ammette una sola revisione viva per offerta precedente (OC-8).
* **Un'offerta accettata può non trasformarsi più.** Se dopo l'emissione esce una versione nuova del listino, una riga che l'offerta ammetteva può essere rifiutata dal
  contratto; «Genera contratto» resta acceso e risponde con un errore (OC-7).

---

### Test

* `db/pgtap/vendite/test-offerta-al-modello-v1.sql` — i verbi, la porta sullo stato, le revisioni.
* `db/pgtap/vendite/offerte_commerciali/test_offerte_commerciali_state_machine.sql` — la matrice.
* `db/pgtap/vendite/offerte_commerciali/test-offerta-emissione-congela-listino-v1.sql` — la versione congelata.
* `db/pgtap/vendite/offerte_commerciali/test_offerte_commerciali_end_to_end.sql` — dalla bozza al contratto.
* `db/pgtap/vendite/offerte_commerciali/test-offerte-revisione-radice.sql` — la catena delle revisioni.
* `db/pgtap/vendite/offerte_commerciali/test-offerta-data-documento-v1.sql` — la data del documento.

---

### Note di migrazione

* 2026-05-29 — arriva la valuta, fotografata alla nascita.
* 2026-10-21 — un'offerta accettata si può annullare, e l'emissione giudica anche le righe (brief-db-offerta-emissione-ed-erogazione).
* 2026-10-26 — lo stato si cambia solo dai verbi, e l'annullo di una revisione si conferma (brief-modello-documento-vendita).
* 2026-11-06 — il legame col contratto è la provenienza: si ritira `vendite.contratti.offerta_id`, e l'unicità vale sui soli documenti vivi
  (brief-db-sorgente-documento-e-riga).
* 2026-12-17 — arrivano i prezzi bloccati (brief-db-listino-versione-chiusa-dalle-date).

---

{% include-markdown "signature-core.md" %}
