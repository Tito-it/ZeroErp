# Brief DB — Gli accessi e l'area clienti: la porta dell'azienda, l'iscrizione da sé, la veste cliente unica

## ⏭️ Chi riparte — aggiornato al 2026-12-03

**Riparte: Tid, col via alla costruzione del giro** (D-VC-7 b e D-VC-8 sì, 2026-12-03: il §5.10.2 è completo); poi
la sessione DB con la costruzione del giro «la veste cliente per azienda» (§5.10.2, corretto dai §5.11.1 e §5.12). D-VC-1 … D-VC-6 decise come
proposto (Tid, 2026-12-03); A1, A3, A4 accettati (§5.11.1); D-VC-9 (a) ed E-2 … E-7 come proposto (§5.12). Prima della costruzione: le sezioni di linee-guida-sql e
linee-guida-trigger che il giro tocca, i numeri da `scripts/prossimo_changeset.py`. Poi l'iscrizione: D-P1 … D-P12 tutte decise, prima del suo via la riscrittura di «Che cosa si costruisce» (C1) e il via di Tid.

I giri chiusi (1, 2, 3b, 3c, 3, 4 e i passaggi BE/FE fino a B5, 2026-11-25 … 2026-11-28) sono nell'archivio
[brief-db-accessi-area-clienti-storia](../work-done/2026/brief-db-accessi-area-clienti-storia.md), con la
numerazione originale (§1-§5.5), insieme alla tabella di questa testata e al piano a spunta com'erano il 2026-12-03.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ~~Tid~~ | ~~D-VA-1: la veste per soggetto o per azienda~~: (a), l'azienda sulla veste, 2026-12-03 | §5.9 | — |
| 2 | ~~sessione DB~~ | ~~L'analisi concreta di P-1 … P-7 sul catalogo, alla luce di D-VA-1~~: 2026-12-03 | §5.8.1 | — |
| 3 | ~~Tid~~ | ~~D-P1 … D-P8~~: come proposto, 2026-12-03 (con R-3-bis e D-P9) | §5.8.3, §5.8.4 | — |
| 4 | ~~Tid~~ | ~~Il via all'analisi del giro «la veste cliente per azienda»~~: 2026-12-03 | — | — |
| 5 | ~~sessione DB~~ | ~~L'analisi del giro, con le garanzie ritirate e la richiesta al BE/FE~~: 2026-12-03 | §5.10 | — |
| 6 | Tid | ~~D-VC-1 … D-VC-6~~ (come proposto, 2026-12-03); il via alla costruzione | §5.10.6 | — |
| 6-bis | Tid | ~~D-VC-7, D-VC-8 (il giro)~~: (b) e sì, 2026-12-03; ~~D-P10, D-P11 (l'iscrizione)~~: come proposto, 2026-12-03 | §5.11.5 | — |
| 6-ter | ~~Tid~~ | ~~D-VC-9 e le proposte E-2 … E-7~~: (a) e come proposto, 2026-12-03 | §5.12 | — |
| 7 | sessione DB | La costruzione del giro (§5.10.2 corretto da §5.11.1 e §5.12), poi quella dell'iscrizione (§5.6.5 corretto da §5.8, §5.11.2 ed E-7, riscritto prima: C1) | §5.10, §5.11, §5.12, §5.6.5, §5.8 | 6, 6-bis |
| 8 | sessione DB | Il ritiro di `activate-shop` (BE) e la chiusura dell'`INSERT` dell'app | storia §5.3.6 | 7 |
| 9 | Tid | S-T5-a: in quale giro (proposta: con quello della veste cliente per azienda, che rilegge la strada della credenziale) | §5.7 | — |

**Decisioni aperte di Tid:** il via alla costruzione del giro «la veste
cliente per azienda»; il giro di S-T5-a (§5.7); D-M6, che aspetta il cantiere del negozio
([analisi-modello-area-clienti](analisi-modello-area-clienti.md) §7).
**Da committare:** la separazione dell'archivio, questo documento riorganizzato con §5.8 e §5.9, D-VA-1, l'analisi
di P-1 … P-7 e le decisioni D-P1 … D-P9 (§5.8.1-§5.8.4), l'analisi del giro «la veste cliente per azienda» e le decisioni D-VC-1 … D-VC-6 (§5.10), il rimando
nell'analisi del modello (§3.2), l'analisi critica prima del via con D-P12 (§5.11), la seconda analisi critica con D-VC-9 ed E-2 … E-7 (§5.12), D-VC-7, D-VC-8, D-P10, D-P11 (§5.11.5) e la riga di `PROJECT_CONTEXT`
(2026-12-03, solo doc); con loro le decisioni
D-IS-3 … D-IS-6 del 2026-12-03, già scritte nel brief prima dello spostamento.

## 0. Il piano da percorrere

Il piano dei giri chiusi, tutto spuntato, è nell'archivio.

- **Giro dell'iscrizione da sé** (§5.6)
  - [x] La proposta sull'azienda e sull'utility del cliente iscritto da sé; D-IS-1-bis, D-IS-2-bis (Tid) — 2026-11-28
  - [x] L'analisi del giro (§5.6.5) — 2026-11-28
  - [x] D-IS-3 … D-IS-6 (Tid) — 2026-12-03
  - [x] L'analisi critica, la separazione dell'archivio, la riorganizzazione del brief (§5.8, §5.9) — 2026-12-03
  - [x] D-VA-1, la veste per soggetto o per azienda: (a), l'azienda sulla veste (Tid, §5.9) — 2026-12-03
  - [x] L'analisi concreta di P-1 … P-7 sul catalogo (§5.8.1) — 2026-12-03
  - [x] R-3-bis (l'ordine prima della verifica) e D-P9 (l'estero) (Tid, §5.8.4) — 2026-12-03
  - [x] D-P1 … D-P8, come proposto (Tid, §5.8.3) — 2026-12-03
  - [x] D-QBE3 (b) e il token unico, con D-P4 (§5.6.6) — 2026-12-03
- **Giro «la veste cliente per azienda»** (D-VA-1 a, D-P3: la porta e la veste cliente unica in un giro)
  - [x] Il censimento dei perimetri della controparte e la risposta sulla GUC (§5.8.1, P-3) — 2026-12-03
  - [x] Il via all'analisi (Tid) — 2026-12-03
  - [x] L'analisi del giro, le garanzie ritirate, le guide, la richiesta al BE/FE (§5.10) — 2026-12-03
  - [x] D-VC-1 … D-VC-6, come proposto (Tid, §5.10.6) — 2026-12-03
  - [x] L'analisi critica prima del via (§5.11.1): A1, A3, A4 accettati (Tid) — 2026-12-03
  - [x] D-VC-7 (b), D-VC-8 sì (Tid, §5.11.5) — 2026-12-03
  - [x] La seconda analisi critica, sul catalogo (§5.12) — 2026-12-03
  - [x] D-VC-9 (a), E-2 … E-7 come proposto (Tid, §5.12) — 2026-12-03
  - [ ] Il via alla costruzione (Tid)
  - [ ] Costruzione, prova sullo scratch, apply (Tid), pgTAP col runner, doc auto-generata, guide del §5.10.4
  - [ ] La richiesta al team BE/FE (§5.10.5)
- **Costruzione dell'iscrizione** (§5.6.5, «Che cosa si costruisce», corretto da §5.8 e §5.11.2)
  - [x] L'analisi critica (§5.11.2): B1 ristretto al furto d'identità, B4 accettato, D-P12 (c), il nome
    `anagrafiche.iscrizioni` (Tid) — 2026-12-03
  - [x] D-P10, D-P11 come proposto (Tid, §5.11.5) — 2026-12-03
  - [ ] «Che cosa si costruisce» riscritta per intero, i paragrafi superati del §5.6 nell'archivio (C1)
  - [ ] Il via di Tid
  - [ ] Costruzione, prova sullo scratch, apply (Tid), pgTAP col runner, doc auto-generata
  - [ ] La richiesta al team BE/FE
- **Dopo l'iscrizione**: il ritiro di `activate-shop` (BE) e la chiusura dell'`INSERT` dell'app (storia §5.3.6; la
  fusione è passata nel giro «la veste cliente per azienda», D-P3)
  - [ ] Il via di Tid
- **S-T5-a**, il confronto di `E_CREDENZIALE_ALTRA_PERSONA` (§5.7)
  - [x] Arrivata dalla revisione di `anagrafiche` §32 (Tid) — 2026-12-01
  - [ ] In quale giro (Tid)

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-11-25; riorganizzato il 2026-12-03. **A chi:** Tid; il team BE/FE
> per le richieste dei giri.
> **Origine:** T9 di [brief-db-revisione-anagrafiche](../work-done/2026/brief-db-revisione-anagrafiche.md) §17.1 e R-4 di
> [brief-be-accessi-credenziale-e-vesti](../work-done/2026/brief-be-accessi-credenziale-e-vesti.md); il modello dei
> giri sta in [analisi-modello-area-clienti](analisi-modello-area-clienti.md). Un brief solo per decisione di Tid
> (2026-11-25).
> **Brief vicini verificati:** i tre dell'origine, che rimandano qui per il lavoro DB;
> [sviluppo-multi-face-da-completare](sviluppo-multi-face-da-completare.md) §3.6 (la registrazione da sé: il giro
> dell'iscrizione la costruisce qui); [sviluppo-portale-shop](sviluppo-portale-shop.md) §1.4 e §3.2 (superati
> dall'analisi, si marcano al giro dell'iscrizione);
> [brief-db-be-fe-permessi-sotto-oggetti](brief-db-be-fe-permessi-sotto-oggetti.md) (verificato il 2026-12-03: il
> permesso dell'operatore sul sotto-oggetto; le vesti dei portali le dichiara «altro tema»; si rilegge se D-VA-1
> tocca il guard di gestione della veste).
> **Guide verificate:** gli esiti dei giri chiusi sono nell'archivio (§3.3); quelli dell'iscrizione al §5.6.5;
> quelli di D-VA-1 al §5.9.

---

## 5. I giri aperti

§1-§5.5, i giri chiusi, sono nell'[archivio](../work-done/2026/brief-db-accessi-area-clienti-storia.md) con la
stessa numerazione.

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

#### 5.6.2 La proposta

⚠️ **Superata dal §5.6.4** (Tid, 2026-11-28): la premessa «l'area clienti non è di un'azienda» è sbagliata. Chi si
iscrive lo fa dalla porta di un'azienda, e da lì viene l'azienda; l'utility la sceglie il cliente fra quelle
dell'azienda, o è l'unica.

| # | Domanda | Proposta | Perché, sul modello |
| --- | --- | --- | --- |
| D-IS-1 | Sotto **quale azienda** nasce il cliente che si iscrive da sé? | **Il gestore globale.** Nessun meccanismo nuovo: è già l'azienda di un billing account che nasce «quando non c'è un operatore che lavora», e l'iscrizione è esattamente quel caso. Se l'azienda è sbagliata, l'operatore la corregge finché il cliente non ha documenti; per la partita IVA, che resta «da completare» (R-3), il momento naturale è la verifica | La persona non conosce le aziende del gruppo e non deve sceglierle: con «una porta sola» (M-3) l'area clienti non è di un'azienda. Scartate: far scegliere l'azienda a chi si iscrive (espone la struttura del gruppo, e la scelta non è sua); un'«azienda dell'area clienti» configurata a parte (un secondo «predefinito» accanto al gestore globale, che dice la stessa cosa) |
| D-IS-2 | Con **quale utility** nasce il suo billing account? | **Un'utility dichiarata per l'iscrizione da sé**, una per installazione, che il gestore globale deve gestire. Se non è dichiarata, o il gestore globale non la gestisce, l'iscrizione **si ferma con un codice chiaro** e non nasce niente (nessun cliente a metà) | Il billing account non esiste senza utility, e scegliere «la prima utility» sarebbe un comportamento che dipende da un id. Dove si dichiara (un parametro di installazione o un segno sulla riga di `emittenti_fiscali_utilities` del gestore globale) si decide nel giro, non cambia la regola |

**Il cliente già in anagrafica (R-2)** non pone la domanda: si aggancia al soggetto che esiste, e i suoi billing
account hanno già la loro azienda. Nessun billing account nuovo.

⚠️ **Che cosa cambia nel significato del gestore globale**: oggi la guida lo descrive come l'azienda «di un
processo notturno, una migrazione». Con D-IS-1 diventa anche l'azienda di chi arriva da fuori. Spostarlo continua
a decidere solo i clienti che **nasceranno**: è la regola già scritta, non una nuova.

#### 5.6.3 Le guide (`scripts/guide_coinvolte.py`, 2026-11-28)

⚠️ Gli esiti qui sotto sono quelli della proposta del §5.6.2, superata dal §5.6.4 (l'azienda viene dalla porta, non dal gestore globale): quelli che valgono sono nel §5.6.5.

Sugli oggetti `fn_crea_cliente`, `billing_account`, `emittenti_fiscali`, `emittenti_fiscali_billing_account`,
`trgfn_emittenti_fiscali_default_guard`: 11 guide e 2 note.

| Guida o nota | Esito |
| --- | --- |
| `_emittente-del-billing-account` | **coerente**: senza operatore il billing account nasce sul gestore globale, e la finestra di correzione resta |
| [emittenti-fiscali](../../guide/emittenti-fiscali.md) §«Il gestore globale» | **indietro, al giro che costruisce**: va aggiunta l'iscrizione da sé fra i casi in cui nasce un cliente sul gestore globale |
| `generazione-cliente`, `gestione-delle-istanze-utility` | coerenti: l'iscrizione passa da `fn_crea_cliente`, con l'istanza fittizia generata in trasparenza |
| `architettura-multi-face-auth` §8.2 | **indietro, già dichiarata** (§3.6 di sviluppo-multi-face): si riscrive col giro dell'iscrizione |
| `soggetti-e-ruoli-anagrafici`, `automazione-db`, `configurazione-e-gestione-parametri`, `contratto-guc-app`, `gestione-commesse`, `iva-risolutore-di-riga`, `pgtap-come-si-scrive-un-test`, `_chiave-unica-cliente` | coerenti: nominano gli stessi oggetti con regole che la proposta non tocca |

Nessun cambio di modello: D-IS-1 usa una regola esistente, D-IS-2 aggiunge un dato che oggi manca.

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

⚠️ **Riaperta in parte dall'analisi critica del 2026-12-03** (§5.8, §5.9): D-IS-3 regge per l'errore di battitura e per il robot, non per il codice fiscale occupato (P-1); D-IS-4 prende la forma che esce da D-VA-1 (§5.9); «Che cosa si costruisce» ha i buchi di P-4 … P-7. Non si costruisce prima che Tid li abbia decisi.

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

**Analisi critica**

1. **R-1 alla lettera non si può pulire.** R-1 fa nascere soggetto, cliente, billing account e veste spenta
   **prima** della conferma. Il billing account non si cancella, quindi le iscrizioni mai confermate (un errore di
   battitura, un robot) restano in anagrafica per sempre, e la «pulizia» del §3.5 dell'analisi non ha niente che possa
   togliere. Peggio: il codice fiscale scritto da un estraneo **occupa** l'indice unico, e il vero titolare che si
   iscrive dopo finisce in «esiste già», cioè in una richiesta all'operatore. → **D-IS-3**.
2. **Il token dell'iscrizione non ha una credenziale.** `token_monouso` vuole una credenziale; per un'email nuova
   non ce n'è ancora. Crearla al primo passo vuol dire avere credenziali per email mai provate. Con D-IS-3 il token
   vive sulla riga dell'iscrizione, e la credenziale nasce alla conferma (era già la direzione di D-3c-1: «la
   credenziale che nasce alla conferma»).
3. **«Esiste già» si giudica alla conferma, non alla domanda.** Fra la domanda e il clic l'anagrafica può cambiare
   (l'operatore crea il cliente, un'altra iscrizione si conferma). E la risposta alla domanda è sempre la stessa
   («ti abbiamo scritto», §3.3), quindi non c'è niente da dire prima.
4. **La richiesta all'operatore di R-2 non è un oggetto nuovo**: è la stessa iscrizione, ferma in uno stato
   «richiesta». L'operatore la approva con l'invito di oggi, o la rifiuta.
5. **⚠️ D-IS-1-bis tocca la visibilità.** Con una porta per azienda, il perimetro del cliente oggi è il soggetto:
   sul portale di X un cliente che compra anche da Y vede i documenti di Y, e al login gli si offrono anche le vesti
   di clienti che di X non sono clienti. → **D-IS-4**. È la domanda più grande del giro: se la risposta è «la porta
   filtra», le policy della controparte prendono l'azienda della porta, e quello è un giro a sé, prima dell'apertura
   dell'iscrizione.
6. **Il tipo di veste, prima della fusione.** L'iscrizione viene prima della veste cliente unica (D-3c-6), quindi
   nasce coi tipi di oggi. → **D-IS-5**.
7. **Il provider (D-M9)**: con Google o Apple l'email è già provata e la conferma non c'è. Il verbo tiene separati
   «registra la domanda» e «conferma», così il provider chiama direttamente la conferma. Il provider in sé (la
   dipendenza `django-allauth`) non è di questo giro.
8. **L'indirizzo è una dichiarazione del BE.** Il DB riceve l'indirizzo e risolve l'azienda; che l'indirizzo sia
   davvero quello da cui arriva la richiesta lo garantisce il BE (gli host ammessi). È il limite già scritto del
   modello dei permessi: il DB protegge da un backend che sbaglia, non da uno manomesso.

**Decisioni per Tid**

| # | Domanda | Proposta |
| --- | --- | --- |
| D-IS-3 | Che cosa nasce **prima** della conferma? (a) tutto, come dice R-1; (b) niente: la domanda si parcheggia | **(b)**. Una tabella nuova, `anagrafiche.iscrizioni`: i dati dichiarati, l'email, l'azienda della porta, l'utility, il token (solo l'hash) con la scadenza, lo stato (`IN_ATTESA`, `CONFERMATA`, `RICHIESTA`, `RIFIUTATA`). Soggetto, cliente, credenziale e veste nascono **alla conferma**, in una transazione. Le domande scadute e mai confermate le cancella un job: non sono anagrafica. **Revoca in parte R-1** (2026-11-25): cambia il momento in cui nascono le cose, non che cosa nasce ✅ **Tid, 2026-12-03: sì.** Con gli esempi che l'hanno decisa: l'email scritta male lascia un doppione, un robot lascia clienti finti, e un estraneo che iscrive il codice fiscale di un altro lo occupa; con la domanda in attesa scadono tutti e tre senza lasciare niente |
| D-IS-4 | Sulla porta dell'azienda X il cliente vede **solo** i dati di X? | **Sì**: al login gli si offrono solo le vesti dei clienti che hanno un conto con X, e il perimetro mostra solo i conti di X. Da costruire in un giro a sé, **prima** di aprire l'iscrizione. ✅ **Tid, 2026-12-03: sì** |
| D-IS-5 | Con quale veste nasce chi si iscrive, finché la fusione non c'è? | Il privato `SHOP_CUSTOMER`, la partita IVA `CLIENTE_PORTALE`. La scelta sta in un punto solo del verbo; la fusione cambia quel punto. ✅ **Tid, 2026-12-03: sì** |
| D-IS-6 | ⚠️ *Revocata da D-P6 (Tid, 2026-12-03): il fatto su cui poggiava è falso (§5.8.1, P-6).* Lo stato del cliente con partita IVA, finché l'operatore non lo verifica (R-3) | `PR`, «Pre-contrattuale»; la verifica lo porta ad `AT`. Il privato nasce `AT`. Nel giro si verifica sul catalogo che `PR` non vada in fatturazione. ✅ **Tid, 2026-12-03: sì** |

**Che cosa si costruisce** (a decisioni prese, numeri da `scripts/prossimo_changeset.py`)

- `anagrafiche.emittenti_fiscali_porte`: l'indirizzo della porta di un'azienda (una o più righe per azienda, un
  indirizzo una sola azienda, unico senza distinzione di maiuscole), acceso o spento; la funzione che risolve
  l'azienda da un indirizzo. Nel pannello di configurazione, se Tid vuole.
- `emittenti_fiscali_utilities.aperta_iscrizione boolean NOT NULL DEFAULT false`: solo su una riga accesa (`CHECK`),
  mai su un'utility che chiede il PDP (guard); la funzione «le utility aperte di un'azienda».
- `anagrafiche.iscrizioni` (D-IS-3), con un'email in attesa al massimo per porta, e il job di pulizia (registro
  del job, dei processi e dello storico: le tabelle nuove hanno due registri).
- I verbi, `SECURITY DEFINER`: `fn_registra_iscrizione` (la domanda anonima: risolve l'azienda, controlla l'utility,
  scrive la riga e rende il token in chiaro una volta sola) e `fn_conferma_iscrizione(token)` (consuma il token;
  R-1 crea soggetto, cliente con `fn_crea_cliente` sotto l'azienda della porta, credenziale e veste; R-2 aggancia;
  senza contatto diventa `RICHIESTA`; una veste revocata ferma tutto). Poi `fn_approva_iscrizione`,
  `fn_rifiuta_iscrizione` per l'operatore, col guard di gestione del cliente.
- I codici nuovi a catalogo; pgTAP che costruiscono ogni caso (porta spenta, utility chiusa o col PDP, token
  scaduto o già usato, R-1 privato e partita IVA, R-2 con e senza contatto, veste revocata, due conferme insieme).
- Le guide: `architettura-multi-face-auth` §8.2 e §12 (indietro, si riscrivono), `emittenti-fiscali` (la porta e le
  utility aperte), `risorse-umane-e-accessi` (il token dell'iscrizione non sta in `token_monouso`).

**Le guide** (`scripts/guide_coinvolte.py` sugli oggetti del giro, 2026-11-28: 14 guide, 4 note)

| Guida o nota | Esito |
| --- | --- |
| `architettura-multi-face-auth` | **indietro, già dichiarata** (§8.2: la registrazione come stub e solo shop). E con D-IS-4 a sì, il §5.2 (il perimetro della controparte è il solo soggetto) **è contraddetto**: è il cambio di modello di D-IS-4 |
| `risorse-umane-e-accessi` | **indietro, al giro**: i token stanno tutti in `token_monouso`, e `fn_accendi_veste` è «il gesto dell'attivazione dell'invito»; l'iscrizione ha il suo token e il suo verbo |
| `emittenti-fiscali` | **indietro, al giro**: la porta dell'azienda e le utility aperte all'iscrizione |
| `generazione-cliente` | **indietro, al giro**: un cliente può nascere dalla conferma di un'iscrizione, in `PR` se ha la partita IVA |
| `contratto-guc-app` | **indietro se D-IS-4 a sì**: la sessione del cliente porterebbe l'azienda della porta |
| `soggetti-e-ruoli-anagrafici`, `gestione-dei-contatti`, `_contatto-predefinito`, `_sincronizzazione-accesso`, `_ultimo-super-admin`, `_emittente-del-billing-account` | coerenti: il soggetto, i contatti, la sync della credenziale e l'azienda del conto restano come scritti |
| `pgtap-come-si-scrive-un-test`, `architettura-permessi-e-autorizzazioni`, `gestione-delle-istanze-utility`, `gestione-pratiche`, `messaggi-audit`, `gestione-dei-pagamenti`, `processi-pgagent-funzionali` | coerenti: nominano gli stessi oggetti con regole che il giro non cambia (il job di pulizia seguirà i processi pgAgent come sono scritti) |

**La richiesta al team BE/FE (dopo le decisioni, si dettaglia col giro):** riconoscere la porta dall'indirizzo
della richiesta (host ammessi) e passarlo ai verbi; le pagine di iscrizione e di conferma, anonime, col freno
(throttle per IP ed email) e con la risposta sempre uguale; la scelta dell'utility se ce n'è più d'una; il ritiro di
`activate-shop` e dello stub `shop/register/check-email/`; la lista delle richieste per l'operatore.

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

### 5.8 L'analisi critica del 2026-12-03 — i problemi da analizzare prima di costruire

Rilettura critica del §5.6 dopo le decisioni del 2026-12-03, sulla doc auto-generata (tabelle di `anagrafiche`,
`fn_crea_veste_portale`, `script.fn_scope_ba_ownership`) e sulle guide. Ogni punto è un **problema da analizzare
sul catalogo**, non ancora una proposta: l'analisi concreta è il passo 2 della testata, e chiude ciascuno con una
domanda per Tid o con «non serve, perché…». Il punto sulla veste, il più grande, ha una sezione sua (§5.9).

| # | Problema | Dove nasce | Stato |
| --- | --- | --- | --- |
| P-1 | Il codice fiscale occupato da chi conferma la propria email | D-IS-3, D-IS-6 | analizzato: D-P1 |
| P-2 | R-2 sulla porta di un'azienda di cui il soggetto non è cliente | D-IS-4, §5.6.2 | analizzato: D-P2 |
| P-3 | Il giro della porta non ha un'analisi | D-IS-4 | analizzato: D-P3 |
| P-4 | Due meccanismi di token, e la promessa di D-3c-1 | D-IS-3, D-3c-1 | analizzato: D-P4, con D-QBE3 |
| P-5 | La domanda d'iscrizione «non lascia niente», ma lo storico la copia | D-IS-3 | ⚠️ premessa sbagliata (§5.8.1); resta la conservazione: D-P5 |
| P-6 | Lo stato `PR`: un fatto non verificato sotto una decisione presa | D-IS-6 | analizzato, il fatto è falso: D-P6 |
| P-7 | Tre buchi nella lista «Che cosa si costruisce» | §5.6.5 | analizzato: D-P7 |

**P-1 — Il codice fiscale occupato.** D-IS-3 è stata decisa anche con l'esempio «un estraneo che iscrive il codice
fiscale di un altro lo occupa; con la domanda in attesa scade senza lasciare niente». La conferma, però, prova che
l'email è di chi la scrive, non che il codice fiscale sia suo. Il controesempio: un estraneo scrive il codice fiscale
di Mario con la **propria** email e conferma; nasce il soggetto con quel codice, che occupa
`uq_soggetto_idstato_id_fiscale_univoco`. Quando Mario si iscrive finisce in «esiste già», e la sua email non è fra i
contatti (se c'è un contatto, è quello dell'estraneo): diventa una `RICHIESTA`. Il privato nasce `AT` (D-IS-6), quindi
nessuno lo verifica. D-IS-3 resta giusta per l'errore di battitura e per il robot; il motivo del codice fiscale
occupato non è chiuso. Da analizzare: che cosa può fare il vero titolare, e che cosa vede l'operatore (per esempio un
segno «nato da un'iscrizione, non verificato» sul soggetto, che l'operatore toglie o contesta), oppure il limite
dichiarato.

**P-2 — R-2 sulla porta di un'altra azienda.** Il §5.6.2 dice che R-2 «si aggancia al soggetto, nessun billing
account nuovo». Con la porta che filtra (D-IS-4), un cliente di Y che si iscrive dalla porta di X riceve una veste
che il login di X non gli offre, perché non ha un conto con X: un vicolo cieco. La domanda: R-2 sulla porta di X apre
un conto sotto X, con un'utility aperta all'iscrizione (D-IS-2-bis)? Oppure diventa una richiesta all'operatore di
X? La risposta cambia con D-VA-1.

**P-3 — Il giro della porta non ha un'analisi.** D-IS-4 è decisa, ma il giro esiste solo come riga di decisione. Mancano:

- il censimento dei rami del perimetro della controparte che devono prendere l'azienda:
  `script.fn_get_identita_sr_perimetro`, `script.fn_resolve_controparte_sr_id` con tutti i suoi modi,
  `script.fn_scope_note_cliente_perimetro`, `script.fn_scope_note_shop_perimetro`, `script.fn_scope_ba_ownership`,
  le policy che li compongono, il login «per chi»;
- la forma del contratto GUC. La sessione del cliente oggi non porta un'azienda (`app.current_emittente_id` è
  dell'operatore, [contratto-guc-app](../../guide/contratto-guc-app.md)). Riusare la stessa GUC per il cliente va
  verificato contro le policy dello scope emittente, che la leggono pensando a un operatore. Con D-VA-1 (a) la GUC
  nuova non serve: l'azienda arriva dalla veste (§5.9);
- il segno sul modello scritto: l'[analisi del modello](analisi-modello-area-clienti.md) §3.2 dice ancora «la
  visibilità la decide il soggetto: tutto ciò che è suo, da qualunque parte sia nato». D-IS-4 la corregge, e dal
  2026-12-03 c'è il ⚠️ che rimanda qui.

**P-4 — Due meccanismi di token.** D-3c-1 (a), 2026-11-27, ha accettato `fn_accendi_veste` senza il controllo del
token come limite dichiarato, perché «il verbo del token si progetta una volta sola, con la conferma
dell'iscrizione». Il §5.6.5 invece mette il token dell'iscrizione in `anagrafiche.iscrizioni`, lascia quello
dell'invito in `config.token_monouso`, scritto e consumato dal BE, e non chiude il limite di `fn_accendi_veste`.
Restano due sedi che decidono come nasce un token, come si conserva (l'hash), quanto vale e chi lo consuma, contro
«l'iscrizione e l'invito sono la stessa cosa vista da due lati» (analisi §3.3) e contro la regola del 2. Da
analizzare con D-QBE3 (§5.6.6), che pone la stessa domanda per la credenziale: un verbo del token unico per invito e
conferma, oppure due sedi con il motivo scritto.

**P-5 — Lo storico e la conservazione.** ⚠️ *Premessa sbagliata, corretta al §5.8.1: lo storico è un registro
dichiarato, non automatico.* `ci_apply` monta lo storico su ogni tabella nuova (e la tabella entra nel
registro `dbops.storico_scope_policy`). Così `anagrafiche.iscrizioni`, con codice fiscale, email e dati dichiarati,
lascerebbe una copia anche dopo il job di pulizia, contro «scade senza lasciare niente». E il job, come è scritto,
cancella solo le domande scadute: le righe `RIFIUTATA` e `RICHIESTA` restano senza un termine, e sono dati personali
di chi non è cliente. Da analizzare: l'esenzione dallo storico (o una pulizia che tocca anche lo storico) e un termine
per ogni stato.

**P-6 — `PR` sotto una decisione presa.** D-IS-6 si regge su «nel giro si verifica che `PR` non vada in
fatturazione»: la verifica va fatta prima, perché se è falsa la decisione cambia. Mancano anche il verbo che porta
`PR → AT` (la verifica dell'operatore) e che cosa può fare un cliente in `PR`: se non può ordinare, l'iscrizione della
partita IVA non serve fino alla verifica; se può, R-3 va scritto sull'ordine e non solo sulla fattura. E `PR` oggi vuol
dire «pre-contrattuale» (anche per le istanze, `test-istanze-dati-precontrattuali`), non «partita IVA da verificare»:
due significati sullo stesso stato.

**P-7 — Tre buchi nella lista «Che cosa si costruisce».**

- **L'email della conferma diventa un contatto del soggetto?** R-2 si regge sui contatti, e la lista non lo dice. Se
  sì, è anche il contatto che P-1 dà all'estraneo.
- **«Un'email in attesa al massimo per porta».** Mario che si iscrive da privato e subito dopo per Rossi Srl urta il
  limite, e con la risposta sempre uguale non lo sa. Da decidere: la domanda nuova sostituisce la vecchia (il token
  vecchio muore), oppure il limite è per email e soggetto.
- **`fn_registra_iscrizione` è un verbo anonimo**, senza un guard in prima riga: è un'eccezione al modello «una
  scrittura = un verbo col guard» (guida dei permessi §7.4), e va dichiarata come tale. Da decidere anche se il DB ha un
  freno suo (domande per porta in un intervallo) o si affida solo al throttle del BE.

#### 5.8.1 L'analisi sul catalogo (2026-12-03, dopo D-VA-1 a)

Letta su dbdev (`zeroerp`, catalogo: `pg_proc`, `pg_policies`, `pg_index`, il seed di `config`) e sulle guide
restituite da `scripts/guide_coinvolte.py` sugli oggetti nuovi del punto (`stati_cliente`, `token_monouso`,
`contatti`, `soggetti`, `storico_set_storicizza`, `credenziali_provenienze`, `fn_resolve_emittente_fiscale_id`). Sono
fatti di **struttura**: i conteggi di policy e funzioni dicono il perimetro del lavoro, non decidono niente.

**P-1 — Il codice fiscale occupato.**
- Il privato nasce **col codice fiscale obbligatorio** (`config.tipi_soggetto_dettaglio`, natura `PR`:
  `cf_obbligatorio = true`), e l'identificativo è unico per stato (`uq_soggetto_idstato_id_fiscale_univoco`).
- Codice fiscale, partita IVA e stato **li corregge solo il super admin**
  (`trgfn_soggetti_guard_id_fiscale_immutabile` → `fn_id_fiscale_bloccato`, `E_SOGGETTO_ID_FISCALE_IMMUTABILE`).
- Il soggetto **nasce con almeno un contatto** (`trgfn_soggetti_guard_soggetto_contatti`, differito): alla conferma
  l'email dell'iscrizione diventa per forza un contatto del soggetto (risponde anche al primo punto di P-7).
- Il controllo del codice fiscale è di forma (`fn_valida_codice_fiscale`); la coerenza con nome, data e sesso ha una
  sede sola e parziale (residuo aperto in `PROJECT_CONTEXT`). Un codice vero di un altro passa.

Il danno non si ferma all'indice occupato, ed è qui il punto: l'estraneo **non vede** i dati di un soggetto che esiste
già (lì R-2 lo manda in `RICHIESTA`), ma **crea** il soggetto di un codice che non c'è ancora. Quando poi il vero
titolare diventa cliente (l'operatore di un'altra azienda lo crea, e trova il soggetto già lì), i suoi documenti
nascono sotto un soggetto il cui contatto è l'email dell'estraneo. Con R-2, l'estraneo si aggancia da sé dalla porta di
quell'azienda e li vede. P-1 da solo occupa un codice; **P-1 con R-2 espone dati**.

Proposta: un **segno «da verificare»** sul soggetto nato da un'iscrizione, privato o partita IVA; **R-2 si aggancia da
sé solo a un soggetto verificato**, e su uno da verificare diventa `RICHIESTA`; la verifica è un verbo dell'operatore
(guard di gestione del cliente), e il codice fiscale sbagliato resta del super admin. La creazione di un cliente su un
soggetto da verificare, da parte di un operatore, è il momento naturale della verifica (il BE lo dice). → **D-P1**.

**P-2 — R-2 sulla porta di un'altra azienda**, con D-VA-1 (a). Sulla porta di X, con l'email fra i contatti di un
soggetto verificato:

| Il soggetto | Che cosa nasce |
| --- | --- |
| è già cliente di X (la chiave «soggetto, servizio, azienda» è occupata) | solo la veste su X |
| è cliente solo di Y | un cliente e un conto sotto X, con l'utility aperta scelta, e la veste su X |
| non esiste | R-1 |
| l'email non è fra i contatti, o il soggetto è da verificare (D-P1) | `RICHIESTA` all'operatore di X |

Il verbo c'è già: `anagrafiche.fn_crea_cliente` accetta un soggetto esistente e l'azienda
(`p_emittente_soggetto_ruolo_id`), e la chiave del cliente manuale (`_chiave-unica-cliente`) rifiuta il doppione sullo
stesso servizio e azienda. Il secondo caso è R-1 per un soggetto già noto: nasce un rapporto nuovo con X, dimostrato
dalla casella che il soggetto ha dichiarato. Il contatto scritto dall'operatore di Y vale anche su X: i contatti sono
del soggetto, non dell'azienda. → **D-P2**.

**P-3 — Il giro della porta.**
- **Le policy della controparte sono 34, su 25 tabelle** (22 del cliente, 10 dello shop, 2 del fornitore) (`anagrafiche.billing_account`, `clienti`, `shop.ricevute`,
  `vendite.fatture*`, `ordini*`, `note*`, `acquisti.ddt`, `acquisti.ordini`; dbdev, 2026-12-03), e passano da sette
  funzioni (`fn_get_identita_sr_perimetro`, `fn_scope_sr_perimetro`, `fn_resolve_controparte_sr_id`,
  `fn_scope_ba_ownership`, `fn_scope_fornitore_ownership`, `fn_scope_note_cliente_perimetro`,
  `fn_scope_note_shop_perimetro`). Tutte confrontano solo il soggetto-ruolo della riga con quello della veste.
- **L'azienda della riga ha già il suo risolutore**: `script.fn_resolve_emittente_fiscale_id(p_modo, p_valore)`, con la
  stessa forma di `fn_resolve_controparte_sr_id`, è quello del perimetro dell'operatore. La policy della controparte
  aggiunge il confronto con l'azienda della veste usando quello: nessun risolutore nuovo (regola del 2).
- **Nessuna GUC nuova.** La sessione porta già la veste (`app.current_identita_id`), e con (a) la veste porta
  l'azienda. Il rischio scritto al punto P-3 non c'è comunque: le 177 policy dello scope emittente chiedono tutte la
  veste `OPERATORE`.
- **La veste**: una colonna con l'azienda (il soggetto-ruolo dell'emittente, come nel collegamento del conto e come
  `fn_crea_cliente`), obbligatoria per le vesti esterne e vuota per l'`OPERATORE` (`CHECK` sul tipo); gli indici
  delle vesti accese e il segno della revoca per credenziale, soggetto **e azienda**; `fn_guard_gestione_veste`
  chiede in più che l'operatore abbia quell'azienda nel suo perimetro; `vw_accessi_altri` la mostra; il login
  «per chi» offre le vesti dell'azienda della porta (BE). Le vesti di oggi prendono l'azienda dei conti del loro
  soggetto, una per azienda (dati di sviluppo).
- **Le 34 policy si riscrivono una volta sola, se il giro della porta e quello della veste cliente unica sono uno.**
  Dieci sono rami shop (`rls_*_shop`, `shop.ricevute`, `fn_scope_note_shop_perimetro`) che la fusione ritira o
  rifonde (D-3c-6; la ricevuta con D-M6): riscriverli
  adesso per l'azienda e toglierli al giro dopo è lavoro buttato. L'ordine «prima l'iscrizione, poi la veste cliente»
  (storia §5.3.6) veniva dalla chiusura dell'`INSERT` dell'app, che aspetta il ritiro di `activate-shop`: quella resta
  dopo l'iscrizione, come passo piccolo a sé. → **D-P3**.

**P-4 — Il token.** `config.token_monouso` ha `tipo`, `meta` e `auth_user_id NOT NULL`; l'app ha tutto il DML; il DB
non lo consuma (la sola funzione che lo nomina è `config.fn_cleanup_token_scaduti`, la pulizia con 30 giorni di
conservazione). `fn_crea_auth_user` non ha `EXECUTE` per l'app (Q-BE-3). Proposta: **una sede sola dei token**,
`token_monouso`, con la credenziale **oppure** la domanda d'iscrizione (`CHECK`: una delle due), e un verbo del DB che
consuma il token, per l'invito come per la conferma. Così il limite accettato con D-3c-1 (a) si chiude dove era
promesso, la pulizia è una (il job esistente), e D-QBE3 va in (b), la madre della credenziale chiamata da invito e
conferma. → **D-P4**.

**P-5 — Lo storico.** ⚠️ **La premessa di P-5 era sbagliata** (correzione del 2026-12-03): lo storico **non** si monta
su ogni tabella nuova. È un registro dichiarato (`config.storico_set_storicizza`), e la classe la decide il
significato del dato ([storicizzazione-tabelle](../../guide/storicizzazione-tabelle.md) §«La classe la decide il
significato del dato»): una domanda d'iscrizione in attesa è un **dato di lavoro**, classe «nessuno», fuori dal
registro e dalla mappa dello scope. L'anagrafica che nasce alla conferma è classe `C` come ogni anagrafica, ed è
giusto. Resta la conservazione per stato: proposta, la domanda in attesa scade col suo token; quella confermata o
rifiutata si cancella dopo N giorni, col parametro della pulizia dei token; quella in `RICHIESTA` resta finché
l'operatore decide, poi segue la confermata o la rifiutata. → **D-P5**.

**P-6 — `PR`.** Il controesempio c'è, ed è sul seed: **`PR` ha `abilita_fattura = 'S'`**, e **nessuna funzione e
nessuna vista del DB legge `abilita_fattura`** né lo stato del cliente per decidere la fatturazione (le funzioni che
leggono lo stato sono di anagrafica: la chiave, le date, la catena, disdetta e subentro). Non c'è nemmeno una
transizione da o verso `PR` in `config.transizioni_stati_cliente`. E `PR` vuol dire un'altra cosa: il flusso
pre-contrattuale, «il contratto arriva dopo» ([generazione-cliente](../../guide/generazione-cliente.md)), che non
occupa la chiave del cliente e si prepara anche accanto a un attivo. La premessa di D-IS-6 non regge: con `PR`, R-3
non è garantito da niente.

Proposta: il cliente iscritto nasce `AT` come il privato (una fornitura vera, che occupa la chiave e ferma i doppioni),
e «da completare» di R-3 è **il segno «da verificare» di D-P1**, lo stesso per privato e partita IVA. Il freno di R-3
ha bisogno di una sede che oggi non esiste: proposta, l'emissione della fattura rifiuta un soggetto con partita IVA
ancora da verificare (l'ordine si accetta; la fattura aspetta l'operatore). Al BE si chiede chi legge `abilita_fattura`
e lo stato del cliente prima di fatturare: lato DB nessuno. → **D-P6** (revoca D-IS-6).

**P-7 — I tre buchi.**
- **Il contatto**: obbligatorio, quindi sì (P-1). Alla conferma `fn_crea_cliente` lo crea sul ruolo (`p_contatto`):
  il nominativo è il privato, o il referente che l'azienda indica nel modulo, e l'email è quella confermata.
- **Una domanda in attesa**: per porta, email **e identificativo dichiarato**, non per porta ed email. Una domanda
  nuova sulla stessa chiave sostituisce la vecchia (il token vecchio muore); Mario che si iscrive da privato e per
  Rossi Srl ha due domande, ognuna col suo link.
- **Il verbo anonimo ha un precedente**: il login. `anagrafiche`/`config` hanno già verbi `SECURITY DEFINER` chiamati
  prima di sapere chi è l'utente (`fn_registra_tentativo_login`, `fn_check_blocco_login`), col freno per provenienza
  scritto nel DB (`config.credenziali_provenienze`, `config.nomi_tentati_provenienze`, `fn_login_freno_passo`,
  `fn_login_parametri`; [architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md) §3.2).
  Proposta: `fn_registra_iscrizione` si dichiara come quei verbi, e il freno per provenienza **riusa** quei pezzi
  (regola del 2), oltre al throttle del BE. → **D-P7**.

#### 5.8.2 Le guide dell'analisi (`scripts/guide_coinvolte.py`, 2026-12-03)

Oltre a quelle del §5.9.5: 15 guide e 2 note sugli oggetti nuovi del punto.

| Guida o nota | Esito |
| --- | --- |
| [generazione-cliente](../../guide/generazione-cliente.md) | coerente: `fn_crea_cliente` col soggetto esistente e l'azienda; con D-P6 il cliente iscritto nasce attivo come dice la guida. **Indietro al giro**: un cliente può nascere da una conferma, sotto un soggetto da verificare |
| [storicizzazione-tabelle](../../guide/storicizzazione-tabelle.md) | coerente: la domanda d'iscrizione è un dato di lavoro, fuori dal registro |
| [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md) | coerente sull'identificativo che corregge solo il super admin. **Indietro con D-P1**: il segno «da verificare» |
| [gestione-dei-contatti](../../guide/gestione-dei-contatti.md), `_contatto-predefinito` | coerenti: il contatto del ruolo con nominativo ed email; R-2 legge i contatti del soggetto |
| [risorse-umane-e-accessi](../../guide/risorse-umane-e-accessi.md) | **indietro con D-P4**: i token stanno in `token_monouso`, ma non tutti di una credenziale; l'accettazione dell'invito diventa un verbo |
| [architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md) | contraddetta, come già al §5.9.5; §3.2 coerente (il freno del login, che l'iscrizione riusa) |
| `automazione-db`, `audit-e-tracciabilita`, `catasto-delle-istanze`, `gestione-degli-indirizzi`, `gestione-delle-istanze-utility`, `gestione-pratiche`, `messaggi-audit`, `pgtap-come-si-scrive-un-test`, `presidi-e-registri-del-debito`, `_tabelle-storico` | coerenti: nominano gli stessi oggetti (soggetti, stati, contatti) con regole che l'analisi non cambia |

#### 5.8.3 Decisioni per Tid

| # | Domanda | Proposta |
| --- | --- | --- |
| D-P1 | Il soggetto nato da un'iscrizione: come si ferma l'estraneo che conferma la sua email col codice di un altro? | **Un segno «da verificare»** sul soggetto nato da un'iscrizione; R-2 si aggancia da sé solo a un soggetto verificato, altrimenti `RICHIESTA`; la verifica è un verbo dell'operatore; il codice sbagliato lo corregge il super admin, come oggi ✅ **Tid, 2026-12-03: come proposto.** |
| D-P2 | R-2 sulla porta di X, per un soggetto verificato che di X non è cliente | **Nasce il cliente sotto X** con l'utility aperta scelta (`fn_crea_cliente` col soggetto esistente e l'azienda), e la veste su X. Un contatto scritto dall'operatore di Y vale anche su X ✅ **Tid, 2026-12-03: come proposto.** ⚠️ *Ristretta da D-P11 (§5.11.5): vale per il privato; per la partita IVA diventa `RICHIESTA` all'operatore di X.* |
| D-P3 | Il giro della porta e quello della veste cliente unica: due giri o uno? | **Uno**, «la veste cliente per azienda»: l'azienda sulla veste, la fusione in `CLIENTE`, il ritiro dei rami shop delle policy; le policy della controparte si riscrivono una volta. Restano dopo l'iscrizione il ritiro di `activate-shop` e la chiusura dell'`INSERT` dell'app. Rivede l'ordine della storia §5.3.6 ✅ **Tid, 2026-12-03: come proposto.** |
| D-P4 | I token: una sede o due? | **Una**, `token_monouso`, con la credenziale o la domanda d'iscrizione; un verbo del DB che consuma il token, per invito e conferma (chiude D-3c-1 a); D-QBE3 **(b)** ✅ **Tid, 2026-12-03: come proposto.** |
| D-P5 | Quanto resta una domanda d'iscrizione? | Fuori dallo storico (dato di lavoro); in attesa fino alla scadenza del token; confermata o rifiutata N giorni, col parametro della pulizia dei token; in richiesta finché l'operatore decide ✅ **Tid, 2026-12-03: come proposto.** |
| D-P6 | Lo stato del cliente con partita IVA iscritto da sé | **Revoca D-IS-6**: nasce `AT`, e «da verificare» è il segno di D-P1. La fattura non si emette per una partita IVA da verificare (sede da costruire); al BE la domanda su chi legge `abilita_fattura` ✅ **Tid, 2026-12-03: come proposto.** ⚠️ *Estesa da D-P10 (§5.11.5): la fattura si ferma per ogni soggetto da verificare, privato o partita IVA.* |
| D-P7 | La domanda in attesa e il verbo anonimo | Una domanda per porta, email e identificativo dichiarato, la nuova sostituisce la vecchia; `fn_registra_iscrizione` anonimo come i verbi del login, col freno per provenienza riusato da quelli ✅ **Tid, 2026-12-03: come proposto.** |
| D-P8 | La finestra di correzione dell'identificativo (proposta di Tid, §5.8.4) | **Sì**, chiusa dal primo documento fiscale emesso di qualunque ruolo del soggetto; corregge l'operatore col livello `TUTTO`, dopo resta il SUPER_ADMIN. Revoca in parte la regola dell'identificativo (2026-11-09, D-T5-3 a) ✅ **Tid, 2026-12-03: come proposto.** |

#### 5.8.4 L'ordine prima della verifica, l'estero, la finestra di correzione (Tid, 2026-12-03)

Domanda di Tid sulla tabella delle domande (D-IS-3): non bastava a tenere fuori dall'anagrafica i soggetti non validi?
No: la conferma prova la casella email, non l'identità. Ferma l'email sbagliata, il robot e chi scrive l'email di un
altro; non ferma chi scrive il codice fiscale di un altro con la propria email. La strada «mista» discussa in chat
(il privato nasce alla conferma, la partita IVA resta nella tabella finché l'operatore la verifica) è caduta subito,
con le decisioni qui sotto.

| # | Decisione o fatto | Esito |
| --- | --- | --- |
| R-3-bis | **L'ordine è ammesso prima della verifica**, anche per la partita IVA (Tid, 2026-12-03) | ✅ decisa. La strada mista non è praticabile: una domanda nella tabella non ha cliente né conto, e non ordina. Tutti nascono alla conferma; la verifica ferma solo la fattura (D-P6) |
| D-P9 | **L'iscrizione dall'estero**: il modulo chiede lo stato; fuori dall'Italia codice fiscale e partita IVA si accettano come scritti, per ora (Tid, 2026-12-03) | ✅ decisa. Sul catalogo è già così: `trgfn_soggetti_valida_cf_piva_dispatch` valida solo `IT`, «uno stato senza validatore passa» (scelta dichiarata, S43-4 della revisione di `anagrafiche`). Ma la presenza la chiede la **natura**, non lo stato: il privato estero scrive comunque un identificativo (il suo codice fiscale nazionale) nel campo del codice fiscale. La chiave resta (stato, identificativo): un errore di battitura fa un doppione, accettato per ora |
| D-P8 | **Codice fiscale, partita IVA e stato si correggono finché il soggetto non ha un documento fiscale** (proposta di Tid, 2026-12-03) | ✅ decisa come proposto (§5.8.3), con i tre punti qui sotto |

**D-P8, sul modello.** È un **cambio di modello**: revoca in parte la regola «un identificativo scritto non si cambia;
l'errore di battitura lo corregge solo il SUPER_ADMIN» (`_identificativo-fiscale`, nata il 2026-11-09 con
`brief-db-revisione-dbops`, estesa allo stato con D-T5-3 a il 2026-11-23). Che cosa porta:

- **chiude il danno di P-1**: un operatore libera il codice occupato dall'estraneo prima che diventi un fatto fiscale;
- **ha un precedente**: la «finestra di correzione» dell'azienda del conto (`fn_ba_ha_storia_emittente`). Si chiude però
  al primo documento di qualunque famiglia, anche in bozza, e qui non funziona: con l'ordine ammesso (R-3-bis), il
  primo ordine dell'iscritto chiuderebbe la finestra prima della verifica. Serve una finestra che si chiude al primo
  documento **fiscale**: in `vendite.famiglie_documento` la sola famiglia con `ammette_regole_fiscali` è `FATTURA`;
- **combacia con D-P6**: la fattura di una partita IVA aspetta la verifica, quindi l'ordine è «verifica, poi prima
  fattura, poi identità ferma».

Da chiudere nella decisione:

1. **Che cosa chiude la finestra**: la fattura (anche in bozza o solo emessa?), e la ricevuta del privato
   (`shop.ricevute`, che non è in `famiglie_documento`). E i documenti passivi, se il soggetto è anche fornitore.
   Proposta: un documento fiscale emesso, di qualunque ruolo del soggetto, con un BB nuovo accanto a quello del conto,
   oppure lo stesso BB con un filtro sulle famiglie (regola del 2: una sede sola per «il soggetto ha storia»).
2. **Chi corregge**: l'operatore col livello `TUTTO` sul soggetto, non il cliente dal portale (chi ha occupato un codice
   potrebbe occuparne un altro). Dopo la finestra resta il SUPER_ADMIN, come oggi.
3. **Le vesti del soggetto corretto**: chi ha occupato il codice ha una veste sul soggetto. Correggere il codice non la
   tocca; la revoca resta un gesto a parte.

### 5.9 La veste del cliente è per soggetto o per azienda? (D-VA-1, 2026-12-03)

Domanda di Tid, leggendo l'analisi critica: «la veste è per soggetto e non per emittente, ho un dubbio che sia
corretto». Letto sulla doc auto-generata (`identita_digitali`, `soggetti_ruoli`, `clienti`, `billing_account`,
`emittenti_fiscali_billing_account`, `fn_crea_veste_portale`, `script.fn_scope_ba_ownership`), sulla guida
[architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md) §5 e sulla nota
[_emittente-del-billing-account](../../dbzero/anagrafiche/_emittente-del-billing-account.md), 2026-12-03.

#### 5.9.1 Che cosa dice il modello oggi

| Oggetto | Fatto (struttura) | Che cosa vuol dire |
| --- | --- | --- |
| `identita_digitali` | `soggetto_ruolo_id NOT NULL`, nessuna colonna d'azienda; unicità per credenziale, soggetto-ruolo e tipo | la veste lega la credenziale al **ruolo cliente del soggetto** |
| `soggetti_ruoli` | `uq_soggetto_ruolo (soggetto_id, tipo_ruolo_id)` | il ruolo cliente è **uno per soggetto in tutta l'installazione**, di nessuna azienda |
| `billing_account`, `emittenti_fiscali_billing_account`, `clienti` | una riga di collegamento per conto (`uq_emittenti_fiscali_ba`); un cliente per conto (`uq_clienti_billing_account`) | l'azienda sta **sul conto**, sotto il ruolo |
| perimetro della controparte | `fn_get_identita_sr_perimetro`: il soggetto-ruolo della veste | il cliente vede i conti del soggetto **di tutte le aziende** |
| perimetro dell'operatore | `config.user_emittenti_fiscali`, fuori dalla veste | l'operatore è già **per azienda** |
| `config.identita_scope_bindings` + regola `EF_WHITELIST` | lega un'identità a regole di scope con parametri; le policy oggi non lo usano | uno strumento per legare una veste a delle aziende **esiste già** |
| gestione della veste | `anagrafiche.fn_guard_gestione_veste`: livello `TUTTO` sul cliente; nessun controllo di perimetro d'azienda (storia §2.3) | qualunque operatore con quel livello concede e revoca, di qualunque azienda |

Il modello tiene già **per azienda** gli altri rapporti del cliente che dipendono da chi vende: i titoli IVA
(`soggetti_titoli_iva`, uno per emittente), la chiave del cliente manuale
(`fn_guard_clienti_chiave_unica_di`), il padre del conto («un solo padre per cliente e per azienda»,
`fn_check_ba_padre`). La veste è l'unico rapporto d'accesso del cliente che sta sopra l'azienda.

#### 5.9.2 Che cosa ne segue con una porta per azienda (D-IS-1-bis)

1. **La porta filtra quello che mostra, non quello che autorizza.** Mario è referente di Rossi Srl, invitato
   dall'operatore di X. Apre la porta di Y ed entra: la sua veste vale per il soggetto, e Rossi Srl ha un conto con Y.
   D-IS-4 («al login gli si offrono solo le vesti dei clienti che hanno un conto con X») non lo ferma, perché Rossi
   ha un conto anche con Y.
2. **Chi concede.** L'operatore di X, invitando Mario, gli apre anche i documenti di Y. X e Y sono soggetti giuridici
   distinti, e ciascuno risponde dei dati dei suoi clienti.
3. **Chi revoca.** L'operatore di Y spegne un accesso che X ha concesso, perché il segno vale per la coppia
   credenziale-soggetto (D-R8).
4. **Referenti diversi per azienda.** Rossi Srl compra da X tramite Mario e da Y tramite Luca: oggi non si può dire.
   Mario e Luca, con la veste su Rossi Srl, vedono tutti e due tutto.

Con un'azienda sola nell'installazione i quattro punti non si vedono, ma il modello ammette più aziende e la porta
per azienda le presuppone.

#### 5.9.3 Le strade

| Strada | Che cosa è | Pro | Contro |
| --- | --- | --- | --- |
| **(a) L'azienda sulla veste** | le vesti dei clienti (e dei fornitori, D-M8) portano l'azienda, obbligatoria; unicità e segno della revoca per credenziale, soggetto **e azienda** | la porta offre le vesti della sua azienda e il perimetro è «i conti del soggetto con l'azienda della veste»: D-IS-4 diventa una regola del dato e non un filtro del login. La sessione porta già la veste, quindi l'azienda arriva da lì, senza una GUC nuova (P-3). Il guard di gestione può chiedere che l'operatore abbia quell'azienda nel suo perimetro. Referenti diversi per azienda | riapre il segno per coppia (D-R8), l'indice del giro 4, `vw_accessi_altri`, il login «per chi» (B5) e il BE degli inviti. Il referente di tutto il gruppo ha una veste per azienda |
| **(b) Una veste per soggetto, e le aziende a parte** | la veste resta una; un legame «questa veste vale per queste aziende», come il perimetro dell'operatore o con `identita_scope_bindings` / `EF_WHITELIST` | una veste sola per il referente di tutto il gruppo; il segno e l'indice restano | due oggetti da tenere coerenti; concedere e revocare per azienda vivono sul legame, la revoca della veste intera altrove; la regola d'accesso si scrive in due posti |
| **(c) Come oggi** | la veste per soggetto, D-IS-4 come deciso | niente da rifare | i quattro punti del §5.9.2 restano, come limite dichiarato |

**Proposta: (a).** Il motivo, sul modello: la veste è un accesso **concesso da qualcuno**, e chi concede è sempre
un'azienda. L'invito parte da un operatore, che lavora per un'azienda; l'iscrizione parte dalla porta di un'azienda
(D-IS-1-bis). Gli altri rapporti del cliente che dipendono da chi vende sono già per azienda (§5.9.1), e la credenziale
resta una per persona, come oggi: Mario usa la stessa email e la stessa password sulle porte di X e di Y, con due vesti,
e se entra per più clienti sceglie «per chi» come già fa. Contro (b): una sola regola d'accesso in una sede sola. Il
costo di (a) si paga adesso, che il sistema non è in produzione e il negozio non è costruito (analisi §9, «il tempo»).

**Da chiudere dentro (a), nell'analisi:**

- il conto che cambia azienda nella finestra di correzione (storia nella nota del billing account): la veste resta
  sull'azienda di partenza, e il cliente non vede più quel conto da lì. Va detto chi lo segnala;
- il nome e il tipo della colonna (il soggetto-ruolo dell'emittente, come nel collegamento del conto, o
  l'emittente);
- le vesti di oggi: ricevono l'azienda dei conti del soggetto, una veste per azienda se le aziende sono più d'una;
- la veste `OPERATORE` resta com'è: il suo perimetro d'azienda è già in `config.user_emittenti_fiscali`.

#### 5.9.4 La storia della decisione

La veste sul soggetto-ruolo c'è dalla nascita del modello multi-veste (2026-04-20,
[pr-b-shop-b2c-cambio-modello](../work-done/2026/pr-b-shop-b2c-cambio-modello.md), decisione 2: «una credenziale,
più vesti»). L'hanno confermata, senza porsi la domanda dell'azienda, l'analisi del modello (§3.1, 2026-11-25: «la
veste lega credenziale e cliente»), D-R8 (2026-11-25, il segno per la coppia) e il giro 4 (D-G4-1, 2026-11-28, l'indice
per credenziale e soggetto). Nei documenti letti (l'analisi del modello, la guida multi-face, il pr-b-shop) non c'è una
decisione che abbia scelto il soggetto **contro** l'azienda: quando quelle decisioni sono state prese, la porta non
era ancora per azienda. È un **cambio di modello**: completa D-IS-1-bis (2026-11-28), revoca in parte D-R8 e D-G4-1 e
riscrive D-IS-4 (2026-12-03), da filtro del login a regola del dato.

#### 5.9.5 Le guide (`scripts/guide_coinvolte.py`, 2026-12-03)

Sugli oggetti `identita_digitali`, `fn_get_identita_sr_perimetro`, `fn_resolve_controparte_sr_id`,
`identita_scope_bindings`, `emittenti_fiscali_billing_account`: 11 guide e 4 note. Esiti di partenza. L'analisi di
(a), se Tid la sceglie, legge ogni guida per intero e completa la tabella.

| Guida o nota | Esito |
| --- | --- |
| `architettura-multi-face-auth` | **contraddetta** (§5.1-§5.2: il perimetro della controparte è il solo soggetto; «il cliente vede tutto il suo rapporto con l'azienda», al singolare). Era già indietro (storia §3.3) |
| `risorse-umane-e-accessi` | **indietro con (a)**: la revoca e il segno per coppia |
| `architettura-permessi-e-autorizzazioni` | **da leggere**: `identita_scope_bindings` e il guard di gestione della veste |
| `contratto-guc-app` | **coerente con (a)**: la sessione porta la veste, non serve una GUC d'azienda per il cliente; **indietro con (c)** se si riusa `app.current_emittente_id` |
| `_emittente-del-billing-account` | coerente: l'azienda del conto non cambia; con (a) si aggiunge «la veste guarda i conti della sua azienda» |
| `soggetti-e-ruoli-anagrafici`, `emittenti-fiscali`, `generazione-cliente`, `gestione-delle-istanze-utility`, `pgtap-come-si-scrive-un-test`, `processi-pgagent-funzionali`, `uso-di-obsoleto`, `_chiave-unica-cliente`, `_sincronizzazione-accesso`, `_ultimo-super-admin` | da leggere nell'analisi di (a): nominano gli stessi oggetti |

**D-VA-1 (Tid):** la veste del cliente (e del fornitore) porta l'azienda? (a) sì, sulla veste; (b) su un legame a
parte; (c) no, come oggi. **Proposta: (a).** ✅ **Tid, 2026-12-03: (a).** Vale anche per la veste del fornitore
(D-M8). Revoca in parte D-R8 e D-G4-1 (il segno e l'indice prendono l'azienda) e riscrive D-IS-4: la porta offre le
vesti della sua azienda, e il perimetro è quello dei conti del soggetto con l'azienda della veste.

### 5.10 Il giro «la veste cliente per azienda» — analisi (2026-12-03)

Il via di Tid il 2026-12-03, dopo D-VA-1 (a) e D-P3. Il giro mette insieme tre cose: l'azienda sulla veste (D-VA-1),
la porta dell'azienda (D-IS-1-bis, D-IS-4) e la veste cliente unica col ritiro dei rami shop (D-M4, D-3c-6). Letta sul
catalogo di dbdev (`pg_proc`, `pg_policies`, `pg_constraint`, `pg_index`, `pg_enum`) e sul seed di `config`. I numeri
di file e di policy dicono il perimetro del lavoro, non decidono niente.

#### 5.10.1 Che cosa c'è oggi

| Oggetto | Fatto (struttura) |
| --- | --- |
| `config.ruolo_applicativo` | enum: `OPERATORE`, `CLIENTE_PORTALE`, `FORNITORE_PORTALE`, `SHOP_CUSTOMER`, `API_CLIENT`, `DISABILITATO`. **`DISABILITATO` è già un valore ritirato**: lo rifiutano `chk_identita_digitali_ruolo_non_ritirato` e il guard di coerenza (`E_RUOLO_APPLICATIVO_RITIRATO`). Lo usano due colonne: `identita_digitali.ruolo_applicativo` e `config.profili_accesso_bindings.ruolo_applicativo` |
| `identita_digitali` | nessuna colonna d'azienda; vesti accese uniche per (credenziale, soggetto-ruolo, tipo) (`uq_identita_digitali_credenziale_sr_ruolo_attivo`); l'`OPERATORE` e l'`API_CLIENT` hanno i loro due indici |
| segno della revoca | `trgfn_identita_digitali_guard_revoca`: la «coppia» è (credenziale, soggetto-ruolo, tipo), in tre punti del corpo |
| permesso di gestione | `anagrafiche.fn_guard_gestione_veste(utente, tipo)`: livello `TUTTO` su `cliente` o `fornitore`, senza azienda; lo chiamano `fn_revoca_veste`, `fn_togli_revoca_veste`, `fn_segna_invito_inviato` |
| funzioni che nominano i tipi esterni | dieci: `fn_crea_veste_portale`, `fn_guard_gestione_veste`, `fn_provisiona_dati_di_sviluppo`, `trgfn_identita_digitali_guard_coerenza`, `fn_guard_soggetto_pf_pura`, `fn_resolve_controparte_sr_id`, `fn_scope_ba_ownership`, `fn_scope_fornitore_ownership`, `fn_scope_note_cliente_perimetro`, `fn_scope_note_shop_perimetro` |
| policy della controparte | 34, tutte `SELECT`, su 25 tabelle: 22 del cliente, 10 dello shop (col filtro `canale_origine = 'SHOP'` o i modi `*_shop` del risolutore), 2 del fornitore. Il cancello è la GUC `app.ruolo_applicativo` confrontata come **testo** |
| il cliente della riga | `fn_resolve_controparte_sr_id`: modi `billing_account`, `fattura`, `fattura_sdi`, `ordine`, `ordine_riga` e i tre `*_shop`. Ordini e fatture usano anche la loro colonna `soggetto_ruolo_id` |
| l'azienda della riga | ogni riga del cliente arriva a un conto: `billing_account_id` su `clienti`, `ordini`, `fatture`, `shop.ricevute`; le figlie della fattura passano dalla fattura. Il documento è dell'azienda del suo conto (`script.trgfn_doc_guard_emittente_ba`). L'azienda del conto: `script.fn_get_ba_emittente_sr_id_installazione`. `fn_resolve_emittente_fiscale_id` non ha il modo `billing_account`, e i documenti portano l'azienda con due chiavi diverse (`ordini.emittente_fiscale_id`, `fatture.emittente_soggetto_ruolo_id`) |
| profili preset | `CLIENTE_PORTALE_STANDARD` e `SHOP_CUSTOMER_STANDARD` sono **identici**: `vendite` e `pagamenti` in `LETTURA`, nessuna azione (bindings 9001, 9003) |
| `shop.ricevute` | una sola policy, della veste shop; `chk_shop_ricevute_canale_shop`; la ricevuta vuole un conto del canale shop (D-M6, aperta) |
| fornitore | `acquisti.ordini` **non ha l'azienda** e ha la RLS spenta (le due policy del fornitore non agiscono); è il §4.1 di [analisi-simmetria-acquisti-vendite](analisi-simmetria-acquisti-vendite.md) |
| la porta | nessuna tabella; da costruire (§5.6.5, «Che cosa si costruisce»): `emittenti_fiscali_porte` e la funzione che risolve l'azienda da un indirizzo |
| perimetro del lavoro (2026-12-03) | 54 pgTAP nominano i tipi dei clienti, 10 quello del fornitore; 3 CSV di `80_data` (`profili_accesso`, `profili_accesso_bindings`, `scope_policy`); lato applicativo 16 file BE e 14 FE fuori dai test |

#### 5.10.2 La proposta

⚠️ **Corretta dal §5.11.1** (2026-12-03): `fn_crea_veste_portale` col guard già in questo giro (A1), il ritiro anche
su `profili_accesso_bindings` (A3), la forma della porta (A4). ⚠️ **E da D-VC-7 (b) e D-VC-8 sì** (Tid, 2026-12-03): al punto 2 la veste `CLIENTE`
chiede un conto del soggetto con la sua azienda, con un controllo differito alla fine della transazione (nella madre
della veste, E-3); al punto 8 un soggetto-ruolo senza conti **non** prende l'azienda predefinita, la sua veste si
cancella (dati di sviluppo), e il conto spostato nella finestra di correzione è un limite scritto nella guida;
`activate-shop` è spento dall'apply fino all'iscrizione. ⚠️ **E dal §5.12** (Tid, 2026-12-03): le vesti `CLIENTE` sotto la RLS dello scope emittente (D-VC-9 a, GR-8);
`script.fn_vesti_della_porta` (E-2); la madre della veste e il verbo dell'invito col guard (E-3, al posto della sola
`fn_crea_veste_portale` col guard di A1); i token delle vesti fuse (E-4, GR-7); il fornitore sulla porta (E-6).

1. **Il tipo `CLIENTE`** (D-M4). `ALTER TYPE … ADD VALUE 'CLIENTE'` in un changeSet a sé (un valore aggiunto non si
   usa nella transazione che lo aggiunge); le vesti `CLIENTE_PORTALE` e `SHOP_CUSTOMER` portate a `CLIENTE`; i due
   valori **ritirati come `DISABILITATO`**, con lo stesso `CHECK` e lo stesso codice. Un backend che manda ancora un
   nome vecchio riceve `E_RUOLO_APPLICATIVO_RITIRATO`, non un errore di input dell'enum. Il preset diventa uno,
   `CLIENTE_STANDARD`, con le stesse due aree. → D-VC-1.
2. **L'azienda sulla veste.** `identita_digitali.emittente_soggetto_ruolo_id`, con la FK verso `emittenti_fiscali` come
   il collegamento del conto; obbligatoria per `CLIENTE`, vuota per gli altri tipi (`CHECK`). Non chiede che il
   soggetto abbia già un conto con quell'azienda: nell'iscrizione il conto e la veste nascono nella stessa
   transazione. Il fornitore resta fuori (D-VC-2).
3. **Unicità e segno per azienda.** L'indice delle vesti accese diventa (credenziale, soggetto-ruolo, tipo, azienda),
   `NULLS NOT DISTINCT`; il guard della revoca confronta la stessa quaterna nei suoi tre punti. Una revoca su X non
   ferma la veste su Y.
4. **Il perimetro sul conto.** Il perimetro di una veste `CLIENTE` è **l'insieme dei conti del suo soggetto con la sua
   azienda**, calcolato una volta per istruzione come oggi (sottoquery non correlata); la riga si risolve al suo
   **conto**, e la policy chiede che il conto sia nell'insieme. Una regola sola per tutte le 22 policy del cliente,
   perché ogni riga arriva a un conto e il documento è dell'azienda del conto. Ne viene, senza nessuno che lo
   segnali, il caso aperto al §5.9.3: un conto che cambia azienda nella finestra di correzione esce dal perimetro
   della vecchia veste ed entra in quello della nuova. → D-VC-3.
   - Nascono: il perimetro dei conti della veste e il risolutore della riga verso il conto (i modi di oggi, che già
     passano dal conto).
   - Si ritirano nello stesso giro (regola del 2): i modi cliente di `fn_resolve_controparte_sr_id` (restano quelli
     che servono al fornitore), i tre modi `*_shop`, `fn_scope_note_shop_perimetro`, le 10 policy shop.
     `fn_scope_ba_ownership` e `fn_scope_note_cliente_perimetro` si riscrivono sui pezzi nuovi.
   - Le 22 policy del cliente si riscrivono una volta, con il cancello `app.ruolo_applicativo = 'CLIENTE'`.
5. **La porta.** `anagrafiche.emittenti_fiscali_porte` (un indirizzo, una sola azienda, unico senza distinzione di
   maiuscole, acceso o spento) e la funzione che risolve l'azienda da un indirizzo: entrano in questo giro, perché il
   login «per chi» deve sapere a quale azienda appartiene la porta da cui si entra. La parte dell'iscrizione (le
   utility aperte, la domanda) resta al giro dopo.
6. **Il permesso.** `fn_guard_gestione_veste` prende la veste, non il tipo: per `CLIENTE` chiede `TUTTO` sul cliente
   **e** l'azienda della veste nel perimetro dell'operatore (il controllo canonico dello scope emittente). Si
   riscrivono i tre verbi che lo chiamano. → D-VC-5.
7. **I verbi di creazione.** `fn_crea_veste_portale` prende l'azienda (obbligatoria per `CLIENTE`); l'invito la prende
   dall'azienda attiva dell'operatore; `fn_provisiona_dati_di_sviluppo` e le fixture pgTAP la passano.
8. **Le vesti di oggi** (dati di sviluppo, una regola scritta, non un conteggio): ogni veste esterna del cliente
   diventa una veste `CLIENTE` per **ciascuna azienda dei conti del suo soggetto**; un soggetto-ruolo senza conti prende
   l'azienda predefinita (`is_default`). Due vesti che si fondono sulla stessa (credenziale, soggetto, azienda), una
   del portale e una dello shop, diventano una: revocata se una delle due lo era (la revoca tiene, R-4), accesa se una
   delle due lo era, altrimenti spenta. Il dove (un changeSet di dati, con il §11 delle linee guida) si fissa in
   costruzione. → D-VC-4.
9. **`vw_accessi_altri`** porta l'azienda della veste, e `cliente_ids` diventa quello dei clienti dell'azienda della
   veste.
10. **La ricevuta** (`shop.ricevute`): la sua policy passa a `CLIENTE` sul perimetro dei conti; la ricevuta resta
    legata al conto del canale shop finché D-M6 non decide. → D-VC-6.

#### 5.10.3 Garanzie ritirate

| # | Oggetto | La proprietà che i lettori davano per scontata | Lettori lato DB, con l'esito |
| --- | --- | --- | --- |
| GR-1 | le 10 policy shop, i modi `*_shop`, `fn_scope_note_shop_perimetro` | «la veste dello shop vede solo ciò che è nato dal negozio» (`canale_origine = 'SHOP'`) | tutti **si ritirano** nel giro (M-3: la visibilità la decide il soggetto, non il canale). `canale_origine` resta come dato, col suo guard d'immutabilità |
| GR-2 | `identita_digitali.ruolo_applicativo` | «i clienti hanno due tipi di veste» | le dieci funzioni del §5.10.1 e le 34 policy: **si adeguano** nel giro; il guard di coerenza tiene `CLIENTE` sul ruolo `CL` |
| GR-3 | il perimetro della controparte | «la veste di un cliente vede il suo soggetto in tutte le aziende» | le 22 policy del cliente, `fn_scope_ba_ownership`, `fn_scope_note_cliente_perimetro`, `vw_accessi_altri`: **si adeguano**. `fn_veste_utilizzabile` e la sincronizzazione della credenziale (`fn_sync_auth_user_*`): **non ne dipendono**, guardano se la veste è utilizzabile, non che cosa vede |
| GR-4 | il segno della revoca | «una veste revocata blocca la coppia in ogni azienda» | `trgfn_identita_digitali_guard_revoca`, `fn_togli_revoca_veste`: **si adeguano**. `fn_stato_veste`: **non ne dipende**, legge il segno sulla riga |
| GR-5 | `fn_guard_gestione_veste` | «gestisce la veste chi ha `TUTTO` sul cliente, di qualunque azienda» (si restringe) | `fn_revoca_veste`, `fn_togli_revoca_veste`, `fn_segna_invito_inviato`: **si adeguano**; `fn_crea_veste_portale` lo chiama da questo giro (A1, §5.11.1) |
| GR-6 | `config.profili_accesso_bindings.ruolo_applicativo` (§5.11.1, A3) | «un binding accetta ogni valore dell'enum» | il `CHECK` dei ritirati; i binding 9001 e 9003 passano a `CLIENTE_STANDARD`; il guard di coerenza dei bindings e `_ultimo-super-admin` (solo profili `SUPER_ADMIN`): **non ne dipendono** |
| GR-7 | `config.token_monouso.meta` (§5.12, E-4) | «il token dell'invito punta a una veste che esiste, del tipo scritto nel token» | `fn_stato_veste` (l'invito pendente) e `fn_accendi_veste` (il filtro dei tipi che passa il BE): **si adeguano** col changeSet di D-VC-4, che porta i token delle vesti fuse sulla superstite e il tipo a `CLIENTE`, oppure li segna usati. `config.fn_cleanup_token_scaduti`: **non ne dipende**, guarda la scadenza |
| GR-8 | `anagrafiche.identita_digitali` sotto RLS (§5.12, D-VC-9 a) | «chi legge le vesti le vede tutte» | **da censire in costruzione, uno per uno**, i lettori che girano col ruolo dell'app e con i diritti di chi chiama (le funzioni `INVOKER` e le funzioni di trigger: l'elenco di partenza è quello di `pg_proc` del §5.12). Il caso che il censimento deve chiudere: la sincronizzazione della credenziale (`trgfn_identita_digitali_sync_auth_user_active`, `fn_sync_auth_user_is_active`) fa l'«OR fra le vesti»; se l'operatore di X spegne una veste e il trigger vede solo le vesti di X, la credenziale si spegne anche per Y. Le regole che decidono su **tutte** le vesti (la sincronizzazione, l'unicità, il segno della revoca, `fn_veste_utilizzabile`, `fn_categoria_accesso`) non dipendono dalla visibilità: leggono dalla madre `SECURITY DEFINER` o la policy non li tocca. Le letture per l'operatore (`vw_accessi_altri`, la scheda accessi del cliente) **si adeguano**. `dbops.storico_scope_policy` dichiara il modo per `identita_digitali` |

Lato BE/FE il censimento lo fa il team (§5.10.5): le richieste nominano la proprietà, non solo i file.

#### 5.10.4 Le guide (`scripts/guide_coinvolte.py`, 2026-12-03)

Sugli oggetti propri del giro (il tipo, i preset, la ricevuta, il permesso, il guard della revoca, la vista, i due
perimetri), più quelle del §5.9.5.

| Guida o nota | Esito |
| --- | --- |
| [architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md) | **contraddetta** (§2.1, §3, §4.3, §5.1-§5.2, §6.4, §7): è il cambio di modello deciso (D-VA-1, M-3, D-M4). Si riscrive col giro |
| [risorse-umane-e-accessi](../../guide/risorse-umane-e-accessi.md) | **indietro al giro**: le vesti esterne (le tabelle dei tipi, l'unicità «per credenziale, soggetto e tipo», `fn_crea_veste_portale`), la revoca per azienda |
| [contratto-guc-app](../../guide/contratto-guc-app.md) | **indietro al giro**: `app.ruolo_applicativo` vale `CLIENTE`; nessuna GUC nuova (l'azienda arriva dalla veste) |
| [architettura-permessi-e-autorizzazioni](../../guide/architettura-permessi-e-autorizzazioni.md) | **indietro al giro**: «cinque vesti applicative» e il preset «per portale e shop» |
| [emittenti-fiscali](../../guide/emittenti-fiscali.md) | **indietro al giro**: la porta dell'azienda |
| `automazione-db`, `_ultimo-super-admin` | coerenti: nominano gli oggetti per regole che il giro non tocca (i codici per chi entra da un portale; il super admin è un operatore) |

#### 5.10.5 La richiesta al team BE/FE (dopo l'apply; si dettaglia in costruzione)

Chi cambia per primo: **il DB**, e il BE subito dopo, nello stesso giro di passaggio (non in produzione: nel mezzo il
login dei clienti si ferma). L'elenco qui sotto è il punto di partenza, non il confine:

- **Censite chi conta su «due tipi di veste del cliente»** (`CLIENTE_PORTALE`, `SHOP_CUSTOMER`: costanti, porte di
  login, serializer, permessi per porta, `InvitoVeste`, template, policy degli errori, i18n, lo store FE) e su
  «**il negozio vede solo il canale shop**»: diventa `CLIENTE`, e il canale non filtra più.
- **La GUC** `app.ruolo_applicativo = 'CLIENTE'` per i clienti.
- **La porta**: riconoscere l'azienda dall'indirizzo (host ammessi) e passarla al login; il login «per chi» offre le
  vesti `CLIENTE` dell'azienda della porta.
- **Censite chi conta su «il cliente vede il suo soggetto in tutte le aziende»** (liste, schede, conteggi del
  portale).
- **L'invito** passa l'azienda (quella dell'operatore) al verbo dell'invito (E-3).
- **Il login per porta** chiama `script.fn_vesti_della_porta` e non filtra le vesti da sé (E-2); il fornitore riceve
  le sue vesti su ogni porta, limite di D-VC-2 (E-6).
- **Chi passa un tipo di veste a una funzione del DB** (E-5): `fn_accendi_veste`, `fn_has_identita_attiva`,
  `fn_veste_di_riferimento`, `fn_get_profili_accesso_applicabili` ricevono `CLIENTE`; i token `ATTIVAZIONE_PORTALE_CROSS`
  e `ATTIVAZIONE_SHOP_CROSS` e chi legge `meta.ruolo_applicativo` (E-4).
- **Le vesti sotto RLS** (D-VC-9 a): censite chi conta su «l'operatore vede le vesti di tutte le aziende» (la lista
  «Altri accessi», la scheda accessi del cliente, i conteggi).
- **La lista «Altri accessi»**: la veste porta l'azienda.
- **`activate-shop` spento dall'apply** (D-VC-7 b): la pagina sparisce o risponde «registrazione chiusa» fino
  all'iscrizione; il ritiro del codice resta al passo dopo l'iscrizione.

#### 5.10.6 Decisioni per Tid

| # | Domanda | Proposta |
| --- | --- | --- |
| D-VC-1 | Il tipo unico: aggiungere `CLIENTE` e ritirare i due vecchi come `DISABILITATO`, oppure rinominare `CLIENTE_PORTALE` | **Aggiungere e ritirare**: chi manda un nome vecchio riceve un codice che dice perché; un preset solo, `CLIENTE_STANDARD` ✅ **Tid, 2026-12-03: come proposto.** |
| D-VC-2 | Il fornitore (D-M8): la sua veste prende l'azienda adesso? | **No, non in questo giro**: `acquisti` non porta l'azienda e ha la RLS spenta, quindi un'azienda sulla veste del fornitore non avrebbe niente con cui confrontarsi. Entra come ricaduta nel §4.1 di `analisi-simmetria-acquisti-vendite`, con l'azienda dei documenti d'acquisto ✅ **Tid, 2026-12-03: come proposto.** |
| D-VC-3 | Il perimetro del cliente: «i conti del soggetto con l'azienda della veste», una regola per tutte le policy | **Sì**, col risolutore della riga verso il conto e il ritiro dei modi cliente e shop del risolutore di oggi ✅ **Tid, 2026-12-03: come proposto.** |
| D-VC-4 | Le vesti di oggi: una per azienda dei conti del soggetto, l'azienda predefinita senza conti; nella fusione vince la revoca, poi l'accensione | **Sì** ✅ **Tid, 2026-12-03: come proposto.** ⚠️ *Corretta da D-VC-8 (§5.11.5): senza conti la veste non prende l'azienda predefinita, si cancella.* |
| D-VC-5 | Il permesso di gestire una veste cliente chiede anche l'azienda nel perimetro dell'operatore | **Sì**, col guard che prende la veste ✅ **Tid, 2026-12-03: come proposto.** |
| D-VC-6 | La ricevuta in questo giro | **Solo la policy** (sul perimetro dei conti, veste `CLIENTE`); il legame col conto del canale shop resta finché D-M6 non decide ✅ **Tid, 2026-12-03: come proposto.** |

### 5.11 L'analisi critica prima del via (2026-12-03)

Rilettura critica dei §5.8 e §5.10 dopo le decisioni del 2026-12-03, sulla doc auto-generata (`fn_crea_veste_portale`,
`fn_resolve_controparte_sr_id`, `identita_digitali`, `profili_accesso_bindings`, `billing_account`, `ordini`,
`fatture`), sull'archivio (§5.3.6, D-3c-3) e su `PROJECT_CONTEXT`. Tid ha accettato i punti il 2026-12-03 (con la
correzione su B1 e la strada (c) su B3); le proposte con più strade restano domande.

**Verificato e coerente.** Il perimetro sul conto (D-VC-3) non cambia chi vede che cosa: gli ordini portano sia il
soggetto sia il conto, ma `fk_ordini_ba_cliente` (conto, soggetto-ruolo, utility) li tiene coerenti; la fattura
risolve già il cliente dal conto; il subentro crea un conto nuovo (`fn_subentro_cliente` chiude soltanto il
precedente), quindi il subentrante non vede le fatture del cedente.

#### 5.11.1 Il giro «la veste cliente per azienda» (§5.10)

| # | Problema | Proposta | Stato |
| --- | --- | --- | --- |
| A1 | **D-VC-5 chiude la revoca, non la creazione.** Il guard per azienda lo chiamano revoca, togli-revoca e segna-invito; `fn_crea_veste_portale` resta INVOKER e senza guard, e l'`INSERT` dell'app su `identita_digitali` resta aperto fino a dopo l'iscrizione (D-3c-3 b, storia §5.3.6). Dopo il giro l'operatore di X non revoca una veste su Y, ma può crearla, anche accesa: il limite di D-3c-3 diventa trasversale alle aziende | `fn_crea_veste_portale` passa `SECURITY DEFINER` **in questo giro**, col guard che prende la veste (per `CLIENTE`: `TUTTO` sul cliente e l'azienda nel perimetro dell'operatore). L'`INSERT` diretto dell'app resta, dichiarato, fino al passo 3, con la frase del limite riscritta: «anche su un'azienda fuori dal perimetro» | ✅ accettato |
| A2 | **`activate-shop` si rompe nel mezzo.** D-VC-1 ritira `SHOP_CUSTOMER`, che `activate-shop` crea oggi: dall'apply riceve `E_RUOLO_APPLICATIVO_RITIRATO`. E se si adeguasse, la veste prenderebbe l'azienda della porta mentre il conto nato senza operatore va sul gestore globale (`is_default`): perimetro vuoto | **D-VC-7** | ✅ (b), Tid 2026-12-03 |
| A3 | **Il ritiro copre una colonna su due.** L'enum lo usano `identita_digitali.ruolo_applicativo` e `config.profili_accesso_bindings.ruolo_applicativo`; il `CHECK` dei ritirati c'è solo sulla prima (sui bindings c'è solo `chk_profili_accesso_bindings_xor`). Dopo D-VC-1 un binding su `CLIENTE_PORTALE` si inserisce ancora | Il `CHECK` dei ritirati anche su `profili_accesso_bindings`, coi binding 9001 e 9003 portati al preset `CLIENTE_STANDARD`. Entra come **GR-6**: «i bindings accettano ogni valore dell'enum» | ✅ accettato |
| A4 | **La tabella delle porte non ha una forma.** «Un indirizzo, unico senza maiuscole» non basta: D-IS-1-bis ammette «un dominio o un percorso» | Da fissare in costruzione, prima del changeSet: la **forma canonica** (host, host più percorso; porta, `www.`, barra finale) e chi la normalizza (la funzione del DB, una sede sola); chi scrive le righe (un verbo col guard: livello e area); RLS e grant; la classe di storico; i due registri della tabella nuova | ✅ accettato |
| A5 | **Una veste su un'azienda di cui il soggetto non è cliente.** Il §5.10.2 punto 2 toglie il controllo «il soggetto ha un conto con l'azienda» perché nell'iscrizione conto e veste nascono nella stessa transazione: è il caso di un controllo **differito**, non un motivo per toglierlo. Senza, una veste che non vede niente è un dato muto (l'invito sbagliato, D-VC-4 con l'azienda predefinita, il conto spostato nella finestra di correzione) | **D-VC-8** | ✅ sì, Tid 2026-12-03 |

#### 5.11.2 Le decisioni dell'iscrizione (§5.8)

**B1 — il codice fiscale di un altro, corretto da Tid.** Il modulo chiede i dati anagrafici completi (nome, cognome,
data e luogo di nascita, sesso) e il codice fiscale si valida contro quelli: l'errore di battitura e il codice
inventato si fermano lì. Resta il furto d'identità: tutto ciò che il controllo confronta **si ricava dal codice
fiscale stesso**, quindi chi ha il codice di Mario ha anche i dati che lo validano. Il controllo prova la coerenza dei
dati, non che siano di chi scrive. Due fatti per la costruzione:

- la coerenza fra codice fiscale e dati anagrafici oggi ha **una sede sola, e parziale** (residuo in
  `PROJECT_CONTEXT`, «La coerenza tra codice fiscale e sesso ha una sede sola, e parziale»): il modulo dell'iscrizione
  ci si appoggia, quindi entra fra le cose da costruire, prima;
- il danno che resta: un privato «da verificare» riceve una fattura o una ricevuta prima della verifica (D-P6 ferma
  solo la partita IVA), e la finestra di D-P8 si chiude sul soggetto dell'estraneo. → **D-P10**, decisa come proposto (2026-12-03).

**B2 — D-P2 contro il §5.9.2.** D-VA-1 si regge su «X e Y sono soggetti giuridici distinti, ciascuno risponde dei dati
dei suoi clienti»; D-P2 usa un contatto scritto dall'operatore di Y per aprire, senza operatore, un rapporto con X. E
un contatto non è un potere di firma: l'impiegato dell'amministrazione di Rossi Srl, la cui email è fra i contatti,
aprirebbe un conto di Rossi con X. → **D-P11**, decisa come proposto (2026-12-03).

**B3 — verifica e correzione: chi le fa, ora che le vesti sono per azienda.** Il soggetto è uno per l'installazione;
D-P1 (la verifica) e D-P8 (la correzione dell'identificativo) agiscono su di lui senza dire di quale operatore. I due
controesempi: l'operatore di X verifica un soggetto nato dalla porta di Y, e R-2 aggancia da sé anche sulla porta di
Y; l'operatore di X corregge il codice fiscale di un soggetto che è anche cliente di Y, e i conti e gli ordini di Y
cambiano senza che Y lo sappia. → **D-P12**, decisa: **(c)**.

- **La verifica** dice un fatto sulla persona («è lei»), che vale per tutte le aziende: la fa un operatore che ha
  il soggetto in **una** delle sue aziende (un conto del soggetto con un'azienda del suo perimetro).
- **La correzione** dell'identificativo cambia un dato che usano tutte le aziende del soggetto: dentro la finestra di
  D-P8 la fa l'operatore col livello `TUTTO` che ha nel perimetro **ogni** azienda in cui il soggetto ha un conto;
  altrimenti il SUPER_ADMIN, come fuori dalla finestra.
- Scartate: (a) basta una delle aziende per tutti e due i gesti (X corregge l'identificativo che Y stampa); (b)
  servono tutte per tutti e due (la verifica di un cliente condiviso finisce sempre al SUPER_ADMIN).

**B4 — un parametro per due significati (D-P5).** La conservazione delle domande confermate o rifiutate (dati
personali di chi non è, o non è ancora, cliente) era legata al parametro tecnico della pulizia dei token: due
decisioni con due motivi. Proposta: un parametro suo. ✅ accettato.

**Il nome della tabella delle domande** resta `anagrafiche.iscrizioni` (Tid, 2026-12-03): la domanda in attesa, lo
stato, i dati dichiarati; il token sta in `token_monouso` (D-P4).

#### 5.11.3 Il documento

- **C1 — «Che cosa si costruisce» del §5.6.5 è superata in cinque punti** e resta il riferimento della costruzione:
  il token in `iscrizioni` (D-P4: `token_monouso`), le porte (passate al §5.10), «una domanda per porta ed email»
  (D-P7: porta, email, identificativo), R-2 senza D-P1 e D-P2, i pgTAP senza il caso «da verificare». Si riscrive per
  intero prima del via dell'iscrizione; §5.6.2, §5.6.3 e l'«Analisi critica» del §5.6.5, superati, vanno
  nell'archivio. ✅ accettato.
- **C2 — il lavoro di documentazione del 2026-12-03 si committa prima della costruzione**, così il diff del giro
  resta leggibile. ✅ accettato.

#### 5.11.4 Le guide (`scripts/guide_coinvolte.py`, 2026-12-03)

Sugli oggetti nuovi del punto (`profili_accesso_bindings`, `fn_crea_veste_portale`, `soggetti`), oltre a quelle dei
§5.8.2 e §5.10.4: 11 guide e una nota.

| Guida o nota | Esito |
| --- | --- |
| [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md) §«L'identificativo fiscale, una volta scritto, non si cambia» | **indietro**, già dichiarata con D-P8; con D-P12 si aggiunge chi corregge dentro la finestra (tutte le aziende del soggetto) e chi verifica |
| [risorse-umane-e-accessi](../../guide/risorse-umane-e-accessi.md) | **indietro al giro**, già dichiarata (§5.10.4); con A1 la tabella dei verbi dice che `fn_crea_veste_portale` controlla il permesso |
| [architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md) | contraddetta, come già al §5.10.4 |
| [architettura-permessi-e-autorizzazioni](../../guide/architettura-permessi-e-autorizzazioni.md) | **indietro al giro**, già dichiarata (§5.10.4); con A3 i bindings rifiutano i valori ritirati |
| `_ultimo-super-admin` | coerente: il guard guarda i bindings di profilo `SUPER_ADMIN`, che il ritiro dei tipi esterni non tocca |
| `automazione-db`, `generazione-cliente`, `gestione-dei-contatti`, `gestione-delle-istanze-utility`, `gestione-pratiche`, `messaggi-audit`, `pgtap-come-si-scrive-un-test` | coerenti: nominano gli stessi oggetti con regole che il punto non cambia (per `generazione-cliente` e `gestione-dei-contatti` gli esiti del §5.8.2 restano) |

#### 5.11.5 Decisioni per Tid

| # | Domanda | Proposta |
| --- | --- | --- |
| D-VC-7 | `activate-shop` fra l'apply del giro e l'iscrizione: (a) si adegua nel giro (veste `CLIENTE` e conto sull'azienda della porta, senza operatore); (b) si dichiara spento fino all'iscrizione | **(b)**: non siamo in produzione, e (a) costruirebbe adesso, in piccolo, la nascita del cliente senza operatore che l'iscrizione progetta per intero. Il BE toglie la pagina o risponde «registrazione chiusa» ✅ **Tid, 2026-12-03: (b).** |
| D-VC-8 | La veste `CLIENTE` chiede che il soggetto abbia un conto con l'azienda della veste? | **Sì, con un controllo differito** alla fine della transazione (l'iscrizione crea conto e veste insieme). D-VC-4 cambia di conseguenza: un soggetto-ruolo senza conti non riceve una veste sull'azienda predefinita; la sua veste di oggi si cancella (dati di sviluppo). Il conto spostato nella finestra di correzione lascia la veste vecchia senza conti: il controllo guarda la nascita della veste, non il dopo; il caso si scrive come limite nella guida ✅ **Tid, 2026-12-03: sì.** |
| D-P10 | La fattura di un **privato** da verificare | **Si ferma come quella della partita IVA**: la stessa sede di D-P6, senza distinzione di natura. La ricevuta dello shop segue la risposta al punto 1 di D-P8. Altrimenti il limite si dichiara: il codice occupato da un estraneo, dopo la prima fattura, lo libera solo il SUPER_ADMIN ✅ **Tid, 2026-12-03: come proposto.** |
| D-P11 | R-2 sulla porta di X per un soggetto cliente solo di Y | **Il privato** si aggancia da sé, come in D-P2 (contatto e titolare coincidono); **la partita IVA** diventa `RICHIESTA` all'operatore di X: un contatto non prova il potere di aprire un rapporto per la società ✅ **Tid, 2026-12-03: come proposto.** |
| D-P12 | Chi verifica e chi corregge l'identificativo | **(c)**: la verifica un operatore con il soggetto in una delle sue aziende; la correzione nella finestra chi ha `TUTTO` e tutte le aziende del soggetto, altrimenti il SUPER_ADMIN ✅ **Tid, 2026-12-03: (c).** |

### 5.12 La seconda analisi critica prima del via (2026-12-03)

Rilettura del §5.10 corretto dal §5.11, fatta sul catalogo di dbdev e non sul testo del brief: i lettori di
`identita_digitali` (`pg_proc.prosrc`), le sue FK entranti, trigger e indici, le 34 policy della controparte
(`pg_policies`), `vw_accessi_altri`, `fn_stato_veste`, `fn_accendi_veste`, `fn_veste_di_riferimento`,
`fn_has_identita_attiva`, `fn_get_profili_accesso_applicabili`, la forma di `config.token_monouso`, il registro
`dbops.storico_scope_policy`, le tabelle col conto e la RLS spenta. `scripts/guide_coinvolte.py` sugli oggetti nuovi
della rilettura (`vw_accessi_altri`, `fn_stato_veste`, `fn_accendi_veste`, `token_monouso`, `fn_crea_veste_portale`):
le tre guide già nei §5.10.4 e §5.11.4, esiti alla fine.

**Verificato e coerente.** Le 34 policy sono 22 del cliente, 10 dello shop e 2 del fornitore, come scritto, e ogni
riga del cliente arriva a un conto (le note solo per `FATTURA` e `ORDINE_VENDITA`: le altre famiglie oggi il cliente
non le vede, `ELSE false`). Le vesti esterne non portano profili personali (`E_PROFILO_PERSONALE_SOLO_OPERATORE`),
quindi i permessi del cliente vengono solo dal preset per tipo: la fusione in `CLIENTE_STANDARD` non li mescola fra
aziende. La credenziale la toccano solo verbi del SUPER_ADMIN (`fn_blocca_credenziale`, `fn_sblocca_credenziale`,
`fn_elimina_credenziale`, il secondo fattore) o della persona stessa: «una credenziale per persona, più vesti» regge
senza un'azienda. Il cambio di tipo di una veste revocata e la sua cancellazione passano al proprietario della
tabella (`trgfn_identita_digitali_guard_revoca`): il changeSet di D-VC-4 li può fare.

| # | Problema | Proposta | Stato |
| --- | --- | --- | --- |
| E-1 | **D-VC-5 chiude il gesto, non la lettura.** `identita_digitali` non ha la RLS, e il registro dello storico lo dice («nessun perimetro da congelare; quando entrerà in RLS il modo andrà dichiarato»). `vw_accessi_altri` è una riga per credenziale con le vesti di **tutte** le aziende, e lo stato della credenziale è il migliore fra tutte (Mario acceso su Y è «attivo» anche per X). La scheda accessi del cliente legge la tabella. Dopo il giro l'operatore di X non revoca la veste su Y, ma la vede, col suo stato e la scadenza dell'invito: contro il motivo di D-VA-1, «ciascuno risponde dei dati dei suoi clienti» | **D-VC-9** | ✅ (a), Tid 2026-12-03 |
| E-2 | **La regola «quali vesti apre questa porta» finirebbe nel BE.** Il §5.10.5 chiede al BE di offrire al login le vesti `CLIENTE` dell'azienda della porta, ma il DB non ha una funzione che le dica: `fn_has_identita_attiva` e `fn_veste_di_riferimento` vanno per credenziale e tipo, senza azienda. La tabella delle porte, in questo giro, avrebbe come solo lettore il BE | Un building block del DB, `script.fn_vesti_della_porta(auth_user_id, indirizzo)`: risolve l'azienda dalla porta (A4) e rende le vesti utilizzabili di quell'azienda. Il login «per chi» e il controllo della veste scelta lo chiamano; il BE non filtra da sé. `fn_has_identita_attiva(…, 'CLIENTE')` resta «ha una veste cliente da qualche parte» e lo si scrive | ✅ accettato, Tid 2026-12-03 |
| E-3 | **A1 senza una madre.** A1 mette il guard dell'operatore dentro `fn_crea_veste_portale`. Ma una veste nasce anche **senza operatore**: la conferma dell'iscrizione (anonima, D-IS-3) e `fn_provisiona_dati_di_sviluppo`. Col guard nell'unica funzione, il giro dell'iscrizione dovrebbe riscriverla subito dopo: due giri sulla stessa funzione, a pochi giorni | Nello stesso giro, la forma di D-QBE3 (b) per la credenziale: una **madre** della veste, senza `EXECUTE` per l'app e senza guard (controlla gli argomenti; D-VC-8 sta nel suo trigger), e il **verbo dell'invito** `SECURITY DEFINER` che chiama il guard e poi la madre. La conferma dell'iscrizione e i dati di sviluppo chiameranno la madre | ✅ accettato, Tid 2026-12-03 |
| E-4 | **Una garanzia ritirata non censita: il token dell'invito punta alla veste nel JSON.** `token_monouso.meta` porta `identita_id` e `ruolo_applicativo` (tipi `ATTIVAZIONE_PORTALE_CROSS`, `ATTIVAZIONE_SHOP_CROSS`), senza FK. Lo leggono `fn_stato_veste` (l'invito pendente) e il BE, che passa il tipo a `fn_accendi_veste(…, p_vesti)`. Con D-VC-4 una veste fusa scompare e il suo token pendente punta al nulla; con D-VC-1 un token che dice `SHOP_CUSTOMER`, passato come filtro, fa rendere `false` a `fn_accendi_veste`: l'invito non si accetta più | **GR-7** nel §5.10.3: «il token dell'invito punta a una veste che esiste, del tipo scritto nel token». Il changeSet di D-VC-4 porta i token della veste fusa sulla superstite e il tipo a `CLIENTE`, oppure li segna usati (dati di sviluppo; si sceglie in costruzione). Alla richiesta BE/FE: i due tipi di token e chi legge `meta.ruolo_applicativo`. Il legame nel JSON lo chiude D-P4, nel giro dell'iscrizione: `identita_id` diventa una colonna con la FK | ✅ accettato, Tid 2026-12-03 |
| E-5 | **Il censimento dei tipi conta chi li scrive, non chi li riceve.** Le dieci funzioni del §5.10.1 nominano i tipi nel corpo; `fn_accendi_veste`, `fn_has_identita_attiva`, `fn_veste_di_riferimento`, `fn_get_profili_accesso_applicabili` li ricevono dal chiamante, che è il BE | Lato DB non cambiano. La richiesta al BE/FE (§5.10.5) nomina le quattro funzioni: ogni chiamata che passa un tipo di veste del cliente passa `CLIENTE` | ✅ accettato, Tid 2026-12-03 |
| E-6 | **Il fornitore sulla porta di un'azienda.** D-VC-2 lascia la veste del fornitore senza azienda, mentre la porta diventa per azienda: il giro non dice quali vesti del fornitore la porta offre | `fn_vesti_della_porta` (E-2) rende anche le vesti `FORNITORE_PORTALE`, senza filtro d'azienda, come limite dichiarato di D-VC-2 fino al §4.1 di `analisi-simmetria-acquisti-vendite` | ✅ accettato, Tid 2026-12-03 |
| E-7 | **D-P12 parla delle «aziende» di un operatore, che il modello non ammette.** `config.user_emittenti_fiscali` ha `UNIQUE (auth_user_id)`: un operatore lavora per un'azienda sola, il SUPER_ADMIN passa da `fn_is_super_admin`. D-P12 (c) resta giusta, ma il guard va scritto sul modello vero | Il testo di D-P12 nella costruzione: la verifica la fa un operatore la cui azienda ha un conto del soggetto; la correzione nella finestra la fa l'operatore col `TUTTO` solo se **tutti** i conti del soggetto sono della sua azienda, altrimenti il SUPER_ADMIN. Il controllo d'azienda è quello canonico dello scope emittente, come in D-VC-5 | ✅ accettato, Tid 2026-12-03 |

**Fuori dal giro, segnalato a Tid.** Le tabelle col conto che l'app legge con la RLS spenta sono tre:
`emittenti_fiscali_billing_account` e `resellers_billing_account` (legami), e `pagamenti.sepa_mandati`, che porta
`iban_snapshot` e `intestatario_snapshot`. Il perimetro del cliente per azienda (D-VC-3) vale sulle tabelle con la RLS:
quella dei mandati, oggi, la leggerebbe qualunque sessione dell'app, di cliente o di operatore di qualunque azienda. È
già un «pezzo di modello orfano» in `brief-incassi-riconciliazione-rate-promemoria` §3.5: non entra in questo giro.

**D-VC-9 (Tid):** chi vede le vesti `CLIENTE` di un'azienda?

| Strada | Che cosa è | Contro |
| --- | --- | --- |
| **(a) La RLS dello scope emittente sulle vesti `CLIENTE`** | l'operatore vede le vesti della sua azienda; `OPERATORE` e `API_CLIENT` restano visibili come oggi; il SUPER_ADMIN tutto. `vw_accessi_altri` mostra solo le vesti visibili, e lo stato della credenziale si calcola su quelle; la riga del registro dello storico dichiara il modo, sulla colonna dell'azienda | una tabella in più nella RLS, e la vista per credenziale che cambia forma per chi non è SUPER_ADMIN |
| **(b) Limite dichiarato** | la lettura resta aperta, solo il gesto è per azienda | X vede gli accessi che Y ha concesso ai suoi clienti |

**Proposta: (a).** Il motivo, sul modello: con D-VA-1 la veste è un accesso concesso da un'azienda, cioè un dato
dell'azienda come il conto, e il conto è già nel perimetro dell'operatore. La riga del registro dello storico è stata
scritta proprio per questo momento. ✅ **Tid, 2026-12-03: (a).** Le garanzie che ritira sono la GR-8 del §5.10.3.

✅ **Tid, 2026-12-03: E-2 … E-7 come proposto.** Entrano nel §5.10.2 (la nota in testa) e, per E-7, nella costruzione
dell'iscrizione (D-P12); E-5 nella richiesta al BE/FE.

**Le guide** (`scripts/guide_coinvolte.py`, 2026-12-03): `risorse-umane-e-accessi` (**indietro al giro**, già
dichiarata; in più con E-1 la lista «Altri accessi» per azienda, con E-4 l'invito pendente), `architettura-multi-face-auth`
(contraddetta, già dichiarata; con E-2 il login per porta passa da una funzione del DB),
`architettura-permessi-e-autorizzazioni` (**indietro al giro**, già dichiarata; con E-1 la veste entra nello scope
emittente).

### Giri successivi — l'ordine (riscritto il 2026-12-03, dopo D-P3)

⚠️ Prende il posto della lista «Giri 3-6» del 2026-11-25: S64 (giro 3) e l'indice per credenziale e soggetto (giro 4)
sono chiusi e nell'archivio; l'iscrizione aspettava l'emittente, deciso il 2026-11-28 (§5.6.4).

1. **La veste cliente per azienda** (D-VA-1 a, D-P3; analizzato e deciso, §5.10, corretto dai §5.11.1 e §5.12): l'azienda sulla veste, le vesti sotto la RLS dello scope emittente, con indici e segno della revoca per
   credenziale, soggetto e azienda; la fusione in `CLIENTE` (D-M4); il ritiro dei rami shop delle policy, con la
   sezione «Garanzie ritirate»; le policy della controparte riscritte una volta. La ricevuta aspetta D-M6. Prima di
   aprire l'iscrizione.
2. **L'iscrizione da sé**, coi verbi del §5.6.5 corretti dal §5.8 e dal §5.11.2 (D-P1 … D-P12), D-QBE3 (b) e la finestra di
   correzione dell'identificativo (D-P8).
3. **Il ritiro di `activate-shop`** e la chiusura dell'`INSERT` dell'app.
4. **S-T5-a**, nel giro che Tid sceglie (§5.7).

---
{% include-markdown "signature-core.md" %}
