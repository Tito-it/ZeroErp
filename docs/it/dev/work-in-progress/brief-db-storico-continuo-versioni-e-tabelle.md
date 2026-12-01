# Brief DB — Lo storico continuo: che cosa fa una versione, e quali tabelle entrano

## ⏭️ Chi riparte — aggiornato al 2026-12-01

**Riparte: Tid**, col via e con l'ordine rispetto al brief fratello (D-C-0, §4). Il brief è **aperto, non
iniziato**: nessuno sviluppo, nessun range di changeSet. Le decisioni di modello sono già prese (§2). Nasce alla
chiusura di [brief-db-storico-scrivibile-dall-app](../work-done/2026/brief-db-storico-scrivibile-dall-app.md) (giri 4
e 5, R-6 e R-7 di §5.8), per decisione di Tid del 2026-12-01.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | D-C-0: il via, e quale dei due brief dello storico parte prima | §4 | — |
| 2 | team DB | Giro A, «niente versione se la riga non cambia»: censimento dei lettori, pgTAP rossi, il BB delle colonne tecniche, changeSet, prova | §5.1 | 1, range |
| 3 | team BE/FE | La richiesta: chi conta su una versione a ogni salvataggio | §6 | 2 |
| 4 | Tid | Apply del giro A, pgTAP col runner, doc rigenerata; commit | — | 2, 3 |
| 5 | team DB | Giro B, le 55 tabelle del pannello: rilettura dell'elenco, colonne di audit alle 8 che non le hanno, registro e scope | §5.2 | 4, range |
| 6 | Tid | Apply del giro B, pgTAP col runner, doc rigenerata; commit, push e PR | — | 5 |
| 7 | team DB | Le pagine `storico/manual/` nel formato vecchio; archiviazione | §5.3 | 6 |

**Decisioni aperte di Tid:** D-C-0.
**Da committare:** questo brief, nato il 2026-12-01.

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
> sedi della costante delle colonne tecniche; il BB che il giro A estrae li riguarda (§5.1).

## 0. Il piano da percorrere

**Le decisioni**
- [x] R-6: niente versione se la riga non cambia, a parte le colonne tecniche (Tid, 2026-12-01)
- [x] D-S-11 b revocata: nessun registro delle colonne di processo (Tid, 2026-12-01)
- [x] R-7: il `tx_id` sulle versioni. C'è già, nessun lavoro (2026-12-01)
- [ ] D-C-0: il via, e l'ordine col brief fratello (Tid)

**Giro A — niente versione se la riga non cambia**
- [ ] Censimento dei lettori lato DB e richiesta al BE/FE (§6)
- [ ] pgTAP rossi: salvataggio senza cambi, cambio delle sole colonne tecniche, cambio vero
- [ ] Il BB delle colonne tecniche, con le due copie ritirate nello stesso giro
- [ ] ChangeSet, prova sullo scratch, guida e nota
- [ ] Apply, pgTAP col runner, doc rigenerata (Tid); commit

**Giro B — le tabelle del pannello**
- [ ] L'elenco riletto sulla struttura (è del 2026-11-27)
- [ ] Le colonne di audit alle tabelle che non le hanno
- [ ] Le righe del registro (classe C) e di `dbops.storico_scope_policy`
- [ ] ChangeSet, prova sullo scratch, doc
- [ ] Apply, pgTAP col runner, doc rigenerata (Tid); commit, push e PR

**Chiusura**
- [ ] Le pagine `storico/manual/` nel formato vecchio (§5.3)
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

* **Le colonne tecniche sono già una costante del codice, in due sedi**: `script.trgfn_righe_guard_esclusione_immutabile`
  (`c_tecniche CONSTANT text[] := ARRAY['data_update', 'user_update', 'tx_id']`) e `script.fn_doc_lock_regola`
  (`colonne_tecniche`). Il trigger dello storico sarebbe la **terza copia**. Per la regola del 2 la costante si
  estrae in un BB in `script`, letto da tutte e tre, e le due copie si ritirano nello stesso giro.
* **Chi riscrive le colonne tecniche**: `user_update` e `data_update` il trigger di audit
  (`script.trgfn_audit_data_user_generic`, a ogni `UPDATE`); `tx_id` `dbops.trgfn_tx_id_managed`. Con le tre colonne
  escluse dal confronto, l'ordine fra questi trigger e quello dello storico non conta.
* **Le tabelle del pannello** (2026-11-27, da rileggere): `config.tabelle_gestibili` ne ha 64 con `pannello = true`;
  55 senza storico. Di queste, 8 senza `user_update`: `config.categoria_accisa`, `classi_utenze`,
  `modalita_addebito_trasporto`, `stati_doc_fiscale`, `stati_doc_ordini`, `stati_sdi`, `tipi_utenze`,
  `vendite.stati_commessa`.

## 4. Le decisioni da prendere

* **D-C-0 — Il via, e l'ordine.** Questo brief e
  [brief-db-storico-documenti-dall-emissione](brief-db-storico-documenti-dall-emissione.md) riscrivono la stessa
  funzione. Proposta: **questo prima**. Non ha decisioni di modello aperte, e il giro A è piccolo. Il giro B dopo il
  giro A, così le 55 tabelle nuove nascono già senza versioni vuote.

## 5. I giri, a grandi linee

### 5.1 Giro A — niente versione se la riga non cambia

* Il BB delle colonne tecniche in `script`, con le due copie ritirate.
* Il trigger confronta `to_jsonb(OLD)` e `to_jsonb(NEW)` senza le colonne tecniche. Se sono uguali, non scrive.
* pgTAP rossi prima del changeSet, costruiti: un salvataggio senza cambi, un cambio delle sole colonne tecniche, un
  cambio vero. E i pgTAP che oggi contano le versioni dopo un `UPDATE`, da censire.

### 5.2 Giro B — le tabelle del pannello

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

Si riscrivono dopo il giro A, che cambia quando nasce una versione. Le altre pagine dello schema si rileggono nello
stesso momento.

## 6. Garanzie ritirate e richiesta al BE/FE

| Garanzia che si ritira | Lettori lato DB | Esito |
| --- | --- | --- |
| «ogni `UPDATE` lascia una versione» | da censire all'analisi: funzioni e viste che contano le versioni o cercano quella di un salvataggio; i pgTAP che dopo un `UPDATE` senza cambi si aspettano una versione | — |

Richiesta al team BE/FE, da mandare all'analisi: **«censisci chi conta su una versione dello storico a ogni
salvataggio»** (audit, «ultima modifica» letta dallo storico, test). Non è un elenco chiuso.

## Registro

| Data | Chi | Che cosa |
| --- | --- | --- |
| 2026-12-01 | DB | Brief aperto, non iniziato, alla chiusura di `brief-db-storico-scrivibile-dall-app` (giri 4 e 5; R-6 e R-7 decise da Tid, D-S-11 b revocata). R-7 è già vera: le versioni hanno il `tx_id` |
