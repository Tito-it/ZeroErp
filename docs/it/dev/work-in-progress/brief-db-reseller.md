# Brief DB — Il reseller: il codice, il legame col billing account nel tempo, il reseller della fattura

## ⏭️ Chi riparte — aggiornato al 2026-12-19

**Riparte: il team BE/FE** con la richiesta del §6.5; poi la sessione DB col giro 2 (§7), al via di Tid e col suo range.
Il giro 1 è chiuso lato DB il 2026-12-19: changeSet `20261218-01` … `-15`, `-17`, `-18` e `-19` (la verifica: `fn_codice_reseller_o_nessuno`
torna INVOKER, §6.1) applicati da Tid su scratch e dbdev, pgTAP verdi, doc auto-generata rigenerata, committato. I numeri `-16` e `-20` sono liberi. D-R-0 è decisa il 2026-12-16: un billing
account ha al massimo un reseller, e un reseller diverso vuole un billing account nuovo. Nasce dal T8c di [brief-db-revisione-anagrafiche](../work-done/2026/brief-db-revisione-anagrafiche.md) (§25.4), da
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
| 5 | team BE/FE | La richiesta al BE: il reseller alla creazione del cliente e dopo, finché non ci sono documenti; la gestione dei reseller e il loro ritiro; i codici d'errore | §6.5 | 4 |
| 6 | ✅ Tid | D-R-16: fornitore, venditore e distributore per azienda; vettore, PSP e istituto di credito no (2026-12-19) | §7.1 | — |
| 7 | sessione DB | Il giro 2: il collegamento ruolo–azienda (D-R-10 … D-R-15), in una sessione nuova | §7 | 4, 6 |
| 8 | sessione DB | Archiviazione in `work-done/` | — | 5, 7 |

**Decisioni aperte di Tid:** nessuna. Prese: D-R-10 … D-R-16 (2026-12-19); D-R-4 (2026-11-28); D-R-0, che supera D-R-2 e D-R-5, D-R-1, D-R-3, D-R-6, D-R-7, D-R-8 e D-R-9 (2026-12-16).
**Da committare:** niente; il giro 1 è committato il 2026-12-19.

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-11-27. **A chi:** Tid e team DB.
> **Origine:** le segnalazioni S12 e S57d/S57e del censimento di `anagrafiche` (giro 0d, 2026-11-22), le voci S12a-S12d
> e S57e di T8c, e il COMMENT stantio della tabella `resellers` (M6 di §8.1 di quel brief; ✅ corretto il 2026-12-03).
> **Brief vicini verificati:**
> [brief-db-revisione-anagrafiche](../work-done/2026/brief-db-revisione-anagrafiche.md) §25.4: da lì vengono le voci. Quel brief è chiuso dal
> 2026-12-04: PSP, vettori, fornitori, gestore e il guard di ruolo doppio (§25.1, compreso quello di `resellers`) sono fatti.
> [sviluppo-multi-face-da-completare](sviluppo-multi-face-da-completare.md), tabella del debito RLS: se `resellers_billing_account`
> debba avere un perimetro per emittente era una domanda di modello aperta. Qui si chiude da sola: la tabella si ritira
> (D-R-3) e il reseller sta sul billing account, che il perimetro ce l'ha. Nessun altro brief aperto nomina il reseller.
> **Guide verificate** (`scripts/guide_coinvolte.py --oggetti`, 6 oggetti, 2026-11-27; rilanciato il 2026-12-16, stessi esiti):
>
> | Guida | Esito |
> | --- | --- |
> | [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md) | **indietro**, ✅ **aggiornata il 2026-12-18**: il reseller fra le specializzazioni che non si spostano, il ritiro fra quelli che si scelgono per il nuovo, la madre `fn_crea_reseller`. Il reseller del billing account sta in `generazione-cliente`, e lì rimanda |
> | [generazione-cliente](../../guide/generazione-cliente.md) | **indietro per assenza**, ✅ **aggiornata il 2026-12-18**: la sezione «Il reseller del cliente» (D-R-0, D-R-7 coi documenti che contano, D-R-8, D-R-9), i trigger nella catena e nel dettaglio |
> | [uso-di-obsoleto](../../guide/uso-di-obsoleto.md) | **indietro per assenza**, ✅ **aggiornata il 2026-12-18**: `resellers` fra le tabelle con la colonna, il billing account fra le relazioni del guard (conteggi riletti sul catalogo) |
> | [fatturazione](../../guide/fatturazione.md) | **indietro per assenza**, ✅ **aggiornata il 2026-12-18**: «Il reseller della fattura», e `vendite.fn_build_fattura_key` nel «Vedi anche» |
> | [numerazione-documenti-e-codici](../../guide/numerazione-documenti-e-codici.md) | trovata dalla verifica del 2026-12-19 per `config.sistema_codici`: **indietro per assenza**, ✅ **aggiornata lo stesso giorno**: il reseller fra chi usa il catalogo dei formati (`RES-`, D-R-1), le voci sono dodici |
> | `presidi-e-registri-del-debito`, `gestione-conti-bancari`, `gestione-degli-indirizzi`, `distinta-dei-kit`, `unita-di-misura`, note `_identificativo-fiscale`, `_documenti-interni`, `_verbi-di-scrittura` | trovate dalla verifica del 2026-12-19 per i building block che il giro usa (`dbops.rls_perimetro_debito`, `dbops.trgfn_child_requires_non_obsolete_parent`, `dbops.automation_lock_columns`) e per `fn_check_ba_padre`, che non si tocca (D-R-8): ognuna parla delle sue tabelle, **coerenti** per assenza |
> | `architettura-multi-face-auth`, `architettura-permessi-e-autorizzazioni`, `gestione-dei-pagamenti`, `integrazione-ai` | trovate per `vendite.fatture`; nessuna frase sul reseller: **coerenti** per assenza. `gestione-dei-pagamenti` non è più fra le trovate il 2026-12-16 |
> | [gestione-delle-istanze-utility](../../guide/gestione-delle-istanze-utility.md) | **coerente** (2026-12-18): il cliente chiuso non si riapre e la fornitura che riparte è una catena nuova (istanza, billing account, cliente); il passaggio di reseller di D-R-0 è uno di questi casi, e la guida che lo dice è `generazione-cliente` |
> | [emittenti-fiscali](../../guide/emittenti-fiscali.md) | **coerente** (2026-12-18): i cancelli del cambio d'azienda (storia, albero, istanza) sono il modello che il reseller ricopia; la «storia» è la stessa funzione, e la guida non ha da dire altro |
> | [gestione-commesse](../../guide/gestione-commesse.md) | **coerente** (2026-12-18): la commessa aggrega per emittente, e l'albero dei billing account resta quello; con D-R-8 la famiglia ha anche un reseller solo, e la commessa non lo porta |
> | nota [_emittente-del-billing-account](../../dbzero/anagrafiche/_emittente-del-billing-account.md) | **coerente** (2026-12-18): è il precedente del guard dell'albero e della storia; la storia vale ora per due regole, e lo dice la pagina della funzione |
> | [automazione-db](../../guide/automazione-db.md), note [_guard-di-ruolo](../../dbzero/anagrafiche/_guard-di-ruolo.md) e [_soggetto-acceso](../../dbzero/anagrafiche/_soggetto-acceso.md) | trovate il 2026-12-18 per `vw_soggetti_ruoli_stato`: **coerenti**. Il block generato dalla FK verso `resellers` è quello di §4.2 (`E_ATTIVO_BLOCK_SI_RITIRA` col ritiro); il lucchetto di S56a è il §4.1. La vista prende `obsoleto_dal` del reseller, e la nota `_soggetto-acceso` non lo nomina: resta vera |
>
> **Orfani** dello script: `resellers_billing_account`, `trgfn_resellers_guard_attivo`, `fn_build_fattura_key`.
> I primi due si ritirano con D-R-3: nella guida dei ruoli va il reseller del billing account, non la tabella. `trgfn_resellers_normalize` non esiste più (`20261203-01`).

## 1. La decisione di modello che esiste

[fatturazione-attivita-progetto](../work-done/2026/fatturazione-attivita-progetto.md) §3.2 (archiviato): il reseller è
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
    ([clienti-temi-aperti](clienti-temi-aperti.md) §1);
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
  [brief-db-block-attivo-e-validita](../work-done/2026/brief-db-block-attivo-e-validita.md) §4.6): il BLOCK conta ogni figlia, anche scaduta, perché `attivo` dice se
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
| [sviluppo-multi-face-da-completare](sviluppo-multi-face-da-completare.md), tabella del debito RLS e nota sotto | nomina la tabella due volte: si toglie |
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
* [ ] La richiesta al BE: il reseller alla creazione del cliente e dopo, finché non ci sono documenti, la gestione dei reseller e il loro ritiro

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
* Le quattro guide della testata, con gli esiti; [sviluppo-multi-face-da-completare](sviluppo-multi-face-da-completare.md)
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

### 6.5 La richiesta al BE (dopo l'apply)

Il DB cambia per primo: il BE non legge la tabella ritirata (censito il 2026-12-16, riletto il 2026-12-18), e il
codice ritirato il DB non lo solleva più.

1. **Il reseller alla creazione.** `fn_crea_cliente` accetta `reseller_soggetto_ruolo_id` nel billing account
   (`p_billing_account`), facoltativo. Sotto un padre, assente, è quello del padre; diverso, è rifiutato.
2. **Il reseller dopo.** `anagrafiche.fn_assegna_reseller_billing_account(billing_account, reseller)`, `NULL` lo toglie:
   cambia la famiglia intera e restituisce quanti billing account ha cambiato (0 se avevano già quel reseller). Il pulsante legge
   `anagrafiche.fn_check_ba_reseller_modificabile(billing_account)`: motivi vuoti, si può.
3. **I reseller.** La nascita da `anagrafiche.fn_crea_reseller(soggetto, campi, contatto, indirizzi)` (campi:
   `descrizione`, `codice` facoltativo); il ritiro scrivendo `resellers.obsoleto_dal`; lo spegnimento di un reseller
   nominato è rifiutato (`E_ATTIVO_BLOCK_SI_RITIRA`). Il picker del reseller propone i ruoli `utilizzabile` di
   `anagrafiche.vw_soggetti_ruoli_stato`.
4. **I codici d'errore.** Nuovi `E_ALBERO_RESELLER_MISTO` (`DATO_ERRATO`, campo `reseller_soggetto_ruolo_id`) ed
   `E_BA_RESELLER_CON_STORIA` (`CONFLITTO_STATO`, motivo `BA_CON_STORIA`); ritirato
   `E_RESELLER_DISATTIVAZIONE_BLOCCATA`. File da riallineare: `backend/apps/core/services/error_messages_fallback.py`
   e `backend/apps/core/services/error_policies_generated.py`.

## 7. Il giro 2 — il ruolo per azienda (decisioni di Tid, 2026-12-19)

Aperto, non iniziato. Nasce alla verifica del giro 1. Il reseller lavora sempre per un'azienda, ma oggi
`resellers` non ne nomina nessuna: tutti gli operatori vedono tutti i reseller. Niente impedisce poi a un billing account
dell'azienda A di prendere un reseller che lavora solo con B. D-R-5 si era chiusa (2026-12-16) dicendo
«il reseller sta sul billing account, che il perimetro ce l'ha»: il billing account sì, l'anagrafica dei reseller no.

**La storia delle decisioni.** La decisione ⭐ «Il soggetto non ha un emittente fiscale» (guida
`soggetti-e-ruoli-anagrafici`; nata in [brief-db-perimetro-emittente-liste-e-gerarchia-ba](../work-done/2026/brief-db-perimetro-emittente-liste-e-gerarchia-ba.md)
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
  anagrafica comune (nascondere anche quello è la D-13 di [sviluppare-privacy-gdpr](sviluppare-privacy-gdpr.md), un altro cantiere).
* **D-R-13 — il cliente resta fuori.** La sua azienda è quella del billing account: un collegamento sarebbe una
  seconda fonte. Per `CL` il flag è spento.
* **D-R-14 — il ritiro sta sul collegamento.** Il reseller smette con A e continua con B. `resellers.obsoleto_dal`
  (nato nel giro 1, `20261218-01`) si ritira: il guard del billing account (`20261218-12`) e
  `vw_soggetti_ruoli_stato` (`20261218-08`) leggono il ritiro del collegamento verso l'azienda del billing account.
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
* [ ] Censimento per `FO`, `VE`, `DI`: le tabelle di specializzazione, le loro policy, i documenti che li nominano e la regola dell'azienda del documento
* [ ] Prima del giro: `scripts/guide_coinvolte.py` su `soggetti_ruoli`, `tipi_ruoli`, `resellers`, `billing_account`,
  `vw_soggetti_ruoli_stato`, con l'esito in testata. La guida `soggetti-e-ruoli-anagrafici` §«Il soggetto non ha un
  emittente fiscale» va completata (D-R-10), e `emittenti-fiscali` prende il collegamento
* [ ] Censimento: i lettori di `resellers.obsoleto_dal` (giro 1) e le policy di `anagrafiche` da raccordare al predicato
* [ ] pgTAP rosso, costruito: il reseller di B invisibile all'operatore di A; il billing account di A rifiutato col
  reseller di B; il cambio d'azienda del billing account rifiutato se il reseller non è collegato alla nuova; il
  ritiro presso A che non tocca B; il collegamento di un tipo senza flag rifiutato; il cliente senza collegamento
* [ ] Via di Tid e range dei changeSet
* [ ] La richiesta al BE: il picker del reseller (§6.5 punto 3) mostra solo i reseller dell'azienda del billing account;
  la gestione dei collegamenti di un ruolo; il ritiro per azienda al posto di `resellers.obsoleto_dal`
* [ ] [sviluppare-privacy-gdpr](sviluppare-privacy-gdpr.md) P-14: la premessa «i ruoli sono per emittente» diventa vera solo per i tipi col flag
