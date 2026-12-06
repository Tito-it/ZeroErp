# Brief DB — Gli accessi e l'area clienti: la porta dell'azienda, l'iscrizione da sé, la veste cliente unica

## ⏭️ Chi riparte — aggiornato al 2026-12-06

**Riparte: Tid, col commit di L7; poi la sessione DB con L8** (§5.6.5, §5.15.13). L7, la madre della credenziale
(`20261206-37` … `48`, il `48` è Q-CR-8 dalla verifica), è applicato su dbdev il 2026-12-06, verde col runner
(compreso il test 14 di `test-credenziale-dell-email-v1`, il lucchetto con `dblink`), con la doc auto-generata
rigenerata: manca solo il commit. Analisi, verifica, Q-CR-1 … Q-CR-8 e la costruzione restano al §5.15.12.

L'iscrizione si costruisce a lotti (§5.15.1): L1 … L6 sono applicati, verdi col runner, documentati e committati
(L6 e L5 il 2026-12-06); L7 è applicato, verde e documentato, da committare; restano L8 e L9. Ciò che i lotti chiusi lasciano a L8 e L9 (le richieste al team BE/FE,
le note per L8, i debiti aperti) è raccolto al §5.15.13.

Il 2026-12-06 il lavoro chiuso è passato nell'archivio
[brief-db-accessi-area-clienti-storia](../work-done/2026/brief-db-accessi-area-clienti-storia.md), con la numerazione
originale: come il 2026-12-03 i giri 1 … 4 (§1-§5.5), ora anche l'analisi critica del 2026-12-03 (§5.8), la veste per
soggetto o per azienda (§5.9), il giro «la veste cliente per azienda» (§5.10-§5.13), il giro delle porte (§5.14) e i
lotti L1 … L6 (§5.15.2-§5.15.11), con la tabella di questa testata e il piano a spunta com'erano quel giorno. I rimandi
a quei paragrafi vanno all'archivio.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ~~sessione DB~~ | ~~Lo spostamento del lavoro chiuso nell'archivio~~ (Tid: sì), 2026-12-06 | archivio | — |
| 2 | ~~sessione DB~~ | ~~L7, l'analisi sul catalogo~~: Q-CR-1 … Q-CR-4, 2026-12-06 | §5.15.12 | — |
| 3 | ~~Tid~~ | ~~Q-CR-1 … Q-CR-4 (con Q-CR-2, S-T5-a)~~: come proposto, 2026-12-06; ~~Q-CR-5 … Q-CR-7~~ (dalla verifica): come proposto, 2026-12-06; ~~il via e il range di L7~~, 2026-12-06 | §5.15.12 | — |
| 4 | ~~sessione DB~~ | ~~La costruzione di L7, la madre della credenziale del cliente; la prova~~: `20261206-37` … `47`, 2026-12-06; ~~`/verifica-db`, Q-CR-8~~: `20261206-48`, 2026-12-06 | §5.15.12 | — |
| 5 | Tid | ~~L'apply di L7, il runner, la doc auto-generata~~, 2026-12-06; il commit | — | — |
| 6 | sessione DB | L8, i verbi dell'iscrizione e il freno per provenienza (punto 8 del §5.6.5) | §5.6.5, §5.15.13 | 5 (il commit) |
| 7 | sessione DB | L9, i codici, i pgTAP trasversali, le guide; la richiesta al team BE/FE consolidata | §5.6.5, §5.15.13 | 6 |
| 8 | sessione DB | Il ritiro di `activate-shop` (BE) e la chiusura dell'`INSERT` dell'app | archivio §5.3.6 | 7 e il via di Tid |
| 9 | ~~Tid~~ | ~~S-T5-a: in quale giro~~: in L7, con Q-CR-2, 2026-12-06 | §5.7, §5.15.12 | — |
| 10 | sessione DB | Archiviazione in `work-done/` | — | 7, 8 |

**Decisioni aperte di Tid:** se coprire i clienti della veste per azienda in «Altri accessi» (un progressivo in più,
`dbops.fn_pgtap_crea_cliente` col quarto parametro: archivio §5.13, «Il G6», in fondo); D-M6, che aspetta il cantiere
del negozio ([analisi-modello-area-clienti](analisi-modello-area-clienti.md) §7).
**Da committare:** L7, applicato e verde (`20261206-37` … `48`, i due CSV, `provision_zeroerp.sql`, il loop
`20260205-41`, tre pgTAP, le pagine manuali, le due guide, la doc auto-generata e questo brief); l'analisi di L7 e lo
spostamento nell'archivio, se non già committati.

---

## 0. Il piano da percorrere

Il piano dei giri e dei lotti chiusi, tutto spuntato, è nell'archivio (com'era il 2026-12-03 e il 2026-12-06).

- **Costruzione dell'iscrizione** (§5.6.5, «Che cosa si costruisce», riscritta il 2026-12-03; i lotti al §5.15.1)
  - [x] L1 … L6: scritti, provati, applicati, verdi col runner, documentati, committati (archivio §5.15.2-§5.15.11) — 2026-12-06
  - [x] Lo spostamento del lavoro chiuso nell'archivio; §5.15.13, ciò che resta a L8 e L9 — 2026-12-06
  - [x] L7: l'analisi sul catalogo, Q-CR-1 … Q-CR-4 (§5.15.12) — 2026-12-06
  - [x] L7: Q-CR-1 … Q-CR-4 come proposto, Q-CR-3 (a) (Tid, §5.15.12) — 2026-12-06
  - [x] L7: la verifica dell'analisi sul catalogo; le correzioni al §5.15.12, Q-CR-5 … Q-CR-7 — 2026-12-06
  - [x] L7: Q-CR-5 … Q-CR-7 come proposto (Tid, §5.15.12) — 2026-12-06
  - [x] L7: il via e il range (Tid) — 2026-12-06
  - [x] L7, la madre della credenziale del cliente (punto 7): scritta e provata, `20261206-37` … `47` (§5.15.12, «L7 costruito») — 2026-12-06
  - [x] L7: `/verifica-db`; Q-CR-8 (1 + (a), Tid) costruita, `20261206-48` — 2026-12-06
  - [x] L7: apply (Tid), pgTAP col runner verdi (il test 14 col lucchetto vero), doc auto-generata — 2026-12-06
  - [ ] L7: il commit (Tid)
  - [ ] L8, i verbi dell'iscrizione e il freno per provenienza (punto 8)
  - [ ] L9, i codici, i pgTAP trasversali, le guide (punto 9)
  - [ ] Apply di ogni lotto (Tid), pgTAP col runner, doc auto-generata
  - [ ] La richiesta al team BE/FE, consolidata con quelle del §5.15.13
- **Dopo l'iscrizione**: il ritiro di `activate-shop` (BE) e la chiusura dell'`INSERT` dell'app (archivio §5.3.6; la
  fusione è passata nel giro «la veste cliente per azienda», D-P3)
  - [ ] Il via di Tid
- **S-T5-a**, il confronto di `E_CREDENZIALE_ALTRA_PERSONA` (§5.7)
  - [x] Arrivata dalla revisione di `anagrafiche` §32 (Tid) — 2026-12-01
  - [x] In quale giro: L7, con Q-CR-2 (Tid) — 2026-12-06
  - [x] Costruito con L7 (`20261206-39`, `-40`, `-43`), applicato e verde col runner — 2026-12-06

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-11-25; riorganizzato il 2026-12-03 e il 2026-12-06 (il lavoro chiuso nell'archivio). **A chi:** Tid; il team BE/FE
> per le richieste dei giri.
> **Origine:** T9 di [brief-db-revisione-anagrafiche](../work-done/2026/brief-db-revisione-anagrafiche.md) §17.1 e R-4 di
> [brief-be-accessi-credenziale-e-vesti](../work-done/2026/brief-be-accessi-credenziale-e-vesti.md); il modello dei
> giri sta in [analisi-modello-area-clienti](analisi-modello-area-clienti.md). Un brief solo per decisione di Tid
> (2026-11-25).
> **Brief vicini verificati:** i tre dell'origine, che rimandano qui per il lavoro DB;
> [sviluppo-multi-face-da-completare](sviluppo-multi-face-da-completare.md) §3.6 (la registrazione da sé: il giro
> dell'iscrizione la costruisce qui); [sviluppo-portale-shop](../work-done/2026/sviluppo-portale-shop.md) §1.4 e §3.2 (superati
> dall'analisi, si marcano al giro dell'iscrizione);
> [brief-db-be-fe-permessi-sotto-oggetti](brief-db-be-fe-permessi-sotto-oggetti.md) (verificato il 2026-12-03: il
> permesso dell'operatore sul sotto-oggetto; le vesti dei portali le dichiara «altro tema»; si rilegge se D-VA-1
> tocca il guard di gestione della veste).
> **Guide verificate:** quelli dell'iscrizione al §5.6.5; quelli di L7 al §5.15.12. Nell'archivio: i giri chiusi
> (§3.3), D-VA-1 (§5.9), il giro «la veste cliente per azienda» (§5.10.4, §5.12, §5.13), il giro delle porte (§5.14.3,
> §5.14.5) e i lotti L1 … L6 (§5.15.2-§5.15.11), ciascuno con le guide trovate dalla sua `/verifica-db`.

---

## 5. I giri aperti

§1-§5.5, §5.8-§5.14 e §5.15.2-§5.15.11, i giri e i lotti chiusi, sono
nell'[archivio](../work-done/2026/brief-db-accessi-area-clienti-storia.md) con la stessa numerazione: i rimandi a quei
paragrafi, qui sotto, vanno lì.

### 5.6 L'iscrizione da sé — l'azienda e l'utility del cliente nuovo (proposta del 2026-11-28)

Il punto aperto in [sviluppo-multi-face-da-completare](sviluppo-multi-face-da-completare.md) §3.6 («quale
emittente riceve il cliente iscritto da sé, quando ce n'è più d'uno») e, scoperto leggendo il verbo, il secondo
che gli sta attaccato: **con quale utility** nasce il suo billing account. Letto sulla doc auto-generata
(`fn_crea_cliente`, `fn_crea_billing_account`) e sulla nota
[_emittente-del-billing-account](../../dbzero/anagrafiche/_emittente-del-billing-account.md), 2026-11-28.

#### 5.6.1 Che cosa dice il modello oggi

- **Il cliente non ha un'azienda: ce l'ha il suo billing account**, sempre, dal collegamento che nasce con lui
  (`trgfn_billing_account_link_ef`): l'azienda di **chi agisce**, oppure, quando non agisce nessun operatore, il
  **gestore globale** (`is_default`), uno e uno solo nell'installazione.
- **Il collegamento si corregge finché il billing account non ha documenti** (la «finestra di correzione»); dal
  primo documento, anche in bozza, l'azienda è fissata.
- **Il billing account vive su un'utility, e l'azienda deve gestirla** (`fk_emittenti_fiscali_ba_utility_gestita`,
  verso `emittenti_fiscali_utilities`: riga accesa = utility gestita).
- `fn_crea_cliente` vuole o un billing account esistente o una `p_utility_id`: senza utility il cliente non nasce.
- Nell'iscrizione da sé **non agisce nessun operatore**: agisce la persona, che non ha un'azienda sua.

⚠️ I §5.6.2 (la proposta del gestore globale) e §5.6.3 (le sue guide), superati dal §5.6.4, sono nell'[archivio](../work-done/2026/brief-db-accessi-area-clienti-storia.md) al §5.6-bis (C1, 2026-12-03).

#### 5.6.4 La correzione di Tid (2026-11-28)

- **L'azienda viene dalla porta.** Un cliente non si iscrive «nell'installazione»: si iscrive dal portale o dal
  negozio di un'azienda, e il cliente nasce sotto quell'azienda. Il gestore globale non c'entra. «Una porta sola»
  (M-3) vuol dire portale e negozio fusi, non una porta comune a tutte le aziende.
- **L'utility la sceglie il cliente** fra quelle che l'azienda gestisce; se l'azienda ne gestisce una sola, è quella.
- Fatto sul modello che resta da chiudere: lato DB la sessione del cliente **non porta un'azienda**
  (`app.current_emittente_id` è solo dell'operatore, contratto GUC) e la veste ha il soggetto, non l'emittente. La
  porta deve quindi dire al verbo di iscrizione di quale azienda è.

| # | Decisione (Tid, 2026-11-28) |
| --- | --- |
| D-IS-1-bis | **(a) Ogni azienda ha il suo indirizzo** del portale e del negozio (un dominio o un percorso), scritto sull'azienda. L'iscrizione che arriva da quell'indirizzo nasce sotto quell'azienda. Scartata (b): una porta per l'installazione col codice dell'azienda nel link |
| D-IS-2-bis | **Il cliente sceglie solo fra le utility che l'azienda dichiara aperte all'iscrizione.** Una sola: in automatico; nessuna: l'iscrizione su quella porta è chiusa. Il motivo: un'utility che chiede il PDP non accetta un cliente senza PDP, e chi si iscrive non ce l'ha ancora |

Da progettare nel giro: dove si scrive l'indirizzo dell'azienda (e la sua unicità), dove si scrive «aperta
all'iscrizione» (candidata: la riga di `emittenti_fiscali_utilities`, che è già «l'utility che l'azienda gestisce»), e
come il BE passa l'azienda al verbo. La richiesta al BE/FE (riconoscere l'azienda dall'indirizzo) nasce dall'analisi
del giro.

#### 5.6.5 L'analisi del giro (2026-11-28; decisioni del 2026-12-03)

⚠️ **Riaperta in parte dall'analisi critica del 2026-12-03** (§5.8, §5.9): D-IS-3 regge per l'errore di battitura e per il robot, non per il codice fiscale occupato (P-1); D-IS-4 prende la forma che esce da D-VA-1 (§5.9). «Che cosa si costruisce», qui sotto, è **riscritta per intero il 2026-12-03** (C1) con tutte le decisioni; la tabella «Che cosa c'è oggi» resta la lettura del 2026-11-28, corretta dove serve nella lista nuova.

Letta sulla doc auto-generata e sui CSV di seed (`config.stati_cliente`), 2026-11-28. Il percorso è quello
dell'analisi del modello (§3.3: email, chi sei, esisti già, cosa nasce, conferma, dopo).

**Che cosa c'è oggi, sul modello**

| Oggetto | Fatto | Che cosa vuol dire per l'iscrizione |
| --- | --- | --- |
| `anagrafiche.billing_account` | **non si cancella**, nemmeno dal proprietario (`E_BA_NON_SI_CANCELLA`, nessuna porta); il cliente si chiude annullandolo | un cliente nato da un'iscrizione mai confermata resta per sempre in anagrafica |
| `anagrafiche.soggetti` | `uq_soggetto_idstato_id_fiscale_univoco` (stato, codice fiscale o partita IVA) | chi iscrive per primo un codice fiscale lo **occupa**: chi arriva dopo, anche il vero titolare, finisce in «esiste già» |
| `config.token_monouso` | `auth_user_id NOT NULL`; il token lo scrive e lo consuma il BE, nessuna funzione DB lo consuma | un token esiste solo per una credenziale che esiste già |
| `anagrafiche.contatti` | `email` facoltativa, per soggetto e (facoltativo) ruolo | R-2 («l'email è fra i contatti di quel cliente») si legge da qui |
| `config.stati_cliente` | `PR` «Pre-contrattuale» → `AT` o `AN` | candidato per «da completare» (R-3) |
| `script.fn_scope_ba_ownership`, `fn_get_identita_sr_perimetro` | il perimetro del cliente è il **soggetto** della veste, senza azienda | sul portale dell'azienda X un cliente di X e di Y vede anche i documenti di Y |
| `fn_crea_veste_portale` | INVOKER; i tipi `CLIENTE_PORTALE` e `SHOP_CUSTOMER` | la fusione in `CLIENTE` è il giro dopo (D-3c-6) |
| `emittenti_fiscali` | nessuna colonna per un indirizzo; `brand_meta` è l'impaginazione dei documenti | l'indirizzo della porta (D-IS-1-bis) è un dato nuovo |
| `emittenti_fiscali_utilities` | riga accesa = utility gestita; nessun segno «aperta all'iscrizione» | D-IS-2-bis è una colonna nuova |
| `config.utilities.richiede_pdp` | un cliente su un'utility col PDP senza PDP lo rifiuta `trgfn_clienti_sync_pdp` | un'utility col PDP non si apre all'iscrizione |

⚠️ L'«Analisi critica» del 2026-11-28 (otto punti, da cui sono nate D-IS-3 … D-IS-5) è nell'archivio al §5.6-bis; i problemi che ha lasciato li hanno ripresi i §5.8 e §5.11 (C1, 2026-12-03).

**Decisioni per Tid**

| # | Domanda | Proposta |
| --- | --- | --- |
| D-IS-3 | Che cosa nasce **prima** della conferma? (a) tutto, come dice R-1; (b) niente: la domanda si parcheggia | **(b)**. Una tabella nuova, `anagrafiche.iscrizioni`: i dati dichiarati, l'email, l'azienda della porta, l'utility, il token (solo l'hash) con la scadenza, lo stato (`IN_ATTESA`, `CONFERMATA`, `RICHIESTA`, `RIFIUTATA`). Soggetto, cliente, credenziale e veste nascono **alla conferma**, in una transazione. Le domande scadute e mai confermate le cancella un job: non sono anagrafica. **Revoca in parte R-1** (2026-11-25): cambia il momento in cui nascono le cose, non che cosa nasce ✅ **Tid, 2026-12-03: sì.** Con gli esempi che l'hanno decisa: l'email scritta male lascia un doppione, un robot lascia clienti finti, e un estraneo che iscrive il codice fiscale di un altro lo occupa; con la domanda in attesa scadono tutti e tre senza lasciare niente |
| D-IS-4 | Sulla porta dell'azienda X il cliente vede **solo** i dati di X? | **Sì**: al login gli si offrono solo le vesti dei clienti che hanno un conto con X, e il perimetro mostra solo i conti di X. Da costruire in un giro a sé, **prima** di aprire l'iscrizione. ✅ **Tid, 2026-12-03: sì** |
| D-IS-5 | Con quale veste nasce chi si iscrive, finché la fusione non c'è? | Il privato `SHOP_CUSTOMER`, la partita IVA `CLIENTE_PORTALE`. La scelta sta in un punto solo del verbo; la fusione cambia quel punto. ✅ **Tid, 2026-12-03: sì** ⚠️ *Superata da D-P3: la veste cliente unica si costruisce prima, e chi si iscrive nasce `CLIENTE`.* |
| D-IS-6 | ⚠️ *Revocata da D-P6 (Tid, 2026-12-03): il fatto su cui poggiava è falso (§5.8.1, P-6).* Lo stato del cliente con partita IVA, finché l'operatore non lo verifica (R-3) | `PR`, «Pre-contrattuale»; la verifica lo porta ad `AT`. Il privato nasce `AT`. Nel giro si verifica sul catalogo che `PR` non vada in fatturazione. ✅ **Tid, 2026-12-03: sì** |

**Che cosa si costruisce** (riscritta per intero il 2026-12-03, C1; numeri da `scripts/prossimo_changeset.py`)

> Prende il posto della lista del 2026-11-28, che con l'«Analisi critica» del §5.6.5 e i §5.6.2-§5.6.3 è
> nell'[archivio](../work-done/2026/brief-db-accessi-area-clienti-storia.md) al §5.6-bis. Raccoglie le decisioni
> D-IS-1-bis … D-IS-4, D-QBE3 (b), D-P1 … D-P12, R-3-bis, B1, B4, E-7 e quelle del giro della veste che l'iscrizione
> usa (D-VC-7, D-VC-8, E-2, E-3). Letta sul catalogo di dbdev il 2026-12-03: `fn_crea_soggetto_pf`,
> `fn_crea_soggetto_pg`, `fn_crea_cliente`, `fn_crea_auth_user`, `fn_id_fiscale_bloccato`, `fn_check_fattura_emettibile`,
> `token_monouso`, `emittenti_fiscali_utilities`, `config.tipi_soggetto_dettaglio`, i pezzi del freno del login.

**Il punto di partenza: il giro della veste è costruito.** L'iscrizione usa ciò che quel giro porta e non lo rifà:
la tabella delle porte e la funzione che risolve l'azienda da un indirizzo (§5.10.2, punto 5), la veste `CLIENTE`
con l'azienda (D-IS-5 è superata: la veste è una sola), la madre della veste senza guard (E-3), il controllo
differito «la veste vuole un conto con la sua azienda» (D-VC-8), `fn_vesti_della_porta` (E-2). `activate-shop` è
spento dall'apply di quel giro (D-VC-7 b).

**1. La coerenza fra codice fiscale e dati anagrafici, prima di tutto il resto (B1).** Il modulo del privato e
della ditta individuale chiede cognome, nome, data e comune di nascita, sesso; il codice fiscale italiano si
confronta con quelli. Oggi la regola sta solo nel BE (`SoggettiService._valida_cf_congruenza`, il solo sesso, solo
alla creazione: residuo «La coerenza tra codice fiscale e sesso ha una sede sola, e parziale»), e il verbo
dell'iscrizione è del DB, anonimo: non può contare sul BE.
- Un building block del DB che dice se un codice fiscale è coerente con cognome, nome, data e comune di nascita e
  sesso, e perché no. Solo per lo stato `IT`: fuori dall'Italia il codice si accetta come scritto (D-P9).
- La copia del BE si ritira nello stesso giro (regola del 2): richiesta al team BE/FE.
- Il BB entra anche nel **guard dei soggetti**, per ogni creazione e modifica (D-IC-1, Tid 2026-12-03): chiude il
  residuo. Il guard confronta solo quando cambia il codice fiscale o uno dei dati che lo compongono, così un
  soggetto di oggi con un codice incoerente non blocca la modifica di un campo che non c'entra; quei soggetti li
  trova un censimento in costruzione, e la correzione è dentro la finestra di D-P8 o del SUPER_ADMIN.

**2. Le utility aperte all'iscrizione (D-IS-2-bis).** `emittenti_fiscali_utilities` non ha una colonna «accesa»:
la riga **è** l'utility gestita (correzione del testo del 2026-11-28, che chiedeva il `CHECK` «solo su una riga
accesa»).
- `aperta_iscrizione boolean NOT NULL DEFAULT false`; un guard rifiuta il `true` su un'utility con
  `richiede_pdp`, e il cambio di `richiede_pdp` su un'utility aperta in qualche azienda.
- La colonna si scrive dalla stessa strada della riga (oggi il DML dell'app, sotto lo scope dell'operatore).
- Una funzione «le utility aperte di un'azienda», che il verbo e il modulo leggono.

**3. Il segno «da verificare» sul soggetto (D-P1, D-P6, D-P10, D-P12).**
- `anagrafiche.soggetti.da_verificare boolean NOT NULL DEFAULT false`. Lo accende solo la conferma di
  un'iscrizione che crea il soggetto, lo spegne solo il verbo della verifica: un guard come quello del segno della
  revoca (solo il proprietario della tabella, cioè i verbi). Chi l'ha tolto e quando lo dice lo storico dei soggetti.
- `anagrafiche.fn_verifica_soggetto(soggetto_id)`, `SECURITY DEFINER`: livello `TUTTO` sul cliente, e l'azienda
  dell'operatore ha un conto del soggetto (D-P12 c, scritta sul modello vero con E-7: un operatore ha un'azienda
  sola). Quando un operatore crea un cliente su un soggetto da verificare, il BE gli propone la verifica: è il
  momento naturale, ma resta un gesto suo.
- **Il freno della fattura** (D-P6 esteso da D-P10): un motivo nuovo in `script.fn_check_fattura_emettibile`, la
  sede che c'è già e che `trgfn_fatture_guard_stato` legge entrando in `EMESSA`: la fattura di un soggetto da
  verificare, privato o partita IVA, non si emette. L'ordine si accetta (R-3-bis).
- **La ricevuta dello shop** segue la fattura (D-P10, punto 1 di D-P8): la stessa regola, nella sede dove la
  ricevuta nasce (`shop.ricevute` non ha uno stato «emessa»; la sede si legge in costruzione).

**4. La finestra di correzione dell'identificativo (D-P8, D-P12 c, E-7).** Cambia la regola che oggi sta in un posto
solo, `anagrafiche.fn_id_fiscale_bloccato` (e la sua lettura sulla riga, `fn_soggetto_id_fiscale_bloccato`, che il
form usa da `dbops.lock_columns_conditional`). La funzione oggi risponde sul valore e su chi agisce; da qui risponde
anche sul soggetto:
- finché il soggetto non ha un **documento fiscale emesso** di qualunque suo ruolo (la fattura entrata in
  `EMESSA`, la ricevuta dello shop, i documenti fiscali d'acquisto quando ci saranno), stato, codice fiscale e
  partita IVA li corregge l'operatore col livello `TUTTO` **se tutti i conti del soggetto sono della sua azienda**;
  altrimenti, e dopo la finestra, il SUPER_ADMIN, come oggi;
- «il soggetto ha un documento fiscale» è un BB nuovo accanto a `fn_ba_ha_storia_emittente`, o lo stesso con un
  filtro sulle famiglie: si sceglie in costruzione leggendo il corpo di quello, con la regola del 2;
- correggere il codice non tocca le vesti del soggetto: la revoca resta un gesto a parte (D-P8, punto 3).
- È una garanzia ritirata: GR-I-1, sotto.

**5. La domanda d'iscrizione: `anagrafiche.iscrizioni` (D-IS-3 b, D-P5, D-P7).**
- Colonne: la porta e l'azienda della porta, l'utility scelta, l'email (minuscola, senza spazi), la natura
  (`config.tipi_soggetto_dettaglio`: `PR`, `DI`, `SP`, `SC`, `ENC`, quelle che le due porte di creazione accettano),
  lo stato del soggetto (D-P9), l'**identificativo dichiarato** nella forma in cui il DB lo confronta (codice fiscale
  e partita IVA come `soggetti.id_fiscale_univoco_cf_piva`), gli altri dati dichiarati con i nomi degli argomenti di
  `fn_crea_soggetto_pf` / `fn_crea_soggetto_pg`, lo stato della domanda, l'esito (soggetto, cliente, chi ha approvato
  o rifiutato, il motivo, quando).
- Stati: `IN_ATTESA` → `CONFERMATA`, `RICHIESTA`, `RIFIUTATA`; `RICHIESTA` → `CONFERMATA` o `RIFIUTATA`
  (l'operatore).
- Una domanda in attesa per porta, email e identificativo dichiarato (D-P7), indice unico parziale: una domanda
  nuova sulla stessa chiave **riscrive la vecchia** e il suo token vecchio si cancella.
- RLS: l'app non scrive (solo i verbi); legge le domande dell'azienda dell'operatore (scope emittente sulla colonna
  dell'azienda), per la lista delle richieste.
- Fuori dallo storico: è un dato di lavoro, classe «nessuno» ([storicizzazione-tabelle](../../guide/storicizzazione-tabelle.md)),
  dichiarato nel registro con la ragione, e la tabella nuova entra nei due registri che una tabella nuova chiede.
- La pulizia (D-P5, B4): un job cancella le domande `IN_ATTESA` col token scaduto e quelle `CONFERMATA` o
  `RIFIUTATA` dopo un numero di giorni **suo**, un parametro nuovo in `config.parameters` (non quello dei token,
  B4); le `RICHIESTA` restano finché l'operatore decide. Il job entra nel registro dei processi.

**6. Il token in una sede sola (D-P4, D-QBE3 b, E-4).** `config.token_monouso` oggi vuole una credenziale
(`auth_user_id NOT NULL`), ha l'hash (`token_hash`, unico), il tipo libero e il legame alla veste dentro `meta`.
- `auth_user_id` diventa facoltativo; nasce `iscrizione_id` (FK verso `iscrizioni`) e `identita_id` (FK verso la
  veste, che oggi sta in `meta`, E-4); un `CHECK` dice che il token è di una credenziale **o** di una domanda.
  `fn_stato_veste` legge la colonna e non più il JSON.
- Un verbo del DB che **consuma** il token: per tipo e hash, non usato e non scaduto, lo segna usato in
  un'istruzione sola e rende la riga (due conferme insieme: una sola vince). Lo usano la conferma dell'iscrizione
  e l'accettazione dell'invito, che oggi il BE fa da sé: si chiude il limite accettato con D-3c-1 (a).
- Il token lo genera il BE e ne calcola l'hash, come oggi per gli inviti (D-IC-2, Tid 2026-12-03): il DB riceve e
  confronta solo l'hash, e il token in chiaro non passa per il database. L'algoritmo è uno e lo scrive la guida dei token.
- È una garanzia ritirata: GR-I-2, sotto.

**7. La credenziale (D-QBE3 b).** Una madre della credenziale del cliente, con dentro i guard di
`fn_crea_auth_user` (il `TRIM`, `E_ADMIN_USERNAME_DUPLICATO`, l'email senza distinguere maiuscole), chiamata dall'invito
dell'operatore e dalla conferma dell'iscrizione; `PortaleRepository.create_auth_user_portale` (l'`INSERT` a mano del
BE) si ritira. Se l'email ha già una credenziale, la conferma la usa: la persona entra con la password che ha.

**8. I verbi dell'iscrizione.**
- `anagrafiche.fn_registra_iscrizione(…)`, `SECURITY DEFINER`, **anonimo**: un'eccezione dichiarata al modello
  «una scrittura = un verbo col guard», come i verbi del login (D-P7). Fa, in ordine: il freno per provenienza
  (D-IC-3: un registro suo per provenienza, col passo di `fn_login_freno_passo` e parametri suoi); l'azienda dalla porta (porta sconosciuta o spenta: un codice); l'utility fra le aperte (una sola: quella;
  nessuna: l'iscrizione su quella porta è chiusa); la natura e lo stato; il controllo dei dati come lo farebbero le
  porte di creazione (forma del codice fiscale e della partita IVA dove c'è un validatore, la coerenza del punto 1);
  la riga, con la sostituzione di D-P7; il token. **Non** guarda se il soggetto esiste: la risposta è sempre la
  stessa («ti abbiamo scritto»), e «esiste già» si decide alla conferma.
- `anagrafiche.fn_conferma_iscrizione(…)`, `SECURITY DEFINER`, anonimo: consuma il token (punto 6), blocca la
  domanda, e sotto un lucchetto sulla chiave «stato, identificativo» (due conferme dello stesso codice non creano
  due soggetti, né urtano l'indice a metà) decide:

  | Il soggetto (stato, identificativo) | Che cosa succede |
  | --- | --- |
  | non esiste | **R-1**: il soggetto (`fn_crea_soggetto_pf` o `_pg`, col contatto dell'email confermata), **da verificare**; il cliente sotto l'azienda della porta con l'utility scelta (`fn_crea_cliente`, `p_emittente_soggetto_ruolo_id`), `AT` (D-P6); la credenziale (punto 7); la veste `CLIENTE` accesa sull'azienda (madre della veste). `CONFERMATA` |
  | esiste, verificato, l'email è fra i suoi contatti, **privato** | **R-2** (D-P2, D-P11): già cliente di X, solo la veste su X; cliente solo di Y, un cliente e un conto sotto X con l'utility scelta, e la veste su X. `CONFERMATA` |
  | esiste, verificato, l'email è fra i suoi contatti, **partita IVA**, cliente solo di Y | `RICHIESTA` all'operatore di X (D-P11) |
  | esiste, verificato, l'email è fra i suoi contatti, **partita IVA**, già cliente di X | `RICHIESTA` all'operatore di X (D-IC-4): il contatto non prova il potere di rappresentare la società |
  | esiste ma è da verificare, oppure l'email non è fra i suoi contatti | `RICHIESTA` all'operatore di X (D-P1) |
  | la veste su (credenziale, soggetto, X) è revocata | niente nasce: `RIFIUTATA`, col motivo (la revoca tiene, R-4) |
  | la credenziale dell'email ha una veste su un'altra persona fisica (l'email di famiglia, di un referente) | `RICHIESTA` all'operatore di X (Q-CR-5, Tid 2026-12-06): l'email non basta a dire chi è la persona |

  Il corpo che crea è una madre interna, `fn_applica_conferma_iscrizione(iscrizione_id)`, senza `EXECUTE` per l'app:
  la chiamano la conferma col token, l'approvazione dell'operatore e, quando ci sarà, la strada del provider (D-M9),
  dove l'email è provata da chi la fornisce e il token non c'è. La password, quando la credenziale è nuova, arriva
  con la conferma.
- `anagrafiche.fn_approva_iscrizione(id)` e `fn_rifiuta_iscrizione(id, motivo)`, `SECURITY DEFINER`, per
  l'operatore: livello `TUTTO` sul cliente e l'azienda della domanda nel suo scope. Si approva solo una `RICHIESTA`.
  Approvare crea o aggancia come la tabella sopra; **non** verifica il soggetto, che resta un gesto a parte.

**9. I codici e i pgTAP.**
- I codici nuovi a catalogo con i loro messaggi (porta, iscrizione chiusa, utility non aperta o col PDP, codice
  fiscale incoerente, token non valido, domanda non in richiesta, fattura di un soggetto da verificare, freno). Il
  token scaduto, già usato o inesistente risponde **con lo stesso codice**: la risposta non dice quale dei tre.
- pgTAP che costruiscono ogni caso (regola zero: nessuno itera sui dati): porta spenta; nessuna utility aperta, una,
  due; utility col PDP rifiutata come aperta; codice fiscale incoerente e coerente, stato estero; domanda sostituita
  (il token vecchio non vale più); token scaduto, usato, inesistente (stesso codice); ogni riga della tabella del
  punto 8; due conferme dello stesso codice insieme; veste revocata; la fattura e la ricevuta di un soggetto da
  verificare rifiutate, e emesse dopo la verifica; la finestra dell'identificativo (operatore con tutti i conti
  nella sua azienda: corregge; con un conto su un'altra azienda: no; dopo la prima fattura: solo il SUPER_ADMIN);
  la verifica da un operatore senza conti del soggetto nella sua azienda, rifiutata; la pulizia per stato.

**Garanzie ritirate**

| # | Oggetto | La proprietà che i lettori davano per scontata | Lettori lato DB |
| --- | --- | --- | --- |
| GR-I-1 | `soggetti.codice_fiscale`, `partita_iva`, `stato_id` | «un identificativo scritto lo cambia solo il SUPER_ADMIN» | da censire in costruzione, uno per uno: chi copia l'identificativo altrove (istantanee di ordini e documenti non fiscali, titoli IVA, il catasto delle istanze) e chi lo usa come chiave stabile; i documenti fiscali **non ne dipendono**, perché la finestra si chiude al primo |
| GR-I-2 | `config.token_monouso.auth_user_id` | «ogni token ha una credenziale» | `fn_stato_veste` (legge per veste: **si adegua** con `identita_id`), `config.fn_cleanup_token_scaduti` (**non ne dipende**: scadenza e uso). Lato BE il censimento lo fa il team |
| GR-I-3 | `script.fn_check_fattura_emettibile` | «l'emissione dipende solo dalla fattura e dalle sue righe» | `vendite.trgfn_fatture_guard_stato` (**non ne dipende**: rende i motivi che riceve), `vendite.fn_ricalcola_riepilogo_iva_fattura` (da leggere in costruzione); lato BE la pipeline di fatturazione, che deve reggere il rifiuto di una fattura del lotto |
| GR-I-4 | `anagrafiche.contatti.email` | «un contatto è un recapito» | da qui un'email fra i contatti di un privato verificato apre da sé un conto con un'altra azienda (R-2): chi scrive un contatto concede di fatto un accesso. Nessun lettore DB cambia; lo dice la guida dei contatti |

**Le guide** (`scripts/guide_coinvolte.py` sugli oggetti del giro, 2026-12-03: 14 guide, 3 note)

| Guida o nota | Esito |
| --- | --- |
| [architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md) | **indietro, già dichiarata** (§8.2, la registrazione come stub e solo shop): si riscrive col giro; §3.2 (il freno del login) coerente, l'iscrizione ne riusa il passo |
| [risorse-umane-e-accessi](../../guide/risorse-umane-e-accessi.md) | **indietro al giro**: il token di una domanda, non solo di una credenziale; l'accettazione dell'invito diventa un verbo; la madre della credenziale |
| [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md), `_identificativo-fiscale` | **contraddette, cambio di modello già deciso** (D-P8, 2026-12-03, revoca in parte la regola del 2026-11-09 e D-T5-3 a): la finestra di correzione; e **indietro**: il segno «da verificare», la coerenza del codice fiscale |
| [generazione-cliente](../../guide/generazione-cliente.md) | **indietro al giro**: un cliente nasce dalla conferma di un'iscrizione, attivo, sotto un soggetto da verificare |
| [emittenti-fiscali](../../guide/emittenti-fiscali.md), `_emittente-del-billing-account` | **indietro al giro**: le utility aperte all'iscrizione; il conto nato senza operatore prende l'azienda della porta, non il gestore globale |
| [gestione-dei-contatti](../../guide/gestione-dei-contatti.md), `_contatto-predefinito` | **indietro al giro**: GR-I-4; il contatto predefinito nasce dall'email confermata |
| [fatturazione](../../guide/fatturazione.md), [iva-risolutore-di-riga](../../guide/iva-risolutore-di-riga.md) | **indietro al giro**: il motivo nuovo dell'emissione (GR-I-3) |
| `gestione-delle-istanze-utility` | coerente: l'istanza fittizia nasce da `fn_crea_cliente` come oggi; un'utility col PDP non si apre (punto 2) |
| `gestione-dei-pagamenti`, `gestione-pratiche`, `messaggi-audit`, `automazione-db`, `pgtap-come-si-scrive-un-test` | coerenti: nominano gli stessi oggetti con regole che il giro non cambia |

`script.fn_login_freno_passo` non lo cita nessuna guida: è un dettaglio del freno, che
`architettura-multi-face-auth` §3.2 descrive senza nominarlo. Detto in chat; decide Tid se va nel «Vedi anche».

**La richiesta al team BE/FE** (si dettaglia dopo l'apply; l'elenco è il punto di partenza, non il confine)
- Le pagine anonime d'iscrizione e di conferma, col throttle per IP ed email accanto al freno del DB, e la risposta
  sempre uguale; la scelta dell'utility quando ce n'è più d'una; i dati anagrafici completi per i privati e le ditte.
- La porta dall'indirizzo, passata ai verbi (gli host ammessi: il DB si fida del BE, il limite scritto del modello).
- L'accettazione dell'invito passa dal verbo che consuma il token; l'invito usa la madre della credenziale e ritira
  `create_auth_user_portale`.
- Il ritiro di `_valida_cf_congruenza` (punto 1).
- La lista delle richieste per l'operatore, con approva e rifiuta; la verifica del soggetto, proposta quando
  l'operatore crea un cliente su un soggetto da verificare; il segno «da verificare» dove il soggetto si mostra.
- Censite chi conta su «ogni token ha una credenziale» (GR-I-2) e chi regge il rifiuto di una fattura del lotto
  (GR-I-3); chi legge `abilita_fattura` e lo stato del cliente prima di fatturare (D-P6: lato DB nessuno).
- Dopo l'apply, il passo 3: il ritiro di `activate-shop` e dello stub `shop/register/check-email/`, e la chiusura
  dell'`INSERT` dell'app sulle vesti.

**Decisioni per Tid** (nate dalla riscrittura; decise il 2026-12-03)

| # | Domanda | Proposta |
| --- | --- | --- |
| D-IC-1 | La coerenza fra codice fiscale e dati anagrafici: solo nell'iscrizione, o anche nel guard dei soggetti, per ogni creazione e modifica (il residuo aperto) | **Anche nel guard**: è la stessa regola, e con la sede nel DB la copia del BE si ritira; altrimenti restano due sedi che rispondono in modo diverso (il BE solo sul sesso, il DB su tutto). Chiude il residuo ✅ **Tid, 2026-12-03: come proposto.** |
| D-IC-2 | Il token: chi lo genera e chi ne calcola l'hash | **Il BE, come oggi per gli inviti**: il DB riceve e confronta solo l'hash, e il token in chiaro non passa mai per il database (né per i parametri di un'istruzione né per i log). L'algoritmo è uno, scritto nella guida dei token ✅ **Tid, 2026-12-03: come proposto.** |
| D-IC-3 | Il freno per provenienza dell'iscrizione | **Un registro suo** (provenienza, domande, freno fino a), col passo di `fn_login_freno_passo` riusato e **parametri suoi**: i registri del login contano fallimenti di una credenziale o di un nome, l'iscrizione conta domande, e un parametro per due significati è il difetto di B4 ✅ **Tid, 2026-12-03: come proposto.** |
| D-IC-4 | Una partita IVA già cliente di X, l'email fra i contatti: la veste nasce da sé? | **No, `RICHIESTA`**: l'argomento di D-P11 vale anche qui. Il contatto non prova il potere di rappresentare la società, e la veste apre i suoi documenti; oggi a dare quella veste è l'invito di un operatore ✅ **Tid, 2026-12-03: come proposto.** |


#### 5.6.6 Q-BE-3 — la credenziale dell'invito del portale (arrivata dal brief anagrafiche, 2026-11-29)

> Spostata qui da [brief-db-revisione-anagrafiche](../work-done/2026/brief-db-revisione-anagrafiche.md) §26.3 (Tid, 2026-11-29), con la
> fase 7 R-BE6 di quel brief. Il motivo: la nascita della credenziale del cliente si progetta in questo brief, col
> giro dell'iscrizione (D-IS-3: «soggetto, cliente, credenziale e veste nascono alla conferma»). Una credenziale che
> nasce dall'invito dell'amministratore e una che nasce dalla conferma di un'iscrizione sono la stessa nascita, e
> vanno progettate una volta. Non è ancora analizzata sul catalogo.

**La domanda del team BE/FE** (2026-11-27, testo intero in quel brief §26.3):
`PortaleRepository.create_auth_user_portale` fa un `INSERT INTO django.auth_user` scritto a mano. È una copia di
`anagrafiche.fn_crea_auth_user` senza il `TRIM` e senza i suoi guard: `E_ADMIN_USERNAME_DUPLICATO`, ed
`E_ADMIN_EMAIL_DUPLICATA` senza distinguere maiuscole. Oggi una corsa fra due inviti arriva come `23505` anonimo. Il
BE ha provato a chiamare la madre, ma il ruolo dell'app **non ha `EXECUTE`** («permesso negato per la funzione
fn_crea_auth_user»), dopo il ritiro del wrapper BE del 2026-11-26. Serve il permesso, oppure una madre del portale.
Il BE resta com'è finché il DB non risponde.

**Che cosa si sa già, in questo brief:**
- la credenziale del portale nasce nella stessa transazione della veste (§4, B7: `_invia_invito_common`), quindi
  non resta mai senza veste, e la sincronizzazione di S59 (§5.1) non la spegne nel mezzo;
- `AuthRepository.crea_auth_user` è ritirato (Tid, 2026-11-26);
- con D-IS-3 **b** la credenziale dell'iscrizione nasce alla conferma, da un verbo del DB.

**Da decidere col giro dell'iscrizione (Tid):** **D-QBE3** — (a) l'`EXECUTE` di `fn_crea_auth_user` all'app,
dichiarato nel loop dei grant (linee-guida-sql §11.8); (b) una madre della credenziale del cliente, che l'invito
dell'amministratore e la conferma dell'iscrizione chiamano tutti e due, con dentro i guard di `fn_crea_auth_user`.
La proposta si scrive con l'analisi del giro, sul catalogo. ✅ **Tid, 2026-12-03: (b)**, con D-P4 (§5.8.3): la madre della credenziale, chiamata dall'invito e dalla
conferma, e il token in una sede sola.

### 5.7 S-T5-a — la credenziale «di un'altra persona» e la ditta individuale (arrivata il 2026-12-01)

Dalla revisione di `anagrafiche` (§20.6 dell'archivio
[brief-db-revisione-anagrafiche-storia](../work-done/2026/brief-db-revisione-anagrafiche-storia.md), giro T5),
portata qui da Tid il 2026-12-01 insieme agli altri residui con un tema proprio.

`E_CREDENZIALE_ALTRA_PERSONA` si decide confrontando `soggetti.id_fiscale_univoco_cf_piva` col codice fiscale passato
(`s.id_fiscale_univoco_cf_piva IS DISTINCT FROM UPPER(TRIM(p_codice_fiscale))`). Per una persona con una ditta
individuale l'identificativo vale «CF P.IVA», e una veste sulla ditta conta come «un'altra persona». Il confronto va
fatto sul codice fiscale. Il segnalato era `fn_crea_operatore_v2`; dal 3c (§5.3.7) il corpo sta in
`anagrafiche.fn_applica_crea_operatore` (letto sulla doc auto-generata il 2026-12-01: il confronto è ancora quello).
Da verificare nell'analisi gli altri punti che confrontano una credenziale con la persona sullo stesso identificativo.

✅ **Tid, 2026-12-06: in L7** (Q-CR-2, §5.15.12): il confronto passa sul codice fiscale, nella madre della credenziale.


### 5.15 La costruzione dell'iscrizione (via di Tid, 2026-12-04)

Il riferimento resta «Che cosa si costruisce» del §5.6.5: qui stanno il piano dei lotti, le domande nate leggendo
il catalogo e, lotto per lotto, ciò che è stato scritto.

#### 5.15.1 I lotti

Un lotto per punto del §5.6.5, nell'ordine delle dipendenze: ogni lotto si prova sullo scratch, Tid lo applica, e
il successivo parte dal catalogo vivo.

| Lotto | Punto | Che cosa | Dipende da |
| --- | --- | --- | --- |
| L1 | 1 | Il BB della coerenza del codice fiscale e il suo ingresso nel guard dei soggetti (D-IC-1) | ~~Q-CF-1 … Q-CF-3~~ (decise il 2026-12-05) |
| L2 | 2 | `aperta_iscrizione` sulle utility gestite, i due guard, «le utility aperte di un'azienda» | — |
| L3 | 3 | `soggetti.da_verificare`, `fn_verifica_soggetto`, il motivo nuovo dell'emissione, la ricevuta | — |
| L4 | 4 | La finestra di correzione dell'identificativo (D-P8, D-P12 c) | L3 |
| L5 | 5 | `anagrafiche.iscrizioni` e la sua scadenza (Q-IS-1: il framework CLEANUP, non un parametro e un job suoi) | L2 |
| L6 | 6 | Il token di una credenziale o di una domanda, `identita_id`, il verbo che lo consuma, il link dell'invito (Q-TK-3), la pulizia col framework CLEANUP (Q-TK-1) | L5 |
| L7 | 7 | La madre della credenziale del cliente | — |
| L8 | 8 | Il freno per provenienza, `fn_registra_iscrizione`, `fn_conferma_iscrizione`, la madre interna, approva e rifiuta | L1 … L7 |
| L9 | 9 | I codici che restano, i pgTAP trasversali, le guide del §5.6.5; la richiesta al team BE/FE | L8 |

#### 5.15.12 Il lotto L7: la madre della credenziale del cliente — che cosa dice il catalogo (letto su dbdev il 2026-12-06; decise il 2026-12-06)

Il punto 7 del §5.6.5, con D-QBE3 (b) e la domanda R-BE6 del team BE (§5.6.6). Analisi, nessuno sviluppo.

**Che cosa c'è**

| Oggetto | Fatto | Che cosa vuol dire per L7 |
| --- | --- | --- |
| `anagrafiche.fn_crea_auth_user` | INVOKER, `EXECUTE` solo del proprietario. Valida username, email e hash (`E_ADMIN_VALIDAZIONE`), rifiuta username (`E_ADMIN_USERNAME_DUPLICATO`) ed email (`E_ADMIN_EMAIL_DUPLICATA`, senza maiuscole via `script.fn_get_auth_user_id_for_email`), inserisce col `TRIM`, `is_active` vero. Nessun lucchetto: fra il controllo e l'`INSERT` due chiamate sulla stessa email arrivano all'indice `ix_auth_user_email_lower_unique` con un `23505` nudo | resta il passo che crea; la madre ci gira attorno |
| I chiamanti di `fn_crea_auth_user` (`prosrc`) | `fn_applica_crea_operatore` (solo se l'email non ha credenziale), `fn_provisiona_dati_di_sviluppo` (gli utenti `dev_*@sviluppo.invalid`) | il cliente oggi **non** passa dal DB: la credenziale la scrive il BE (`create_auth_user_portale`, un `INSERT` suo, R-BE6) |
| `fn_applica_crea_operatore`, passo 1 | **trova o crea** la credenziale dell'email: `fn_get_auth_user_id_for_email`; se c'è, `FOR UPDATE` sulla riga di `auth_user`, `E_CREDENZIALE_GIA_OPERATORE`, `E_CREDENZIALE_ALTRA_PERSONA` (una veste della credenziale su una persona fisica diversa), `riusata`; altrimenti `fn_crea_auth_user`. Il consenso al riuso (`p_riusa_auth_user_id`, `E_CREDENZIALE_DA_CONFERMARE`, con username e vesti da `script.fn_get_credenziale_per_email`) viene **dopo** il soggetto | è la **prima copia** di ciò che la madre del cliente deve fare: la madre è la seconda, quindi si estrae (regola del 2) |
| `E_CREDENZIALE_ALTRA_PERSONA` | confronta `soggetti.id_fiscale_univoco_cf_piva` col codice fiscale passato (flusso A) o l'id del soggetto (flusso B), sulle vesti dei soggetti `tipo_soggetto_id = 'PF'`. La ditta individuale (`DI`) è `PF`, e il suo identificativo vale «CF P.IVA»: la veste sulla ditta della stessa persona conta come «un'altra persona» | è S-T5-a (§5.7), sia nel flusso A sia nel B. Il confronto giusto è sul `codice_fiscale` |
| `anagrafiche.fn_invita_veste` | `DEFINER`, app: guard sul tipo e sull'azienda (`fn_guard_gestione_veste`), la porta principale, poi `fn_crea_veste` spenta. Riceve **`p_auth_user_id`**: la credenziale la trova o la crea il BE prima di chiamarlo | la madre entra qui: l'invito riceve l'email, non la credenziale |
| Il consenso al riuso, fuori dall'operatore | il DB non lo chiede: `fn_invita_veste` non ha `p_riusa_auth_user_id`. La guida `architettura-multi-face-auth` §3.1 lo scrive come regola di ogni veste («creare una veste su un'email che ha già una credenziale riusa quella, ma non in silenzio») | per il cliente la regola oggi la tiene, se la tiene, solo il BE: Q-CR-3 |
| `script.fn_applica_crea_utente_tecnico` | un suo `INSERT INTO django.auth_user`, senza email, con la password inutilizzabile `'!' \|\| md5(…)` (la convenzione di Django) | non è una credenziale di una persona e non passa da `fn_crea_auth_user` (che vuole l'email); la password inutilizzabile però serve anche all'invito del cliente: Q-CR-4 |
| `django.auth_user` | l'app ha `INSERT`, `SELECT`, `UPDATE`; niente RLS, niente trigger | chiudere l'`INSERT` dell'app è il passo 8 della testata (dopo `activate-shop`), non L7 |
| `config.credenziali` | la riga dello stato della credenziale; nessun verbo la crea alla nascita (la scrivono i verbi del login e del blocco) | non riguardata: la madre non la tocca |

**Che cosa ne segue, senza decisioni nuove**
- Il lucchetto: la madre serializza le nascite sulla **chiave dell'email** (`lower(btrim(email))`) prima di cercare la
  credenziale. Così due inviti, o un invito e una conferma, sulla stessa email non arrivano al `23505`: il secondo
  aspetta e trova la credenziale del primo. È la corsa che il team BE ha segnalato (R-BE6).
- La madre è interna: nessun `EXECUTE` per l'app, come `fn_crea_auth_user` e `fn_crea_veste`. La chiamano i verbi
  (l'operatore, l'invito, in L8 la conferma) e i dati di sviluppo; entra nelle tre sedi delle riservate.
- `fn_invita_veste` con l'email cambia firma, e il BE oggi chiama quella con la credenziale: la firma nuova nasce
  **accanto** alla vecchia, e la vecchia si ritira quando il BE passa (si consolida in L9). Prima cambia il DB.
  La firma nuova rende la veste, la credenziale e `riusata`: oggi rende solo la veste, e il BE sceglie il tipo del
  token (invito o attivazione cross) da `riusata` (verifica del 2026-12-06).
- `fn_invita_veste` invita anche il fornitore (`FORNITORE_PORTALE`): la madre è la nascita della credenziale di
  **ogni** veste invitata, non solo del cliente, e vale per tutte e due.
- Con Q-CR-2 e Q-CR-3 (a) l'invito ha **due rifiuti nuovi**, `E_CREDENZIALE_ALTRA_PERSONA` ed
  `E_CREDENZIALE_DA_CONFERMARE`: sono regole nuove, non garanzie ritirate, e vanno nella richiesta al team BE/FE.
- ~~Nell'operatore cambia l'ordine dei rifiuti~~ ⚠️ *Corretto alla costruzione, 2026-12-06*: con Q-CR-5 l'«altra
  persona» non sta nella madre, e l'operatore chiama il suo guard dopo `E_CREDENZIALE_GIA_OPERATORE`, come oggi.
  L'ordine dei rifiuti non cambia (`E_CREDENZIALE_GIA_OPERATORE`, `E_CREDENZIALE_ALTRA_PERSONA`, il consenso).
- La conferma dell'iscrizione (L8) **non** chiede il consenso: il token prova che l'email è di chi conferma, e il
  consenso è il suo (punto 7: «se l'email ha già una credenziale, la conferma la usa»).

**Decisioni per Tid**

| # | Domanda | Proposta |
| --- | --- | --- |
| Q-CR-1 | **La forma della madre.** | Una funzione interna, `anagrafiche.fn_applica_credenziale_dell_email(email, codice fiscale della persona, username, hash, nome, cognome)` → `(auth_user_id, riusata)`: il lucchetto sull'email, trova o crea (con `fn_crea_auth_user`), `E_CREDENZIALE_ALTRA_PERSONA` dove si sa dire. Il passo 1 di `fn_applica_crea_operatore` passa alla madre nello stesso giro (la copia si ritira); `E_CREDENZIALE_GIA_OPERATORE` resta dell'operatore, perché riguarda solo lui ✅ **Tid, 2026-12-06: come proposto.** ⚠️ *Corretta da Q-CR-5: `E_CREDENZIALE_ALTRA_PERSONA` non sta nella madre, ma in un building block suo, chiamato dall'operatore e dall'invito.* |
| Q-CR-2 | **S-T5-a in L7.** Con la madre il confronto «un'altra persona» sta in un posto solo | **Sì, qui**: il confronto passa sul `codice_fiscale` delle vesti su persone fisiche, contro il codice fiscale della persona (operatore, flusso A: quello passato; flusso B e invito: quello del soggetto, se è `PF`). Senza codice fiscale da confrontare (una società, uno straniero senza codice) non si sa dire, e decide il consenso. I testi di `E_CREDENZIALE_ALTRA_PERSONA` («come operatore») diventano generali. Chiude la decisione aperta 9 della testata ✅ **Tid, 2026-12-06: come proposto**, S-T5-a si costruisce in L7. |
| Q-CR-3 | **Il consenso al riuso nell'invito del cliente.** La guida lo dà per ogni veste, il DB lo chiede solo all'operatore | **(a)** `fn_invita_veste` riceve anche `p_riusa_auth_user_id` e chiede il consenso come l'operatore: la regola del consenso diventa un building block (la seconda copia), chiamato dall'operatore e dall'invito, e la guida resta vera. (b) Riuso in silenzio per il cliente: la guida si corregge, ed è un cambio di modello ✅ **Tid, 2026-12-06: (a).** |
| Q-CR-4 | **Username e password della credenziale nuova di un cliente.** Nell'iscrizione nessuno sceglie lo username, e all'invito la password non c'è ancora | Lo username, se chi chiama non lo passa, è l'email minuscola e senza spazi, lo stesso per invito e conferma (l'operatore continua a passare il suo). La password, se non arriva (l'invito), è **inutilizzabile**: la sceglie la persona dal link. La convenzione di Django («`!` e un valore a caso») diventa un building block, usato anche dall'utente tecnico (regola del 2) ✅ **Tid, 2026-12-06: come proposto.** ⚠️ *Lo username uguale all'email non regge sempre: Q-CR-7.* |
| Q-CR-5 | **`E_CREDENZIALE_ALTRA_PERSONA` nella conferma dell'iscrizione** (nata dalla verifica del 2026-12-06). Con Q-CR-1 il controllo sta nella madre, e la madre la chiama anche la conferma (L8). Caso: l'email di famiglia, o quella di un referente, la cui credenziale ha già una veste su un'altra persona fisica. La conferma anonima va in errore, la transazione torna indietro, il token resta buono, e la tabella del punto 8 del §5.6.5 non ha una riga per questo caso | **Il controllo esce dalla madre** e diventa un building block, chiamato dall'operatore e dall'invito; nella conferma il caso è una riga in più della tabella del punto 8: **`RICHIESTA` all'operatore** dell'azienda, come ogni caso in cui l'email non basta a dire chi è la persona. ✅ **Tid, 2026-12-06: come proposto.** |
| Q-CR-6 | **La persona fisica senza codice fiscale** (nata dalla verifica del 2026-12-06). Q-CR-2 dice «senza codice fiscale decide il consenso». Oggi invece si rifiuta: nel flusso B il confronto è sul soggetto, che c'è anche senza codice; nel flusso A una veste su una persona fisica senza codice risulta «diversa» (`IS DISTINCT FROM NULL` è vero). Con Q-CR-2 così com'è scritta, tutti e due i casi passano al consenso: si allenta anche per gli stranieri senza codice, non solo per la ditta individuale | **Il confronto sul codice fiscale quando ce l'hanno tutte e due; altrimenti sul soggetto, come oggi.** Due soggetti diversi senza codice restano due persone; la ditta individuale, che il codice ce l'ha, è la stessa persona. Così GR-I-5 allenta solo il caso della ditta ✅ **Tid, 2026-12-06: come proposto.** |
| Q-CR-7 | **Lo username di default** (nata dalla verifica del 2026-12-06). `username` è `varchar(150)`, l'email `varchar(254)`: un'email più lunga di 150 caratteri non entra (`22001`). E `auth_user_username_key` è unico e distingue le maiuscole: l'email può essere già lo username di un'altra credenziale, e la conferma anonima risponde `E_ADMIN_USERNAME_DUPLICATO` senza via d'uscita. Allargare la colonna a 254 non è la strada: `django.auth_user` è di Django (il suo modello dice 150, e lo schema lo scrive il suo `migrate`, dopo Liquibase), e cambiarla vuol dire un modello utente del BE | **Lo username di default è l'email solo se entra e se è libero; altrimenti un nome derivato**: l'email tagliata con un suffisso che lo rende unico, entro i 150. La regola sta nel building block di Q-CR-4, e nessuno la vede se il login avviene con l'email. Da chiedere al team BE/FE: il login di una porta usa lo username o l'email ✅ **Tid, 2026-12-06: come proposto.** |

**Garanzie ritirate**

| # | Oggetto | La proprietà che i lettori davano per scontata | Lettori lato DB |
| --- | --- | --- | --- |
| GR-I-5 | `E_CREDENZIALE_ALTRA_PERSONA` (con Q-CR-2) | «una credenziale con una veste su un altro soggetto persona fisica non diventa operatore di questo» | nessun lettore DB: il codice lo solleva solo `fn_applica_crea_operatore`. Allenta il caso del titolare di una ditta individuale, che resta la stessa persona. ⚠️ *Verifica del 2026-12-06*: con Q-CR-2 così com'è scritta, il codice smette di fermare anche la persona fisica senza codice fiscale (passa al consenso). Con Q-CR-6 (Tid, 2026-12-06: senza codice fiscale si confronta il soggetto, come oggi) resta il solo caso della ditta |

**Le guide** (`scripts/guide_coinvolte.py` su `fn_crea_auth_user`, `fn_get_auth_user_id_for_email`,
`config.credenziali`, `fn_applica_crea_operatore`, `fn_crea_operatore`, `fn_accetta_invito_veste`, 2026-12-06)

| Guida o nota | Esito |
| --- | --- |
| `risorse-umane-e-accessi` | **indietro al lotto**: `fn_crea_auth_user` «la chiama solo la funzione dell'operatore»; la madre, l'invito che riceve l'email, `E_CREDENZIALE_ALTRA_PERSONA` sul codice fiscale. ✅ *Aggiornata con L7, 2026-12-06* |
| `architettura-multi-face-auth` | §3.1 (il consenso per ogni veste): **coerente** per l'invito, con Q-CR-3 (a) decisa il 2026-12-06; **indietro per L8**: la conferma dell'iscrizione riusa la credenziale senza consenso (punto 7 del §5.6.5, il token prova l'email), e la guida lo dirà come eccezione; §8.1 punto 2 («crea o riusa la credenziale»): **indietro**, ora lo fa il DB, anche per il fornitore. ✅ *§3.1 e §8.1 aggiornati con L7, 2026-12-06* (l'eccezione della conferma si scrive con L8) |
| `architettura-permessi-e-autorizzazioni` | coerente: l'invito resta il verbo col guard, prima di scrivere; la madre è interna come `fn_crea_veste` |
| `_ultimo-super-admin` | non riguardata: nomina `config.credenziali` per il blocco, che la madre non tocca |

`anagrafiche.fn_applica_crea_operatore` non lo cita nessuna guida: è la primitiva interna del verbo, che le guide
descrivono col nome del verbo. Non manca una guida.

Rilanciato dalla verifica del 2026-12-06 anche su `fn_invita_veste`, `fn_crea_veste`, `fn_get_credenziale_per_email`,
`fn_applica_crea_utente_tecnico`, `fn_provisiona_dati_di_sviluppo`: le stesse tre guide, nessuna persa. Gli orfani
sono quattro, e nessuno è inutilizzato (orfano vuol dire «nessuna guida lo cita», non «nessuno lo chiama»):

- `fn_applica_crea_operatore`: lo chiamano `fn_crea_operatore`, `fn_crea_primo_amministratore`,
  `fn_provisiona_dati_di_sviluppo`, la fixture `dbops.fn_pgtap_fixture_crea_operatore`;
- `script.fn_get_credenziale_per_email`: lo chiama `fn_applica_crea_operatore`, e l'app lo esegue per il dialogo di
  conferma del riuso;
- `script.fn_applica_crea_utente_tecnico`: lo chiamano `script.fn_crea_utente_tecnico` e la sua fixture pgTAP;
- `anagrafiche.fn_provisiona_dati_di_sviluppo`: lo chiama il comando `provision_utenti_sviluppo` del BE.

Sono primitive interne o strumenti di sviluppo, che le guide descrivono col nome del verbo: non manca una guida, e
nessuno si ritira.

**Che cosa si scriverà** (decise il 2026-12-06; col via e il range di Tid)
- La madre; il building block del consenso (Q-CR-3 a), quello dell'«altra persona» (Q-CR-5: codice fiscale se
  tutte e due lo hanno, altrimenti il soggetto, Q-CR-6), quello della password inutilizzabile e dello username di
  default (Q-CR-4, Q-CR-7: l'email se entra nei 150 caratteri ed è libera, altrimenti l'email tagliata con un
  suffisso che la rende unica).
- `fn_applica_crea_operatore`: il passo 1 dalla madre, il consenso dal building block.
- `fn_invita_veste` con l'email, accanto alla firma di oggi; rende veste, credenziale e `riusata`.
- `fn_applica_crea_utente_tecnico` e `fn_provisiona_dati_di_sviluppo` sui building block, dove li toccano.
- I testi di `E_CREDENZIALE_ALTRA_PERSONA` **ed `E_CREDENZIALE_DA_CONFERMARE`** nei due CSV (tutti e due parlano
  dell'operatore, e con Q-CR-3 (a) li solleva anche l'invito); la postura (le tre sedi delle riservate).
- pgTAP: nuova e riusata; due nascite sulla stessa email insieme (una crea, l'altra riusa, nessun `23505`), che in
  una transazione sola non si prova: la prima nascita da una seconda sessione con `dblink` (installato, già usato dai
  test di `maintenance/`), la seconda con un `lock_timeout` breve, che deve aspettare il lucchetto;
  la ditta individuale e il privato della stessa persona (non è «un'altra persona»); due persone fisiche diverse
  (lo è); due persone fisiche senza codice fiscale su soggetti diversi (lo è, Q-CR-6) e sullo stesso soggetto (non
  lo è); una veste solo su una società (decide il consenso); la conferma con l'email di un'altra persona
  (`RICHIESTA`, Q-CR-5: in L8); il consenso dell'invito; username e password di default, con l'email più lunga di
  150 caratteri e con l'email già usata come username da un'altra credenziale (Q-CR-7). Si adeguano `test-crea-operatore-riusa-credenziale-v1`, `test-fn-crea-auth-user`,
  `test-credenziale-email-unica-v1`, `test-fn-crea-veste-e-invito-v1`.
- Le guide qui sopra.

**Richiesta al team BE/FE** (L7; si consolida con L9)
- `PortaleRepository.create_auth_user_portale` si ritira: l'invito chiama `fn_invita_veste` con l'email (e, con
  Q-CR-3 a, la credenziale confermata), che trova o crea la credenziale. Il tipo del token (invito o attivazione
  cross) si sceglie da `riusata`, che la firma nuova rende.
- L'invito ha due rifiuti nuovi: `E_CREDENZIALE_DA_CONFERMARE` (il dialogo di conferma, come per l'operatore, con
  `script.fn_get_credenziale_per_email`) ed `E_CREDENZIALE_ALTRA_PERSONA`.
- Vale per il cliente **e per il fornitore**: censire chi conta su «la credenziale di una veste invitata la crea il
  BE» e sullo username che il BE sceglie oggi.
- Per Q-CR-7: il login delle porte usa lo username o l'email?

**L7 costruito** (2026-12-06, range `20261206-37` … `47`, l'altra sessione ferma)

| changeSet | Che cosa |
| --- | --- |
| `20_code/script/…-37` | `script.fn_password_inutilizzabile()`: la convenzione di Django, «`!`» e un valore a caso |
| `20_code/script/…-38` | `script.fn_username_di_default(email)`: l'email minuscola se entra nei 150 caratteri ed è libera; altrimenti l'email tagliata a 141 con `-` e 8 caratteri di md5, fino a 100 tentativi (Q-CR-7) |
| `20_code/anagrafiche/…-39` | `anagrafiche.fn_credenziale_di_altra_persona(auth_user, soggetto, codice fiscale)`: il predicato; codice fiscale se ce l'hanno tutte e due le persone, altrimenti il soggetto (Q-CR-2, Q-CR-6) |
| `…-40` | `anagrafiche.fn_guard_credenziale_stessa_persona(…, email, porta)`: `E_CREDENZIALE_ALTRA_PERSONA` (Q-CR-5) |
| `…-41` | `anagrafiche.fn_guard_riuso_credenziale_confermato(email, trovata, riusa, porta)`: il blocco del consenso, spostato com'era dall'operatore (Q-CR-3 a) |
| `…-42` | la madre `anagrafiche.fn_applica_credenziale_dell_email(email, username, hash, nome, cognome)` → `(auth_user_id, riusata)`: lucchetto advisory sull'email normalizzata, `FOR UPDATE` sulla credenziale trovata, `fn_crea_auth_user` coi default (Q-CR-1, Q-CR-4) |
| `…-43` | `fn_applica_crea_operatore`: il passo 1 dalla madre, i due guard; le copie ritirate (`v_vesti`, il blocco del consenso). Gli id della credenziale su `identita_digitali.auth_user_id%TYPE` |
| `…-44` | `anagrafiche.fn_invita_veste(email, soggetto_ruolo, ruolo, emittente, riusa, nome, cognome)` → `(identita_id, auth_user_id, riusata)`, DEFINER, accanto alla firma di oggi (sette argomenti, senza DEFAULT: nessuna chiamata ambigua) |
| `20_code/script/…-45`, `20_code/anagrafiche/…-46` | `fn_applica_crea_utente_tecnico` e `fn_provisiona_dati_di_sviluppo` sulla password inutilizzabile (le copie ritirate) |
| `90_end/…-47` | la madre riservata: le tre sedi (questo forward, `v_fn_riservate` nel loop `20260205-41`, `provision_zeroerp.sql`) |

Anche: le note dei due codici in `codici_errore.csv` e i testi italiani in `messaggi_errore.csv` (generali, non più
«come operatore»); il pgTAP nuovo `anagrafiche/test-credenziale-dell-email-v1` (17 test: nuova e riusata, il consenso
dell'invito, l'altra persona, la ditta individuale, la persona senza codice fiscale su soggetti diversi e sullo stesso,
username e password di default, il lucchetto con `dblink`, la postura); `script/test-fn-get-credenziale-per-email-v1`
adeguato (il presidio sul testo ora guarda il guard, chiamato da operatore e invito); le pagine manuali di
`fn_crea_operatore`, `fn_applica_crea_operatore`, `fn_crea_auth_user`, `fn_get_credenziale_per_email`; le due guide.

**La prova** (`scripts/prova_changeset.py`, scratch, 2026-12-06): gli undici changeSet in testa, catalogo uguale prima e
dopo il `ROLLBACK`; il test nuovo 17/17, ma il test 14 (il lucchetto) sullo scratch si salta, perché manca
`myapp.dblink_log_connection`: si prova davvero su dbdev col runner. Verdi coi changeSet in testa i vicini:
riusa-credenziale (20), fn-crea-auth-user (7), credenziale-email-unica (9), crea-veste-e-invito (15),
fn-crea-operatore (12), primo-amministratore (18), area-accessi (18), vesti-sync (14), risorsa-umana-gia-presente (8),
processo-vivo (26), definer-senza-public (5), porte-url-principale (22), fn-get-credenziale-per-email (9).
`test-credenziale-di-sistema-v1`: due rossi preesistenti, uguali senza e con L7. I quattro test che l'analisi dava da
adeguare sono verdi senza modifiche: il comportamento dell'operatore non cambia.

**L'apply** (Tid, 2026-12-06): `20261206-37` … `48` applicati su dbdev; pgTAP verdi col runner, compreso il test 14
di `test-credenziale-dell-email-v1` (il lucchetto con `dblink`, che sullo scratch si saltava) e
`test-crea-primo-amministratore-v1` 21/21; doc auto-generata rigenerata (le sei pagine nuove: la madre, i due guard,
il predicato, username e password di default). Resta il commit.

**Da aggiungere alla richiesta al team BE/FE** (dalla costruzione)
- Le note di `E_CREDENZIALE_ALTRA_PERSONA` ed `E_CREDENZIALE_DA_CONFERMARE` sono cambiate in `codici_errore.csv`: si
  rigenera `error_policies_generated.py`.
- La firma vecchia di `fn_invita_veste` (quattro argomenti, la credenziale) si ritira in L9, quando il BE è passato.

**Dalla verifica di L7** (`/verifica-db`, 2026-12-06)
- **Q-CR-8 — il primo amministratore senza password.** Con Q-CR-4 `fn_applica_crea_operatore` non rifiuta più
  username e password mancanti su un'email nuova: la madre mette lo username di default e una password
  inutilizzabile. Per l'operatore va bene (la veste nasce spenta e la accende l'invito). Ma
  `fn_crea_primo_amministratore` passa dalla stessa primitiva e **accende subito** la veste, senza invito: chiamato
  senza `p_password_hash` crea un SUPER_ADMIN che non può entrare, e il verbo non si riapre più
  (`E_PRIMO_AMMINISTRATORE_GIA_PRESENTE`). Il reset della password di Django salta le credenziali con password
  inutilizzabile. Prima di L7 lo fermava `fn_crea_auth_user` (`E_ADMIN_VALIDAZIONE`). Q-CR-4 diceva «l'operatore
  continua a passare il suo», e la costruzione ha esteso il default a tutti i chiamanti della primitiva. Proposta:
  il verbo del primo amministratore chiede username e password da sé, prima della primitiva (`E_ADMIN_VALIDAZIONE`,
  com'era), con un pgTAP che costruisce la chiamata senza password; l'operatore resta col default. Da decidere: se
  vale anche per l'operatore (cioè il default della password solo per l'invito, come diceva Q-CR-4).
  ✅ **Tid, 2026-12-06: 1 + (a)**: il primo amministratore li esige, l'operatore resta col default (la password la
  sceglie dal link dell'invito). Costruita in `20_code/anagrafiche/20261206-48`: il controllo sta **dopo** la
  primitiva, sul suo esito `riusata` (deciso dalla madre sotto il lucchetto), e vale solo per la credenziale nuova;
  su quella riusata la password non serve. pgTAP `test-crea-primo-amministratore-v1` 19-21 (senza password, senza
  username, non nasce niente) e il 17 che riusa senza password; rossi con L7 senza il `48`, verdi con. Pagina
  manuale e `risorse-umane-e-accessi` §Il primo amministratore aggiornate.

#### 5.15.13 Ciò che i lotti chiusi lasciano a L8 e L9 (raccolto il 2026-12-06)

I lotti L1 … L6 sono nell'[archivio](../work-done/2026/brief-db-accessi-area-clienti-storia.md) (§5.15.2-§5.15.11, spostati il 2026-12-06). Qui resta ciò che serve ancora.

**Per L8**
- La fixture `dbops.fn_pgtap_segna_da_verificare(soggetto)` accende il segno «da verificare» come farà la conferma: i pgTAP di L8 passano dal verbo vero (archivio §5.15.4).
- La scadenza della domanda in attesa è quella del suo token, e la scrive il verbo; confermata o rifiutata, `esito_at` + 30 giorni (archivio §5.15.10).
- Il token si consuma con `config.fn_consuma_token(hash, tipi, ip)`, interna, che risponde zero righe quando il token non vale: il verbo risponde `E_TOKEN`. Il token di una domanda lo scrive solo il DB, con un tipo suo (archivio §5.15.11).

**I debiti aperti del lotto L6**

**Debito dichiarato: il ponte del JSON** (Q-TK-2). Il trigger `a01`, la funzione e
`chk_token_monouso_veste_come_meta` si ritirano in un changeSet quando il backend scrive `identita_id` e smette di
scrivere la chiave nel JSON; nello stesso changeSet la chiave esce dalle righe.
**Debito residuo: chi consuma ancora da sé.** Il reset della password consuma il token con l'`UPDATE` del
backend, e l'app ha ancora tutto il DML della tabella. Il consumo in un punto solo vale per l'invito (con la
richiesta qui sotto) e per la conferma della domanda (L8); il reset ha bisogno di un suo verbo, che decide Tid
quando chiudere il DML dell'app.
**Il limite dichiarato del lotto L4**: V-L4-3, il «secondo padre» (archivio §5.15.8), è scritto in `soggetti-e-ruoli-anagrafici` e in `_identificativo-fiscale`; si apre quando un lavoro riprende la gerarchia dei billing account.

**Le richieste al team BE/FE dei lotti chiusi** (si consolidano con L9; ciascuna com'era nel suo lotto)

**Lotto L2**: il segno «aperta all'iscrizione» nella riga
dell'utility gestita dell'emittente (lettura e scrittura) e i due codici nuovi; il modulo d'iscrizione legge
`fn_utility_aperte_iscrizione` dopo `fn_porta_dell_indirizzo`.

**Lotto L3**: il segno «da verificare» dove il soggetto si mostra
(scheda, liste, la scelta del cliente); il gesto «Verifica» sulla scheda del soggetto, proposto da
`fn_check_verifica_soggetto` e nascosto senza il livello `TUTTO`, che chiama `fn_verifica_soggetto`; la proposta
della verifica quando l'operatore crea un cliente su un soggetto da verificare; i quattro codici nuovi; la pipeline
del lotto, che regge il rifiuto di una fattura (GR-I-3); chi scrive `shop.ricevute`, quando ci sarà, riceve
`E_RICEVUTA_SOGGETTO_DA_VERIFICARE`. ⚠️ (2026-12-06, dal pre-commit del lotto L1): la chiave
`anagrafiche.soggetti.verifica_reason.senza_conto_azienda`, che `fn_check_verifica_soggetto` emette, manca dai
locales `it.json`/`en.json`: `check-i18n-keys` è rosso finché il FE non la aggiunge.

**Lotto L1**:
- **si ritira la copia del BE** (D-IC-1): `SoggettiService._valida_cf_congruenza` (`soggetti_service.py`, la
  creazione) e il ramo `valida_cf_congruenza_it` della validazione dei campi nello stesso service; poi
  `cf_validator_it.valida_cf_congruenza_it`, se non ha altri chiamanti;
- i cinque codici nuovi, ciascuno col `campo` (`cognome`, `nome`, `data_nascita`, `sesso`, `comune_id`) da mettere
  sul campo del modulo; la classe è `DATO_ERRATO`;
- il censimento dei test e delle fixture Django che creano o modificano persone fisiche italiane con un codice
  fiscale scritto a mano (otto file in `tests/db/`, più i `services` e le `api` di anagrafiche, amm_software,
  portale, core): ciascuno prende un codice coerente;
- `cf_validator_it.genera_cf_it` (il calcolo proposto nel modulo) è una seconda copia della regola delle quattro
  parti: da decidere col BE se legge le funzioni del DB.

**Lotto L4**: il form spegne i tre campi per la stessa regola,
che ora dipende dal soggetto, e chiede la check per spiegare il motivo; il messaggio di
`E_SOGGETTO_ID_FISCALE_IMMUTABILE` cambia; i codici nuovi dei motivi; censire nel BE chi legge codice fiscale,
partita IVA o stato del soggetto contando sul fatto che **solo il SUPER_ADMIN li cambia** (GR-I-1).

**Lotto L4, la correzione della verifica**:

1. i tre codici nuovi (`E_SOGGETTO_ID_FISCALE_DOCUMENTO_FISCALE`, `_ALTRA_AZIENDA`, `_GERARCHIA_CONTI`), con il
   campo nel contesto, e le `reason_key`
   `anagrafiche.soggetti.correzione_id_fiscale_reason.{documento_fiscale, altra_azienda, gerarchia_conti}` nei
   locales (come per `verifica_reason.senza_conto_azienda` di L3, `check-i18n-keys` è rosso finché mancano: il
   cancello gira in `CI-Frontend` sul prossimo push FE, non al lotto L9);
2. il messaggio di `E_SOGGETTO_ID_FISCALE_IMMUTABILE` cambiato (1465);
3. il form: i tre campi si accendono per l'operatore col livello `TUTTO` dentro la finestra (la regola è la
   stessa di `dbops.fn_non_editable_fields`); per spiegare un campo spento si legge
   `anagrafiche.fn_check_correzione_id_fiscale(soggetto)`;
4. il censimento BE di chi conta su «solo il SUPER_ADMIN cambia codice fiscale, partita IVA o stato» (GR-I-1).

**Lotto L6**:
- `apps/core/services/invito_veste.py`, `attiva_veste`: al posto di `svc.consume` + `repo.attiva_identita`
  (`apps/core/db/auth_repository.py`), `SELECT * FROM anagrafiche.fn_accetta_invito_veste(<hash>, <porta.token_tipi>,
  <porta.ruoli>, <ip>)`, nella stessa `transaction.atomic()` della password. La validazione prima del consumo resta
  (una password rifiutata non brucia il link). Il verbo risponde `E_TOKEN` per ogni rifiuto: il BE sceglie se
  rimapparlo sul codice della porta.
- `apps/core/db/token_repository.py`: `create` scrive `identita_id` in colonna e non più in `meta`;
  `invalidate_for_identita` filtra su `identita_id`; `extract_identita_id_from_token_meta`
  (`apps/core/services/auth_helpers.py`) si ritira. Dopo, il DB ritira il ponte.
- GR-I-2: censire chi conta su «ogni token ha una credenziale» (`TokenService.validate`, `consume`, i lettori di
  `auth_user_id`). Il token di una domanda lo scrive solo il DB (L8), con un tipo suo.
- Quando `attiva_veste` passa dal verbo, il DB toglie all'app l'`EXECUTE` di `anagrafiche.fn_accendi_veste`.
- La nota di `E_TOKEN` in `config/codici_errore.csv` è quella di un codice AI ritirato, e la copia
  `error_policies_generated.py`: va riscritta («il token monouso non vale: scaduto, usato, inesistente o di un altro
  tipo; la risposta non dice quale») e il file rigenerato, nello stesso giro.

### Giri successivi — l'ordine (riscritto il 2026-12-03, dopo D-P3)

⚠️ Prende il posto della lista «Giri 3-6» del 2026-11-25: S64 (giro 3) e l'indice per credenziale e soggetto (giro 4)
sono chiusi e nell'archivio; l'iscrizione aspettava l'emittente, deciso il 2026-11-28 (§5.6.4).

1. **La veste cliente per azienda** (D-VA-1 a, D-P3; analizzato e deciso, §5.10, corretto dai §5.11.1 e §5.12): l'azienda sulla veste, le vesti sotto la RLS dello scope emittente, con indici e segno della revoca per
   credenziale, soggetto e azienda; la fusione in `CLIENTE` (D-M4); il ritiro dei rami shop delle policy, con la
   sezione «Garanzie ritirate»; le policy della controparte riscritte una volta. La ricevuta aspetta D-M6. Prima di
   aprire l'iscrizione.
1-bis. **Le porte** (§5.14, 2026-12-04): l'indirizzo pubblico, la principale, la porta di un indirizzo, la lista.
   Prima dell'iscrizione, che salva la porta sulla domanda e ne manda il link.
2. **L'iscrizione da sé**, come la dice «Che cosa si costruisce» del §5.6.5 (riscritta il 2026-12-03, con D-P1 … D-P12,
   D-QBE3 (b) e la finestra di correzione dell'identificativo, D-P8).
3. **Il ritiro di `activate-shop`** e la chiusura dell'`INSERT` dell'app.
4. **S-T5-a**: in L7 (Tid, 2026-12-06, Q-CR-2; §5.7).

---
{% include-markdown "signature-core.md" %}
