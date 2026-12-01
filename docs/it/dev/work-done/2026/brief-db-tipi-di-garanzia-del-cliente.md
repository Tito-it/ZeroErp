# Brief DB — Il tipo di garanzia del cliente in una tabella di codici

## ⏭️ Chi riparte — aggiornato al 2026-12-01

**Chiuso il 2026-12-01: nessuno riparte.** Il tipo di garanzia sta in `config.tipi_garanzia`, il tipo proposto nel
parametro `GARANZIA_TIPO_PROPOSTO`; il guard dice col codice il valore che non esiste anche per termine, modalità e
stato del cliente. I due giri DB e il giro BE/FE sono committati; la sessione DB ha verificato il ritorno BE/FE (§4.1,
«La verifica della sessione DB»). V-1 è decisa (a) e la domanda generale è in
[brief-db-padre-inesistente-prima-della-fk](../../work-in-progress/brief-db-padre-inesistente-prima-della-fk.md);
V-2 è decisa: nessun cambio (§3.11).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ Tid | La strada (scelta 2: tabella di codici, FK, codice di catalogo) e il default come flag della tabella (2026-12-01) | §2 | — |
| 2 | ✅ Tid | Il via all'analisi (2026-12-01) | §3 | — |
| 3 | ✅ sessione DB | L'analisi sul catalogo: lettori, tabella, guard, seed, default, guide con esito, proposte (2026-12-01) | §3 | — |
| 4 | ✅ Tid | D-1 (b) parametro, D-2 (a), D-3 (b), D-4 sì, D-5 pannello; dentro il giro anche il §3.8; range 20261201-01 … -08 (2026-12-01) | §3.7-bis | — |
| 5 | ✅ sessione DB | Il giro: 8 changeSet, CSV, pgTAP nuovo e due adeguati, doc e guide; provato sullo scratch (2026-12-01) | §3.9 | — |
| 6 | ✅ Tid | Apply su dbdev e scratch, riallineamento dei COMMENT di -03 e -04, pgTAP verdi, doc auto-generata (2026-12-01) | §3.9 | — |
| 6-a | ✅ sessione DB | Il secondo giro: lo stato nel guard dei cataloghi, il BB del parametro obbligatorio; provato (2026-12-01) | §3.10 | — |
| 6-b | ✅ Tid | Apply di -09 … -14 su dbdev e scratch, pgTAP verdi, doc auto-generata (2026-12-01) | §3.10 | — |
| 6-bis | ✅ sessione DB nuova | `/verifica-db` dei due giri: correzioni nella doc, in una descrizione del CSV dei parametri e nell'intestazione di un pgTAP; nessun changeSet (2026-12-01) | §3.11 | — |
| 6-ter | ✅ sessione DB | Il commit «DB: anagrafiche, il tipo di garanzia del cliente in un catalogo» (Tid: «fai il commit», 2026-12-01) | — | — |
| 6-quater | ✅ Tid | V-1 (a) e la domanda generale in un brief nuovo; V-2 nessun cambio (2026-12-01) | §3.11 | — |
| 7 | ✅ Tid | La famiglia «codice proposto da un parametro»: il building block ora (2026-12-01) | §3.10 | — |
| 8 | ✅ team BE/FE | Policy del codice nuovo, lettura della forma, drawer dal lookup, tipo proposto, pannello, censimento (2026-12-01) | §4.1 | — |
| 8-bis | ✅ Tid | Il collaudo a video e il commit del giro BE/FE (su `dev/backend-tid`, 2026-12-01) | §4.1 | — |
| 9 | ✅ sessione DB | La verifica del ritorno BE/FE (2026-12-01) | §4.1 | — |
| 10 | ✅ sessione DB | L'archiviazione in `work-done/`, col brief nuovo per V-1 (2026-12-01) | — | — |

**Decisioni aperte di Tid:** nessuna. V-1 e V-2 decise il 2026-12-01 (§3.11).
**Da committare:** l'archiviazione (questo brief spostato, i rimandi, il brief nuovo per V-1). Il giro BE/FE (§4.1) è
nel commit «BE/FE: anagrafiche, il tipo di garanzia dal catalogo» su `dev/backend-tid` (2026-12-01); i due giri DB,
l'analisi e le correzioni della verifica nel commit «DB: anagrafiche, il tipo di garanzia del cliente in un catalogo»
(2026-12-01).
Il brief è nato in `391cce1a8`.

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-01. **A chi:** Tid, team DB, team BE/FE (§4).
> **Origine:** la verifica del giro BE di T3 (`b492dcebb`, PR #317), scritta in
> [brief-db-revisione-anagrafiche-storia](brief-db-revisione-anagrafiche-storia.md) §33.7 punto 12
> come R-DB-T3-2 e spostata qui il 2026-12-01 (Tid: un tema, un brief; la revisione torna alla documentazione).
> **Brief vicini verificati** (2026-12-01): in `work-in-progress/` nessun brief tratta il tipo di garanzia del cliente.
> [sviluppo-gestione-clienti-v2](../../work-in-progress/sviluppo-gestione-clienti-v2.md) è sul cliente ma tiene subentro e disdetta: altri
> oggetti. [brief-db-revisione-anagrafiche](../../work-in-progress/brief-db-revisione-anagrafiche.md) ne ha solo il rimando (§32).
> **Guide verificate** (`scripts/guide_coinvolte.py --oggetti anagrafiche.clienti anagrafiche.fn_update_cliente`,
> 2026-12-01: nove guide e la nota `_emittente-del-billing-account`): nessuna descrive `garanzia_tipo`. La richiesta
> colma un vuoto e non contraddice nessuna guida; la guida che la riceve è
> [generazione-cliente](../../../guide/generazione-cliente.md). Gli esiti guida per guida sono nel §3.6; il giro (§3.9)
> ha aggiornato `generazione-cliente` e `uso-di-obsoleto`. La verifica (§3.11) ha rilanciato lo script sugli oggetti
> dei due giri e dato l'esito alle guide che il §3.6 non nominava.
> **Decisioni da cui parte:** nessuna da revocare.
> [brief-db-character-n-spazi-di-riempimento](brief-db-character-n-spazi-di-riempimento.md) decise
> solo il tipo `character(1)` della colonna, non il CHECK contro una tabella.

## 0. Il piano da percorrere

Si spunta una voce quando è fatta, nello stesso turno, con la data.

* [x] La richiesta del BE e la verifica della sessione DB (2026-12-01, §1)
* [x] La strada (scelta 2) e il default come flag della tabella (Tid, 2026-12-01, §2)
* [x] Il brief aperto, spostato dalla revisione di `anagrafiche` (Tid, 2026-12-01)
* [x] Il via di Tid (2026-12-01)
* [x] L'analisi sul catalogo, guide con esito, proposte (2026-12-01, §3)
* [x] Le decisioni dell'analisi, D-1 … D-5, e il §3.8 dentro il giro; il range 20261201-01 … -08 (Tid, 2026-12-01, §3.7-bis)
* [x] Il giro scritto e provato sullo scratch (2026-12-01, §3.9)
* [x] Apply su dbdev e scratch, pgTAP verdi, doc auto-generata (Tid, 2026-12-01)
* [x] Il secondo giro: lo stato nel guard dei cataloghi e il BB del parametro obbligatorio, scritto e provato (2026-12-01, §3.10)
* [x] Apply del secondo giro su dbdev e scratch, pgTAP verdi, doc auto-generata (Tid, 2026-12-01)
* [x] `/verifica-db` dei due giri in una sessione nuova (2026-12-01, §3.11)
* [x] Commit «DB: anagrafiche, il tipo di garanzia del cliente in un catalogo» (2026-12-01)
* [x] La richiesta al team BE/FE (§4): fatta (2026-12-01, §4.1) e verificata dalla sessione DB (2026-12-01)
* [x] V-1 (a), con la domanda generale in un brief nuovo; V-2 nessun cambio (Tid, 2026-12-01, §3.11)
* [x] L'archiviazione in `work-done/` (2026-12-01)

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
  ⚠️ Riaperta dall'analisi come D-1 (§3.7): il default di un codice di catalogo ha già una sede, i parametri.
* Fuori da questo giro: gli altri flag a un carattere con un elenco descrittivo (per esempio
  `istanze_utilities.proprietario_inquilino`) (2026-12-01).

## 3. L'analisi (sessione DB, 2026-12-01, col via di Tid)

Fatta sul catalogo di dbdev (`pg_depend`, `prosrc`, `pg_constraint`, `pg_trigger`) e sulla doc auto-generata, mai dagli
YAML. Le proposte vanno a Tid prima del giro (§3.7).

### 3.1 La colonna e i suoi lettori

* `anagrafiche.clienti.garanzia_tipo`: `character(1)`, nullable, default `'D'`, `chk_clienti_garanzia_tipo`
  (`IN ('D','F')`). Nessuna FK.
* **Lettori nel DB: due, ed entrambi solo scrittori.** `anagrafiche.fn_crea_cliente` (la chiave in `c_ammesse`, il
  valore passa a `script.fn_scrivi_riga_da_jsonb`; `p_campi` passa da `jsonb_strip_nulls`, quindi un `null` è
  un'assenza e la colonna prende il DEFAULT) e `anagrafiche.fn_update_cliente` (la chiave in `c_ammesse`; un `null`
  esplicito scrive `NULL`). Nessuna delle due confronta il valore con `'D'` o `'F'`, e nessuna lo ancora con `%TYPE`:
  cambiare il tipo della colonna non obbliga a ricreare funzioni.
* **Nessuna vista** dipende dalla colonna (`pg_depend`: `vw_clienti_lista`, `vw_clienti_codice_ba`, `vw_accessi_altri`,
  `dbops.vw_diag_v_clienti_links` leggono `clienti` ma non `garanzia_tipo`). Nessun trigger di `clienti` la scrive.
* **Nessun altro scrittore** di `clienti` nel DB: `fn_crea_cliente` è il solo `INSERT`. Nessun seed di `80_data`
  scrive la colonna.
* **pgTAP**: un solo file la nomina, `dbops/test-character-n-v1` (riga 71, registro dichiarato delle colonne
  `character(n)`). Nessun pgTAP prova il CHECK né i valori: il giro nasce senza un test da riscrivere, e il suo
  pgTAP è nuovo.
* Lo storico di `clienti` non ha la colonna tipata (nessuna `storico.*.garanzia_tipo`): il cambio di tipo non lo tocca.

### 3.2 Dove sta la tabella e com'è fatta

* **Schema `config`**, accanto ai cataloghi che `clienti` già nomina (`stati_cliente`, `termini_pagamento`,
  `modalita_pagamento`). Nome proposto: **`config.tipi_garanzia`** (come `config.tipi_entita`, `tipi_indirizzi`).
* **La FK punta a `codice_interno`**, non all'id: la colonna resta `garanzia_tipo` e porta un codice, come
  `regime_fiscale_rf → config.regimi_fiscali(codice_interno)` ed `esposizione_in_fattura →
  config.esposizioni_componente(codice_interno)`. Il nome è già nella regola «`_id` se e solo se porta un id»
  (linee-guida-sql §2), quindi la FK non entra nell'elenco congelato di `test-fk-nome-dice-cosa-porta-v1`, e il BE e
  il FE continuano a scambiare lo stesso valore (`D`, `F`).
* **Il tipo della colonna passa a `varchar`**: una FK vuole lo stesso tipo della colonna referenziata, e `character(n)`
  non si usa (§7e). `ALTER COLUMN … TYPE varchar(n) USING btrim(garanzia_tipo)`; la voce
  `anagrafiche.clienti.garanzia_tipo` esce dal registro di `test-character-n-v1` nello stesso giro (il registro può
  solo calare).
* **Colonne della tabella**, sul modello di `config.esposizioni_componente`: `id`, `codice_interno` (UNIQUE, CHECK
  non vuoto, lucchetto automatico), `codice` (UNIQUE, maiuscolo automatico), `descrizione`, `ordine`, `attivo`,
  `predefinito` (§3.5), audit e `tx_id` (dal framework). `obsoleto_dal` solo se Tid lo vuole (D-4).
* **Il lookup la legge già**: `dbops.fn_get_lookup_codici` restituisce `codice_interno`. La whitelist del lookup è
  nel DB, `config.tabelle_gestibili` (CSV in `80_data`): una riga `config.tipi_garanzia`, `lookup = true`. Il valore
  di `pannello` è D-5.
* Nessuna RLS, come gli altri cataloghi di `config` (`stati_cliente`, `causali_onere`, `esposizioni_componente`).
  Non si storicizza, come `esposizioni_componente`.

### 3.3 Il rifiuto: chi parla, e in che ordine

* **Il valore che non esiste.** La FK da sola risponde `23503`. Il codice `E_PADRE_INESISTENTE` esiste già, ma lo
  solleva solo il require ATTIVO, che è differito: con una FK dichiarata la FK parla prima, e il ramo non si raggiunge
  (lo dice la sua nota nel catalogo). Serve quindi un guard `BEFORE`, che gira prima della FK:
  `trg_clienti_a10_guard_garanzia_tipo_ins_upd`, `BEFORE INSERT OR UPDATE OF garanzia_tipo` (nessun altro trigger
  `BEFORE` scrive la colonna, quindi `OF` è la forma giusta), funzione `anagrafiche.trgfn_clienti_guard_garanzia_tipo` (⚠️ nel giro è `anagrafiche.trgfn_clienti_guard_cataloghi`,
  montato come `trg_clienti_a10_guard_cataloghi_ins_upd`, che copre anche termine e modalità di pagamento: §3.9).
  Un valore `NULL` passa. Legge `config.tipi_garanzia`, che non ha RLS: niente `SECURITY DEFINER`. Il codice è D-2.
* **Il tipo spento.** Con `attivo` sulla tabella, il framework monta da solo il require ATTIVO sulla FK
  (`dbops.trgfn_child_requires_active_parent`, differito, `E_ATTIVO_PADRE_NON_ATTIVO` col campo) e il block sul padre.
  `clienti` non ha `attivo`, quindi il block conta **ogni** cliente: un tipo usato non si spegne mai. Con
  `obsoleto_dal` sulla tabella il block risponde `E_ATTIVO_BLOCK_SI_RITIRA` (si ritira con una data); senza, un tipo
  usato non ha uscita (D-4).
* L'ordine fra i due rifiuti non è dominio: sono casi disgiunti (il valore che non esiste e quello spento).

### 3.4 Il seed e l'ordine dei changeSet

* CSV `80_data/sql/config/tipi_garanzia.csv`: `D` deposito cauzionale (predefinito), `F` fidejussione. Nessuna logica
  nel DB confronta con `D` o `F`. Se le righe le configura l'installazione dal pannello sono **primo impianto**,
  altrimenti **catalogo** (§11.7): lo decide D-5.
* **La FK nasce in `80_data`, dopo il seed**, come `20261001-57-fk-esposizione-componente` dopo `-56`: su un database
  che ha già clienti, una FK aggiunta prima delle righe `D`/`F` fallirebbe. L'ordine: tabella (`00_schema`), guard e
  funzione del default (`20_code`), seed e riga di `tabelle_gestibili` (`80_data`), poi in `80_data` il cambio di tipo,
  il DROP del CHECK, la FK e il nuovo DEFAULT.

### 3.5 Il default alla nascita

* ⚠️ Superato da D-1 (b) (§3.7-bis): la funzione è `anagrafiche.fn_garanzia_tipo_proposto`, che legge il parametro;
  niente flag `predefinito`. Resta valida la forma, il DEFAULT di colonna che chiama una funzione.
* **Chi lo applica: un DEFAULT di colonna che chiama una funzione**, `config.fn_tipo_garanzia_predefinito()` (STABLE,
  SQL), che legge il `codice_interno` della riga col flag. Il precedente: `vendite.fatture.natura_doc_id DEFAULT
  config.fn_get_natura_doc_fiscale_id('FATTURA')`. Vale per ogni strada d'`INSERT` che non porta la chiave, ed è la
  strada che `fn_crea_cliente` usa già (assente o `null` → DEFAULT). Un trigger `a01` lo farebbe anche, ma riempirebbe
  pure un `NULL` esplicito; per la nascita è lo stesso (`fn_crea_cliente` toglie i `null`), quindi vince la forma più
  semplice.
* **Al più un predefinito**: indice UNIQUE parziale `WHERE predefinito` (il precedente è
  `uq_mag_magazzini_predefinito_emittente`), più `CHECK (NOT predefinito OR attivo)`. Nessun predefinito → DEFAULT
  `NULL`: il cliente nasce senza tipo, come oggi chi lo azzera in modifica.
* ⚠️ **Il form non saprebbe qual è il predefinito**: `fn_get_lookup_codici` restituisce id, codici, descrizione e
  attivo, non il flag. Il drawer che vuole proporlo selezionato ha bisogno di una lettura in più (vedi D-1).

### 3.6 Le guide (esito)

`scripts/guide_coinvolte.py --oggetti anagrafiche.clienti anagrafiche.fn_crea_cliente anagrafiche.fn_update_cliente`
(2026-12-01): nove guide e una nota; nessun nome orfano.

| Guida o nota | Esito |
| --- | --- |
| [generazione-cliente](../../../guide/generazione-cliente.md) | **guida indietro**: non nomina il tipo di garanzia. Nel giro: il catalogo nel «Vedi anche», e in «Cliente» il tipo che viene dal catalogo, il predefinito alla nascita e il rifiuto |
| [uso-di-obsoleto](../../../guide/uso-di-obsoleto.md) | coerente; se D-4 adotta `obsoleto_dal`, il catalogo nuovo entra in «Dove è applicato» (guida indietro, nello stesso giro) |
| gestione-delle-istanze-utility, catasto-delle-istanze, soggetti-e-ruoli-anagrafici, iva-risolutore-di-riga, configurazione-liste, architettura-permessi-e-autorizzazioni, pgtap-come-si-scrive-un-test | coerenti: nominano `clienti` per altro, nessuna descrive la garanzia, e il giro non tocca ciò che descrivono |
| nota `anagrafiche/_emittente-del-billing-account` | coerente: tratta il legame BA/azienda |
| [automazione-db](../../../guide/automazione-db.md) §4.2 (non trovata dallo script, letta per la FK nuova) | coerente: la FK verso un padre con `attivo` monta il require e il block, ed è il comportamento voluto (§3.3) |

### 3.7 Le decisioni per Tid

* **D-1 — Il default: flag della tabella o parametro?** ⚠️ La decisione del 2026-12-01 (flag «predefinito») non ha
  messo a confronto il meccanismo che il progetto ha già per il valore proposto di un codice di catalogo:
  `config.parameters` col registro FK-surrogata (linee-guida-sql §6b: `DEFAULT_IVA`, `DEFAULT_UTILITY`,
  `CATALOGO_BOM_DEFAULT_ESPOSIZIONE_IN_FATTURA`), con la cascata degli override (utente, categoria cliente, gruppo,
  azienda) e il lettore DB `script.fn_get_parameter_di_sessione`.
  * (a) **flag sulla tabella**, come deciso: un default solo per tutte le aziende; il drawer non lo conosce senza una
    lettura nuova (§3.5);
  * (b) **parametro** `CLIENTI_DEFAULT_GARANZIA_TIPO` con la riga FK-surrogata verso `config.tipi_garanzia.codice_interno`:
    un default per azienda o per categoria cliente senza codice nuovo, e il form lo prende dai form-defaults del BE come
    gli altri. Il DEFAULT di colonna chiamerebbe `script.fn_get_parameter_di_sessione`. Niente colonna `predefinito`.
  * Proposta: **(b)**. Il motivo è nel modello: il default di una scelta di catalogo ha già una sede, e una seconda
    forma della stessa cosa è la copia che la regola del 2 ritira. Se Tid conferma (a), il giro resta com'è scritto in §3.5.
* **D-2 — Il codice del rifiuto.** (a) un codice nuovo `E_CLIENTE_GARANZIA_TIPO_INESISTENTE`, `DATO_ERRATO`, campo
  `garanzia_tipo`, VARIADIC il valore: la frase dice quale valore; (b) `E_PADRE_INESISTENTE`, che esiste ed è già
  `DATO_ERRATO` col campo, ma con una frase senza valori («La riga a cui si collega non esiste»). Proposta: **(a)**,
  come chiede la richiesta.
* **D-3 — Il codice a una lettera.** Il BE legge la forma come «un carattere, maiuscolo» (`_LETTURA_CAMPI_CLIENTE`,
  `max_len=1`). (a) la tabella vincola `codice_interno` a una lettera (CHECK), e il BE resta com'è; (b) il codice è un
  codice qualunque (`varchar(40)` come `esposizioni_componente`), e il BE toglie `max_len=1`, che diventerebbe una copia
  della forma. Proposta: **(b)**: il limite a una lettera viene dal `character(1)` di oggi, non dal modello.
* **D-4 — Il ritiro di un tipo (`obsoleto_dal`).** Senza, un tipo usato da un cliente non si spegne né si ritira mai
  (§3.3). Con `obsoleto_dal` e il guard `dbops.trgfn_child_requires_non_obsolete_parent` sulla FK, un tipo fuori uso
  resta sui clienti che lo hanno e non si sceglie più per il nuovo (uso-di-obsoleto). Proposta: **sì**, nello stesso
  giro: è il caso per cui la guida esiste.
* **D-5 — Il pannello.** `tabelle_gestibili.pannello = true` lascia all'installazione descrizioni, tipi nuovi e ritiri
  (e il seed diventa primo impianto); `false` li lascia al seed (catalogo), come `esposizioni_componente`. Con D-1 (a),
  cambiare il predefinito dal pannello è una scrittura su due righe, che l'indice UNIQUE rifiuta. Proposta: **`true`
  con D-1 (b)**, **`false` con D-1 (a)**.

### 3.7-bis Le decisioni di Tid (2026-12-01)

«Ok alle proposte, D-1 parametro, procedi col giro, correggi anche gli errori fuori dal giro.»

* **D-1 (b)**: parametro `GARANZIA_TIPO_PROPOSTO`, sullo stampo di `TIPO_CONTATTO_PROPOSTO`
  (`script.fn_tipo_contatto_proposto_id`): lettura con la cascata di sessione, fail-loud (`E_CONFIG_MANCANTE`,
  `E_DEFAULT_ERRATO`), riga FK-surrogata. Il DEFAULT di colonna chiama `anagrafiche.fn_garanzia_tipo_proposto`.
  Niente colonna `predefinito`: il §3.5 vale per la forma del DEFAULT, non per il flag.
* **D-2 (a)** `E_CLIENTE_GARANZIA_TIPO_INESISTENTE`; **D-3 (b)** `varchar(40)`; **D-4** `obsoleto_dal` col require
  montato a mano; **D-5** `pannello = true`, seed di primo impianto **per riga** (`codice_interno` è fermo per il
  lucchetto, tutto il resto è dell'installazione), tabella nello storico continuo (classe C, scope `NESSUNO`, come
  gli altri cataloghi del pannello, D-S-13 di brief-db-storico-continuo-versioni-e-tabelle).
* **§3.8 dentro il giro**: il guard prima della FK copre anche `termine_pagamento_id` e `modalita_pagamento_id`, col
  codice che esiste già per «la chiave non riferisce nessuna riga», `E_PADRE_INESISTENTE` (§3.9).
* Range dei changeSet: **20261201-01 … -08** (Tid).

### 3.8 Fuori dal giro, detto a Tid

⚠️ Portato dentro il giro da Tid il 2026-12-01 (§3.7-bis, §3.9).

* Lo stesso `23503` grezzo vale per ogni FK di `clienti` verso un catalogo: un `termine_pagamento_id` o un
  `modalita_pagamento_id` che non esiste risponde `E_DATABASE`, e il BE ne legge solo la forma (verifica del giro BE di
  T3, 2026-12-01). Il guard di questo giro è la prima occorrenza di «il codice esiste, detto prima della FK»: alla
  seconda nasce il building block (regola del 2). Se il tema va aperto lo decide Tid; qui non entra.

### 3.9 Il giro scritto (sessione DB, 2026-12-01; provato sullo scratch, non applicato)

**ChangeSet** (range di Tid 20261201-01 … -08, tutti usati):

| # | File | Che cosa |
| --- | --- | --- |
| -01 | `00_schema/config/…-create-config-tipi-garanzia` | la tabella: `codice_interno`, `codice`, `descrizione`, `ordine`, `attivo`, `obsoleto_dal`, audit, `tx_id` |
| -02 | `00_schema/anagrafiche/…-alter-clienti-garanzia-tipo-varchar` | `garanzia_tipo` a `varchar(40)` (`USING btrim`), via il CHECK `IN ('D','F')`. Prima dei trigger che nominano la colonna nell'elenco `OF`: PostgreSQL rifiuta l'`ALTER TYPE` dopo |
| -03 | `20_code/anagrafiche/…-create-fn-garanzia-tipo-proposto` | `anagrafiche.fn_garanzia_tipo_proposto(p_chi)`, gemella di `script.fn_tipo_contatto_proposto_id` |
| -04 | `20_code/anagrafiche/…-create-trgfn-clienti-guard-cataloghi` | il guard: garanzia → `E_CLIENTE_GARANZIA_TIPO_INESISTENTE`; termine e modalità → `E_PADRE_INESISTENTE`; sempre col campo |
| -05 | `20_code/anagrafiche/…-create-trigger-clienti-guard-cataloghi` | `trg_clienti_a10_guard_cataloghi_ins_upd`, `BEFORE INSERT OR UPDATE OF` le tre colonne |
| -06 | `20_code/anagrafiche/…-create-trigger-clienti-garanzia-non-ritirata` | il require OBSOLETO montato a mano sulla garanzia (D-4) |
| -07 | `80_data/changelog/…-seed-tipi-garanzia` | il seed `D`, `F`, chiave `codice_interno`, primo impianto per riga |
| -08 | `80_data/changelog/…-fk-default-clienti-garanzia-tipo` | `fk_clienti_tipi_garanzia` (RESTRICT) e il DEFAULT `anagrafiche.fn_garanzia_tipo_proposto('anagrafiche.clienti.garanzia_tipo')` |

**CSV** (righe aggiunte ai mirror esistenti): `config/tipi_garanzia.csv` (nuovo); `parameters` (65,
`GARANZIA_TIPO_PROPOSTO` = `D`, `ammette_override`), `parameter_fk_surrogate` (10), `tabelle_gestibili` (96, lookup e
pannello), `codici_errore` e `messaggi_errore` (`E_CLIENTE_GARANZIA_TIPO_INESISTENTE`, «Il tipo di garanzia %s non
esiste.», id 1583), `storico_set_storicizza` (classe C), `storico_scope_policy` (182, `NESSUNO`),
`automazione_seed_primo_impianto` (8, per riga). La nota di `E_PADRE_INESISTENTE` e la causa del suo messaggio dicevano
«solo dove non c'è una FK»: aggiornate.

**pgTAP**: `anagrafiche/test-clienti-garanzia-tipo-catalogo-v1` (nuovo, plan 26). Riscritti nello stesso giro:
`dbops/test-character-n-v1` (la colonna esce dal registro) e il caso «atomicità» di `anagrafiche/test-fn-update-cliente-v1`
(asseriva il `23503` della FK su una modalità che non esiste: ora il codice `E_PADRE_INESISTENTE`).

**Doc**: guida `generazione-cliente` (era indietro: catalogo, tipo proposto, ritiro, rifiuto), guida `uso-di-obsoleto`
(«Dove è applicato»), pagine `manual/` nuove `config/tipi_garanzia` e `anagrafiche/fn_garanzia_tipo_proposto`,
`anagrafiche/clienti` aggiornata.

**La prova sullo scratch** (`zeroerp_ruoli`, 2026-12-01). `prova_changeset.py` coi changeSet in ordine e tre YAML di
SIMULAZIONE nello scratchpad (le righe nuove dei mirror; il seed; in coda il giro delle automazioni di `ci_apply`
con il GRANT del loop): non provano i caricatori, provano chi viene dopo.

* il test nuovo: senza l'estratto rosso, con l'estratto **26/26**; col mutante (guard tolto, DEFAULT `'D'`) cadono i
  casi 9-17 e quelli a valle (14 rossi): il test distingue;
* `test-fn-update-cliente-v1` 23/23 (senza: rosso il caso riscritto), `test-character-n-v1` 8/8 (senza: rosso);
* invariati fra senza e con: `storico-scope-policy` 35, `storico-tabelle-del-pannello` 9, `fk-nome-dice-cosa-porta` 2,
  `automazione-attivo-senza-filtro-nome` 13, `riferimenti-morti` 12, `seed-primo-impianto-software` 27,
  `vw-parameter-fk-surrogate-dangling` 6, `vw-codici-errore-motivo-nominato` 10, `stati-check-scrittori` 17,
  `catalogo-messaggi-errore-completo` 7, `fn-pannello-colonne-scrivibili` 7, `fn-crea-cliente` 25,
  `fn-lookup-utilities-per-ba` 7, `clienti-fornitura-immutabile` 6, `trigger-attivo-orfani` 10. `seed-primo-impianto-postura` (6/3) e
  `pannello-porta` (8/3): gli stessi rossi senza e con, i test di perimetro corsi da owner.

**Sul runner di Tid** (2026-12-01, dopo l'apply): il test nuovo era rosso su 4 e 5. Il test, non il giro: confrontava il
testo di `pg_get_constraintdef` e `pg_get_expr`, che il runner ricostruisce senza `config.`/`anagrafiche.` (sono nel
suo `search_path`, non in quello dell'owner della prova). Riscritti per OID e `pg_depend`; il `p_chi` del DEFAULT lo
prova il caso 10. Rilanciato con `testpgtap.sh`: 26/26; `guardrail_pgtap_testo_catalogo` verde.

**Checksum di -03 e -04** (2026-12-01): Tid ha applicato il giro su dbdev e sullo scratch alle 16:09:51; io ho tolto
la marca del brief dai due COMMENT (guardrail `comment_al_presente`) alle 16:10:23. Liquibase rifiuta i due checksum.
La sola differenza fra file e database e' il testo dei due COMMENT; i file non sono ancora committati. Riallineamento
proposto a Tid: i due `COMMENT ON` del file e `md5sum = NULL` sulle due righe di `databasechangelog`, su dbdev e
sullo scratch (script nello scratchpad della sessione). ✅ Fatto da Tid (2026-12-01): checksum dei file su entrambi i
database, COMMENT al presente (verificato sul catalogo).

**Garanzie ritirate** (AGENTS §«Una garanzia ritirata…»):

* `chk_clienti_garanzia_tipo` garantiva «il tipo è `D` o `F`». Lettori DB: nessuno confronta il valore (§3.1:
  `fn_crea_cliente` e `fn_update_cliente` lo scrivono soltanto), quindi nessuno da adeguare. Lato BE/FE la richiesta
  di censimento è nel §4.
* Il DEFAULT costante `'D'` garantiva «un cliente nato senza tipo ha `D`». Ora vale il parametro, con gli override:
  nessun lettore DB conta sul valore.

⚠️ **Deciso da Tid il 2026-12-01: il BB ora (§3.10).** Da dire a Tid (2026-12-01): la famiglia «codice proposto da un parametro» ha ora tre membri scritti sul posto
(`script.fn_stato_proposto_id`, `script.fn_tipo_contatto_proposto_id`, `anagrafiche.fn_garanzia_tipo_proposto`):
stessa lettura del parametro, stesso fail-loud. Il pezzo comune (parametro obbligatorio dalla sessione,
`E_CONFIG_MANCANTE`) è un building block candidato; estrarlo vuol dire riscrivere le due esistenti, cioè changeSet oltre
il range. Lo decide Tid.

### 3.10 Il secondo giro (Tid, 2026-12-01: «ok punto 2, ok BB, parti da 20261201-09»)

* **Lo stato che non esiste alla nascita**: `fn_crea_cliente` accetta `stato_cliente_id` da chi chiama, e uno stato
  che non esiste usciva come `fk_stati_cliente_config` (23503 → `E_DATABASE`), provato sullo scratch il 2026-12-01.
  In modifica lo diceva gia' la matrice (`E_CLIENTE_STATO_TRANSIZIONE_INVALIDA`). Entra nel guard dei cataloghi, con
  `E_PADRE_INESISTENTE` e il campo: -09 la funzione, -10 il trigger con la colonna nell'elenco `OF`.
* **Il building block** della famiglia «codice proposto da un parametro»: -11 il BB, -12 … -14 le tre funzioni che lo
  chiamano, le copie ritirate nello stesso giro.
* Range: da 20261201-09 (Tid); occupati -09 … -14.

**Scritto** (sessione DB, 2026-12-01; provato sullo scratch). ✅ Applicato da Tid su dbdev e sullo scratch, pgTAP
verdi, doc auto-generata rigenerata (2026-12-01); verificato sul catalogo: sei righe in `databasechangelog` per
database, `stato_cliente_id` nell'elenco `OF` del guard, le tre funzioni chiamano il BB.

| # | File | Che cosa |
| --- | --- | --- |
| -09 | `20_code/anagrafiche/…-update-trgfn-clienti-guard-cataloghi-stato` | il blocco 4: uno stato che non esiste → `E_PADRE_INESISTENTE`, campo `stato_cliente_id`. Corpo = il vivo del -04 |
| -10 | `20_code/anagrafiche/…-update-trigger-clienti-guard-cataloghi-stato` | il trigger rimontato con `stato_cliente_id` nell'elenco `OF`; ordina prima di `trg_clienti_a10_guard_stato_date`, quindi in modifica uno stato che non esiste lo dice lui e non la matrice delle transizioni |
| -11 | `20_code/script/…-create-fn-parametro-obbligatorio-di-sessione` | il BB `script.fn_parametro_obbligatorio_di_sessione(p_code, p_chi)`: cascata di sessione, assente o vuoto `E_CONFIG_MANCANTE` |
| -12 | `20_code/script/…-update-fn-stato-proposto-id-dal-bb` | la lettura dal BB; COMMENT al presente (nominava il livello «sessione» uscito dal modello e lettori che non sono piu' quelli) |
| -13 | `20_code/script/…-update-fn-tipo-contatto-proposto-id-dal-bb` | idem; il lettore vero e' `script.fn_applica_crea_utente_tecnico` |
| -14 | `20_code/anagrafiche/…-update-fn-garanzia-tipo-proposto-dal-bb` | idem |

Non sono copie gli altri due chiamanti di `fn_get_parameter_di_sessione` (`anagrafiche.fn_scrivi_dati_societari`,
`vendite.fn_listini_in_scadenza_senza_successore`): non pretendono il valore.

**pgTAP**: `test-clienti-garanzia-tipo-catalogo-v1` passa a plan 29 (19-21: lo stato alla nascita, il suo campo, la
modifica); `script/test-fn-parametro-obbligatorio-di-sessione-v1` nuovo (plan 8: il valore, l'override, vuoto e spazi,
il parametro che non esiste, e le tre funzioni che chiamano il BB senza rileggere il parametro).
**CSV**: la nota di `E_PADRE_INESISTENTE` nomina anche lo stato. **Doc**: pagina `manual/` nuova del BB; le tre
funzioni, `clienti` e la guida `generazione-cliente` nominano lo stato e il BB.

**La prova** (2026-12-01):
* il test del BB: senza rosso, con l'estratto 8/8;
* il test della garanzia, col runner (`testpgtap.sh`) su dbdev e sullo scratch col giro 1 applicato: rossi i soli
  19-21, col difetto (`fk_stati_cliente_config`, e in modifica `E_CLIENTE_STATO_TRANSIZIONE_INVALIDA`); con l'estratto
  in `prova_changeset.py` 19-21 verdi. ⚠️ Nella prova il file si interrompe al caso 28: il `DELETE` del tipo di prova
  lo ferma il guard del seed di primo impianto, perche' la prova gira come sessione del migratore e la riga inserita
  dal test risulta una riga di seed. Col runner, su dbdev e sullo scratch, il caso 28 passa: e' un effetto della prova,
  non del giro;
* invariati fra senza e con: `tipo-contatto-proposto` 12, `fn-get-parameter-di-sessione` 15,
  `indirizzo-libero-due-forme` 28, `fn-crea-utente-tecnico` 14, `fn-update-cliente` 23, `fn-crea-cliente` 25,
  `cliente-manuale-chiave-unica` 29, `fn-disdetta-cliente` 12, `cliente-chiusura-inclusiva-e-nascita` 13,
  `riferimenti-morti` 12, `catalogo-messaggi-errore-completo` 7, `vw-codici-errore-motivo-nominato` 10;
* `config/test-toponomastica-stradario-generale` non si prova con l'estratto: non gira in transazione (comincia con
  un `DELETE`). Chiama `fn_stato_proposto_id` dal trigger normalize: resta al runner di Tid;
* guardrail verdi (`comment_al_presente`, `forme_changeset`, `sql_letterali`, `run_on_change`, `precondition_seed`,
  `pgtap_preambolo`, `pgtap_testo_catalogo`, `ddl_su_trigger_automazione`).

### 3.11 La verifica dei due giri (`/verifica-db`, sessione DB nuova, 2026-12-01)

I 14 changeSet sono applicati su dbdev e sullo scratch (`databasechangelog`, stessi checksum dei file): una
correzione a un changeSet ne vorrebbe uno nuovo. Nessuna lo ha chiesto.

**Guardato, e regge.** Numeri senza doppi; nessun changelog pushato modificato (i CSV sono `runOnChange` in
`80_data`). Sul catalogo di dbdev: nessun `BEFORE` di `clienti` scrive le quattro colonne del guard, quindi `UPDATE OF`
è giusto; `a10_guard_cataloghi` ordina prima di `a10_guard_stato_date`; il framework ha montato il require ATTIVO e il
block su `tipi_garanzia`, più lucchetto, maiuscolo, seed di primo impianto e storico. I corpi di -12 e -13 contro la
doc auto-generata di prima: cambia il solo passo 1, nessuna regressione. Su un database da zero il parametro
(`20250715-01`) si scrive prima della riga del registro (`20260520-02`) e del seed dei tipi: il registro non lo
rifiuta. I due pgTAP nuovi costruiscono i loro casi.

**Guide** (`scripts/guide_coinvolte.py --oggetti` sugli oggetti dei due giri): quelle che il §3.6 non nominava.

| Guida o nota | Esito |
| --- | --- |
| [configurazione-e-gestione-parametri](../../../guide/configurazione-e-gestione-parametri.md) | **guida indietro**: non nominava il BB (l'unico nome orfano dello script). Corretta: il BB nel «Vedi anche» e accanto a `fn_get_parameter_di_sessione` |
| [gestione-degli-indirizzi](../../../guide/gestione-degli-indirizzi.md) | **guida indietro**: lo stato proposto «si può cambiare … per sessione», livello uscito dal modello il 2026-11-09. Corretta |
| [gestione-dei-contatti](../../../guide/gestione-dei-contatti.md), nota `anagrafiche/_indirizzo-libero-o-dettaglio` | coerenti: il tipo e lo stato proposti, letti da una sede sola; il BB non cambia ciò che descrivono |
| [termini-di-pagamento](../../../guide/termini-di-pagamento.md) | coerente: non descrive il rifiuto di un termine che non esiste |
| [configurazione-iniziale-e-aggiornamenti](../../../guide/configurazione-iniziale-e-aggiornamenti.md), [automazione-db](../../../guide/automazione-db.md) | coerenti: il seed per riga è la forma che descrivono, senza un elenco delle tabelle |
| [generazione-cliente](../../../guide/generazione-cliente.md) | **guida indietro** sul secondo giro: il «Vedi anche» del guard non nominava lo stato. Corretta |

**Corretto** (file non applicati, nessun changeSet):

* `script/manual/fn_stato_proposto_id`, `script/manual/fn_tipo_contatto_proposto_id`: dicevano ancora «override per
  sessione», il livello che -12 e -13 hanno tolto dai COMMENT per lo stesso motivo; e la lettura passa dal BB.
  `anagrafiche/manual/fn_garanzia_tipo_proposto`: la lettura dal BB (-14);
* `parameters.csv`, righe 61 e 64: la descrizione nominava l'override «per sessione». Righe ricontate (11 campi);
* `anagrafiche/manual/clienti` e la guida `generazione-cliente`: il guard nel «Vedi anche» nomina anche lo stato;
* `test-clienti-garanzia-tipo-catalogo-v1`: l'intestazione elencava i soli changeSet -01 … -08; il test prova anche
  -09, -10 e -14.

**Da decidere (Tid).** ✅ Decise il 2026-12-01: V-1 **(a)**, e la domanda (b) in
[brief-db-padre-inesistente-prima-della-fk](../../work-in-progress/brief-db-padre-inesistente-prima-della-fk.md);
V-2 **nessun cambio**: il fail-loud resta, come deciso nel §3.7-bis.

* **V-1 — il padre che non esiste, detto prima della FK.** Il guard dei cataloghi scrive tre volte (termine,
  modalità, stato) la regola che `dbops.trgfn_child_requires_active_parent` ha già: la chiave non riferisce nessuna
  riga → `E_PADRE_INESISTENTE`, con gli stessi valori di contesto. La regola è la stessa; cambia il momento (il
  require è differito e parla dopo la FK, il guard è `BEFORE`). Per il modello, ogni FK verso un catalogo risponde
  ancora `23503` su ogni altra tabella. (a) resta così, e il BB nasce alla seconda tabella, come dice -04; (b) un
  guard generico `BEFORE` per FK (forma del require, montato a mano o dal framework) che prenda il posto dei blocchi 2-4.
  Proposta: **(a)** per questo giro, e la domanda (b) in un brief suo: tocca ogni tabella con una FK verso un catalogo.
* **V-2 — il tipo proposto ritirato.** Se l'installazione ritira il tipo che il parametro propone, ogni cliente creato
  senza tipo si ferma con `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA` (il caso 24 lo prova): chi crea legge «tipo ritirato»
  di un tipo che non ha scelto. Fail-loud voluto (§3.7-bis), e vale anche per stato e tipo di contatto proposti.
  Proposta: nessun cambio ora; se serve, la frase del rifiuto. Lo dico perché non sia una sorpresa.

**Non verificato:** le corse pgTAP complete e le baseline (le lancia Tid); il caricatore del CSV dei parametri con la
descrizione corretta, che gira alla prossima migrazione.

## 4. La ricaduta sul team BE/FE (dopo l'apply)

⚠️ Riscritto il 2026-12-01 col giro (§3.9): le decisioni D-1 … D-5 sono prese. **Chi cambia per primo: il DB.** Fino al
giro BE/FE il drawer resta valido: manda `D` o `F`, che il catalogo ha. Il cancello delle policy del backend
(`test_error_codes_db_policy_guardrail`) è rosso dal push del DB fino al punto 1.

1. **Il codice nuovo** `E_CLIENTE_GARANZIA_TIPO_INESISTENTE` (`DATO_ERRATO`, campo `garanzia_tipo`, frase «Il tipo di
   garanzia %s non esiste.»): rigenerare le policy dal catalogo e il ripiego del messaggio. `E_PADRE_INESISTENTE` ha
   già la sua policy; da oggi lo ricevono anche `termine_pagamento_id` e `modalita_pagamento_id` del cliente (prima
   `23503`, cioè `E_DATABASE` senza campo): il form accende il campo che il contesto nomina.
2. **La lettura della forma** di `garanzia_tipo` in `_LETTURA_CAMPI_CLIENTE` (`clienti_service.py`): via `max_len=1` e
   il maiuscolo (D-3: il codice è un `codice_interno` qualunque, fino a 40 caratteri, e la sua forma la decide il
   catalogo). Resta «una stringa»; i valori li giudica il DB.
3. **Il drawer del cliente** (`ClienteDrawer.vue`): le opzioni dal lookup generico su `config.tipi_garanzia` (la riga
   in `config.tabelle_gestibili` c'è, `lookup = true`), con il valore `codice_interno` e l'etichetta `descrizione`; ritirare
   `garanziaTipoOptions` e le chiavi i18n `opt_garanzia_*`. Per un cliente nuovo o un cambio la tendina chiede gli
   obsoleti esclusi (`includi_obsoleti = false`); il tipo ritirato che un cliente ha già deve restare leggibile nel
   suo dettaglio.
4. **Il tipo proposto nel form** (D-1 b): il parametro `GARANZIA_TIPO_PROPOSTO`, con la cascata degli override, come
   gli altri valori proposti dei form-defaults. Se il form non manda la chiave, il DB scrive lo stesso valore (DEFAULT
   della colonna): il form lo mostra, non lo decide.
5. **Il pannello di configurazione**: `config.tipi_garanzia` ha `pannello = true` (D-5). Se il pannello del FE ha un
   elenco suo delle tabelle o delle etichette, va aggiunta.
6. **Censimento** (garanzia ritirata, §3.9): censire i lettori applicativi di `garanzia_tipo` che contano su «il valore
   è `D` o `F`» (etichette, filtri, esportazioni, test, fixture), non solo il drawer: da oggi un'installazione aggiunge
   tipi dal pannello.

Il ritorno va nel brief, punto per punto, con l'esito («fatto», «non serve perché…»).

### 4.1 Il ritorno del team BE/FE (sessione BE/FE, `dev/backend-tid`, 2026-12-01; collaudato e committato)

**Guide** (`scripts/guide_coinvolte.py` sui file toccati e su `config.tipi_garanzia`,
`anagrafiche.fn_garanzia_tipo_proposto`, `anagrafiche.clienti`): [generazione-cliente](../../../guide/generazione-cliente.md)
coerente (descrive il catalogo, il tipo proposto, il ritiro e il rifiuto; il form ora fa lo stesso, e la guida non
descrive rotte né maschere); [uso-di-obsoleto](../../../guide/uso-di-obsoleto.md) coerente (la tendina esclude i tipi
ritirati e tiene leggibile quello che il cliente ha); [configurazione-e-gestione-parametri](../../../guide/configurazione-e-gestione-parametri.md)
coerente (descrive il livello «funzione», ed è il motivo del punto 4); [termini-di-pagamento](../../../guide/termini-di-pagamento.md)
coerente. Le altre guide dello script nominano `clienti` per altro.

1. **Il codice nuovo — fatto.** `genera_error_policies` col DB allineato a git (il codice è nel CSV di `fb5f19141`):
   il diff è il solo `E_CLIENTE_GARANZIA_TIPO_INESISTENTE` (`DATO_ERRATO`, 400) e la nota rigenerata di
   `E_PADRE_INESISTENTE`, nessuna classe spostata; `--check` pulito. Ripiego senza `%s` in `error_messages_fallback.py`
   («Il tipo di garanzia indicato non esiste.»). Il form accende il campo che il contesto nomina già da sé
   (`useApiHandler` → `campiErrati`): la tendina del tipo ha `:invalid`, e dalla `/verifica` del 2026-12-01 anche
   quelle di termine e modalità (`E_PADRE_INESISTENTE` col campo), che prima non l'avevano.
2. **La lettura della forma — fatta.** `garanzia_tipo` in `_LETTURA_CAMPI_CLIENTE`: una stringa col tetto della colonna
   (`varchar(40)`), senza maiuscolo né lettera unica; `_upper_o_none` ritirata (nessun altro lettore). Un codice di più
   lettere passa com'è (test nuovo), uno di 41 caratteri è il 400 col campo.
3. **Il drawer — fatto.** `ClienteDrawer.vue`: `LookupSelect rel="config.tipi_garanzia" value-field="codice_interno"
   :includi-obsoleti="false"`, con `voceCorrente` dal dettaglio per il tipo ritirato o spento che il cliente ha (marcato
   «non attiva»). Il dettaglio (`ClientiRepository.get_cliente`) porta `garanzia_tipo_codice` e
   `garanzia_tipo_descrizione` dal catalogo (LEFT JOIN su `codice_interno`). Ritirate `garanziaTipoOptions` e le chiavi
   `opt_garanzia_deposito`/`opt_garanzia_fidejussione` (it, en). In modifica il campo si svuota (`show-clear`); alla
   nascita no, perché un `null` diventa il DEFAULT. Il ripiego `(d.garanzia_tipo || 'D')` del popolamento è tolto: un
   cliente senza tipo si mostra senza tipo.
4. **Il tipo proposto — fatto, con una rotta nuova.** `GET /api/v1/anagrafiche/clienti/form-defaults/` →
   `{garanzia_tipo}`, letto con `anagrafiche.fn_garanzia_tipo_proposto` e **lo stesso `p_chi` del DEFAULT**
   (`anagrafiche.clienti.garanzia_tipo`, costante `CHI_GARANZIA_TIPO_PROPOSTO`). Il perché è nel modello, non in una
   preferenza: `config.parameter_overrides` ha il livello «funzione» (`function_name`), che il DEFAULT legge e
   `GET /core/parameters/defaults/` (`ParameterService.get_defaults`) no; con quel lettore un override per funzione
   farebbe proporre al form un tipo e scrivere al DB un altro. Il precedente è la tendina degli stati
   (`proposto` da `script.fn_stato_proposto_id`). Il drawer lo legge all'apertura in creazione e lo scrive solo nel
   campo vuoto, **dopo** il controllo di versione dell'apertura (`fgFv.isCurrent`): la prima stesura lo scriveva
   dentro la lettura, e una risposta arrivata dopo una riapertura in modifica finiva nel form di un cliente senza tipo
   (colonna nullable), che il Salva mandava (`/verifica` 2026-12-01, test nuovo rosso col codice di prima); una lettura fallita (`E_CONFIG_MANCANTE`, `E_DEFAULT_ERRATO`) va in toast e lascia il campo vuoto.
   Il test sul DB vero prova che il tipo che il DB scrive per la chiave assente è quello di `form_defaults`.
5. **Il pannello — fatto.** Il FE tiene le etichette per tabella (`config_panel.tabelle.config.*`): aggiunta
   `tipi_garanzia` («Tipi Garanzia», «Guarantee Types»). Le etichette delle colonne sono già quelle generiche.
6. **Censimento — fatto.** Lettori applicativi di `garanzia_tipo` (ricerca su tutto il repo fuori da `db/`):
   * `ClienteDrawer.vue` (opzioni a mano, default `'D'`, ripiego `'D'`): adeguato (punti 3 e 4);
   * `it.json`/`en.json` (`opt_garanzia_*`): ritirate;
   * `clienti_service.py` (`_LETTURA_CAMPI_CLIENTE`): adeguato (punto 2);
   * `clienti_repository.py` (`get_cliente`): non contava su `D`/`F`, ora porta anche codice e descrizione;
   * `views_clienti.py` (schema della PATCH, `CharField`): non ne dipende, non elenca valori;
   * test: `test_clienti_service.py` (i casi «`XY` è un 400» e «`' f '` → `'F'`» erano la forma vecchia: riscritti),
     `test_clienti_fornitori_scrittura_db.py` (asseriva il DEFAULT `'D'` e scriveva `'D'`: ora il proposto, letto),
     `test_clienti_api.py` e `test_clienti_repository.py` (`'F'`/spazi nel trasporto mockato: non dipendono dai valori
     ammessi), `ClienteDrawer.spec.js` (due casi nuovi);
   * liste, viste di lista, export, assistente AI, portale, smoke: nessuno legge la colonna (`vw_clienti_lista` non la
     porta, §3.1);
   * doc: `docs/it/backend/anagrafiche/manual/api_clienti.md` diceva «più lungo di un carattere», «si legge maiuscolo»
     e «fuori elenco è ancora `E_DATABASE`»: aggiornata (la rotta nuova, il campo, i tre rifiuti del DB, il dettaglio).

**Provato** (i soli moduli toccati, AGENTS §«I test si lanciano sul blocco»): `test_clienti_service` 44,
`test_clienti_api` + `test_clienti_repository` 9, `test_clienti_fornitori_scrittura_db` 4 sul DB vero
(`ZEROERP_TEST_DB_E2E=1`), i cancelli `test_copertura_doc_api(_cancello)`, `test_error_policies_divergenza_db`,
`test_error_policies_classi` 36, `test_schema_openapi_registro` 5; `ClienteDrawer.spec.js` 9 (dopo la `/verifica`), `LookupSelect.spec.js`;
ruff, eslint, mypy a cricchetto (0 rilievi nuovi).

**Collaudo a video di Tid (2026-12-01): fatto.** Il drawer del cliente (tipo proposto, tendina, voce ritirata, toast del
parametro mancante), le voci correnti degli altri drawer del BB `voceDalDettaglio`, la sezione indirizzi della
nascita e la riapertura in modifica dopo la creazione di cliente e contratto (le tre correzioni sotto vengono da
qui). **Non provato:** la suite intera (la fa la CI).

**Fuori dal giro, fatto su richiesta di Tid (`/verifica` 2026-12-01):** il termine e la modalità di pagamento del
drawer non avevano `:invalid`, quindi `E_PADRE_INESISTENTE` col campo arrivava in toast senza accendere la tendina.
Ora la accendono (test nuovo nello spec, rosso senza le due righe).

**`/verifica` 2026-12-01:** oltre ai due punti sopra, `ClientiRepository.get_garanzia_tipo_proposto` non usa più un
`assert` sulla riga (una funzione scalare torna sempre una riga). Rilanciati i 52 test BE dei tre moduli (DB vero
compreso), ruff, `ClienteDrawer.spec.js`, i18n e classi morte: verdi.

**Building block `voceDalDettaglio` (regola del 2, ok Tid 2026-12-01, dalla stessa `/verifica`):** la voce che il
record ha già, per la `voceCorrente` di `LookupSelect`, era scritta a mano in cinque punti. Ora è
`core/utils/voceDalDettaglio.js` (`voceDalDettaglio(dettaglio, { valore, valueField, campi })`, più la forma condivisa
`VOCE_REGIME_FISCALE`), usata da `ClienteDrawer` (garanzia), `ArticoloDrawer` (causale onere), `TitoloIvaDrawer`,
`MagazzinoDocumentoSelect`, `EmittenteFiscaleDrawer` e `FornitoreDrawer`. Ritirato `voceRegimeFiscale` (file e spec),
catalogo BB e indice rigenerato, rimandi nei commenti BE aggiornati. Provati: lo spec del BB, gli spec dei drawer che
ne hanno uno (51 test), eslint, la build. `FornitoreDrawer`, `TitoloIvaDrawer` e `MagazzinoDocumentoSelect` non
avevano spec: ne hanno uno nuovo ciascuno, sulla voce che la tendina riceve (7 test; con il BB rotto cadono i 4 che
aspettano una voce).

**Fuori dal giro, trovato da Tid al collaudo (2026-12-01):** in creazione di cliente, fornitore e specializzazione la
sezione indirizzi non compariva, e il Salva tornava `E_INDIRIZZO_OBBLIGATORIO_MANCANTE`. Non veniva da questo giro: dal
BB della nascita (`9b268af15`) `NascitaRecapitiSezione` faceva `v-bind="props.nascita.legameIndirizzo"` su un `computed`
annidato nella prop, che il template non spacchetta. Corretto con `.value`; spec nuovo `NascitaRecapitiSezione.spec.js`
(rosso col codice di prima). Gli spec dei tre drawer fingevano collegamento o sezione, e non potevano vederlo.

**Fuori dal giro, sempre dal collaudo di Tid (2026-12-01):** dopo il Salva di un cliente nuovo il drawer si riapriva
in «Modifica» con l'utility vuota e garanzia e importo della creazione. La riapertura è voluta
(`useDrawerSavedListRefresh` → `editRow`), ma avviene col drawer già aperto e il `ClienteDrawer` guardava il solo
`visible`: il dettaglio non si leggeva. Ora guarda anche `mode` e `clienteId`, come `FornitoreDrawer`; test nuovo in
`ClienteDrawer.spec.js` (rosso col watch di prima). Lo stesso schema sembra esserci in `ContrattoDrawer` (crea, emette
`saved` senza chiudere, guarda il solo `visible`): segnalato a Tid e corretto col suo ok, stesso modo; spec nuovo
`ContrattoDrawer.spec.js` (rosso col watch di prima). Gli altri drawer riaperti da `useDrawerSavedListRefresh`
(articolo, listino) si chiudono da sé dopo la creazione, e la riapertura passa da `visible`.


**La verifica della sessione DB (2026-12-01).** Il commit BE/FE (`cd430a696`, PR #323) è nel branch DB. I punti di
contatto col DB, contro il catalogo di dbdev:

* il DEFAULT di `anagrafiche.clienti.garanzia_tipo` è `fn_garanzia_tipo_proposto('anagrafiche.clienti.garanzia_tipo')`:
  lo stesso `p_chi` di `CHI_GARANZIA_TIPO_PROPOSTO` della rotta `form-defaults`, quindi il form propone ciò che il DB
  scrive anche con un override per funzione (punto 4). Il parametro risponde `D`;
* `fk_clienti_tipi_garanzia` riferisce `codice_interno`, la colonna del LEFT JOIN del dettaglio e del `value-field`
  della tendina (punto 3); `config.tipi_garanzia` non ha RLS, quindi il JOIN non perde la descrizione per ruolo;
* `config.tabelle_gestibili` (riga 96) ha `lookup` e `pannello` veri (punti 3 e 5);
* la policy di `E_CLIENTE_GARANZIA_TIPO_INESISTENTE` e la nota di `E_PADRE_INESISTENTE` in
  `error_policies_generated.py` sono quelle del catalogo (punto 1);
* nel FE non resta un elenco `D`/`F` scritto a mano: `garanziaTipoOptions` e `opt_garanzia_*` sono solo nei commenti che
  ne datano il ritiro (punto 6).

Le guide: gli esiti del BE (in testa a questa sezione) reggono; i drawer toccati fuori dal giro (`voceDalDettaglio`,
la sezione indirizzi della nascita, la riapertura in modifica) non cambiano ciò che una guida descrive. **Esito:
coerente, niente da chiedere al team BE/FE.**
