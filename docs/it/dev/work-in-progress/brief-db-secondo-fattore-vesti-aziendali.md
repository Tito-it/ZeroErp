# Brief DB — Il secondo fattore obbligatorio per chi entra per un'azienda (D-M5)

## ⏭️ Chi riparte — aggiornato al 2026-12-15

**Ripartono, in parallelo: la sessione DB** col §5, al via di Tid, **e il team BE/FE** con ciò che va fatto prima
dell'apply (§6, R-BE-1, R-BE-2 e R-BE-4). L'apply aspetta tutti e due.

⚠️ Fino al 2026-12-15 qui c'era «prima il DB, poi il team BE/FE»: l'analisi critica (§8) ha trovato che un motivo
sconosciuto al FE mostra a video la chiave di traduzione, e che due test Django diventano rossi.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ~~Tid~~ | ~~D-SF-1 … D-SF-4~~ ✅ 2026-12-14; ~~D-SF-5, D-SF-6~~ ✅ 2026-12-15 | §4 | — |
| 2 | sessione DB | Il building block «è un privato», il terzo motivo in `script.fn_totp_obbligatorio`, l'iscrizione sul building block, i pgTAP, la doc manuale e le guide | §5 | il via di Tid |
| 3 | team BE/FE | La frase del motivo nuovo, il censimento dei lettori, i test Django: tutto innocuo prima dell'apply | §6, R-BE-1, R-BE-2, R-BE-4 | — |
| 4 | `/verifica-db` | La verifica del giro, in una sessione nuova | — | 2 |
| 5 | Tid | Apply, pgTAP su dbdev come app, i due `EXPLAIN`, doc rigenerata, commit | §5.2, §5.4 | 3, 4 |
| 6 | team BE/FE | La prova con una chiamata vera, la doc dell'API | §6, R-BE-3, R-BE-5 | 5 |
| 7 | Tid | Collaudo a video: un cliente di un'azienda senza telefono configurato entra dalla porta | §6 | 6 |
| 8 | sessione DB | Archiviazione | — | 7 |

**Decise da Tid:** D-SF-1 … D-SF-4 il 2026-12-14, D-SF-5 e D-SF-6 il 2026-12-15 (§4).
**Decisioni aperte di Tid:** nessuna.
**Da committare:** la revisione del 2026-12-15 di questo brief e la riga 6 di
[analisi-modello-area-clienti](analisi-modello-area-clienti.md). Il brief è nel commit `7006e6237`.

> **Chi scrive:** sessione BE/FE (`dev/backend-tid`), 2026-12-14, su richiesta di Tid, dopo la verifica dello stato
> reale di [analisi-modello-area-clienti](analisi-modello-area-clienti.md). **A chi:** Tid, team DB; poi il team BE/FE.
> **Origine:** D-M5 (Tid, 2026-11-25, analisi §7): *«il secondo fattore è obbligatorio per chi entra per
> un'azienda; è della credenziale, quindi chi ha anche una veste aziendale lo usa sempre»*. Il brief DB unico
> ([brief-db-accessi-area-clienti](../work-done/2026/brief-db-accessi-area-clienti.md)) e quello dei residui
> ([brief-db-accessi-area-clienti-residui](../work-done/2026/brief-db-accessi-area-clienti-residui.md)) sono stati
> archiviati senza costruirla, e nessuno dei due la nomina.
> **Brief vicini verificati:**
>
> - [piano-autenticazione-provider-esterni-oauth](piano-autenticazione-provider-esterni-oauth.md) §B.0.3 e «Tutti e due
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

- il manuale [fn_totp_obbligatorio](../../dbzero/script/manual/fn_totp_obbligatorio.md): le ragioni diventano tre, e
  la riga di storia;
- il manuale di [vw_accessi_altri](../../dbzero/anagrafiche/manual/vw_accessi_altri.md), se l'`EXPLAIN` cambia ciò
  che dice del costo;
- il manuale del building block nuovo, quello di
  [fn_esito_conferma_iscrizione](../../dbzero/anagrafiche/manual/fn_esito_conferma_iscrizione.md) e quello di
  [credenziali](../../dbzero/config/manual/credenziali.md), che dice «una delle due ragioni»;
- le guide e le note del §7.

## 6. Richiesta al team BE/FE

Il BE non decide l'obbligo: lo legge (`secondo_fattore_repository.get_obbligo`, `auth_repository`, il cancello di
`cancello_obblighi.py`). Il motivo nuovo arriva da solo al cancello e alla pagina «Sicurezza dell'accesso».

| # | Quando | Che cosa | Dove |
| --- | --- | --- | --- |
| R-BE-1 | **prima** dell'apply | Il motivo `SOGGETTO` fra le costanti e la frase che lo spiega, in italiano e in inglese (es. «Lo richiede l'accesso per un'azienda.»). Anche il drawer dell'amministratore: oggi spiega solo `PROFILO`, e con `SOGGETTO` mostrerebbe l'interruttore spento su una persona obbligata, senza un perché | `frontend/src/core/constants.js` (`MOTIVO_OBBLIGO_SECONDO_FATTORE`), `frontend/src/locales/{it,en}.json` (`auth.secondo_fattore.motivo`, `amministrazione.secondo_fattore`), `frontend/src/amministrazione/components/CredenzialeSecondoFattore.vue` |
| R-BE-2 | **prima** dell'apply | Censire ogni lettore del motivo e dell'obbligo che conta su «i motivi sono due» o su «un cliente non ha l'obbligo» | BE e FE, a partire da `motivo`, `MOTIVO_OBBLIGO_SECONDO_FATTORE`, `get_obbligo`, `get_fatti_obblighi` |
| R-BE-3 | dopo l'apply | La prova con una **chiamata vera** dalla porta: login di un cliente di una società senza telefono → la configurazione obbligatoria; dopo, il login chiede il codice | test sul DB vero o collaudo |
| R-BE-4 | **prima** dell'apply | I test sul DB vero che entrano con una veste su una società e chiamano una rotta chiusa dal cancello: diventano 403. Trovati leggendo: `/core/me/sessioni/` nel primo, `/core/me/veste/` nel secondo. L'elenco non è chiuso. Il device confermato nel test, o un cliente privato, vale prima e dopo l'apply | `backend/apps/core/tests/db/test_me_veste_cliente_db.py`, `backend/apps/core/tests/db/test_login_credenziale_db.py` |
| R-BE-5 | dopo l'apply | La doc dell'API: «L'obbligo è della credenziale oppure di un profilo» diventa a tre fonti | `docs/it/backend/core/manual/api_secondo_fattore.md` |

**Chi cambia per primo: il BE/FE**, con R-BE-1, R-BE-2 e R-BE-4. Prima dell'apply sono innocui, perché il motivo nuovo
non arriva mai. Nell'ordine inverso la pagina «Sicurezza dell'accesso» mostrerebbe a video la chiave di traduzione
`auth.secondo_fattore.motivo.SOGGETTO`, perché la compone dal motivo senza un ripiego, e la CI si fermerebbe sui test
Django.

## 7. Le guide

| Guida / nota | Esito |
| --- | --- |
| [risorse-umane-e-accessi](../../guide/risorse-umane-e-accessi.md) §«Secondo fattore di autenticazione» | **indietro**: «Obbligo = flag sulla credenziale oppure un profilo» e la tabella delle fonti; si aggiunge la terza fonte nello stesso giro |
| [architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md) §credenziale («Il secondo fattore è anch'esso della credenziale») | **indietro**: nomina credenziale e profilo; si aggiunge il soggetto. È la guida che l'analisi riscrive (riga 4): questo giro aggiorna solo la sua frase |
| [architettura-permessi-e-autorizzazioni](../../guide/architettura-permessi-e-autorizzazioni.md) | coerente: tocca il dispositivo (`fn_guard_utente_stesso`), non l'obbligo |
| [contratto-guc-app](../../guide/contratto-guc-app.md) | coerente: la funzione non legge le GUC |
| [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md) | coerente, ed è la base: privato e azienda sono due soggetti |
| `pgtap-come-si-scrive-un-test`, `processi-pgagent-funzionali`, `storicizzazione-tabelle` | un oggetto in comune (`identita_digitali`), non toccato nella sua scrittura: coerenti |
| `_iscrizione` | **indietro**: «Il soggetto non è una persona fisica, o ha la partita IVA» diventa «Il soggetto non è un privato, o ha la partita IVA» (D-SF-6) |
| `_cambio-di-natura` | **indietro**: non dice che il cambio di natura accende o toglie l'obbligo del secondo fattore a chi ha una veste esterna su quel soggetto; si aggiunge |
| `_soggetto-acceso` | coerente: il soggetto spento rende la veste non utilizzabile, e l'obbligo cade con lei |
| `_soggetto-da-verificare` | coerente: il segno ferma i documenti fiscali, non l'accesso; l'obbligo legge la natura anche su un soggetto da verificare |
| `_dati-societari` | coerente: legge un altro campo della natura |
| `generazione-cliente`, `gestione-dei-contatti`, `gestione-delle-istanze-utility`, `gestione-pratiche`, `messaggi-audit` | ⏳ esito da scrivere alla partenza del §5: hanno in comune il solo `anagrafiche.soggetti`, e non sono ancora state lette per questo giro |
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

---
{% include-markdown "signature-core.md" %}
