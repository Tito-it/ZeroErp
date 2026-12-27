# Brief DB — Il reseller: il codice, il legame col billing account nel tempo, il reseller della fattura

## ⏭️ Chi riparte — aggiornato al 2026-12-21, chiuso

**Nessuno: il brief è chiuso e archiviato il 2026-12-21.** Collaudo a video fatto e suite intera verde (Tid,
2026-12-21); tutti i giri sono in `Tito-dev`. Con la chiusura si accende il bollino «multi-emittente» della lista dei
reseller (§6.6.13): applicato da Tid lo stesso giorno, test verdi, doc auto-generata rigenerata.

**Il residuo:** fornitore, venditore e distributore per azienda (D-R-27, D-R-28) passano a
due brief aperti (divisi da Tid il 2026-12-27; lo stato di ciascuno sta nella sua testata):
[brief-db-fornitore-per-azienda](../../work-in-progress/brief-db-fornitore-per-azienda.md) e
[brief-db-venditore-distributore-per-azienda](../../work-in-progress/brief-db-venditore-distributore-per-azienda.md).

*Prima, 2026-12-21:* **ripartiva Tid**, con la PR da `dev/backend-tid` del giro BE/FE di §6.6.12 (la lista dei soggetti, passo 5-novies: fatta, provata e committata il 2026-12-21). Poi la sessione DB con l'archiviazione (passo 8), che vuole la suite intera.
*Prima, 2026-12-21:* **ripartiva il team BE/FE**, dopo la PR di Tid verso `Tito-dev`, con la lista dei soggetti (passo 5-novies; la richiesta in §6.6.10 e, corretta, in fondo a §6.6.11). Poi l'archiviazione (passo 8). Il giro DB `20261221-25` … `-27` coi CSV è applicato il 2026-12-21: pgTAP verdi, doc auto-generata rigenerata, committato su `dev/db-tid`. Il giro BE/FE di §6.6.9 è committato e mergiato (`39a9ac8cf`, PR #523).
*Prima, 2026-12-21:* **ripartiva Tid**, col commit su `dev/backend-tid` del giro BE/FE di §6.6.9, rivisto il 2026-12-21, e con la decisione aperta su `-70`. **Poi il team DB** con D-R-36 (§6.6.10): nessun ruolo nasce su un soggetto senza natura, nemmeno per un ruolo libero. Poi il team BE/FE con la lista dei soggetti (§6.6.10), e l'archiviazione (passo 8).
*Prima, 2026-12-20 notte:* **ripartiva Tid**, col commit su `dev/backend-tid` del giro BE/FE di §6.6.9 (la metà BE/FE di D-R-32, passo 5-quinquies: fatta e provata, test del blocco verdi) e con la decisione aperta su `-70`. Poi la sessione DB con l'archiviazione (passo 8), che vuole la suite intera.
*Prima, 2026-12-20 notte:* **ripartiva il team BE/FE**, dopo la PR di Tid verso `Tito-dev`, con la sua metà di D-R-32 (§6.6.8, «La richiesta al BE», cinque punti): il codice nuovo `E_CAMBIO_NATURA_RUOLI_NON_AMMESSI`, la sua `reason_key` nei locali (fino ad allora `check_i18n_keys` è rosso, ed è atteso), il resolver della nascita del ruolo sul BB nuovo, che esclude i privati dal form. Il giro DB (`20261219-66` … `-71` e i CSV) è applicato da Tid il 2026-12-20 notte: pgTAP verdi, verifica eseguita, doc auto-generata rigenerata, committato su `dev/db-tid`. Poi l'archiviazione (passo 8).
*Prima, 2026-12-20 notte:* ripartiva Tid, con l'apply del giro scritto e provato sullo scratch dalla sessione DB.
*Prima, 2026-12-20 sera:* ripartiva la sessione DB col giro (via di Tid; range `20261219-66` … `-70`, poi `-71` per l'iscrizione): D-R-33 (a), D-R-34 (a) e D-R-35 decise (§6.6.8), il form della nascita esclude i privati. Il branch `dev/db-tid` è allineato a `Tito-dev` col giro BE/FE di §6.6.6 (PR #518).
*Prima, 2026-12-20 sera:* **ripartiva il team DB**, dopo la PR di Tid verso `Tito-dev` del giro BE/FE di §6.6.6 (lista, nascita, dettaglio e ritiro dei reseller, le 9 chiavi delle intestazioni; test del blocco verdi, committato il 2026-12-20 su `dev/backend-tid`), con due richieste: `config.tipi_ruoli.entita_tabella` per `RE` (§6.6.6), perché la ricerca universale apra il drawer del reseller, fino ad allora `RE` dalla ricerca apre la lista filtrata; e D-R-32 (§6.6.7), un privato non può essere reseller. Poi il team BE/FE con la sua metà di D-R-32, e l'archiviazione (passo 8).
*Prima, 2026-12-20:* **ripartiva il team BE/FE**, dopo la PR di Tid verso `Tito-dev`: il giro DB di §6.6.5 (`20261219-24`, `-25` e i CSV) è applicato da Tid il 2026-12-20, pgTAP verdi (i tre rossi della corsa corretti, §6.6.5, «La corsa»), doc auto-generata rigenerata, committato su `dev/db-tid`. Il team BE/FE riparte col punto 4 di §6.5 (§6.6.3) e le 9 chiavi delle intestazioni della lista (§6.6.5): fino a quelle il presidio i18n è rosso, ed è atteso; col punto 4 tornano verdi anche tre test del BE che leggono i CSV del seed (§6.6.5, «La verifica»).
*Prima, 2026-12-19 sera tardi:* ripartiva il team DB con la richiesta di §6.6.2 (la vista, la lista e il modello di permesso dei reseller, la `reason_key` della check). Il BE/FE aveva fatto i punti 2, 3, 5 e 6 (§6.6.1): il reseller si dà e si toglie dal drawer del cliente, col picker e col motivo del DB sul pulsante; committato e mergiato (`b17fee632`, PR #513).
*Prima, 2026-12-19 notte:* ripartiva il team BE/FE col §6.5, picker compreso, dopo la PR di Tid verso `Tito-dev`; il reseller si dà solo dopo la nascita del cliente (D-R-29, §7.7). Il giro 2 (§7.6, `20261219-01` … `-23`) è applicato da Tid il 2026-12-19, insieme al giro del canone e al suo script una tantum: pgTAP verdi, verifica eseguita, doc auto-generata rigenerata, committato su `dev/db-tid` lo stesso giorno. Il lato DB non ha altro da fare fino alle domande del BE; poi l'archiviazione (passo 8).
Il giro 1 è chiuso lato DB il 2026-12-19: changeSet `20261218-01` … `-15`, `-17`, `-18` e `-19` (la verifica: `fn_codice_reseller_o_nessuno`
torna INVOKER, §6.1) applicati da Tid su scratch e dbdev, pgTAP verdi, doc auto-generata rigenerata, committato. I numeri `-16` e `-20` sono liberi. D-R-0 è decisa il 2026-12-16: un billing
account ha al massimo un reseller, e un reseller diverso vuole un billing account nuovo. Nasce dal T8c di [brief-db-revisione-anagrafiche](brief-db-revisione-anagrafiche.md) (§25.4), da
cui Tid ha tolto le voci del reseller il 2026-11-27. Riletto sul catalogo il 2026-12-16: le domande restano tutte, due
voci sono già chiuse da altri giri (M6 e il ritiro di `trgfn_resellers_normalize`), una si aggiunge (S56a), e il §2 è
corretto sulla RLS.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ Tid | D-R-0, D-R-6 e D-R-7 (2026-12-16) | §4 | — |
| 2 | ✅ Tid | D-R-1 e D-R-3, col ritiro a data (2026-12-16) | §4 | 1 |
| 2-bis | ✅ Tid | D-R-8 (il padre unico per cliente e azienda resta) e D-R-9, che ne consegue (2026-12-16) | §4-ter | — |
| 3 | ✅ sessione DB | Il giro: pgTAP rosso, changeSet, prova sullo scratch, doc e guide (2026-12-18) | §5, §6 | — |
| 4 | ✅ Tid | Apply, `ci_apply` e pgTAP verdi, doc auto-generata, commit (2026-12-19) | §6.4 | 3 |
| 5 | ✅ team BE/FE | La richiesta al BE, punti 2, 3, 5 e 6: il reseller dopo la nascita del cliente, finché non ci sono documenti; il picker; i codici d'errore; le colonne (2026-12-19, da committare) | §6.5, §6.6.1 | 7-bis |
| 5-bis | ✅ sessione DB | La richiesta del BE: vista di dettaglio, lista e modello di permesso dei reseller; la `reason_key` di `fn_check_ba_reseller_modificabile` (2026-12-20, scritto e provato) | §6.6.5 | 5 |
| 5-bis-2 | ✅ Tid | Apply di `20261219-24` e `-25` coi CSV del giro, `ci_apply`, pgTAP, doc auto-generata, commit (2026-12-20) | §6.6.5 | 5-bis |
| 5-ter | ✅ team BE/FE | Il punto 4 di §6.5: la lista, la nascita, il dettaglio e il ritiro dei reseller; le 9 chiavi delle intestazioni (2026-12-20, committato) | §6.5, §6.6.3, §6.6.5, §6.6.6 | 5-bis-2 |
| 5-quater | ✅ sessione DB | L'analisi delle due richieste, sul catalogo, con le guide; D-R-33 … D-R-35 proposte (2026-12-20 sera) | §6.6.8 | 5-ter |
| 5-quater-bis | ✅ Tid | D-R-33 (a), D-R-34 (a), D-R-35, il form esclude i privati, il via al giro (2026-12-20 sera) | §6.6.8 | 5-quater |
| 5-quater-ter | ✅ sessione DB | Il giro (2026-12-20 notte, scritto e provato): `entita_tabella` ed `entita_esistenza` per `RE`; D-R-32 nella forma decisa (nascita, cambio di natura, il BB letto dal form, i reseller già nati da un privato) | §6.6.6, §6.6.7, §6.6.8 | 5-quater-bis |
| 5-quater-quater | ✅ Tid | Apply di `20261219-66` … `-71` coi CSV, `ci_apply`, pgTAP verdi, verifica, doc auto-generata, commit (2026-12-20 notte) | §6.6.8 | 5-quater-ter |
| 5-quinquies | ✅ team BE/FE | La metà BE/FE di D-R-32: il codice nuovo, il resolver della nascita sulle nature di dettaglio, l'elenco dei ruoli per natura, la ricerca del soggetto nel form (2026-12-20 notte, da committare) | §6.6.7, §6.6.8, §6.6.9 | 5-quater-quater |
| 5-sexies | ✅ Tid | Il commit su `dev/backend-tid` del giro di §6.6.9, rivisto il 2026-12-21 (`39a9ac8cf`, PR #523) | §6.6.9 | 5-quinquies |
| 5-septies | ✅ Tid | D-R-36: nessun ruolo su un soggetto senza natura (2026-12-21) | §6.6.10 | — |
| 5-septies-bis | ✅ sessione DB | L'analisi di D-R-36 sul catalogo, con le guide; D-R-37 … D-R-39 proposte (2026-12-21) | §6.6.11 | 5-septies |
| 5-septies-ter | ✅ Tid | D-R-37 (a), D-R-38, D-R-39 e il via al giro (2026-12-21) | §6.6.11 | 5-septies-bis |
| 5-octies | ✅ sessione DB | D-R-36 a DB: il flag `natura_richiesta`, il guard, via `vincolato`; pgTAP, guida (2026-12-21) | §6.6.10, §6.6.11 | 5-septies-ter |
| 5-octies-bis | ✅ Tid | Apply di `20261221-25` … `-27` coi CSV, `ci_apply`, pgTAP verdi, doc auto-generata, commit (2026-12-21) | §6.6.11 | 5-octies |
| 5-novies | ✅ team BE/FE | La lista dei soggetti mostra il soggetto senza natura (`LEFT JOIN`), perché si possa completare, ma non quello dei processi automatici (2026-12-21) | §6.6.10, §6.6.11, §6.6.12 | 5-octies-bis |
| 5-novies-bis | ✅ Tid | La PR da `dev/backend-tid` del giro di §6.6.12 (`565548b16`, in `Tito-dev` dal 2026-12-21); collaudo a video e suite intera verde | §6.6.12 | 5-novies |
| 6 | ✅ Tid | D-R-16: fornitore, venditore e distributore per azienda; vettore, PSP e istituto di credito no (2026-12-19) | §7.1 | — |
| 6-bis | ✅ Tid | D-R-17 … D-R-23: venditore e distributore, la vista, il ritiro per azienda, il fornitore, le vesti, le viste da proprietario (2026-12-19) | §7.3, §7.4 | — |
| 6-ter | ✅ sessione DB | Il censimento prima del giro 2: guide, `FO`/`VE`/`DI`, lettori di `resellers.obsoleto_dal`, policy (2026-12-19) | §7.5 | — |
| 6-quater | ✅ Tid | D-R-24 … D-R-28: un reseller per azienda; fornitore, venditore e distributore dopo (2026-12-19) | §7.5, §7.6 | 6-ter |
| 7 | ✅ sessione DB | Il giro 2: il reseller per azienda, scritto e provato; rivisto da `/verifica-db` (2026-12-19) | §7.6, §7.7 | 6-quater |
| 7-bis | ✅ Tid | Apply di `20261219-01` … `-23` (con i CSV del giro), pgTAP verdi, verifica, doc auto-generata, commit (2026-12-19) | §7.6, §7.7 | 7 |
| 8 | ✅ sessione DB | Bollino della lista, brief del residuo, archiviazione in `work-done/` (2026-12-21) | §6.6.13 | 5-novies-bis, 7 |

**Decisioni aperte di Tid:** nessuna. Prese: D-R-37 (a), il flag `natura_richiesta` su `config.tipi_ruoli`, spento solo per `PROC_AUTO`; D-R-38, la colonna `vincolato` si toglie; D-R-39, `-70` non gira più, e i ruoli già nati non si ricontrollano: da qui in poi decide il guard (2026-12-21, §6.6.11); D-R-36, nessun ruolo nasce su un soggetto senza natura, nemmeno per un ruolo libero (2026-12-21, §6.6.10); D-R-33 (a), il flag `privato_ammesso` su `config.tipi_ruoli` composto con `fn_natura_e_privato` in un BB; D-R-34 (a), lo stesso `E_RUOLO_NATURA_NON_AMMESSA` alla nascita; D-R-35, nessun reseller da un privato, il controllo resta nella migrazione; il form della nascita esclude i privati (2026-12-20 sera, §6.6.8); D-R-32, un privato (`fn_natura_e_privato`) non può essere reseller, la ditta individuale sì (2026-12-20 sera, §6.6.7); D-R-31, la stampa della fattura per ora non mostra il reseller (2026-12-19, §6.6.4); D-R-29 (b), il reseller si dà solo dopo la nascita del cliente, nel form; D-R-30 (a), il DB resta com'è (2026-12-19); D-R-27 e D-R-28, fornitore, venditore e distributore per azienda, al momento opportuno; D-R-24 (a); D-R-25, un reseller per azienda, cambio di modello su D-R-10 e D-R-3; D-R-26 cade (2026-12-19, notte); D-R-10 … D-R-23 (2026-12-19); D-R-4 (2026-11-28); D-R-0, che supera D-R-2 e D-R-5, D-R-1, D-R-3, D-R-6, D-R-7, D-R-8 e D-R-9 (2026-12-16).
**Da committare:** niente. La chiusura (§6.6.13) è committata il 2026-12-21 su `dev/db-tid`, da portare in PR.
*Prima:* niente. Il giro BE/FE di §6.6.12 e questo brief sono committati il 2026-12-21 su `dev/backend-tid`, da portare in PR.
*Prima:* niente. Il giro DB di §6.6.11 e questo brief sono committati il 2026-12-21 su `dev/db-tid`, da portare in PR.
*Prima:* il giro BE/FE di §6.6.9 (2026-12-20 notte, `dev/backend-tid`; l'elenco dei file in §6.6.9, «Per Tid») e questo brief.
*Prima:* niente. Il giro di §6.6.8 (changeSet `20261219-66` … `-71`, i CSV, il mirror, i pgTAP, la doc, la doc auto-generata e le guide) e questo brief sono committati il 2026-12-20 notte su `dev/db-tid`, da portare in PR.
*Prima:* il giro di §6.6.8 e questo brief, in attesa dell'apply. Prima ancora, questo brief con l'analisi di §6.6.8 (2026-12-20 sera, `dev/db-tid`).
*Prima:* niente. Il giro BE/FE di §6.6.6, D-R-32 (§6.6.7) e questo brief sono committati il 2026-12-20 sera su `dev/backend-tid` e mergiati in `Tito-dev` (PR #518).
*Prima:* niente da committare. Il giro DB di §6.6.5 e questo brief sono committati il 2026-12-20 su `dev/db-tid`, da portare in PR. Il giro BE/FE di §6.6.1 è mergiato (PR #513); il giro 2, i due brief e la doc sono committati il 2026-12-19; il giro 1 lo era già.

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-11-27. **A chi:** Tid e team DB.
> **Origine:** le segnalazioni S12 e S57d/S57e del censimento di `anagrafiche` (giro 0d, 2026-11-22), le voci S12a-S12d
> e S57e di T8c, e il COMMENT stantio della tabella `resellers` (M6 di §8.1 di quel brief; ✅ corretto il 2026-12-03).
> **Brief vicini verificati:**
> [brief-db-revisione-anagrafiche](brief-db-revisione-anagrafiche.md) §25.4: da lì vengono le voci. Quel brief è chiuso dal
> 2026-12-04: PSP, vettori, fornitori, gestore e il guard di ruolo doppio (§25.1, compreso quello di `resellers`) sono fatti.
> [sviluppo-multi-face-da-completare](../../work-in-progress/sviluppo-multi-face-da-completare.md), tabella del debito RLS: se `resellers_billing_account`
> debba avere un perimetro per emittente era una domanda di modello aperta. Qui si chiude da sola: la tabella si ritira
> (D-R-3) e il reseller sta sul billing account, che il perimetro ce l'ha. Nessun altro brief aperto nomina il reseller.
> **Guide verificate** (`scripts/guide_coinvolte.py --oggetti`, 6 oggetti, 2026-11-27; rilanciato il 2026-12-16, stessi esiti):
>
> | Guida | Esito |
> | --- | --- |
> | [soggetti-e-ruoli-anagrafici](../../../guide/soggetti-e-ruoli-anagrafici.md) | **indietro**, ✅ **aggiornata il 2026-12-18**: il reseller fra le specializzazioni che non si spostano, il ritiro fra quelli che si scelgono per il nuovo, la madre `fn_crea_reseller`. Il reseller del billing account sta in `generazione-cliente`, e lì rimanda |
> | [generazione-cliente](../../../guide/generazione-cliente.md) | **indietro per assenza**, ✅ **aggiornata il 2026-12-18**: la sezione «Il reseller del cliente» (D-R-0, D-R-7 coi documenti che contano, D-R-8, D-R-9), i trigger nella catena e nel dettaglio |
> | [uso-di-obsoleto](../../../guide/uso-di-obsoleto.md) | **indietro per assenza**, ✅ **aggiornata il 2026-12-18**: `resellers` fra le tabelle con la colonna, il billing account fra le relazioni del guard (conteggi riletti sul catalogo) |
> | [fatturazione](../../../guide/fatturazione.md) | **indietro per assenza**, ✅ **aggiornata il 2026-12-18**: «Il reseller della fattura», e `vendite.fn_build_fattura_key` nel «Vedi anche» |
> | [numerazione-documenti-e-codici](../../../guide/numerazione-documenti-e-codici.md) | trovata dalla verifica del 2026-12-19 per `config.sistema_codici`: **indietro per assenza**, ✅ **aggiornata lo stesso giorno**: il reseller fra chi usa il catalogo dei formati (`RES-`, D-R-1), le voci sono dodici |
> | `presidi-e-registri-del-debito`, `gestione-conti-bancari`, `gestione-degli-indirizzi`, `distinta-dei-kit`, `unita-di-misura`, note `_identificativo-fiscale`, `_documenti-interni`, `_verbi-di-scrittura` | trovate dalla verifica del 2026-12-19 per i building block che il giro usa (`dbops.rls_perimetro_debito`, `dbops.trgfn_child_requires_non_obsolete_parent`, `dbops.automation_lock_columns`) e per `fn_check_ba_padre`, che non si tocca (D-R-8): ognuna parla delle sue tabelle, **coerenti** per assenza |
> | `architettura-multi-face-auth`, `architettura-permessi-e-autorizzazioni`, `gestione-dei-pagamenti`, `integrazione-ai` | trovate per `vendite.fatture`; nessuna frase sul reseller: **coerenti** per assenza. `gestione-dei-pagamenti` non è più fra le trovate il 2026-12-16 |
> | [gestione-delle-istanze-utility](../../../guide/gestione-delle-istanze-utility.md) | **coerente** (2026-12-18): il cliente chiuso non si riapre e la fornitura che riparte è una catena nuova (istanza, billing account, cliente); il passaggio di reseller di D-R-0 è uno di questi casi, e la guida che lo dice è `generazione-cliente` |
> | [emittenti-fiscali](../../../guide/emittenti-fiscali.md) | **coerente** (2026-12-18): i cancelli del cambio d'azienda (storia, albero, istanza) sono il modello che il reseller ricopia; la «storia» è la stessa funzione, e la guida non ha da dire altro |
> | [gestione-commesse](../../../guide/gestione-commesse.md) | **coerente** (2026-12-18): la commessa aggrega per emittente, e l'albero dei billing account resta quello; con D-R-8 la famiglia ha anche un reseller solo, e la commessa non lo porta |
> | nota [_emittente-del-billing-account](../../../dbzero/anagrafiche/_emittente-del-billing-account.md) | **coerente** (2026-12-18): è il precedente del guard dell'albero e della storia; la storia vale ora per due regole, e lo dice la pagina della funzione |
> | [automazione-db](../../../guide/automazione-db.md), note [_guard-di-ruolo](../../../dbzero/anagrafiche/_guard-di-ruolo.md) e [_soggetto-acceso](../../../dbzero/anagrafiche/_soggetto-acceso.md) | trovate il 2026-12-18 per `vw_soggetti_ruoli_stato`: **coerenti**. Il block generato dalla FK verso `resellers` è quello di §4.2 (`E_ATTIVO_BLOCK_SI_RITIRA` col ritiro); il lucchetto di S56a è il §4.1. La vista prende `obsoleto_dal` del reseller, e la nota `_soggetto-acceso` non lo nomina: resta vera |
>
> **Guide verificate — giro 2** (`scripts/guide_coinvolte.py --oggetti`, 11 oggetti, 2026-12-19; §7.5):
>
> | Guida | Esito |
> | --- | --- |
> | [soggetti-e-ruoli-anagrafici](../../../guide/soggetti-e-ruoli-anagrafici.md) | **contraddetta, cambio di modello già deciso** (D-R-10, D-R-17; la decisione del 2026-08-17 resta per il soggetto): §«Il soggetto non ha un emittente fiscale» dice che l'emittente non sta su `soggetti_ruoli`; §«Il ruolo acceso…» dà il ritiro al reseller intero. Si aggiorna nel giro: i ruoli per azienda, il collegamento, il ritiro per azienda, chi vede che cosa |
> | [uso-di-obsoleto](../../../guide/uso-di-obsoleto.md) | **indietro** col giro: `resellers` esce dalle tabelle con la colonna, entra il collegamento; la relazione del guard del billing account cambia (D-R-14, D-R-15) |
> | [generazione-cliente](../../../guide/generazione-cliente.md) | **indietro** col giro: «Il reseller ritirato» diventa per azienda, e il reseller del billing account vuole il collegamento con la sua azienda, giudicato al COMMIT (D-R-15) |
> | [emittenti-fiscali](../../../guide/emittenti-fiscali.md) | **indietro per assenza**: l'azienda prende i suoi ruoli col collegamento (D-R-10), e il cambio d'azienda del billing account ha un cancello in più (D-R-15) |
> | [architettura-multi-face-auth](../../../guide/architettura-multi-face-auth.md) | **indietro per assenza**: le vesti e i ruoli col flag (D-R-22) nella tabella delle policy; la frase «il fornitore non ha ancora un'azienda sulla veste» resta vera (D-R-21) |
> | [automazione-db](../../../guide/automazione-db.md) | **coerente**: il collegamento ha le sue FK e il suo `attivo`, e l'automazione genera ciò che genera per ogni tabella; il block sul collegamento usato è a mano perché nessuna FK lega il billing account al collegamento (§7.3, buco 3) |
> | [gestione-delle-istanze-utility](../../../guide/gestione-delle-istanze-utility.md), [gestione-commesse](../../../guide/gestione-commesse.md) | **coerenti**: parlano del billing account e del suo emittente, che non cambiano; il cancello nuovo del cambio d'azienda lo dice `emittenti-fiscali` |
> | [gestione-conti-bancari](../../../guide/gestione-conti-bancari.md), [gestione-degli-indirizzi](../../../guide/gestione-degli-indirizzi.md) | **indietro** col giro, una frase ciascuna: `vw_conti_bancari_per_ruolo` e `vw_indirizzi_resolved_base` leggono col perimetro di chi chiama (D-R-23) |
> | [gestione-dei-contatti](../../../guide/gestione-dei-contatti.md), [risorse-umane-e-accessi](../../../guide/risorse-umane-e-accessi.md) | **coerenti**: i contatti seguono il ruolo, la risorsa umana non ha il flag |
> | nota [_guard-di-ruolo](../../../dbzero/anagrafiche/_guard-di-ruolo.md) | **contraddetta, già decisa** (D-R-17): «`soggetti_ruoli` non ha visibilità per azienda: ogni ruolo esistente si vede» diventa falsa per i tipi col flag. Si aggiorna nel giro |
> | note [_soggetto-acceso](../../../dbzero/anagrafiche/_soggetto-acceso.md), [_emittente-del-billing-account](../../../dbzero/anagrafiche/_emittente-del-billing-account.md), [_chiave-unica-cliente](../../../dbzero/anagrafiche/_chiave-unica-cliente.md), [_contatto-predefinito](../../../dbzero/anagrafiche/_contatto-predefinito.md) | **coerenti**; `_soggetto-acceso` resta vera se il guard dei ruoli accesi vede tutti i ruoli (§7.5, buco 5); `_emittente-del-billing-account` prende una riga sul guard differito di D-R-15 |
>
> **Orfani** dello script: `resellers_billing_account`, `trgfn_resellers_guard_attivo`, `fn_build_fattura_key`.
> I primi due si ritirano con D-R-3: nella guida dei ruoli va il reseller del billing account, non la tabella. `trgfn_resellers_normalize` non esiste più (`20261203-01`).
> Giro 2: orfana `anagrafiche.vw_fornitori_dettaglio`, la lista dei fornitori: un dettaglio della lista, non un concetto; la guida dei ruoli la nomina accanto a vettori e PSP quando prende il perimetro.
>
> **Guide verificate — la richiesta del BE** (`scripts/guide_coinvolte.py --oggetti` su `resellers`, `vw_vettori_dettaglio`, `fn_check_ba_reseller_modificabile`, `lista_definizione`, `lista_colonna`, `area_model_overrides`, `area_model_relations`, 2026-12-20; nessun orfano):
>
> | Guida | Esito |
> | --- | --- |
> | [architettura-permessi-e-autorizzazioni](../../../guide/architettura-permessi-e-autorizzazioni.md) | **indietro**, ✅ **aggiornata il 2026-12-20**: §4.3 elencava i padri di indirizzi, contatti e conti bancari senza il reseller |
> | [soggetti-e-ruoli-anagrafici](../../../guide/soggetti-e-ruoli-anagrafici.md) | **indietro per assenza**, ✅ **aggiornata il 2026-12-20**: la lista dei reseller accanto a quelle di vettori e PSP. Resta da aggiornare, quando c'è la schermata, il «Nuovo» delle liste (§«Nasce con un verbo»): è comportamento del FE, nella richiesta |
> | [configurazione-liste](../../../guide/configurazione-liste.md) | **coerente**: la lista nasce col perimetro e senza bollino, come la guida chiede (§11.6) |
> | [generazione-cliente](../../../guide/generazione-cliente.md) | **coerente**: la regola della check non cambia, si aggiunge l'indirizzo della frase |
> | [uso-di-obsoleto](../../../guide/uso-di-obsoleto.md), [architettura-multi-face-auth](../../../guide/architettura-multi-face-auth.md), [gestione-commesse](../../../guide/gestione-commesse.md) | **coerenti** per assenza: la vista legge il ritiro e il perimetro che descrivono, senza cambiarli |

## 1. La decisione di modello che esiste

[fatturazione-attivita-progetto](fatturazione-attivita-progetto.md) §3.2 (archiviato): il reseller è
un **ruolo commerciale, non un cliente**. Il destinatario della fattura resta sempre il billing account; il reseller è
facoltativo e serve «come filtro e metadato commerciale (report, provvigioni, selezioni batch)»; la **distribuzione**
(il reseller destinatario della fattura) è esclusa dallo standard, da trattare come processo dedicato. Il legame
`resellers_billing_account` nasce il 2026-01-26 (`2d786a90a`).

## 2. Che cosa dice il catalogo (scratch `zeroerp_ruoli`, 2026-11-26 e 2026-11-27; riletto su scratch e dbdev il 2026-12-16)

* `anagrafiche.resellers`: una riga per ruolo `RE`; `codice` NOT NULL, unico, maiuscolo, bloccato dopo la nascita;
  nessuna riga in `config.sistema_codici`, nessun generatore. Il trigger vuoto `trgfn_resellers_normalize` è ritirato
  (`20261203-01`) e il COMMENT della tabella dice `RE` (`20261203-10`).
* `soggetto_ruolo_id` del reseller si può ancora cambiare: il lucchetto `trg_resellers_a03_lock_columns_upd` copre il
  solo `codice`. Le altre specializzazioni d'impresa lo bloccano dal 2026-11-27 (D-T8c-10,
  `E_SPECIALIZZAZIONE_SOGGETTO_IMMUTABILE`); `resellers` era stato rimandato a questo brief (§25.7 di quello).
* Il reseller acceso vuole il soggetto acceso (`trg_resellers_z10_guard_soggetto_acceso_ins_upd`, `E_RUOLO_SOGGETTO_SPENTO`),
  e `anagrafiche.vw_soggetti_ruoli_stato` dice se il ruolo `RE` è acceso. Nessuno dei due guarda il legame.
* Lo spegnimento: `trgfn_resellers_guard_attivo` (scritto a mano perché la FK del legame punta a `soggetti_ruoli`)
  rifiuta lo spegnimento finché esiste **un** legame, anche chiuso: un reseller che ha avuto clienti non si spegne.
* `anagrafiche.resellers_billing_account`: `reseller_soggetto_ruolo_id` → `soggetti_ruoli(id)`, non la riga del
  reseller: nessun controllo del tipo di ruolo, e un legame nuovo verso un reseller spento nasce. `valido_dal`,
  `valido_al` e la colonna generata `validita` non entrano in nessun vincolo: due reseller sullo stesso billing
  account negli stessi giorni sono ammessi. Nessuno storico. ⚠️ **La RLS è spenta**, senza policy (la prima stesura
  diceva «accesa», ed era sbagliata): la tabella è nel registro `dbops.rls_perimetro_debito`, in attesa della stessa
  decisione di `emittenti_fiscali_billing_account` (D-R-5).
* **I lettori.** `vendite.fn_build_fattura_key` prende il reseller del billing account con `ORDER BY rb.id LIMIT 1`,
  senza periodo: vale il legame più vecchio, anche chiuso. Il valore entra nella chiave: `fn_get_or_create_fattura_header`
  cerca la testata con `reseller_soggetto_ruolo_id IS NOT DISTINCT FROM` e lo scrive su `vendite.fatture`;
  `fn_applica_fondi_fattura` lo confronta allo stesso modo. Il reseller è quindi un elemento
  della chiave, ma a legami fermi **non separa** le fatture di un billing account: per ciascuno ne esce uno solo. Si
  legge dal billing account di fatturazione, cioè dal **padre** quando c'è: il legame del figlio non conta.
* **Il filtro del lotto non c'è più.** La §3.2 lo prevedeva (`p_reseller_soggetto_ruolo_id`); la firma di oggi di
  `vendite.fn_create_fatturazione_lotto` non ha un parametro reseller.
* **Chi scrive.** Nessun verbo DB; dal backend nessuno scrive né il reseller né il legame (lettura dei chiamanti, T8
  §25.4, 2026-11-26; riletto il 2026-12-16). L'app ha però `INSERT`, `UPDATE` e `DELETE` diretti su tutte e due le
  tabelle. Per la riga del reseller il pezzo comune c'è: `anagrafiche.fn_crea_specializzazione_ruolo`, su cui
  poggiano `fn_crea_fornitore`, `fn_crea_vettore` e `fn_crea_psp`.
* **Il precedente per la FK verso la specializzazione** c'è ed è montato: `emittenti_fiscali_billing_account` →
  `emittenti_fiscali(soggetto_ruolo_id)` ha il require differito e il block sul padre generati dall'automazione
  ATTIVO (guida `automazione-db` §4.2). Dopo l'apertura di questo brief se ne sono aggiunti due sui documenti, con
  esiti diversi: `vendite.ddt.vettore_soggetto_ruolo_id` → `vettori` con l'eccezione «è storia» (`20261126-70`), e
  `vendite.fatture.emittente_soggetto_ruolo_id` → `emittenti_fiscali` col block (T12, `20261128-12`).

## 3. Le voci (da T8c, 2026-11-26)

⚠️ Con D-R-0 e D-R-3 (2026-12-16) le proposte di S12b, S12c e S12d sono superate: vale ciò che dice §4.

| # | Il catalogo oggi | Natura | Proposta |
| --- | --- | --- | --- |
| S12a il codice | NOT NULL, nessun generatore | difetto | una riga in `sistema_codici`, come vettori, fornitori e PSP: il trigger `gen_codice` lo crea il seed, non si scrive a mano (D-R-1) |
| S12b il periodo del legame | in nessun vincolo | difetto | `EXCLUDE USING gist (billing_account_id WITH =, validita WITH &&)` |
| S12c il reseller della fattura | il legame più vecchio, senza periodo | difetto | il legame valido alla data (D-R-2) |
| S12d / S57d il ruolo del legame e il reseller spento | FK su `soggetti_ruoli` | difetto | FK verso `resellers(soggetto_ruolo_id)`; `trgfn_resellers_guard_attivo` si ritira (D-R-3) |
| S57e lo spegnimento | conta anche i legami chiusi | ✅ voluto | D-R-4 (2026-11-28): resta così. Manca il ritiro |
| S56a il soggetto del reseller | `soggetto_ruolo_id` modificabile | difetto | una riga in `automation_lock_columns`, codice comune `E_SPECIALIZZAZIONE_SOGGETTO_IMMUTABILE` (D-T8c-10, già decisa per le altre) |
| M6 il COMMENT «RES» | corretto | ✅ chiusa | `20261203-10` |

## 4. Le decisioni per Tid

* **D-R-0 — a che cosa serve oggi il reseller.** ✅ **Un billing account ha al massimo un reseller, per tutta la sua
  vita** (Tid, 2026-12-16). Due reseller vogliono due fatture; un cliente che passa a un altro reseller ha un **billing
  account nuovo**, con la sua istanza e il suo cliente, e il soggetto e il ruolo restano gli stessi. È la strada (a),
  più semplice. Conseguenze sul modello:
  * il reseller resta nella chiave della fattura, e le due fatture nascono già dai due billing account;
  * il periodo del legame non serve (S12b) e la data non si sceglie (S12c, D-R-2): il reseller è un attributo del
    billing account. L'ambito degli arrotondamenti resta giusto com'è;
  * il reseller lo scrive il verbo che crea il cliente e il billing account; non serve un verbo a parte sul legame
    (⚠️ ma D-R-7 ne chiede uno per darlo dopo la nascita: §4-ter, punto 3);
  * **padre e figlio hanno lo stesso reseller**: la fattura va al padre e prende il suo. Serve un guard, come quello
    dell'emittente sull'albero (`trgfn_billing_account_guard_albero_emittente`);
  * il passaggio di reseller è una chiusura e una nascita: contratti e ordini restano sul billing account vecchio, e
    quelli in corso si rifanno sul nuovo. La disdetta ha la funzione DB e non ancora l'interfaccia
    ([clienti-temi-aperti](../../work-in-progress/clienti-temi-aperti.md) §1);
  * nessuna regola di oggi lo impedisce **in sequenza** (il cliente chiuso libera la chiave dal giorno dopo)
    (⚠️ ma il billing account nuovo resta fuori dalla famiglia del vecchio: D-R-8, §4-ter). Due
    reseller **insieme** sono D-R-6.

  La domanda com'era, con le strade scartate: il modello del 2026-01 lo voleva filtro del lotto e metadato; oggi
  il filtro non c'è e il reseller divide le fatture di uno stesso billing account. (a) Resta nella chiave della
  fattura, e il legame va scritto da qualcuno: un verbo DB e la sua interfaccia (richiesta al BE); (b) resta nella
  chiave, il legame si scrive solo da migrazione o a mano, e lo si dichiara; (c) esce dalla chiave e resta un
  metadato della fattura (cambio di modello sulla fattura: lo si scrive nella guida). Proposta: da decidere da Tid,
  è la domanda che dice se le altre valgono la spesa.
* **D-R-1 — il prefisso del codice.** Le righe di `anagrafiche` in `sistema_codici` non hanno una forma comune
  (`SGT-`, `VET-`, `IFO-`, `PSP-`, `BAC/`, `FORN`, tutte a 7 cifre). ✅ `RES-` + 7 cifre, generato dal database (Tid, 2026-12-16).
* **D-R-2 — a quale data il legame vale per la fattura.** ⚠️ **Superata da D-R-0**: col reseller unico sul billing
  account non c'è una data da scegliere. La proposta di prima: la competenza dell'attività fatturata. ⚠️ Con il
  reseller nella chiave, un lotto che prende attività di due periodi con due reseller produce due fatture dello
  stesso billing account: è la conseguenza da accettare o da evitare con D-R-0 (c).
  ⚠️ Seconda conseguenza (2026-12-16): l'ambito degli arrotondamenti (`vendite.fatture_arrotondamenti_scope`) non porta
  il reseller **perché** oggi lo determina il billing account, come scrive
  `db/pgtap/vendite/test-chiave-fattura-tre-specchi-v1.sql`. Col legame alla data non è più vero, e quel test resterebbe
  verde: il giro decide se il reseller entra nell'ambito o se le due fatture condividono il saldo.
* **D-R-3 — la FK verso `resellers(soggetto_ruolo_id)`.** ✅ Decisa (Tid, 2026-12-16): una colonna nullable
  `reseller_soggetto_ruolo_id` su `anagrafiche.billing_account` con questa FK, e il ritiro di
  `resellers_billing_account` (censimento in §4-bis). Il reseller che
  smette di lavorare si **ritira con una data** (`obsoleto_dal` su `resellers`): da quel giorno nessun billing account
  nuovo lo prende, e quelli che ha vanno avanti con le loro fatture. Anche `vendite.fatture.reseller_soggetto_ruolo_id`
  punta a `resellers`, **col block**, come l'emittente: un reseller nominato da un billing account o da una fattura non
  si spegne, si ritira. Scartata: tenere la tabella con `UNIQUE (billing_account_id)`. La proposta di prima: sì; tipo, esistenza e «attivo» dall'automazione.
  `vendite.fatture.reseller_soggetto_ruolo_id` punta anch'essa a `soggetti_ruoli`. ⚠️ T12 ha deciso le sole colonne
  dell'**emittente** (D-T12-0, 2026-11-29): questa resta da decidere qui. Proposta: FK verso `resellers`; col block,
  come l'emittente, se il reseller prende il ritiro; con l'eccezione «è storia», come il vettore del DDT, se non lo
  prende, altrimenti un reseller con una fattura non avrebbe modo di uscire dall'uso.
* **D-R-4 — un legame chiuso ferma lo spegnimento?** ✅ **Sì** (Tid, 2026-11-28, D-BV-0 **A** di
  [brief-db-block-attivo-e-validita](brief-db-block-attivo-e-validita.md) §4.6): il BLOCK conta ogni figlia, anche scaduta, perché `attivo` dice se
  una cosa esiste e la storia la nomina. Con la FK di D-R-3 il block dell'automazione conta tutti i legami, come fa
  oggi il guard a mano `trgfn_resellers_guard_attivo`: nessun guard sul periodo. ⚠️ La proposta di prima («contano i
  legami validi oggi o dopo») è scartata. Il reseller che non lavora più si ritira con
  `obsoleto_dal` (D-R-3, 2026-12-16; la ricetta è nella guida «uso di obsoleto»). I precedenti sono il conto bancario e
  l'emittente (2026-11-29). ⚠️ Corretto il 2026-12-16: il codice
  `E_RESELLER_DISATTIVAZIONE_BLOCCATA` non si riscrive, si **ritira** col guard a mano, l'unico che lo solleva. Con
  `obsoleto_dal` sulla tabella il block generato risponde `E_ATTIVO_BLOCK_SI_RITIRA`, che dice già di usare la data.
* **D-R-5 — il perimetro del legame per emittente** (la domanda aperta di `sviluppo-multi-face-da-completare`):
  entra qui solo se D-R-0 è (a). ⚠️ **Superata** da D-R-3: il reseller sta sul billing account, che ha già il suo
  perimetro. Nel giro la riga del legame esce da `dbops.rls_perimetro_debito`.
  ⚠️ **Completata il 2026-12-19** (D-R-10 … D-R-15, §7): il billing account ha il perimetro, l'anagrafica dei reseller no;
  il reseller prende le sue aziende col collegamento ruolo–azienda.
* **D-R-6 — due reseller insieme, per lo stesso soggetto, servizio e azienda?** ✅ **No** (Tid, 2026-12-16). Oggi il secondo cliente manuale è un
  doppione (`E_CLIENTE_STESSA_CHIAVE`), e un punto di fornitura ha un cliente alla volta: la chiave
  resta com'è. Il sì, scartato, avrebbe aggiunto il reseller alla chiave del cliente manuale (nota `_chiave-unica-cliente`): cambio di modello.
* **D-R-7 — un billing account nato senza reseller può riceverlo dopo?** ✅ (Tid, 2026-12-16) **Sì finché non ha documenti**, poi
  **no**, e si apre un billing account nuovo: la regola dell'azienda del billing account (`fn_ba_ha_storia_emittente`).

## 4-bis. Garanzie ritirate e censimento (2026-12-16)

Si ritira la tabella `resellers_billing_account`. Che cosa garantiva: quasi niente, la sola coerenza delle due date.

| Lettore | Esito |
| --- | --- |
| `vendite.fn_build_fattura_key` | si adegua: legge la colonna dal billing account di fatturazione |
| `anagrafiche.trgfn_resellers_guard_attivo` | si ritira col suo trigger: lo sostituisce il block generato dalla FK |
| `vendite.fn_get_or_create_fattura_header`, `vendite.fn_applica_fondi_fattura` | non ne dipendono: leggono il reseller dalla chiave e dalla fattura |
| `db/pgtap/vendite/test-vw-dash-competenza-gruppi-cliente-v1.sql` | la nomina solo in un commento, da correggere |
| seed `dbops/rls_perimetro_debito.csv` | la riga del legame si toglie |
| `anagrafiche.vw_soggetti_ruoli_stato` | si adegua: per i reseller ha `NULL::date` al posto di `obsoleto_dal`, e un reseller ritirato resterebbe «utilizzabile» |
| `dbops.rls_perimetro_debito`, la riga sul DB | togliere la riga dal CSV non la cancella: serve il changeSet di `DELETE` (precedente `20261210-59`) |
| [sviluppo-multi-face-da-completare](../../work-in-progress/sviluppo-multi-face-da-completare.md), tabella del debito RLS e nota sotto | nomina la tabella due volte: si toglie |
| backend | nessun lettore; `E_RESELLER_DISATTIVAZIONE_BLOCCATA` sta nei due file dei codici d'errore, da riallineare: il codice si ritira |

Nessuna vista e nessuna FK poggia sulla tabella. Fatto datato: il 2026-12-16 la tabella, `resellers` e il reseller
delle fatture sono vuoti su scratch e su dbdev. La migrazione porta comunque le righe che trova, e si ferma se un
billing account ha più di un reseller: non ne sceglie uno da sola. Si ferma anche negli altri casi che la tabella di
oggi ammette e il modello nuovo no: il ruolo nominato non ha una riga in `resellers` (la FK non nascerebbe), il reseller
è spento, il legame è chiuso, padre e figlio hanno reseller diversi. Il riporto va **prima** dei guard nuovi: quello di
D-R-7 rifiuterebbe la scrittura su un billing account con documenti.

## 4-ter. La verifica critica (2026-12-16)

Riletto il brief contro il catalogo dello scratch. Il modello di D-R-0 e D-R-3 regge; due punti erano domande per Tid, decise lo stesso giorno, tre
sono buchi del piano, già riportati nel §5.

* **D-R-8 — un solo conto padre per cliente e azienda: anche con due reseller?** ✅ **Sì, la regola resta com'è** (Tid,
  2026-12-16): una famiglia ha un reseller solo, e il billing account nuovo, con un altro reseller, **non entra in una
  famiglia**: nasce senza padre. `anagrafiche.fn_check_ba_padre` (`E_PARENT_SECONDO_PADRE`, S28, 2026-11-26) non si
  modifica: giudica solo chi prende un padre. Basta il guard «padre e figlio hanno lo stesso reseller».
  Conseguenza, da scrivere nella guida: finché la famiglia di prima ha figli, le forniture dell'altro reseller non si
  aggregano fra loro, e ogni billing account ha la sua fattura. Scartata: un padre per cliente, azienda e reseller.
* **D-R-9 — un figlio nuovo sotto un padre il cui reseller è ritirato.** ✅ **No, per conseguenza di D-R-8** (2026-12-16):
  un billing account nuovo non prende un reseller ritirato (D-R-3), quindi non può avere il reseller della famiglia e ne
  resta fuori: nasce senza padre, senza reseller o con un altro. La famiglia di un reseller ritirato va avanti con chi
  c'è e non cresce. Il guard del ritirato si monta **senza** esenzione. Scartata: l'esenzione su `parent_account_id`.
* **3. Il reseller dato dopo (D-R-7) non ha chi lo scriva.** `fn_update_cliente` sul billing account scrive solo la
  categoria, e il §5 prevedeva il reseller alla sola creazione. Serve un verbo, che scriva **padre e figli in una sola
  istruzione**: uno alla volta, il guard dell'albero rifiuterebbe già il primo.
* **4. Il figlio creato senza indicare il reseller.** La regola da costruire: il verbo lo prende dal padre; un reseller
  diverso da quello del padre è rifiutato dal guard, e quello ritirato del padre pure (D-R-9).
* **5. Quali documenti contano per D-R-7.** `fn_ba_ha_storia_emittente` conta fattura, DDT, ordine, commessa e reso, anche
  in bozza. **Non** conta preventivo, offerta e contratto: con un contratto firmato e nessun ordine il reseller si cambia
  ancora. È la stessa regola dell'azienda, scelta con D-R-7: qui la si dichiara, e va detta nella guida.

## 5. Il piano (dopo le decisioni)

* [x] Le voci tolte da T8c e raccolte qui (Tid, 2026-11-27)
* [x] D-R-4 (Tid, 2026-11-28)
* [x] M6 e il ritiro di `trgfn_resellers_normalize`, chiusi dal brief di revisione (2026-12-03)
* [x] Rilettura sul catalogo (sessione DB, 2026-12-16)
* [x] D-R-0: un reseller per billing account (Tid, 2026-12-16); supera D-R-2 e D-R-5
* [x] D-R-6: no; D-R-7: sì finché non ha documenti (Tid, 2026-12-16)
* [x] D-R-1: `RES-`; D-R-3: la colonna sul billing account e il ritiro a data (Tid, 2026-12-16)
* [x] Verifica critica del brief sul catalogo (sessione DB, 2026-12-16, §4-ter)
* [x] D-R-8: la regola del padre unico resta; D-R-9: il figlio nuovo non nasce sotto un reseller ritirato (2026-12-16)
* [x] Prima del giro: guide coinvolte lette, con l'esito in testata (sessione DB, 2026-12-18)
* [x] Via di Tid e range dei changeSet: dal `20261218-01` (Tid, 2026-12-18); occupati `-01` … `-20`
* [x] pgTAP rosso, costruito (sessione DB, 2026-12-18; §6.2): due billing account con due reseller danno due fatture; padre e figlio con reseller diversi
  rifiutati; il reseller aggiunto prima e dopo il primo documento; il ritirato rifiutato sul nuovo e accettato sul
  vecchio; il figlio nuovo sotto un padre col reseller ritirato, rifiutato (D-R-9); lo stesso cliente con un altro reseller:
  senza padre nasce, sotto la famiglia di prima no (D-R-8); il reseller dato a un albero intero; lo spegnimento rifiutato (`E_ATTIVO_BLOCK_SI_RITIRA`); il codice generato; il soggetto del reseller che non cambia
* [x] (2026-12-18) `resellers`: `obsoleto_dal`, anche in `vw_soggetti_ruoli_stato`; il codice generato (`sistema_codici`), il lucchetto di `soggetto_ruolo_id` (S56a)
* [x] (2026-12-18) `billing_account.reseller_soggetto_ruolo_id`: la FK, il guard del ritirato, il guard «non cambia dopo il primo
  documento» (D-R-7), il guard padre e figlio; `fn_check_ba_padre` non si tocca (D-R-8)
* [x] (2026-12-18) La FK di `vendite.fatture.reseller_soggetto_ruolo_id` verso `resellers`
* [x] (2026-12-18) `fn_build_fattura_key` legge la colonna; i verbi che creano cliente e billing account prendono il reseller (dal padre, se
  non indicato); un verbo lo dà dopo, sull'albero intero (§4-ter, punto 3); un verbo crea il reseller, su `fn_crea_specializzazione_ruolo`
* [x] (2026-12-18) Il ritiro di `resellers_billing_account` e di `trgfn_resellers_guard_attivo` (§4-bis), messaggi d'errore compresi
* [x] Prova sullo scratch con `scripts/prova_changeset.py` (2026-12-18; §6.2)
* [x] (2026-12-18; §6.3) Pagine `manual/` di `resellers`, `billing_account` e `fn_build_fattura_key` (quelle degli oggetti ritirati si cancellano); le guide `soggetti-e-ruoli-anagrafici`, `generazione-cliente`, `uso-di-obsoleto` e `fatturazione` (esiti in testata)
* [x] Apply e pgTAP verdi (Tid), doc auto-generata rigenerata, commit (2026-12-19)
* [x] (2026-12-21; §6.6) La richiesta al BE: il reseller alla creazione del cliente e dopo, finché non ci sono documenti, la gestione dei reseller e il loro ritiro

## 6. Il giro (sessione DB, 2026-12-18)

### 6.1 Che cosa c'è

| ChangeSet | Fase | Che cosa |
| --- | --- | --- |
| `20261218-01` | `00_schema` | `resellers.obsoleto_dal`, e il COMMENT della tabella riscritto al presente |
| `20261218-02` | `00_schema` | `billing_account.reseller_soggetto_ruolo_id`, nullable, con la FK verso `resellers(soggetto_ruolo_id)` (D-R-3) |
| `20261218-03` | `00_schema` | il riporto dal legame: si ferma, con l'elenco, nei cinque casi del §4-bis; poi scrive la colonna |
| `20261218-04` | `00_schema` | la FK di `vendite.fatture.reseller_soggetto_ruolo_id` passa a `resellers` (`NOT VALID`, poi `VALIDATE`) |
| `20261218-05` | `80_data` | il `DROP` di `resellers_billing_account`, con una preCondition che conta i legami non riportati |
| `20261218-06` | `20_code` | il ritiro di `trgfn_resellers_guard_attivo` e del suo trigger |
| `20261218-07` | `20_code` | `fn_build_fattura_key` legge il reseller dal billing account di fatturazione |
| `20261218-08` | `20_code` | `vw_soggetti_ruoli_stato` prende `obsoleto_dal` del reseller |
| `20261218-09` | `20_code` | `a01`: il figlio nato senza reseller prende quello del padre (`fn_reseller_del_billing_account`, DEFINER) |
| `20261218-10` | `20_code` | `z95`: padre e figli con lo stesso reseller, nei due versi (`fn_guard_albero_ba_reseller`, `E_ALBERO_RESELLER_MISTO`) |
| `20261218-11` | `20_code` | `a05`: col primo documento il reseller non cambia (`fn_check_ba_reseller_modificabile`, `E_BA_RESELLER_CON_STORIA`) |
| `20261218-12` | `20_code` | `a10`: il guard generico del ritirato, senza esenzione (D-R-9) |
| `20261218-13` | `20_code` | `fn_crea_billing_account` ammette `reseller_soggetto_ruolo_id` fra i campi |
| `20261218-14` | `20_code` | il verbo `fn_assegna_reseller_billing_account`: la famiglia intera in un'istruzione (§4-ter, punto 3) |
| `20261218-15` | `20_code` | la madre `fn_crea_reseller`, su `fn_crea_specializzazione_ruolo` |
| `20261218-17` | `80_data` | `setval` della sequenza del codice, sul massimo `RES-` presente |
| `20261218-18` | `80_data` | il `DELETE` della riga del legame da `dbops.rls_perimetro_debito` |
| `20261218-19` | `20_code` | (verifica del 2026-12-19, Tid) `fn_codice_reseller_o_nessuno` torna INVOKER: legge `resellers`, senza RLS, e la chiama solo un guard già DEFINER. `RESET search_path`, `EXECUTE` a PUBLIC (§11.8), COMMENT riscritto |

I seed: `sistema_codici` (riga 21, `RES-`, D-R-1), `automation_lock_columns` (`soggetto_ruolo_id`, S56a),
`codici_errore` e `messaggi_errore` (due codici nuovi, `E_RESELLER_DISATTIVAZIONE_BLOCCATA` ritirato, la nota del
lucchetto estesa ai reseller), `fk_index_policy` (le due FK `CON_INDICE`, indici parziali sui non nulli),
`rls_perimetro_debito` (la riga del legame tolta). I numeri `-16` e `-20` non servono e sono liberi.

Le scelte prese nel giro, senza cambio di modello:

* **Il reseller dal padre sta in un trigger `a01`, non nei verbi.** L'app ha `INSERT` e `UPDATE` diretti sul billing
  account: una regola nei soli verbi la salterebbe. Lo stesso vale per i tre guard.
* **Il `DROP` sta in `80_data`.** `80_data/20261009-55` pretende la tabella (preCondition `HALT` e un `ALTER` senza
  `IF EXISTS`): in `00_schema` il migrate da zero si fermerebbe lì (§11.14).
* **`fn_crea_cliente` non cambia.** Passa `p_billing_account` a `fn_crea_billing_account`: basta l'elenco dei campi.
* **Il verbo è INVOKER.** I permessi sono quelli dell'app sul billing account; la regola la dicono i guard.

### 6.2 La prova (scratch `zeroerp_ruoli`, 2026-12-18)

`scripts/prova_changeset.py` sui diciassette changeSet, coi seed simulati (uno YAML nello scratchpad, generato dai CSV
dopo l'ultima modifica) e col giro delle automazioni in coda (`90_end/ci_apply/20250627-31`):

* l'estratto gira per intero, e il catalogo è identico prima e dopo;
* `anagrafiche/test-reseller-billing-account-v1.sql`: **20/20**. Senza il giro si interrompe (la colonna non c'è).
  Col mutante senza il guard dell'albero cadono i casi 6, 8, 9 e 10. Il caso 13 prova che la chiave porta il reseller
  del billing account: due billing account hanno già chiavi diverse per `billing_account_id`;
* 28 pgTAP vicini (chi nomina gli oggetti toccati, i test del billing account e dell'albero, i presidi del lucchetto e
  dell'immutabilità): nessun rosso nuovo, salvo `dbops/test-definer-senza-public-v1` 1. Lo chiude il loop dei grant
  (`90_end/ci_apply/20260205-41`), che toglie PUBLIC alle DEFINER nuove: con quello in coda è 5/5. È una finestra di
  dev, non un difetto;
* rossi preesistenti, uguali senza e con il giro: `anagrafiche/test-billing-account-guard-cf-confrontabile-v1` (1) e
  `anagrafiche/test-soggetto-da-verificare-v1` (3).

⚠️ La prova non vede le preCondition: quella del `-05` letta sullo scratch fallisce perché la colonna nasce col `-02`.
Sul database che la incontra viene letta dopo. ⚠️ I casi 3 e 20 (lucchetto e block dell'attivo) esistono solo dopo
`ci_apply`.

I guardrail sui file del giro: `forme_changeset` aveva trovato i `%TYPE` persi nelle firme del `-07` e del `-13` (presi
dal vivo, che li scioglie), ri-ancorati. Poi tutti verdi: `comment_al_presente`, `sql_letterali`,
`timestamp_senza_fuso`, `ddl_su_trigger_automazione`, `precondition_seed`, `run_on_change`, `grant_ruolo_batch`,
`pgtap_preambolo`, `pgtap_testo_catalogo`, `v1_congelato`.

### 6.3 La documentazione

* Pagine `manual/`: `resellers` riscritta; aggiornate `billing_account`, `fn_crea_billing_account`,
  `fn_ba_ha_storia_emittente`, `trgfn_resellers_guard_ruolo_reseller` (anagrafiche), `fatture` e
  `fn_build_fattura_key` (vendite); nuove `fn_crea_reseller`, `fn_assegna_reseller_billing_account`,
  `fn_guard_albero_ba_reseller`, `fn_check_ba_reseller_modificabile`; cancellate `resellers_billing_account` e
  `trgfn_resellers_guard_attivo`.
* Le quattro guide della testata, con gli esiti; [sviluppo-multi-face-da-completare](../../work-in-progress/sviluppo-multi-face-da-completare.md)
  (la tabella esce dal debito RLS); `PROJECT_CONTEXT.md`.
* Il presidio `dbops/test-immutabilita-parla-per-prima-v1` ha il guard `a05` nel suo elenco chiuso; il commento di
  `vendite/test-vw-dash-competenza-gruppi-cliente-v1` non nomina più la tabella.
* La doc auto-generata è rigenerata da Tid dopo l'apply (2026-12-19).

### 6.4 Per Tid

1. Migrate, poi `ci_apply`: monta il lucchetto di `soggetto_ruolo_id`, il block dell'attivo dalla FK verso
   `resellers` e toglie PUBLIC alle DEFINER nuove.
2. pgTAP: `anagrafiche/test-reseller-billing-account-v1.sql`, `dbops/test-immutabilita-parla-per-prima-v1.sql`,
   `dbops/test-definer-senza-public-v1.sql`, e la suite.
3. La doc auto-generata, poi il commit.
4. (2026-12-19) Il `-19` su dbdev: la funzione diventa INVOKER senza `search_path` e con `EXECUTE` a PUBLIC.
   Provato sullo scratch: `anagrafiche/test-reseller-billing-account-v1.sql` 20/20,
   `dbops/test-definer-senza-public-v1.sql` 5/5; il rollback rimette DEFINER, `search_path` e il COMMENT di prima.
5. (2026-12-19) `anagrafiche/test-reseller-billing-account-v1.sql` era rosso su dbdev (0/20, interrotto alla
   fixture): dbdev ha per il ruolo `RE` un indirizzo obbligatorio (`CON`), configurazione scritta dall'app e
   assente dallo scratch, e la madre senza indirizzi era rifiutata al commit. Il test fissa ora vuoto il
   requisito degli indirizzi del reseller, come `test-crea-vettore-psp-v1` fa col vettore: 20/20 sul runner.
6. ✅ (2026-12-19) Tid: `-19` applicato su dbdev, pgTAP verdi, doc auto-generata rigenerata; il commit del giro.

### 6.5 La richiesta al BE (dopo l'apply del giro 2)

Riscritta il 2026-12-19 col giro 2 (§7.6): vale per lo stato dopo i due giri, e sostituisce la versione del giro 1,
che nominava `reseller_soggetto_ruolo_id`. Il DB cambia per primo: il BE non legge il reseller da nessuna parte
(censito in lettura il 2026-12-19: `backend/` e `frontend/` nominano il reseller solo nei due file dei codici e in un
commento di `backend/apps/vendite/services/fattura_document_context_builder.py`), e i codici ritirati il DB non li
solleva più.

1. ⚠️ *Uscito dalla richiesta con D-R-29 (Tid, 2026-12-19): il reseller si dà solo dopo la nascita, col punto 2.*
   ~~**Il reseller alla creazione.** `fn_crea_cliente` accetta `reseller_id` nel billing account
   (`p_billing_account`), facoltativo: l'id della riga di `anagrafiche.resellers`. Sotto un padre, assente, è
   quello del padre; diverso, è rifiutato. Dev'essere un reseller dell'azienda del billing account
   (`E_BA_RESELLER_ALTRA_AZIENDA`, al COMMIT).~~ Il form di creazione del cliente non chiede il reseller. Il DB
   lo accetta ancora (D-R-30): il BE semplicemente non lo manda. Un figlio
   nato sotto un padre col reseller lo prende da sé (il trigger del DB): non serve niente dal BE.
2. **Il reseller dopo.** `anagrafiche.fn_assegna_reseller_billing_account(p_billing_account_id, p_reseller_id)`,
   `NULL` lo toglie: cambia la famiglia intera e restituisce quanti billing account ha cambiato (0 se avevano già
   quel reseller). Il pulsante legge `anagrafiche.fn_check_ba_reseller_modificabile(billing_account)`: motivi
   vuoti, si può.
3. **Il picker del reseller.** `anagrafiche.fn_resellers_proponibili(p_billing_account_id)` → `(reseller_id,
   codice, descrizione)`: i reseller dell'azienda del billing account, accesi e non ritirati. Non più i ruoli di
   `vw_soggetti_ruoli_stato`: il ruolo RE ha una riga per azienda.
4. **I reseller.** Una riga per azienda: lo stesso soggetto, creato reseller dall'operatore di A e da quello di B,
   ha due righe con due codici. La nascita da `anagrafiche.fn_crea_reseller(soggetto, campi, contatto,
   indirizzi)` (campi: `descrizione`, `codice` facoltativo), per l'azienda di lavoro di chi agisce: senza,
   `E_EMITTENTE_NON_RISOLTO`; la seconda riga per la stessa azienda esce dal vincolo
   `uq_resellers_ruolo_emittente` (al posto di `uq_resellers_ruolo`), da tradurre per nome. Il ritiro scrivendo
   `resellers.obsoleto_dal`; lo spegnimento di un reseller nominato è rifiutato (`E_ATTIVO_BLOCK_SI_RITIRA`).
   `anagrafiche.resellers` è sotto RLS: la lista dei reseller mostra quelli delle aziende del perimetro; l'azienda
   della riga (`emittente_soggetto_ruolo_id`) è in sola lettura (`E_COLONNA_NON_MODIFICABILE`).
5. **I codici d'errore.** Nuovi `E_ALBERO_RESELLER_MISTO` (`DATO_ERRATO`, campo `reseller_id`),
   `E_BA_RESELLER_CON_STORIA` (`CONFLITTO_STATO`, motivo `BA_CON_STORIA`) ed `E_BA_RESELLER_ALTRA_AZIENDA`
   (`DATO_ERRATO`, campo `reseller_id`); ritirato `E_RESELLER_DISATTIVAZIONE_BLOCCATA`. File da riallineare:
   `backend/apps/core/services/error_messages_fallback.py` e `backend/apps/core/services/error_policies_generated.py`.
6. **Le colonne.** `anagrafiche.billing_account.reseller_soggetto_ruolo_id` e
   `vendite.fatture.reseller_soggetto_ruolo_id` non ci sono più: al loro posto `reseller_id`. La chiave della
   fattura (`vendite.fn_build_fattura_key`) porta `reseller_id`.

### 6.6 Il giro BE/FE (sessione BE/FE, `dev/backend-tid`, 2026-12-19)

> **Guide verificate** (`scripts/guide_coinvolte.py --oggetti`, sulle funzioni e le colonne che il giro legge, 2026-12-19): le dieci guide e la nota `_emittente-del-billing-account` del giro 2, nessun orfano. [generazione-cliente](../../../guide/generazione-cliente.md) **coerente**: «si dà alla nascita, o dopo finché non ci sono documenti» resta vera con D-R-30; il form usa la seconda strada (D-R-29), e la guida non parla del form. Le altre parlano di tabelle che il giro non scrive: **coerenti** per assenza.

#### 6.6.1 Che cosa è fatto

| Punto | Che cosa | Dove |
| --- | --- | --- |
| 5 | Policy rigenerate (`genera_error_policies`: tre codici nuovi, il ritirato fra `CODICI_RITIRATI`); i tre ripieghi nuovi, tolto quello del ritirato | `backend/apps/core/services/error_policies_generated.py`, `error_messages_fallback.py` |
| 6 | Nessuno leggeva le colonne vecchie. Il commento della fattura riscritto: `agente_denominazione` non è il reseller, e stamparlo è una scelta aperta (§6.6.4) | `backend/apps/vendite/services/fattura_document_context_builder.py` |
| 2, 3 | Il dettaglio del cliente porta il reseller del billing account (`ba_reseller_id`, `_codice`, `_descrizione`, `_obsoleto_dal`) e la capability `can_cambia_reseller` (+ `_reason`, `_reason_key`, `_dettaglio`) dal BB `sql_lateral_primo_motivo` su `fn_check_ba_reseller_modificabile`. Due endpoint: `GET clienti/<id>/reseller/lookup/` (envelope `results`, da `fn_resellers_proponibili`) e `POST clienti/<id>/reseller/` (`{"reseller_id": n | null}`, `Idempotency-Key` obbligatoria, risponde `billing_account_aggiornati`) | `backend/apps/anagrafiche/db/clienti_repository.py`, `services/clienti_service.py`, `api/views_clienti.py`, `api/urls.py`; doc [api_clienti](../../../backend/anagrafiche/manual/api_clienti.md) |
| 2, 3 | Il drawer del cliente, in modifica: la sezione «Reseller» col reseller e il ritiro; «Cambia» nascosto in sola lettura, spento col motivo del DB; il dialog sceglie fra i proposti o toglie, e il drawer rilegge il dettaglio senza ripopolare il form | `frontend/src/anagrafiche/components/ClienteDrawer.vue`, `ResellerClienteDialog.vue` (nuovo), `api/anagrafiche.js`, locale `it`/`en` |

Prove: `test_clienti_service` (8 casi del reseller) e `test_clienti_api` (4), 60 verdi; `tests/db/test_cliente_reseller_db.py` (nuovo, E2E sul DB, 2 verdi: il cliente nuovo senza reseller e col verbo acceso; proposti, assegna, riassegna a 0, togli); `test_error_policies_classi` e la divergenza col DB, 19 verdi; vitest `ResellerClienteDialog.spec` (6, nuovo) e `ClienteDrawer.spec` (14, due nuovi); `npm run guards`, eslint, ruff e baseline mypy puliti.

**Dalla `/verifica` del 2026-12-19:** la POST del reseller chiedeva `add` sul cliente (il default del verbo HTTP): ora `post_accesso = "change"`, come il PATCH del dettaglio (`test_reseller_post_chiede_modifica`); il repository usa il BB `fetchone_scalar` al posto della sua copia; il dialog non dice più «l'azienda non ha reseller in uso» quando la lettura dei proposti fallisce (test 6 dello spec).

#### 6.6.2 La richiesta al team DB

1. **Il punto 4 non comincia senza il DB.** Il BE fa la lista, la nascita e il dettaglio dei reseller col BB delle specializzazioni (`SorgenteSpecializzazione`, come vettore e PSP), che vuole tre cose che oggi per il reseller non ci sono:
   - **una vista di dettaglio**, `anagrafiche.vw_resellers_dettaglio` sul modello di `vw_vettori_dettaglio`: le colonne comuni delle specializzazioni (id, soggetto e sua denominazione, codice, descrizione, `attivo`), più `obsoleto_dal` e l'azienda della riga (`emittente_soggetto_ruolo_id` con la sua denominazione, display field), sotto la RLS della tabella;
   - **la lista** `anagrafiche.resellers` nel seed `ui/lista_definizione.csv` e `ui/lista_colonna.csv`, come `anagrafiche.vettori`;
   - **il modello di permesso** `anagrafiche,reseller` in `config/area_model_overrides.csv`, e le sue relazioni verso `contatto`, `conto_bancario` e `indirizzo` in `config/area_model_relations.csv`, come il vettore e il fornitore. Senza, le view del reseller non hanno un `model_permission` da dichiarare.
2. **La `reason_key` della check del reseller.** `fn_check_ba_reseller_modificabile` emette `codice`, `reason`, `dettaglio` e `valori`, ma non `reason_key` (linee-guida-sql §12.5.1): il FE oggi mostra nel tooltip del pulsante spento il codice macchina `BA_CON_STORIA` (il ripiego di `componiBloccoMotivo` senza chiave). Proposta: `anagrafiche.clienti.reseller_blocco.ba_con_storia`, col `dettaglio` com'è (`codice`, `n_documenti`); la chiave è già nelle due lingue del FE, e il BE la passa così com'è (`can_cambia_reseller_reason_key`).

Chi cambia per primo: il DB, in tutti e due i punti. Il BE oggi non legge niente di ciò che si aggiunge.

#### 6.6.3 Per il punto 4, dopo il DB

`SPECIALIZZAZIONE_UPDATE_ALLOWED` è una whitelist rigida (`descrizione`, `attivo`): il reseller si ritira scrivendo `obsoleto_dal`, che quella whitelist rifiuta. Il BB va esteso con le colonne in più **per sorgente** (come le colonne extra della vista del PSP): è una modifica del building block, da dichiarare a Tid prima di farla. La seconda riga per la stessa azienda (`uq_resellers_ruolo_emittente`) va tradotta per nome del vincolo.

#### 6.6.4 Per Tid

* **D-R-31: la stampa per ora non mostra il reseller** (Tid, 2026-12-19). La fattura porta `reseller_id` dal 2026-12-19, ma il modello di stampa non lo nomina, e non si aggiunge. `agente_denominazione` del contesto di stampa resta vuoto: è un'altra cosa (l'agente), e nessuno la proietta. Se un giorno servirà, è un lavoro del modello di stampa, fuori da questo brief.
  La domanda com'era: la fattura stampata mostra il reseller?

#### 6.6.5 Il giro DB della richiesta (sessione DB, 2026-12-20)

Risponde ai due punti di §6.6.2, con la stessa forma di vettore e PSP. Numeri `20261219-24` e `-25`, gli ultimi due
del range di §7.6.

| Pezzo | Che cosa | Dove |
| --- | --- | --- |
| La vista | `anagrafiche.vw_resellers_dettaglio`, `security_invoker`, solo `SELECT` all'app: le colonne di `vw_vettori_dettaglio`, più `obsoleto_dal`, `emittente_soggetto_ruolo_id` ed `emittente_ragione_sociale` | `20_code/anagrafiche/20261219-24` |
| La `reason_key` | `fn_check_ba_reseller_modificabile`: il motivo `BA_CON_STORIA` porta `anagrafiche.clienti.reseller_blocco.ba_con_storia`, la chiave che il FE ha già; il `dettaglio` dà `codice` e `n_documenti`, i suoi segnaposto. Corpo e attributi dal vivo (uguali su scratch e dbdev), testata ri-ancorata con `%TYPE` | `20_code/anagrafiche/20261219-25` |
| La lista | `ui.lista_definizione` 128 `anagrafiche.resellers` sulla vista, col perimetro e **senza** il bollino «multi-emittente»; `ui.lista_colonna` 1285 … 1296 (codice, ragione sociale, id fiscale, descrizione, azienda, attivo, ritirato dal, creazione, azioni; in «extra» codice fiscale, partita IVA, aggiornamento); `ui.lista_preset` 128 `resellers_default`, per ragione sociale, con la sua composizione in `ui.lista_preset_colonna` (le nove colonne a video, il codice fissato; `data_update` dichiarata spenta) | `80_data/sql/ui/` |
| Il modello di permesso | `anagrafiche,reseller` in `config/area_model_overrides.csv` (Anagrafiche, non riservato), e le tre relazioni verso `contatto`, `conto_bancario`, `indirizzo` | `80_data/sql/config/` |

Le scelte, senza cambio di modello:

* **Il bollino «multi-emittente» resta spento.** La guida delle liste (§11.6) lo accende quando la colonna dell'azienda
  è collaudata a video: fino ad allora chi vede più aziende sceglie quella su cui lavorare. La colonna c'è già
  (`emittente_ragione_sociale`, il campo che `dbops.vw_liste_multi_emittente_non_certificate` cerca): accenderlo è
  una riga del CSV, dopo il giro a video.
* **Il catalogo prende il reseller prima delle porte del BE.** Per una finestra il modello è a catalogo e nessuna rotta
  lo chiede ancora (guida dei permessi §4.3, «un override che mente»). La chiude il punto 4 del BE; il DB va per
  primo, come il §6.6.2 chiede.
* **Le intestazioni hanno le loro chiavi.** `anagrafiche.resellers.col_*` per nove colonne; `common.col_azioni`,
  `common.codice_fiscale`, `common.partita_iva` per le tre comuni.

**La prova** (scratch `zeroerp_ruoli`, ROLLBACK, 2026-12-20): i due changeSet, i CSV simulati (le righe nuove, uno YAML
nello scratchpad) e il riallineamento delle identity `90_end/20260818-72`, che il migrate fa girare dopo i seed.

* rosso senza, verde con: `test-reseller-per-azienda-v1` interrotto senza la vista, 18/18 con (caso 18 nuovo: la vista
  per l'operatore di A, col soggetto e l'azienda, senza la riga di B); `test-reseller-billing-account-v1` 19/20 → 20/20
  (il 14 chiede anche la `reason_key`); `config/test-area-model-relations-v1` 21/22 → 22/22 (il 22 vuole il reseller fra i
  padri);
* 40 pgTAP vicini (le liste di `ui`, le viste dell'app, i motivi, il catalogo dei permessi, il COMMENT al presente):
  nessun rosso nuovo. `dbops/test-viste-app-solo-select-v1` 1 è rosso nella sola prova: la vista nuova riceve dai
  privilegi di default più del `SELECT`, e il loop dei grant di `ci_apply` (`20260205-41`) lo toglie; in coda è uguale a
  prima. È la stessa finestra della vista del vettore;
* rossi preesistenti, uguali senza e con: `test-porta-override-permessi-v1` (4, interrotto), `test-viste-app-solo-select-v1`
  (2), `test-lista-definizione-multi-emittente-v1` (5), `test-ui-catalogo-liste-v1` (8),
  `test-seed-primo-impianto-ui-installazione-v1` (6), e uno ciascuno in `test-lista-colonna-vuoto-ordinato-come-massimo-v1`,
  `test-lista-competenza-gruppi-colonna-emittente-v1`, `test-misure-pagina-v1`: da proprietario e senza dati di dominio;
* guardrail verdi: `forme_changeset`, `comment_al_presente`, `sql_letterali`, `timestamp_senza_fuso`,
  `ddl_su_trigger_automazione`, `precondition_seed`, `run_on_change`, `grant_ruolo_batch`, `v1_congelato`,
  `pgtap_preambolo`, `pgtap_testo_catalogo`. `check_i18n_keys` rosso sulle 9 intestazioni nuove: atteso, le aggiunge il FE.

Fatto datato (2026-12-20): sullo scratch e su dbdev gli id massimi di `lista_definizione`, `lista_colonna` e `lista_preset`
sono quelli del CSV (127, 1284, 127); nessun modello `reseller` a catalogo.

**La documentazione.** Pagina `manual/` nuova `vw_resellers_dettaglio`; aggiornate `fn_check_ba_reseller_modificabile`
(la `reason_key`) e `resellers` (il rimando alla vista); le due guide della testata.

**La verifica** (`/verifica-db`, sessione nuova, 2026-12-20)

* **Corretto: il preset nasceva senza colonne.** `resellers_default` (128) era l'unico preset del seed senza righe in
  `ui/lista_preset_colonna.csv`: la lista sarebbe partita senza una composizione dichiarata, col banner delle colonne
  nuove su tutte. Aggiunte dieci righe, nella forma di vettori e PSP: le nove colonne a video nell'ordine del
  catalogo (il codice fissato, l'azienda a 45), e `data_update` dichiarata spenta, perché una colonna accesa omessa dal
  preset è «nuova» per il banner. Le due spente a catalogo (codice fiscale, partita IVA) restano fuori.
* **Presidio nuovo.** `ui/test-liste-preset-default-v1` passa a 6 casi: il preset di sistema di ogni lista attiva ha
  almeno una colonna visibile. Nessun test lo chiedeva (il 2 vuole solo che il preset ci sia). Rosso col preset vuoto
  (seed simulato senza le righe nuove: 5/6), verde col giro intero (6/6). Fatto datato (2026-12-20): zero preset di
  sistema senza colonne visibili sullo scratch e su dbdev, il caso nasce verde.
* **Riprovato** dopo la correzione, coi seed simulati rigenerati dal CSV: `test-reseller-per-azienda-v1` 18/18,
  `test-reseller-billing-account-v1` 20/20, `test-area-model-relations-v1` 22/22, e invariati `test-ui-legami-preset-v1`,
  `test-fn-resolve-lista-config`, `…-contatore-colonne-nuove-v1`, `test-ui-forma-configurazione-v1`,
  `test-fn-preset-di-base-v1`, `test-ui-liste-casi-del-modello-v1`, `config/test-catalogo-oggetti-override-v1`.
  `pre-commit` sui file del giro: rosso il solo `check-i18n-keys`, sulle nove intestazioni.
* **Tre test del BE vanno rossi col seed nuovo**, finché il BE/FE non fa il punto 4. Leggono i CSV del seed, senza
  database, e girano in CI su ogni push: il rosso arriva con la PR del DB, non all'apply. Letti sul codice, non
  lanciati: su questa macchina il backend non ha il suo ambiente. L'elenco è nella richiesta qui sotto. Sono rossi
  dell'altro lato, come le chiavi delle intestazioni: il giro DB non li aspetta.
* Il resto è coerente: corpo e attributi della check uguali alla doc auto-generata più la sola `reason_key`; la vista
  legge colonne obbligatorie con FK da tabelle senza row security; i due changeSet non sono applicati né sullo
  scratch né su dbdev (2026-12-20); nessun numero doppio, nessun changelog pushato modificato.

**Per Tid**

1. Migrate (i due changeSet e i CSV), poi `ci_apply`: il loop dei grant porta la vista al solo `SELECT`.
2. pgTAP: `anagrafiche/test-reseller-per-azienda-v1.sql`, `anagrafiche/test-reseller-billing-account-v1.sql`,
   `config/test-area-model-relations-v1.sql`, `dbops/test-viste-app-solo-select-v1.sql`,
   `ui/test-liste-preset-default-v1.sql`.
3. La doc auto-generata, poi il commit.

**La corsa** (Tid, dopo l'apply su dbdev, 2026-12-20): tre rossi di asserzione, nessuno dai changeSet di oggi. Tutti e tre
sono test rimasti indietro rispetto a codice già applicato; corretti e rilanciati col runner (`scripts/testpgtap.sh`,
uno alla volta), verdi. Poi Tid ha rilanciato i pgTAP (verdi) e rigenerato la doc auto-generata, lo stesso giorno:

| Test | Il rosso | Chi lo ha causato | La correzione |
| --- | --- | --- | --- |
| `anagrafiche/test-emittente-ritirato-v1` 5 | un guard del ritiro in più, su `anagrafiche.resellers` | `20261219-06` (giro 2): il reseller per azienda è una radice del ritiro, e l'elenco del test non lo nominava | la riga del reseller nell'elenco delle radici; 27/27 |
| `script/test-rubinetto-primo-motivo-v1` 5 | 80 funzioni chiamano l'helper, il test ne aspettava 79 | `20261218-11` (giro 1): `trgfn_billing_account_guard_reseller_storia` nasce sull'helper, col primo motivo della check del pulsante | il conteggio a 80, con la sua voce nel registro del file; 7/7 |
| `vendite/test-bozza-non-operativa-e-preview-contratto-v1` 4 e 7 | la versione del contratto attivato è `NULL` | `20261217-08` del listino (D-9, brief archiviato): il contratto fissa la versione solo a prezzi bloccati | il contratto della fixture nasce a prezzi bloccati, l'unico caso in cui la regola del test (la BOZZA non è operativa, si fissa la ATTIVA) si vede; 8/8, senza skip |

Dello stesso censimento saltato del giro 2: [emittenti-fiscali](../../../guide/emittenti-fiscali.md) elencava le radici
fermate dal ritiro senza il reseller (**guida indietro**, ✅ aggiornata il 2026-12-20).

**Per il team BE/FE** (si aggiunge al §6.6.3)

* **Il FE**: le chiavi delle nove intestazioni, in `it.json` ed `en.json`: `anagrafiche.resellers.col_codice`,
  `col_ragione_sociale`, `col_id_fiscale`, `col_descrizione`, `col_emittente_fiscale`, `col_attivo`, `col_obsoleto_dal`,
  `col_data_insert`, `col_data_update`. Fino ad allora `check_i18n_keys` è rosso.
* **I tre test rossi fino al punto 4** (in `backend/apps/core/tests/`), e che cosa li chiude:
    * `test_catalogo_oggetti_rotte.test_ogni_oggetto_a_catalogo_ha_un_perimetro`: `anagrafiche.reseller` è a catalogo
      e non ha un `Perimetro`. Lo chiudono le rotte dei reseller col loro `model_permission` e la riga in `_PERIMETRI`
      (e in `_NASCITE`, se la nascita scrive contatto e indirizzi come quella del vettore);
    * `test_catalogo_oggetti_rotte.test_il_fe_chiede_gli_stessi_oggetti_del_catalogo`: `reseller` manca in
      `READONLY_MODELS` (`frontend/src/core/constants.js`); il commento lì accanto elenca i padri di contatto,
      indirizzo e conto bancario, e prende anche il reseller;
    * `test_ricerca_full_seed.test_ogni_lista_ricercabile_e_registrata_o_in_debito`: la lista `anagrafiche.resellers`
      ha quattro colonne `ricercabile_full` (codice, ragione sociale, id fiscale, descrizione) e nessuna `RicercaFull`
      in `_RICERCHE`. La chiude la dichiarazione della sorgente del reseller, come `SORGENTE_VETTORE`; la stessa
      sorgente va in `_LISTE` di `test_liste_configurabili_seed`, che oggi resta verde solo perché nessuna view
      dichiara ancora la lista.

  Se il BE preferisce non avere la finestra rossa, l'ordine inverso esiste già per il solo catalogo
  (`_IN_ATTESA_DI_CATALOGO`: le rotte prima, la riga del CSV dopo); per la lista non c'è un registro d'attesa.
* **Il BE**: la sorgente del reseller per `SorgenteSpecializzazione` è `anagrafiche.vw_resellers_dettaglio`; il
  `model_permission` è `anagrafiche.reseller`. La `reason_key` arriva già dalla check: `can_cambia_reseller_reason_key`
  non ha più bisogno del ripiego.
* **La guida** [soggetti-e-ruoli-anagrafici](../../../guide/soggetti-e-ruoli-anagrafici.md) §«Nasce con un verbo» elenca le liste
  col «Nuovo» spento senza scrittura su contatto o indirizzo (soggetti, clienti, fornitori, vettori, PSP): quando la
  schermata dei reseller c'è e si comporta così, il team BE/FE aggiunge i reseller a quell'elenco.

#### 6.6.6 Il punto 4: la lista, la nascita, il dettaglio e il ritiro (sessione BE/FE, `dev/backend-tid`, 2026-12-20)

**Che cosa è fatto.** Il reseller è la quarta sorgente del building block delle specializzazioni (Tid, 2026-12-20: il
blocco cresce invece di una schermata a parte, e `RE` entra nella ricerca universale):

* **BE.** `SorgenteSpecializzazione` impara `con_ritiro`: proietta `obsoleto_dal` e `script.fn_e_obsoleto(obsoleto_dal) AS
  ritirato` (il giudizio è del DB, come per magazzini ed emittenti), lo mette fra le colonne ordinabili e fra quelle
  scrivibili. `SORGENTE_RESELLER` legge `vw_resellers_dettaglio` con l'azienda (`emittente_ragione_sociale`) come colonna
  in più, nasce con `fn_crea_reseller`; `SPEC_RESELLER` traduce `uq_resellers_ruolo_emittente` e `uq_resellers_codice`.
  Rotte `api/v1/anagrafiche/resellers/` (lista, export, dettaglio), modello di permesso `anagrafiche.reseller`, registrate
  nei presidi del catalogo oggetti, della ricerca e delle liste configurabili. `emittente_soggetto_ruolo_id` non si
  proietta: la lista non lo dichiara, e il presidio whitelist ↔ catalogo lo vuole uguale nei due versi.
* **FE.** `ResellersView` sulla `SpecializzazionePagina` con `per-azienda`; voce di menu, rotta, store, chiavi i18n (le 9
  intestazioni comprese). `SpecializzazioneDrawer` mostra l'azienda (in nascita quella su cui si lavora, col «Salva» spento
  se non ce n'è una; in modifica in sola lettura) e, quando il dettaglio porta `obsoleto_dal`, il ritiro con la data
  (`AttivoRitiroCampi` + `deltaAttivoRitiro`) al posto dell'interruttore. `RE` entra in `ROTTA_LISTA_PER_TIPO_RUOLO`.
* **Doc.** Cataloghi BB backend e frontend e indici rigenerati; `docs/it/backend/anagrafiche/manual/api_resellers.md`
  (nuovo) e il rimando in `api.md`; indice auto-generato dell'area anagrafiche.

**Le guide** (`scripts/guide_coinvolte.py`): [soggetti-e-ruoli-anagrafici](../../../guide/soggetti-e-ruoli-anagrafici.md) era
indietro, ed è aggiornata nello stesso giro (il reseller nell'elenco del «Nuovo» di §«Nasce con un verbo», la nascita per
l'azienda su cui si lavora, il ritiro con la data); architettura-multi-face-auth e uso-di-obsoleto coerenti.

**La prova.** BE: i moduli del blocco (service, API, catalogo oggetti/rotte, ricerca, liste configurabili) verdi, 59
test; E2E sul DB (`ZEROERP_TEST_DB_E2E=1`) `test_reseller_db` (nuovo: nascita col codice `RES-`, l'azienda, ritiro e
rimessa in uso; il doppione per la stessa azienda → `E_ANAG_DUPLICATO`), `test_specializzazioni_db`,
`test_cliente_reseller_db`: 8 verdi. FE: vitest di `SpecializzazioneDrawer`, `navigation`, `SpecializzazioniSearchTable`
verdi (26); `check_i18n_keys` pulito, eslint e `npm run guards` verdi. Il ripiego della `reason_key` del pulsante non va
tolto: la chiave è nei locali, e ora la manda il DB.

**La richiesta al team DB.** In `config.tipi_ruoli` (`80_data/sql/config/tipi_ruoli.csv`) la riga `RE` ha `entita_tabella`
vuota, mentre il vettore porta `anagrafiche.vettori`: `fn_get_entita_ruolo_detail` non restituisce `entita_id` e la
ricerca universale non può aprire il drawer del reseller. Va valorizzata con `anagrafiche.resellers` (e `entita_esistenza`,
se il modello la vuole come per le altre specializzazioni). Il reseller è una riga per soggetto **e** azienda (D-R-25): il
FE apre il drawer quando l'operatore vede una sola riga, altrimenti la lista filtrata; il DB dica se `entita_id` va
restituito solo con una riga visibile o se serve altro. Il BE/FE non cambia nulla: `SearchDrawer` legge già `entita_id`
per `RE`.

**Per Tid.** Il commit su `dev/backend-tid` dei file di questo giro: `backend/apps/anagrafiche/db/specializzazioni_repository.py`,
`services/specializzazioni_service.py`, `api/views_resellers.py` (nuovo), `api/urls.py`, `api/views_specializzazioni.py`,
i test (`tests/services/test_specializzazioni_service.py`, `tests/api/test_specializzazioni_api.py`,
`tests/db/test_reseller_db.py` nuovo, `apps/core/tests/test_catalogo_oggetti_rotte.py`, `test_ricerca_full_seed.py`,
`test_liste_configurabili_seed.py`); il FE (`anagrafiche/api/anagrafiche.js`, `core/constants.js`, `core/navigation.js`,
`router/index.js`, `core/components/SearchDrawer.vue`, `anagrafiche/stores/resellers.js` e `views/ResellersView.vue`
nuovi, `SpecializzazioneDrawer.vue`, `SpecializzazionePagina.vue`, `SpecializzazioniSearchTable.vue`, i locali e gli
spec); la doc (cataloghi e indici BB, `api_resellers.md`, `api.md`, indici anagrafiche, la guida) e questo brief.

#### 6.6.7 D-R-32: il reseller non è un privato (Tid, 2026-12-20 sera)

**La decisione.** ✅ **Un privato non può essere reseller** (Tid, 2026-12-20). «Privato» è il concetto che il DB ha già, il
building block `anagrafiche.fn_natura_e_privato`: una persona fisica la cui natura di dettaglio non ammette la partita
IVA (oggi `PR`). La ditta individuale (`DI`) resta ammessa: è una persona fisica, ma con la partita IVA. Conta la
**natura**, non la partita IVA scritta sul soggetto, come per il secondo fattore e per l'iscrizione da sé. È una regola
nuova: nel brief non c'era una decisione sulla natura del reseller.

**Perché non basta la matrice.** `config.tipi_ruoli_nature_ammesse` lavora sulle macro-tipologie (`PF`, `PG`, `ENC`),
e il reseller (`RE`, id 8) oggi ammette `PF` e `PG`. Togliere `PF` escluderebbe anche la ditta individuale. Il privato si
distingue solo sulla natura di dettaglio.

**La richiesta al team DB** (il come lo propone la sessione DB; i punti che la regola deve coprire):

1. **La nascita del ruolo `RE` su un privato è rifiutata**, con un codice e una frase che dicano «un privato non può
   essere reseller». Il rifiuto vale per ogni strada che fa nascere il ruolo, non solo per `fn_crea_reseller`.
2. **Il cambio di natura**: un soggetto che ha il ruolo `RE` non diventa privato (`fn_check_cambio_natura_soggetto`,
   come per la matrice). Altrimenti la regola si aggira dopo la nascita.
3. **Una sede sola, letta anche da chi propone.** Il form della nascita propone le nature dal BB
   `anagrafiche.fn_nature_ammesse_per_ruolo` (BE: `SoggettiRepository.get_config_resolver`, che ne ricava anche le nature
   di dettaglio del «Crea nuovo»). Se il rifiuto del privato sta solo nel guard, il form propone `PR` e il DB lo
   rifiuta al salvataggio: è il difetto corretto il 2026-12-09 sulla matrice (commento in `get_config_resolver`). Serve
   che lo stesso BB, o uno accanto, dica **quali nature di dettaglio** il ruolo ammette, e che il guard legga quello.
   La forma (una colonna sulla matrice, un flag su `config.tipi_ruoli` che esclude i privati, la matrice per natura di
   dettaglio) la propone la sessione DB: decide Tid se tocca più ruoli del reseller.
4. **I reseller già nati da un privato.** Il modello oggi li ammette: la sessione DB dica come si trattano (restano, si
   ritirano, bloccano il giro) e lo porti a Tid. Il loro numero entra come fatto datato, non come motivo.
5. **Le guide**: [soggetti-e-ruoli-anagrafici](../../../guide/soggetti-e-ruoli-anagrafici.md) §«La compatibilità natura ↔
   ruolo» e la pagina manual di `fn_natura_e_privato` (il terzo lettore).

**Il lato BE/FE, dopo il DB.** Il rifiuto alla nascita arriva già tradotto dal BB delle specializzazioni (il codice nuovo
vuole la sua policy generata e il ripiego in `error_messages_fallback.py`). Con il punto 3, `get_config_resolver` legge le
nature di dettaglio dal BB del DB invece di filtrarle per macro-tipologia; la ricerca del soggetto esistente nel
resolver mostra i privati, e va deciso col DB se escluderli dall'elenco o lasciarli col rifiuto del DB al salvataggio.

#### 6.6.8 L'analisi delle due richieste (sessione DB, 2026-12-20 sera)

Letta sul catalogo dello scratch (`zeroerp_ruoli`), prima di scrivere qualunque cosa. Il giro che ne segue, scritto
e provato il 2026-12-20 notte, è in fondo a questa sezione («Il giro»).

**Guide verificate** (`scripts/guide_coinvolte.py --oggetti` su `config.tipi_ruoli`, `config.tipi_ruoli_nature_ammesse`,
`anagrafiche.fn_natura_e_privato`, `fn_nature_ammesse_per_ruolo`, `fn_check_cambio_natura_soggetto`, `resellers`,
`soggetti_ruoli`, 2026-12-20; nessun orfano):

| Guida | Esito |
| --- | --- |
| [soggetti-e-ruoli-anagrafici](../../../guide/soggetti-e-ruoli-anagrafici.md) | **contraddetta, cambio di modello già deciso** (D-R-32): §«Il cambio di natura» dice «il cambio di natura non riapre la compatibilità coi ruoli: la matrice dei ruoli guarda la macro-tipologia»; §«La compatibilità natura ↔ ruolo» parla delle sole macro-tipologie; il Caso 4 (la ditta individuale che torna privato) non nomina il ruolo. Si aggiornano nel giro |
| nota [_cambio-di-natura](../../../dbzero/anagrafiche/_cambio-di-natura.md) | **indietro** col giro: la tabella dei motivi prende la riga dei ruoli |
| pagina `manual/` di `fn_natura_e_privato` | **indietro** col giro: il terzo lettore |
| [risorse-umane-e-accessi](../../../guide/risorse-umane-e-accessi.md), nota [_iscrizione](../../../dbzero/anagrafiche/_iscrizione.md) | **coerenti**: nominano `fn_natura_e_privato` per il secondo fattore e l'iscrizione, che non cambiano |
| [architettura-multi-face-auth](../../../guide/architettura-multi-face-auth.md), [uso-di-obsoleto](../../../guide/uso-di-obsoleto.md), [generazione-cliente](../../../guide/generazione-cliente.md), [gestione-dei-contatti](../../../guide/gestione-dei-contatti.md), [gestione-degli-indirizzi](../../../guide/gestione-degli-indirizzi.md), [automazione-db](../../../guide/automazione-db.md); note `_guard-di-ruolo`, `_soggetto-acceso`, `_dati-societari`, `_indirizzi-obbligatori`, `_tipo-indirizzo-ammesso`, `_titolo-iva-per-natura` | **coerenti** per assenza: parlano del reseller, del ruolo o del cambio di natura per cose che il giro non tocca. `_guard-di-ruolo` si rilegge nel giro, perché `tipi_ruoli` prende una colonna |

**1. `entita_tabella` per `RE` (§6.6.6): nessuna decisione, è il buco del giro 2.**

| Che cosa esiste già | Che cosa fa |
| --- | --- |
| `config.tipi_ruoli`: `entita_tabella`, `entita_esistenza` | `VT` e `PSP` portano la loro tabella in tutte e due; `RE` ha tutte e due vuote |
| `script.fn_get_entita_ruolo_detail` (INVOKER) | con `entita_tabella` restituisce `righe`, **una per riga visibile** della tabella, ognuna col suo `entita_id`; la RLS di `resellers` vale già. Senza, una riga sola coi `meta` del ruolo |
| `script.fn_predicato_soggetto_ruolo_visibile` | con `entita_esistenza` la ricerca mostra il ruolo solo se chi guarda vede almeno una sua riga; senza, `true` |
| `config.trgfn_tipi_ruoli_guard_entita_ref` | `entita_esistenza` è una tabella con `soggetto_ruolo_id`; `resellers` ha `codice` e `soggetto_ruolo_id` |

* **La risposta al BE**: basta valorizzare la riga `RE` del seed (`80_data/sql/config/tipi_ruoli.csv`) con
  `anagrafiche.resellers` in tutte e due le colonne, come vettore e PSP. Il DB restituisce già una riga per reseller
  visibile: il FE apre il drawer con una e la lista filtrata con più, come fa. Non serve altro.
* **`entita_esistenza` non è facoltativa**: oggi la ricerca mostra il soggetto-ruolo `RE` dell'azienda B all'operatore
  di A, con il dettaglio vuoto. È D-R-22 (il reseller lo vede l'operatore della sua azienda), che il giro 2 aveva
  messo sulla tabella e non sulla ricerca. La conseguenza, la stessa di vettore e PSP: un ruolo `RE` senza nessuna
  riga di `resellers` (nato da `fn_get_or_create_soggetto_ruolo`, senza la madre) non si trova più nella ricerca.
* **I test**: `script/test-search-regola-unica-visibile-v1` usa `RE` come il ruolo senza entità (casi 2, 4, 11 e 12):
  passa a `VE` o `DI`, gli altri due ricercabili senza entità. `test-search-universale-campi-ricerca-v1` cerca un `RE`
  senza la riga di `resellers`: la fixture la prende.

**2. D-R-32, il privato non è reseller: che cosa esiste già**

| Oggetto | Che cosa garantisce oggi |
| --- | --- |
| `config.tipi_ruoli_nature_ammesse` | la matrice per **macro-tipologia** (`PF`, `PG`, `ENC`); `RE` ammette `PF` e `PG` |
| `anagrafiche.fn_nature_ammesse_per_ruolo` | l'unica lettrice della matrice; la leggono il guard, l'iscrizione da sé e il BE (`get_config_resolver`) |
| `anagrafiche.trgfn_soggetti_ruoli_guard_natura_ammessa` | `BEFORE INSERT` su `soggetti_ruoli`: ogni strada che fa nascere un ruolo ci passa (`E_RUOLO_NATURA_NON_AMMESSA`, col ruolo e la natura nella frase) |
| `anagrafiche.fn_natura_e_privato` | il privato: `PF` con `formato_piva = NON_APPLICABILE` (oggi `PR`). Lettori: `fn_registra_iscrizione`, `fn_esito_conferma_iscrizione`, `script.fn_totp_obbligatorio` |
| `anagrafiche.fn_check_cambio_natura_soggetto` | il cambio fra macro-tipologie torna da solo (motivo 1): per questo oggi la matrice non va riletta al cambio. Fra `DI` e `PR` il cambio passa, salvo documenti, partita IVA, titoli, dati societari, indirizzi. La leggono il guard del cambio e `fn_nature_proponibili_soggetto` (BEGIN ATOMIC) |
| matrici per natura di **dettaglio** | ci sono per gli indirizzi (`tipi_soggetto_dettaglio_tipi_indirizzo`), i titoli IVA e le forme giuridiche; per i ruoli no |

Il ruolo nasce sempre da un `INSERT` su `soggetti_ruoli`, quindi il punto 1 della richiesta ha già il suo guard: manca
solo la regola. Il punto 2 ha la sua check: manca il motivo, perché il cambio `DI` → `PR` resta nella macro-tipologia.

**D-R-33 — dove sta la regola del privato.** ✅ **(a)** (Tid, 2026-12-20 sera). Tid ha chiesto se il meccanismo non ci fosse già: verificato sul catalogo, nel repo e in `git log -S`, l'unico pezzo è `anagrafiche.fn_natura_e_privato`, che dice se una **natura** è un privato, non se un **ruolo** lo ammette. Nessuna colonna e nessun'altra funzione sul privato; `is_privato` non è mai esistito. Il flag è la sola cosa che manca, e il BB nuovo compone `fn_natura_e_privato` senza ricopiarla. Oggi il flag è spento solo per `RE`. La domanda com'era. Strade:

* (a) **un flag su `config.tipi_ruoli`**, `privato_ammesso boolean NOT NULL DEFAULT true`, spento per `RE`. Un building
  block nuovo, `anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo(tipo_ruolo, oggi)`, dà per ogni natura di dettaglio
  se il ruolo la ammette: la macro-tipologia dalla matrice (attraverso `fn_nature_ammesse_per_ruolo`, non riletta) **e**
  il privato dal flag (attraverso `fn_natura_e_privato`). Lo leggono il guard della nascita, la check del cambio di
  natura e il resolver del BE. Le sedi restano due regole diverse, ognuna nel suo posto: la matrice per la
  macro-tipologia, il flag per il privato, e una sola funzione le compone;
* (b) **la matrice passa alle nature di dettaglio**: una riga per ruolo e natura di dettaglio, al posto di quella per
  macro-tipologia. È la forma più generale, ma è un cambio di modello sulla matrice (le sue righe, il suo seed, il
  form dell'iscrizione), e per il giro di passaggio ci sarebbero due matrici della stessa regola;
* (c) **una colonna sulla riga della matrice** (per esempio «tranne il privato» sulla riga `RE`-`PF`): tiene una
  matrice sola, ma la riga dice due cose e la regola del privato si ripete su ogni riga `PF` che la vuole.

Proposta: **(a)**. La regola decisa da Tid è sul privato, un concetto che il DB ha già, e non su una natura di
dettaglio qualunque; il flag la dice con una riga di seed per ogni ruolo che la prenderà. Oggi il flag è spento solo
per `RE`: se tocca anche altri ruoli (per esempio il venditore, l'agente), lo dice Tid, e costa una riga del CSV.

**D-R-34 — il codice del rifiuto.** ✅ **(a)** (Tid, 2026-12-20 sera): alla nascita lo stesso `E_RUOLO_NATURA_NON_AMMESSA`, al cambio di natura il motivo nuovo. La domanda com'era. Alla nascita: (a) lo stesso `E_RUOLO_NATURA_NON_AMMESSA`, con la natura di
dettaglio nella frase («Il ruolo Reseller non è ammesso per un soggetto di natura Persona Fisica - Privato.») e la
causa estesa al privato; (b) un codice nuovo, `E_RUOLO_PRIVATO_NON_AMMESSO`. Al cambio di natura serve comunque un
motivo nuovo della check, `E_CAMBIO_NATURA_RUOLI_NON_AMMESSI` (reason `RUOLI`, con la natura nuova e il primo ruolo
nella frase): lo ereditano il guard del cambio e `fn_nature_proponibili_soggetto`, senza toccarli. Proposta: **(a)**
alla nascita, perché la frase dice già la cosa e il BE non ha un codice da aggiungere; il motivo nuovo del cambio è
l'unico codice per il BE (policy generata, ripiego, la `reason_key` nei locali).

**D-R-35 — i reseller già nati da un privato.** ✅ (Tid, 2026-12-20 sera): non ce ne sono. Il changeSet tiene comunque il controllo di (a), che si ferma con l'elenco: su un'altra installazione il modello di prima li ammetteva. La domanda com'era. Il modello oggi li ammette. Strade: (a) il changeSet si ferma, con
l'elenco dei ruoli `RE` su un privato, e chi migra li sistema a mano (si ritirano, o il soggetto cambia natura) prima
di rilanciare: è come il riporto del giro 1, che non sceglie da solo; (b) restano, e la regola vale solo per i nuovi:
il database contiene allora uno stato che il modello non ammette, e il cambio di natura su quei soggetti diventerebbe
incoerente; (c) il changeSet li ritira da sé con `obsoleto_dal`: sceglie al posto di chi migra. Proposta: **(a)**.
Il controllo è sui **ruoli** `RE`, non sulle sole righe di `resellers`: un ruolo senza riga è anche lui un reseller su un
privato. Fatto datato (2026-12-20), che non decide niente: zero ruoli `RE` su un privato sullo scratch e su dbdev
(dbdev ha un reseller, non privato).

**Il via** (Tid, 2026-12-20 sera). Range `20261219-66` … `-70`, primi numeri liberi, occupati subito coi segnaposto: `-66` la colonna (`00_schema/config`), `-67` il BB, `-68` il guard della nascita, `-69` la check del cambio di natura (`20_code/anagrafiche`), `-70` il controllo di D-R-35, dopo il CSV (`80_data`). Nel giro si aggiunge `-71`, la domanda d'iscrizione (`20_code/anagrafiche`), che leggeva la matrice anche lei: occupato col suo segnaposto lo stesso giorno.

**Il piano del giro**

* [x] Decisioni D-R-33 (a), D-R-34 (a), D-R-35; il form esclude i privati; il via (Tid, 2026-12-20 sera)
* [x] Range `-66` … `-71` occupato (2026-12-20)
* [x] pgTAP rosso, costruito (2026-12-20 notte)
* [x] I changeSet e i CSV (2026-12-20 notte)
* [x] Prova sullo scratch, guardrail (2026-12-20 notte)
* [x] Doc: pagine `manual/`, guida dei ruoli, nota del cambio di natura; la richiesta al BE (2026-12-20 notte)
* [x] Apply, `ci_apply`, pgTAP verdi, verifica, doc auto-generata (Tid), commit (2026-12-20 notte)

**Il giro, a grandi linee** (dopo le decisioni e il via):

1. pgTAP rosso, costruito: la nascita di `RE` su un privato rifiutata da ogni strada (la madre, `fn_get_or_create_soggetto_ruolo`,
   l'`INSERT` diretto); la ditta individuale ammessa; il cambio `DI` → `PR` di un reseller rifiutato col motivo nuovo, anche da
   `fn_nature_proponibili_soggetto`; il cambio `DI` → `PR` di un soggetto senza ruoli che lo vietano, ammesso; la ricerca
   universale che non mostra il reseller di B all'operatore di A, e che apre il dettaglio con la sua riga.
2. `00_schema`: la colonna `privato_ammesso` su `config.tipi_ruoli`, col controllo dei ruoli esistenti (D-R-35).
3. `80_data`: il CSV di `tipi_ruoli` (la riga `RE`: il flag spento, `entita_tabella` ed `entita_esistenza`); codici e
   messaggi.
4. `20_code`: il building block, il guard della nascita, il motivo nuovo della check.
5. Le pagine `manual/` (il BB nuovo, `tipi_ruoli`, il guard, la check, `fn_natura_e_privato`), la guida dei ruoli e la nota del
   cambio di natura; i test della ricerca che usano `RE` come ruolo senza entità.

**La richiesta al BE, dopo il giro** (la metà BE/FE di D-R-32, passo 5-quinquies): il codice del motivo nuovo (policy e
ripiego; il codice della nascita, se Tid sceglie (b) di D-R-34); `get_config_resolver` legge le nature di dettaglio dal
BB nuovo invece di filtrarle per macro-tipologia. Per la ricerca del soggetto esistente nel resolver la proposta del DB è
**escluderli**: il BB dice quali nature di dettaglio il ruolo ammette, e un elenco che propone ciò che il DB rifiuterà al
salvataggio è il difetto corretto il 2026-12-09 sulla matrice. ✅ Tid concorda (2026-12-20 sera): il form della nascita esclude i privati.

**Il giro** (sessione DB, 2026-12-20 notte)

| File | Che cosa fa |
| --- | --- |
| `00_schema/config/20261219-66` | `config.tipi_ruoli.privato_ammesso boolean NOT NULL DEFAULT true`, col COMMENT |
| `20_code/anagrafiche/20261219-67` | il BB `anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo(tipo_ruolo, oggi)` (SQL, `BEGIN ATOMIC`, STABLE): una riga per natura di dettaglio, `ammessa` = macro-tipologia ammessa dalla matrice (attraverso `fn_nature_ammesse_per_ruolo`) **e** (privato ammesso **o** natura non privata); `vincolato` = matrice **o** privato non ammesso. Riscrive il COMMENT di `fn_nature_ammesse_per_ruolo`: nel database la chiama solo il BB |
| `20_code/anagrafiche/20261219-68` | il guard della nascita chiede il BB, per la natura di dettaglio del soggetto; `E_RUOLO_NATURA_NON_AMMESSA` con la natura di dettaglio nella frase e `tipo_soggetto_dettaglio_id` nel contesto |
| `20_code/anagrafiche/20261219-69` | `fn_check_cambio_natura_soggetto`, motivo 10 in coda: `E_CAMBIO_NATURA_RUOLI_NON_AMMESSI`, reason `RUOLI`, reason_key `anagrafiche.soggetti.cambio_natura_blocco.ruoli`, campo `tipo_soggetto_dettaglio_id`, `dettaglio.ruoli` (quanti) e `dettaglio.ruolo` (il primo), valori `[natura nuova, primo ruolo]`. Contano i ruoli accesi e spenti. Corpo da `20261123-54`, uguale al vivo su scratch e dbdev |
| `80_data/changelog/20261219-70` | D-R-35: si ferma, con l'elenco e un suggerimento, sui ruoli già nati su un privato per un tipo con `privato_ammesso = false`. Gira dopo il mirror di `tipi_ruoli` (`includeAll`, ordine per nome) |
| `20_code/anagrafiche/20261219-71` | `fn_registra_iscrizione`, il passo 5-bis chiede il BB (per natura di dettaglio); la frase dice la natura di dettaglio, come il guard. Oggi il cliente ammette il privato: l'esito non cambia. Corpo da `20261208-84`, uguale al vivo |
| `80_data/sql/config/tipi_ruoli.csv` + mirror `20250812-02` | la colonna `privato_ammesso` (`false` per `RE`); `RE` con `entita_tabella` ed `entita_esistenza` = `anagrafiche.resellers` |
| `codici_errore.csv`, `messaggi_errore.csv` | `E_CAMBIO_NATURA_RUOLI_NON_AMMESSI` (`CONFLITTO_STATO`, messaggio id 1734: «Il tipo soggetto %s non è ammesso per il ruolo %s del soggetto.»); la causa di `E_RUOLO_NATURA_NON_AMMESSA` nomina il privato |
| pgTAP | nuovo `anagrafiche/test-reseller-non-privato-v1` (18); `test-reseller-per-azienda-v1` 18 → 21 (il reseller nella ricerca: entità, lista, dettaglio); `test-nature-ammesse-per-ruolo-v1` (9: l'unico chiamante è il BB); i tre test della ricerca usano `VE` come ruolo senza entità (`test-search-universale-pagina-v1`, `-campi-ricerca-v1`, `test-search-regola-unica-visibile-v1`) |

**La prova** (scratch `zeroerp_ruoli`, 2026-12-20 notte, `scripts/prova_changeset.py`, coi CSV simulati da uno YAML
nello scratchpad e i grant di `ci_apply/20260205-41` in coda): estratto eseguito per intero; i tre test del giro
rossi senza l'estratto e verdi con (`test-reseller-non-privato-v1` 18/18, `test-reseller-per-azienda-v1` 21/21,
`test-nature-ammesse-per-ruolo-v1` 12/12). Verdi e invariati i vicini: `test-cambio-natura-soggetto-v1`,
`test-soggetti-ruoli-guard-natura-ammessa`, `test-soggetto-natura-identificativo-ruoli-v1`, i tre dell'iscrizione,
`test-reseller-billing-account-v1`, `test-crea-vettore-psp-v1`, `test-fn-elimina-dati-societari-v1`,
`test-fornitore-privato-indirizzi-v1`, `test-tipi-ruoli-guard-entita-ref`, `test-grammatica-catalogo-sorgenti-entita-v1`,
`test-bersaglio-guard-attivo-v1`, `test-character-n-v1`, `test-fn-get-entita-ruolo-detail`, `test-rubinetto-primo-motivo-v1`,
i tre della ricerca, `test-definer-senza-public-v1`, `test-comment-al-presente-v1`. `test-search-soggetti-universale` si
interrompe uguale con e senza l'estratto: è in baseline (`ERRORE_FIXTURE`). Guardrail verdi (forme, COMMENT al presente,
letterali, timestamp, runOnChange, preCondition, preambolo e testo di catalogo dei pgTAP).
Il controllo `-70` sullo scratch non ha righe da trovare (nessun ruolo): provato su dbdev in sola lettura col mutante
«il cliente non ammette il privato», si ferma con l'elenco e il suggerimento. Fatto datato: su dbdev zero `RE` su un
privato.

**Guide** (`scripts/guide_coinvolte.py --oggetti` sugli oggetti toccati, 2026-12-20 notte), esiti:

| Guida o nota | Esito |
| --- | --- |
| [soggetti-e-ruoli-anagrafici](../../../guide/soggetti-e-ruoli-anagrafici.md) | aggiornata: §«Il cambio di natura» (il motivo dei ruoli; la frase «non riapre la compatibilità» riscritta), §«La compatibilità natura ↔ ruolo» (il flag e il BB), Caso 3 e Caso 4, il diagramma |
| nota [_cambio-di-natura](../../../dbzero/anagrafiche/_cambio-di-natura.md) | aggiornata: il motivo 11, «I dodici motivi» |
| pagine `manual/` | nuova `fn_nature_dettaglio_ammesse_per_ruolo`; aggiornate `fn_nature_ammesse_per_ruolo`, `trgfn_soggetti_ruoli_guard_natura_ammessa`, `fn_check_cambio_natura_soggetto`, `fn_registra_iscrizione`, `fn_natura_e_privato` (il terzo lettore), `config/tipi_ruoli` |
| [risorse-umane-e-accessi](../../../guide/risorse-umane-e-accessi.md), [architettura-multi-face-auth](../../../guide/architettura-multi-face-auth.md), [gestione-degli-indirizzi](../../../guide/gestione-degli-indirizzi.md), [uso-di-obsoleto](../../../guide/uso-di-obsoleto.md); note `_iscrizione`, `_guard-di-ruolo`, `_dati-societari`, `_indirizzi-obbligatori`, `_tipo-indirizzo-ammesso`, `_titolo-iva-per-natura` | coerenti: parlano della «stessa regola» della nascita del ruolo, o di cose che il giro non tocca |

**Per Tid**

1. `migrate`, poi `ci_apply` (i grant del BB nuovo li dà il loop di `20260205-41`). Se `-70` si ferma, l'elenco dice
   quali ruoli sistemare a mano (si cambia la natura del soggetto o si toglie il ruolo), e si rilancia.
2. pgTAP: i tre del giro e i vicini elencati in «La prova»; in più il runner completo, perché il giro cambia la
   frase di `E_RUOLO_NATURA_NON_AMMESSA` e il guard della nascita di ogni ruolo.
3. La doc auto-generata, poi `check_i18n_keys`: è **rosso** sulla `reason_key`
   `anagrafiche.soggetti.cambio_natura_blocco.ruoli` finché il FE non la aggiunge (punto 2 della richiesta): atteso.
4. Il commit su `dev/db-tid`.

**La richiesta al BE, dopo l'apply** (passo 5-quinquies, elenco chiuso; i file sono quelli di oggi, letti dal DB in
sola lettura):

1. **Il codice nuovo** `E_CAMBIO_NATURA_RUOLI_NON_AMMESSI`: la policy generata (`CONFLITTO_STATO`,
   `backend/apps/core/services/error_policies_generated.py`, dal suo generatore) e il ripiego in
   `backend/apps/core/services/error_messages_fallback.py`, come `E_CAMBIO_NATURA_INDIRIZZI_RUOLO_NON_AMMESSI`.
2. **La `reason_key`** `anagrafiche.soggetti.cambio_natura_blocco.ruoli` nei locali del FE
   (`frontend/src/locales/it.json` ed `en.json`), accanto alle altre del cambio di natura. Valori della frase: natura nuova, primo
   ruolo; nel dettaglio `ruoli` (quanti) e `ruolo`.
3. **Il resolver della nascita del ruolo** (`backend/apps/anagrafiche/db/soggetti_repository.py`, `sql_nature`, oggi su
   `fn_nature_ammesse_per_ruolo` per macro-tipologia, e il passo 3 che ne filtra le nature di dettaglio): chiede
   `anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo(tipo_ruolo_id, script.fn_data_operativa())` e tiene le righe
   con `ammessa`, per natura di dettaglio. La ricerca del soggetto esistente nel form esclude i soggetti di una
   natura non ammessa (✅ Tid: il form della nascita esclude i privati). Il test
   `backend/apps/anagrafiche/tests/api/test_config_resolver.py` (riga 235) asserisce il nome della funzione vecchia.
4. **L'elenco dei ruoli per natura** (`backend/apps/core/db/lookup_repository.py`, `list_tipi_ruoli_per_natura`, oggi
   per macro-tipologia `PF/PG/ENTE`): resta corretto per macro-tipologia (il reseller ammette la persona fisica,
   cioè la ditta individuale); se il chiamante conosce la natura di dettaglio, la domanda giusta è il BB nuovo.
   Lo decide il BE guardando chi lo chiama; i commenti in `backend/apps/core/api/views_lookup.py` e
   `backend/apps/anagrafiche/api/views_ruoli_config.py` nominano la funzione vecchia.
5. **La ricerca universale** del reseller: col seed ora `RE` ha `entita_tabella`, quindi dalla ricerca si apre il
   drawer del reseller (una riga) o la lista filtrata (più righe), come vettore e PSP (§6.6.6); il reseller di
   un'altra azienda non compare più.
6. **Gli altri lettori di `fn_nature_ammesse_per_ruolo`** nel BE/FE, che col punto 3 restano indietro (aggiunti dalla
   `/verifica-db` del 2026-12-20): `backend/apps/anagrafiche/services/iscrizione_service.py` prende le nature del
   modulo d'iscrizione dal resolver del punto 3, quindi cambiano anche quelle (oggi il cliente ammette il privato:
   l'esito non cambia); i testi che dicono «la stessa regola del guard» in
   `docs/it/backend/anagrafiche/manual/api_iscrizione.md` (riga 78), `docs/it/backend/anagrafiche/manual/api_soggetti.md`
   (riga 1400), `docs/it/backend/core/manual/api_lookup_dedicati.md` (riga 80); i commenti in
   `backend/apps/core/tests/db/test_ricerca_full_db.py` (riga 69) e `frontend/src/anagrafiche/views/IscrizioneView.spec.js`
   (riga 11).

**La verifica** (`/verifica-db`, sessione nuova, 2026-12-20). Corpi di `-68`, `-69`, `-71` uguali alla doc
auto-generata salvo il giro; numeri, ordine da zero e `preConditions` a posto; lo storico di `tipi_ruoli` è uno
snapshot jsonb, nessuna copia della riga da allineare. Prova rifatta sullo scratch coi CSV simulati dal file: i tre
del giro rossi senza e verdi con, i vicini verdi e invariati (cambio di natura, guard della natura, iscrizione,
ricerca, vettore e PSP). Corretti: l'intestazione di `-66` (diceva che `-70` ferma anche un flag spento in futuro:
gira una volta), il punto 6 della richiesta al BE, `uso-di-obsoleto` fra le guide coerenti.
Da decidere (Tid): `-70` con `runAlways: true`, perché un flag spento più avanti su un ruolo che ha già privati
fermi la migrazione invece di lasciare righe che il modello non ammette. Non coperto da un pgTAP: un ruolo vincolato
**solo** dal flag su un soggetto senza natura (`E_RUOLO_NATURA_TIPO_DET_NULL`); oggi il reseller ha anche la matrice.

#### 6.6.9 La metà BE/FE di D-R-32 (sessione BE/FE, `dev/backend-tid`, 2026-12-20 notte)

La richiesta di §6.6.8 («La richiesta al BE, dopo l'apply»), punto per punto.

| # | Che cosa è fatto |
| --- | --- |
| 1 | `E_CAMBIO_NATURA_RUOLI_NON_AMMESSI`: policy rigenerata dal catalogo (`CONFLITTO_STATO`; `genera_error_policies --check` pulito) e ripiego in `error_messages_fallback.py` |
| 2 | La `reason_key` `anagrafiche.soggetti.cambio_natura_blocco.ruoli` in `it.json` ed `en.json`, coi parametri `{ruolo}` e `{ruoli}` del dettaglio. `check_i18n_keys` torna pulito. La frase la compone il BB dei motivi (`fraseMotivo`), senza altro codice: il motivo indica `tipo_soggetto_dettaglio_id`, quindi spegne la natura nella tendina |
| 3 | `SoggettiRepository.get_config_resolver` chiede `anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo` e tiene le righe con `ammessa`, per natura di dettaglio: non filtra più per macro-tipologia. `nature_ammesse` resta nella risposta come riassunto (le nature con almeno una natura di dettaglio ammessa, nell'ordine dell'enum), dallo stesso BB |
| 3 | **La ricerca del soggetto esistente** (`SoggettoResolver.vue`): il soggetto trovato si giudica sulla sua natura di dettaglio contro `tipi_soggetto_dettaglio` del resolver, non più sulla natura. Il privato resta in elenco **spento col motivo** («Tipo soggetto non ammesso per questo ruolo») e non si sceglie: è la forma che il componente aveva già per la natura non ammessa, e chi cerca vede perché non può sceglierlo |
| 4 | `LookupRepository.list_tipi_ruoli_per_natura` passa al BB nuovo e resta **per natura**: l'endpoint riceve l'enum, e il wrapper del FE (`lookupTipiRuoliPerNatura`) non ha chiamanti, quindi nessuno conosce la natura di dettaglio. Il reseller compare per `PF` (la ditta individuale). Nel BE `fn_nature_ammesse_per_ruolo` non la legge più nessuno |
| 5 | Nessun codice: `SearchDrawer` legge già `entita_id` per `RE` (§6.6.6). **Un lettore fuori dall'elenco**: `test_ricerca_full_db`, test 9, faceva nascere un ruolo `RE` senza la riga di `resellers` e dall'apply era rosso (con `entita_esistenza` la ricerca non lo mostra): passa a `VE`, come i pgTAP della ricerca |
| 6 | L'iscrizione prende le nature dal resolver del punto 3, senza modifiche. Allineati i testi: `api_iscrizione.md`, `api_soggetti.md` (la risposta del `config-resolver` riscritta sulle nature di dettaglio), `api_lookup_dedicati.md`, `api_resellers.md`, i commenti in `views_lookup.py`, `views_ruoli_config.py`, `test_ricerca_full_db.py`, `IscrizioneView.spec.js`; la voce `SoggettoResolver` del catalogo BB frontend |

**Due codici di altri brief nella stessa rigenerazione.** Il modulo delle policy si rigenera intero dal catalogo, e il
catalogo in git porta altri due codici nuovi che il BE non aveva ancora registrato: `E_EMAIL_DOCUMENTO_AMBITO_NON_AMMESSO`
([brief-db-email-documenti-stampati](brief-db-email-documenti-stampati.md) §7) e `E_JOB_RUN_NON_TROVATA`
([brief-db-revisione-script](brief-db-revisione-script.md), G-6). Sono entrati nel modulo generato, e hanno preso il loro
ripiego qui, perché il cancello «ogni codice vivo ha un ripiego» non ammette il modulo a metà. Il resto delle due
richieste (chi li solleva, come li tratta il BE) resta nei loro brief.

**Le guide** (`scripts/guide_coinvolte.py --oggetti` sulle due funzioni e sulla check, 2026-12-20 notte; nessun orfano):
[soggetti-e-ruoli-anagrafici](../../../guide/soggetti-e-ruoli-anagrafici.md) §«La compatibilità natura ↔ ruolo» **coerente**
(dice già «il modulo propone solo le nature che la funzione ammette»: ora è vero anche per il BE);
[gestione-degli-indirizzi](../../../guide/gestione-degli-indirizzi.md) e le note `_cambio-di-natura`, `_dati-societari`,
`_indirizzi-obbligatori`, `_tipo-indirizzo-ammesso`, `_titolo-iva-per-natura` **coerenti**: il giro legge la check, non
la cambia.

**La prova.** BE: `test_config_resolver` (10, mock: le due query sul BB nuovo, nessuna sulla matrice); sul DB vero
(`ZEROERP_TEST_DB_E2E=1`) `test_reseller_db` coi due casi nuovi (il resolver di `RE` propone le nature che il BB ammette
e nessun privato, la persona fisica resta fra le nature, e col flag acceso, caso costruito, il privato torna; la
nascita su un privato è `E_RUOLO_NATURA_NON_AMMESSA`), `test_specializzazioni_db`, `test_iscrizione_da_se_db`,
`test_dati_fiscali_societari_db`, `test_cambio_natura_soggetto_db`, `test_ricerca_full_db`, i due cancelli dei codici
(`test_error_policies_divergenza_db`, `test_error_policies_classi`): 80 verdi. FE: `SoggettoResolver.spec.js` (nuovo, 3:
stessa natura `PF`, il privato spento e la ditta no; lo spento non si sceglie; nessuna natura ammessa, tutti spenti),
`IscrizioneView`, `cambioNatura`, `SpecializzazioneDrawer` verdi (23); `check_i18n_keys`, eslint, `npm run guards` e
ruff puliti. mypy non lanciato. Non provato a video.

**Corretto dalla revisione (`/verifica`, 2026-12-21)**, nel `SoggettoResolver`:

* Un ruolo che oggi non ammette **nessuna** natura lasciava «Crea nuovo» con **tutte** le nature (`tipiAmmessiIds`
  rendeva `null` sull'elenco vuoto, e `SoggettoForm` leggeva il vuoto come «nessun filtro»): il DB rifiutava al
  salvataggio. Era lo stesso difetto corretto il 2026-12-09 sul BE, rimasto nel passaggio fra i due componenti, e il
  giro del 2026-12-20 lo aveva trovato senza toccarlo. Ora il resolver passa l'elenco vuoto, `SoggettoForm` lo legge
  come «nessun tipo» (`null` resta «nessun filtro»; il resolver è l'unico che passa la prop), e «Crea nuovo» è spento
  col motivo (chiave nuova `resolver.nessuna_natura_ammessa`).
* Il giudizio sui soggetti trovati si scriveva all'arrivo della ricerca: se la ricerca tornava prima della config del
  ruolo, restavano tutti spenti fino alla ricerca successiva. Ora è calcolato, e si rifà quando la config arriva.

Prova: `SoggettoResolver.spec.js` (5) e `SoggettoForm.spec.js` (9, il caso 9 nuovo); i tre casi nuovi sono rossi col
codice di prima. Spec di `anagrafiche` (218), `check_i18n_keys`, `check_classi_morte`, eslint e `npm run guards`
puliti; i test BE del blocco rilanciati sul DB vero (86 verdi), `genera_error_policies --check` allineato. ruff non
lanciato (in questa sessione non c'è; nessun file Python toccato dalla revisione).

**Per Tid, dalla revisione** (non toccato):

* Il soggetto **senza natura** (`soggetti.tipo_soggetto_dettaglio_id` è nullable): per un ruolo libero il guard lo
  ammette (caso A), ma il resolver lo mostrerebbe spento, perché il `config-resolver` non porta `vincolato`. Oggi non
  ci arriva: `list_soggetti` lo esclude dalla lista con la `JOIN` sulla natura, quindi non si vede affatto, né qui né
  nella lista dei soggetti. **Deciso il 2026-12-21: D-R-36, §6.6.10.**
* Config del ruolo non caricata (errore di rete, inghiottito dal `catch`): la ricerca mostra ogni soggetto spento con
  «Tipo soggetto non ammesso», che non è il motivo vero. **✅ Corretto il 2026-12-21, §6.6.12.**

**Per Tid.** Il commit su `dev/backend-tid`: `backend/apps/anagrafiche/db/soggetti_repository.py`,
`apps/core/db/lookup_repository.py`, `apps/core/api/views_lookup.py`, `apps/anagrafiche/api/views_ruoli_config.py`,
`apps/core/services/error_policies_generated.py`, `error_messages_fallback.py`, i test
(`anagrafiche/tests/api/test_config_resolver.py`, `anagrafiche/tests/db/test_reseller_db.py`,
`core/tests/db/test_ricerca_full_db.py`); il FE (`anagrafiche/components/SoggettoResolver.vue` e il suo spec nuovo,
`anagrafiche/components/SoggettoForm.vue` e il suo spec, dalla revisione del 2026-12-21,
`anagrafiche/views/IscrizioneView.spec.js`, i due locali); la doc (`api_soggetti.md`, `api_iscrizione.md`,
`api_resellers.md`, `api_lookup_dedicati.md`, il catalogo BB frontend), `.codex/PROJECT_CONTEXT.md`, questo brief e le
due righe «fatto» nei brief della mail e della revisione di `script`.

#### 6.6.10 D-R-36 — nessun ruolo su un soggetto senza natura (decisione di Tid, 2026-12-21)

**La decisione.** Un soggetto senza natura (`anagrafiche.soggetti.tipo_soggetto_dettaglio_id` vuoto) non riceve
nessun ruolo, nemmeno un ruolo libero. Prima riceve la natura, poi i ruoli. Cambia il modello: fino a oggi il guard
lo rifiutava solo per un ruolo vincolato (dalla matrice o da `privato_ammesso = false`).

**Perché.** Senza natura la regola «natura ↔ ruolo» non ha niente da giudicare, e il ruolo nato così resta fuori da
ogni controllo successivo finché la natura non arriva. Scartato: usare la partita IVA del soggetto come indizio del
privato. «Privato» lo dice la natura (`anagrafiche.fn_natura_e_privato`: «dice la natura, non i dati del soggetto»),
e una seconda sede sui dati tratterebbe da privato la ditta individuale con la partita IVA non ancora scritta. Per il
reseller il caso era già chiuso: è vincolato, e il soggetto senza natura lo rifiuta `E_RUOLO_NATURA_TIPO_DET_NULL`.

**La richiesta al team DB** (`dev/db-tid`; nessun ripiego BE/FE nell'attesa):

1. `anagrafiche.trgfn_soggetti_ruoli_guard_natura_ammessa`: il soggetto senza natura si rifiuta **prima** del caso
   «ruolo libero», per ogni ruolo. Il codice c'è già, `E_RUOLO_NATURA_TIPO_DET_NULL`; al team DB decidere se la sua
   frase e la sua nota a catalogo, scritte per il ruolo vincolato, reggono per ogni ruolo. Se il codice cambia nome o
   ne nasce uno nuovo, il BE vuole policy e ripiego: lo dice il brief, e dice chi cambia per primo.
2. Le altre strade su cui un ruolo nasce (i verbi di nascita, `fn_registra_iscrizione`, le madri dei ruoli per
   azienda del giro 2): il guard le copre tutte se passano da `soggetti_ruoli`; da censire.
3. I ruoli **già nati** su un soggetto senza natura: da censire, e la migrazione dice che cosa ne fa (come `-70` per
   i reseller nati da un privato).
4. La colonna `vincolato` di `fn_nature_dettaglio_ammesse_per_ruolo`: serviva a dire «il soggetto senza natura non
   si giudica». Con D-R-36 quel lettore cade: da decidere se la colonna resta.
5. Le guide: [soggetti-e-ruoli-anagrafici](../../../guide/soggetti-e-ruoli-anagrafici.md) oggi dice «un ruolo
   vincolato dalla matrice non si assegna» al soggetto senza natura, e va portata a «nessun ruolo»; il pgTAP del caso
   (ruolo libero, soggetto senza natura: rifiuto).

**Per il BE/FE, dopo l'apply.** Il `SoggettoResolver` è già allineato: il soggetto senza natura non ha una natura fra
quelle ammesse e resta spento, per ogni ruolo. Il `config-resolver` non deve portare `vincolato`. Resta la lista:
`SoggettiRepository.list_soggetti` (e il dettaglio) uniscono la natura con una `JOIN`, quindi il soggetto senza
natura oggi non si vede e non si può completare. Passa a `LEFT JOIN`, con le colonne della natura vuote; da
verificare, prima di scrivere, i lettori della lista che danno la natura per presente. Il motivo mostrato nel
resolver («Tipo soggetto non ammesso per questo ruolo») per il soggetto senza natura non è quello giusto: vuole la
frase del codice del punto 1.

#### 6.6.11 L'analisi di D-R-36 (sessione DB, 2026-12-21)

Letta sul catalogo di scratch e dbdev, in sola lettura, prima di scrivere. Il giro che ne segue è in fondo alla sezione.

**1. D-R-36 alla lettera ferma gli utenti tecnici dei processi.** `script.fn_applica_crea_utente_tecnico` fa nascere
il soggetto del processo **senza natura**, e subito dopo il suo ruolo `PROC_AUTO`. È una decisione dichiarata, non una
svista: [brief-db-processi-automatici-identita-e-perimetro](brief-db-processi-automatici-identita-e-perimetro.md)
§4.0 e R-9. Un processo non è un'anagrafica, e le nature di persona giuridica pretendono partita IVA e codice fiscale.
`db/pgtap/anagrafiche/test-identita-tecnica.sql` fissa la matrice vuota di `PROC_AUTO`. Col guard «nessun ruolo, mai»
si fermano la creazione di un utente tecnico e i test che la usano come fixture
(`dbops.fn_pgtap_crea_emittente_operatore` e simili). §6.6.10 non nominava il caso.

**2. Che cosa D-R-36 cambia davvero.** Nel seed `PROC_AUTO` è l'unico tipo di ruolo senza matrice: per tutti gli altri
il rifiuto c'è già. Ma `config.tipi_ruoli` si gestisce dal pannello, che ammette righe nuove: un tipo di ruolo creato
lì nasce senza matrice, quindi libero, e accetta il soggetto senza natura. È questo il buco che D-R-36 chiude.

**Le strade su cui nasce un ruolo** (punto 2 della richiesta): nel database solo `script.fn_get_or_create_soggetto_ruolo`
e `script.fn_applica_crea_utente_tecnico` scrivono in `soggetti_ruoli`, e il guard `BEFORE INSERT` le copre. Le madri del
soggetto (`fn_crea_soggetto_pf`, `fn_crea_soggetto_pg`) pretendono già la natura. Una natura scritta non si svuota
(`E_CAMBIO_NATURA_VERSO_NESSUNA`), e soggetto e tipo del ruolo non si cambiano: non c'è un'altra strada.

**D-R-37 — il ruolo che non chiede la natura.** ✅ **(a)** (Tid, 2026-12-21). La domanda com'era.

* (a) **un flag su `config.tipi_ruoli`**, `natura_richiesta boolean NOT NULL DEFAULT true`, spento solo per `PROC_AUTO`.
  Il soggetto senza natura si rifiuta per ogni ruolo col flag acceso, prima della matrice. Un ruolo creato dal
  pannello nasce protetto. È la stessa forma di `privato_ammesso` (D-R-33);
* (b) `PROC_AUTO` nominato nel corpo del guard: niente colonna, ma l'eccezione sta nel codice e non nel catalogo;
* (c) una natura «processo» in `config.tipi_soggetto_dettaglio`: revoca R-9 e aggiunge una categoria anagrafica, che
  comparirebbe in ogni tendina delle nature.

Proposta: **(a)**. Precisa D-R-36 («nessun ruolo che chiede la natura»), e conferma R-9.

**D-R-38 — la colonna `vincolato`** (punto 4). ✅ Si toglie (Tid, 2026-12-21). Il guard è il suo unico lettore, e con D-R-37 (a) non la legge più: il
caso «senza natura» lo decide il flag, e per un ruolo libero `ammessa` è già vera per ogni natura. Il BE legge solo
`ammessa`. Proposta: **si toglie** da `fn_nature_dettaglio_ammesse_per_ruolo` e da `fn_nature_ammesse_per_ruolo`, nello
stesso giro. Cambia il tipo del risultato, quindi `DROP` e `CREATE`; i grant li ridà `ci_apply`.

**D-R-39 — `-70` a ogni migrazione** (aperta da §6.6.8). ✅ **No** (Tid, 2026-12-21): c'erano dati di prova, ha girato una volta e non ha trovato niente; ora il guard impedisce il caso. La guida dice che una configurazione cambiata
non tocca i ruoli che esistono: vale alla scrittura. Un controllo a ogni migrazione direbbe il contrario, e fermerebbe
un rilascio per una scelta fatta dal pannello. `-70` è già pushato e non si modifica.

**I ruoli già nati** (punto 3): nessun controllo nella migrazione, per la stessa ragione di D-R-39 (Tid). Fatto datato (2026-12-21), che non decide niente:
scratch nessuno; dbdev 24, tutti `PROC_AUTO`, quindi nessuno da sistemare. Su dbdev c'è un altro soggetto senza natura,
senza ruoli, avanzo di un test (`TST-CFPIVA-NULL-OK`).

**Il codice d'errore** (punto 1): resta `E_RUOLO_NATURA_TIPO_DET_NULL`. La frase regge per ogni ruolo («Il ruolo %s si
assegna solo a un soggetto con il tipo soggetto indicato.»); si riscrive solo la causa a catalogo, che parla del ruolo
vincolato. Il BE non ha policy né ripieghi da cambiare.

**Il giro** (sessione DB, 2026-12-21)

| File | Che cosa fa |
| --- | --- |
| `00_schema/config/20261221-25` | `config.tipi_ruoli.natura_richiesta boolean NOT NULL DEFAULT true`, col COMMENT |
| `20_code/anagrafiche/20261221-26` | il guard della nascita: il soggetto senza natura si giudica prima, dal solo flag; chi ha una natura, come prima |
| `20_code/anagrafiche/20261221-27` | `fn_nature_ammesse_per_ruolo` e `fn_nature_dettaglio_ammesse_per_ruolo` senza `vincolato` (`DROP` + `CREATE`, insieme: la seconda dipende dalla prima). §5f vieta di togliere colonne per chi chiama per posizione: qui nessuno, censito in database, BE e pgTAP. La `preCondition` pretende che nessun corpo plpgsql legga ancora la colonna: è vera dopo `-26` |
| `80_data`: `tipi_ruoli.csv` e mirror `20250812-02` | la colonna `natura_richiesta`, `false` per `PROC_AUTO` |
| `80_data`: `messaggi_errore.csv` | la causa di `E_RUOLO_NATURA_TIPO_DET_NULL`; codice e frase non cambiano |
| pgTAP | nuovo `anagrafiche/test-ruolo-natura-richiesta-v1` (11). Adeguati `config/test-totp-obbligo-v1` (35), `test-identita-tecnica` (4), `test-nature-ammesse-per-ruolo-v1`, `test-reseller-non-privato-v1`; corretta l'intestazione di `test-soggetti-ruoli-guard-natura-ammessa`, che dichiarava un caso senza natura mai scritto |
| Doc | la guida dei soggetti e ruoli; le pagine `manual/` del guard, delle due funzioni, di `soggetti`, `soggetti_ruoli`, `tipi_ruoli`, `tipi_ruoli_nature_ammesse`, `fn_crea_utente_tecnico`. Corretti i passi rimasti indietro sulla natura «svuotata», che il DB rifiuta dal 2026-11-23, anche in `fn_nature_proponibili_soggetto`, `fn_check_cambio_natura_soggetto` e `trgfn_soggetti_guard_cambio_natura` |

**La prova** (scratch `zeroerp_ruoli`, `scripts/prova_changeset.py`, i valori del CSV simulati da uno YAML nello scratchpad):
estratto eseguito per intero; il test nuovo rosso senza e verde con (11/11); verdi i quattro adeguati e quindici vicini,
fra cui `test-fn-crea-utente-tecnico` (14), `test-iscrizione-v1` (56) e `test-cambio-natura-soggetto-v1` (19). Il
mutante «nessuna eccezione per `PROC_AUTO`» muore già in `script.fn_pgtap_set_contesto_operatore`: senza D-R-37 si
fermava quasi tutta la suite. Guardrail verdi. **Non provati**: il caricamento del CSV da parte di Liquibase, e i test
come applicazione, che arrivano col runner dopo l'apply.

**La revisione** (`/verifica-db`, 2026-12-21, sessione nuova). Il corpo del guard e delle due funzioni, gli attributi, i
privilegi e i lettori di `vincolato` tornano col vivo di scratch e dbdev. Corretti: in `-27` la firma del `DROP` con
`%TYPE` (§5g) e la `preCondition` sui lettori (§11.14); nel CSV la `data_update` di `PROC_AUTO`; le due pagine `manual/`
del cambio di natura, che descrivevano ancora il passaggio per la natura vuota. Prova rilanciata: il test nuovo e undici
vicini senza rossi nuovi; col guard di prima e la sola colonna, il test nuovo ha cinque rossi (3, 4, 5, 7, 8). La
`preCondition` di `-27` rende 1 prima di `-26` e 0 dopo, quindi `prova_changeset.py` la segnala non soddisfatta finché
`-26` non è applicato: è atteso.

**Per Tid** ✅ (2026-12-21: applicato su scratch e dbdev, pgTAP verdi, doc rigenerata)

1. `migrate`, poi `ci_apply`.
2. pgTAP: il test nuovo, i quattro adeguati e `script/test-fn-crea-utente-tecnico`; meglio il runner completo, perché il
   guard sta sulla nascita di ogni ruolo.
3. La doc auto-generata (cambiano `config.tipi_ruoli`, il guard e le due funzioni), poi il commit su `dev/db-tid`.

**Per il BE/FE, una correzione a §6.6.10.** Con la `LEFT JOIN` nella lista dei soggetti entrano anche i soggetti dei
processi automatici, che oggi la `JOIN` nasconde. La lista mostra il soggetto senza natura da completare, non quello
di un processo: va escluso chi **non ha natura** e ha un ruolo con `natura_richiesta = false` (chi una natura ce l'ha si
vede già oggi, e resta). Vale la pena un test col soggetto tecnico. Le `JOIN` sono due, in `SoggettiRepository`: la lista e
il dettaglio. La lista ha due lettori in `views_soggetti.py`, l'elenco e l'**export**: vanno verificati tutti e due con la
natura vuota.

**Guide** (`scripts/guide_coinvolte.py --oggetti`, 6 oggetti, 2026-12-21):

| Guida o nota | Esito |
| --- | --- |
| [soggetti-e-ruoli-anagrafici](../../../guide/soggetti-e-ruoli-anagrafici.md) | **contraddetta, cambio di modello già deciso** (D-R-36), ✅ **aggiornata il 2026-12-21**: la natura che manca e §«La compatibilità natura ↔ ruolo» |
| [risorse-umane-e-accessi](../../../guide/risorse-umane-e-accessi.md) | **coerente** con D-R-37 (a): il processo «non e una persona», il suo ruolo è `PROC_AUTO`. Alla lettera, D-R-36 la contraddirebbe |
| [automazione-db](../../../guide/automazione-db.md), [generazione-cliente](../../../guide/generazione-cliente.md), [gestione-dei-contatti](../../../guide/gestione-dei-contatti.md); note `_cambio-di-natura`, `_guard-di-ruolo`, `_soggetto-acceso` | **coerenti**: nessuna parla del soggetto senza natura che riceve un ruolo. Lo stesso [processi-automatici-classe-e-identita](../../../guide/processi-automatici-classe-e-identita.md) e [architettura-permessi-e-autorizzazioni](../../../guide/architettura-permessi-e-autorizzazioni.md), trovate per `fn_crea_utente_tecnico` |

#### 6.6.12 La lista dei soggetti (sessione BE/FE, `dev/backend-tid`, 2026-12-21)

La richiesta di §6.6.10, corretta in fondo a §6.6.11.

| Dove | Che cosa è fatto |
| --- | --- |
| `SoggettiRepository.list_soggetti` e `get_soggetto` | `LEFT JOIN` sulla natura: il soggetto senza natura si vede e si apre, con tipo e natura vuoti. Fuori resta chi **non ha natura** e ha un ruolo con `natura_richiesta = false`, in un predicato solo per lista (export compreso) e dettaglio: il soggetto di un processo resta un 404, come prima |
| `SoggettoResolver.vue` | Il soggetto senza natura è spento con la frase del guard, che nomina il ruolo (chiave nuova `resolver.natura_mancante`) |
| `SoggettoDrawer.vue` | Completando la natura si toglie il nome dell'altra famiglia (vedi sotto) |
| Doc | `api_soggetti.md` (lista, dettaglio, `config-resolver`), la voce `SoggettoResolver` del catalogo BB frontend |

**I lettori della lista.** Elenco ed export (le celle escono vuote, provato in csv e xlsx), il `SoggettoResolver`, lo
store del FE, il tool dell'assistente (`cerca_soggetti` porta `natura` a `null`). Del dettaglio: la scheda, il tool
`dettaglio_soggetto`, il cambio di natura del PATCH. Nessuno conta sulla natura presente.

**Trovati lavorando, e corretti:**

* **Il nome del soggetto completato.** `ragione_sociale_completa` è una colonna generata e la ragione sociale vince su
  cognome e nome. Un soggetto senza natura con la ragione sociale scritta, completato come persona fisica, restava col
  nome di prima, e il form di una persona non mostra più quel campo. Il drawer, solo quando la natura passa da vuota a
  scritta, toglie il nome dell'altra famiglia. Vale per il drawer: un altro chiamante del PATCH deve mandarlo da sé.
* **La ricerca del soggetto nella pratica.** `PraticaDrawer` monta il resolver senza un ruolo: la config non si chiede,
  e ogni soggetto trovato era spento con «Tipo soggetto non ammesso per questo ruolo». Senza un ruolo ora non si giudica.
* `api_soggetti.md` descriveva ancora `tipi_modificabili_ids`, ritirato il 2026-11-15: ora dice `nature_proponibili`.

**Guide** (`scripts/guide_coinvolte.py`, 2026-12-21): [soggetti-e-ruoli-anagrafici](../../../guide/soggetti-e-ruoli-anagrafici.md)
**coerente** (prima la natura, poi i ruoli; il processo automatico non è un'anagrafica). Le altre trovate nominano le
stesse tabelle per materie che il giro non tocca: **coerenti** per assenza.

**La prova.** Sul DB vero `test_soggetto_senza_natura_db` (nuovo, 6: lista e ordinamento nei due versi, filtro, soggetto
di processo, chi ha la natura e il ruolo di processo, natura completata con gli indirizzi chiesti, export); tre mutanti
(`JOIN`, il flag ignorato, la natura ignorata) lo fanno diventare rosso. Con lui i test vicini di `anagrafiche` e
dell'assistente (236 verdi) e l'export (10). FE: gli spec di `anagrafiche` (225), fra cui `SoggettoResolver.spec.js`
(tre casi nuovi) e `SoggettoDrawer.senzaNatura.spec.js` (nuovo, 4). eslint sui componenti del soggetto, `npm run guards`,
`check_i18n_keys`, `check_classi_morte` e mypy sul repository puliti; ruff non lanciato (non c'è su questa macchina).
**Non provato a video.**

**La config del ruolo non letta** (il residuo di §6.6.9; via di Tid, 2026-12-21, a cui era capitato a video): se la
lettura falliva, il resolver spegneva ogni soggetto con «Tipo soggetto non ammesso» e lasciava «Crea nuovo» con tutte le
nature. Ora un avviso lo dice (`resolver.config_non_letta`) col pulsante «Riprova»; fino ad allora i soggetti non si
scelgono, senza un motivo falso, e «Crea nuovo» è spento col motivo vero. Lo stesso mentre la config è in lettura. E ogni
apertura riparte senza la config di quella prima.

**Per Tid.** Il commit su `dev/backend-tid`: `backend/apps/anagrafiche/db/soggetti_repository.py`,
`backend/apps/anagrafiche/tests/db/test_soggetto_senza_natura_db.py`; in `frontend/src/anagrafiche/components/`
`SoggettoResolver.vue` col suo spec, `SoggettoDrawer.vue`, `SoggettoDrawer.senzaNatura.spec.js`; i due locali;
`api_soggetti.md`, il catalogo BB frontend, `.codex/PROJECT_CONTEXT.md`, questo brief.

#### 6.6.13 La chiusura (sessione DB, 2026-12-21)

* **Il collaudo a video** è fatto da Tid (2026-12-21), e chiude i «non provato a video» di §6.6.9 e §6.6.12. La suite
  intera è verde (Tid, 2026-12-21), prima della riga qui sotto.
* **Il bollino «multi-emittente»** della lista `anagrafiche.resellers` si accende (`ui.lista_definizione`, id 128), come
  previsto in §6.6.5: chi vede più aziende apre la lista senza sceglierne una. La dichiarazione sta anche nel caso 5
  di `ui/test-lista-definizione-multi-emittente-v1`. Guida [configurazione-liste](../../../guide/configurazione-liste.md)
  §11.6: **coerente**; `gestione-commesse`, trovata per la stessa tabella: **coerente** per assenza.
* ✅ **Applicato** da Tid il 2026-12-21: `migrate` (il CSV gira da solo, `runOnChange`), test verdi, doc auto-generata
  rigenerata. Riletto su dbdev: il bollino è acceso e `dbops.vw_liste_multi_emittente_non_certificate` è a zero righe.
* **La prova** (scratch, ROLLBACK, la riga del CSV simulata): l'elenco delle liste accese coincide con quello del caso 5, e
  la vista di controllo non segnala i reseller. Da proprietario il file ha cinque rossi con e senza la riga, perché le
  due liste finte del test si accendono: il verde lo dà la corsa col ruolo dell'app. `api_resellers.md` è corretto: lista
  ed export non chiedono più l'azienda.
* **Le funzioni del brief, riscontrate** (2026-12-21, sola lettura): 22 funzioni e 2 viste, uguali fra dbdev, scratch e
  scheda auto-generata, `COMMENT` compreso; 20 funzioni anche col corpo dell'ultimo changeSet (le due `BEGIN ATOMIC` e
  le viste no: PostgreSQL ne riscrive il testo). Le due funzioni di servizio che nessuna pagina nominava,
  `fn_reseller_del_billing_account` e `fn_codice_reseller_o_nessuno`, stanno ora nella pagina di
  `fn_guard_albero_ba_reseller`.
* **Una conseguenza da sapere:** senza un'azienda scelta la lista si apre, ma la nascita vuole sempre l'azienda di
  lavoro (`E_EMITTENTE_NON_RISOLTO`, §7.6).

---

## 7. Il giro 2 — il ruolo per azienda (decisioni di Tid, 2026-12-19)

✅ Fatto il 2026-12-19 nella forma del §7.6. Nasce alla verifica del giro 1. Il reseller lavora sempre per un'azienda, ma oggi
`resellers` non ne nomina nessuna: tutti gli operatori vedono tutti i reseller. Niente impedisce poi a un billing account
dell'azienda A di prendere un reseller che lavora solo con B. D-R-5 si era chiusa (2026-12-16) dicendo
«il reseller sta sul billing account, che il perimetro ce l'ha»: il billing account sì, l'anagrafica dei reseller no.

**La storia delle decisioni.** La decisione ⭐ «Il soggetto non ha un emittente fiscale» (guida
`soggetti-e-ruoli-anagrafici`; nata in [brief-db-perimetro-emittente-liste-e-gerarchia-ba](brief-db-perimetro-emittente-liste-e-gerarchia-ba.md)
§3.5, 2026-08-17) **resta per il soggetto**: l'anagrafica è comune, e «un soggetto sta sotto un solo emittente» resta
falsa. La parte della guida che dice che l'emittente non sta su `soggetti_ruoli` si **completa**: per i tipi di
ruolo che lo dichiarano, il ruolo ha le sue aziende in una tabella di collegamento. Oggi
`soggetti_ruoli` ha `UNIQUE (soggetto_id, tipo_ruolo_id)`: un ruolo per tipo, valido per tutte le aziende. La
colonna sul ruolo è scartata per questo motivo, e lo schema dei titoli IVA è scartato da Tid (il titolo IVA appartiene
al soggetto, qui la domanda è a chi appartiene il ruolo).

### 7.1 Le decisioni (Tid, 2026-12-19)

* **D-R-10 — un collegamento generico ruolo–azienda.** Una tabella sola, per esempio
  `anagrafiche.soggetti_ruoli_emittenti`: il ruolo (FK a `soggetti_ruoli`), l'azienda (FK a `emittenti_fiscali`,
  sull'id del ruolo come le altre colonne `emittente_soggetto_ruolo_id`), coppia unica, `attivo` e `obsoleto_dal`.
  Dice solo «questo ruolo lavora con questa azienda». I dati per azienda propri di un ruolo (per esempio la provvigione del
  reseller presso A), se serviranno, staranno in una figlia della specializzazione che punta al collegamento.
* **D-R-11 — quali ruoli lo usano lo dice il vocabolario.** Un flag su `config.tipi_ruoli` (per esempio
  `per_emittente`). Un guard solo rifiuta il collegamento di un tipo senza flag. Un ruolo che diventa per azienda si
  accende con una riga di seed, senza tabelle nuove.
* **D-R-12 — il perimetro con un predicato solo.** Una funzione dice se un ruolo è nel perimetro emittente
  dell'operatore (almeno un collegamento valido verso un'azienda del suo scope), e le policy delle specializzazioni
  per azienda la chiamano, a partire da `resellers`. Si nasconde il **ruolo**, non il soggetto: il soggetto resta
  anagrafica comune (nascondere anche quello è la D-13 di [sviluppare-privacy-gdpr](../../work-in-progress/sviluppare-privacy-gdpr.md), un altro cantiere).
* **D-R-13 — il cliente resta fuori.** La sua azienda è quella del billing account: un collegamento sarebbe una
  seconda fonte. Per `CL` il flag è spento.
* **D-R-14 — il ritiro sta sul collegamento.** Il reseller smette con A e continua con B. `resellers.obsoleto_dal`
  (nato nel giro 1, `20261218-01`) si ritira: il guard del billing account (`20261218-12`) e
  `vw_soggetti_ruoli_stato` (`20261218-08`) leggono il ritiro del collegamento verso l'azienda del billing account.
* ⚠️ **D-R-10, D-R-14, D-R-15** sono da rileggere dopo D-R-25 (2026-12-19, §7.5): il reseller è una riga per azienda.
* **D-R-15 — il reseller del billing account è collegato all'azienda del billing account.** Il guard scatta quando
  si assegna il reseller, quando il billing account cambia azienda e quando nasce il figlio sotto un padre; la
  fattura lo eredita dal billing account. `fn_crea_reseller` crea il collegamento con l'azienda di chi lo crea
  (la regola di `script.fn_get_ba_nuovo_emittente_sr_id`); il super admin ne aggiunge altri.

* **D-R-16 — i ruoli per azienda** (Tid, 2026-12-19). Col flag: reseller (`RE`), fornitore (`FO`), venditore (`VE`),
  distributore (`DI`), i ruoli del rapporto commerciale. Senza flag: vettore (`VT`), PSP e istituto di credito (`BANK_B`),
  servizi che più aziende usano in comune; cliente (`CL`, D-R-13); emittente fiscale, gestore e processo automatico, per natura; risorse umane,
  che hanno già il loro perimetro (l'assegnazione degli operatori). Ogni specializzazione accesa prende la policy di
  D-R-12 e il collegamento alla nascita (D-R-15); il guard sul documento vale dove il documento nomina il ruolo (per il
  fornitore: ordini e DDT d'acquisto, da censire).

### 7.2 Il piano

* [x] Le decisioni D-R-10 … D-R-15 (Tid, 2026-12-19)
* [x] D-R-16: `RE`, `FO`, `VE`, `DI` per azienda; `VT`, `PSP` e `BANK_B` no (Tid, 2026-12-19)
* [x] Verifica critica sul catalogo (sessione DB, 2026-12-19; §7.3)
* [x] Le vesti (D-R-22) e il censimento dei lettori di `soggetti_ruoli`, con le 4 viste da proprietario (D-R-23) (2026-12-19; §7.4)
* [x] D-R-17 (a), D-R-18 di conseguenza, D-R-19 (a), D-R-20 (attivo e ritiro), D-R-21 come proposta (Tid, 2026-12-19)
* [x] (2026-12-19; §7.5) Censimento per `FO`, `VE`, `DI`: le tabelle di specializzazione, le loro policy, i documenti che li nominano e la regola dell'azienda del documento
* [x] (2026-12-19; §7.5) Prima del giro: `scripts/guide_coinvolte.py` su `soggetti_ruoli`, `tipi_ruoli`, `resellers`, `billing_account`,
  `vw_soggetti_ruoli_stato`, con l'esito in testata. La guida `soggetti-e-ruoli-anagrafici` §«Il soggetto non ha un
  emittente fiscale» va completata (D-R-10), e `emittenti-fiscali` prende il collegamento
* [x] (2026-12-19; §7.5) Censimento: i lettori di `resellers.obsoleto_dal` (giro 1) e le policy di `anagrafiche` da raccordare al predicato
* [x] D-R-24 (a); D-R-25: un reseller per azienda; D-R-26 cade (Tid, 2026-12-19, notte; §7.5)
* [x] (2026-12-19) D-R-27 e D-R-28 (Tid; §7.5); il giro riscritto sul modello nuovo è il §7.6
* [x] (superata dal §7.6, 2026-12-19) pgTAP rosso, costruito: il reseller di B invisibile all'operatore di A; il billing account di A rifiutato col
  reseller di B; il cambio d'azienda del billing account rifiutato se il reseller non è collegato alla nuova; il
  ritiro presso A che non tocca B; il collegamento di un tipo senza flag rifiutato; il cliente senza collegamento
* [x] (2026-12-19) Via di Tid e range dei changeSet: §7.6
* [x] (2026-12-19, §6.5 riscritto) La richiesta al BE: il picker del reseller (§6.5 punto 3) mostra solo i reseller dell'azienda del billing account;
  la gestione dei collegamenti di un ruolo; il ritiro per azienda al posto di `resellers.obsoleto_dal`
* [x] (2026-12-21, avviso di P-14 corretto sul modello di D-R-25) [sviluppare-privacy-gdpr](../../work-in-progress/sviluppare-privacy-gdpr.md) P-14: la premessa «i ruoli sono per emittente» diventa vera solo per i tipi col flag

### 7.3 La verifica critica (sessione DB, 2026-12-19)

Riletto il §7 contro il catalogo dello scratch (`zeroerp_ruoli`) e contro le guide di `scripts/guide_coinvolte.py` (sette
oggetti, dieci guide e quattro note; gli esiti per guida si scrivono in testata all'avvio del giro). Il modello di
D-R-10 … D-R-16 regge sul reseller; cinque punti sono domande per Tid, quattro sono buchi del piano.

**Le domande (D-R-17 … D-R-21)** — ✅ decise da Tid il 2026-12-19:

* **D-R-17: (a).** Il predicato sta su `anagrafiche.soggetti_ruoli`, per i tipi col flag. Le specializzazioni per
  azienda (`resellers`, `fornitori`) prendono **lo stesso** predicato, la stessa funzione: senza, una lettura diretta di
  `resellers` mostrerebbe ancora codice e descrizione di tutti. Nel giro si decide, veste per veste, che cosa vedono
  `CLIENTE`, `FORNITORE_PORTALE` e `API_CLIENT`, e si censiscono i lettori di `soggetti_ruoli` (le FK non ne sono toccate:
  il controllo di una FK non passa dalla RLS; le DEFINER leggono da proprietario).
* **D-R-18: chiusa da D-R-17.** La vista parte da `soggetti_ruoli`: la riga nascosta lì non arriva alla vista, e la
  specializzazione, con lo stesso predicato, è visibile ogni volta che il ruolo lo è. Un ruolo visibile con
  `acceso = false` torna a voler dire «spento».
* **D-R-19: (a).** La funzione `(ruolo, azienda)` per il picker.
* **D-R-20: il collegamento ha i due stati della guida «uso di obsoleto».** `attivo = false` (spento) si può solo se
  nessun billing account dell'azienda ha quel ruolo: il block del buco 3, a mano. `obsoleto_dal` (ritirato) lascia i
  billing account che ci sono e toglie il ruolo dal nuovo. Il predicato di visibilità conta i collegamenti **accesi**,
  ritirati compresi; il ritiro lo legge solo il picker (D-R-19).
* **D-R-21: come proposta.** `FO` prende flag, collegamento e policy; il guard sul documento d'acquisto è un requisito
  del cantiere acquisti. La veste `FORNITORE_PORTALE` resta com'è.

Le domande com'erano:

* **D-R-17 — dove si nasconde il ruolo di venditore e distributore.** D-R-12 mette il predicato nelle policy delle
  specializzazioni, ma `VE` e `DI` una specializzazione non ce l'hanno (`config.tipi_ruoli.entita_tabella` vuota; la
  guida dei ruoli: «nessun interruttore li spegne»). Col solo D-R-16 il loro collegamento esiste e non nasconde niente.
  Strade: (a) la policy su `anagrafiche.soggetti_ruoli`, per i tipi col flag: una sede per tutti i ruoli per azienda,
  e chiude anche D-R-18; ma `soggetti_ruoli` oggi non ha RLS, è il padre di una trentina di FK e lo leggono tutte le
  liste dei documenti, e i ruoli applicativi diversi da `OPERATORE` (`CLIENTE`, `FORNITORE_PORTALE`, `API_CLIENT`) vanno
  decisi uno per uno; (b) `VE` e `DI` prendono flag e collegamento, e la visibilità arriva con la loro
  specializzazione, dichiarandolo; (c) escono da D-R-16 finché non hanno una specializzazione.
* **D-R-18 — il ruolo nascosto non deve sembrare spento.** `vw_soggetti_ruoli_stato` è `security_invoker` e parte da
  `soggetti_ruoli` con una `LEFT JOIN` sulle specializzazioni: con la RLS sulla sola `resellers`, il reseller di B,
  per l'operatore di A, resta nella vista con `acceso = false` (il `COALESCE` della riga mancante). Il picker non lo
  propone, ma ogni altro lettore legge «spento» un ruolo che è acceso, e `soggetti_ruoli` continua a dire che il
  soggetto ha il ruolo `RE`. «Si nasconde il ruolo» (D-R-12) vuol dire anche la riga della vista: con (a) di D-R-17 viene
  da sé, con (b) o (c) la vista filtra i tipi col flag sul predicato.
* **D-R-19 — «si sceglie per il nuovo» diventa una risposta per azienda.** D-R-14 fa leggere alla vista il ritiro del
  collegamento «verso l'azienda del billing account», ma la vista ha una riga per ruolo e nessun billing account;
  `utilizzabile` per un tipo col flag dipende dall'azienda. Strade: (a) una funzione `(ruolo, azienda)` che il picker
  chiama con l'azienda del billing account, e la vista dice `ritirato` quando il ruolo è ritirato presso tutte le aziende
  dove è collegato; (b) una riga per ruolo e azienda nella vista, per i tipi col flag: cambia la grana di una vista che
  leggono il picker del vettore, quello del PSP e il guard del conto bancario. Proposta: (a).
* **D-R-20 — che cosa vuol dire «collegamento valido» nel predicato.** D-R-12 dice «almeno un collegamento valido». Se
  il ritirato non conta, il reseller ritirato presso A sparisce agli operatori di A mentre i billing account di A
  continuano a portarlo e le loro fatture a stamparlo. La guida «uso di obsoleto» dice che il ritiro toglie dal nuovo,
  non dall'esistenza. Proposta: il predicato conta i collegamenti **accesi**, ritirati compresi; il ritiro decide solo
  il picker (D-R-19).
* **D-R-21 — il fornitore e i documenti d'acquisto, che un'azienda non ce l'hanno.** `acquisti.ordini` e `acquisti.ddt`
  non hanno una colonna dell'azienda, e la loro RLS è solo quella del portale fornitore. Il guard di D-R-16 «sul
  documento che nomina il ruolo» per il fornitore non ha con che cosa confrontarsi. Proposta: `FO` prende flag,
  collegamento e policy in questo giro; il guard sul documento d'acquisto si scrive come requisito del cantiere
  acquisti, che deve dare l'azienda ai suoi documenti. A margine, la veste `FORNITORE_PORTALE` non è per azienda (il
  `CHECK` di `identita_digitali` dà l'azienda alla sola veste `CLIENTE`): il fornitore collegato alla sola A, dal
  portale, vede gli ordini di tutte le aziende. Da dire se va bene.

**I buchi del piano** (non chiedono decisioni, entrano nel giro)

1. **L'ordine con la richiesta al BE.** La testata fa partire il BE col §6.5 prima del giro 2, ma il giro 2 ritira
   `resellers.obsoleto_dal` e restringe il picker: il punto 3 del §6.5 (il ritiro scrivendo la data, il picker sulla
   vista) costruirebbe due pezzi destinati a sparire. I punti 1, 2 e 4 restano validi; il punto 3 aspetta il giro 2,
   tranne la nascita con `fn_crea_reseller`, che non cambia firma.
2. **Il guard di D-R-15 si giudica al COMMIT.** L'azienda del billing account sta nel collegamento
   `emittenti_fiscali_billing_account`, che nasce dopo il billing account, prima sulla predefinita, e che
   `fn_crea_billing_account`, senza sessione, sposta poi sull'azienda chiesta (nota `_emittente-del-billing-account`:
   è il limite dichiarato dei guard immediati di albero e istanza). Un guard immediato rifiuterebbe il billing account
   creato da un batch per l'azienda B col reseller di B. Il guard è un constraint trigger `DEFERRABLE INITIALLY
   DEFERRED`, su `billing_account` (reseller, padre) e su `emittenti_fiscali_billing_account` (cambio d'azienda).
3. **Il collegamento che un billing account usa non si spegne e non si cancella.** Nessuna FK lega il billing account
   al collegamento (l'azienda sta in un'altra tabella): l'automazione non genera il block, e spegnere o cancellare il
   collegamento A lascerebbe i billing account di A con un reseller non collegato. Serve un guard a mano sul
   collegamento, che conti tutti i billing account dell'azienda con quel reseller, come D-R-4 (il ritiro si fa con la
   data).
4. **La RLS di `resellers` per chi scrive.** La policy di scrittura non può pretendere un collegamento che nasce dopo
   la riga: `fn_crea_reseller` scrive il collegamento **prima** della specializzazione (la FK del collegamento va a
   `soggetti_ruoli`, non a `resellers`), e la policy d'inserimento è separata, come `rls_billing_account_ef_whitelist_ins`.
   I lettori di oggi, censiti sul catalogo: `fn_codice_reseller_o_nessuno` (INVOKER dal `-19`, chiamata da un guard
   DEFINER: legge da proprietario e regge, ma il suo COMMENT «`resellers`, senza RLS» diventa falso e si riscrive),
   `vw_soggetti_ruoli_stato` (D-R-18), `trgfn_resellers_gen_codice` e `trgfn_resellers_guard_ruolo_reseller` (sulla
   tabella stessa). Nessuna vista né funzione `BEGIN ATOMIC` in `pg_depend`. Lato BE, chi legge `resellers` con una
   veste diversa da `OPERATORE` non vedrà più niente: va nella richiesta («censisci i lettori di `resellers`»).

**Il resto.** D-R-14 revoca in parte D-R-3 (2026-12-16, il ritiro con la data su `resellers`): D-R-3 si marca. Il nome:
le tabelle di collegamento con l'azienda sono `emittenti_fiscali_billing_account`, `_utilities` e `_porte`, quindi
`anagrafiche.emittenti_fiscali_soggetti_ruoli`. Nessun argomento del §7 poggia su una misura.

### 7.4 Le vesti e i lettori di `soggetti_ruoli` (sessione DB e Tid, 2026-12-19)

Il seguito di D-R-17: la policy sta su `soggetti_ruoli` e sulle specializzazioni per azienda, e qui si dice chi vede che
cosa e chi ne è toccato. Letto sul catalogo dello scratch.

**Il filtro tocca solo i tipi col flag** (`RE`, `FO`, `VE`, `DI`, D-R-16). Gli altri ruoli (cliente, vettore, azienda,
istituto di credito, PSP, gestore, risorsa umana, processo automatico) restano visibili a tutti come oggi. Il precedente
è `anagrafiche.identita_digitali`: `rls_identita_digitali_ef_whitelist` filtra le vesti `CLIENTE` per azienda,
`rls_identita_digitali_non_cliente` lascia vedere a tutti le altre.

**D-R-22 — che cosa vede ogni veste dei ruoli col flag.** ✅ (Tid, 2026-12-19)

| Veste | Vede | Perché |
| --- | --- | --- |
| `OPERATORE` | i ruoli con almeno un collegamento acceso verso un'azienda del suo perimetro (D-R-12, D-R-20) | il perimetro dell'operatore, come sul billing account |
| `CLIENTE` | nessuno | il cliente non legge l'elenco dei fornitori o dei reseller della sua azienda; le liste uniscono `soggetti_ruoli` in `LEFT JOIN` e non perdono righe, resta vuoto il nome (l'agente dell'ordine). ⚠️ Se l'area clienti mostra l'agente o il reseller, il BE lo dice, e la veste vede i soli ruoli nominati dai suoi documenti |
| `FORNITORE_PORTALE` | il proprio ruolo | il portale deve trovare il fornitore stesso; il perimetro è quello delle policy di `acquisti.ordini` e `acquisti.ddt` (`script.fn_get_identita_sr_perimetro`, `script.fn_scope_sr_perimetro`) |
| `API_CLIENT` | nessuno | non compare oggi in nessuna policy: sulle tabelle con RLS non vede già niente, come sul billing account |
| nessuna veste (job, batch, manutenzione) | nessuno | come sul billing account oggi: i processi leggono da funzioni DEFINER |

La policy d'inserimento è separata (buco 4 del §7.3); il predicato è uno, e lo chiamano `soggetti_ruoli`, `resellers` e
`fornitori`.

**Il censimento dei lettori di `soggetti_ruoli`** (catalogo dello scratch, 2026-12-19: `pg_depend` sulle viste, `prosrc`
e `pg_depend` sulle funzioni)

| Lettore | Esito |
| --- | --- |
| Le FK verso `soggetti_ruoli` (una trentina) | non ne dipendono: il controllo di una FK non passa dalla RLS |
| 16 funzioni DEFINER | non ne dipendono: leggono da proprietario, senza `FORCE` |
| 29 viste `security_invoker` (le liste e i cruscotti di `vendite`, `vw_soggetti_ruoli_stato`, `vw_psp_dettaglio`, `vw_vettori_dettaglio`, `vw_accessi_*`, `vw_iscrizioni_lista`, `dbops.vw_operatori_senza_emittente`, `dbops.vw_diag_v_clienti_links`) | quelle che uniscono agente, reseller, fornitore, mittente o destinatario lo fanno in `LEFT JOIN`, sul ruolo del cliente, dell'azienda, del vettore o del mittente, tipi senza flag: non ne dipendono. L'unico tipo col flag è l'agente di `vendite.vw_ordini_lista` (`VE`): l'operatore lo vede, perché l'agente è collegato all'azienda dell'ordine (D-R-16), il cliente no (D-R-22). ⚠️ Il controllo è stato fatto sulle viste che nominano quelle colonne: nel giro si rileggono tutte e 29 |
| ⚠️ 4 viste **senza** `security_invoker`: `anagrafiche.vw_fornitori_dettaglio`, `vw_soggetti_ruoli_dettaglio`, `vw_conti_bancari_per_ruolo`, `vw_indirizzi_resolved_base` | **si adeguano**: leggono da proprietario e scavalcherebbero il filtro (i fornitori di B all'operatore di A). **D-R-23** ✅ (Tid, 2026-12-19): passano a `security_invoker` nel giro, con il censimento dei loro lettori, che da quel momento vedono le righe col perimetro di chi chiama |
| 90 funzioni INVOKER | cambia qualcosa solo quando un operatore di A usa un ruolo di B: il controllo legge «non esiste» invece del suo errore. Nel giro si passano una per una, e si decide dove serve l'errore proprio (`D-R-15`, `E_…` del collegamento) |
| Backend: 37 file nominano `soggetti_ruoli` | va nella richiesta al BE: «censisci i lettori di `soggetti_ruoli`, `resellers` e `fornitori` che contano di vedere tutti i ruoli», e la risposta sull'area clienti (D-R-22) |

### 7.5 Il censimento prima del giro (sessione DB, 2026-12-19, sera)

Fatto all'avvio del giro 2, sul catalogo dello scratch (`zeroerp_ruoli`). Chiude le tre voci di censimento del §7.2;
porta tre domande per Tid (D-R-24 … D-R-26) e cinque buchi del piano. Il giro non parte finché D-R-24 non è decisa:
cambia la forma della policy.

**Le guide** (`scripts/guide_coinvolte.py --oggetti`, undici oggetti: `soggetti_ruoli`, `tipi_ruoli`, `resellers`,
`fornitori`, `billing_account`, `emittenti_fiscali_billing_account`, `vw_soggetti_ruoli_stato` e le quattro viste di
D-R-23). Dodici guide e cinque note; gli esiti sono nella testata, sotto «Giro 2».

**`FO`, `VE`, `DI`: chi li nomina** (FK verso `soggetti_ruoli` e `fornitori`, `prosrc` delle funzioni)

| Tipo | Specializzazione | Chi lo nomina | Nel giro |
| --- | --- | --- | --- |
| `FO` | `fornitori` (nessuna RLS) | `acquisti.ordini.soggetto_ruolo_id`, `acquisti.ddt.mittente_soggetto_ruolo_id`; il conto del ruolo; la veste `FORNITORE_PORTALE`; `fn_check_fornitore_attivo`, `fn_guard_fornitore_attivo` | flag, collegamento, policy su `fornitori`; il guard sul documento è del cantiere acquisti (D-R-21) |
| `VE` | nessuna | il solo `vendite.ordini.agente_soggetto_ruolo_id` (l'agente), e `vendite.vw_ordini_lista` | flag, collegamento; il guard sull'ordine (buco 6) |
| `DI` | nessuna | nessuno: nessuna FK, nessuna funzione | flag e collegamento, niente altro |

`VE` e `DI` non hanno una madre: nascono da `script.fn_get_or_create_soggetto_ruolo`, chiamata dal BE o da un verbo.

**I lettori di `resellers.obsoleto_dal`** (D-R-14): la vista `vw_soggetti_ruoli_stato` (`20261218-08`), il trigger
`trg_billing_account_a10_reseller_non_ritirato_ins_upd` (`20261218-12`, il generico
`dbops.trgfn_child_requires_non_obsolete_parent`), il pgTAP `anagrafiche/test-reseller-billing-account-v1.sql` (casi
del ritiro). Nessuna funzione. Il trigger si ritira: lo sostituisce il guard differito di D-R-15, che legge il ritiro
sul collegamento. La colonna si toglie **dopo** i suoi lettori, e la guida «uso di obsoleto» la toglie dall'elenco.

**Le policy da raccordare al predicato.** Oggi `soggetti_ruoli`, `resellers` e `fornitori` hanno la RLS spenta e
nessuna policy: nascono tutte nel giro. Nessuna policy esistente nomina i ruoli col flag.

**Un fatto tecnico che decide D-R-24** (provato sullo scratch in transazione annullata, 2026-12-19): sotto RLS, un
`INSERT … RETURNING` controlla la riga nuova con la policy di **lettura**, **prima** dei trigger `AFTER`. Un ruolo
che si vede solo col suo collegamento non si può creare con `RETURNING` nemmeno se un trigger crea il collegamento
nella stessa istruzione: «la nuova riga viola la politica di sicurezza». `script.fn_get_or_create_soggetto_ruolo`, da
cui nascono tutti i ruoli, è INVOKER e usa `RETURNING`.

**Le decisioni** (Tid, 2026-12-19, notte)

* **D-R-24: (a).** Un ruolo dei tipi col flag che nessuna azienda ha preso lo vedono tutti. Il collegamento con
  l'azienda di chi crea lo scrive un trigger sul ruolo, per ogni strada di nascita; il riporto riguarda i soli
  reseller dei billing account.
* ⚠️ ~~**D-R-25: (b)**~~ (registrata e corretta da Tid la stessa notte). **D-R-25, la decisione: né (a) né (b).** L'operatore
  di A che dà il ruolo di reseller a un soggetto che è reseller per B fa **nascere un reseller nuovo, per A**: la
  specializzazione è **una riga per azienda**, sullo stesso ruolo, come la veste `CLIENTE` di `identita_digitali`
  (una per azienda, `emittente_soggetto_ruolo_id`). Due reseller dello stesso soggetto hanno due codici, due
  descrizioni, due ritiri. **È un cambio di modello** rispetto a D-R-10 (2026-12-19: il collegamento generico, e i dati
  per azienda in una figlia della specializzazione) e a D-R-3 (2026-12-16: la FK del billing account e della fattura
  verso `resellers(soggetto_ruolo_id)`, che non è più unica). Le conseguenze sono nella sezione sotto.
* **D-R-26: cade con D-R-25.** La riga del reseller ha la sua azienda, e lo storico la congela col modo `EF` che
  esiste già: nessun modo nuovo (Tid, 2026-12-19).

**Le conseguenze di D-R-25 sul reseller** (sessione DB, 2026-12-19, da confermare con D-R-27 e D-R-28)

* `resellers` prende `emittente_soggetto_ruolo_id` (FK verso `emittenti_fiscali(soggetto_ruolo_id)`), e l'unicità
  passa da `soggetto_ruolo_id` a `(soggetto_ruolo_id, emittente_soggetto_ruolo_id)`.
* Il billing account e la fattura non possono più puntare a `resellers(soggetto_ruolo_id)`: puntano alla riga del
  reseller (`resellers.id`), e la colonna, per la regola dei nomi, diventa `reseller_id`. Si rivedono i lettori del
  giro 1: `fn_build_fattura_key`, la testata della fattura, i guard dell'albero e del primo documento, il verbo
  `fn_assegna_reseller_billing_account`, la vista dello stato.
* D-R-15 diventa un confronto sulla riga: l'azienda del reseller è l'azienda del billing account, al COMMIT.
* D-R-14 si risolve da sé: `resellers.obsoleto_dal` **resta**, ed è già il ritiro presso un'azienda.
* La RLS di `resellers` è la forma standard `ef_whitelist` sulla sua colonna: non serve il predicato sui collegamenti.
* Il reseller conta nel ruolo come il cliente: più righe per ruolo, lo stato è della singola riga
  (`vw_soggetti_ruoli_stato`, la guida dei ruoli).

**Le decisioni che ne nascono** (Tid, 2026-12-19, notte)

* **D-R-27: (a).** Anche il fornitore sarà una riga per azienda.
* **D-R-28: (c).** Venditore e distributore come il reseller: una specializzazione per azienda.
* **Il perimetro del giro 2: il solo reseller.** Fornitore, venditore e distributore «al momento opportuno»: sono uno
  sviluppo futuro, non questo giro. Alla chiusura del brief passano a un brief nuovo, «aperto, non iniziato».

Le domande com'erano:

* **D-R-27 — il fornitore segue il reseller?** Con D-R-16 e D-R-21 il fornitore è per azienda. Strade: (a) anche lui
  una riga per azienda: codice, condizioni di pagamento, rating, stato e qualifica sono di quell'azienda; (b) resta
  una riga per ruolo, e l'azienda gliela dà il collegamento generico di D-R-10.
* **D-R-28 — venditore e distributore**, che una specializzazione non ce l'hanno. Se reseller e fornitore portano
  l'azienda sulla loro riga, il collegamento generico di D-R-10 e la policy su `soggetti_ruoli` di D-R-17 resterebbero
  per loro soli. Strade: (a) restano così, per `VE` e `DI`; (b) escono da D-R-16 finché non hanno una specializzazione,
  e il collegamento generico non nasce; (c) nasce per loro una specializzazione per azienda, come il reseller.

* **Il range:** dal primo numero libero del `20261219`, dopo D-R-26 (Tid, 2026-12-19).

Le domande com'erano:

* **D-R-24 — il ruolo col flag che non ha ancora un collegamento.** Strade:
  * (a) **lo vedono tutti**: un ruolo che nessuna azienda ha preso è comune, come i ruoli senza flag. La nascita
    resta com'è (anche dall'app, con `RETURNING`), e il collegamento con l'azienda di chi crea lo scrive un trigger
    sul ruolo, come `trg_billing_account_z90_link_ef` per il billing account: D-R-15 vale per ogni strada, non per le
    sole madri. Un tipo che prende il flag dopo non nasconde i ruoli che ha già. Il riporto serve solo dove una regola
    lo chiede: i reseller dei billing account, collegati alle aziende di quei billing account (D-R-15), con
    `obsoleto_dal` copiato. Conseguenza da accettare: togliere l'ultimo collegamento, se nessun billing account lo
    usa, rende il ruolo di nuovo comune;
  * (b) **non lo vede nessuno**: la nascita passa da un verbo DEFINER (`fn_get_or_create_soggetto_ruolo` lo diventa,
    e scrive ruolo e collegamento), un `INSERT … RETURNING` diretto dell'app su un tipo col flag si rompe, e il
    riporto collega ogni ruolo esistente dei quattro tipi a tutte le aziende accese, per non nasconderlo a chi lo vede
    oggi.

  Proposta: (a). Non tocca la nascita, e il perimetro riguarda solo i ruoli che un'azienda ha preso.
* **D-R-25 — il ruolo che il soggetto ha già, presso un'altra azienda.** L'operatore di A crea il fornitore, o dà il
  ruolo di venditore, a un soggetto che quel ruolo ce l'ha solo con B. Oggi `fn_get_or_create_soggetto_ruolo` non lo
  vede, prova a crearlo, e la seconda lettura dopo l'`unique_violation` non lo trova: `E_SOGGETTI_RUOLI_RACE`, una
  frase sbagliata. D-R-15 dice che le altre aziende le aggiunge il super admin. Strade: (a) un errore proprio («il
  soggetto ha già questo ruolo con un'altra azienda: lo collega chi gestisce gli accessi»), con la ricerca da DEFINER;
  (b) il verbo lo collega anche ad A da solo, e ogni operatore estende un ruolo alla sua azienda: revoca in parte
  D-R-15. Proposta: (a), la conseguenza di D-R-15. Il messaggio non nomina l'altra azienda.
* **D-R-26 — lo storico di `resellers` e `fornitori`.** La mappa `dbops.storico_scope_policy` dà a ogni versione
  **un** perimetro congelato (`EF`, `SR`, `BA`, `PADRE`, `COPPIA`) o nessuno (`NESSUNO`, con la ragione). Un ruolo per
  azienda ne ha più d'uno, e cambia nel tempo. Strade: (a) `NESSUNO`, dichiarato: la storia di codice, descrizione,
  rating e stato la vede ogni operatore, anche quella dei ruoli che non vede; (b) un modo nuovo, `RUOLO`, che in
  lettura chiede al predicato i collegamenti di **oggi** (non congelati): «la storia di una riga protetta è la stessa
  informazione della riga» (linee guida SQL §10.1). Proposta: (b); costa un modo nel generatore di
  `dbops.fn_storico_arma_scope`.

**I buchi del piano** (seguono il §7.3; non chiedono decisioni)

* **5. I guard del soggetto che leggono i suoi ruoli devono vederli tutti.** Il soggetto non ha perimetro, e un guard
  INVOKER, con la policy accesa, salterebbe i ruoli di un'altra azienda: è la regola delle linee guida SQL §10.5
  («un guard su una tabella senza perimetro che legge tabelle sotto policy non può essere INVOKER»). Censiti:
  `fn_check_cambio_natura_soggetto` (la natura nuova non ammessa dal fornitore di B passerebbe),
  `trgfn_soggetti_guard_ruoli_accesi` (si spegnerebbe il soggetto col fornitore di B acceso; legge
  `vw_soggetti_ruoli_stato`), `trgfn_soggetti_guard_obbligatori_ruoli` e
  `fn_indirizzi_obbligatori_mancanti_soggetto_e_ruoli` (gli indirizzi obbligatori del ruolo di B non si
  controllerebbero). Diventano DEFINER, o leggono da un building block DEFINER. Gli altri INVOKER si passano uno per
  uno nel giro (§7.4).
* **6. L'agente dell'ordine non è controllato.** Nessun guard dice che `vendite.ordini.agente_soggetto_ruolo_id` è un
  ruolo `VE`: oggi passa qualunque ruolo. Il guard di D-R-16 sull'ordine controlla il tipo e il collegamento acceso
  con l'azienda dell'ordine. È un difetto di oggi, chiuso nello stesso guard.
* **7. Il collegamento stesso ha un perimetro.** Nomina un'azienda: la policy `ef_whitelist` sulla sua colonna. Il
  predicato non lo legge sotto quella policy: lo chiede a un risolutore DEFINER per chiave, come
  `script.fn_resolve_emittente_fiscale_id` (§10.3), così la policy di `soggetti_ruoli` non ne esegue un'altra per riga.
* **8. Il flag non si spegne su un tipo che ha collegamenti**: un guard su `config.tipi_ruoli`, altrimenti i
  collegamenti restano su un tipo che non li ammette.
* **9. Le quattro viste di D-R-23, i lettori**: `script.fn_get_conto_bancario_predefinito`,
  `script.fn_get_indirizzi_by_ruolo`, `script.fn_get_soggetto_dati_by_ruolo`, `vendite.fn_snapshot_intestazione_fattura`
  (la fattura legge cliente ed emittente, tipi senza flag: non ne dipende), e le tre viste
  `vw_indirizzi_resolved_all`, `_ruolo`, `_soggetto` sopra `vw_indirizzi_resolved_base`.

Fatto datato (2026-12-19), che non decide niente: sullo scratch nessun ruolo dei quattro tipi; su dbdev tre ruoli `FO`,
nessun billing account con un reseller, nessun ordine con l'agente, quattro aziende.

⚠️ **Superato dal §7.6** (D-R-25, 2026-12-19). **Il giro, a grandi linee** (dopo D-R-24 … D-R-26): il flag e il suo seed; la tabella del collegamento con la sua
policy; il predicato (un risolutore DEFINER e una funzione di scope pura, perimetro e tipi col flag in sottoquery); le
policy su `soggetti_ruoli`, `resellers`, `fornitori`, separate per l'inserimento; la nascita del collegamento; i guard
(tipo col flag, flag spento, collegamento usato, D-R-15 differito, agente dell'ordine); il riporto; `vw_soggetti_ruoli_stato`
e la funzione del picker; le quattro viste; i guard del soggetto DEFINER; `fn_get_or_create_soggetto_ruolo` (D-R-25); i
verbi del collegamento; lo storico (D-R-26); il ritiro di `resellers.obsoleto_dal` e del trigger `-12`. Stima: una
quarantina di changeSet.

### 7.6 Il giro 2 sul modello nuovo: un reseller per azienda (sessione DB, 2026-12-19, notte)

**Che cosa resta delle decisioni del §7.** D-R-10 (il collegamento generico), D-R-11 (il flag), D-R-12, D-R-17,
D-R-18, D-R-20 e D-R-24 (il perimetro sui collegamenti e su `soggetti_ruoli`) **cadono** con D-R-25: l'azienda sta sulla
riga del reseller, e `soggetti_ruoli` resta senza RLS. D-R-13 (il cliente fuori) resta. D-R-14 (il ritiro per azienda)
si fa con `resellers.obsoleto_dal`, che resta. D-R-15 resta: il reseller del billing account è della sua azienda, e
`fn_crea_reseller` lo crea per l'azienda di chi lo crea. D-R-16, D-R-21, D-R-23 passano allo sviluppo del fornitore,
del venditore e del distributore (D-R-27, D-R-28). D-R-19: il picker propone i reseller dell'azienda del billing
account, accesi e non ritirati. D-R-22, per il reseller: lo vede l'operatore della sua azienda, nessun'altra veste.

**Range:** `20261219-01` … `-25`, occupato coi segnaposto in `20_code/anagrafiche` (2026-12-19).

**Le scelte del giro** (senza cambio di modello)

* ✅ (Tid, 2026-12-19) Il billing account e la fattura puntano alla **riga** del reseller: `reseller_id` → `resellers(id)`, al posto di
  `reseller_soggetto_ruolo_id` → `resellers(soggetto_ruolo_id)`, che non è più unico. Sulla fattura una FK a due
  colonne (reseller e azienda) avrebbe controllato D-R-15 da sola, ma l'automazione `ATTIVO` non genera il block da una
  FK composta (nessuna delle sei FK composte verso `emittenti_fiscali_utilities` ne ha uno, 2026-12-19): un reseller
  nominato da una fattura si spegnerebbe.
* Il guard di D-R-15 è differito e DEFINER: l'azienda del billing account si conosce al COMMIT (§7.3, buco 2), e un
  batch senza veste non vede i reseller.
* `vw_soggetti_ruoli_stato` ha una riga per ruolo: per il reseller il ruolo è acceso se una sua riga lo è, ritirato se lo
  sono tutte. `trgfn_soggetti_guard_ruoli_accesi`, che la legge, diventa DEFINER: sotto RLS l'operatore di A non
  vedrebbe il reseller acceso di B e spegnerebbe il soggetto (linee guida SQL §10.5).
* Il riporto dà a ogni reseller esistente l'azienda dei billing account che lo nominano; senza billing account,
  l'azienda predefinita; si ferma, con l'elenco, se i billing account sono di due aziende.
  ✅ Tid, 2026-12-19: va bene, e il reseller che resta senza azienda va sul gestore di test pgTAP. Su dbdev è già
  l'azienda predefinita (`PGTAPEF202`): la regola ci arriva da sola, e la migrazione non ne scrive il codice, che in
  CI e nelle altre installazioni non esiste. Un reseller con billing account di due aziende resta il solo caso che
  ferma la migrazione.

**Le scelte fatte scrivendo il giro** (sessione DB, 2026-12-19, notte; nessun cambio di modello)

* **L'azienda alla nascita non ha ripiego.** `fn_crea_reseller` scrive l'azienda di lavoro di chi agisce
  (`script.fn_resolve_emittente_for_user`); chi non ne ha una è rifiutato con `E_EMITTENTE_NON_RISOLTO`, il codice
  del default dell'emittente. La colonna non ha DEFAULT: la predefinita dell'installazione «non è l'azienda di
  nessuno che agisca» (guida `architettura-permessi-e-autorizzazioni`). Il ripiego sulla predefinita resta solo nel
  riporto della migrazione, come deciso da Tid.
* **Lo storico è in modo `SR`, non `EF`.** La colonna è un soggetto_ruolo: il modo per le colonne SR è `SR`, come per
  `identita_digitali`. Il §7.5 diceva `EF`.
* **Il perimetro ha anche il guard di scrittura**, come `vendite.listini`: `script.trgfn_guard_emittente_scope`
  (modo `soggetto_ruolo`) rifiuta e spiega (`E_SCOPE_EMITTENTE`) prima della policy. Col guard del ritiro
  dell'azienda.
* **I trigger generati si rimontano subito.** `80_data/20261219-21` toglie i quattro trigger `ATTIVO` delle FK di
  prima con le colonne (§11.5: solo `DROP TRIGGER IF EXISTS`); `90_end/20261219-23` chiama il runner `ATTIVO` su
  `anagrafiche` e `vendite`, e `90_end/20261219-22` quello dei lucchetti, come `20261121-15` e `20261121-09`: su
  dbdev non si aspetta il `ci_apply`.
* **Il guard di D-R-15 confronta con l'azienda per l'installazione** (`script.fn_get_ba_emittente_sr_id_installazione`),
  che non guarda chi agisce; il reseller dell'altra azienda non entra nella frase.
* **Il picker** (`anagrafiche.fn_resellers_proponibili`) è SQL e INVOKER: la RLS del reseller vale anche lì.

**Il piano**

* [x] Decisioni D-R-24 … D-R-28 e il perimetro (Tid, 2026-12-19, notte)
* [x] Range `20261219-01` … `-25` occupato (2026-12-19); usati `-01` … `-23`, i segnaposto tolti
* [x] (2026-12-19) pgTAP rosso, costruito: due reseller dello stesso soggetto per A e per B, con due codici; il secondo per la stessa
  azienda rifiutato; il reseller di B invisibile all'operatore di A, e a una veste `CLIENTE`; il billing account di A
  col reseller di B rifiutato al COMMIT; il cambio d'azienda del billing account col reseller dell'altra rifiutato; il
  ritiro presso A che non tocca B; la fattura che porta la riga del reseller; il soggetto che non si spegne col
  reseller acceso di un'altra azienda; i casi del giro 1 riportati sulla colonna nuova
* [x] (2026-12-19) `resellers`: l'azienda, l'unicità per ruolo e azienda, il lucchetto dell'azienda, la RLS `ef_whitelist`, lo
  storico in modo `SR` (`00_schema/20261219-01`, `-04`, `-05`; `20_code/20261219-06`; `90_end/20261219-22`)
* [x] (2026-12-19) `billing_account.reseller_id` e `vendite.fatture.reseller_id`, col riporto; via le colonne di prima
  (`00_schema/20261219-02`, `-03`; `80_data/20261219-21`; `90_end/20261219-23`)
* [x] (2026-12-19) I lettori del giro 1 sulla colonna nuova: `fn_build_fattura_key`, la testata e i fondi della fattura,
  `fn_reseller_del_billing_account`, i guard dell'albero, della storia e del ritirato, `fn_crea_billing_account`,
  `fn_assegna_reseller_billing_account`, `fn_check_ba_reseller_modificabile`
* [x] (2026-12-19) Il guard di D-R-15, differito, su billing account e cambio d'azienda
* [x] (2026-12-19) `fn_crea_reseller` per l'azienda di chi crea (D-R-15, D-R-25); `fn_codice_reseller_o_nessuno` e il suo COMMENT
* [x] (2026-12-19) `vw_soggetti_ruoli_stato` e `trgfn_soggetti_guard_ruoli_accesi` DEFINER; il picker
* [x] (2026-12-19) Prova sullo scratch, guardrail: i 23 changeSet con il mirror dei CSV e la passata `ci_apply` simulati,
  su 95 pgTAP vicini; nessun rosso nuovo, quelli già presenti identici senza e con l'estratto. Due correzioni nate qui:
  * il 10 di `test-reseller-per-azienda` confrontava liste di lunghezze diverse come array di array: ora come testo;
  * il 14 cadeva sotto il `FORCE ROW LEVEL SECURITY` del test, che vale anche per il proprietario e acceca il guard
    DEFINER. In esercizio nessuna delle tabelle con RLS ha il FORCE (fatto del 2026-12-19, sullo scratch), quindi il
    14 gira col FORCE spento. Il nuovo 16 fissa che il guard è DEFINER, perché col runner proprietario il 14 sarebbe
    verde anche con un guard INVOKER.
  * La shadow di `resellers` si arma alla rete `runAlways` `20260911-29`; nella prova serve la sua chiamata in coda
    alla simulazione.
* [x] (2026-12-19) Doc: pagine `manual/`, le guide della testata (giro 2), la richiesta al BE del §6.5 riscritta (colonna, firma
  del verbo, picker)
* [x] (2026-12-19) Apply e pgTAP verdi (Tid), verifica, doc auto-generata rigenerata
* [x] (2026-12-19) Commit su `dev/db-tid`
* [x] (2026-12-19) PR verso `Tito-dev` (Tid), poi il §6.5 al team BE/FE

### 7.7 La verifica (`/verifica-db`, sessione nuova, 2026-12-19)

Rivisti i 23 changeSet, i CSV, i pgTAP, le pagine e le guide, insieme al giro del canone che va nello stesso apply.

* **I corpi**: confrontati col catalogo vivo, le funzioni riscritte cambiano solo nella colonna (`reseller_id` al posto
  di `reseller_soggetto_ruolo_id`), più l'azienda in `fn_crea_reseller`. Dopo i changeSet nessuna funzione né vista nomina
  la colonna di prima (cercato in `pg_get_functiondef` e nei viewdef: i nove lettori sono tutti riscritti). L'impronta del
  catalogo prima e dopo, sullo scratch in ROLLBACK, non mostra altro.
* **Il guard di D-R-15** copre le due strade: il collegamento d'azienda non si toglie (`E_BA_COLLEGAMENTO_NON_SI_TOGLIE`)
  né si sposta, e ogni billing account nasce collegato: il ripiego sulla predefinita non lo raggiunge.
* **Corretto, il picker**: `fn_resellers_proponibili` per un billing account che non c'è proponeva i reseller
  dell'azienda **predefinita**, perché `script.fn_get_ba_emittente_sr_id_installazione` ripiega su di lei per ogni id
  non nullo; il COMMENT prometteva «nessuna riga». Ora c'è l'`EXISTS` sul billing account, e il caso 17 di
  `test-reseller-per-azienda-v1` lo costruisce: rosso col corpo di prima, verde con quello nuovo (scratch, ROLLBACK).
* **Corretto**: il commento di testa di `80_data/20261219-21` diceva che i trigger generati rinascono «al giro successivo
  dell'automazione»; li rimonta `90_end/20261219-23` nello stesso migrate.
* **Prova** (scratch, ROLLBACK, i 28 changeSet dei due brief, coi CSV del giro simulati prima di `90_end`):
  `test-reseller-per-azienda-v1` 17/17, `test-reseller-billing-account-v1` 20/20; le guardie DB della CI verdi. Senza la
  simulazione dei CSV il 3 è rosso: il lucchetto nasce dal registro.
* **D-R-29, il picker alla nascita del cliente: (b)** (Tid, 2026-12-19). Il reseller si dà solo dopo la nascita, col
  verbo del punto 2 del §6.5; il punto 1 esce dalla richiesta al BE. La domanda com'era: Il §6.5 dà al BE
  il reseller alla creazione (`fn_crea_cliente`, punto 1) ma il picker (punto 3) vuole un billing account che ancora
  non esiste. L'azienda del billing account nuovo la decide `script.fn_get_ba_nuovo_emittente_sr_id`; letta la tabella
  sotto RLS, un operatore con più aziende nel perimetro vedrebbe anche i reseller che il COMMIT rifiuta
  (`E_BA_RESELLER_ALTRA_AZIENDA`). Strade: (a) un secondo picker per l'azienda di chi crea, sulla stessa regola (un
  building block nuovo, o una firma in più di quello che c'è); (b) il reseller si dà solo dopo la nascita, col verbo del
  punto 2, e il punto 1 esce dalla richiesta al BE.
* **D-R-30: (a), il DB resta com'è** (Tid, 2026-12-19). D-R-29 riguarda solo il form: è un limite dell'interfaccia (il
  picker vuole un billing account che esiste), non una regola del cliente. Nel modello la nascita è il primo istante del
  «prima dei documenti», e le regole del reseller lì valgono già coi guard; il figlio sotto un padre col reseller lo
  riceve proprio alla nascita. `fn_crea_billing_account` continua ad accettare `reseller_id`, per le strade che non
  passano dal form (importazioni, API, fixture pgTAP), e la guida `generazione-cliente` resta vera. Nessun changeSet.
  La domanda com'era: il DB rifiuta anche lui il reseller alla nascita? Oggi `fn_crea_billing_account` accetta
  `reseller_id` fra le chiavi del billing account, e la guida `generazione-cliente` §«Si dà alla nascita, o dopo finché
  non ci sono documenti» lo descrive (D-R-7, 2026-12-16). Strade: (a) **il DB resta com'è**: D-R-29 decide l'interfaccia,
  la porta del DB è protetta dai guard (azienda al COMMIT, albero, ritirato) e la guida resta vera; (b) **il DB la
  chiude**: `reseller_id` esce dalle chiavi ammesse di `fn_crea_billing_account` (resta il riporto dal padre, che è un
  trigger), la guida e D-R-7 si correggono. È un cambio di firma di un verbo: un changeSet nuovo, in una sessione di
  lavoro. Proposta: (a), perché la nascita nel modello non è diversa dagli altri momenti prima dei documenti.

