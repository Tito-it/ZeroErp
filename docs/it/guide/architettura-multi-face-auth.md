# Guida — Architettura Multi-Face Auth

> **Ultimo aggiornamento**: 1 gennaio 2027
>
> **Destinatari**: sviluppatori database, backend, frontend e analisti funzionali
>
> **Vedi anche** — schemi DB:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — la veste: chi entra, per quale soggetto_ruolo e, se è un cliente, presso quale azienda
> * [anagrafiche.emittenti_fiscali_porte](/dbzero/anagrafiche/tabelle/emittenti_fiscali_porte) — le porte delle aziende: gli indirizzi da cui entrano i loro clienti
> * [anagrafiche.iscrizioni](/dbzero/anagrafiche/tabelle/iscrizioni) · [anagrafiche.vw_iscrizioni_lista](/dbzero/anagrafiche/views/vw_iscrizioni_lista) — le domande d'iscrizione, e la lista da cui l'operatore le decide
> * [config.credenziali](/dbzero/config/tabelle/credenziali) — lo stato della credenziale (tentativi, blocco, cambio password, secondo fattore)
> * [config.profili_accesso](/dbzero/config/tabelle/profili_accesso) · [config.profili_accesso_bindings](/dbzero/config/tabelle/profili_accesso_bindings) — cosa si può fare
> * [config.token_monouso](/dbzero/config/tabelle/token_monouso) — inviti, attivazioni, reset, conferma di una domanda d'iscrizione
> * [shop.ricevute](/dbzero/shop/tabelle/ricevute) — la ricevuta, il documento fiscale del privato
>
> **Vedi anche** — funzioni DB:
>
> * [script.fn_veste_utilizzabile](/dbzero/script/funzioni/fn_veste_utilizzabile) — quando una veste conta «oggi»
> * [script.fn_vesti_della_porta](/dbzero/script/funzioni/fn_vesti_della_porta) — le vesti che una porta apre a una credenziale
> * [script.fn_get_user_profile](/dbzero/script/funzioni/fn_get_user_profile) — il profilo di chi è entrato, nella veste della sessione
> * [anagrafiche.fn_invita_veste](/dbzero/anagrafiche/funzioni/fn_invita_veste) · [anagrafiche.fn_crea_veste](/dbzero/anagrafiche/funzioni/fn_crea_veste) — l'invito e la nascita di una veste esterna
> * [script.fn_get_identita_ba_perimetro](/dbzero/script/funzioni/fn_get_identita_ba_perimetro) · [script.fn_scope_ba_perimetro](/dbzero/script/funzioni/fn_scope_ba_perimetro) — il perimetro del cliente: i suoi conti con l'azienda della veste
> * [script.fn_get_identita_soggetti_perimetro](/dbzero/script/funzioni/fn_get_identita_soggetti_perimetro) · [script.fn_scope_soggetto_perimetro](/dbzero/script/funzioni/fn_scope_soggetto_perimetro) — il cliente sulle righe che portano un soggetto: il suo e quello dell'azienda della veste
> * [script.fn_get_identita_sr_perimetro](/dbzero/script/funzioni/fn_get_identita_sr_perimetro) · [script.fn_scope_sr_perimetro](/dbzero/script/funzioni/fn_scope_sr_perimetro) — il perimetro del fornitore
> * [script.fn_get_profili_accesso_applicabili](/dbzero/script/funzioni/fn_get_profili_accesso_applicabili) — i profili di un utente, in ordine di priorità
> * [anagrafiche.fn_sync_auth_user_is_active](/dbzero/anagrafiche/funzioni/fn_sync_auth_user_is_active) — il flag di login di Django
> * [anagrafiche.fn_registra_iscrizione](/dbzero/anagrafiche/funzioni/fn_registra_iscrizione) · [anagrafiche.fn_iscrizione_del_token](/dbzero/anagrafiche/funzioni/fn_iscrizione_del_token) · [anagrafiche.fn_conferma_iscrizione](/dbzero/anagrafiche/funzioni/fn_conferma_iscrizione) — la domanda d'iscrizione da sé, la pagina del link, la conferma
> * [anagrafiche.fn_esito_conferma_iscrizione](/dbzero/anagrafiche/funzioni/fn_esito_conferma_iscrizione) — la decisione della conferma: quale dei quattro esiti, e con quale motivo, senza scrivere niente
> * [anagrafiche.fn_approva_iscrizione](/dbzero/anagrafiche/funzioni/fn_approva_iscrizione) · [anagrafiche.fn_rifiuta_iscrizione](/dbzero/anagrafiche/funzioni/fn_rifiuta_iscrizione) — l'operatore decide una domanda che passa da lui
> * [anagrafiche.fn_check_decisione_iscrizione](/dbzero/anagrafiche/funzioni/fn_check_decisione_iscrizione) · [anagrafiche.vw_iscrizioni_azioni](/dbzero/anagrafiche/views/vw_iscrizioni_azioni) — chi può decidere una domanda, e perché no, riga per riga
> * [script.fn_login_freno_passo](/dbzero/script/funzioni/fn_login_freno_passo) — il passo del freno, una regola sola per il login e per l'iscrizione da sé
>
> **Vedi anche** — API e service backend:
>
> * [API multi-veste: token](/backend/core/manual/api_multi_veste_token) — login per porta, secondo fattore, scelta della veste (`…/token/veste/`), cambio di veste in sessione (`/api/v1/core/me/veste/`), refresh, cookie, logout
>
> **Vedi anche** — guide correlate:
>
> * [Soggetti & Ruoli](/guide/soggetti-e-ruoli-anagrafici) · [Architettura Permessi e Autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) · [Risorse Umane e Accessi](/guide/risorse-umane-e-accessi)
> * [Contratto GUC `app.*`](/guide/contratto-guc-app) — l'identità della richiesta nel database
> * [Linee guida SQL §10](/linee-guida-sql#10-row-level-security-rls) — le regole per scrivere una policy RLS

---

## 1. Cosa significa "multi-face"

Chi entra in ZeroErp non è sempre un dipendente. Un ERP ha **più facce**:

* **Operatore interno**: il dipendente, con un reparto, permessi ereditati e uno scope per emittente fiscale.
* **Cliente**: chi compra da un'azienda, sia un'impresa sia un privato, e vuole rivedere ordini, fatture,
  pagamenti e scadenze. L'accesso glielo dà l'azienda di cui è cliente, e vale presso quell'azienda.
* **Fornitore portale**: il fornitore che vede gli ordini ricevuti e lo stato dei pagamenti verso di sé.
* **Client API**: un sistema terzo con un'identità propria (veste prevista, non ancora usata).

Tutti entrano con un account, ma hanno rapporti diversi con l'azienda e chiedono permessi, scope e
interfacce diverse. Il modello li tiene insieme senza rattoppare quello degli operatori.

---

## 2. Tre cose diverse, tenute separate

| Dimensione | Domanda a cui risponde | Dove sta |
| --- | --- | --- |
| **Identità** | chi è questa persona, e in quale veste entra? | `anagrafiche.identita_digitali` |
| **Capability** | cosa può fare? | `config.profili_accesso` e i suoi binding |
| **Scope** | su quali dati opera? | le policy RLS e i loro building block di perimetro |

Tenerle separate permette di combinarle liberamente: un cliente ha un'identità diversa da un
dipendente, un set di capability molto più stretto e uno scope che è «i miei dati, non altri».

### 2.1 Un solo `auth_user`, più vesti applicative

Mario Rossi può essere insieme:

* dipendente dell'azienda (veste `OPERATORE`);
* titolare di un'azienda fornitrice (veste `FORNITORE_PORTALE`);
* referente della sua società, cliente dell'azienda X (veste `CLIENTE` su X);
* cliente privato dell'azienda Y, dove compra per sé (un'altra veste `CLIENTE`, su Y).

Sono relazioni diverse, ma **un'unica identità di autenticazione**: una email, una password, un ciclo
di vita della credenziale. Tra le vesti cambia cosa si può fare e cosa si vede, non chi si è. Un
`auth_user` rappresenta una persona autenticabile; le vesti (`ruolo_applicativo`) stanno su
`identita_digitali`, ciascuna agganciata al proprio `soggetti_ruoli`.

È coerente con la [guida soggetti e ruoli](/guide/soggetti-e-ruoli-anagrafici): il soggetto è
l'identità stabile, il ruolo anagrafico è la funzione civilistica, il `ruolo_applicativo` è la veste con
cui si accede al software. La **porta di login** decide quali vesti si possono usare in una sessione:
quella degli operatori apre la veste `OPERATORE`, la porta di un'azienda apre le vesti dei clienti di
quell'azienda (§7.3).

**La veste del cliente è per azienda.** Il cliente ha un solo tipo di veste, `CLIENTE`, qualunque sia il
canale da cui è arrivato (vendita in sede, portale, negozio online). La veste porta l'azienda che ha
concesso l'accesso: lo stesso soggetto, cliente di due aziende, ha una veste per ciascuna. Ogni azienda
risponde dei dati dei suoi clienti, e un accesso concesso da X non apre i dati che il cliente ha con Y.

**Perché non un account per veste.** Il modello «un account per veste» è il silo classico. ZeroErp
adotta il modello SSO (un'autenticazione, molte vesti) per tre ragioni:

1. **UX**: un dipendente che è anche cliente non gestisce due password; un reset vale per tutte le vesti.
2. **Sicurezza centralizzata**: freno sui tentativi, blocco, secondo fattore e regole della password si
   applicano una volta sola.
3. **Coerenza civilistica**: Mario Rossi è una persona fisica, con un solo soggetto anagrafico. Il livello
   auth rispecchia la persona, non la veste.

La distinzione tra vesti avviene alla porta di login, nel JWT (identità specifica) e nei GUC della
sessione (identità attiva), non nell'account.

---

## 3. Il bridge: `identita_digitali`

`anagrafiche.identita_digitali` collega un `soggetti_ruoli` a un `auth_user` in una veste. Il dipendente
è una riga con `ruolo_applicativo = 'OPERATORE'`: non esiste un bridge a parte per le risorse umane.

### 3.1 Struttura

Le colonne e i vincoli esatti stanno nella [doc auto-generata](/dbzero/anagrafiche/tabelle/identita_digitali).
In sintesi:

| Colonna | Significato |
| --- | --- |
| `soggetto_ruolo_id` | il ruolo anagrafico di aggancio (il dipendente, il cliente, il fornitore) |
| `auth_user_id` | la credenziale Django |
| `ruolo_applicativo` | la veste: `OPERATORE`, `CLIENTE`, `FORNITORE_PORTALE`, `API_CLIENT`. I valori `DISABILITATO`, `CLIENTE_PORTALE` e `SHOP_CUSTOMER` del tipo sono ritirati: una scrittura che li usa riceve `E_RUOLO_APPLICATIVO_RITIRATO`. Una veste spenta si riconosce solo da `attivo` |
| `emittente_soggetto_ruolo_id` | l'azienda presso cui vale la veste: obbligatoria per `CLIENTE`, vuota per gli altri tipi (`E_VESTE_AZIENDA_INCOERENTE`) |
| `attivo`, `valido_dal`, `valido_al` | se la veste è accesa, e da quando a quando vale |
| `invito_inviato_at` | quando è partito l'ultimo invito |
| `tecnica` | identità tecnica (l'utente con cui girano i lavori automatici di un'azienda), senza rapporto di lavoro |

**Una veste conta solo se è «utilizzabile oggi»** (`script.fn_veste_utilizzabile`): accesa, dentro la
sua finestra di validità, con il soggetto attivo e, per l'operatore umano, con il rapporto di lavoro in
corso. Una veste scaduta non entra e non vede più i suoi dati.

**Regole di dominio:**

* Un `auth_user` può avere **più vesti attive insieme**, al massimo **una** per soggetto, tipo di veste e
  azienda (indice unico `uq_identita_digitali_credenziale_sr_ruolo_azienda_attivo`).
* **Dalle porte esterne** una persona entra per più soggetti, una veste per ciascuno: il referente di due
  società, o il cliente privato che è anche referente della sua società. E un cliente o un fornitore ha più
  referenti, ognuno con la sua veste. Lo stesso soggetto, cliente di due aziende, ha una veste `CLIENTE`
  per ciascuna.
* ⭐ **La veste del cliente chiede un conto con la sua azienda.** Alla fine della transazione il soggetto
  della veste deve avere un conto (`billing_account`) presso l'azienda della veste
  (`E_VESTE_AZIENDA_SENZA_CONTO`). Il controllo aspetta la fine perché, quando il cliente si iscrive da
  sé, il conto e la veste nascono insieme.
* **L'operatore** resta uno per credenziale e uno per persona: una sola veste `OPERATORE` (o `API_CLIENT`)
  accesa per `auth_user` e per `soggetti_ruoli` (`uq_identita_digitali_auth_user_ruolo_attivo`,
  `uq_identita_digitali_sr_ruolo_attivo`, ristretti a questi due tipi).
* La veste la sceglie la **porta di login**, non un parametro della richiesta.
* ⭐ **Una persona, una credenziale.** L'email della credenziale è unica, senza distinguere maiuscole e
  minuscole (`script.fn_get_auth_user_id_for_email` è l'unica lettura per email). Creare una veste su
  un'email che ha già una credenziale **riusa quella**, ma non in silenzio: il DB chiede la conferma
  (`E_CREDENZIALE_DA_CONFERMARE`, il messaggio nomina lo username trovato) e la creazione si ripete
  dichiarando l'id della credenziale confermata (`riusa_auth_user_id`). Un id e non un sì: una
  credenziale cambiata nel frattempo ferma di nuovo. Se la credenziale è di un'altra persona fisica, il
  riuso è rifiutato (`E_CREDENZIALE_ALTRA_PERSONA`: l'email è sbagliata). Decide il codice fiscale quando
  ce l'hanno tutte e due le persone: il privato e la sua ditta individuale sono la stessa persona; senza
  codice decide il soggetto. Il consenso e l'altra persona valgono per ogni veste, l'operatore e l'invito
  (`anagrafiche.fn_guard_riuso_credenziale_confermato`, `anagrafiche.fn_guard_credenziale_stessa_persona`);
  la credenziale la trova o la crea una funzione sola, sotto un lucchetto sull'email
  (`anagrafiche.fn_applica_credenziale_dell_email`), così due nascite insieme sulla stessa email non si urtano.
* ⭐ **La veste che passa dall'invito nasce spenta** e la accende l'**attivazione**
  (`anagrafiche.fn_accetta_invito_veste`, che consuma il token e accende la veste che il token porta;
  l'accensione da sola, `anagrafiche.fn_accendi_veste`, l'applicazione non la esegue):
  nessuno entra da una porta
  prima di averla accettata. Se la
  credenziale ha già una password, l'attivazione è un clic; altrimenti chiede di sceglierla. Per
  l'operatore è la regola sempre: `anagrafiche.fn_crea_operatore` crea la veste `OPERATORE` spenta,
  senza eccezioni. Una veste esterna nasce dalla **madre** `anagrafiche.fn_crea_veste`, che controlla
  gli argomenti e non chiede permessi: l'applicazione non la esegue. L'operatore ci arriva dal **verbo
  dell'invito**, `anagrafiche.fn_invita_veste`, che crea la veste spenta e chiede il permesso sul tipo di
  veste e sull'azienda: l'operatore di un'azienda invita solo sulla sua (`E_SCOPE_EMITTENTE`). La madre
  la chiamano anche i dati di sviluppo e la conferma di una domanda d'iscrizione (§8.2). L'utente tecnico di un processo automatico nasce con la veste
  accesa. Anche il **primo amministratore** di un'installazione nuova entra con la veste accesa:
  `anagrafiche.fn_crea_primo_amministratore` la crea spenta con le regole di `fn_crea_operatore` e la
  accende subito, perché non c'è nessuno che possa invitarlo. Creare un operatore è riservato al
  SUPER_ADMIN, e il primo amministratore è l'unica strada che non lo chiede.
* ⭐ **La veste di chi si iscrive da sé nasce accesa.** Il link della mail ha già provato l'email, e la
  conferma accende la veste `CLIENTE` sull'azienda della porta. Fa eccezione la domanda che l'operatore
  approva per un'email senza credenziale: lì la veste nasce spenta, e parte l'invito di sempre (§8.2).
* ⭐ **Porta e profili sono due domande.** La veste accesa dice se la porta è aperta; il binding in
  `config.profili_accesso_bindings` dice cosa si può fare dentro: lo scrivono solo i verbi del
  SUPER_ADMIN, e per l'applicazione la tabella è in sola lettura. Un profilo (anche SUPER_ADMIN) si
  assegna anche a una veste spenta, e spegnere una veste non chiede di togliere prima i profili: li
  ritrova alla riaccensione. Chi legge i permessi chiede entrambe le cose (`fn_is_super_admin`,
  `fn_get_profili_accesso_applicabili`); l'ultimo SUPER_ADMIN senza scadenza lo protegge
  `E_PROFILO_ULTIMO_SUPER_ADMIN` ([Risorse umane — L'ultimo amministratore non scade](/guide/risorse-umane-e-accessi#lultimo-amministratore-non-scade)).
* ⭐ **La revoca vale per l'azienda della veste.** Una veste revocata resta il segno che a quella
  persona, per quel soggetto, presso quell'azienda, l'accesso è stato tolto: credenziale, soggetto, tipo
  e azienda. Una revoca su X non ferma la veste su Y. Le regole della revoca sono in
  [Risorse umane e accessi](/guide/risorse-umane-e-accessi).
* ⭐ **Persona o macchina.** Tutte le vesti di una credenziale hanno la stessa natura: di persona, o di
  macchina (`API_CLIENT`, oppure `tecnica = true`). Il guard
  `anagrafiche.trgfn_identita_digitali_guard_natura_credenziale` rifiuta di mescolarle
  (`E_CREDENZIALE_PERSONA_E_SISTEMA`).
* ⛔ **La veste non porta lo stato della password.** Tentativi falliti, blocco, cambio password
  obbligatorio e obbligo del secondo fattore sono della **credenziale**: la password è una sola e vale
  per tutte le porte (§3.2).

### 3.2 La credenziale: tentativi, freno, blocco

Lo stato della credenziale sta in `config.credenziali` (1:1 con `auth_user`; la riga nasce alla prima
scrittura: assente = nessuno stato), `config.credenziali_provenienze` (gli errori per macchina) e
`config.credenziali_provenienze_note` (le macchine da cui è già entrata). L'applicazione non le scrive:
passa dalle funzioni del DB. Al login valgono **tre regole**, nell'ordine, prima di guardare la password:

| Regola | Chi la fa scattare | Cosa colpisce | Codice |
| --- | --- | --- | --- |
| **Blocco** | un SUPER_ADMIN, con un verbo e un motivo | la credenziale su tutte le porte; non scade, e il reset password non lo toglie | `E_CREDENZIALE_BLOCCATA` |
| **Freno sulla provenienza** | automatico, dopo N password sbagliate di fila dalla stessa provenienza | la coppia credenziale + provenienza, per qualche minuto: chi attacca da una macchina non chiude fuori il titolare, che entra dalla sua | `E_UTENTE_BLOCCATO` |
| **Attesa crescente** | automatico, oltre un tetto di password sbagliate di fila da qualunque provenienza | la credenziale, che **rallenta** (secondi, con un massimo) ma non si chiude; non vale da una provenienza **nota** | `E_LOGIN_ATTESA` |

Tutti e tre sono `403`, non `429`: il `429` è il throttle per IP, e il login del frontend lo intercetta
prima di leggere il codice.

* La **provenienza** è l'IP del chiamante come lo ricava il backend dietro i proxy dichiarati
  (`get_client_ip`, setting `TRUSTED_PROXY_COUNT`): un valore scritto dal client non conta. Se non si
  ricava, il login si rifiuta.
* Un **accesso riuscito** azzera la credenziale e toglie il freno della sola provenienza da cui si è
  entrati; un **reset password riuscito** azzera tutti i freni (chi possiede l'email ha superato la
  prova che il freno protegge), ma non il blocco.
* Una provenienza è **nota** se la credenziale ci è già entrata, secondo fattore compreso, negli ultimi
  30 giorni: lì l'attesa non si applica, e resta il freno. Così chi prova da tante macchine non fa
  aspettare il titolare. Un reset password non dimentica le provenienze note.
* Password giusta sulla porta sbagliata (`E_VESTE_NON_ATTIVA`) non conta come tentativo fallito.
* ⭐ **Un nome che non esiste si comporta come uno che esiste.** Freno e attesa valgono anche per un nome
  che non trova nessuna credenziale, con gli stessi numeri e le stesse risposte: la chiave è il **nome
  tentato** (`config.nomi_tentati`, `config.nomi_tentati_provenienze`). Così chi prova non impara se il
  nome esiste. Il nome **non entra in chiaro** né nel DB né nei log: il backend ne passa un'impronta
  (HMAC con una chiave che il DB non ha), perché chi digita la password nel campo del nome la
  lascerebbe lì. Il blocco dell'admin resta solo delle credenziali, e il suo messaggio rivela che il nome
  c'è: è accettato, al titolare serve sapere a chi rivolgersi.
* Il nome si confronta **come lo confronta l'autenticazione**: spazi in testa e in coda tolti, maiuscole
  distinte. Una normalizzazione diversa farebbe sfuggire il nome al freno.
* ⚠️ **Due regole diverse, anche se i numeri si somigliano.** Il throttle `LoginRateThrottle` (richieste
  per IP, qualunque credenziale) ferma chi **inonda** l'endpoint; il freno per provenienza (password
  sbagliate sulla stessa credenziale) ferma chi **prova** una credenziale.
* Il **cambio password obbligatorio** è della credenziale: lo accende solo il verbo dedicato
  (`script.fn_imposta_deve_cambiare_password`), lo spegne qualunque nuova password (cambio, reset,
  attivazione). ⛔ L'invito **non** lo accende e non tocca la password: la credenziale può essere di una
  persona che ha già un'altra veste, e la sua password vale anche lì. Nessun gesto dell'applicazione lo
  accende: l'obbligo serve quando la password di una persona la sceglie qualcun altro, e qui la sceglie
  sempre la persona (dall'invito, dal reset, dall'iscrizione). Il perché, caso per caso, è in
  [Risorse umane e accessi](/guide/risorse-umane-e-accessi#cambio-password-obbligatorio).
* Il **secondo fattore** è anch'esso della credenziale (`config.credenziali.totp_obbligatorio`); un
  profilo può pretenderlo (`config.profili_accesso.richiede_secondo_fattore`), e lo pretende sempre il soggetto
  della veste quando non è un privato: chi entra per un'azienda, cliente o fornitore, ha l'obbligo. Lo dice
  `script.fn_totp_obbligatorio`. Ogni porta ha il suo passo `…/token/secondo-fattore/`. Regole e flusso:
  [Risorse umane — Secondo fattore di autenticazione](/guide/risorse-umane-e-accessi#secondo-fattore-di-autenticazione).
* **L'iscrizione da sé ha un freno suo**, sulla provenienza (`config.iscrizioni_provenienze`): dopo un
  certo numero di domande da un indirizzo IP dentro una finestra di tempo, le domande da lì rispondono
  `E_ISCRIZIONE_FRENATA` per un po' (parametri `iscrizione_freno_max_domande`,
  `iscrizione_freno_finestra_minuti`, `iscrizione_freno_blocco_minuti`). Il passo è quello del login; la
  finestra serve perché una domanda non è un fallimento, e senza un successo che azzeri il conteggio
  questo crescerebbe per sempre. ⚠️ Il database conta solo le domande **accettate**: una domanda
  rifiutata annulla anche il suo conteggio. Chi prova e sbaglia lo ferma il throttle del backend, per IP
  ed email. La riga di una provenienza non scade mentre conta: la sua scadenza è la più lontana fra un
  giorno dopo l'ultima domanda, la fine della finestra e la fine del freno, così una finestra o un freno
  lunghi non si perdono al giro di pulizia.

### 3.3 Il vincolo "persona fisica pura" vale per l'operatore

La regola **R4** ([Risorse umane §R4](/guide/risorse-umane-e-accessi#r4--collegamento-a-django-solo-persona-fisica-pura))
vieta il collegamento a `auth_user` per chi ha partita IVA. Nasce dalla natura del ruolo RIS_UMANA, non
dal bridge, e vale per la veste `OPERATORE` di una persona: il `soggetto_ruolo` deve essere RIS_UMANA su
una persona fisica pura. La veste `OPERATORE` tecnica (`tecnica = true`) sta invece su un ruolo
`PROC_AUTO`, senza persona da verificare. Per le altre vesti non si applica, così un cliente persona giuridica (S.r.l., S.p.A., Ente)
può avere un accesso al portale.

---

## 4. Il livello capability: `profili_accesso`

### 4.1 I profili

`config.profili_accesso` contiene tutti i profili di permesso, di quattro tipi (`tipo_profilo_accesso`):
`REPARTO`, `PORTALE`, `AD_HOC`, `SUPER_ADMIN`. Il dettaglio dei permessi sta in
`config.profili_accesso_aree` e `config.profili_accesso_azioni`; le eccezioni per singolo utente in
`config.user_override_aree`, `_azioni` e `_oggetti`. Il modello dei permessi è nella guida
[Architettura Permessi e Autorizzazioni](/guide/architettura-permessi-e-autorizzazioni).

### 4.2 Come un profilo arriva a un utente

`config.profili_accesso_bindings` dice a chi vale un profilo. Ogni binding ha **esattamente uno** dei tre
bersagli (lo impone un CHECK):

| Bersaglio | Il profilo vale per |
| --- | --- |
| `identita_digitale_id` | una singola identità |
| `unita_organizzativa_id` | un reparto (gli operatori lo ereditano) |
| `ruolo_applicativo` | tutti gli utenti di una veste |

`script.fn_get_profili_accesso_applicabili` li risolve dal più specifico al più generale: **AD_HOC**
sull'identità (priorità 1), **REPARTO** sull'unità organizzativa (2), **PORTALE** sulla veste (3). Senza
nessun profilo, niente permessi. Contano solo le vesti utilizzabili oggi.

⛔ **Un profilo personale (`AD_HOC`, `SUPER_ADMIN`) si lega solo a una veste `OPERATORE`.** I profili si
raccolgono per credenziale e tipo di veste, e sui portali una persona ha una veste per soggetto: un profilo
personale su una di loro varrebbe per tutte. Lo rifiutano il guard dei legami e quello della veste, che
ferma anche l'operatore che cambia tipo con un profilo personale addosso
(`E_PROFILO_PERSONALE_SOLO_OPERATORE`). Il profilo delle vesti esterne è il `PORTALE`, legato al tipo;
che cosa vede la persona lo decide la RLS sulla veste della sessione. Così un cliente ha gli stessi
permessi presso tutte le aziende, e vede presso ciascuna solo i dati che ha con lei.

### 4.3 Preset per i portali

Le vesti esterne hanno un **preset** di capability: non ha senso configurare cento clienti uno per uno.
Un profilo `PORTALE` legato al tipo di veste vale per tutti: `CLIENTE_STANDARD` per la veste `CLIENTE`,
`FORNITORE_PORTALE_STANDARD` per il fornitore. Un binding non accetta un tipo di veste ritirato
(`chk_profili_accesso_bindings_ruolo_non_ritirato`). Le eccezioni per singolo cliente passano dagli
override, ma non sono la norma.

---

## 5. Il livello scope: dove guardo, cosa vedo

### 5.1 Tre regole diverse

* Un **operatore** vede i dati degli **emittenti fiscali** che gli sono assegnati
  ([user_emittenti_fiscali](/dbzero/config/tabelle/user_emittenti_fiscali)).
* Un **cliente** vede **tutto** il proprio rapporto con l'azienda della sua veste (ordini, fatture,
  scadenze, ricevute del negozio), qualunque sia il canale da cui è nato. Di un documento vede ciò che è già
  uscito dall'azienda: l'**ordine** fuori dalla bozza, la **fattura** inviata. Finché non lo sono, per lui non ci
  sono né il documento né ciò che gli sta sotto (righe, rate, pagamenti, note). La regola sta in due funzioni,
  [script.fn_scope_ordine_letto_dal_cliente](/dbzero/script/funzioni/fn_scope_ordine_letto_dal_cliente) e
  [script.fn_scope_fattura_letta_dal_cliente](/dbzero/script/funzioni/fn_scope_fattura_letta_dal_cliente), e la
  chiedono le policy e le letture del negozio.
* Un **fornitore portale** vede i **propri ordini ricevuti** e i DDT associati.

| Veste | Vede | Perché |
| --- | --- | --- |
| `CLIENTE` | ciò che sta sui **conti** (`billing_account`) del suo cliente presso l'azienda della veste, da **qualunque canale** | la visibilità la decide il cliente, non il canale; e il documento è dell'azienda del conto |
| `FORNITORE_PORTALE` | ordini ricevuti e DDT associati, qualunque sia il canale | simmetrico al cliente, sul versante passivo; il fornitore non ha ancora un'azienda sulla veste |

Ogni riga che il cliente vede arriva a un conto, e ogni conto è di un'azienda: per questo il perimetro del
cliente è l'insieme dei suoi conti con l'azienda della veste.

⚠️ **Il conto che cambia azienda.** Se l'azienda di un conto si corregge nella finestra in cui è ancora
ammesso, i suoi documenti escono dal perimetro della veste sulla vecchia azienda ed entrano in quello della
veste sulla nuova, senza che niente lo segnali. È voluto: il perimetro si legge dal collegamento vivo del
conto. Come si sceglie e si corregge l'azienda di un conto:
[Emittenti fiscali](/guide/emittenti-fiscali).

### 5.2 Come è scritto il perimetro

Ogni perimetro è scritto **una volta**, in building block che le policy compongono:

| Chi guarda | Il perimetro (una volta per istruzione) | La riga (quale soggetto la possiede) | Il confronto |
| --- | --- | --- | --- |
| operatore | `script.fn_get_emittenti_scope_pk_ids` (gli emittenti dell'utente) | `script.fn_resolve_emittente_fiscale_id` | `script.fn_scope_ef_perimetro` |
| cliente | `script.fn_get_identita_ba_perimetro` (i conti del suo cliente con l'azienda della veste, se la veste è utilizzabile) | la colonna del conto, o `script.fn_resolve_controparte_ba_id` (il conto del documento padre) | `script.fn_scope_ba_perimetro` |
| cliente, sulle righe che portano un soggetto (l'immagine) | `script.fn_get_identita_soggetti_perimetro` (il suo soggetto e quello dell'azienda della veste, se la veste è utilizzabile) | la colonna del soggetto sulla riga | `script.fn_scope_soggetto_perimetro` |
| fornitore | `script.fn_get_identita_sr_perimetro` (il `soggetto_ruolo` della veste, se utilizzabile) | la colonna del soggetto sulla riga | `script.fn_scope_sr_perimetro` |

Il perimetro si calcola in una sottoquery non correlata, valutata una volta per istruzione (Linee guida
SQL §10.3). ⚠️ I perimetri hanno il `NULL` opposto: per l'operatore `NULL` vuol dire «tutti», per il
cliente e il fornitore «nessuno».

**Fuori da una policy.** Chi chiede di una riga sola (un verbo, un guard, il backend) compone gli stessi
building block: per l'operatore la composizione è scritta una volta, `script.fn_scope_ef_via`. Le regole
non stanno in un registro a parte: sono le policy, e le funzioni della tabella qui sopra.

### 5.3 La whitelist degli emittenti

`config.user_emittenti_fiscali` è la tabella che assegna gli emittenti a un operatore. È la sorgente del
perimetro operatore.

---

## 6. Row Level Security: la difesa al livello giusto

### 6.1 Dove è attiva

Il backend filtra le letture con la condizione di scope dei repository
([§6.3 della guida permessi](/guide/architettura-permessi-e-autorizzazioni#63-ambito-dati-whitelist-ef-per-operatori-rls-per-portaleshop)).
Le **policy RLS** sono la rete sotto: anche se un repository dimentica la condizione, la riga non esce.

La RLS è attiva sulle tabelle dei dati di un'azienda in `vendite`, `pratiche`, `documenti` e
`anagrafiche` (fatture, ordini, preventivi, contratti, offerte, lotti, documenti generati, pratiche,
billing account, clienti… e le loro figlie), in `pagamenti` (distinte, righe, movimenti, canali,
sistemazioni) e su `shop.ricevute`. Ogni tabella ha una policy per veste:

| Veste | Policy | Dove |
| --- | --- | --- |
| `OPERATORE` | `rls_<tabella>_ef_whitelist`, **`FOR ALL`** | tutte le tabelle sotto RLS, tranne `shop.ricevute`: lì l'operatore non ha ancora una policy, e non vede niente |
| `CLIENTE` | `FOR SELECT`, sul perimetro dei conti: `rls_<tabella>_ba_ownership` (la famiglia delle fatture, e i movimenti registrati su di loro), `rls_<tabella>_cliente_ownership` (la famiglia degli ordini), `rls_<tabella>_self_ownership` (`billing_account`, `clienti`, `shop.ricevute`), `rls_note_cliente` | le tabelle i cui dati arrivano a un conto del cliente |
| `FORNITORE_PORTALE` | `FOR SELECT`, sul soggetto-ruolo della veste: `rls_fornitori_self_ownership`; `rls_acquisti_<tabella>_fornitore_ownership` | `anagrafiche.fornitori`; `acquisti.ordini` e `acquisti.ddt`, dove sono **scritte ma non attive**, perché su quelle tabelle la RLS non è accesa |

**Anche le vesti sono sotto la RLS.** Una veste `CLIENTE` è un dato dell'azienda che ha concesso
l'accesso, come il conto: la vede l'operatore che ha quell'azienda nel suo perimetro (il SUPER_ADMIN tutte,
o quelle dell'azienda su cui sta lavorando) e la credenziale stessa. Le vesti degli operatori, dell'API e
dei fornitori le vedono tutti. I legami di una veste a un profilo
(`config.profili_accesso_bindings`) **seguono la veste**: si vedono e si
scrivono se si vede la veste; un legame di reparto o di tipo di veste non appartiene a una veste e resta
per tutti.

**Anche il fornitore è sotto la RLS.** La riga di `anagrafiche.fornitori` è di un'azienda (lo stesso soggetto ha una
riga per ogni azienda che compra da lui): la vede e la scrive la veste `OPERATORE` che ha quell'azienda nel suo
perimetro. Il fornitore, dal portale, legge tutte le sue, perché la sua veste non ha un'azienda, e non le scrive.

**Anche il reseller è sotto la RLS.** La riga di `anagrafiche.resellers` è di un'azienda (lo stesso rivenditore ha
una riga per ogni azienda con cui lavora): la vede e la scrive solo la veste `OPERATORE` che ha quell'azienda nel
suo perimetro, nessun'altra veste. I controlli che devono vederle tutte (il soggetto che non si spegne sotto un
reseller acceso, il reseller del billing account della sua azienda) girano coi diritti del proprietario.

Le regole che decidono su **tutte** le vesti di una credenziale (il flag di login del §9, la
natura persona o macchina, il conto del cliente) non dipendono da chi le fa scattare: girano coi diritti
del proprietario, e vedono anche le vesti delle altre aziende.

Ogni policy apre solo alla sua veste (`app.ruolo_applicativo`), quindi una veste non vede mai attraverso
la policy di un'altra. Fuori dalla RLS resta solo il **proprietario** delle tabelle (migrazioni e
manutenzione), perché `FORCE` è spento. I lavori automatici che toccano i dati di un'azienda girano come
l'applicazione, con l'utente tecnico di quell'azienda, e sono filtrati come gli operatori.

**Due regole da tenere a mente scrivendo una policy** (la prima è in Linee guida SQL §10.6):

* dove la veste **scrive**, la policy è `FOR ALL` con `WITH CHECK`: una policy di sola lettura su una
  tabella sotto RLS rifiuta ogni `INSERT`/`UPDATE` (`new row violates row-level security policy`);
* **`INSERT … RETURNING` passa anche dalla `USING`**: ciò che l'applicazione scrive e poi rilegge deve
  essere visibile a chi l'ha scritto nello stesso istante. Per questo un predicato che dipende dalle
  **righe figlie** non può stare nella `USING` del padre: quando il padre nasce, di figlie non ce n'è
  nessuna.

### 6.2 Come si alimentano le RLS

`JwtAuditAuthentication` porta nel database l'identità della richiesta come GUC della transazione:
`app.jwt_user`, `app.current_user_id`, `app.current_identita_id`, `app.ruolo_applicativo`,
`app.soggetto_ruolo_id` e, per l'operatore, `app.current_emittente_id`. Il contratto (chi li scrive, chi
li legge, cosa succede quando mancano) è nel [Contratto GUC `app.*`](/guide/contratto-guc-app).

Le tre dell'identità (`current_identita_id`, `ruolo_applicativo`, `soggetto_ruolo_id`) vanno **tutte o
nessuna**: le policy sono fail-closed quando ne manca una. Le policy le leggono direttamente, una per
una; `script.fn_current_identita_context()` legge la tripla campo per campo (un valore che manca è
`NULL`) per chi ne vuole più di una, come il profilo dell'utente
([Contratto GUC §6](/guide/contratto-guc-app)).

### 6.3 Defense-in-depth, non sostituzione

| Cosa controlla | Dove |
| --- | --- |
| se l'utente può chiamare l'endpoint | Django (permission class della view) |
| se l'utente può eseguire quell'azione | Django (capability dal profilo) |
| quali righe **vede** | DB (RLS `USING`) |
| quali righe può **creare o modificare** | DB (RLS `WITH CHECK`, policy `FOR ALL`) |

### 6.4 Il canale di origine sui dati transazionali

Il **canale di origine** racconta da dove è nato un dato; non decide chi lo vede. La colonna
`canale_origine` (tipo `config.canale_origine`: `ADMIN`, `PORTALE`, `SHOP`; default `ADMIN`) sta su:

* `anagrafiche.billing_account`: su quale canale vive il BA;
* `vendite.ordini`: da dove è nato l'ordine;
* `vendite.fatture`: da dove è nata la fattura B2B.

Il canale si dice quando la riga nasce, perché dopo non cambia: il billing account lo riceve fra i campi
di `anagrafiche.fn_crea_billing_account`, e senza vale `ADMIN`. Il conto del cliente che si iscrive da sé
nasce `PORTALE`.

Le figlie (righe, scadenze, indirizzi) non la ripetono: la leggono dal padre. Gli acquisti non hanno
canale, perché nascono tutti all'interno.

**Il canale non cambia.** Un trigger per tabella (`…_a03_canale_origine_immutable_upd`)
rifiuta la modifica: la colonna racconta l'origine, non l'ultimo che ha toccato la riga. Un ordine
`PORTALE` modificato da un operatore resta `PORTALE`; l'ultimo editor è in `user_update` e nel giornale
pratiche.

**Le ricevute stanno in una tabella loro**, `shop.ricevute`, non in `vendite.fatture`: la ricevuta è il
documento del privato che non chiede la fattura, e non passa dallo SDI. La tabella è predisposta: nessuna
funzione e nessun endpoint la scrive ancora, e pretende un conto del canale `SHOP`. La ricevuta è legata a
un conto, e il cliente la vede come il resto: dal perimetro dei suoi conti. È un documento fiscale emesso
quando nasce: il cliente
**da verificare** non la riceve finché un operatore non lo verifica (`E_RICEVUTA_SOGGETTO_DA_VERIFICARE`,
vedi [Soggetti e ruoli](/guide/soggetti-e-ruoli-anagrafici#il-soggetto-da-verificare)).

**Nelle policy** il canale non compare: un cliente vede ciò che ha con l'azienda, da qualunque canale sia
nato.

---

## 7. Namespace API separati

### 7.1 Tre porte, tre basi

| Prefisso | Chi | Base della view | Permission |
| --- | --- | --- | --- |
| `/api/v1/<dominio>/` (`vendite`, `anagrafiche`, `pratiche`, …) | operatori interni | `DomainAPIView` (area funzionale), `AdminAPIView` (SUPER_ADMIN) | `ZeroERPPermission` |
| `/api/v1/portale/` | clienti e fornitori | `PortaleAPIView` | `PortaleBasePermission` |
| `/api/v1/shop/` | negozio online | `ShopAPIView` | `ShopBasePermission` |

Il confine sta nel routing e nella base della view, non nel codice di ogni endpoint. Sotto `portale/` ci sono
l'attivazione dell'invito, che è anonima e non usa queste basi, e il
[negozio dell'area clienti](negozio-area-clienti.md), che è la prima API di dominio del portale. Sotto `shop/` c'è la
sola attivazione. Che cosa manca è al §12.

⛔ **Il routing non ferma il token.** Un cliente entrato dalla porta ha un Bearer valido anche per
`/api/v1/<dominio>/`, e sono le permission a chiudergliele. Sulle rotte con un'area lo fa il livello, che per
una veste non `OPERATORE` è `BLOCCATO` ovunque (§7.3, il profilo). Sulle rotte senza area
(`skip_area_check`) lo fa la veste: lo skip vale per la sola veste `OPERATORE`, e le rotte su sé stessi
(profilo, propria immagine, password, sessioni, secondo fattore, uscita, cambio di veste) dichiarano `ogni_veste = True`.
Così un cliente non legge dai lookup i dipendenti, i parametri, il piano dei conti. Il registro delle rotte aperte a ogni veste è
`test_skip_area_check_registro`, e una rotta nuova nasce chiusa al cliente.

### 7.2 I service sono condivisi

I service di dominio restano gli stessi per tutte le porte. Una view del portale chiamerà lo stesso
service delle fatture usato dall'operatore: la differenza la fanno i GUC della sessione, perché le policy
RLS filtrano la query. Nessuna logica di business duplicata.

Il negozio segue un'altra strada, per lo stesso fine: il cliente non legge listini, articoli in vendita né carrelli, e
passa da funzioni del database che decidono per lui che cosa può vedere. La veste e il suo perimetro li leggono dagli
stessi GUC.

Le **fatture del cliente** seguono la strada del negozio: totali, elenco, dettaglio, PDF e mail su richiesta passano da
funzioni `shop.fn_*`, che rendono residui, scaduto e stato del pagamento già fatti. Le rotte sono sotto
`/api/v1/portale/fatture/` e non chiedono il negozio aperto: la pagina serve anche a chi non lo ha.

**Nessuna risposta dell'area clienti resta nella cache del browser.** La base `PortaleAPIView` mette
`Cache-Control: private, no-store` su ogni risposta che non dichiara una cache sua: portano documenti del cliente, e
il computer può non essere suo. Le immagini dichiarano la loro (`private, no-cache`, con l'`ETag`).

### 7.3 Login per porta

Un `auth_user` può avere più vesti attive. Al login **la porta** decide quali vesti si possono usare (non
un parametro), e fra quelle sceglie **la persona**, se sono più d'una.

**La porta di un'azienda.** Ogni azienda ha uno o più indirizzi da cui entrano i suoi clienti
(`anagrafiche.emittenti_fiscali_porte`: un host, o un host più un percorso; un indirizzo è di una sola
azienda, e una porta non si cancella, si spegne). Quali vesti apre una porta lo dice il database,
`script.fn_vesti_della_porta(credenziale, indirizzo)`: le vesti `CLIENTE` utilizzabili sull'azienda della
porta, e le vesti `FORNITORE_PORTALE`, che non hanno un'azienda e ogni porta apre. Il backend passa
l'indirizzo com'è, e la stessa funzione controlla la veste scelta: il backend non filtra le vesti da sé.
L'indirizzo è l'**host della richiesta** più il **percorso della pagina** da cui la persona entra, che il
frontend manda nell'header `X-Pagina-Percorso`; senza header, il solo host. Così la porta `portale.it/rossi`
si riconosce dalla pagina `portale.it/rossi/login`, e non dal percorso della chiamata API. Il percorso lo dichiara il client, e va bene: la
porta non apre niente, sceglie fra le vesti che la credenziale ha già. L'host no: un percorso che non
comincia con `/` è una chiamata non valida (`E_AUTH_CHIAMATA_NON_VALIDA`). Un indirizzo che non è una porta, o una porta spenta, risponde `E_PORTA_NON_TROVATA`.
Le porte le crea e le modifica il SUPER_ADMIN ([Emittenti fiscali](/guide/emittenti-fiscali)).

**La base della pagina.** Una porta con un percorso (`portale.it/Rossi`) è anche il prefisso delle pagine
del frontend: `portale.it/Rossi/login` è la pagina `/login` della porta di Rossi. Il prefisso è un dato (le
porte si aprono e si spengono a programma acceso), quindi non sta nella build né nel proxy: all'avvio il
frontend chiede `GET /api/v1/core/porta/` (anonima) e crea il router con la base che riceve, `/Rossi/`, o `/`
senza porta o per una porta solo host, che è anche la pagina dell'operatore. Il cambio di veste e di emittente
ripartono da quella base: il cliente resta sulla sua porta. Se la domanda fallisce, la base è `/`. Una base
sbagliata non apre niente: la porta la ricontrolla il database al login.

**Il form di login segue la porta.** La stessa risposta dice se la pagina è di una porta (`porta`): la base da
sola non basta, perché una porta solo host ha la base `/` come la pagina dell'operatore. Dalla porta di
un'azienda il form chiede l'**email** e chiama `/api/v1/portale/token/`; dalla pagina senza porta chiede il
**nome utente** e chiama `/api/v1/admin/token/`. Su una porta solo host la stessa pagina serve anche
l'operatore: parte dall'accesso dei clienti, e il link «Accesso operatori» passa all'altro. Su una porta con un
percorso il link non c'è: l'operatore entra dalla sua pagina.

| Endpoint | Veste cercata | Se manca |
| --- | --- | --- |
| `/api/v1/admin/token/` | `OPERATORE` | `403`, `E_VESTE_NON_ATTIVA` |
| `/api/v1/portale/token/` | le vesti che apre la porta della richiesta (`script.fn_vesti_della_porta`): `CLIENTE` sull'azienda della porta, `FORNITORE_PORTALE` | `403`, `E_VESTE_NON_ATTIVA` |
| `/api/v1/shop/token/` | nessuna: ⏸️ `SHOP_CUSTOMER` è ritirata e che cosa diventa lo shop è ancora da decidere | `403`, `E_VESTE_NON_ATTIVA` |

Ogni porta ha il suo `…/token/refresh/`, il suo `…/token/secondo-fattore/` e il suo `…/token/veste/`;
il logout è comune (`/api/v1/auth/logout/`).

* **Per chi si entra.** Sui portali una persona può essere referente di più soggetti, e insieme cliente e
  fornitore. Con più vesti utilizzabili sulla porta la password non apre la sessione: la risposta porta
  l'elenco dei soggetti e una sfida, e la persona sceglie (`…/token/veste/`). Col secondo fattore attivo
  l'elenco arriva solo **dopo il codice**: a chi ha soltanto la password non si dice per quali soggetti
  potrebbe entrare. L'operatore è uno per credenziale, quindi sulla porta admin la scelta non nasce.
* **Una veste per sessione.** La sessione porta la veste scelta, e la visibilità la decide il suo soggetto.
  «Entra per un altro soggetto» (`/api/v1/core/me/veste/`, nella scheda dell'utente) apre una sessione
  **nuova** e chiude quella di prima: un cambio di soggetto non riusa mai la sessione.
* **Il profilo è della veste della sessione** (`script.fn_get_user_profile`). Chi entra dal portale legge il
  nome del soggetto per cui è entrato, anche se è pure un operatore dell'azienda; la risorsa umana e
  l'azienda di lavoro sono dell'operatore, e per le altre vesti mancano. Una veste di operatore spenta non
  chiude l'ingresso da cliente.

* **Il JWT** porta, oltre ai claim standard, `identita_id`: la riga di `identita_digitali` della sessione.
  È il dato autoritativo: non si ricava a runtime da `(auth_user, ruolo_applicativo)`, si legge dal token.
  A ogni richiesta, e nel refresh, la veste del token si rilegge con `script.fn_veste_della_sessione`:
  vale se è della credenziale ed è utilizzabile oggi. La lettura risponde coi diritti del proprietario, perché
  prima delle GUC la veste del cliente, sotto la row level security, non si vedrebbe
  ([Contratto GUC §3](/guide/contratto-guc-app#3-chi-popola-cosa-quando)).
* **Il refresh** conserva l'`identita_id` del token di origine: non cambia veste. Per entrare con una veste
  di un'altra porta si fa login sull'altra porta; per un altro soggetto della stessa porta, il cambio di
  veste qui sopra.
* **Il refresh token non viaggia mai nel corpo JSON**: sta nel cookie HttpOnly `zeroerp_refresh`
  (`SameSite=Strict`, `Path=/api/v1/`), scritto da login, refresh, cambio password e cambio emittente
  attivo; l'endpoint di refresh pretende anche l'header anti-CSRF `X-Requested-With: XMLHttpRequest`.
  L'access token resta nel corpo e il frontend lo tiene solo in memoria. Il cookie ha un nome e un path
  unici: nello stesso browser ne esiste uno solo, e un login su un'altra porta lo sostituisce. Contratto
  completo: [API multi-veste: token](/backend/core/manual/api_multi_veste_token#cookie-di-refresh).
* **Il logout** revoca la sessione del refresh presentato nel cookie (tutti i token col suo `sid`, via
  `token_blacklist` di SimpleJWT) e cancella il cookie. Le altre vesti dello stesso `auth_user` restano
  collegate nelle loro sessioni.
* **L'access già emesso vale fino alla sua scadenza** (10 minuti, `ACCESS_TOKEN_LIFETIME`): logout, revoca
  di una sessione e blocco dell'amministratore fermano il rinnovo, non l'access in mano. La veste invece si
  rilegge a ogni richiesta, quindi spegnerla ha effetto subito.
* **Un login a metà non scavalca un blocco.** Blocco dell'amministratore e password si rileggono nell'istante
  in cui la sessione si apre: se uno dei due è cambiato dopo la verifica, la sessione non nasce. Il blocco si
  rilegge anche a ogni rinnovo.
* **La sfida del login** (secondo fattore, scelta della veste) è legata alla password con cui è nata: se la
  password cambia nel frattempo, la sfida non vale più e si rifà il login.
* **Il cambio di emittente attivo** vuole il refresh della stessa sessione e della stessa veste, e lo ruota:
  quello di prima non vale più.

---

## 8. Onboarding

### 8.1 Invito da admin

È il flusso di tutte le vesti, simmetrico a quello degli operatori
([Risorse umane §Invito operatore](/guide/risorse-umane-e-accessi#invito-operatore)):

1. l'operatore apre il cliente o il fornitore in anagrafica e invita
   (`POST /api/v1/anagrafiche/clienti/<id>/invita-portale/`, `…/fornitori/<id>/invita-portale/`);
2. il sistema crea (o riusa, §3.1, col consenso) la credenziale e la veste **spenta** (`anagrafiche.fn_invita_veste`
   con l'email: rende anche se la credenziale è stata riusata, e da qui il backend sceglie il tipo del token;
   la veste `CLIENTE` vale presso l'azienda su cui lavora l'operatore), ed emette un token monouso. Se l'email
   ha già una credenziale, il primo invito torna con la domanda del DB (`E_CREDENZIALE_DA_CONFERMARE`) e il
   pannello mostra all'operatore lo username e le vesti della credenziale
   (`GET …/invita-portale/credenziale/?email=`, col permesso dell'invito): **le vesti che lui può vedere**, perché
   `script.fn_get_credenziale_per_email` le legge sotto la row level security, e le vesti `CLIENTE` di un'altra
   azienda restano fuori. Confermato, l'invito si rimanda con `riusa_auth_user_id`. Il reinvio di una veste che la
   credenziale ha già non chiede consenso. Il backend non crea una credenziale da sé e non ne riusa una in
   silenzio. La veste
   `CLIENTE` si apre solo dalle porte della sua azienda: l'invito, e il nuovo invito dopo una revoca, vogliono che
   l'azienda abbia una porta principale, e senza non partono (`E_AZIENDA_SENZA_PORTA`). L'indirizzo per il link lo
   dà il database (`script.fn_url_porta_principale`, [Emittenti fiscali §Le porte](/guide/emittenti-fiscali));
3. il referente riceve l'email con il link di attivazione. Il link della veste `CLIENTE` parte dall'indirizzo
   pubblico (`url`) della porta principale della sua azienda, quello del fornitore, che un'azienda non ha,
   dall'indirizzo del frontend della configurazione (`FRONTEND_URL`). Il link del cliente non parte mai da
   lì: lo porterebbe su una pagina che non apre la sua veste;
4. l'attivazione (`/api/v1/portale/attivazione/…`) accende la veste. Quella dello shop
   (`/api/v1/shop/attivazione/…`) resta solo per i token già spediti.

Ogni porta ha due tipi di token (`apps/core/services/invito_veste.py`): l'**invito** (`INVITO_PORTALE`,
`INVITO_SHOP`, `INVITO_OPERATORE`), quando la credenziale è nuova e la password va scelta, e
l'**attivazione cross** (`ATTIVAZIONE_PORTALE_CROSS`, `…_SHOP_CROSS`, `…_OPERATORE_CROSS`), quando la
credenziale ha già una password e attivare è un clic. Ogni tipo ha il suo template email, tranne quelli
dello shop: la porta shop attiva solo i link già spediti, e non spedisce inviti.

I tipi di token stanno in un elenco del database,
[config.tipi_token_monouso](/dbzero/config/tabelle/tipi_token_monouso), che per ognuno dice se è un invito e se
il reset della password lo spegne. Un tipo che l'elenco non ha non si scrive: un tipo nuovo entra nel seed
dell'elenco prima che il backend lo emetta.

Un cliente o un fornitore ha **più referenti**, ognuno con la sua veste: l'invito cerca la veste della
credenziale dell'email su quel soggetto, quindi un'email nuova aggiunge un referente e quella di un referente
già invitato è il suo reinvio. La scheda li mostra in elenco, ciascuno col suo stato e con l'utilizzabilità di
oggi (`script.fn_veste_utilizzabile`).

La disattivazione passa da `…/disattiva-portale/` e spegne la veste di **un** referente, indicata da
`identita_id`; con la veste si invalidano gli inviti ancora in giro, anche quelli dello shop: lo fa il verbo
della revoca, `anagrafiche.fn_revoca_veste`. Il cambio password obbligato lo
gestisce il cancello degli obblighi (`apps/core/api/cancello_obblighi.py`).

### 8.2 L'iscrizione da sé del cliente

Un cliente può chiedere l'accesso da solo, dalla porta di un'azienda. Nel database la strada è costruita.
Le API della domanda, del link e della conferma ci sono (`POST /api/v1/auth/iscrizione/`,
`…/link/` e `…/conferma/`, anonime come il reset, col token nel corpo), e c'è il modulo della porta
(`GET /api/v1/auth/iscrizione/modulo/`: utility aperte, nature del ruolo cliente, stati, province, tipi di
indirizzo e forme giuridiche per natura; più le ricerche di comuni, CAP e vie, sempre da una porta accesa).
Il manuale è [api_iscrizione](../backend/anagrafiche/manual/api_iscrizione.md); la coda dell'operatore
(lista, dettaglio, approva, rifiuta, punto 4) sta in
[api_iscrizioni_operatore](../backend/anagrafiche/manual/api_iscrizioni_operatore.md). Le pagine ci sono:
`/iscrizione` (la domanda, coi form del soggetto, dei dati societari e dell'indirizzo dell'operatore, che
leggono dal modulo invece che dalle API autenticate) e `/iscrizione/:token` (il link: la stessa pagina delle
attivazioni, che dopo la conferma va al login solo se l'iscrizione è completata). Alla domanda si arriva dal
login della porta: il link «Iscriviti» sta sotto il form quando si entra come cliente o fornitore, e compare solo
se la porta tiene aperta l'iscrizione, con la stessa regola della pagina. La pagina pubblica non
valida il codice fiscale al volo e non cerca l'indirizzo duplicato: direbbe a un anonimo chi è già cliente.
Gli errori dei dati arrivano dal DB all'invio della domanda, sul loro campo. Il modulo propone le sole
nature che il ruolo cliente ammette oggi; se non ne ammette nessuna, o se l'azienda non tiene aperta nessuna
utility, la pagina dice che l'azienda non accetta iscrizioni, invece di far scrivere una domanda che il
database rifiuterebbe.

1. **La domanda** (`anagrafiche.fn_registra_iscrizione`, anonima). Chi la compila dà email, natura, dati
   fiscali, indirizzi e, per una società, il referente. L'azienda la dice la porta accesa da cui arriva la
   richiesta (`E_PORTA_NON_TROVATA`). L'utility si sceglie fra quelle che l'azienda tiene aperte
   ([Emittenti fiscali](/guide/emittenti-fiscali)). La natura dichiarata deve essere fra quelle che il
   ruolo cliente ammette oggi, con la stessa regola che la giudica quando il ruolo nasce
   ([Soggetti e ruoli](/guide/soggetti-e-ruoli-anagrafici#la-compatibilita-natura-ruolo)):
   altrimenti `E_RUOLO_NATURA_NON_AMMESSA`, sul campo della natura. Si giudica la natura dichiarata
   anche se il soggetto c'è già, perché il rifiuto dipenda solo da ciò che si è scritto; la natura del
   soggetto che c'è la giudica la conferma, quando il ruolo nasce. I dati si controllano con le regole
   della creazione vera del soggetto: un dato sbagliato risponde subito, col suo codice. La domanda non dice mai se il
   soggetto o l'email esistono già. Una domanda nuova con la stessa email e lo stesso identificativo dalla
   stessa porta prende il posto di quella in attesa, e il link vecchio non vale più. Sopra c'è il freno
   per provenienza (§3.2).
2. **Il link.** La domanda porta un token monouso (`ISCRIZIONE`) che scade dopo `iscrizione_token_ore`
   ore; con lui scade la domanda in attesa. La pagina del link chiede al database se serve la password
   (`anagrafiche.fn_iscrizione_del_token`, senza consumare il token): serve solo se la conferma creerà la
   credenziale dell'email.
3. **La conferma** (`anagrafiche.fn_conferma_iscrizione`, anonima) consuma il token e decide. Un token che
   non vale risponde `E_TOKEN`; se la conferma si ferma, anche il consumo si annulla e il link resta buono.
   * **il soggetto non c'è**: nasce dai dati e dagli indirizzi della domanda, **da verificare**
     ([Soggetti e ruoli](/guide/soggetti-e-ruoli-anagrafici#il-soggetto-da-verificare)), cliente
     dell'azienda della porta, con la credenziale e la veste `CLIENTE` accesa. Fa eccezione la domanda
     di una persona fisica la cui email ha già una credenziale con una veste su un'altra persona fisica
     (un codice fiscale diverso da quello della domanda): passa all'operatore (`RICHIESTA`,
     `ALTRA_PERSONA`) e non nasce niente;
   * **il soggetto c'è**: si aggancia da solo soltanto un privato già verificato che ha l'email della
     domanda fra i suoi contatti. Riceve la veste sull'azienda, e ne diventa cliente se non lo era;
   * **altrimenti la domanda passa all'operatore** (`RICHIESTA`), col motivo: l'email è di un'altra
     persona (`ALTRA_PERSONA`), il soggetto è da verificare (`DA_VERIFICARE`), l'email non è fra i suoi
     contatti (`EMAIL_NON_TRA_I_CONTATTI`), ha una partita IVA o non è un privato (`PARTITA_IVA`: ditta
     individuale, anche senza la partita IVA scritta, società o ente; un contatto non prova il potere di
     rappresentarli). Non nasce niente, e la password non si usa;
   * **la veste su quel soggetto e quell'azienda è revocata**: la domanda si chiude (`RIFIUTATA`,
     `VESTE_REVOCATA`). La revoca tiene, come per l'invito.
4. **L'operatore** dell'azienda, col livello `TUTTO` sul cliente (e, per approvare, anche sul contatto e
   sull'indirizzo, che nascono col cliente: lo chiede il verbo stesso), approva
   (`anagrafiche.fn_approva_iscrizione`) o rifiuta col motivo (`anagrafiche.fn_rifiuta_iscrizione`) solo
   una domanda in `RICHIESTA` della sua azienda (`E_ISCRIZIONE_ALTRA_AZIENDA`, `E_ISCRIZIONE_NON_IN_RICHIESTA`).
   Il motivo che scrive resta
   accanto al codice per cui la domanda era arrivata a lui: il codice dice perché è passata dall'operatore,
   il testo perché l'operatore l'ha rifiutata. La lista delle iscrizioni mostra le domande di tutte le
   aziende del suo perimetro; su quelle che non può decidere «Approva» e «Rifiuta» sono spenti, col motivo.
   La regola è una sola (`anagrafiche.fn_check_decisione_iscrizione`): la chiamano i due verbi e la legge la
   lista, riga per riga (`anagrafiche.vw_iscrizioni_azioni`). Lo stato, per l'approvazione, lo giudica di
   nuovo la funzione della conferma sotto il lucchetto della riga: due operatori sulla stessa domanda non la
   decidono due volte. L'approvazione crea come
   la conferma. Se l'email non aveva una credenziale, questa nasce senza password, la veste nasce
   **spenta** e il backend manda l'invito del §8.1: l'approvazione è un invito dell'operatore. Approvare
   non verifica il soggetto: è un gesto a parte.

Conferma e approvazione passano da una funzione sola (`anagrafiche.fn_applica_conferma_iscrizione`), sotto
un lucchetto sulla chiave del soggetto: due conferme dello stesso codice fiscale non creano due soggetti.
La decisione del punto 3 la prende `anagrafiche.fn_esito_conferma_iscrizione`, sotto quel lucchetto e senza
scrivere niente.
Il cliente nuovo nasce con le condizioni di partenza dell'azienda
([Generazione cliente](/guide/generazione-cliente)), e il suo conto nasce `PORTALE` (§6.4).

⏸️ Che cosa diventa il negozio online è ancora da decidere: oggi il portale e il negozio passano dalla
stessa porta e dalla stessa veste `CLIENTE`.

### 8.3 Recupero password

Il flusso di reset ([Risorse umane §Reset password dimenticata](/guide/risorse-umane-e-accessi#reset-password-dimenticata))
è uno per tutte le vesti, perché la credenziale è una sola
(`/api/v1/auth/password-reset-request/`, `…-validate/`, `…-confirm/`). Nel database sono tre verbi:
`anagrafiche.fn_emetti_reset_password`, `anagrafiche.fn_reset_del_token` e
`anagrafiche.fn_conferma_reset_password`. Una credenziale spenta non riceve il link, e un link spedito prima
dello spegnimento risponde `E_TOKEN`.

Il link dell'email riporta dove la persona l'ha chiesto: se la richiesta arriva da una porta accesa
(host della richiesta più percorso della pagina, `script.fn_porta_dell_indirizzo`), il link parte dall'`url`
di **quella** porta. Fuori dalle porte vale «nessuna porta, nessun link», con un'eccezione: l'operatore, che
non entra da una porta, riceve il link da `FRONTEND_URL` se la credenziale ha una veste `OPERATORE`
utilizzabile (la regola del suo login). Chi non ce l'ha, per esempio un cliente che chiede il reset dalla
pagina dell'operatore, non riceve niente, perché da lì non entrerebbe; la risposta è la stessa di sempre.
⛔ Mai dall'host della richiesta: lo sceglie il client, e un link di reset scritto
da lui porterebbe il token a un altro sito. Le due basi sono un dato registrato, la porta nel database e
`FRONTEND_URL` nella configurazione. La porta si legge prima di cercare la credenziale, così un percorso
sbagliato è un errore che non dipende da chi esiste.

---

## 9. Il flag di login di Django: `auth_user.is_active`

Con più vesti per credenziale, `auth_user.is_active` è un **OR** sulle vesti:

> `is_active = true` se e solo se esiste **almeno una** veste utilizzabile oggi
> (`script.fn_veste_utilizzabile`).

Se Mario ha tre vesti e ne si spengono due, deve poter entrare con la terza: le vesti spente le ferma la
porta di login, non il flag. Quando si spegne l'ultima veste utilizzabile, il flag va a `false` e i JWT
correnti falliscono alla richiesta successiva, perché Django verifica `is_active`.

`anagrafiche.fn_sync_auth_user_is_active(p_auth_user_id)` ricalcola il flag guardando **tutte** le vesti
della credenziale, anche quelle che chi agisce non vede: gira coi diritti del proprietario. Così l'operatore
di X che spegne la veste su X non spegne la credenziale che la veste su Y tiene aperta. La chiamano:

* i trigger `trg_identita_digitali_z90_sync_auth_user_active_ins` e `_upd`, alla nascita di una veste e
  quando ne cambiano stato, date, tipo o credenziale;
* il trigger `trg_risorse_umane_z90_sync_auth_user_active_upd`, quando cambiano stato o date del
  rapporto di lavoro: risale alla credenziale dalla veste `OPERATORE` della risorsa;
* il management command `sync_auth_user_active` e il job pgAgent `sync_auth_user_expired_daily` (ogni
  ora, al minuto 10, con `anagrafiche.fn_sync_auth_user_expired`), per le date che arrivano col passare
  del tempo.

Quello che i trigger non vedono, e i casi che solo il job riallinea, sono in
[Risorse umane — Livello 2](/guide/risorse-umane-e-accessi#sync-is-active).

Per l'operatore umano «utilizzabile» guarda anche il rapporto di lavoro: la fine del rapporto spegne la
credenziale, se non resta un'altra veste.

---

## 10. Diagrammi ER

### 10.1 Bridge identità

```mermaid
erDiagram
    soggetti {
        uuid id PK
    }
    soggetti_ruoli {
        bigint id PK
        uuid soggetto_id FK
        int tipo_ruolo_id FK
    }
    identita_digitali {
        bigint id PK
        bigint soggetto_ruolo_id FK
        int auth_user_id FK
        enum ruolo_applicativo
        bigint emittente_soggetto_ruolo_id FK
        boolean attivo
        date valido_dal
        date valido_al
        boolean tecnica
    }
    auth_user {
        int id PK
        varchar username
        boolean is_active
    }
    credenziali {
        bigint id PK
        int auth_user_id FK
        boolean deve_cambiare_password
        boolean totp_obbligatorio
    }
    risorse_umane {
        bigint id PK
        bigint soggetto_ruolo_id FK
        int unita_organizzativa_id FK
    }
    emittenti_fiscali {
        bigint soggetto_ruolo_id PK
    }
    emittenti_fiscali_porte {
        bigint id PK
        bigint emittente_soggetto_ruolo_id FK
        varchar indirizzo
        boolean attivo
    }

    soggetti ||--o{ soggetti_ruoli : "ha ruoli"
    soggetti_ruoli ||--o{ identita_digitali : "entra come"
    auth_user ||--o{ identita_digitali : "vesti"
    auth_user ||--o| credenziali : "stato"
    soggetti_ruoli ||--o| risorse_umane : "se RIS_UMANA"
    emittenti_fiscali ||--o{ identita_digitali : "concede (CLIENTE)"
    emittenti_fiscali ||--o{ emittenti_fiscali_porte : "porte"
```

### 10.2 Capability

```mermaid
erDiagram
    profili_accesso {
        int id PK
        enum tipo
        varchar codice
        boolean richiede_secondo_fattore
    }
    profili_accesso_aree {
        int id PK
        int profilo_accesso_id FK
        int area_id FK
    }
    profili_accesso_bindings {
        bigint id PK
        int profilo_accesso_id FK
        int unita_organizzativa_id FK
        bigint identita_digitale_id FK
        enum ruolo_applicativo
    }
    aree_funzionali {
        int id PK
        varchar codice
    }

    profili_accesso ||--o{ profili_accesso_aree : "livello per area"
    aree_funzionali ||--o{ profili_accesso_aree : "classifica"
    profili_accesso ||--o{ profili_accesso_bindings : "assegnato a"
```

## 11. Perché questo disegno è coerente con ZeroErp

* **Onora il modello soggetti/ruoli**: non lo aggira, lo estende nel verso giusto.
* **DB-first**: lo scope sta nelle policy RLS, e il database è la verità anche sulla sicurezza dei dati.
* **Nessuna duplicazione di logica**: i service di dominio sono gli stessi per tutte le porte.
* **Estensibile**: una veste nuova (agente commerciale, partner API, banca) è un valore del tipo, un
  profilo, una porta e un perimetro, non un rifacimento.

---

## 12. Stato ed evoluzioni

**Costruito.** Tutte le vesti hanno invito, attivazione, refresh, secondo fattore, GUC della sessione e
policy RLS. Nel database ci sono la veste del cliente per azienda, il suo perimetro sui conti, le porte
delle aziende e le vesti che ciascuna apre: un operatore invita un cliente presso la sua azienda, il
cliente attiva l'accesso ed entra dalla porta di quell'azienda.

**Non ancora costruito:**

* le altre **API di dominio** del portale (ordini del fornitore, ricevute): chiedono
  decisioni di design (quali dati esporre) e si affronteranno quando servirà. Non chiedono di rifare l'auth: si
  aggiungono endpoint sotto `/api/v1/portale/`, sulla loro base;
* la **RLS del fornitore sui documenti**: le policy su `acquisti.ordini` e `acquisti.ddt` ci sono, la RLS su quelle
  tabelle va accesa con le API del fornitore;

**Evoluzioni possibili:**

* **SSO OAuth/OIDC per i portali**: un fornitore entra con l'IdP della sua azienda; l'`identita_id` si
  mappa da un claim esterno.
* **Client API**: la veste `API_CLIENT` c'è già nel tipo, con autenticazione a token lungo e scope
  aziendale.
* **Agente o venditore**: vede solo i propri clienti, con una regola di scope dedicata.
* **Admin di portale**: un cliente B2B grande con più utenti sotto lo stesso BA e un amministratore dei
  colleghi: una veste, un profilo e una permission class, senza toccare il bridge.

---

{% include-markdown "signature-core.md" %}
