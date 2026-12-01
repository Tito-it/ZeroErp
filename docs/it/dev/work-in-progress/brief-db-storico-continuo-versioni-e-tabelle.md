# Brief DB — Lo storico continuo: che cosa fa una versione, e quali tabelle entrano

## ⏭️ Chi riparte — aggiornato al 2026-12-01

**Riparte: Tid**, col via e con l'ordine rispetto al brief fratello (D-C-0). Il brief è **aperto, non iniziato**:
nessuno sviluppo, nessun range di changeSet. Le decisioni di §2 reggono; l'analisi critica del 2026-12-01 (§7) corregge
i fatti di §3 e il motivo di D-C-0, e le sue due decisioni sono prese (Tid, 2026-12-01): **un giro DB solo, in tre
blocchi** (A1, A2, B) con un apply (D-C-1 **b**, rivista lo stesso giorno), la differenza fra riga e storico si
dichiara (D-C-2 **a**). Il team BE/FE riceve una richiesta sola, a DB chiuso. Nasce alla
chiusura di [brief-db-storico-scrivibile-dall-app](../work-done/2026/brief-db-storico-scrivibile-dall-app.md) (giri 4
e 5, R-6 e R-7 di §5.8), per decisione di Tid del 2026-12-01.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | D-C-0: il via, e quale dei due brief dello storico parte prima | §4 | — |
| 2 | team DB | Il giro, in tre blocchi nell'ordine dei changeSet: **A1** il BB delle colonne tecniche e il ritiro delle copie (§7.1); **A2** il salto nello storico, i trigger dopo lo storico e il loro presidio, i pgTAP rossi (§7.2-7.4); **B** le 55 tabelle del pannello. Prova per blocco, guide, nota, pagine `storico/manual/`; censimento dei lettori lato DB | §5, §7 | 1, range |
| 3 | Tid | Apply unico, pgTAP col runner, doc rigenerata; commit, push e PR | — | 2 |
| 4 | team BE/FE | La richiesta unica (§6), all'arrivo del giro (`/arrivi-db`): chi conta su una versione a ogni salvataggio; chi legge «ultima modifica» dalla riga e dallo storico come la stessa cosa; le 8 tabelle con le colonne di audit nuove; l'audit e le 55 tabelle nuove | §6 | 3 |
| 5 | team DB | Ciò che il BE/FE rimanda al DB, se rimanda qualcosa; archiviazione | — | 4 |

**Decisioni aperte di Tid:** D-C-0. ✅ D-C-1 **b** (rivista: un giro in tre blocchi) e D-C-2 **a** (Tid, 2026-12-01).
**Da committare:** l'analisi critica (§7), le decisioni D-C-1 e D-C-2, e gli aggiornamenti di testata, §0, §3, §4,
§5, §6 (2026-12-01).

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-01. **A chi:** Tid e team DB.
>
> **Brief vicini verificati** (2026-12-01, ricerca su `storico`, `trgfn_storico_generic`, `storicizz` in
> `work-in-progress/`):
> * [brief-db-storico-documenti-dall-emissione](brief-db-storico-documenti-dall-emissione.md): il fratello, nato
>   insieme. Riscrive lo stesso trigger per la classe E. Chi parte secondo riparte dal corpo vivo del primo.
> * `brief-db-revisione-anagrafiche` (§18): ha lasciato a questo schema le pagine `storico/manual/` nel formato
>   vecchio (§5.3).
> * Piani che disegnano tabelle nuove con la colonna `storicizza` (`sviluppo-preventivi-acquisti`,
>   `crm-ticketing-pratiche`, `piano-autenticazione-provider-esterni-oauth`): la colonna non esiste più (D-S-2, giro
>   2 del brief d'origine). Una tabella nuova entra nel registro `config.storico_set_storicizza`. Si corregge quando
>   quei piani partono; qui è un fatto, non lavoro.
> * `fatturazione-modello-utilities-gas-ee-idrico` §11.10: «non disabilitare la storicizzazione di
>   `commesse_attivita`». Coerente con la revoca di D-S-11 b: quelle righe lasciano una versione a ogni scrittura del
>   processo. Nomina la colonna `storicizza`, che non c'è più.
> * `brief-incassi-riconciliazione-rate-promemoria`: `fatture_fondi_fattura_source` senza storico. Per D-S-13 le
>   tabelle fuori dal pannello si guardano dominio per dominio, quando un cantiere le tocca: non entra qui.
> * `integrazione-ai-sviluppo-v2`: un campo `ai_initiated` nelle tabelle `storico.*`. Stesse tabelle, altro tema.
>
> **Guide verificate** (`scripts/guide_coinvolte.py --oggetti`, 9 oggetti, 2026-12-01). Esito **preliminare**, da
> confermare all'analisi:
>
> | Guida o nota | Esito |
> | --- | --- |
> | `storicizzazione-tabelle` | **indietro** sul giro A: §«Trigger function» descrive una versione a ogni `UPDATE`. Si riscrive nel giro |
> | nota `dbzero/storico/_tabelle-storico` | **indietro** sullo stesso punto. Il `tx_id` è stato corretto il 2026-12-01 |
> | `automazione-db`, `audit-e-tracciabilita`, `presidi-e-registri-del-debito` | da rileggere: nominano il registro e il trigger |
> | `architettura-permessi-e-autorizzazioni` | da rileggere: §13.2, l'audit degli override legge lo storico, e il giro A toglie le versioni vuote |
> | `iva-risolutore-di-riga`, `soggetti-e-ruoli-anagrafici`, `gestione-commesse`, `fatturazione`, `gestione-listini`, `uso-di-obsoleto`, `catasto-delle-istanze`, `generazione-cliente`, `gestione-degli-indirizzi` | trovate per tabella; nessuna frase su quando nasce una versione: **coerenti** per assenza, da confermare |
>
> **Orfani** dello script: `script.fn_doc_lock_regola`, `script.trgfn_righe_guard_esclusione_immutabile`. Sono le due
> sedi della costante delle colonne tecniche; il BB che il giro A estrae li riguarda (§5.1). ⚠️ Le sedi sono almeno
> dieci (analisi critica, §7.1): al giro lo script si rilancia con `--oggetti` su tutte, e le guide trovate prendono il
> loro esito. Gli esiti sopra restano **preliminari** fino a quel giro.

## 0. Il piano da percorrere

**Le decisioni**
- [x] R-6: niente versione se la riga non cambia, a parte le colonne tecniche (Tid, 2026-12-01)
- [x] D-S-11 b revocata: nessun registro delle colonne di processo (Tid, 2026-12-01)
- [x] R-7: il `tx_id` sulle versioni. C'è già, nessun lavoro (2026-12-01)
- [x] Analisi critica: §7 (2026-12-01)
- [ ] D-C-0: il via, e l'ordine col brief fratello (Tid)
- [x] D-C-1 **b**: A1 e A2 separati; le copie a 5 colonne passano alle 3, il pannello resta dov'è (Tid, 2026-12-01). Rivista lo stesso giorno: **un giro solo, tre blocchi (A1, A2, B), un apply**
- [x] D-C-2 **a**: la riga dice l'ultimo salvataggio, lo storico l'ultimo cambio; si dichiara (Tid, 2026-12-01)

**Il giro — un range, un apply; i blocchi nell'ordine dei changeSet, ognuno coi suoi pgTAP e la sua prova**

*Blocco A1 — il BB delle colonne tecniche*
- [ ] Le copie rilette sul corpo vivo (§7.1 è una ricerca sui corpi: si completa), lettori delle tre copie a 5 colonne
- [ ] pgTAP rossi: il BB; un cambio del solo `user_insert` sulle tre copie a 5 colonne (oggi passa, dopo no)
- [ ] Il BB in `script`, le copie ritirate nello stesso blocco; catalogo dei BB lato DB
- [ ] Prova sullo scratch dei soli changeSet di A1

*Blocco A2 — niente versione se la riga non cambia*
- [ ] Censimento dei lettori lato DB (§6: i noti scritti il 2026-12-01, resta l'SQL dinamico)
- [ ] pgTAP rossi: salvataggio senza cambi, cambio delle sole colonne tecniche, cambio vero; `test-storico-indirizzi-continuo-v1` riscritto con cambi veri (§7.3)
- [ ] I sei trigger dopo lo storico alla loro fase, e il pgTAP di catalogo (§7.2)
- [ ] Il salto nel trigger, nella sezione di decisione (§7.4), che legge il BB di A1
- [ ] Guida `storicizzazione-tabelle` e nota `_tabelle-storico`, con la differenza fra riga e storico (D-C-2 **a**)
- [ ] Prova sullo scratch di A1 + A2

*Blocco B — le tabelle del pannello*
- [ ] L'elenco riletto sulla struttura (è del 2026-11-27)
- [ ] Le colonne di audit alle tabelle che non le hanno
- [ ] Le righe del registro (classe C) e di `dbops.storico_scope_policy`
- [ ] Prova sullo scratch di A1 + A2 + B

*Chiusura del giro*
- [ ] Le pagine `storico/manual/` nel formato vecchio (§5.3), riscritte sulla regola di A2
- [ ] La richiesta unica al BE/FE (§6) scritta nel brief
- [ ] `/verifica-db`
- [ ] Apply unico, pgTAP col runner, doc rigenerata (Tid); commit, push e PR

**Dopo il giro**
- [ ] Il ritorno del BE/FE (`/arrivi-db`): ciò che rimanda al DB, se rimanda qualcosa
- [ ] Archiviazione

## 1. Il problema, sul modello

Una versione dice «la riga era così da `valid_from` a `valid_to`». Ha senso solo se qualcosa è cambiato. Oggi il
trigger ne scrive una a **ogni** `UPDATE`, anche quando l'applicazione salva una riga identica. Cambiano solo l'ora,
l'autore dell'ultima modifica e il numero di transazione, che il database riscrive da sé a ogni salvataggio.
L'archivio si riempie di fotocopie uguali, e chi lo legge non distingue un cambio vero da un salvataggio.

E alcune tabelle di dati decisi non hanno storico: le 55 che l'utente modifica dal pannello di configurazione.

## 2. Le decisioni già prese

* **R-6** (Tid, 2026-12-01): **niente versione se la riga non è cambiata**. Il confronto ignora le colonne
  **tecniche**, che il database riscrive da sé: `data_update`, `user_update`, `tx_id`. Non c'è una lista da
  configurare tabella per tabella. Le colonne tecniche sono le stesse su ogni tabella, e il codice le conosce già.
* **D-S-11 b revocata** (Tid, 2026-12-01): niente registro delle colonne scritte da un processo. Il contatore del
  plafond (`anagrafiche.soggetti_titoli_iva`) e lo stato di fatturazione di `vendite.commesse_attivita` lasciano una
  versione a ogni scrittura del processo, come oggi. La versione è la riga intera, e vale per tutto il suo intervallo.
* **R-7** (Tid, 2026-12-01): il `tx_id` si scrive sulle versioni. **È già così**: ogni tabella di storico ha il
  trigger `dbops.trgfn_tx_id_managed` (114 su 114, catalogo di dbdev, 2026-12-01). La premessa di R-7 era sbagliata,
  e la nota `_tabelle-storico` che diceva il contrario è corretta.
* **D-S-12** e **D-S-13** (Tid, 2026-11-27): un catalogo che l'utente modifica dal pannello è un dato deciso, classe
  C. Le 55 tabelle del pannello senza storico entrano; le 8 senza `user_update` prendono prima le colonne di audit.
  Le tabelle fuori dal pannello si guardano dominio per dominio, quando un cantiere le tocca.

## 3. Fatti di struttura (catalogo di dbdev, 2026-12-01)

* ⚠️ **Superato dall'analisi critica del 2026-12-01 (§7.1)**: le sedi sono almeno dieci, con tre insiemi diversi.
  **Le colonne tecniche sono già una costante del codice, in due sedi**: `script.trgfn_righe_guard_esclusione_immutabile`
  (`c_tecniche CONSTANT text[] := ARRAY['data_update', 'user_update', 'tx_id']`) e `script.fn_doc_lock_regola`
  (`colonne_tecniche`). Il trigger dello storico sarebbe la **terza copia**. Per la regola del 2 la costante si
  estrae in un BB in `script`, letto da tutte e tre, e le due copie si ritirano nello stesso giro.
* **Chi riscrive le colonne tecniche**: `user_update` e `data_update` il trigger di audit
  (`script.trgfn_audit_data_user_generic`, a ogni `UPDATE`); `tx_id` `dbops.trgfn_tx_id_managed`. Con le tre colonne
  escluse dal confronto, l'ordine fra questi trigger e quello dello storico non conta. ⚠️ Vale solo per questi tre
  (analisi critica, §7.2): un altro `BEFORE UPDATE` che modifica `NEW` dopo lo storico rompe il confronto, ed esiste
  (`anagrafiche.bank_branches`).
* **Le tabelle del pannello** (2026-11-27, da rileggere): `config.tabelle_gestibili` ne ha 64 con `pannello = true`;
  55 senza storico. Di queste, 8 senza `user_update`: `config.categoria_accisa`, `classi_utenze`,
  `modalita_addebito_trasporto`, `stati_doc_fiscale`, `stati_doc_ordini`, `stati_sdi`, `tipi_utenze`,
  `vendite.stati_commessa`.

## 4. Le decisioni

Aperta: D-C-0. Prese il 2026-12-01: D-C-1 **b**, D-C-2 **a**.

* **D-C-0 — Il via, e l'ordine.** Questo brief e
  [brief-db-storico-documenti-dall-emissione](brief-db-storico-documenti-dall-emissione.md) riscrivono la stessa
  funzione. Proposta: **questo prima**. ~~Non ha decisioni di modello aperte, e il giro A è piccolo.~~ ⚠️ Motivo
  superato dall'analisi critica (§7): il giro A ha due decisioni (D-C-1, D-C-2) e non è piccolo (§7.1). Il motivo, sul
  modello: R-6 cambia **quando nasce una versione per ogni classe**, E compresa. Il blocco A2 scrive la sezione di
  decisione «si scrive una versione?» (§7.4), e R-5 vi aggiunge un motivo invece di riscriverla. Il fratello aspetta
  inoltre D-E-0, l'ok a un tema su tutte le famiglie di documenti. Il giro B dopo il giro A, così le 55 tabelle nuove
  nascono già con la regola definitiva.
* **D-C-1 — Il giro A in uno o in due giri.** L'estrazione del BB tocca più domini (§7.1: `pratiche`, `pagamenti`,
  `vendite`, `anagrafiche`, `script`), e per AGENTS si concorda con Tid. Strade:
  * **(a)** un giro solo: BB, ritiro delle copie e salto dello storico insieme;
  * **(b)** due giri consecutivi: **A1** estrae il BB e ritira le copie, senza cambiare lo storico (cambia solo il
    comportamento delle tre copie a 5 colonne, che passano alle 3); **A2** monta il salto nello storico, che legge il
    BB, coi suoi pgTAP rossi. La regola del 2 è rispettata: la copia dello storico non nasce mai.

  Proposta: **(b)**. A1 è un riordino quasi senza effetti, A2 è il cambio di comportamento: si provano e si leggono
  separati. Nello stesso punto, la proposta di §7.1: le copie a 5 colonne passano all'insieme (a), quella del pannello
  (insieme b, un'occorrenza) resta dov'è.

  ✅ **Deciso da Tid il 2026-12-01: (b), come proposto**, con la proposta di §7.1 sulle copie. I sei trigger dopo lo
  storico (§7.2) vanno in A2: è il giro in cui la garanzia diventa necessaria, e il rinomino di `bank_branches` cambia
  ciò che la versione fotografa.

  ⚠️ **Rivista da Tid lo stesso giorno: un giro DB solo, in tre blocchi (A1, A2, B), con un apply.** Di (b) resta la
  separazione come **blocchi**: ognuno coi suoi pgTAP rossi e la sua prova sullo scratch (A1 da solo, poi A1 + A2,
  poi tutti e tre), nell'ordine dei changeSet. Non restano gli apply separati. L'ordine dei changeSet basta alle due
  dipendenze: il salto di A2 legge il BB di A1, e le 55 tabelle di B nascono già con la regola di A2. Il team BE/FE
  riceve **una richiesta sola, a DB chiuso** (§6): nessun blocco gli chiede un cambio prima del successivo, e il
  censimento applicativo si fa all'arrivo del giro (AGENTS). Prezzo accettato: un pgTAP di A2 che non torna ferma
  anche B.
* **D-C-2 — «Ultima modifica» sulla riga e nello storico** (§7.5). Strade:
  * **(a)** si dichiara: la riga dice l'ultimo **salvataggio**, lo storico l'ultimo **cambio**. Nota
    `_tabelle-storico`, guida `storicizzazione-tabelle`, e la richiesta al BE/FE di §6;
  * **(b)** si estende R-6 all'audit: un `UPDATE` che non cambia niente lascia `data_update` e `user_update` com'erano.
    È un cambio di modello del trigger di audit, montato su tutte le tabelle, con lettori propri da censire.

  Proposta: **(a)**. (b) allarga il giro a un oggetto che R-6 non nomina.

  ✅ **Deciso da Tid il 2026-12-01: (a), come proposto.** Il trigger di audit non cambia. Si scrive in A2, nella nota
  `_tabelle-storico` e nella guida `storicizzazione-tabelle`, e va nella richiesta al BE/FE (§6).

## 5. Il giro, a grandi linee

Un giro solo, un range, un apply (D-C-1 **b** rivista, Tid, 2026-12-01). I blocchi, nell'ordine dei changeSet:
A1 e A2 (§5.1), B (§5.2); in coda le pagine `storico/manual/` (§5.3) e la richiesta unica al BE/FE (§6).

### 5.1 Blocchi A1 e A2 — niente versione se la riga non cambia

⚠️ Completato dall'analisi critica del 2026-12-01 (§7): le copie da ritirare sono almeno dieci (§7.1), il confronto
regge solo senza `BEFORE UPDATE` dopo lo storico (§7.2), la posizione del salto è in §7.4, i pgTAP rossi noti in §7.3.
~~Se il giro si divide in A1 e A2 lo decide D-C-1.~~ A1 e A2 sono due blocchi dello stesso giro (D-C-1 **b** rivista,
Tid, 2026-12-01).

* **A1**: il BB delle colonne tecniche in `script`, con le copie ritirate (~~le due~~: quelle di §7.1). Lo storico
  non cambia.
* **A2**: i sei trigger ordinati dopo lo storico riportati alla loro fase, e il pgTAP di catalogo che lo presidia
  (§7.2); poi il salto, qui sotto.
* Il trigger confronta `to_jsonb(OLD)` e `to_jsonb(NEW)` senza le colonne tecniche. Se sono uguali, non scrive.
* pgTAP rossi prima del changeSet, costruiti: un salvataggio senza cambi, un cambio delle sole colonne tecniche, un
  cambio vero. E i pgTAP che oggi contano le versioni dopo un `UPDATE`, da censire.

### 5.2 Blocco B — le tabelle del pannello

Nello stesso giro, dopo A2: i changeSet di B vengono dopo quelli di A2.

* L'elenco riletto sulla struttura al via.
* Le colonne di audit alle tabelle che non le hanno, poi le righe del registro (classe C) e di
  `dbops.storico_scope_policy` (`NESSUNO` per i cataloghi globali). Shadow e trigger li creano le automazioni.

### 5.3 Le pagine `storico/manual/` nel formato vecchio

Debito lasciato a questo schema da `brief-db-revisione-anagrafiche` (§18). Fatto del 2026-12-01, letto pagina per
pagina:
* `stradario` e `comuni` dicono che il trigger «logga l'eccezione senza bloccare l'operazione»: la solleva;
* `indirizzi` dice che l'operazione 1 è l'inserimento: è la versione salvata al primo `UPDATE`;
* `indirizzi_dettaglio` chiude le versioni a `CURRENT_DATE` (è un timestamp), non nomina `ruolo_sessione` e dice che
  il trigger «crea sempre» una versione, cosa che il giro A cambia.

Si riscrivono nello stesso giro, in coda, sulla regola di A2, che cambia quando nasce una versione. Le altre pagine
dello schema si rileggono nello stesso momento.

## 6. Garanzie ritirate e richiesta al BE/FE

| Garanzia che si ritira | Lettori lato DB | Esito |
| --- | --- | --- |
| «ogni `UPDATE` lascia una versione» | `script.fn_audit_summary` e `dbops.audit_sources` (il diff dell'audit) | ne beneficiano: spariscono le versioni «0 modifiche». Si adegua l'esclusione a 5 colonne (§7.1) |
| | `script.fn_get_snapshot_as_of`, `script.fn_get_record_id_as_of` | non ne dipendono: gli intervalli restano continui (§7, «Cosa regge») |
| | `dbops.vw_storico_scope_da_dichiarare`, `dbops.fn_storico_risolvi_scope` | non ne dipendono: leggono lo scope, non il numero delle versioni |
| | `maintenance.proc_bump_indirizzi_dettaglio` (aggiornamento neutro che fa ricalcolare la normalizzazione) | coerente: la normalizzazione gira prima dello storico, un cambio vero fa versione |
| | il `COMMENT` di `script.trgfn_storico_generic` («a ogni modifica e cancellazione, sempre») | si riscrive nel giro |
| | pgTAP: `test-storico-indirizzi-continuo-v1` (rosso certo); `test-storico-scope-congelato-v1`, `test-documenti-vocabolari-forma-v1` (da verificare) | si adeguano nel giro (§7.3) |
| | l'SQL dinamico, che la ricerca sui corpi non vede | da rileggere al giro |
| «la versione fotografa la riga com'è dopo l'`UPDATE`» (implicita: nessun trigger `BEFORE UPDATE` dopo lo storico) | `anagrafiche.bank_branches` (`trg_bank_guard_ruolo_bank_branches_ins_upd` assegna `NEW` dopo lo storico); cinque guard su `fatture`, `ordini`, `commesse`, `resi_righe_rinunce`, `ricevute` ordinati dopo lo storico, senza assegnazioni a `NEW` | non è una garanzia che si ritira: con R-6 diventa necessaria. Nomi alla loro fase e presidio di catalogo (§7.2) |

~~Richiesta al team BE/FE, da mandare all'analisi~~. **Richiesta unica al team BE/FE, a DB chiuso** (D-C-1 **b**
rivista, 2026-12-01): si scrive qui alla fine del giro e il BE la censisce all'arrivo (`/arrivi-db`). Ciò che rimanda
al DB torna tutto insieme. Copre i tre blocchi:
* **A2**: **«censisci chi conta su una versione dello storico a ogni salvataggio»** (audit, «ultima modifica» letta
  dallo storico, test). Non è un elenco chiuso. Ci va il punto concreto di §7.5, dichiarato per D-C-2 **a** (Tid,
  2026-12-01): «ultima modifica» letta dalla riga (`data_update`, `user_update`: l'ultimo salvataggio) e letta dallo
  storico (l'ultimo cambio) **possono rispondere in modo diverso**; chi le legge come la stessa cosa va censito;
* **B**: le 8 tabelle che prendono le colonne di audit (elenco di §3, riletto al giro): chi le legge con tutte le
  colonne; e se l'audit applicativo deve mostrare le 55 tabelle che entrano nello storico;
* **A1**: nessuna richiesta. Il solo effetto visibile è che `fn_audit_summary` conta anche il cambio del solo
  `user_insert`.

## 7. Analisi critica — 2026-12-01

Sessione DB, sola lettura: corpo vivo di `script.trgfn_storico_generic` (doc auto-generata del 2026-11-30, nessun
changeSet sull'oggetto dopo), tabelle dei trigger della doc auto-generata, corpi delle funzioni, pgTAP del repo.
Corregge §3 (le due sedi, l'ordine dei trigger), §4 (il motivo di D-C-0), §5.1 e §6. Le decisioni di §2 reggono.

**Cosa regge.** R-6 sul modello: il trigger chiude la versione aperta e scrive la nuova con `CURRENT_TIMESTAMP`
(Sezioni 3 e 4.2), non con `data_update`. Saltare un `UPDATE` che non cambia niente lascia aperta la versione giusta,
col suo `valid_from`: lo storico resta continuo. `maintenance.proc_bump_indirizzi_dettaglio` è **coerente**: il
trigger di normalizzazione gira prima di `z90_storico`, quindi un bump che cambia l'indirizzo fa versione, uno che non
cambia niente no.

### 7.1 Le colonne tecniche: non due sedi, almeno dieci, con tre insiemi diversi

⚠️ Corregge il primo punto di §3. Le funzioni che scrivono la costante nel corpo:

| Insieme | Funzioni |
| --- | --- |
| 3: `data_update`, `user_update`, `tx_id` | `script.trgfn_righe_guard_esclusione_immutabile`, `script.fn_doc_lock_regola`, `pagamenti.trgfn_sistemazioni_guard_transizione`; mescolate a colonne di dominio in `vendite.trgfn_listini_versioni_guard_per_stato`, `vendite.trgfn_listini_righe_guard_stato`, `vendite.trgfn_listini_righe_comp_guard_immutabilita_v5`, `vendite.fn_doc_porta_ritiro_ammette`, `script.trgfn_righe_guard_pending` |
| 5: le 3, più `data_insert`, `user_insert` | `anagrafiche.trgfn_istanze_dati_precontrattuali_protect_update`, `pratiche.trgfn_template_flussi_guard_immutabile`, `script.fn_audit_summary` |
| 7: le 5, più `id`, `uid` («di sistema») | `config.fn_pannello_colonne_scrivibili` |

I significati, per la regola del 2, sono **due**:
* **(a) le colonne che il DB riscrive a ogni `UPDATE`**: le 3. È ciò che serve allo storico e ai guard «cambia
  qualcosa oltre…»;
* **(b) le colonne che il DB scrive e l'utente mai**: le 7. È la domanda del pannello, una sola occorrenza: resta dov'è.

Le copie a 5 sono una **divergenza già in atto**, non un terzo significato. `script.trgfn_audit_data_user_generic`
sull'`UPDATE` non protegge `data_insert` né `user_insert`: escluderle dal confronto lascia riscrivere l'autore di una
riga congelata senza che il guard se ne accorga, e nello storico nasconderebbe proprio quella riscrittura. Proposta:
le tre copie passano all'insieme (a). Per `fn_audit_summary` è anche una coerenza fra chi scrive e chi legge: con
l'esclusione a 5 una versione nata dal cambio del solo `user_insert` si legge «0 modifiche».

Ricaduta: il ritiro delle copie tocca `pratiche`, `pagamenti`, i listini e le porte di `vendite`, `anagrafiche`,
`script`. Il giro A non è più «piccolo» e l'estrazione tocca più domini (AGENTS: si concorda con Tid). Da qui D-C-1.

### 7.2 L'ordine dei trigger conta: nessun `BEFORE UPDATE` dopo lo storico

⚠️ Corregge il secondo punto di §3, che resta vero solo per i tre trigger di audit. Il confronto `OLD`/`NEW` regge se
**nessun trigger `BEFORE UPDATE` modifica `NEW` dopo `z90_storico`**: è una garanzia su cui R-6 si appoggia, e oggi
nessuno la presidia.

Sei madri hanno un trigger che gira **dopo** lo storico, perché il nome comincia con lo schema o con un prefisso che
rompe le fasi (`trg_vendite_fatture_a10…` viene dopo `trg_fatture_z90…`): `vendite.fatture`, `vendite.ordini`,
`vendite.commesse`, `vendite.resi_righe_rinunce`, `shop.ricevute`, `anagrafiche.bank_branches`. Cinque sono guard che
non assegnano `NEW`. Il sesto è il controesempio: su `anagrafiche.bank_branches`,
`trg_bank_guard_ruolo_bank_branches_ins_upd` riassegna `NEW.soggetto_ruolo_id` dopo lo storico. Oggi la versione può
già fotografare un valore diverso dalla riga (difetto esistente); con R-6, un `UPDATE` il cui unico cambio lo fa quel
trigger cambia la riga **senza versione**.

Nel giro: i sei nomi riportati alla loro fase (il nome si cambia per DDL in un changeSet nuovo), e un pgTAP di
catalogo che fallisce se una madre del registro ha un trigger `BEFORE UPDATE` ordinato dopo quello dello storico.

### 7.3 I pgTAP rossi già noti

* `anagrafiche/test-storico-indirizzi-continuo-v1`: è costruito su sei `UPDATE` neutri, per scelta dichiarata
  nell'header («così il test non dipende dai guard di forma dell'indirizzo»). Diventa rosso, e si riscrive con cambi
  veri che passino i guard dell'indirizzo: la difficoltà che aveva evitato.
* Da verificare: `storico/test-storico-scope-congelato-v1` (due `UPDATE` neutri sulle tabelle `zz_pgtap_*`, poi
  legge lo storico) e `documenti/test-documenti-vocabolari-forma-v1` (legge lo storico, ha un `UPDATE` neutro).
* Gli altri `UPDATE` neutri dei pgTAP (circa 90, in una settantina di file) provano guard, porte e RLS e non leggono
  lo storico: l'esito non cambia. Lo si riverifica al giro, sul corpo dei test.

### 7.4 Dove va il salto nel corpo del trigger

Dopo la Sezione 00 (la madre è del proprietario) e la Sezione 0 (la madre è nel registro), prima della 2b (lo scope)
e della 3 (la chiusura). Prima della 00, un `UPDATE` neutro su una madre d'altri passerebbe in silenzio; dopo la 2b,
lo scope si risolverebbe per niente.

Il brief fratello aggiunge un secondo «non scrivere» (R-5) nello stesso punto. Il giro che parte primo scrive **una
sola sezione di decisione** («si scrive una versione?»), così il secondo aggiunge un motivo e non riscrive la sezione.

### 7.5 La riga viva e lo storico rispondono in due modi a «chi ha modificato per ultimo»

Dopo R-6 il trigger di audit continua a riscrivere `data_update` e `user_update` anche su un salvataggio neutro. La
riga dice «X ha salvato a T»; la versione aperta dice «l'ultimo cambio è di Y, a T0». E un salvataggio neutro non
riallinea più una versione disallineata (righe scritte dal proprietario col trigger sospeso; il caso di §7.2). È una
conseguenza di modello: va dichiarata o cambiata, non lasciata implicita. Da qui D-C-2.

### 7.6 I lettori lato DB già noti (§6)

Riempiono la tabella di §6, che resta aperta a ciò che il giro trova nell'SQL dinamico. Il `COMMENT` del trigger
(«scrive una versione a ogni modifica e cancellazione, sempre») si riscrive nel giro.

### 7.7 Dettaglio

Il confronto in `jsonb` tratta come uguali `1.0` e `1.00`: in una colonna `numeric` senza scala, un cambio della sola
scala non fa versione. Le copie esistenti fanno lo stesso; si dichiara nel `COMMENT` del BB.

## Registro

| Data | Chi | Che cosa |
| --- | --- | --- |
| 2026-12-01 | DB | Brief aperto, non iniziato, alla chiusura di `brief-db-storico-scrivibile-dall-app` (giri 4 e 5; R-6 e R-7 decise da Tid, D-S-11 b revocata). R-7 è già vera: le versioni hanno il `tx_id` |
| 2026-12-01 | DB | Analisi critica (§7): le copie delle colonne tecniche sono almeno dieci, in tre insiemi; un `BEFORE UPDATE` dopo lo storico su `bank_branches` rompe il confronto; pgTAP rossi noti; lettori DB in §6. Nuove D-C-1 e D-C-2, il motivo di D-C-0 riscritto |
| 2026-12-01 | Tid | D-C-1 **b** (giro A in A1 e A2) e D-C-2 **a** (la differenza fra riga e storico si dichiara), come proposte. Testata e §0 rifatti sui due giri |
| 2026-12-01 | Tid | D-C-1 **b** rivista: un giro DB solo, in tre blocchi (A1, A2, B), con un apply; la richiesta al BE/FE una sola, a DB chiuso. Testata, §0, §4, §5, §6 rifatti |
