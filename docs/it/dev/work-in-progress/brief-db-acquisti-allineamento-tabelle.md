# Brief DB — Acquisti, parte prima: le tabelle allineate alla vendita

## ⏭️ Chi riparte — aggiornato al 2026-12-27

**Riparte: Tid**, con le sette decisioni del §7 e il via al giro 1.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ sessione DB | Il riscontro delle differenze sul catalogo di oggi (2026-12-11) | §2, §3 | — |
| 2 | Tid | Le decisioni Q1 … Q7, il via e il range dei numeri | §7 | 1 |
| 3 | sessione DB | Giri 1 … 5, coi pgTAP | §5, §6 | 2 (il [fornitore per azienda](../work-done/2026/brief-db-fornitore-per-azienda.md) è applicato, 2026-12-27) |
| 4 | Tid | Apply, pgTAP, rigenerazione della doc | — | 3 |
| 5 | sessione DB | Note di dominio, pagine `manual/`, guide indietro | §9 | 4 |
| 6 | team BE/FE | Il censimento dei lettori di `available_actions` e `can_change_state` sui documenti di vendita | §8-bis.3 | 4 |
| 7 | sessione DB | Il building block delle azioni, e le otto funzioni di vendita che lo chiamano | §8-bis | 5, 6 |
| 8 | team BE/FE | L'adeguamento dei lettori censiti, se ce ne sono | §8-bis.3 | 7 |
| 9 | sessione DB | Il secondo brief: le funzioni (motore, verbi, capability, numerazione, totali) | §8 | 7 |

**Decisioni aperte di Tid:** Q1 … Q7 (§7).
**Da committare:** niente (2026-12-27).

**Perimetro:** le tabelle di `acquisti`, i trigger che sono building block già pronti da montare, i registri che le
descrivono. Si estende una sola funzione, lo scope delle note (§4.7).
**Fuori dai giri 1 … 5:** ogni funzione nuova (§8), `backend/` e `frontend/`.
**Dopo i giri:** il building block delle azioni dei documenti (§8-bis), che tocca `script` e il contratto letto dal BE/FE.

**Brief vicini verificati:**

* [analisi-simmetria-acquisti-vendite](analisi-simmetria-acquisti-vendite.md): è la madre. Questo brief realizza il suo
  lotto 1a e la parte RLS del lotto 2; le decisioni D-1 … D-18 restano lì.
* [analisi-db-magazzino-carico-e-scarico](../work-done/2026/analisi-db-magazzino-carico-e-scarico.md), lotto 4: la ricezione. Il carico,
  i lotti e i pezzi della riga ricevuta sono suoi (Q3).
* [brief-db-revisione-magazzino](../work-done/2026/brief-db-revisione-magazzino.md) e [listini-fornitori](listini-fornitori.md): oggetti
  diversi, nessuna sovrapposizione.
* [brief-db-fornitore-per-azienda](../work-done/2026/brief-db-fornitore-per-azienda.md) (aggiunto il 2026-12-27): il fornitore diventa una
  riga per azienda, e `fornitori(soggetto_ruolo_id)` smette di essere unico. Da lì viene la Q1 riscritta (D-F-1). Quel
  brief è **chiuso** (2026-12-27): il giro che monta le FK verso `fornitori` non lo aspetta più.

**Guide verificate** (`scripts/guide_coinvolte.py`, 2026-12-11):

| Guida | Esito |
| --- | --- |
| [modello-documento-di-vendita](/guide/modello-documento-di-vendita) §9 | **coerente** per le tabelle: «stessi building block», quindi stessi nomi di colonna. Per gli stati contrasta con D-3: si scioglie nel secondo brief (§8) |
| [sorgente-polimorfa](/guide/sorgente-polimorfa) | **coerente**: gli acquisti ci entrano. Al giro 2 si toglie ciò che li dice fuori |
| [architettura-multi-face-auth](/guide/architettura-multi-face-auth) | **guida indietro** dopo il giro 4: dice che le policy del fornitore sono «scritte ma non attive» e che la RLS si accende con le API del fornitore. D-2 (Tid, 2026-09-02) la accende prima, per l'operatore |
| [storicizzazione-tabelle](/guide/storicizzazione-tabelle) | **coerente**: cambia solo la mappa dello scope (§4.8) |
| [automazione-db](/guide/automazione-db) | **coerente**: i trigger generati si rigenerano dopo i rinomini (§5, avvertenza) |
| [gestione-degli-indirizzi](/guide/gestione-degli-indirizzi) | **guida indietro** dopo il giro 1: elenca i soli satelliti di vendita |
| nota [`_dominio-acquisti`](/dbzero/acquisti/_dominio-acquisti) | **nota indietro** dopo ogni giro: descrive la provenienza e il DDT di oggi |

---

## 1. In due parole

Le tabelle degli acquisti sono del 2025. Da allora la vendita ha cambiato grammatica: la provenienza, le quantità con la
loro unità, gli indirizzi in un satellite, l'emittente, la protezione per riga. I building block di oggi chiedono
**quelle colonne, con quei nomi**. Finché le tabelle restano come sono, ogni funzione degli acquisti andrebbe scritta
apposta, o due volte.

Questo brief porta le tabelle alla grammatica di oggi. Non copia la vendita: dove l'acquisto è diverso davvero, la
differenza resta e qui è scritta col motivo (§3).

La regola con cui si decide ogni riga:

* una colonna che un **building block comune** legge si chiama come la vuole lui;
* una colonna che dice un fatto **della controparte** porta il suffisso (D-12: non marcato = nostro);
* una colonna che non ha un fatto dietro non si porta, neanche se la vendita ce l'ha.

---

## 2. Che cosa è cambiato rispetto all'analisi

Letto sul catalogo di dbdev il 2026-12-11. Queste voci correggono l'[analisi](analisi-simmetria-acquisti-vendite.md).

| Voce | L'analisi diceva | Oggi |
| --- | --- | --- |
| Sorgenti a catalogo (⑨) | da creare | `ORDINE_ACQUISTO` e `DDT_ACQUISTO` ci sono, con la tabella delle righe. La colonna `sorgente_id` è sulle quattro tabelle e il lato «in uscita» è montato |
| Stato iniziale | da montare | montato sulle due testate (`20261024-12`) |
| `colonna_billing_account` nullable (lotto 1b) | da fare | fatto (`20260914-07`) |
| Flag delle note | `visibile` / `solo_stampa` | `in_stampa` anche sugli acquisti |
| Termine di pagamento | da allineare | fatto (`20261121-04`) |
| Ambito degli indirizzi | `ACQUISTI_ORDINI`, e un `CHECK` da allargare | l'ambito è il codice della sorgente, con FK a `config.sorgenti`: serve **`ORDINE_ACQUISTO`**, e il `CHECK` non c'è più |
| RLS: le policy del fornitore vanno portate a `FOR ALL` (§4.1-bis) | sì | **no**: il modello di vendita è una `FOR ALL` per l'operatore, più una `FOR SELECT` per la controparte. Quelle del fornitore restano `FOR SELECT` |
| Gli stati dell'ordine «parlano vendite» (D-3) | `SPEDITO`, `ALLOCATO`, `FATTURATO`… | dal 2026-11-14 `config.stati_doc_ordini` ha solo `DRAFT`, `CONFERMATO`, `PARZIALMENTE_EVASO`, `EVASO`, `ANNULLATO`. Il primo motivo di D-3 è caduto per l'ordine, non per il DDT (§8) |

**Chi legge oggi le tabelle di `acquisti`.** Nessuna funzione e nessuna vista fuori dallo schema. Dentro: la vista
`vw_note`, il trigger `trgfn_acq_ordini_only_consegna_tipo_con`, lo storico generico. Nessuna FK entrante da altri
schemi. Al 2026-12-11 le tabelle sono vuote: nessun dato da convertire.

---

## 3. Le differenze, una per una

Esito: **A** si allinea · **V** differenza voluta, resta · **F** va col brief delle funzioni · **R** va con la ricezione.

### 3.1 `acquisti.ordini`

| # | Oggi | Vendita | Esito |
| --- | --- | --- | --- |
| O1 | manca l'emittente | `emittente_fiscale_id NOT NULL` → `anagrafiche.emittenti_fiscali(id)` | **A** (D-1) |
| O2 | `uid` annullabile | `NOT NULL` | **A** |
| O3 | manca `registro_id`; unico su `(anno, serie, numero)` | `registro_id` → `vendite.registri_fatturazione`; unico su `(registro_id, anno, serie, numero)` `NULLS NOT DISTINCT`, parziale su `numero IS NOT NULL` | **A** (D-5). Senza il registro due emittenti si contendono lo stesso numero. Se un giorno i registri cambiano schema (D-10) la FK li segue. ⭐ Aggiunta del 2026-12-24 (Tid, D-PN-2 di [brief-db-progressivo-numerico-sui-documenti](../work-done/2026/brief-db-progressivo-numerico-sui-documenti.md)): con il registro l'ordine prende anche il **progressivo come numero**, nella stessa colonna decisa in quel brief per i documenti di vendita |
| O4 | manca il numero del fornitore | nessun gemello | **A** (D-12): `numero_fornitore varchar(40)`, il riferimento della sua conferma d'ordine. Facoltativo, senza unicità |
| O5 | `indirizzo_consegna_id` e `indirizzo_cons_snapshot` in testata | satellite `ordini_indirizzi` | **A** (D-6): §4.2 |
| O6 | provenienza: senza `CHECK` di forma né guard; unico «import» `uq_ordini_v_sorgente_fk` | `CHECK` di forma, guard unico, due indici | **A**: §4.5 |
| O7 | `soggetto_ruolo_id` → `soggetti_ruoli`: qualunque ruolo passa | il cliente lo giudicano i guard | **Q1** (D-18 a) |
| O8 | causale, aspetto dei beni, colli, pesi, volume, addebito trasporto, data di consegna in testata | nessuna: stanno sul DDT | **Q2** |
| O9 | totali `*_atteso`, con `CHECK` non negativi | `imponibile_tot`, … | **V**: l'ordine è un'attesa, il fatto è la fattura del fornitore. Chi li calcola è **F** |
| O10 | nessun billing account, utility, agente, trigger di fatturazione, canale | ci sono | **V**: sono concetti della vendita |
| O11 | `hash_contenuto`, che nessuno scrive né legge | non c'è | **Q7** |
| O12 | manca `is_abortito_snapshot` | serve all'unico «un'offerta, un ordine vivo» | **V**: nessun unico dell'ordine d'acquisto ne ha bisogno. Entra con l'RFQ, se servirà |

### 3.2 `acquisti.ordini_righe` e `acquisti.ddt_righe`

| # | Oggi | Vendita | Esito |
| --- | --- | --- | --- |
| R1 | `qta`, `uom_id` | `quantita`, `qta_operativa`, `uom_operativa_id`, `factor_to_base` | **A**: `script.trgfn_qta_from_operativa` legge e scrive quei quattro nomi. L'unità d'acquisto è già a modello (`articoli_uom_operativa.is_purchase_uom`) |
| R2 | `descrizione varchar(150)` | `varchar(200)` | **A** (D-RD-2) |
| R3 | posizione senza building block | tre trigger: default, guard, rinumera | **A** (D-RD-1) |
| R4 | manca `attivo` | `NOT NULL DEFAULT true` | **A** |
| R5 | provenienza: `sorgente_riga DEFAULT 0` sull'ordine, unico «import» sull'ordine, nessun `CHECK` né guard | come O6 | **A**: §4.5 |
| R6 | FK dell'unità senza `ON UPDATE CASCADE` | con | **A**, con la FK rifatta di R1 |
| R7 | nessun kit | `*_righe_componenti` | **A** (D-9): §4.6 e **Q4** |
| R8 | date `data_consegna_richiesta` e `data_consegna_confermata_fornitore` | nomi invertiti | **V** (D-16) |
| R9 | nessuna natura di vendita, listino, origine del prezzo | ci sono | **V**: il prezzo si digita (D-8) |
| R10 | DDT senza prezzo, sconto, IVA | il DDT di vendita li ha | **V**: la bolla d'acquisto registra merce, non valore, e non è una base di fatturazione |
| R11 | DDT con `lotto` e `seriale` a testo | ritirati, sostituiti da `ddt_righe_prelievi` | **Q3** |
| R12 | `hash_contenuto` | non c'è | **Q7** |

### 3.3 `acquisti.ddt`

| # | Oggi | Vendita | Esito |
| --- | --- | --- | --- |
| D1 | `numero`, `serie`, `anno`, `data`: i fatti del fornitore coi nomi nostri | nostri | **A** (D-12, D-13, D-13b): `numero_fornitore`, `serie_fornitore`, `anno_fornitore`, `data_documento_fornitore`, questa **senza default**. Nessun `numero` nostro |
| D2 | unico su `(anno, serie, numero)`: due fornitori con la stessa bolla «1/2026» si scontrano | — | **A**, per fornitore: §4.3 e **Q5** |
| D3 | `ordine_id` | nessuno | **A**: si toglie (⑧). Una bolla porta merce di più ordini: il legame sta nella provenienza e nel fulfillment |
| D4 | manca l'emittente | `NOT NULL` | **A** (D-1) |
| D5 | manca `magazzino_id` | FK a `magazzino.magazzini` | **A**: dove la merce entra. Annullabile; quando è obbligatorio lo dice la ricezione (**R**) |
| D6 | provenienza come O6 | | **A** |
| D7 | mittente `NOT NULL`, destinatario annullabile | invertiti | **V**: sono speculari, il mittente è il fornitore. Per la sua FK, **Q1** |
| D8 | nessun vettore, targa, autista, partenza, tracking | ci sono | **V**: il trasporto lo organizza il fornitore e lo stampa sulla sua bolla. Il ritiro a cura nostra sarà un caso della ricezione |
| D9 | nessun `registro_id`, `valuta_id`, campi di fatturazione | ci sono | **V**: il numero non è nostro e non ci sono prezzi |
| D10 | `data_ora_consegna_eff` | gemello assente | **V** (D-13b): è il momento della **nostra** ricezione |

### 3.4 Satelliti

| # | Tabella | Oggi → vendita | Esito |
| --- | --- | --- | --- |
| S1 | `ddt_indirizzi` | le due FK di origine sono `ON DELETE SET NULL`; in vendita non c'è cascata | **A**: l'origine di una fotografia non si perde in silenzio |
| S2 | `ddt_indirizzi` | la FK verso il DDT si chiama `fk_ddt_indirizzo_ordine` | **A**: `fk_ddt_indirizzi_ddt`, con la sua riga in `fk_index_policy.csv` |
| S3 | `ordini_righe_fulfillment` | `ON DELETE CASCADE` sui due lati; in vendita `RESTRICT` | **A**: cancellare una riga non cancella in silenzio il fatto che la merce è arrivata |
| S4 | `ordini_righe_fulfillment` | `qta_ricevuta` contro `qta_evasa` | **V**: dice il verso |
| S5 | `note` | manca `tx_id` | **A**: il resto è già allineato |
| S6 | `note` | nessuna ancora di kit (`target_kit_key`) | **V**: in vendita serve a fattura e attività |

---

## 4. Il modello d'arrivo

### 4.1 L'emittente

`emittente_fiscale_id bigint NOT NULL` su `ordini` e `ddt`, FK a `anagrafiche.emittenti_fiscali(id)` `ON UPDATE CASCADE`.
Tre trigger già generici, montati come in vendita:

* `script.trgfn_default_emittente_fiscale('SOLLEVA')` su tutte e due le testate. Sul DDT di vendita il modo è
  `LASCIA_NULL` + `SALTA_CON_SORGENTE`, perché lì un altro trigger copia l'emittente dal documento padre. Sugli acquisti
  quel trigger non c'è: l'emittente lo passerà il verbo;
* `script.trgfn_guard_emittente_scope('fiscale', 'emittente_fiscale_id')`;
* `dbops.trgfn_child_requires_non_obsolete_parent`, per l'emittente ritirato.

Il controllo `script.trgfn_doc_guard_emittente_ba` **non** si monta: confronta col billing account, che qui non esiste.

### 4.2 Gli indirizzi dell'ordine

`acquisti.ordini_indirizzi` nasce con la forma di `vendite.ordini_indirizzi`: `ordine_id`, `tipo_indirizzo_id`,
`snapshot`, `origine_indirizzo_id`, `origine_soggetto_ruolo_id`, `tx_id`, colonne di audit; unico `(ordine_id,
tipo_indirizzo_id)`; cascata solo dalla testata. Monta `vendite.trgfn_tipi_indirizzi_only_allowed('ORDINE_ACQUISTO')`,
come già fa `ddt_indirizzi` col suo ambito. I tipi ammessi sono la **Q6**.

Nello stesso giro escono da `ordini` le due colonne, la loro FK, il trigger e la funzione
`acquisti.trgfn_acq_ordini_only_consegna_tipo_con`.

Restano al brief delle funzioni il controllo «di chi è l'indirizzo» (in vendita `trgfn_doc_indirizzi_guard_cliente`,
che conosce solo il cliente) e il blocco fuori bozza.

### 4.3 La bolla del fornitore

`numero_fornitore varchar(40) NOT NULL`, `serie_fornitore varchar(8)`, `anno_fornitore smallint`,
`data_documento_fornitore date NOT NULL`.

⚠️ **`numero_fornitore` obbligatorio è una garanzia nuova** (oggi è annullabile): si registra un documento che si ha in
mano, e senza il suo numero non si riconosce il doppione.

L'unico: `(mittente_soggetto_ruolo_id, anno_fornitore, serie_fornitore, numero_fornitore) NULLS NOT DISTINCT WHERE NOT
is_abortito_snapshot`. Le clausole servono tutte e due: serie e anno possono mancare e fanno parte dell'identità (linee
guida §8.4-bis); una bolla annullata perché registrata male deve potersi registrare di nuovo. La colonna
`is_abortito_snapshot` la scrive `vendite.trgfn_doc_snapshot_da_stato('stato_doc_ddt_id', 'config.stati_doc_ddt',
'is_abortito_snapshot', 'is_abortito')`, già generico e già usato da ordini e contratti (Q5).

Da spostare insieme al rinomino:

* `ix_a_ddt_mittente_stato_data`: l'indice segue la colonna da solo, il **nome** no;
* `config.sorgenti`, riga `DDT_ACQUISTO`: `label_selector` da `numero` a `numero_fornitore` (CSV);
* `dbops.automation_lock_columns`, riga `acquisti.ddt.numero`: si **ritira** (§6).

### 4.4 Le quantità

`quantita numeric(18,6) NOT NULL` (la `qta` di oggi, rinominata), `qta_operativa numeric(18,6)`, `uom_operativa_id`
(la `uom_id` di oggi, rinominata, FK con `ON UPDATE CASCADE`), `factor_to_base numeric(18,6) NOT NULL` senza default.
`CHECK`: i due «finito» (§7d delle linee guida), quantità operativa positiva, unità e quantità operativa presenti insieme.

`script.trgfn_qta_from_operativa` si monta con la data del documento:
`('true', '', 'ordini', 'ordine_id', 'data')` e `('true', '', 'ddt', 'ddt_id', 'data_documento_fornitore')`.

### 4.5 La provenienza

Sulle quattro tabelle: si ritirano i tre unici «import» e, su `ordini_righe`, il `DEFAULT 0` di `sorgente_riga`; nasce
`chk_<tabella>_sorgente_forma`; si monta `script.trgfn_guard_sorgente`; nascono gli indici parziali `(tipo, id)`,
`(tipo, uid)` e, sulle righe, `(tipo, riga)`.

| Tabella | Livello minimo | Perché |
| --- | --- | --- |
| `ordini`, `ddt` | `DOCUMENTO`, `BLOCCA` | come le testate di vendita |
| `ordini_righe` | `DOCUMENTO`, `BLOCCA` | come le righe d'ordine di vendita |
| `ddt_righe` | **`RIGA`**, `BLOCCA` | la bolla evade una riga d'ordine: dire solo «da quell'ordine» non dice quale. La merce arrivata senza ordine resta ammessa: non ha provenienza, e il guard accetta il vuoto. Chiude la domanda del §4.6-bis dell'analisi |

Nello stesso giro le quattro tabelle escono dal debito di `dbops/test-sorgenti-struttura-v1` e si ritira il ramo
`TESTUALE` di `dbops.fn_sorgenti_orfane`, che serviva solo a loro.

### 4.6 I kit

`acquisti.ordini_righe_componenti` e `acquisti.ddt_righe_componenti`, sul modello di vendita, **senza** listino, origine
del prezzo e pratica di approvazione: `articolo_componente_id`, `componente_id`, `coeff_qta_snapshot`, `quantita`,
`qta_operativa`, `uom_operativa_id`, `factor_to_base`, `ordine`, `attivo`, `meta`, `tx_id`, audit; unico `(riga,
articolo_componente_id)`; cascata dalla riga. Le colonne `numeric` nascono `(18,6)`. Sul prezzo del componente, Q4.
I trigger che calcolano e controllano la distinta sono funzioni di `vendite`: si portano col secondo brief.

### 4.7 La protezione per riga

`ENABLE ROW LEVEL SECURITY` su testate, righe, componenti, indirizzi, fulfillment e note, **senza** `FORCE`. Una policy
`rls_<tabella>_ef_whitelist FOR ALL` per tabella, nella forma di vendita di oggi: sulle testate con
`emittente_fiscale_id`, sulle altre con `script.fn_resolve_emittente_fiscale_id('<modo>', <fk>)`.

I modi nuovi sono **righe** di `80_data/sql/dbops/emittente_modi.csv`: `ordine_acquisto`, `ordine_acquisto_riga`,
`ddt_acquisto`, `ddt_acquisto_riga`. Le policy si scrivono leggendo quelle vive di vendita con
`pg_get_expr(polqual, polrelid)`, non dai changeSet.

**La radice `acquisti.note` è un caso a sé**: non eredita le policy delle partizioni, e in vendita la sua passa da
`script.fn_scope_note_ef_perimetro`, che smista su `target_tipo` e risponde falso a un tipo che non conosce. È l'unica
funzione esistente che questo brief tocca: prende i due tipi d'acquisto, coi modi qui sopra. Senza, dalla radice le note
d'acquisto sarebbero invisibili a tutti.

Le due policy del fornitore restano come sono, e cominciano a valere. Il fornitore vede le testate e **non** righe e
indirizzi: quelle policy nascono con le API del portale fornitore, come dice la guida.

### 4.8 I registri

| Registro (CSV) | Che cosa cambia |
| --- | --- |
| `config/tipi_indirizzi_allowed` | nascono le righe dell'ambito `ORDINE_ACQUISTO` (Q6) |
| `config/sorgenti` | `label_selector` di `DDT_ACQUISTO` |
| `dbops/emittente_modi` | i quattro modi del §4.7 |
| `dbops/storico_scope_policy` (righe 1-4) | da `NESSUNO` a `EF` (testate, colonna `emittente_fiscale_id`) e `PADRE` (righe) |
| `dbops/rls_perimetro_debito` (righe 90 e 91) | escono: il loro motivo è «manca la colonna emittente» |
| `dbops/automation_lock_columns` | esce `acquisti.ddt.numero`; resta `acquisti.ordini.numero` |
| `dbops/automazione_attivo_eccezioni` | una riga per ogni FK verso `fornitori` (Q1) |
| `dbops/fk_index_policy` | una decisione col motivo per ogni FK nuova non coperta; la riga di S2 |
| `config/storico_set_storicizza` | **non cambia**: le quattro tabelle restano in classe `C` finché non entrano nel modello degli stati (D-E-2) |

Chi ritira una riga da un CSV controlla come si ritira su un DB che l'ha già: il mirror non la cancella da solo.

---

## 5. I giri

Ogni giro è autonomo: si applica, si prova, si chiude. Un changeSet per file, numeri da `scripts/prossimo_changeset.py`.

⚠️ **I trigger generati conoscono i nomi delle colonne.** Le automazioni ATTIVO e il lucchetto scrivono il nome della
colonna negli **argomenti** del trigger, che un `RENAME COLUMN` non aggiorna. Due conseguenze:

* **sul padre** (`catalogo.unita_misura`, `config.aspetti_beni`, `config.causali_trasporto`…) resta un trigger «blocca lo
  spegnimento» che nomina una colonna sparita: spegnere quella voce fallisce con `E_ATTIVO_BLOCK_FKCOL_NOT_FOUND`, e il
  danno è di catalogo e vendita, non degli acquisti. Lo ripulisce `dbops.fn_ritira_attivo_orfani`, dentro
  `dbops.fn_run_automations_attivo`: quindi **il migrate si chiude sempre con `ci_apply`**, mai lasciato a metà. A mano
  non si toglie niente;
* **sulla tabella** un `DROP COLUMN` è trattenuto dai trigger che la nominano in `UPDATE OF`. Si tolgono prima, con
  `DROP TRIGGER IF EXISTS` (linee guida §11.5), leggendone i nomi dal catalogo quel giorno. Vale anche per il lucchetto
  `trg_ddt_a03_lock_columns_upd`.

* [ ] **Giro 1 — Testate e satelliti.**
  * [ ] `ordini`: O1, O2, O3, O4, coi trigger dell'emittente
  * [ ] `ordini_indirizzi`, l'ambito `ORDINE_ACQUISTO`, il ritiro di O5
  * [ ] `ddt`: D1, D2, D3, D4, D5, col `label_selector` e il lucchetto
  * [ ] S1, S2, S3, S5
  * [ ] secondo le risposte: Q1 (le FK verso `fornitori` e le eccezioni), Q2, Q7
* [ ] **Giro 2 — La provenienza** (§4.5): vincoli, guard, indici; fuori il debito e il ramo `TESTUALE`.
* [ ] **Giro 3 — Le righe e i kit**: R1 … R7 (§4.4, §4.6).
* [ ] **Giro 4 — La RLS** (§4.7) e i registri che la seguono. Per ultimo: così copre in una volta anche le tabelle nate
  nei giri 1 e 3.
* [ ] **Giro 5 — Chiusura**: doc rigenerata, `manual/`, guide e nota di dominio (§9); l'analisi e il blocco in testa.

### I pgTAP

Nuovi:

* [ ] `acquisti/test-ordini-struttura-v1` e `acquisti/test-ddt-struttura-v1`: colonne, `NOT NULL`, le FK, l'assenza di
  ciò che è uscito; la **clausola** dell'unico, non solo il nome
* [ ] casi dell'unico del fornitore: stessa bolla da due fornitori ammessa; doppione dello stesso fornitore respinto,
  anche senza serie; registrata di nuovo dopo l'annullo ammessa
* [ ] emittente: il default di sessione, il rifiuto fuori perimetro, il rifiuto senza utente
* [ ] righe: posizione assegnata e rinumerata; `quantita` calcolata dall'unità d'acquisto, col fattore alla data della
  bolla
* [ ] provenienza: riga di bolla senza riga d'ordine respinta, riga senza provenienza ammessa
* [ ] `rls/test-rls-acquisti`: i cinque casi del §10.8 delle linee guida, su testate e satelliti, più il fornitore che
  vede i suoi ordini e non quelli di un altro
* [ ] ⭐ nessun trigger ATTIVO orfano su `acquisti` dopo i rinomini (`dbops.fn_trigger_attivo_orfani`), per l'avvertenza
  qui sopra; prima di scriverlo si controlla se un presidio generale lo dice già

Da portare, o almeno da rileggere:

| Test | Perché |
| --- | --- |
| `dbops/test-sorgenti-struttura-v1` (test 2; righe 17, 84-87) | le quattro tabelle escono dal debito; il commento cita il nome vecchio dell'analisi |
| `rls/test-rls-ddt-satelliti` (riga 36) | il commento dice che le tabelle d'acquisto hanno la RLS spenta |
| `rls/test-rls-policies-structure` (17-24) | asserisce le due policy del fornitore: non deve cambiare niente |
| `script/test-trgfn-doc-stato-iniziale-v1` (caso 14) | inserisce un ordine col solo stato: il rifiuto dello stato iniziale (`a05`) deve restare il **primo**, prima dell'emittente (`a10`) |
| `dbops/test-comment-al-presente-v1` (riga 55), `dbops/test-numerici-finiti-v1`, `dbops/test-fk-nome-dice-cosa-porta-v1` | leggono commenti, `CHECK` e nomi delle colonne toccate |
| `rls/test-rls-note-padre` | confronta la funzione di scope delle note coi confini delle partizioni: impara quelle d'acquisto |
| `storico/test-storico-scope-congelato-v1` | usa `acquisti` come esempio di scope `NESSUNO`, su tabelle sue: non dipende dalle righe 1-4 |

---

## 6. Garanzie ritirate

Lettori censiti il 2026-12-11 nel catalogo: funzioni, viste, trigger. Lato applicativo `backend/apps/acquisti` è la
sola ossatura.

| Oggetto | Che cosa garantiva | Lettori | Esito |
| --- | --- | --- | --- |
| `uq_ordini_v_sorgente_fk`, `uq_ddt_v_sorgente_fk`, `uq_ordini_righe_v_sorgente_fk` | un documento esterno si importa una volta | nessuno | ritirati. L'import avrà la sua tabella di collegamento |
| `uq_a_ddt_anno_serie_numero` | anno, serie e numero unici fra **tutti** i fornitori | nessuno | sostituito dall'unico per fornitore: la garanzia vecchia era falsa |
| lucchetto su `acquisti.ddt.numero` | il numero non cambia dopo la nascita | nessuno | ritirato. Il numero del fornitore lo digita una persona, e in bozza deve poterlo correggere. Fuori bozza lo ferma il lucchetto della testata (§8) |
| `acquisti.ddt.ordine_id` e la sua FK | la bolla dice un ordine che esiste | nessuno | sostituita da provenienza e fulfillment; la cancellazione dell'ordine la protegge il lato «in uscita», già montato |
| `indirizzo_consegna_id NOT NULL` | ogni ordine ha un indirizzo di consegna | `trgfn_acq_ordini_only_consegna_tipo_con`, che esce con lei | ⚠️ l'obbligo **passa al passaggio di conferma**, come in vendita: è una voce del secondo brief |
| `data_documento_fornitore` senza default | una data c'era sempre | nessuno | la colonna resta `NOT NULL`: chi registra la bolla la scrive |

---

## 7. Decisioni di Tid

| # | Domanda | Raccomandazione |
| --- | --- | --- |
| **Q1** | **Il fornitore è un fornitore vero?** (D-18 a) Oggi l'ordine accetta un ruolo qualunque, anche un cliente. ⚠️ **Riscritta il 2026-12-27** (D-F-1 di [brief-db-fornitore-per-azienda](../work-done/2026/brief-db-fornitore-per-azienda.md), Tid): il fornitore diventa una riga per azienda, quindi la FK verso `fornitori(soggetto_ruolo_id)` proposta l'11-12 non si può più fare. (a) ordine e DDT puntano alla **riga** del fornitore, `anagrafiche.fornitori(id)`, con una colonna `fornitore_id` al posto di quella del ruolo, come billing account e fattura col reseller (`reseller_id`); (b) un guard | **(a)**: tipo ed esistenza li dice la struttura, e Tid ha già deciso che i documenti puntano alla riga. Resta da confermare qui il nome delle colonne. Il guard «il fornitore è dell'azienda del documento» (D-R-21) si monta nello stesso giro, perché l'azienda il documento la prende con O1 e D4. Con la riga di eccezione ATTIVO: «il documento è storia», e un fornitore con ordini vecchi si deve poter spegnere. «Acceso» e «blocca ordini» (D-18 b, c, d) sono comportamento: secondo brief |
| **Q2** | **Il trasporto sulla testata dell'ordine.** (a) resta tutto; (b) resta solo l'addebito del trasporto; (c) esce tutto | **(b)**. Porto franco o assegnato è una condizione che si concorda ordinando. Causale, aspetto, colli, pesi e volume sono fatti della bolla, e sul DDT d'acquisto ci sono già. La data prevista oggi sta sulla riga, richiesta e confermata (D-16): in testata sarebbe una seconda verità |
| **Q3** | **`lotto` e `seriale` a testo su `ddt_righe`.** (a) escono ora e nasce ora il satellite dei carichi; (b) escono con la ricezione, insieme al satellite che li sostituisce | **(b)**. In vendita il prelievo punta a un lotto che c'è già; qui il lotto lo **crea** la merce che entra. La forma dipende da una domanda che la ricezione non ha ancora chiuso, e lì si decide anche se estrarre un satellite comune: dopo prelievi e rientri sarebbe la terza copia |
| **Q4** | **Il prezzo del componente di un kit acquistato.** (a) nessuno: il prezzo è quello della riga; (b) un prezzo per componente, come in vendita | **(a)**. In vendita serve a comporre il prezzo dal listino; qui il prezzo si digita dall'offerta del fornitore (D-8), che è per il kit. Due prezzi digitati possono solo contraddirsi |
| **Q5** | **Una bolla annullata libera il suo numero?** | **Sì** (§4.3). Senza, una bolla registrata male non si registra più |
| **Q6** | **I tipi di indirizzo dell'ordine d'acquisto** | **`CON` e `FORNITURA`**, gli stessi del DDT d'acquisto: il documento derivato copia quelli del padre, filtrati sui tipi ammessi, e con elenchi diversi un indirizzo si perderebbe per strada |
| **Q7** | **`hash_contenuto`** sulle quattro tabelle, senza gemello in vendita e senza chi lo scriva | **Si ritira**. Se un giorno l'import ne ha bisogno, sta nella sua tabella di collegamento |

**Già decise, e qui solo applicate:** D-1, D-2, D-5, D-6, D-8, D-9, D-12, D-13, D-13b, D-16 (analisi §5), D-RD-1 e D-RD-2.

---

## 8. Che cosa resta al brief delle funzioni

Non si comincia qui, e nessuna tabella di questo brief dipende dalle sue risposte.

* **Gli stati.** Entrare in `script.fn_doc_stato_modello`: verbo, matrice, azioni, classe `E` dello storico.
  ⚠️ Da sciogliere prima: D-3 (Tid, 2026-09-02) vuole il **satellite per ambito**; la guida del modello, §9, dice
  «stessi vocabolari, stessa matrice»; e S-8 (2026-11-14) ha tolto dall'ordine gli stati che parlavano di vendita. Resta
  vero per il DDT, i cui stati sono di un documento che **emettiamo** noi. Va riposta a Tid con questi fatti.
* Il fornitore acceso e «blocca ordini» (D-18 b, c, d); di chi è l'indirizzo (D-6b); l'indirizzo obbligatorio alla
  conferma.
* I lucchetti fuori bozza su testate, righe, note, indirizzi, componenti; «si cancella solo la bozza vuota».
* La numerazione dell'ordine (D-5) e i totali `*_atteso`.
* La distinta dei kit; il push dall'ordine alla bolla, con descrizione e note di riga (D-RD-4).
* Quali articoli ammette una riga d'acquisto, e l'articolo ritirato.
* **Alla ricezione:** carico, lotti e pezzi (Q3), `magazzino_id` obbligatorio, reso al fornitore.

## 8-bis. Le azioni dei documenti: un building block solo, prima di quelle d'acquisto

> Arriva da [brief-db-be-capability-documenti-vendita](../work-done/2026/brief-db-be-capability-documenti-vendita.md) §2 (Tid, 2026-12-27). Si fa
> **dopo** i giri di questo brief e **prima** del secondo brief (§8): le azioni dei documenti d'acquisto nascono sul building
> block, non come nona copia. Origine: Q-S-4 di [brief-db-revisione-script](../work-done/2026/brief-db-revisione-script.md).
>
> **Guide da verificare alla ripresa**, prima dell'analisi: `modello-documento-di-vendita`, `gestione-preventivi`,
> `gestione-offerte-commerciali`, `gestione-ordini`, `gestione-ddt`, `gestione-commesse`. La regola della forma sta in
> `linee-guida-sql` §12.

Le azioni che un documento propone (Emetti, Annulla, Chiudi…) le dicono otto funzioni: `script.fn_available_actions_preventivo`,
`_offerta`, `_contratto`, `_ordine`, `_ddt`, `_reso`, `_commessa`, `_lotto`. Ripetono la stessa ossatura: leggono lo stato, prendono
i passaggi permessi da `script.fn_doc_azioni_permesse`, compongono la stessa azione e calcolano gli stessi flag. È la regola del 2
su otto copie, e le copie rispondono già in modi diversi. Le tre di magazzino hanno un modello loro e restano fuori.

### 8-bis.1 Dove divergono (riletto sulla doc autogenerata il 2026-12-27)

| La stessa domanda | Risposte |
| --- | --- |
| `can_change_state` | offerta, contratto, ordine, ddt e reso contano anche le azioni spente; commessa e lotto solo quelle accese; il preventivo non emette la chiave |
| `reason` e `reason_key` sull'azione | ci sono su sei; mancano su commessa e lotto, che portano solo `reasons` |

Dal censimento del 2026-12-20, da riverificare alla ripresa:

* `reasons` vale `null` nel reso quando non spegne niente, `[]` altrove;
* il motivo «documento senza righe» ha `codice` vuoto nel contratto e un codice suo nell'ordine;
* l'ordine dei motivi cambia: ordine e preventivo mettono annullo, emissione, senza righe; il reso annullo, senza righe,
  emissione. Il primo motivo mostrato dipende quindi dal documento.

I motivi scelti dal nome dell'azione (lotto) e dal codice dello stato (commessa) sono già corretti: `20261226-96` e
`20261227-03`.

**Che cosa succede oggi a video.** Nel frontend `can_change_state` la usa per nome solo il drawer dei documenti interni di
magazzino (cercato il 2026-12-27): la divergenza su quella chiave non risulta visibile sui documenti di vendita. È un duplicato,
classe C, finché un lettore nuovo non ci conta.

### 8-bis.2 Le scelte di Tid (decise il 2026-12-27)

| # | Domanda | Decisione |
| --- | --- | --- |
| D-CV-1 | `can_change_state`: conta anche le azioni spente? | **Sì**, come `linee-guida-sql` §12.2: la barra compare proprio per mostrare il pulsante grigio col suo motivo. Cambiano commessa, lotto e preventivo |
| D-CV-2 | In che ordine escono i motivi? | Uno solo per tutti: prima ciò che vieta l'annullo, poi l'emissione, poi «senza righe». Cambia il reso |
| D-CV-3 | Quando si fa? | Dopo l'allineamento delle tabelle d'acquisto e prima delle loro azioni, che altrimenti sarebbero la nona copia |

### 8-bis.3 Il percorso

1. Il building block dell'azione e dei flag, con un pgTAP che confronta le otto funzioni sulla stessa forma.
2. Le otto funzioni lo chiamano, nello stesso giro: nessuna copia resta.
3. ⚠️ Cambia un contratto letto dal BE/FE. Garanzia toccata: «`can_change_state` falso = niente da fare» su commessa e lotto. La
   richiesta è «censisci i lettori di `available_actions` e `can_change_state` che contano sulla forma di oggi», prima di
   cominciare.
4. Le pagine `manual/` delle otto funzioni, la tabella di `linee-guida-sql` §12.4 e le guide elencate in testa a questa sezione.

## 9. La documentazione da aggiornare

* [ ] `_dominio-acquisti.md` e le pagine `manual/` di `ordini`, `ordini_righe`, `ddt`, `ddt_righe`, `ddt_indirizzi`,
  `ordini_righe_fulfillment`, `note`; nuove per `ordini_indirizzi` e le due tabelle dei componenti; fuori quella di
  `trgfn_acq_ordini_only_consegna_tipo_con`
* [ ] guide: `architettura-multi-face-auth` (la RLS del fornitore), `gestione-degli-indirizzi` (il satellite
  d'acquisto), `sorgente-polimorfa` (gli acquisti nel modello)
* **Al team BE/FE, per le tabelle: nessuna richiesta.** Nessun endpoint le legge. La richiesta sulle azioni è nel §8-bis.3.

## 10. Registro delle revisioni

| Data | Cosa |
| --- | --- |
| 2026-12-11 | Prima stesura: riscontro sul catalogo, modello d'arrivo, giri, Q1 … Q7. Nessuna prova SQL eseguita |
| 2026-12-27 | §8-bis: il building block delle azioni dei documenti, spostato qui da `brief-db-be-capability-documenti-vendita` (Tid) |
| 2026-12-27 | Q1 riscritta: i documenti puntano alla riga del fornitore, non al ruolo (D-F-1 di `brief-db-fornitore-per-azienda`, Tid). Aggiunto quel brief fra i vicini: va fatto prima |
