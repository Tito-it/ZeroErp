# Brief DB — Il secondo fattore obbligatorio per chi entra per un'azienda (D-M5)

## ⏭️ Chi riparte — aggiornato al 2026-12-14

**Riparte: la sessione DB**, col §5. D-SF-1 … D-SF-4 sono decise da Tid il 2026-12-14, come proposto (§4). Dopo:
`/verifica-db`, l'apply di Tid, il team BE/FE con la richiesta del §6.

⚠️ Fino al 2026-12-14 qui c'era «Riparte: Tid, con le decisioni D-SF-1 … D-SF-4»: decise lo stesso giorno.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ~~Tid~~ | ~~D-SF-1 … D-SF-4~~ ✅ 2026-12-14, come proposto | §4 | — |
| 2 | sessione DB | Il terzo motivo in `script.fn_totp_obbligatorio`, il pgTAP, la doc manuale e le guide | §5 | 1 |
| 3 | `/verifica-db` | La verifica del giro, in una sessione nuova | — | 2 |
| 4 | Tid | Apply, pgTAP su dbdev come app, `EXPLAIN` della lista «Altri accessi», doc rigenerata, commit | §5.4 | 3 |
| 5 | team BE/FE | Il motivo nuovo nel FE; la prova con una chiamata vera | §6 | 4 |
| 6 | Tid | Collaudo a video: un cliente di un'azienda senza telefono configurato entra dalla porta | §6 | 5 |
| 7 | sessione DB | Archiviazione | — | 6 |

**Decise da Tid il 2026-12-14:** D-SF-1 … D-SF-4, come proposto (§4).
**Decisioni aperte di Tid:** nessuna.
**Da committare:** questo brief, nuovo; la correzione di D-M5 nel piano OAuth (§B.0.3, §E).

> **Chi scrive:** sessione BE/FE (`dev/backend-tid`), 2026-12-14, su richiesta di Tid, dopo la verifica dello stato
> reale di [analisi-modello-area-clienti](analisi-modello-area-clienti.md). **A chi:** Tid, team DB; poi il team BE/FE.
> **Origine:** D-M5 (Tid, 2026-11-25, analisi §7): *«il secondo fattore è obbligatorio per chi entra per
> un'azienda; è della credenziale, quindi chi ha anche una veste aziendale lo usa sempre»*. Il brief DB unico
> ([brief-db-accessi-area-clienti](../work-done/2026/brief-db-accessi-area-clienti.md)) e quello dei residui
> ([brief-db-accessi-area-clienti-residui](../work-done/2026/brief-db-accessi-area-clienti-residui.md)) sono stati
> archiviati senza costruirla, e nessuno dei due la nomina.
> **Brief vicini verificati:**
>
> - [piano-autenticazione-provider-esterni-oauth](piano-autenticazione-provider-esterni-oauth.md) §B.0.3 e la riga
>   «L'ordine di oggi» (§B, «Tutti e due sono della credenziale») scrivono il TOTP *«obbligatorio per le vesti
>   aziendali, D-M5»* come se valesse già: **oggi non vale**. Si corregge in quel piano quando questo brief chiude, o
>   prima con un «⚠️ da costruire, brief-db-secondo-fattore-vesti-aziendali»;
> - D-M9 (b), il secondo fattore *proposto con forza* al privato: è lavoro FE/BE, non entra qui; questo brief non lo
>   rende obbligatorio per i privati, ed è il vincolo che decide la forma del §3.
>
> **Guide verificate** (`scripts/guide_coinvolte.py --oggetti script.fn_totp_obbligatorio config.profili_accesso
> config.credenziali anagrafiche.identita_digitali`): esiti al §7.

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
| 3 | `SOGGETTO` (D-SF-4) | la credenziale ha almeno una veste `CLIENTE` o `FORNITORE_PORTALE` (D-SF-2) **utilizzabile** (D-SF-3) su un soggetto che **non è un privato**, ditta individuale compresa (D-SF-1) |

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

### 3.1 Che cosa è «un privato»

Il modello ha già la distinzione, nei **tipi di soggetto**: `config.tipi_soggetto_dettaglio.formato_piva`. Il privato
è il tipo per cui la partita IVA **non si applica** (`NON_APPLICABILE`: oggi «Persona Fisica - Privato», `PR`); ogni
altro tipo ha una partita IVA (ditta individuale, società di persone e di capitali, ente). La colonna c'è per ogni
stato, quindi la regola non vale solo per l'Italia. Fatto datato (2026-12-14): oggi `formato_piva` lo leggono i
controlli di formato del codice fiscale e della partita IVA e il cambio di natura del soggetto; l'iscrizione da sé
riceve il tipo (`anagrafiche.iscrizioni.tipo_soggetto_dettaglio_id`) ma non risulta che separi il privato da qui.

La regola si scrive sul **tipo**, non sul valore di `soggetti.partita_iva`: il dato può mancare su un soggetto che la
partita IVA la deve avere (R-3, la partita IVA iscritta da sé «da completare»), e il secondo fattore deve valere da
subito.

⛔ **Regola del 2**: prima di scrivere il predicato la sessione DB cerca negli schemi `script` e `anagrafiche` se
«il soggetto è un privato» esiste già come building block (l'iscrizione, il documento all'ordine di M-2, le policy
della ricevuta). Se c'è, si usa; se c'è scritto inline in un secondo punto, si estrae e si dichiara a Tid.

### 3.2 I casi limite da censire

- un soggetto **senza** `tipo_soggetto_dettaglio_id` (la colonna ammette NULL): oggi esiste? Se sì, che cosa vale
  (proposta: obbligo, perché non è un privato dichiarato; ma è un difetto del dato da segnalare, non una regola);
- l'**operatore** non è toccato: la sua veste `OPERATORE` sta su una persona fisica e non è una veste esterna; il suo
  obbligo viene dai profili, come oggi;
- le credenziali di categoria **SISTEMA** (`script.fn_categoria_accesso`): non hanno vesti esterne; se ne avessero, il
  divieto di `fn_imposta_totp_obbligatorio` («una macchina non ha un telefono») non le copre, perché qui l'obbligo
  non si *imposta*: si censisce e si prova.

## 4. Le decisioni di Tid

| # | Domanda | Proposta ed esito |
| --- | --- | --- |
| D-SF-1 | Chi è «un'azienda» per D-M5? | **Ogni soggetto il cui tipo non è un privato** (§3.1), quindi anche la **ditta individuale**: ha una partita IVA, compra per l'attività e riceve la fattura (M-2). Alternativa: solo le persone giuridiche e gli enti (`natura_soggetto` PG/ENTE), lasciando la ditta individuale fra i privati. ✅ **Tid, 2026-12-14: come proposto** |
| D-SF-2 | Su quali vesti? | **`CLIENTE` e `FORNITORE_PORTALE`**: D-M5 dice «chi entra per un'azienda», e D-M8 ha già portato la porta dei fornitori sulla stessa generalizzazione. Alternativa: solo `CLIENTE`, come dice la lettera dell'analisi. ✅ **Tid, 2026-12-14: come proposto** |
| D-SF-3 | Quali vesti contano? | **Le utilizzabili oggi** (`script.fn_veste_utilizzabile`): la stessa regola della credenziale accesa (`_sincronizzazione-accesso`). Una veste in invito (`PENDING`) non obbliga: l'obbligo nasce quando la veste apre la porta, e il primo login dopo l'attivazione porta alla configurazione del telefono. Alternativa: anche le vesti accese non ancora utilizzabili. ✅ **Tid, 2026-12-14: come proposto** |
| D-SF-4 | Il nome del motivo | **`SOGGETTO`**: dice da dove viene l'obbligo come gli altri due (la credenziale, il profilo, il soggetto). Alternativa: `AZIENDA`. ✅ **Tid, 2026-12-14: come proposto** |

## 5. Il lavoro DB

### 5.1 La funzione

`CREATE OR REPLACE` di `script.fn_totp_obbligatorio(integer)`: il terzo ramo dopo `PROFILO`, la firma e il risultato
invariati. ⛔ `ROWS 1` va **ripetuto** nel `CREATE OR REPLACE` (linee-guida-sql §13.7): senza, torna a 1000 in
silenzio. Il `COMMENT` dice il terzo motivo e l'ordine.

### 5.2 Il costo

`anagrafiche.vw_accessi_altri` chiama la funzione in una sottoquery scalare per riga (R-P26-2 del brief archiviato:
si calcola per le sole righe della pagina, per tutte se la lista filtra o ordina su `secondo_fattore_obbligatorio`). Il
terzo ramo aggiunge una lettura per riga: si misura con `EXPLAIN (ANALYZE)` sul DB vero, coi due casi del presidio
`anagrafiche/test-accessi-altri-costo-sulla-pagina-v1` (la pagina e il filtro sull'obbligo). La misura serve a trovare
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
10. l'operatore e la credenziale di sistema: nessun cambiamento.

Il presidio `script/test-rows-una-riga-token-e-totp-v1` deve restare verde dopo il `CREATE OR REPLACE`.

### 5.4 La doc

- il manuale [fn_totp_obbligatorio](../../dbzero/script/manual/fn_totp_obbligatorio.md): le ragioni diventano tre, e
  la riga di storia;
- il manuale di [vw_accessi_altri](../../dbzero/anagrafiche/manual/vw_accessi_altri.md), se l'`EXPLAIN` cambia ciò
  che dice del costo;
- le guide del §7.

## 6. Richiesta al team BE/FE

Il BE non decide l'obbligo: lo legge (`secondo_fattore_repository.get_obbligo`, `auth_repository`, il cancello di
`cancello_obblighi.py`). Il motivo nuovo arriva da solo al cancello e alla pagina «Sicurezza dell'accesso».

| # | Che cosa | Dove |
| --- | --- | --- |
| R-BE-1 | Il motivo nuovo fra le costanti e la frase che lo spiega, in italiano e in inglese (es. «Lo richiede l'accesso per un'azienda.») | `frontend/src/core/constants.js` (`MOTIVO_OBBLIGO_SECONDO_FATTORE`), `frontend/src/locales/{it,en}.json` (`…motivo`) |
| R-BE-2 | Censire ogni lettore del motivo: un motivo che il FE non conosce non è un errore, è una frase vuota | BE e FE, `grep` di `motivo` e `MOTIVO_OBBLIGO_SECONDO_FATTORE` |
| R-BE-3 | La prova con una **chiamata vera** dalla porta: login di un cliente di una società senza telefono → la configurazione obbligatoria; dopo, il login chiede il codice | test sul DB vero o collaudo |

Chi cambia per primo: **il DB**. Fino al passaggio del FE, il motivo nuovo mostra il testo generico
dell'obbligo senza la frase del perché: non blocca nessuno.

## 7. Le guide

| Guida / nota | Esito |
| --- | --- |
| [risorse-umane-e-accessi](../../guide/risorse-umane-e-accessi.md) §«Secondo fattore di autenticazione» | **indietro**: «Obbligo = flag sulla credenziale oppure un profilo» e la tabella delle fonti; si aggiunge la terza fonte nello stesso giro |
| [architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md) §credenziale («Il secondo fattore è anch'esso della credenziale») | **indietro**: nomina credenziale e profilo; si aggiunge il soggetto. È la guida che l'analisi riscrive (riga 4): questo giro aggiorna solo la sua frase |
| [architettura-permessi-e-autorizzazioni](../../guide/architettura-permessi-e-autorizzazioni.md) | coerente: tocca il dispositivo (`fn_guard_utente_stesso`), non l'obbligo |
| [contratto-guc-app](../../guide/contratto-guc-app.md) | coerente: la funzione non legge le GUC |
| [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md) | coerente, ed è la base: privato e azienda sono due soggetti |
| `pgtap-come-si-scrive-un-test`, `processi-pgagent-funzionali`, `storicizzazione-tabelle` | un oggetto in comune (`identita_digitali`), non toccato nella sua scrittura: coerenti |
| `_sincronizzazione-accesso`, `_ultimo-super-admin` | coerenti: la regola «la credenziale è accesa se almeno una veste è utilizzabile» non cambia, e D-SF-3 la riusa |

`script.fn_totp_obbligatorio` non è citata da nessuna guida (esito di `guide_coinvolte.py`): la guida che la spiega
è `risorse-umane-e-accessi`, che ne descrive la regola senza nominarla. Si aggiunge il nome al suo «Vedi anche».

---
{% include-markdown "signature-core.md" %}
