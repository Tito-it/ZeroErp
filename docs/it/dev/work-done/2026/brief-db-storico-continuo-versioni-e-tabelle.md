# Brief DB — Lo storico continuo: che cosa fa una versione, e quali tabelle entrano

## ⏭️ Chi riparte — aggiornato al 2026-12-01

**✅ Chiuso il 2026-12-01.** Riparte: nessuno. La richiesta del §6 è chiusa dal BE/FE (2026-12-01, §6.1): non
rimanda niente al DB. Il debito che resta, F-2, è nel brief
[brief-db-guard-confronto-riga-colonne-generate](../../work-in-progress/brief-db-guard-confronto-riga-colonne-generate.md). Il giro C è **applicato da Tid il 2026-12-01** (`20261130-01 … -03`): pgTAP verdi, doc auto-generata
rigenerata, e **verificato** (`/verifica`, 2026-12-01: due casi nel pgTAP nuovo, due documenti indietro; nessun
changeSet). Il giro A1-A2-B è **applicato** (2026-12-01; §8, range `20261129-49 … -88`, usati `-49 … -68`) e
**verificato**. Tutto è committato: `6d9df6802` (giro A1-A2-B) e `11de105b3` (giro C e le correzioni delle due
verifiche), nella PR #324 (mergiata il 2026-12-01). D-C-0 decisa: **questo brief prima** del fratello. Le decisioni di §2 reggono; l'analisi critica del 2026-12-01 (§7) corregge
i fatti di §3 e il motivo di D-C-0, e le sue due decisioni sono prese (Tid, 2026-12-01): **un giro DB solo, in tre
blocchi** (A1, A2, B) con un apply (D-C-1 **b**, rivista lo stesso giorno), la differenza fra riga e storico si
dichiara (D-C-2 **a**). Il team BE/FE riceve una richiesta sola, a DB chiuso. Nasce alla
chiusura di [brief-db-storico-scrivibile-dall-app](brief-db-storico-scrivibile-dall-app.md) (giri 4
e 5, R-6 e R-7 di §5.8), per decisione di Tid del 2026-12-01.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | ✅ D-C-0: questo prima; il via e il range `20261129-49 … -88` (2026-12-01) | §4 | — |
| 2 | team DB | ✅ scritto e provato il 2026-12-01 (§8). Il giro, in tre blocchi nell'ordine dei changeSet: **A1** il BB delle colonne tecniche e il ritiro delle copie (§7.1); **A2** il salto nello storico, i trigger dopo lo storico e il loro presidio, i pgTAP rossi (§7.2-7.4); **B** le 55 tabelle del pannello. Prova per blocco, guide, nota, pagine `storico/manual/`; censimento dei lettori lato DB | §5, §7 | 1, range |
| 3 | Tid | ✅ Apply, pgTAP verdi, doc rigenerata (2026-12-01) | §8.2 | 2 |
| 4 | team DB | ✅ Commit (`6d9df6802`), `/verifica-db`, commit delle correzioni (`11de105b3`), PR #324 (2026-12-01) | §8 | 3 |
| 5 | team BE/FE | ✅ La richiesta unica (§6), censita all'arrivo (`/arrivi-db`, 2026-12-01): un lettore solo da adeguare (il commento dell'emittente attivo, fatto); le 55 tabelle non entrano nel log di audit, per ora (Tid). Nulla al DB | §6.1 | 3 |
| 6 | Tid | ✅ Giro C: il range da `20261130-01`, D-C-5 **a**, il segnale (2026-12-01) | §9 | 4 |
| 7 | team DB | Giro C, lo storico `AFTER`: ✅ scritto e provato (2026-12-01, §9.5) | §9 | 6 |
| 8 | Tid | ✅ Apply del giro C, pgTAP verdi, doc rigenerata (2026-12-01) | §9.5 | 7 |
| 8-bis | team DB | ✅ Verifica del giro C (2026-12-01, §9.5: nessun changeSet); commit `11de105b3`, PR #324 (2026-12-01) | §9.5 | 8 |
| 8-ter | team DB | ✅ Il lettore trovato dal BE, `config.fn_imposta_emittente_attivo` (strada **a**, Tid): `20261201-15` scritto e provato, applicato da Tid, doc rigenerata, commit (2026-12-01) | §6 | — |
| 9 | team DB | ✅ Archiviazione (2026-12-01; il BE/FE non rimanda niente, §6.1) | — | 5, 8 |

**Decisioni aperte di Tid:** nessuna. ✅ F-1 **b** (§9), D-C-0, D-C-1 **b** (rivista), D-C-2 **a**, D-C-3, D-C-4,
D-C-5 **a**, F-2 **a** (Tid, 2026-12-01). F-2 è un giro a sé, nel brief nuovo
[brief-db-guard-confronto-riga-colonne-generate](../../work-in-progress/brief-db-guard-confronto-riga-colonne-generate.md): non tiene
aperto questo.
**Da committare:** niente. Il giro A1-A2-B in `6d9df6802`, il giro C in `11de105b3` (PR #324, mergiata); `20261201-15`
col brief e la pagina rigenerata nel commit del 2026-12-01 che chiude il lettore dell'emittente attivo. Dal BE
(`dev/backend-tid`), nel commit del 2026-12-01 che chiude il §6: il commento di `emittente_attivo_repository.py` e
l'esito del §6.1.

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-01. **A chi:** Tid e team DB.
>
> **Brief vicini verificati** (2026-12-01, ricerca su `storico`, `trgfn_storico_generic`, `storicizz` in
> `work-in-progress/`):
> * [brief-db-storico-documenti-dall-emissione](../../work-in-progress/brief-db-storico-documenti-dall-emissione.md): il fratello, nato
>   insieme. Riscrive lo stesso trigger per la classe E. Chi parte secondo riparte dal corpo vivo del primo.
> * `brief-db-revisione-anagrafiche` (§18): ha lasciato a questo schema le pagine `storico/manual/` nel formato
>   vecchio (§5.3).
> * Piani che disegnano tabelle nuove con la colonna `storicizza` (`crm-ticketing-pratiche`,
>   `piano-autenticazione-provider-esterni-oauth`; `sviluppo-preventivi-acquisti`, archiviato il 2026-12-02, non ha
>   portato il suo DDL nell'analisi degli acquisti): la colonna non esiste più (D-S-2, giro
>   2 del brief d'origine). Una tabella nuova entra nel registro `config.storico_set_storicizza`. Si corregge quando
>   quei piani partono; qui è un fatto, non lavoro.
> * `fatturazione-modello-utilities-gas-ee-idrico` §11.10: «non disabilitare la storicizzazione di
>   `commesse_attivita`». Coerente con la revoca di D-S-11 b: quelle righe lasciano una versione a ogni scrittura del
>   processo. Nomina la colonna `storicizza`, che non c'è più.
> * `brief-incassi-riconciliazione-rate-promemoria`: `fatture_fondi_fattura_source` senza storico. Per D-S-13 le
>   tabelle fuori dal pannello si guardano dominio per dominio, quando un cantiere le tocca: non entra qui.
> * `integrazione-ai-sviluppo-v2`: un campo `ai_initiated` nelle tabelle `storico.*`. Stesse tabelle, altro tema.
>
> **Guide verificate** (`scripts/guide_coinvolte.py` sui file del giro, 2026-12-01). Esiti del giro:
>
> | Guida o nota | Esito |
> | --- | --- |
> | `storicizzazione-tabelle`, nota `dbzero/storico/_tabelle-storico` | **indietro**, aggiornate nel giro: niente versione se la riga non cambia, colonne generate, riga contro storico (D-C-2), il pannello in classe C, la regola dei nomi |
> | `audit-e-tracciabilita`, `automazione-db`, `gestione-degli-indirizzi`, `catasto-delle-istanze` | **indietro** sulla frase «a ogni modifica»: aggiornate nel giro |
> | `linee-guida-trigger` | **contraddetta** sul prefisso di schema: cambio di convenzione deciso da Tid (D-C-4), aggiornata |
> | `architettura-permessi-e-autorizzazioni` (§13.2, l'audit degli override legge lo storico) | **coerente**: legge le versioni, che ora sono solo i cambi; l'«ultima modifica» va nella richiesta al BE |
> | `riclassificazione-vie` | **coerente**: il ricalcolo dei civici lascia versioni solo dove cambiano, come dice la guida degli indirizzi |
> | le altre trovate per tabella (gestione commesse, fatturazione, listini, pratiche, soggetti e ruoli, conti bancari, contratti, multi-face, …) | **coerenti** per assenza: nessuna frase su quando nasce una versione, né sui nomi dei sei trigger |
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
- [x] D-C-0: questo brief prima del fratello; il via e il range `20261129-49 … -88` (Tid, 2026-12-01)
- [x] D-C-1 **b**: A1 e A2 separati; le copie a 5 colonne passano alle 3, il pannello resta dov'è (Tid, 2026-12-01). Rivista lo stesso giorno: **un giro solo, tre blocchi (A1, A2, B), un apply**
- [x] D-C-2 **a**: la riga dice l'ultimo salvataggio, lo storico l'ultimo cambio; si dichiara (Tid, 2026-12-01)
- [x] D-C-3: il BB dà due insiemi, le 3 tecniche e le 5 di audit; si ritirano tutte le copie, anche le 4 liste «di sistema» (Tid, 2026-12-01, §4)
- [x] D-C-4: niente prefisso di schema nei trigger di una tabella storicizzata; i sei si rinominano, presidio sull'ordine, linee-guida-trigger aggiornata (Tid, 2026-12-01, §4)

**Il giro — un range, un apply; i blocchi nell'ordine dei changeSet, ognuno coi suoi pgTAP e la sua prova**

*Blocco A1 — il BB delle colonne tecniche*
- [x] Le copie rilette sul corpo vivo: 15, in due significati (D-C-3); i corpi dagli ultimi YAML, verificati uguali al vivo, attributi compresi (2026-12-01)
- [x] pgTAP rossi: `script/test-colonne-tecniche-e-audit-v1` (nuovo, 6), `storico/test-audit-summary-colonne-tecniche-v1` (nuovo, 3); il cambio del solo `user_insert` in `test-dati-precontrattuali-nominati-v1` (7b) e `test-workflow-definizioni-fase2b` (6b). Rossi senza, verdi con (2026-12-01)
- [x] Il BB in `script` (`-49`) e le 15 copie ritirate (`-50 … -64`); i `%TYPE` riletti; `NULL::uuid` al posto del `tx_id` di riga nelle sette chiamate d'errore dei corpi ricreati (cancello `log-tx-id-della-riga`); `PARALLEL SAFE` tolto da `fn_get_entita_ruolo_detail`, che il vivo ha UNSAFE (2026-12-01)
- [x] Prova sullo scratch dei soli changeSet di A1: estratto pulito; 25 pgTAP esistenti sulle funzioni toccate, stessi esiti senza e con (i rossi di `test-seed-primo-impianto-postura-v1` 3, `test-annullo-documento-con-legami-v1` 1, `test-ddt-righe-evase-dall-ordine-v1` 2 ci sono già senza l'estratto) (2026-12-01)

*Blocco A2 — niente versione se la riga non cambia*
- [x] Censimento dei lettori lato DB: §6; i pgTAP che leggono lo storico (35 file) rilanciati sull'estratto, nessun rosso nuovo (2026-12-01)
- [x] pgTAP rossi: `test-storico-indirizzi-continuo-v1` riscritto con cambi veri (`meta`, `piano`, `sublocality`) e quattro casi nuovi (salvataggio identico su riga nuova e dopo i cambi; il civico ha una colonna generata), 17; senza 10/7, con 17/0 (2026-12-01)
- [x] I sei trigger dopo lo storico alla loro fase (`-65`; `bank_branches` in `a20`, dopo il suo `a12` come prima) e il presidio `storico/test-storico-niente-before-dopo-lo-storico-v1` (3; BEFORE UPDATE e DELETE) (2026-12-01)
- [x] Il salto nel trigger (`-66`), sezione 0.2 «si scrive una versione?»: fuori dal confronto le tecniche (BB) **e le colonne generate** (§8.1); COMMENT riscritto (2026-12-01)
- [x] Guide e note: `storicizzazione-tabelle`, `_tabelle-storico`, `audit-e-tracciabilita`, `automazione-db`, `gestione-degli-indirizzi`, `catasto-delle-istanze`, `linee-guida-trigger` (D-C-4); pagine `manual/` di `trgfn_storico_generic`, `fn_audit_summary`, `trgfn_template_flussi_guard_immutabile` e le cinque coi nomi vecchi dei trigger (2026-12-01)
- [x] Prova sullo scratch di A1 + A2 (2026-12-01)

*Blocco B — le tabelle del pannello*
- [x] L'elenco riletto sullo scratch: 64 nel pannello, 9 già nel registro, **55** fuori; le 8 senza audit sono quelle del §3; nessuna con RLS, con una colonna dell'emittente o con un nome che collide in `storico` (2026-12-01)
- [x] Le colonne di audit alle 8 (`00_schema` `-67` config, `-68` vendite), nella forma di linee-guida-sql §7 (2026-12-01)
- [x] 55 righe nel CSV del registro (classe C) e 55 nel CSV della mappa (`NESSUNO`, id 127 … 181); presidio `storico/test-storico-tabelle-del-pannello-v1` (7) (2026-12-01)
- [x] Prova sullo scratch di A1 + A2 + B, coi due mirror e il giro di `ci_apply` simulati nello scratchpad (§8.2) (2026-12-01)

*Chiusura del giro*
- [x] Le pagine `storico/manual/`: `stradario`, `comuni`, `indirizzi`, `indirizzi_dettaglio` riscritte; `pdp`, `soggetti`, `parameters`, `parameter_overrides` corrette (l'`INSERT` non lascia versioni); le altre rilette, nessuna frase superata (2026-12-01)
- [x] La richiesta unica al BE/FE (§6) scritta nel brief; si manda all'apply (2026-12-01)
- [x] `/verifica-db` (2026-12-01): correzioni nei pgTAP e nella doc, nessun changeSet
- [x] Apply unico, pgTAP col runner verdi, doc rigenerata (Tid, 2026-12-01)
- [x] Commit del giro, `6d9df6802` (2026-12-01)
- [x] Commit delle correzioni della verifica (`11de105b3`, 2026-12-01)
- [x] Push e PR (#324, mergiata il 2026-12-01)

**Giro C — lo storico `AFTER`** (§9; F-1 **b**, Tid, 2026-12-01)
- [x] La decisione: F-1 **b**, con le prove che la reggono (cancellazione, cascata, memoria; §8.1) (2026-12-01)
- [x] Censimento dei trigger `AFTER` che riscrivono la propria tabella storicizzata: nessuno (§9.2, 2026-12-01)
- [x] Il range da `20261130-01`; D-C-5 **a** (Tid, 2026-12-01)
- [x] Il segnale di Tid per partire con lo sviluppo (2026-12-01)
- [x] Censimento della forma `BEFORE`: funzioni e viste che la leggono o la montano, pgTAP che la asseriscono, documenti (§9.5) (2026-12-01)
- [x] pgTAP rossi: `storico/test-storico-dopo-la-scrittura-v1` (nuovo, 13), rosso senza su 2, 4, 5, 6, 10, 11; 3 provato col mutante (2026-12-01)
- [x] ChangeSet: il trigger (`-01`), l'automazione che monta e rimonta (`-02`), il COMMENT del guard di cancellazione (`-03`) (2026-12-01)
- [x] La regola nuova e i documenti; D-C-5 **a**: il presidio sull'ordine dei `BEFORE` ritirato, e il 12 di `test-tx-id-ultima-scrittura-v1` (2026-12-01)
- [x] Prova sullo scratch col giro di `ci_apply` simulato; regressione di 43 pgTAP, nessun rosso nuovo (2026-12-01)
- [x] Apply (Tid); pgTAP col runner verdi, doc rigenerata (2026-12-01)
- [x] `/verifica-db` in una sessione nuova: coperta dalla `/verifica` del 2026-12-01 sul giro C (§9.5; nessun changeSet), per decisione di Tid (2026-12-01)
- [x] Commit (`11de105b3`, 2026-12-01)
- [x] Push e PR (#324, mergiata il 2026-12-01)

**Dopo i giri**
- [x] Il lettore trovato dal BE: `config.fn_imposta_emittente_attivo`, strada **a** (Tid, 2026-12-01); `20261201-15` scritto e provato in ROLLBACK, corpo identico al vivo (2026-12-01)
- [x] Apply di `20261201-15` (Tid), doc rigenerata; commit (2026-12-01)
- [x] Il ritorno del BE/FE (`/arrivi-db`): niente al DB; esito in §6.1 (2026-12-01)
- [x] F-2 **a** (Tid, 2026-12-01): il giro va nel brief nuovo `brief-db-guard-confronto-riga-colonne-generate`
- [x] Archiviazione in `work-done/2026/` (2026-12-01)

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

Tutte prese il 2026-12-01: D-C-0 (questo prima, col via), D-C-1 **b** (rivista), D-C-2 **a**, D-C-3, D-C-4 (le ultime due nate al via, dal censimento sui corpi).

* **D-C-3 — Le liste «di sistema» sono una seconda famiglia di copie** (2026-12-01, al via). ⚠️ Corregge §7.1, che
  dava la lista del pannello come occorrenza unica. Il censimento sui corpi ne trova quattro con lo stesso nucleo, le 5
  colonne di audit, ognuna con le sue colonne in più: `config.fn_pannello_colonne_scrivibili` (`id`, `uid`),
  `dbops.fn_pgtap_scrivi_override` (`id`, `auth_user_id`, `meta`, `validita`, `riservato`),
  `dbops.fn_seed_primo_impianto_argomenti` (`id`, `meta`), `script.fn_get_entita_ruolo_detail` (`id`,
  `soggetto_ruolo_id`). ✅ **Deciso da Tid: il BB dà due insiemi**, le 3 colonne tecniche (riscritte a ogni `UPDATE`)
  e le 5 di audit (le 3 più `data_insert`, `user_insert`), con la seconda costruita dalla prima. Si ritirano tutte le
  copie; le colonne in più restano locali, accodate al BB. Strada scartata: ritirare solo le 3 e lasciare le 4 liste
  come debito.
* **D-C-4 — Il prefisso di schema rompe la fase** (2026-12-01, al via). Ogni tabella storicizzata ha un'omonima in
  `storico.*`, quindi la convenzione di [linee-guida-trigger](../../../linee-guida-trigger.md) («lo schema solo se esiste
  una tabella con lo stesso nome in un altro schema») ammette sempre il prefisso. Ma `trg_vendite_fatture_a10_…` viene
  dopo `trg_fatture_z90_storico…` in ordine alfabetico: è così che i sei trigger di §7.2 girano dopo lo storico.
  ✅ **Deciso da Tid: niente prefisso** sui trigger di una tabella storicizzata. I sei si rinominano (il nome di un
  trigger è già unico per tabella), il pgTAP vieta ogni `BEFORE UPDATE` dopo lo storico sulle tabelle del registro, e
  la convenzione cambia nella linea guida. Strada scartata: un elenco di eccezioni dichiarate (i guard che sollevano e
  non scrivono `NEW`), con la sola rinomina di `bank_branches`.

* **D-C-0 — Il via, e l'ordine.** Questo brief e
  [brief-db-storico-documenti-dall-emissione](../../work-in-progress/brief-db-storico-documenti-dall-emissione.md) riscrivono la stessa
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
| | l'SQL dinamico, che la ricerca sui corpi non vede: riletto alla chiusura (dbdev, 2026-12-01), le funzioni PL/pgSQL con `EXECUTE` che nominano lo storico. Oltre a quelle già in tabella: `dbops.fn_storico_backfill_scope` (`_tutte`), `fn_storico_arma_scope`, `fn_ensure_storico_table`, `fn_run_automations_date_validita` | non ne dipendono: il backfill scrive sulle tabelle `storico.*`, non sulle madri; le altre toccano la struttura, o escludono lo schema `storico` |
| | `config.fn_imposta_emittente_attivo`: il commento nel corpo e il `COMMENT` («l'`UPDATE` tocca la riga anche a valore invariato, così la storia registra ogni conferma»), e il commento gemello del BE (`EmittenteAttivoRepository.set_preferenza`). Trovato dal BE il 2026-12-01: il censimento sui corpi non lo vedeva, perché il corpo non legge lo storico | la frase era un effetto collaterale, non un requisito (Tid, 2026-12-01, strada **a**): lo storico della tabella dice in quale emittente l'utente lavora, e la versione aperta lo dice anche senza le conferme; le singole richieste, conferme e tentativi respinti compresi, le registra già `dbops.request_log.emittente_attivo_id` (`20260804-12`). Il DB riscrive i due commenti (`20261201-15`, corpo invariato); il BE il suo |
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
* **A2, `config.fn_imposta_emittente_attivo`** (Tid, 2026-12-01, strada **a**): il commento di
  `EmittenteAttivoRepository.set_preferenza` («la storicizzazione registra così ogni conferma esplicita») si riscrive
  come il `COMMENT` di `20261201-15`: la conferma a valore invariato aggiorna solo l'audit della riga; le conferme
  stanno in `dbops.request_log`. Lo corregge il BE;
* **A1**: nessuna richiesta. Il solo effetto visibile è che `fn_audit_summary` conta anche il cambio del solo
  `user_insert`.
* **C** (§9, quando sarà applicato): nelle versioni nate da una modifica le colonne generate sono piene (prima
  erano vuote). Chi le leggeva dallo storico e le ricalcolava, o le trattava come assenti, lo censisce.

### 6.1 L'esito del BE/FE — 2026-12-01

Censimento in `backend/` e `frontend/` all'arrivo (`/arrivi-db`, sessione BE, `dev/backend-tid`). Nessun percorso
rotto: nessun codice d'errore nuovo, nessuna firma cambiata, i nomi dei trigger rinominati non compaiono nel codice.

| Richiesta | Lettori | Esito |
| --- | --- | --- |
| A2: una versione a ogni salvataggio | il log di audit (`AmmSoftwareRepository`, `AuditLogView.vue`) e l'audit dei permessi (`permissions_audit_repository`) | ne beneficiano: spariscono le righe «0 modifiche». I test Django sono su mock |
| | `EmittenteAttivoRepository.set_preferenza` | **adeguato**: il commento riscritto come il `COMMENT` di `20261201-15` (strada **a**, Tid) |
| A2: «ultima modifica» da riga e storico | nessuno legge l'ultima modifica dallo storico: il FE mostra `data_update` dalla riga | non ne dipende |
| B: le 8 tabelle con l'audit nuovo | i repository di listini, offerte, contratti, ordini, commesse, pipeline; i `LookupSelect` | non ne dipendono: colonne qualificate nelle JOIN, nessun `alias.*`; il lookup legge codice e descrizione |
| B: le 55 tabelle nel log di audit | `dbops.audit_sources` (le 8 sorgenti di permessi, accessi, emittenti) | **no, per ora** (Tid, 2026-12-01): il log resta un registro di sicurezza. Lo storico delle 55 si scrive comunque, e si potrà mostrare dopo senza ricostruirlo |
| A1: il cambio del solo `user_insert` | il FE mostra il riassunto già calcolato | nessun effetto |
| C: le colonne generate piene | le 8 sorgenti dell'audit non hanno colonne generate; il BE non legge gli snapshot altrove | non ne dipende |

Guide: `storicizzazione-tabelle` e `audit-e-tracciabilita` sono **coerenti** col codice applicativo, che legge lo
storico solo dal log di audit.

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

## 8. Il giro — scritto e provato il 2026-12-01

Range `20261129-49 … -88` (dato da Tid); usati `-49 … -68`. I segnaposti `-69 … -88` sono tolti il 2026-12-01
(Tid): una correzione di `/verifica-db` prende un numero nuovo.

| Blocco | ChangeSet | Che cosa |
| --- | --- | --- |
| A1 | `20_code/script/20261129-49` | `script.fn_colonne_tecniche`, `script.fn_colonne_audit` (BEGIN ATOMIC sulla prima) |
| A1 | `-50 … -64` | le 15 copie ritirate (§7.1, D-C-3); tre passano da 5 colonne a 3 (dati precontrattuali, template dei flussi, diff dell'audit) |
| A2 | `20_code/script/20261129-65` | i sei trigger `BEFORE` rinominati alla loro fase (D-C-4) |
| A2 | `20_code/script/20261129-66` | `script.trgfn_storico_generic`: niente versione se la riga non cambia; COMMENT riscritto |
| B | `00_schema/config/20261129-67`, `00_schema/vendite/20261129-68` | le colonne di audit alle 8 tabelle |
| B | CSV `80_data/sql/config/storico_set_storicizza.csv`, `80_data/sql/dbops/storico_scope_policy.csv` | 55 righe ciascuno, caricate dai mirror esistenti (`runOnChange`) |

pgTAP nuovi: `script/test-colonne-tecniche-e-audit-v1` (6), `storico/test-audit-summary-colonne-tecniche-v1`
(3, runner owner), `storico/test-storico-niente-before-dopo-lo-storico-v1` (3),
`storico/test-storico-tabelle-del-pannello-v1` (7, runner owner). Riscritti o estesi:
`anagrafiche/test-storico-indirizzi-continuo-v1` (17), `anagrafiche/test-dati-precontrattuali-nominati-v1`
(14, il 7b), `pratiche/test-workflow-definizioni-fase2b` (17, il 6b). Ognuno è rosso senza i changeSet
e verde con.

### 8.1 Trovato provando: le colonne generate

Il salvataggio identico di un civico lasciava una versione. `indirizzo_normalizzato` è una colonna
**generata**: in un trigger `BEFORE`, `NEW` la porta ancora a `NULL` (PostgreSQL la calcola dopo i
`BEFORE`), `OLD` col valore salvato, e il confronto la vedeva cambiare sempre. Sul modello una colonna
generata è funzione delle altre colonne della riga: il `-66` la esclude dal confronto, letta da
`pg_attribute.attgenerated` della madre. Il caso è nel test 9b degli indirizzi.

Due fatti che ne discendono, e che il giro **non** chiude:
* ✅ **F-1 deciso da Tid il 2026-12-01: strada (b), lo storico `AFTER`, giro C (§9).** **F-1 — lo snapshot porta le colonne generate vuote**, su ogni tabella storicizzata che ne ha. Per la
  stessa ragione: la versione è `to_jsonb(NEW)` in un `BEFORE`. È un difetto che c'era già, non
  introdotto da R-6; la guida e la nota lo dichiarano come limite. La cura (calcolarle nello snapshot, o
  uno storico `AFTER`) è un cambio del trigger da decidere: **decide Tid** se aprirlo, e dove.
  * Le strade per F-1 (2026-12-01): (a) il trigger ricalcola le colonne generate dalla formula del catalogo
    (`pg_attrdef`); (b) lo storico diventa `AFTER`, e vede la riga completa; (c) si lascia, come limite
    dichiarato. Il dubbio su (b) era «con `AFTER` la `DELETE` non storicizzava niente»: la storia non ne dà
    il motivo (il passaggio a `BEFORE` è nelle note del 25 aprile 2025, quando lo storico era guidato dal
    flag `storicizza`; l'ipotesi, condivisa da Tid, è che il difetto fosse il flag letto su `NEW`, vuoto in
    una `DELETE`).
  * **Prova sullo scratch, 2026-12-01** (in transazione annullata, da proprietario, file nello scratchpad):
    la stessa sequenza col trigger com'è e rimontato `AFTER` su `config.lingue`,
    `anagrafiche.soggetti_titoli_iva`, `anagrafiche.soggetti_titoli_iva_ambiti`,
    `anagrafiche.indirizzi_dettaglio`. Esito identico su tutto tranne la colonna generata:

    | Caso | `BEFORE` | `AFTER` |
    | --- | --- | --- |
    | cancellazione diretta (lingue): versioni, snapshot | `1,2,3`, completo | `1,2,3`, completo |
    | titolo IVA cancellato: versioni, scope | `1,3`, l'emittente | `1,3`, l'emittente |
    | ambito cancellato **a cascata** (scope dal padre): versioni, scope | `1,3`, l'emittente | `1,3`, l'emittente |
    | civico, versione di modifica: `indirizzo_normalizzato` | **vuoto** | **pieno** |

    Con `AFTER` la `DELETE` storicizza come oggi, anche a cascata, e F-1 sparisce. Non provati: la prova
    come applicazione (RLS), un `AFTER` che riscrive la stessa riga.
  * **Prova della memoria su un `UPDATE` massivo, scratch, 2026-12-01** (in transazione annullata, file
    nello scratchpad). PostgreSQL tiene in memoria un evento per riga e per trigger `AFTER` fino alla fine
    dell'istruzione (la riga no: la rilegge al momento di scattare). Misura letta da
    `pg_backend_memory_contexts` (`AfterTriggerEvents`) nel momento in cui la coda è piena:

    | Prova | `BEFORE` | `AFTER` |
    | --- | --- | --- |
    | coda nuda, 1.000.000 di righe, trigger vuoto | nessuna coda, 1,1 s | **16 MB** di coda (circa 17 byte a riga), 3,5 s; processo al picco 27 MB |
    | storico vero, 100.000 righe su una madre di prova (200.000 versioni scritte) | 24,4 s | 24,5 s; coda 4 MB (storico più la sonda della misura), processo al picco 21 MB |

    Il costo per riga è una costante della forma (circa 17 byte a evento), non dei dati: un `UPDATE` da
    dieci milioni di righe su una tabella storicizzata terrebbe circa 170 MB di coda, mentre lo storico
    stesso, che scrive una versione a riga, ci metterebbe decine di minuti con `BEFORE` come con `AFTER`.
    Il tempo è quello dello storico, non della coda. Un aggiornamento di quella taglia passa da una
    procedura batch, che si aspetta (Tid, 2026-12-01). Resta il caso estremo (un'istruzione sola su
    decine di milioni di righe), dove la cura è la stessa di oggi: spezzare il lavoro, o il trigger
    sospeso dal proprietario.
* **F-2 — i guard che confrontano `to_jsonb(OLD)` e `to_jsonb(NEW)`** (le copie di §7.1) avrebbero lo
  stesso falso cambio su una tabella con una colonna generata. Oggi nessun pgTAP lo mostra; non è
  censito quali di quelle tabelle abbiano colonne generate. Da guardare con F-1.
  ✅ **Deciso da Tid il 2026-12-01: (a)**, le colonne generate fuori dal confronto della riga, come le tecniche. Lo
  storico `AFTER` del giro C non lo risolve: i guard restano `BEFORE`, perché devono fermare la modifica prima. Il
  giro, col censimento sul corpo dei guard (una ricerca larga ne trova 12 su tabelle con colonne generate, da
  verificare uno per uno), è in
  [brief-db-guard-confronto-riga-colonne-generate](../../work-in-progress/brief-db-guard-confronto-riga-colonne-generate.md).

### 8.2 Come è stato provato, e che cosa fa Tid all'apply

* `scripts/prova_changeset.py` sui changeSet del giro, nell'ordine dei numeri, con due **simulazioni**
  nello scratchpad (non nel repo): i due mirror dei CSV (un `INSERT … ON CONFLICT` generato dai file, che
  non prova il caricatore ma chi viene dopo) e il giro delle automazioni di `ci_apply` in coda (audit,
  provisioning e montaggio dello storico, `tx_id`, armamento dello scope). Estratto pulito.
* Regressione sullo scratch, senza e con l'estratto: 25 pgTAP delle funzioni di A1, 35 di quelli che
  leggono lo storico, 20 del registro e del pannello. Nessun rosso nuovo. I rossi presenti c'erano già
  senza l'estratto (`test-seed-primo-impianto-postura-v1` 3, `test-annullo-documento-con-legami-v1` 1,
  `test-ddt-righe-evase-dall-ordine-v1` 2, `test-porte-manutenzione-solo-proprietario-v1` 6,
  `test-documenti-generati-eventi` 1, `test-documenti-vocabolari-forma-v1` 1,
  `test-storico-scritto-dal-proprietario-v1` 3, `test-pannello-porta-v1` 3: da owner sullo scratch).
  `config/test-toponomastica-stradario-generale` non apre con `BEGIN;` e lo script non lo lancia.
* **All'apply**: dopo il migrate serve il giro delle automazioni (`db-ci-apply` su sviluppo), che monta il
  trigger di audit sulle 8 tabelle e crea tabelle di storico e trigger sulle 55. Prima di quel giro
  `storico/test-storico-tabelle-del-pannello-v1` (test 5) è rosso per costruzione.

## 9. Giro C — lo storico diventa `AFTER` (F-1 **b**)

✅ **Deciso da Tid il 2026-12-01: F-1 strada (b).** Il trigger dello storico passa da `BEFORE` ad `AFTER
UPDATE OR DELETE`. Le strade scartate: (a) ricalcolare le colonne generate dalla formula del catalogo, che
lascia il trigger dipendente dall'ordine dei `BEFORE` e lo complica; (c) tenere il limite dichiarato.
Il giro sta in questo brief perché il tema è lo stesso (che cosa fotografa una versione).

### 9.1 Perché, sul modello

Una versione deve essere la riga **così come è salvata**. Un `BEFORE` la fotografa prima che PostgreSQL abbia
calcolato le colonne generate (che risultano vuote, F-1) e prima che i `BEFORE` successivi l'abbiano finita
(la ragione di D-C-4 e del suo presidio). Un `AFTER` la vede finita: le due dipendenze spariscono insieme.

Il motivo storico del `BEFORE` («con `AFTER` la `DELETE` non storicizzava niente») non regge oggi: era con
ogni probabilità il flag `storicizza` letto su `NEW`, vuoto in una `DELETE` (§8.1). Le prove del §8.1 lo
confermano: con `AFTER` cancellazione diretta e a cascata scrivono le stesse versioni, con lo stesso scope; la
coda degli eventi costa circa 17 byte a riga, e il tempo è quello dello storico.

### 9.2 La garanzia nuova: un `AFTER` non riscrive la propria tabella

Con lo storico `AFTER`, l'ordine delle versioni di una riga dipende dall'ordine in cui scattano gli eventi. Il
caso che rompe: un `UPDATE` su R accoda l'evento dello storico; un altro trigger `AFTER` della stessa tabella
scatta prima e aggiorna di nuovo R; il secondo `UPDATE` chiude il suo giro e lo storico scrive la versione
finale; poi scatta l'evento rimasto, che scrive come **aperta** la versione intermedia. Con `BEFORE` non
succede, perché ogni versione nasce subito.

Censimento (doc auto-generata, 154 madri nel registro, 2026-12-01): **nessun** trigger `AFTER` su una madre
storicizzata aggiorna la propria tabella, né nel corpo né in una funzione che chiama. Tre aggiornano **altre**
madri (`pratiche.flussi` → `pratiche.pratiche`; `pratiche.sospensioni` → `pratiche.flussi` e `pratiche.pratiche`):
righe diverse, ognuna col suo giro che si chiude prima del successivo, quindi l'ordine resta giusto. Il fatto di
oggi non decide (regola zero): la garanzia diventa una regola scritta, col suo presidio.

### 9.3 Le decisioni del giro

* **D-C-5 — Il presidio sull'ordine dei `BEFORE`** (`storico/test-storico-niente-before-dopo-lo-storico-v1`,
  D-C-4). Con lo storico `AFTER`, l'ordine dei `BEFORE` non conta più per lui. Strade: (a) il presidio si
  ritira, e la convenzione dei nomi (niente prefisso di schema) resta per la leggibilità delle fasi; (b) il
  presidio resta, come presidio della convenzione. Proposta: **(a)**: un presidio che non difende più una
  garanzia insegna a ignorarlo. I sei nomi rinominati restano: sono giusti per la convenzione.

  ✅ **Deciso da Tid il 2026-12-01: (a).** Con lo storico `AFTER` il test confronterebbe i nomi dei `BEFORE` col nome
  di un `AFTER`: resterebbe verde senza difendere niente. Il giro C lo ritira. In
  [linee-guida-trigger](../../../linee-guida-trigger.md) §«Il nome del trigger» la regola «niente prefisso» resta, ma
  il motivo cambia: non è più «lo storico deve essere l'ultimo `BEFORE`», è l'ordine delle fasi fra i `BEFORE` della
  stessa tabella. Un nome col prefisso finisce in un punto casuale rispetto ai trigger generati senza prefisso
  (audit, `tx_id`), e quell'ordine ha la sua regola, «chi legge una colonna gira dopo chi la risolve», coi suoi
  presidi caso per caso. Il rimando al presidio si toglie. Non si apre un presidio di forma sui nomi.

### 9.4 Il piano

1. **Censimento della forma `BEFORE`**, sul corpo vivo e nei file:
   * l'automazione `dbops.fn_run_automations_storico`: monta `BEFORE UPDATE OR DELETE` e riconosce un trigger
     già montato **per funzione** (`dbops.fn_trigger_exists_by_function`), non per tipo: un `BEFORE` esistente
     lo lascia com'è. Va cambiata;
   * chi altro legge `pg_trigger` dello storico (presidi, viste dei marcatori, armamento dello scope,
     `fn_storico_*`) e se guarda il tipo;
   * i pgTAP che asseriscono `BEFORE` o leggono `tgtype` (8 file al 2026-12-01) e quelli che provano la
     dipendenza dall'ordine dei `BEFORE` (D-C-4);
   * i documenti che dicono «`BEFORE`, fase `z90`» (13 al 2026-12-01).
2. **pgTAP rossi, prima dei changeSet**, costruiti:
   * la versione di modifica di una madre con una colonna generata ha la colonna **piena** (il civico);
   * il trigger dello storico è `AFTER` su ogni madre del registro (dopo il giro delle automazioni);
   * cancellazione diretta e a cascata, con lo scope dal padre (le prove del §8.1 diventano test);
   * l'automazione rimonta un `BEFORE` trovato su una madre di prova;
   * il presidio della regola nuova (§9.2): nessun trigger `AFTER` su una madre storicizzata la cui funzione
     aggiorna la propria tabella. È un presidio sulla forma (legge il corpo), e si dichiara tale.
3. **ChangeSet**:
   * l'automazione: monta `AFTER UPDATE OR DELETE`; trovando il trigger dello storico montato `BEFORE`, lo
     smonta e lo rimonta. Il nome resta `trg_<tabella>_z90_storico_upd_dlt`: un changeSet non tocca i
     trigger generati (§11.5), li rimonta l'automazione (`ci_apply` da zero, il migrate e `db-ci-apply` su
     sviluppo);
   * il trigger: la logica resta; nel confronto le colonne generate tornano dentro (in un `AFTER` sono
     calcolate), e i commenti e il COMMENT dicono `AFTER`. Il valore restituito non conta più.
4. **La regola e i documenti**: in `linee-guida-trigger` la regola del §9.2 e il perché; `storicizzazione-tabelle`
   (la regola 4 «Trigger BEFORE, non AFTER» si capovolge, il limite delle colonne generate si toglie), la nota
   `_tabelle-storico`, la pagina `manual/` del trigger, le pagine di storico che dicono `BEFORE`; D-C-5 **a**: si
   ritira `storico/test-storico-niente-before-dopo-lo-storico-v1`, e in `linee-guida-trigger` il motivo della regola
   dei nomi si riscrive (§9.3).
5. **Prova sullo scratch**: l'estratto con il giro di `ci_apply` simulato in coda (le automazioni rimontano);
   regressione dei pgTAP che leggono lo storico e di quelli delle automazioni.
6. **Apply** (Tid): migrate, poi `db-ci-apply`, che rimonta il trigger su tutte le madri del registro; pgTAP col
   runner, doc rigenerata; commit.

Richiesta al BE/FE: nessuna nuova. Le versioni hanno la stessa forma; cambia solo che le colonne generate
sono piene. Si aggiunge una riga alla richiesta del §6, per chi legge lo storico.

Effetto sul fratello (`brief-db-storico-documenti-dall-emissione`, R-5): parte dopo questo giro, dal corpo vivo
`AFTER`; lo stato del documento che legge è quello definitivo della riga.

### 9.5 Il giro C — scritto e provato il 2026-12-01

Range da `20261130-01` (Tid); usati `-01 … -03`.

| ChangeSet | Che cosa |
| --- | --- |
| `20_code/script/20261130-01` | `script.trgfn_storico_generic`: le colonne generate entrano nel confronto quando il trigger è `AFTER` (`TG_WHEN`); montato `BEFORE` resta com'era. COMMENT riscritto |
| `20_code/dbops/20261130-02` | `dbops.fn_run_automations_storico`: monta `AFTER UPDATE OR DELETE`; un montaggio in un'altra forma lo smonta e rimonta nello stesso blocco, con lo stato di accensione; accanto a uno giusto smonta gli altri. Audit `REMOUNT_TRIGGER_UD`, `DROP_TRIGGER_UD`. `%TYPE`: le variabili nuove ancorate a `pg_trigger` (`%TYPE[]` per i nomi), `v_schemas` riancorata con `%TYPE[]`, la firma del COMMENT con `exec_mode%TYPE`; in firma `p_schemas` resta `text[]` (`%TYPE[]` lì non è sintassi), firma invariata verificata sull'estratto |
| `20_code/vendite/20261130-03` | il COMMENT di `vendite.trgfn_doc_guard_delete_solo_bozza` («il rifiuto precede `z90_storico`»); la storia del COMMENT va nella testata (§5d) |

**Il censimento della forma `BEFORE`** (passo 1, sul corpo vivo):

* lettori di `pg_trigger` dello storico: `fn_storico_arma_scope_tutte`, `fn_storico_backfill_scope`,
  `fn_storico_backfill_scope_tutte`, `vw_storico_scope_da_dichiarare`, `vw_marcatori_automazione_senza_esecutore`.
  **Non ne dipendono**: cercano il trigger per funzione, senza guardare il tipo;
* `dbops.fn_trigger_exists_by_function`: l'automazione dello storico non la usa più, le altre tre sì; resta;
* COMMENT da riscrivere: `trgfn_storico_generic`, `fn_run_automations_storico`, `trgfn_doc_guard_delete_solo_bozza`
  (`-01 … -03`);
* pgTAP: il presidio di D-C-4 e il 12 di `dbops/test-tx-id-ultima-scrittura-v1` confrontano i nomi dei `BEFORE` col
  nome dello storico, e con lo storico `AFTER` sarebbero verdi senza difendere niente: **ritirati** (D-C-5 **a**). Le
  fixture che montano lo storico a mano passano ad `AFTER` dove il trigger scatta o la forma conta
  (`scope-congelato`, `scope-madre-costruita`, `nome-funzione-ritirato`, `scritto-dal-proprietario`); resta `BEFORE`
  quello di `test-storico-dal-registro-v1`, che rappresenta apposta un montaggio vecchio su una madre fuori registro.

**Trovato provando — la funzione regge anche il montaggio `BEFORE`.** Fra il migrate e il giro delle automazioni i
trigger sono ancora `BEFORE`, e nello stesso migrate i seed di `80_data` scrivono madri storicizzate. Una funzione che
rifiutasse il montaggio `BEFORE` fermerebbe il migrate; una che mettesse le generate nel confronto anche lì farebbe
una versione a ogni salvataggio di un civico. Montata `BEFORE`, quindi, si comporta come prima (generate fuori dal
confronto, vuote nella versione); il test 2 del pgTAP nuovo segnala ogni montaggio che non è `AFTER`.

**Trovato provando — la cascata.** Il dubbio era questo: le azioni delle FK (`RI_ConstraintTrigger_a_…`) vengono
prima dello storico in ordine di nome, quindi la figlia avrebbe potuto scrivere la sua versione prima che il padre
avesse un archivio. Con un padre mai modificato il resolver dello scope avrebbe dato `NULL`. Non succede: le azioni
delle FK eseguono la `DELETE` sulla figlia senza far scattare subito i suoi `AFTER`, che si accodano alla fine
dell'istruzione esterna, dopo lo storico del padre (prova sullo scratch, 2026-12-01; casi 12-13 del pgTAP nuovo).
Con un padre **non** storicizzato lo scope della figlia è `NULL`, oggi con `BEFORE` come domani con `AFTER`: il
padre è già cancellato e non ha archivio. Non è un effetto del giro.

**pgTAP.** `storico/test-storico-dopo-la-scrittura-v1` (15, runner owner): senza i changeSet cadono il 2, 4, 5, 6,
10, 11; con, 15/15. Il 3 (nessun `AFTER` di una madre storicizzata riscrive la propria tabella) è un presidio sulla
forma, verde senza e con: un mutante (un `AFTER` su `config.lingue` che aggiorna `config.lingue`) lo fa cadere. Il
12-13 (la cascata) è verde senza e con: presidio di regressione della forma `AFTER`. Il 14-15 (aggiunti dalla
verifica, 2026-12-01) costruiscono il ramo che il `-02` dichiara: lo storico `BEFORE` con un altro nome e il nome del
template preso da un trigger su un'altra funzione. Il `CREATE` trova il nome preso, e il blocco si annulla insieme allo
smontaggio: la madre tiene il suo `BEFORE`, l'audit dice `SKIP_EXISTS`. Un mutante del `-02` con lo smontaggio fuori
dal blocco fa cadere il 14 (la madre resta senza storico); col `-02` vero, 15/15 sullo scratch.

**Prova e regressione** (scratch, `prova_changeset.py`, `-01 … -03` più il giro delle automazioni dello storico di
`ci_apply` simulato in coda, YAML nello scratchpad): estratto pulito. 43 pgTAP che leggono lo storico, le automazioni,
il `tx_id`, l'audit e il guard di cancellazione: nessun rosso nuovo. I rossi presenti c'erano già senza l'estratto,
gli stessi del §8.2 (`test-documenti-generati-eventi` 1, `test-documenti-vocabolari-forma-v1` 1,
`test-storico-scritto-dal-proprietario-v1` 3, da owner sullo scratch).

**Guide e note** (`scripts/guide_coinvolte.py` sui file del giro: 42 fra guide e note, quasi tutte per gli oggetti
che il COMMENT del guard di cancellazione nomina):

| Guida o nota | Esito |
| --- | --- |
| `storicizzazione-tabelle` | **indietro**, aggiornata: regola 4 capovolta, regola 5 senza il presidio, il confronto con le generate, il montaggio e il rimontaggio, la finestra `BEFORE` |
| `automazione-db` | **indietro**, aggiornata: la tabella delle automazioni, il trigger `AFTER`, il dry-run che rimonta |
| `linee-guida-trigger` | **indietro**, aggiornata: il motivo della regola dei nomi (D-C-5 **a**), la fase `z90`, la regola nuova «un `AFTER` non riscrive la propria tabella» (§9.2) con la sua voce di checklist, «un `AFTER` vede la riga finita» |
| nota `dbzero/storico/_tabelle-storico` | **indietro**, aggiornata |
| pagine `manual/`: `trgfn_storico_generic`, `fn_run_automations_storico`, `trgfn_tx_id_managed`, `trgfn_doc_guard_annullo_con_legami`, `parameter_overrides`, `storico/indirizzi`, `indirizzi_dettaglio`, `comuni`, `stradario` | **indietro**, aggiornate |
| pagina `manual/` di `trgfn_doc_guard_delete_solo_bozza` | **indietro**, aggiornata dalla verifica (2026-12-01): diceva ancora «`a10` precede `z90_storico`», la frase che il `-03` toglie dal COMMENT |
| `generazione-cliente` | **indietro**, aggiornata dalla verifica (2026-12-01): la tabella dei trigger comuni diceva lo storico `BEFORE UPDATE/DELETE` |
| `messaggi-audit`, `analisi-tracciamento-processi-e-job`, `audit-e-tracciabilita`, `gestione-degli-indirizzi` | **coerenti**: non dicono quando scatta lo storico, né la forma del montaggio |
| le altre, trovate per gli oggetti del COMMENT del guard (fatturazione, commesse, contratti, DDT, documento di vendita, …) | **coerenti** per assenza: il giro cambia una frase sullo storico, non la regola della bozza |

**All'apply** (Tid): migrate, poi `db-ci-apply`, che rimonta lo storico `AFTER` su tutte le madri del registro.
Prima di quel giro il test 2 di `storico/test-storico-dopo-la-scrittura-v1` è rosso per costruzione. Il pgTAP
nuovo gira col runner owner.

## Registro

| Data | Chi | Che cosa |
| --- | --- | --- |
| 2026-12-01 | DB | Brief aperto, non iniziato, alla chiusura di `brief-db-storico-scrivibile-dall-app` (giri 4 e 5; R-6 e R-7 decise da Tid, D-S-11 b revocata). R-7 è già vera: le versioni hanno il `tx_id` |
| 2026-12-01 | DB | Analisi critica (§7): le copie delle colonne tecniche sono almeno dieci, in tre insiemi; un `BEFORE UPDATE` dopo lo storico su `bank_branches` rompe il confronto; pgTAP rossi noti; lettori DB in §6. Nuove D-C-1 e D-C-2, il motivo di D-C-0 riscritto |
| 2026-12-01 | Tid | D-C-1 **b** (giro A in A1 e A2) e D-C-2 **a** (la differenza fra riga e storico si dichiara), come proposte. Testata e §0 rifatti sui due giri |
| 2026-12-01 | Tid | D-C-1 **b** rivista: un giro DB solo, in tre blocchi (A1, A2, B), con un apply; la richiesta al BE/FE una sola, a DB chiuso. Testata, §0, §4, §5, §6 rifatti |
| 2026-12-01 | DB | Giro scritto e provato (§8): `-49 … -68`, i due CSV, 4 pgTAP nuovi e 3 riscritti; trovate le colonne generate (§8.1, F-1 e F-2 a Tid); guide e note aggiornate |
| 2026-12-01 | Tid | Migrazione applicata, pgTAP verdi, doc auto-generata rigenerata. Restano `/verifica-db`, il commit e la richiesta al BE/FE |
| 2026-12-01 | DB | Prove sullo scratch per F-1 (§8.1): con `AFTER` cancellazione diretta e a cascata come oggi, colonne generate piene; coda degli `AFTER` circa 17 byte a riga, tempo invariato |
| 2026-12-01 | Tid | F-1 **b**: lo storico diventa `AFTER`, giro C di questo brief (§9). Segnaposti `-69 … -88` tolti |
| 2026-12-01 | DB | Commit del giro (blocchi A1, A2, B, la doc rigenerata e il piano del giro C): `6d9df6802`, 192 file, senza i file dell'altra sessione |
| 2026-12-01 | DB | `/verifica-db` sul giro: i test 8-9 del pgTAP del pannello (il salvataggio identico di un altro operatore), la nota sulla scala `numeric`, una frase della guida degli indirizzi; nessun changeSet. Da committare |
| 2026-12-01 | Tid | Giro C: range da `20261130-01`, D-C-5 **a** (il presidio sull'ordine dei `BEFORE` si ritira). Lo sviluppo aspetta il suo segnale |
| 2026-12-01 | Tid | Il segnale: si parte da `20261130-01` |
| 2026-12-01 | DB | Giro C scritto e provato (§9.5): `-01 … -03`, un pgTAP nuovo (13), due presidi sull'ordine dei nomi ritirati, quattro fixture ad `AFTER`; la funzione regge il montaggio `BEFORE` della finestra; la cascata provata con un padre mai modificato; 43 pgTAP di regressione senza rossi nuovi; guide, note e pagine `manual/` |
| 2026-12-01 | Tid | Giro C applicato, pgTAP verdi, doc auto-generata rigenerata. Restano `/verifica-db` e il commit |
| 2026-12-01 | DB | `/verifica` sul giro C: il pgTAP nuovo prende il 14-15 (il rimontaggio annullato dal nome del template preso, provato con un mutante); `generazione-cliente` e la pagina `manual/` del guard di cancellazione dicevano lo storico `BEFORE`. Nessun changeSet. Da committare |
| 2026-12-01 | Tid | F-2 **a**: le colonne generate fuori dal confronto della riga nei guard. Il giro va nel brief nuovo `brief-db-guard-confronto-riga-colonne-generate` (aperto, non iniziato); qui non resta niente di F-2 |
| 2026-12-01 | DB | Commit del giro C e delle correzioni delle due verifiche: `9c19aa38e`, 191 file, da un indice privato (riscritto `11de105b3` prima del push). Restano push e PR |
| 2026-12-01 | Tid | Il BE trova un lettore che §6 non censiva: `config.fn_imposta_emittente_attivo` promette una versione a ogni conferma. Strada **a**: era un effetto collaterale; le conferme stanno in `dbops.request_log`. Primo numero libero |
| 2026-12-01 | DB | `20261201-15`: i due commenti della funzione riscritti, corpo invariato (md5 del corpo vivo = `20261018-47`); prova in ROLLBACK pulita; guida `emittenti-fiscali` coerente (non parla delle conferme). Richiesta al BE in §6 |
| 2026-12-01 | Tid | `20261201-15` applicato. Il giro C è già nella PR #324, mergiata |
| 2026-12-01 | DB | Doc auto-generata rigenerata da dbdev: cambia solo la pagina della funzione. Commit di `-15`, della pagina e del brief. Resta il ritorno del BE/FE, poi l'archiviazione |
| 2026-12-01 | BE + Tid | Richiesta del §6 chiusa (§6.1): il commento dell'emittente attivo adeguato; le 55 tabelle fuori dal log di audit, per ora (Tid). Niente al DB. Resta l'archiviazione |
| 2026-12-01 | DB | Chiusura: l'SQL dinamico del §6 riletto (nessun lettore nuovo); brief archiviato in `work-done/2026/`, rimandi e PROJECT_CONTEXT aggiornati. Il debito, F-2, è in `brief-db-guard-confronto-riga-colonne-generate` |
