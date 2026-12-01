# Brief DB — Il tipo di garanzia del cliente in una tabella di codici

## ⏭️ Chi riparte — aggiornato al 2026-12-01

**Riparte: Tid, con il via al giro.** La richiesta è del team BE/FE (R-DB-T3-2, 2026-12-01), la scelta della strada è
di Tid (scelta 2), il default è deciso (§2). Viene prima di T11 della revisione di `anagrafiche` (ordine di Tid,
2026-12-01). Col via, la sessione DB fa l'analisi sul catalogo (§3) e propone il giro.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ Tid | La strada (scelta 2: tabella di codici, FK, codice di catalogo) e il default come flag della tabella (2026-12-01) | §2 | — |
| 2 | Tid | Il via all'analisi e al giro | §3 | — |
| 3 | sessione DB | L'analisi sul catalogo: lettori della colonna, dove sta la tabella, il guard, il seed; guide con esito; proposte | §3 | 2 |
| 4 | sessione DB | Il giro: pgTAP rosso, changeSet, CSV, pgTAP adeguati, doc; prova sullo scratch | — | 3 |
| 5 | Tid | Apply, pgTAP, baseline, doc auto-generata; `/verifica-db`; commit | — | 4 |
| 6 | team BE/FE | Il drawer legge le opzioni dalla tabella; policy e ripiego del codice nuovo | §4 | 5 |

**Decisioni aperte di Tid:** il via. Quelle che l'analisi porterà (schema e nome della tabella, nome del codice) le
scrive il §3.
**Da committare:** niente: il brief è nato il 2026-12-01 dallo spostamento della richiesta fuori dalla revisione di
`anagrafiche`, ed è in `391cce1a8`.

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-01. **A chi:** Tid, team DB, team BE/FE (§4).
> **Origine:** la verifica del giro BE di T3 (`b492dcebb`, PR #317), scritta in
> [brief-db-revisione-anagrafiche-storia](../work-done/2026/brief-db-revisione-anagrafiche-storia.md) §33.7 punto 12
> come R-DB-T3-2 e spostata qui il 2026-12-01 (Tid: un tema, un brief; la revisione torna alla documentazione).
> **Brief vicini verificati** (2026-12-01): in `work-in-progress/` nessun brief tratta il tipo di garanzia del cliente.
> [sviluppo-gestione-clienti-v2](sviluppo-gestione-clienti-v2.md) è sul cliente ma tiene subentro e disdetta: altri
> oggetti. [brief-db-revisione-anagrafiche](brief-db-revisione-anagrafiche.md) ne ha solo il rimando (§32).
> **Guide verificate** (`scripts/guide_coinvolte.py --oggetti anagrafiche.clienti anagrafiche.fn_update_cliente`,
> 2026-12-01: nove guide e la nota `_emittente-del-billing-account`): nessuna descrive `garanzia_tipo`. La richiesta
> colma un vuoto e non contraddice nessuna guida; la guida che la riceve è
> [generazione-cliente](../../guide/generazione-cliente.md). L'esito guida per guida lo scrive l'analisi (§3).
> **Decisioni da cui parte:** nessuna da revocare.
> [brief-db-character-n-spazi-di-riempimento](../work-done/2026/brief-db-character-n-spazi-di-riempimento.md) decise
> solo il tipo `character(1)` della colonna, non il CHECK contro una tabella.

## 0. Il piano da percorrere

Si spunta una voce quando è fatta, nello stesso turno, con la data.

* [x] La richiesta del BE e la verifica della sessione DB (2026-12-01, §1)
* [x] La strada (scelta 2) e il default come flag della tabella (Tid, 2026-12-01, §2)
* [x] Il brief aperto, spostato dalla revisione di `anagrafiche` (Tid, 2026-12-01)
* [ ] Il via di Tid
* [ ] L'analisi sul catalogo, guide con esito, proposte (§3)
* [ ] Le decisioni dell'analisi; il range da `scripts/prossimo_changeset.py`
* [ ] Il giro scritto e provato sullo scratch
* [ ] Apply, pgTAP, baseline, doc auto-generata (Tid); `/verifica-db`; commit
* [ ] La richiesta al team BE/FE (§4): fatta, verificata
* [ ] L'archiviazione in `work-done/`

## 1. Il problema (verificato il 2026-12-01)

Un valore fuori elenco di `anagrafiche.clienti.garanzia_tipo` (`"X"`) viola `chk_clienti_garanzia_tipo`
(`IN ('D','F')`) senza un codice: 23514, quindi `E_DATABASE`, codice tecnico, nessun campo (provato dal team BE sul DB
vero, 2026-12-01). L'elenco sta in due sedi: il CHECK e le opzioni scritte a mano in `ClienteDrawer.vue`
(`garanziaTipoOptions`: `D` deposito, `F` fidejussione). Il BE dal 2026-12-01 legge la sola forma del campo (stringa,
un carattere, maiuscolo, `_LETTURA_CAMPI_CLIENTE` di `clienti_service.py`) e non copia i valori ammessi: li giudica il
DB.

La colonna oggi (doc auto-generata, 2026-12-01): `character(1)`, nullable, default `'D'`. Lettori lato DB noti:
`anagrafiche.fn_crea_cliente`, `anagrafiche.fn_update_cliente`; il censimento intero è dell'analisi.

## 2. Che cosa si chiede, e che cosa è deciso

* Una **tabella di codici** codice e descrizione per i tipi di garanzia (`D`, `F`), con la FK di
  `clienti.garanzia_tipo` al posto del CHECK: l'elenco ha una sede sola, e un tipo nuovo è una riga, non un changeSet
  più il FE.
* Un **codice di catalogo** per il rifiuto (`DATO_ERRATO`, campo `garanzia_tipo`, VARIADIC il valore), detto da un guard
  prima della FK: la FK da sola risponderebbe 23503, ancora un errore grezzo. È la strada di
  `E_DATI_PRECONTRATTUALI_NOMINATI_DELETE`, che parla prima della FK RESTRICT.
* **Il default `'D'`** passa alla tabella come flag «predefinito» (Tid, 2026-12-01): anche il default ha una sede sola.
* Fuori da questo giro: gli altri flag a un carattere con un elenco descrittivo (per esempio
  `istanze_utilities.proprietario_inquilino`) (2026-12-01).

## 3. L'analisi (da fare col via)

Sul catalogo di dbdev e sulla doc auto-generata, mai dagli YAML: i lettori della colonna (`pg_depend`, `prosrc`, pgTAP),
le viste che la espongono, dove sta la tabella (schema `config` o `anagrafiche`) e come la legge il FE (`lookupCodici` e
la sua whitelist), il guard e la sua fascia, il seed, chi applica il default flag alla nascita del cliente, le guide
con l'esito. Le proposte vanno a Tid prima del giro.

## 4. La ricaduta sul team BE/FE (dopo l'apply)

Il drawer legge le opzioni dalla tabella (`lookupCodici`, whitelist delle tabelle di codici) e ritira
`garanziaTipoOptions` e le due chiavi i18n `opt_garanzia_*`; policy e ripiego del codice nuovo. Il BE non cambia: legge
già la sola forma. Chi cambia per primo: il DB; il FE resta valido nell'attesa.
