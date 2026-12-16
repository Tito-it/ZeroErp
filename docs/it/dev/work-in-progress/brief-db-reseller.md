# Brief DB — Il reseller: il codice, il legame col billing account nel tempo, il reseller della fattura

## ⏭️ Chi riparte — aggiornato al 2026-12-16

**Riparte: Tid**, col via al giro e il range dei changeSet: le decisioni sono tutte prese (§4, §4-ter) e lo sviluppo non è iniziato. D-R-0 è decisa il 2026-12-16: un billing account ha al massimo un reseller, e
un reseller diverso vuole un billing account nuovo. Il brief è **aperto, non iniziato**: nessuno sviluppo, nessun
range di changeSet. Nasce dal T8c di [brief-db-revisione-anagrafiche](../work-done/2026/brief-db-revisione-anagrafiche.md) (§25.4), da
cui Tid ha tolto le voci del reseller il 2026-11-27. Riletto sul catalogo il 2026-12-16: le domande restano tutte, due
voci sono già chiuse da altri giri (M6 e il ritiro di `trgfn_resellers_normalize`), una si aggiunge (S56a), e il §2 è
corretto sulla RLS.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ Tid | D-R-0, D-R-6 e D-R-7 (2026-12-16) | §4 | — |
| 2 | ✅ Tid | D-R-1 e D-R-3, col ritiro a data (2026-12-16) | §4 | 1 |
| 2-bis | ✅ Tid | D-R-8 (il padre unico per cliente e azienda resta) e D-R-9, che ne consegue (2026-12-16) | §4-ter | — |
| 3 | sessione DB | Le guide del §5 rilette, poi il giro: pgTAP rosso, changeSet, prova sullo scratch, doc e guida | §5 | via di Tid e range |
| 4 | Tid | Apply e pgTAP, commit | — | 3 |
| 5 | team BE/FE | La richiesta al BE: il reseller alla creazione del cliente e dopo, finché non ci sono documenti; la gestione dei reseller e il loro ritiro | §5 | 4 |
| 6 | sessione DB | Archiviazione in `work-done/` | — | 4, 5 |

**Decisioni aperte di Tid:** nessuna. Prese: D-R-4 (2026-11-28); D-R-0, che supera D-R-2 e D-R-5, D-R-1, D-R-3, D-R-6, D-R-7, D-R-8 e D-R-9 (2026-12-16).
**Da committare:** la rilettura, le decisioni e la verifica critica del 2026-12-16.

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
> | [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md) | **indietro**: il reseller è una riga della tabella dei ruoli; il reseller del billing account, il suo ritiro e il reseller della fattura non sono descritti. Si scrive nel giro |
> | [generazione-cliente](../../guide/generazione-cliente.md) | **indietro per assenza** (trovata il 2026-12-16 per `billing_account`): vanno scritti il reseller del billing account, fino a quando si può dare (D-R-7), la famiglia con un reseller solo e le forniture che ne restano fuori (D-R-8, D-R-9) |
> | [uso-di-obsoleto](../../guide/uso-di-obsoleto.md) | **indietro per assenza**: il reseller entra fra i casi del ritiro (D-R-3) |
> | [fatturazione](../../guide/fatturazione.md) | **indietro per assenza**: non dice che il reseller è un elemento della chiave con cui le attività si accorpano in fattura (§2 di questo brief); `vendite.fn_build_fattura_key` va nel suo «Vedi anche» |
> | `architettura-multi-face-auth`, `architettura-permessi-e-autorizzazioni`, `gestione-dei-pagamenti`, `integrazione-ai` | trovate per `vendite.fatture`; nessuna frase sul reseller: **coerenti** per assenza. `gestione-dei-pagamenti` non è più fra le trovate il 2026-12-16 |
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
* [ ] Prima del giro: guide coinvolte lette, con l'esito. Dallo script (2026-12-16), oltre a quelle in testata, restano da
  leggere `gestione-delle-istanze-utility`, `emittenti-fiscali`, `gestione-commesse` e la nota
  `_emittente-del-billing-account`
* [ ] Via di Tid e range dei changeSet
* [ ] pgTAP rosso, costruito: due billing account con due reseller danno due fatture; padre e figlio con reseller diversi
  rifiutati; il reseller aggiunto prima e dopo il primo documento; il ritirato rifiutato sul nuovo e accettato sul
  vecchio; il figlio nuovo sotto un padre col reseller ritirato, rifiutato (D-R-9); lo stesso cliente con un altro reseller:
  senza padre nasce, sotto la famiglia di prima no (D-R-8); il reseller dato a un albero intero; lo spegnimento rifiutato (`E_ATTIVO_BLOCK_SI_RITIRA`); il codice generato; il soggetto del reseller che non cambia
* [ ] `resellers`: `obsoleto_dal`, anche in `vw_soggetti_ruoli_stato`; il codice generato (`sistema_codici`), il lucchetto di `soggetto_ruolo_id` (S56a)
* [ ] `billing_account.reseller_soggetto_ruolo_id`: la FK, il guard del ritirato, il guard «non cambia dopo il primo
  documento» (D-R-7), il guard padre e figlio; `fn_check_ba_padre` non si tocca (D-R-8)
* [ ] La FK di `vendite.fatture.reseller_soggetto_ruolo_id` verso `resellers`
* [ ] `fn_build_fattura_key` legge la colonna; i verbi che creano cliente e billing account prendono il reseller (dal padre, se
  non indicato); un verbo lo dà dopo, sull'albero intero (§4-ter, punto 3); un verbo crea il reseller, su `fn_crea_specializzazione_ruolo`
* [ ] Il ritiro di `resellers_billing_account` e di `trgfn_resellers_guard_attivo` (§4-bis), messaggi d'errore compresi
* [ ] Prova sullo scratch con `scripts/prova_changeset.py`
* [ ] Pagine `manual/` di `resellers`, `billing_account` e `fn_build_fattura_key` (quelle degli oggetti ritirati si cancellano); le guide `soggetti-e-ruoli-anagrafici`, `generazione-cliente`, `uso-di-obsoleto` e `fatturazione` (esiti in testata)
* [ ] Apply e pgTAP (Tid), doc auto-generata rigenerata, commit
* [ ] La richiesta al BE: il reseller alla creazione del cliente e dopo, finché non ci sono documenti, la gestione dei reseller e il loro ritiro
