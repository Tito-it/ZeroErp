# Brief DB — Il secondo fattore obbligatorio per chi entra per un'azienda (D-M5)

## ⏭️ Chi riparte — aggiornato al 2026-12-18

**Riparte: nessuno. ✅ Chiuso e archiviato il 2026-12-18** su richiesta di Tid. Il collaudo a video (passo 7) non si fa
più qui: è il §4-bis del copione
[collaudo-in-app-accessi-clienti-invito-e-porta](../../work-in-progress/collaudo-in-app-accessi-clienti-invito-e-porta.md),
da eseguire insieme al resto dell'area clienti. Il lavoro DB è applicato dal 2026-12-17 (§12, §13), D-SF-8
(`20261217-33`) il 2026-12-18 (§15.3). Il passo 6 del team BE/FE è fatto il 2026-12-17 (§14), il 5b il 2026-12-18 (§15),
il 5d (R-BE-6) il 2026-12-18 senza modifiche al codice (§15.4). Le suite intere alla chiusura: al §16.

⚠️ Fino al 2026-12-15 qui c'era «prima il DB, poi il team BE/FE»: l'analisi critica (§8) ha trovato che un motivo
sconosciuto al FE mostra a video la chiave di traduzione, e che due test Django diventano rossi.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ~~Tid~~ | ~~D-SF-1 … D-SF-4~~ ✅ 2026-12-14; ~~D-SF-5, D-SF-6~~ ✅ 2026-12-15 | §4 | — |
| 2 ✅ | ~~sessione DB~~ 2026-12-17, esito al §12 | Gli utenti di prova del portale (R-DB-1, §10); la spiegazione dell'errore del cancello (R-DB-2, §11); il building block «è un privato», il terzo motivo in `script.fn_totp_obbligatorio`, l'iscrizione sul building block, i pgTAP, la doc manuale e le guide | §5, §12 | — |
| 3 | ~~team BE/FE~~ | ~~La frase del motivo nuovo, il censimento dei lettori, i test Django~~ ✅ 2026-12-16 | §6, R-BE-1, R-BE-2, R-BE-4; esito al §10 | — |
| 4 ✅ | ~~`/verifica-db`~~ 2026-12-17 | La verifica del giro, in una sessione nuova | §13 | 2 |
| 5a ✅ | ~~Tid~~ 2026-12-17 | Apply, pgTAP verdi, doc rigenerata, commit | §12, §13 | 3, 4 |
| 5b ✅ | ~~Tid~~ 2026-12-18, esito al §15 | Il provisioning degli utenti di prova, poi i due `EXPLAIN` (il cancello da proprietario, la lista «Altri accessi» come `zeroerp_app`) | §5.2, §15 | 5a |
| 5c ✅ | ~~Tid~~ | D-SF-8: ~~l'apply di `20261217-33`, il pgTAP `anagrafiche/test-accessi-altri-costo-sulla-pagina-v1` (14) come app, la doc rigenerata, il commit~~ ✅ 2026-12-18 | §15.3 | 5b |
| 5d ✅ | ~~team BE/FE~~ 2026-12-18, esito al §15.4 | ~~R-BE-6: i lettori di `vw_accessi_altri` che leggono una credenziale sola~~: nessuno | §15.4 | 5c |
| 6 ✅ | ~~team BE/FE~~ 2026-12-17 | La prova con una chiamata vera, la doc dell'API, `error_policies_generated.py` rigenerato | §14 | 5a |
| 7 ➡️ | Tid | ~~Collaudo a video: un cliente di un'azienda senza telefono configurato entra dalla porta (`dev.portale2`)~~: spostato il 2026-12-18 nel copione dell'area clienti, §4-bis | copione | 6 |
| 8 ✅ | ~~sessione DB~~ 2026-12-18, dalla sessione BE/FE su richiesta di Tid | ~~Archiviazione, con la suite pgTAP intera; il piano OAuth (§B.0.3) e l'analisi dell'area clienti (D-M5) si aggiornano~~ | §16 | 5c, 5d |

**Decise da Tid:** D-SF-1 … D-SF-4 il 2026-12-14, D-SF-5 e D-SF-6 il 2026-12-15 (§4).
**Decisioni aperte di Tid:** nessuna. D-SF-8 decisa il 2026-12-18: si cura, nella forma A (§15.3). D-SF-7, gli utenti di prova del portale, decisa il 2026-12-16 (§4; il lavoro è R-DB-1, §10).
**Da committare:** niente. Il giro D-SF-8 (`20261217-33`, il pgTAP del costo, il manuale e la doc di
`vw_accessi_altri`, linee-guida-sql §13.2, questo brief) è committato il 2026-12-18 su `dev/db-tid`, con la riga del
cantiere in `PROJECT_CONTEXT.md`; resta da portare in `main` con la PR. Il passo 6 (§14) è committato su `dev/backend-tid`; resta da portare in `main` con la PR. L'esito di R-BE-6 (§15.4,
solo questo brief) e l'archiviazione (§16: questo brief, il copione del collaudo, l'analisi dell'area clienti, il piano
OAuth, `PROJECT_CONTEXT.md`) sono da committare su `dev/backend-tid`.

> **Chi scrive:** sessione BE/FE (`dev/backend-tid`), 2026-12-14, su richiesta di Tid, dopo la verifica dello stato
> reale di [analisi-modello-area-clienti](../../work-in-progress/analisi-modello-area-clienti.md). **A chi:** Tid, team DB; poi il team BE/FE.
> **Origine:** D-M5 (Tid, 2026-11-25, analisi §7): *«il secondo fattore è obbligatorio per chi entra per
> un'azienda; è della credenziale, quindi chi ha anche una veste aziendale lo usa sempre»*. Il brief DB unico
> ([brief-db-accessi-area-clienti](brief-db-accessi-area-clienti.md)) e quello dei residui
> ([brief-db-accessi-area-clienti-residui](brief-db-accessi-area-clienti-residui.md)) sono stati
> archiviati senza costruirla, e nessuno dei due la nomina.
> **Brief vicini verificati:**
>
> - [piano-autenticazione-provider-esterni-oauth](../../work-in-progress/piano-autenticazione-provider-esterni-oauth.md) §B.0.3 e «Tutti e due
>   sono della credenziale» (§B): dal 2026-12-14 dicono che D-M5 è decisa ma non ancora costruita, e rimandano qui. Si
>   aggiornano quando questo brief chiude;
> - D-M9 (b), il secondo fattore *proposto con forza* al privato: è lavoro FE/BE, non entra qui; questo brief non lo
>   rende obbligatorio per i privati, ed è il vincolo che decide la forma del §3.
>
> **Guide verificate** (`scripts/guide_coinvolte.py`, rilanciato il 2026-12-15 con `script.fn_totp_obbligatorio
> script.fn_veste_utilizzabile config.profili_accesso config.credenziali config.tipi_soggetto_dettaglio
> anagrafiche.identita_digitali anagrafiche.soggetti anagrafiche.vw_accessi_altri
> anagrafiche.fn_esito_conferma_iscrizione`): esiti al §7.

---

## 1. Il problema

`script.fn_totp_obbligatorio(auth_user_id)` è la **risposta unica** alla domanda *«questa persona deve usare il secondo
fattore, e perché?»*. La leggono il login di ogni porta, il cancello degli obblighi del BE
(`E_TOTP_CONFIGURAZIONE_RICHIESTA`), la pagina «Sicurezza dell'accesso» e la colonna
`secondo_fattore_obbligatorio` di `anagrafiche.vw_accessi_altri`.

Oggi conosce due motivi:

| Motivo | Fonte |
| --- | --- |
| `CREDENZIALE` | `config.credenziali.totp_obbligatorio`, acceso dal SUPER_ADMIN |
| `PROFILO` | un profilo applicabile in qualunque veste con `richiede_secondo_fattore`, o il SUPER_ADMIN |

D-M5 non c'è: un cliente che entra dalla porta per la sua S.r.l., senza telefono configurato, entra con la sola
password. Fatto datato (2026-12-14): il solo profilo cliente del seed, `CLIENTE_STANDARD`, ha
`richiede_secondo_fattore = false`.

## 2. Perché non basta il profilo

La strada che sembra più corta, accendere `richiede_secondo_fattore` sul profilo `CLIENTE_STANDARD`, **contraddice il
modello**. Dal 2026-12-03 la veste cliente è **una sola**, `CLIENTE`, per il privato e per l'azienda (M-3, D-M4): il
profilo non distingue chi è il soggetto. Acceso sul profilo, l'obbligo cadrebbe anche sul privato, contro D-M9 (b)
(«proposto con forza ma non imposto»).

Che cosa decide l'obbligo è **il soggetto della veste**, non la veste né il profilo: è la stessa regola di M-3 («che
cosa si vede lo decide il soggetto»).

## 3. Il modello proposto

Un **terzo motivo** in `script.fn_totp_obbligatorio`, dopo i due di oggi:

| Ordine | Motivo | Quando |
| --- | --- | --- |
| 1 | `CREDENZIALE` | come oggi |
| 2 | `PROFILO` | come oggi |
| 3 | `SOGGETTO` (D-SF-4) | la credenziale ha almeno una veste `CLIENTE` o `FORNITORE_PORTALE` (D-SF-2) **utilizzabile** (D-SF-3) su un soggetto che **non è un privato** (D-SF-6), ditta individuale compresa (D-SF-1), o senza natura (D-SF-5) |

Le regole che non cambiano:

- è della **credenziale**: chi ha una veste aziendale lo usa entrando da qualunque porta e per qualunque soggetto,
  anche quando sceglie «per chi» il proprio conto privato (D-M5: «chi ha anche una veste aziendale lo usa sempre»);
- la risposta resta **una riga**, `ROWS 1` compreso (il presidio `script/test-rows-una-riga-token-e-totp-v1`);
- resta `SECURITY DEFINER` del proprietario: al login non c'è contesto, e la risposta non deve dipendere dalla RLS di
  chi la chiede; per questo legge `anagrafiche.identita_digitali` e `anagrafiche.soggetti` senza passare dalle
  policy, e il soggetto non esce dalla funzione (esce solo il motivo);
- se valgono più motivi vince il primo dell'ordine, come oggi fra `CREDENZIALE` e `PROFILO`;
- l'obbligo **segue il soggetto**, come oggi segue i profili: la veste aziendale revocata o scaduta lo toglie, la
  natura del soggetto cambiata (privato → ditta individuale) lo accende. Il dispositivo configurato resta.

### 3.1 Che cosa è «un privato» (D-SF-6)

Il privato è la natura che è **persona fisica** e per cui la partita IVA **non si applica**: in
`config.tipi_soggetto_dettaglio`, `tipo_soggetto_id = 'PF'` **e** `formato_piva = 'NON_APPLICABILE'`.

- **Servono tutte e due le condizioni.** I CHECK della tabella ammettono un ente o una persona giuridica con
  `formato_piva = 'NON_APPLICABILE'` (basta `dati_societari_policy = 'NONE'` e `piva_obbligatoria = false`): un
  condominio, un'associazione col solo codice fiscale. Non sono privati, e con la sola `formato_piva` lo
  sembrerebbero.
- **La regola si scrive sulla natura**, non sul valore di `soggetti.partita_iva`: il dato può mancare su un soggetto
  che la partita IVA la deve avere (R-3, «da completare»), e il secondo fattore deve valere da subito. Ogni regola
  del soggetto legge un campo della natura (manuale di `anagrafiche.soggetti`).
- **Natura e stato del soggetto sono indipendenti** nel modello: un soggetto estero usa le stesse nature, quindi la
  regola non vale solo per l'Italia.

⚠️ Fino al 2026-12-15 qui la regola era la sola `formato_piva`, e si leggeva che l'iscrizione «non risulta che separi
il privato»: sbagliato (§8).

**Una definizione sola (regola del 2).** Il privato lo separa già `anagrafiche.fn_esito_conferma_iscrizione`, con
un'altra regola: `PF` e `soggetti.partita_iva` vuota. Nasce quindi un building block, che riceve la **natura** e
risponde sì o no; nome proposto: `anagrafiche.fn_natura_e_privato(p_tipo_soggetto_dettaglio_id)`. Lo usano:

| Lettore | Come |
| --- | --- |
| `script.fn_totp_obbligatorio` | obbligo se la natura **non** è un privato |
| `anagrafiche.fn_esito_conferma_iscrizione` | `RICHIESTA` / `PARTITA_IVA` se la natura non è un privato, **oppure** se `partita_iva` è scritta |

- **L'iscrizione tiene il controllo sulla partita IVA scritta**: è una regola sua, non una seconda definizione di
  privato. Un soggetto di natura privato con una partita IVA scritta va all'operatore anche dopo (`_iscrizione`;
  `test-iscrizione-v1`, test 31). Senza quel controllo si aggancerebbe da solo.
- **Che cosa cambia nell'iscrizione**: un caso solo. Una ditta individuale **senza** la partita IVA scritta oggi si
  aggancia da sola; dopo, va all'operatore. Confermato da Tid con D-SF-6.
- **Non è una copia**, e resta com'è, `anagrafiche.fn_check_cambio_natura_soggetto`: confronta `formato_piva` fra la
  natura vecchia e la nuova per dire se cambia l'identità fiscale, un'altra domanda.

### 3.2 I casi limite

- **Il soggetto senza natura** (D-SF-5): la colonna ammette il NULL, e il manuale di `soggetti` dice che la natura può
  mancare. **L'obbligo c'è**: in un controllo d'accesso il dato che manca chiude, non apre. Il building block risponde
  `false` (non `NULL`) a una natura assente. ⛔ Una `JOIN` interna sulla natura farebbe sparire la riga, e con lei
  l'obbligo, senza errore. L'iscrizione si comporta già così: senza natura risponde `PARTITA_IVA`.
- **L'operatore con una veste esterna aziendale ha l'obbligo anche nel gestionale.** Per esempio, un dipendente che è
  anche cliente con la sua ditta individuale. È D-M5 applicata alla lettera: il secondo fattore è della credenziale.
  L'operatore **senza** vesti esterne non cambia: il suo obbligo viene dai profili. La sua veste `OPERATORE` non conta
  mai per il terzo motivo.
- **Le credenziali di sistema non arrivano al terzo motivo.** Non possono avere vesti `CLIENTE` o
  `FORNITORE_PORTALE`: `anagrafiche.trgfn_identita_digitali_guard_natura_credenziale` rifiuta vesti di persona e di
  macchina sulla stessa credenziale. Non serve un controllo in più.

### 3.3 Le conseguenze, dichiarate

- **L'obbligo vale dalla prima richiesta dopo l'apply, non dal primo login.** Il cancello del BE legge la funzione a
  ogni richiesta: un cliente aziendale già collegato e senza telefono riceve 403 `E_TOTP_CONFIGURAZIONE_RICHIESTA`
  alla richiesta successiva. Il FE lo porta alla pagina «Sicurezza dell'accesso» anche a sessione aperta.
- **Il telefono perso.** Chi ha perso il telefono ma ha i codici di recupero entra con quelli. Senza nemmeno i codici,
  dall'applicazione lo sblocca solo un SUPER_ADMIN (`script.fn_totp_disabilita_device`). Con l'obbligo esteso ai
  clienti e ai fornitori aziendali questa diventa assistenza ordinaria. Qui la regola non cambia.

## 4. Le decisioni di Tid

| # | Domanda | Proposta ed esito |
| --- | --- | --- |
| D-SF-1 | Chi è «un'azienda» per D-M5? | **Ogni soggetto il cui tipo non è un privato** (§3.1), quindi anche la **ditta individuale**: ha una partita IVA, compra per l'attività e riceve la fattura (M-2). Alternativa: solo le persone giuridiche e gli enti (`natura_soggetto` PG/ENTE), lasciando la ditta individuale fra i privati. ✅ **Tid, 2026-12-14: come proposto** |
| D-SF-2 | Su quali vesti? | **`CLIENTE` e `FORNITORE_PORTALE`**: D-M5 dice «chi entra per un'azienda», e D-M8 ha già portato la porta dei fornitori sulla stessa generalizzazione. Alternativa: solo `CLIENTE`, come dice la lettera dell'analisi. ✅ **Tid, 2026-12-14: come proposto** |
| D-SF-3 | Quali vesti contano? | **Le utilizzabili oggi** (`script.fn_veste_utilizzabile`): la stessa regola della credenziale accesa (`_sincronizzazione-accesso`). Una veste in invito (`PENDING`) non obbliga: l'obbligo nasce quando la veste apre la porta, e il primo login dopo l'attivazione porta alla configurazione del telefono. Alternativa: anche le vesti accese non ancora utilizzabili. ✅ **Tid, 2026-12-14: come proposto** |
| D-SF-4 | Il nome del motivo | **`SOGGETTO`**: dice da dove viene l'obbligo come gli altri due (la credenziale, il profilo, il soggetto). Alternativa: `AZIENDA`. ✅ **Tid, 2026-12-14: come proposto** |
| D-SF-5 | Un soggetto **senza natura** ha l'obbligo? | **Sì**: in un controllo d'accesso il dato che manca chiude, non apre (§3.2). ✅ **Tid, 2026-12-15: come proposto** |
| D-SF-6 | La definizione unica di «privato» | **Persona fisica e partita IVA non applicabile, sulla natura** (§3.1), in un building block usato anche dall'iscrizione. Nell'iscrizione la ditta individuale senza la partita IVA scritta passa all'operatore invece di agganciarsi da sola. ✅ **Tid, 2026-12-15: come proposto** |
| D-SF-7 | Gli utenti di prova del portale, oggi tutti su società | **Metà e metà**: `dev.portale1` e `dev.multiveste` passano su clienti privati (entrano con la sola password), `dev.portale2` e `dev.fornitore` restano su società (§10, R-DB-1). ✅ **Tid, 2026-12-16: come proposto** |

**L'obbligo resta fisso** (Tid, 2026-12-16: «per ora lasciamo come è»): per chi entra per un'azienda non c'è
un'impostazione che lo spegne. Valutata e non scelta: una scelta per ogni azienda che usa il gestionale.

## 5. Il lavoro DB

### 5.1 Le funzioni

In quest'ordine:

1. il **building block** del privato (§3.1), nuovo: riceve la natura, risponde sempre `true` o `false`;
2. `CREATE OR REPLACE` di `anagrafiche.fn_esito_conferma_iscrizione`: il building block al posto del confronto con
   `'PF'` nell'ultimo controllo, la condizione sulla partita IVA scritta resta. La copia si ritira **in questo giro**;
3. `CREATE OR REPLACE` di `script.fn_totp_obbligatorio(integer)`: il terzo ramo dopo `PROFILO`, la firma e il
   risultato invariati.

Nel terzo, ⛔ `ROWS 1` va **ripetuto** nel `CREATE OR REPLACE` (linee-guida-sql §13.7): senza, torna a 1000 in
silenzio. Il `COMMENT` dice il terzo motivo e l'ordine, e si riscrive al presente: quello di oggi cita un brief.

### 5.2 Il costo

I lettori sono due, e si misurano tutti e due:

- **il cancello degli obblighi**, il più frequente: `AuthRepository.get_fatti_obblighi` chiama la funzione a **ogni
  richiesta** col Bearer, operatori compresi. Chi non ha obblighi percorre tutti e tre i rami. `EXPLAIN (ANALYZE)`
  della chiamata per un operatore senza obblighi e per un cliente privato;
- **la lista «Altri accessi»**, qui sotto.

`anagrafiche.vw_accessi_altri` chiama la funzione in una sottoquery scalare per riga (R-P26-2 del brief archiviato:
si calcola per le sole righe della pagina, per tutte se la lista filtra o ordina su `secondo_fattore_obbligatorio`). Il
terzo ramo aggiunge una lettura per riga: si misura anche questa con `EXPLAIN (ANALYZE)` sul DB vero, coi due casi
del presidio `anagrafiche/test-accessi-altri-costo-sulla-pagina-v1` (la pagina e il filtro sull'obbligo). La misura serve a trovare
un difetto, non a scegliere la regola: se il costo è un problema, si cerca la forma del ramo, la regola resta.

### 5.3 I test

Si estende `db/pgtap/config/test-totp-obbligo-v1.sql` (oggi plan 15), costruendo i soggetti con i builder pgTAP
(`dbops.fn_pgtap_crea_cliente` e il builder del soggetto estero di R-RS-1):

1. una veste `CLIENTE` utilizzabile su un privato: `(false, NULL)`;
2. una veste `CLIENTE` utilizzabile su una società: `(true, SOGGETTO)`;
3. la ditta individuale: `(true, SOGGETTO)` (D-SF-1);
4. `FORNITORE_PORTALE` su una società: `(true, SOGGETTO)` (D-SF-2);
5. la stessa credenziale con una veste sul privato e una sulla società: `(true, SOGGETTO)` (l'obbligo è della
   credenziale);
6. la veste aziendale revocata, e quella in invito non ancora utilizzabile: l'obbligo cade, o non nasce (D-SF-3);
7. `CREDENZIALE` e `PROFILO` vincono su `SOGGETTO`;
8. un soggetto estero privato e uno estero con partita IVA (la regola sta sul tipo, non sull'Italia);
9. il cambio di natura del soggetto (privato → ditta individuale) accende l'obbligo;
10. l'operatore senza vesti esterne e la credenziale di sistema: nessun cambiamento;
11. l'operatore con una veste `CLIENTE` sulla sua ditta individuale: `(true, SOGGETTO)` (§3.2);
12. un soggetto senza natura: `(true, SOGGETTO)` (D-SF-5);
13. un ente con `formato_piva = 'NON_APPLICABILE'`: `(true, SOGGETTO)` (D-SF-6). La natura si costruisce nel test: il
    seed non ne ha una così.

**L'iscrizione** (`anagrafiche/test-iscrizione-v1`): si aggiunge la ditta individuale senza la partita IVA scritta, che
va in `RICHIESTA` / `PARTITA_IVA`. Il test 31, il privato con la partita IVA scritta, deve restare verde **senza
modifiche**.

⚠️ **Un test esistente si aggiorna nello stesso giro**: `anagrafiche/test-accessi-altri-costo-sulla-pagina-v1`. I
builder `dbops.fn_pgtap_crea_cliente` e `dbops.fn_pgtap_crea_soggetto_pg` creano una **società**, quindi col terzo
motivo l'obbligo nasce anche dove il test non lo aspetta:

- il test 8 vuole l'obbligo solo su `u1`, e lo avranno anche `multi`, `u2`, `u3` e `u4`;
- il test 12 vuole che il filtro trovi la sola `u1`, e ne troverà cinque.

I due test devono distinguere ancora chi ha l'obbligo da chi non lo ha: le vesti che non lo devono avere si
costruiscono su un privato (`dbops.fn_pgtap_crea_soggetto_pf`). Cambiare solo il valore atteso toglierebbe il senso al
test 12.

Il presidio `script/test-rows-una-riga-token-e-totp-v1` deve restare verde dopo il `CREATE OR REPLACE`.

### 5.4 La doc

- il manuale [fn_totp_obbligatorio](../../../dbzero/script/manual/fn_totp_obbligatorio.md): le ragioni diventano tre, e
  la riga di storia;
- il manuale di [vw_accessi_altri](../../../dbzero/anagrafiche/manual/vw_accessi_altri.md), se l'`EXPLAIN` cambia ciò
  che dice del costo;
- il manuale del building block nuovo, quello di
  [fn_esito_conferma_iscrizione](../../../dbzero/anagrafiche/manual/fn_esito_conferma_iscrizione.md) e quello di
  [credenziali](../../../dbzero/config/manual/credenziali.md), che dice «una delle due ragioni»;
- il manuale di [fn_imposta_totp_obbligatorio](../../../dbzero/script/manual/fn_imposta_totp_obbligatorio.md): togliere
  l'obbligo non toglie quello che viene da un profilo, **né quello che viene dal soggetto**;
- le guide e le note del §7.

## 6. Richiesta al team BE/FE

Il BE non decide l'obbligo: lo legge (`secondo_fattore_repository.get_obbligo`, `auth_repository`, il cancello di
`cancello_obblighi.py`). Il motivo nuovo arriva da solo al cancello e alla pagina «Sicurezza dell'accesso».

| # | Quando | Che cosa | Dove |
| --- | --- | --- | --- |
| R-BE-1 ✅ | **prima** dell'apply | Il motivo `SOGGETTO` fra le costanti e la frase che lo spiega, in italiano e in inglese (es. «Lo richiede l'accesso per un'azienda.»). Anche il drawer dell'amministratore: oggi spiega solo `PROFILO`, e con `SOGGETTO` mostrerebbe l'interruttore spento su una persona obbligata, senza un perché | `frontend/src/core/constants.js` (`MOTIVO_OBBLIGO_SECONDO_FATTORE`), `frontend/src/locales/{it,en}.json` (`auth.secondo_fattore.motivo`, `amministrazione.secondo_fattore`), `frontend/src/amministrazione/components/CredenzialeSecondoFattore.vue` |
| R-BE-2 ✅ | **prima** dell'apply | Censire ogni lettore del motivo e dell'obbligo che conta su «i motivi sono due» o su «un cliente non ha l'obbligo» | BE e FE, a partire da `motivo`, `MOTIVO_OBBLIGO_SECONDO_FATTORE`, `get_obbligo`, `get_fatti_obblighi` |
| R-BE-3 ✅ | dopo l'apply | La prova con una **chiamata vera** dalla porta: login di un cliente di una società senza telefono → la configurazione obbligatoria; dopo, il login chiede il codice | test sul DB vero o collaudo |
| R-BE-4 ✅ | **prima** dell'apply | I test sul DB vero che entrano con una veste su una società e chiamano una rotta chiusa dal cancello: diventano 403. Trovati leggendo: `/core/me/sessioni/` nel primo, `/core/me/veste/` nel secondo. ⚠️ Dal 2026-12-16 (§9) se ne aggiungono due casi: i quattro 403 attesi di `test_me_veste_cliente_db`, che resterebbero **verdi per il motivo sbagliato** (il controllo deve leggere anche il codice d'errore), e `test_accessi_db`, che vuole il cliente di una società fra chi **non** ha l'obbligo. L'elenco non è chiuso. Il device confermato nel test, o un cliente privato, vale prima e dopo l'apply | `backend/apps/core/tests/db/test_me_veste_cliente_db.py`, `backend/apps/core/tests/db/test_login_credenziale_db.py`, `backend/apps/amm_software/tests/db/test_accessi_db.py` |
| R-BE-5 ✅ | dopo l'apply | La doc dell'API: «L'obbligo è della credenziale oppure di un profilo» diventa a tre fonti. Anche la riga di `obbligo/`: «un obbligo che viene da un profilo resta (`motivo = PROFILO`)» vale pure per `SOGGETTO` | `docs/it/backend/core/manual/api_secondo_fattore.md` |

**Chi cambia per primo: il BE/FE**, con R-BE-1, R-BE-2 e R-BE-4. Prima dell'apply sono innocui, perché il motivo nuovo
non arriva mai. Nell'ordine inverso la pagina «Sicurezza dell'accesso» mostrerebbe a video la chiave di traduzione
`auth.secondo_fattore.motivo.SOGGETTO`, perché la compone dal motivo senza un ripiego, e la CI si fermerebbe sui test
Django.

## 7. Le guide

| Guida / nota | Esito |
| --- | --- |
| [risorse-umane-e-accessi](../../../guide/risorse-umane-e-accessi.md) §«Secondo fattore di autenticazione» | **indietro**: «Obbligo = flag sulla credenziale oppure un profilo» e la tabella delle fonti; si aggiunge la terza fonte nello stesso giro |
| [architettura-multi-face-auth](../../../guide/architettura-multi-face-auth.md) §credenziale («Il secondo fattore è anch'esso della credenziale») | **indietro**: nomina credenziale e profilo; si aggiunge il soggetto. È la guida che l'analisi riscrive (riga 4): questo giro aggiorna solo la sua frase |
| [architettura-permessi-e-autorizzazioni](../../../guide/architettura-permessi-e-autorizzazioni.md) | coerente: tocca il dispositivo (`fn_guard_utente_stesso`), non l'obbligo |
| [contratto-guc-app](../../../guide/contratto-guc-app.md) | coerente: la funzione non legge le GUC |
| [soggetti-e-ruoli-anagrafici](../../../guide/soggetti-e-ruoli-anagrafici.md) | coerente, ed è la base: privato e azienda sono due soggetti |
| `pgtap-come-si-scrive-un-test`, `processi-pgagent-funzionali`, `storicizzazione-tabelle` | un oggetto in comune (`identita_digitali`), non toccato nella sua scrittura: coerenti |
| `_iscrizione` | **indietro**: «Il soggetto non è una persona fisica, o ha la partita IVA» diventa «Il soggetto non è un privato, o ha la partita IVA» (D-SF-6) |
| `_cambio-di-natura` | **indietro**: non dice che il cambio di natura accende o toglie l'obbligo del secondo fattore a chi ha una veste esterna su quel soggetto; si aggiunge |
| `_soggetto-acceso` | coerente: il soggetto spento rende la veste non utilizzabile, e l'obbligo cade con lei |
| `_soggetto-da-verificare` | coerente: il segno ferma i documenti fiscali, non l'accesso; l'obbligo legge la natura anche su un soggetto da verificare |
| `_dati-societari` | coerente: legge un altro campo della natura |
| `generazione-cliente`, `gestione-dei-contatti`, `gestione-delle-istanze-utility`, `gestione-pratiche`, `messaggi-audit` | coerenti (2026-12-17): cercate per parola chiave, non lette per intero. Nominano `anagrafiche.soggetti` solo come rimando, chiave esterna o esempio |
| `_sincronizzazione-accesso`, `_ultimo-super-admin` | coerenti: la regola «la credenziale è accesa se almeno una veste è utilizzabile» non cambia, e D-SF-3 la riusa |

`script.fn_totp_obbligatorio` non è citata da nessuna guida (esito di `guide_coinvolte.py`): la guida che la spiega
è `risorse-umane-e-accessi`, che ne descrive la regola senza nominarla. Si aggiunge il nome al suo «Vedi anche».

## 8. L'analisi critica del 2026-12-15

Fatta dalla sessione DB leggendo codice, doc e test, **senza eseguire niente**. Che cosa ha corretto:

| Che cosa diceva il brief | Che cosa è vero | Dove |
| --- | --- | --- |
| Il privato è `formato_piva = 'NON_APPLICABILE'`; ogni altro tipo ha una partita IVA | Vale per le righe del seed, non per il modello: i CHECK ammettono un ente senza partita IVA | §3.1, D-SF-6 |
| L'iscrizione non separa il privato | Lo separa, con una regola diversa | §3.1, §5.1 |
| Il soggetto senza natura: «oggi esiste?» | Non decide il dato di oggi: il modello lo ammette | §3.2, D-SF-5 |
| L'operatore non è toccato | Lo è, se ha anche una veste esterna aziendale | §3.2 |
| L'obbligo arriva al primo login | Arriva alla prima richiesta dopo l'apply | §3.3 |
| Il costo è quello della lista | Il lettore più frequente è il cancello, a ogni richiesta | §5.2 |
| Nessun test esistente cambia (non detto) | Uno pgTAP e almeno due Django | §5.3, §6 R-BE-4 |
| Prima il DB: un motivo sconosciuto è una frase vuota | A video compare la chiave di traduzione: prima il BE/FE | §6 |

## 9. La verifica prima di ripartire (2026-12-16)

Fatta dalla sessione BE/FE. **Niente è ancora iniziato**, né lato DB né lato BE/FE: `script.fn_totp_obbligatorio` su dbdev
ha due motivi e `ROWS 1`, il building block non esiste, il FE conosce i soli `CREDENZIALE` e `PROFILO`. I CHECK della
natura e la colonna che ammette il NULL sono come li descrivono §3.1 e §3.2. L'elenco di `guide_coinvolte.py` è quello
del §7.

**La prova di R-BE-4.** Il terzo motivo è stato simulato in memoria nel lettore `get_fatti_obblighi`, senza toccare il DB,
su `test_me_veste_cliente_db`, `test_login_credenziale_db`, `test_token_veste_db` e `test_revoca_veste_db` (45 test, verdi
senza la simulazione). Diventano rossi i due già previsti:
`test_il_cliente_non_apre_le_rotte_senza_area_dell_operatore` (su `/core/me/sessioni/`) e
`test_referente_di_due_clienti_sceglie_per_chi_entra`.

Due casi che la simulazione non può mostrare, trovati leggendo:

- nel primo dei due test, le quattro rotte chiuse al cliente controllano solo lo stato 403. Con l'obbligo il 403 lo dà il
  cancello, prima dei permessi: il test resterebbe verde senza provare più i permessi;
- `test_accessi_db`, `test_altri_accessi_ogni_filtro_e_ogni_ordinamento`: cerca il cliente col filtro
  `secondo_fattore_obbligatorio=False`, ma la sua veste è su una società. La lista legge la vista, non il lettore simulato.

## 10. Il lavoro BE/FE prima dell'apply (2026-12-16)

**R-BE-1.** `SOGGETTO` è fra le costanti, con la frase in italiano e in inglese. Il drawer dell'amministratore spiega
l'obbligo che viene dal soggetto, come già faceva per il profilo. Un test vuole una frase, in tutte e due le lingue, per
ogni motivo fra le costanti.

**R-BE-2, il censimento.**

| Lettore | Esito |
| --- | --- |
| `cancello_obblighi.py`, `AuthRepository.get_fatti_obblighi`, `obblighi_pendenti` di `/core/me/` | non ne dipende: legge se l'obbligo c'è, non il motivo |
| `SecondoFattoreService.stato` e la pagina «Sicurezza dell'accesso» | passano il motivo com'è; la frase c'è (R-BE-1) |
| `SecondoFattoreService.stato_per_admin` (`obbligo_sulla_credenziale`) | confronta il motivo con `CREDENZIALE`: resta giusto **perché `CREDENZIALE` vince sugli altri** (§3). ⛔ Se l'ordine cambiasse, l'interruttore apparirebbe spento su un obbligo acceso |
| `CredenzialeSecondoFattore.vue` | adeguato |
| filtro e colonna di «Altri accessi» | non ne dipende: legge il solo sì o no |
| guard del router e `api.js` (403 a sessione aperta) | non ne dipende: vale per ogni veste; la pagina è fuori dai namespace, quindi si apre anche dal portale. «Esci» porta al login unico, che ricorda la porta |
| `provision_utenti_sviluppo` | ⚠️ **ne dipende, e la sede è il DB** (R-DB-1, qui sotto) |

**R-BE-4.** I tre test usano un cliente **privato**. Il device confermato era l'alternativa, ma renderebbe il login a due
passi e il test del referente proverebbe altro. I quattro 403 di `test_me_veste_cliente_db` controllano anche il codice
(`E_PERMISSION_DENIED`, non quello del cancello). Nasce la fixture `crea_cliente_privato` in `db_e2e.py`, usata da
`crea_veste_cliente(privato=True)` e da `test_login_credenziale_db`.

Con la simulazione del §9, che ora guarda la natura del soggetto, i 45 test sono verdi. `test_accessi_db` è verde oggi; con
l'obbligo nuovo lo prova solo l'apply, perché legge la vista. Suite intera non lanciata.

**R-DB-1, richiesta alla sessione DB.** `anagrafiche.fn_provisiona_dati_di_sviluppo` mette gli utenti di prova del portale
su **società**, e per loro risponde `secondo_fattore = false`. Dopo l'apply avranno l'obbligo senza un telefono: al primo
accesso finiranno sulla pagina «Sicurezza dell'accesso», e `dev.multiveste` anche nel gestionale. Il command non può
configurarlo al posto loro: lo fa solo per chi ha una veste `OPERATORE` e il flag acceso.
**Deciso (D-SF-7):** i clienti di `dev.portale1` e `dev.multiveste` diventano privati, così entrano con la sola password;
`dev.portale2` e `dev.fornitore` restano su una società, e sono i casi pronti per R-BE-3 e per il collaudo. ⚠️ Vale per i soggetti nuovi: su
un'installazione già provvista la sessione DB dice come si riallineano quelli esistenti. Nello stesso giro si aggiornano
il pgTAP `test-fn-provisiona-dati-di-sviluppo-v1` e la tabella degli utenti in `comandi-utili-run-book.md`.

**Dopo l'apply:** R-BE-3 e R-BE-5, fatti il 2026-12-17 (§14).

## 11. La revisione del lavoro BE/FE (2026-12-16)

Fatta da un'altra sessione BE/FE (`/verifica`). Nessun difetto di comportamento nel lavoro del §10. La simulazione del §9,
riscritta da zero e allargata a tutti i test sul DB vero di `amm_software` e `portale`, dà 121 test verdi, come senza.
Aggiunto il test che mancava: con motivo `PROFILO` o `SOGGETTO`, `obbligo_sulla_credenziale` è falso.

**R-DB-2, richiesta alla sessione DB.** Un lettore che il censimento del §10 non aveva: il catalogo errori. Per
`E_TOTP_CONFIGURAZIONE_RICHIESTA`, la colonna `causa` di `messaggi_errore.csv` dice «lo ha deciso l'amministratore, o lo
richiede un profilo assegnato»: per chi entra per un'azienda è falso. Si aggiunge la terza fonte, e così nella descrizione
di `codici_errore.csv` («flag della credenziale o profilo che lo richiede»). Messaggio, classe e soluzione restano. Poi il
team BE/FE rigenera `error_policies_generated.py`, che riporta la descrizione in un commento.

## 12. Il lavoro DB (2026-12-17)

| Fatto | Che cosa | Dove |
| --- | --- | --- |
| [x] 2026-12-17 | Il building block `anagrafiche.fn_natura_e_privato` | `20_code/anagrafiche/20261217-27` |
| [x] 2026-12-17 | L'iscrizione sul building block; la copia della regola è ritirata | `20_code/anagrafiche/20261217-28` |
| [x] 2026-12-17 | Il terzo motivo `SOGGETTO`, `ROWS 1` ripetuto, `COMMENT` al presente | `20_code/script/20261217-29` |
| [x] 2026-12-17 | R-DB-1: gli utenti di prova del portale | `20_code/anagrafiche/20261217-30` |
| [x] 2026-12-17 | R-DB-2: la terza fonte in `causa` e nelle note | `messaggi_errore.csv`, `codici_errore.csv` |
| [x] 2026-12-17 | I pgTAP del §5.3 e quello del provisioning | qui sotto |
| [x] 2026-12-17 | Manuali, note, guide del §7, runbook §11 | §5.4, §7 |
| [x] 2026-12-17 | Apply, pgTAP verdi, doc rigenerata (Tid) | passo 5a |
| [x] 2026-12-18 | I due `EXPLAIN` del §5.2, il provisioning degli utenti di prova | passo 5b, §15 |
| [x] 2026-12-18 | D-SF-8: la lista prima delle colonne, il presidio, il manuale, linee-guida-sql §13.2 | `20_code/anagrafiche/20261217-33`, §15.3 |
| [x] 2026-12-18 | L'apply di `20261217-33`, il pgTAP come app (14 verdi), la doc rigenerata (Tid) | passo 5c |

**R-DB-1, come è stata risolta.** Due scelte non erano nel brief:

- **`dev.multiveste` è cliente con la sua stessa persona**, non con un altro privato. Sarebbero due persone fisiche sulla
  stessa credenziale, e il database lo rifiuta (`E_CREDENZIALE_ALTRA_PERSONA`). `dev.portale1` passa invece su una
  radice nuova, `DEV-PRIVATO-1`; le radici di prova diventano 21.
- **Su un'installazione già provvista si spostano le vesti, non la natura dei soggetti.** Una società non può diventare un
  privato (`E_CAMBIO_NATURA_ALTRA_MACRO_TIPOLOGIA`). Il rilancio del comando spegne, senza revocarle, le vesti sulle
  società 1 e 3, che restano senza utenti. Solo quelle su un soggetto di prova.

**Le prove**, tutte con `scripts/prova_changeset.py` sullo scratch, da proprietario:

| pgTAP | Senza i changeSet | Con |
| --- | --- | --- |
| `config/test-totp-obbligo-v1` (da 15 a 35) | si ferma al 16, la funzione nuova non c'è | 35 verdi |
| `anagrafiche/test-iscrizione-v1` (da 55 a 56) | rosso il 56: la ditta individuale si aggancia da sola | 56 verdi, il 31 invariato |
| `anagrafiche/test-accessi-altri-costo-sulla-pagina-v1` (12) | rossi l'8 e il 12 | 12 verdi |
| `anagrafiche/test-fn-provisiona-dati-di-sviluppo-v1` (da 20 a 24) | 9 rossi | 24 verdi |

Nel test del costo le vesti dei clienti stanno su un privato; `multi` ha l'obbligo per il fornitore società, e il filtro
distingue ancora chi ce l'ha (due) da chi non ce l'ha (quattro). Gli altri pgTAP che leggono queste funzioni o la lista
«Altri accessi» danno lo stesso esito con e senza i changeSet.

⚠️ **Che cosa la prova non dice:** come si comportano i test da applicazione (la prova gira da proprietario, senza RLS),
il costo del terzo ramo (§5.2) e il caricamento dei due CSV. I test e i CSV li ha detti il passo 5a; il costo lo dice il 5b.

## 13. La verifica del lavoro DB (2026-12-17)

Fatta da un'altra sessione (`/verifica-db`). Nessun difetto nei corpi delle funzioni: confrontati col database vivo, cambia
solo ciò che il §12 dichiara. Corretto un censimento saltato, i testi che elencavano ancora due fonti dell'obbligo:

| Dove | Che cosa |
| --- | --- |
| `COMMENT` di `config.credenziali.totp_obbligatorio` | «una delle due fonti» → tre. Nel `20261217-29`, che introduce la terza |
| `COMMENT` di `script.fn_imposta_totp_obbligatorio` | spegnere il flag non toglie nemmeno l'obbligo che viene dal soggetto. Nel `20261217-29` |
| manuale di [profili_accesso](../../../dbzero/config/manual/profili_accesso.md) | le altre ragioni sono due, non una |
| [architettura-multi-face-auth](../../../guide/architettura-multi-face-auth.md), la conferma dell'iscrizione | `PARTITA_IVA` vale anche per la ditta individuale senza la partita IVA scritta |

**Provato in più**, sullo scratch in ROLLBACK, il percorso di un'installazione già provvista: il provisioning di oggi, i
quattro changeSet, il provisioning nuovo due volte. Nasce il solo `DEV-PRIVATO-1`; le vesti sulle società 1 e 3 si spengono
senza revoca; l'obbligo resta a `dev.portale2` e `dev.fornitore`; la seconda corsa non crea niente.

Resta al passo 5b il costo del terzo ramo: misurato il 2026-12-18, §15.

## 14. Il lavoro BE/FE dopo l'apply (2026-12-17)

| Richiesta | Esito |
| --- | --- |
| R-BE-3 | Un test sul DB vero, `test_login_credenziale_db`, `test_cliente_di_una_societa_configura_il_secondo_fattore`: il cliente di una società entra dalla porta con la password, il cancello lo ferma (403 `E_TOTP_CONFIGURAZIONE_RICHIESTA`), l'API risponde `motivo = SOGGETTO`, la persona configura il telefono, la stessa sessione passa e il login dopo chiede il codice |
| R-BE-5 | `api_secondo_fattore.md`: le tre fonti dell'obbligo, col loro ordine; `obbligo/` non toglie nemmeno quello che viene dal soggetto. Aggiornata anche la riga dell'autenticazione di `sicurezza-e-qualita-statica.md`, che elencava due fonti |
| R-DB-2 | `error_policies_generated.py` rigenerato: cambia solo il commento di `E_TOTP_CONFIGURAZIONE_RICHIESTA` |

I test sul DB vero di accesso, vesti, secondo fattore, `amm_software` e `portale` sono verdi dopo l'apply. Fra questi
`test_accessi_db`, che prima dell'apply non si poteva provare (§10). Suite intera non lanciata: si lancia alla chiusura.

## 15. Il costo del terzo ramo (passo 5b, 2026-12-18)

Tid ha rilanciato il provisioning e poi le due misure di sola lettura preparate dalla sessione DB, su dbdev. Prima della
misura, la risposta della funzione per gli utenti di prova è quella attesa: `dev.emittente` (operatore) e
`dev.portale1` (cliente privato) `f`, senza motivo; `dev.portale2` e `dev.fornitore` `t`, `SOGGETTO`. Il
provisioning ha portato `dev.portale1` sul privato.

I numeri qui sotto sono **fatti datati** di dbdev: servono a trovare un difetto, non a decidere la regola (§5.2).

### 15.1 Il cancello degli obblighi, a ogni richiesta

Mille chiamate di `script.fn_totp_obbligatorio`, da proprietario:

| Chi | Rami percorsi | Per chiamata | Buffer per chiamata |
| --- | --- | --- | --- |
| operatore senza obblighi | tutti e tre | 0,51 ms | 98 |
| cliente privato | tutti e tre | 0,22 ms | 79 |
| cliente di una società | tre, si ferma con un sì | 0,18 ms | 70 |

Il terzo ramo da solo:

- l'operatore senza vesti esterne: un accesso per indice a `identita_digitali` (`ix_identita_digitali_auth_user_id`),
  3 buffer, la riga `OPERATORE` scartata dal filtro, le due tabelle dopo mai lette;
- il cliente privato: lo stesso indice, poi le chiavi primarie di `soggetti_ruoli` e `soggetti`, 46 buffer: la veste è
  utilizzabile e la natura dice «privato».

**Esito: nessun difetto.** Il terzo ramo segue la chiave per indice in tutti e due i casi, e non legge intera nessuna
tabella. Il caso più caro è l'operatore, che il terzo ramo lo attraversa quasi senza lavoro: il suo costo è nel secondo,
i profili applicabili, che questo giro non tocca.

### 15.2 La lista «Altri accessi», come applicazione

Da SUPER_ADMIN (`dev.smoke`) senza azienda di lavoro, come il presidio
`anagrafiche/test-accessi-altri-costo-sulla-pagina-v1`.

- **La pagina** (`LIMIT 25`): la funzione gira 4 volte, una per riga. ⚠️ La misura **non distingue** la pagina dalla
  lista: la lista di dbdev ha 4 righe, meno della pagina. Che giri per le sole righe della pagina lo presidia il pgTAP,
  che si costruisce una lista più lunga della pagina (test 10).
- **Il filtro** (`secondo_fattore_obbligatorio`): la funzione gira **150 volte**, una per credenziale restituita da
  `script.fn_credenziali`, mentre la lista ha 4 righe (2 con l'obbligo). Il piano valuta la condizione sulla scansione
  delle credenziali, **prima** dell'anti join che toglie operatori e credenziali di sistema. Le 150 chiamate (0,22 ms
  l'una) fanno 32 dei 38 ms dell'interrogazione.

**Che cosa vuol dire sul modello.** R-P26-2 aveva dichiarato che col filtro la funzione si calcola «per tutte» le righe
della lista. In realtà si calcola per tutte le **credenziali dell'installazione**, operatori compresi: l'operatore senza
obblighi è il caso più caro (§15.1), e chi ha un profilo che lo chiede si ferma al secondo ramo. Il costo del filtro
cresce con le credenziali, non con la lista.

- **Non nasce da questo giro.** La spinta della condizione verso la scansione è del planner, e c'era anche con due
  rami. Il terzo ramo aggiunge poco proprio alle credenziali che la lista scarta: per un operatore sono 3 buffer.
- **Una cura possibile**, da provare e non provata: nella vista, il filtro sull'obbligo si applica dopo l'anti join, con
  una barriera (`MATERIALIZED`, o `OFFSET 0`) attorno alle credenziali già ristrette agli «altri accessi». Tocca la
  vista e il suo presidio, non `script.fn_totp_obbligatorio`.

La decisione è **D-SF-8** di Tid: curarlo in questo giro, metterlo nel registro dei residui, oppure lasciarlo com'è.

⚠️ **Riletto sul modello lo stesso giorno, prima di costruire.** La prima proposta si appoggiava al conteggio («150
chiamate per 4 righe»), che è la fotografia di dbdev: lì gli operatori sono molti e i clienti pochi, in un'installazione
vera può essere il contrario. E il manuale della vista diceva già «per tutte le credenziali». Il difetto resta sul
modello: col filtro la funzione gira anche per chi la lista non mostrerà mai, cioè operatori e credenziali di sistema e,
per l'operatore di un'azienda, le vesti delle altre. Due forme: **A**, la lista recintata e le colonne care sopra, che
fa pagare la lista intera a chi legge una credenziale sola; **B**, un `CASE` nella colonna, che lascia l'esclusione
degli operatori all'ordine scelto dal planner. **Tid, 2026-12-18: la A.**

### 15.3 La cura (D-SF-8, forma A)

`20261217-33`: la categoria e la visibilità, con l'aggregato delle vesti che serve a decidere, stanno in una sottoquery
nel `FROM` recintata da `OFFSET 0`; sopra, le colonne della definizione viva, con gli stessi nomi, tipi e ordine. Il
`COMMENT` dice il prezzo. Il rollback è la definizione del `20261211-07`.

**Un vicolo cieco.** La prima stesura recintava la lista con una CTE `MATERIALIZED`. Il 13 e il 14 passavano, ma si
rompevano il 10 e l'11: una vista con una CTE non si fonde nella query che la legge, e le sottoquery scalari tornano a
calcolarsi per ogni riga prima del `LIMIT`. La regola è scritta in linee-guida-sql §13.2.

**Le prove** (2026-12-18):

| Dove | Che cosa | Esito |
| --- | --- | --- |
| scratch, `prova_changeset.py`, da proprietario | `anagrafiche/test-accessi-altri-costo-sulla-pagina-v1`, da 12 a 14: il 13 (da SUPER_ADMIN) e il 14 (dall'operatore di un'azienda) vogliono i giri della funzione uguali alle righe della lista | senza: rossi il 13 e il 14; con: 14 verdi |
| scratch, come sopra | gli altri sei pgTAP che leggono la vista (`test-accessi-altri-veste-utilizzabile`, `test-area-accessi`, `test-veste-accensione-invito-fixture`, `test-elimina-credenziale`, `test-rls-vesti-scope-emittente`, `test-rows-una-riga-token-e-totp`) | lo stesso esito con e senza; i rossi che restano ci sono già senza, e sono quelli di perimetro della prova da proprietario |
| dbdev, come `zeroerp_app` da SUPER_ADMIN, vista nuova in una vista temporanea | righe nei due versi (`EXCEPT ALL`), colonne e tipi | 4 e 4, nessuna differenza, colonne identiche |
| dbdev, come sopra | i giri di `fn_totp_obbligatorio` | col filtro, da 150 a 4 (da 33 a 2,4 ms); la pagina da 2, 2 giri |

⚠️ **Che cosa la prova non diceva:** il pgTAP come app. L'ha detto il passo 5c: Tid il 2026-12-18 ha applicato
`20261217-33` su dbdev, il pgTAP è verde come app e la doc è rigenerata.

**Guide:** `risorse-umane-e-accessi` (la sola che `guide_coinvolte.py` trova sulla vista) è coerente: descrive che
cosa la lista mostra, non quanto costa. Il manuale della vista è aggiornato.

### 15.4 Garanzie ritirate

| Oggetto | Che cosa i lettori potevano dare per scontato | Censimento lato DB |
| --- | --- | --- |
| `anagrafiche.vw_accessi_altri` | leggere una credenziale sola (per `auth_user_id`, `nessun_accesso` o un'altra colonna selettiva) costa quella credenziale. Ora costa la lista intera, cioè le vesti di ogni credenziale `ALTRO` visibile; le due colonne care restano calcolate solo per le righe chieste | `dbops.vw_credenziali_da_sanare` (filtra `nessun_accesso`, legge `auth_user_id` e `username`): ne dipende per il costo, non per il risultato; adeguato nessuno, perché le righe sono le stesse. Nessuna funzione nomina la vista |

**R-BE-6, al team BE/FE (dopo l'apply).** Censisci i lettori di `anagrafiche.vw_accessi_altri` che contano su una
lettura per credenziale sola: per `auth_user_id`, `username` o un'altra colonna selettiva, per esempio un dettaglio,
un drawer o un controllo dopo una scrittura. Vale anche fuori dai file noti: la sessione DB non legge `backend/`. Se uno
c'è e si ripete spesso, la richiesta torna alla sessione DB con il caso, e si sceglie dove leggere quella credenziale
(dalle sue fonti, non dalla lista).

**Esito di R-BE-6** (team BE/FE, `dev/backend-tid`, 2026-12-18): **nessun lettore per credenziale sola; nessuna
richiesta torna alla sessione DB.** Il censimento è per nome della vista in `backend/` e `frontend/`, e poi per chi
chiama il suo solo lettore.

| Lettore | Come legge | Esito |
| --- | --- | --- |
| `AccessiRepository.list_accessi_altri` (`amm_software/db/accessi_repository.py`), chiamato solo da `AccessiService.list_accessi_altri` ← `AccessiAltriListView` (`GET /amm-software/accessi/altri/`) ← lo store `amm-accessi-altri` del tab «Altri accessi» | la lista paginata: filtri sulla veste, lo stato, `nessun_accesso`, il secondo fattore, il blocco, e la ricerca libera (anche su `username`), tutti filtri **di lista**. Nessun parametro per `auth_user_id` | non ne dipende: è la lettura per cui la cura è fatta |
| Il drawer `AccessoAltroDrawer` | nessuna rilettura: mostra la riga della lista. Dopo un blocco o un'eliminazione avvisa la lista (`changed`), che ricarica la **pagina**, non la riga | non ne dipende |
| Lo stato di una credenziale (`CredenzialeAzioni`, `AccessiRepository.get_credenziale`) | da `auth_user` e `config.credenziali`, per `auth_user_id`: **non** dalla vista | non ne dipende: la credenziale sola si legge già dalle sue fonti |
| Nessun deep link | il tab si apre con `?tab=altri` (`ACCESSI_TABS`), senza una credenziale nel link | — |
| `test_accessi_db` | legge la vista con `vesti @>` e `pg_get_viewdef`: è un test, non un lettore dell'applicazione | non ne dipende |

Gli altri nomi della vista in `backend/` e `frontend/` sono commenti (`portale_repository.list_referenti`,
`accessi_views`, `constants.js`, `AccessoAltroDrawer`), che la citano come fonte dello stato e non la leggono.

## 16. La chiusura (2026-12-18)

Archiviato dalla sessione BE/FE (`dev/backend-tid`) su richiesta di Tid.

| Che cosa | Esito |
| --- | --- |
| Suite Django intera | ✅ verde: 7091 test, 400 saltati, 1 fallimento atteso (dal server backend, 2026-12-18) |
| Suite pgTAP intera | ✅ fatta: lo dichiara Tid il 2026-12-18. ⚠️ La corsa lanciata dal server backend lo stesso giorno **non vale**: lì manca la password di `zeroerp_app`, e ogni file come applicazione si ferma alla connessione (`no password supplied`). Ne erano uscite 512 finte regressioni; la baseline non è stata toccata |
| Il collaudo a video (passo 7) | spostato nel copione dell'area clienti, §4-bis: si esegue con il resto di quel copione |
| Il piano OAuth, §B.0.3 e §B «Tutti e due sono della credenziale» | aggiornati: D-M5 è costruita |
| L'analisi dell'area clienti, D-M5 (righe 6 della testata, fase 2, §7) | aggiornata: D-M5 è costruita |

---
{% include-markdown "signature-core.md" %}
