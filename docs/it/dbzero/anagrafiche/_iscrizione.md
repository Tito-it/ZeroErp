### 📝 La domanda d'iscrizione

> **Ultimo aggiornamento**: 17 dicembre 2026

Chi vuole diventare cliente di un'azienda può chiederlo da sé, dalla porta di quell'azienda, senza un operatore.
Subito non nasce niente: nasce una **domanda** (`anagrafiche.iscrizioni`). Il soggetto, il cliente, la credenziale e
la veste nascono solo quando la domanda è confermata: da chi l'ha scritta, col link della mail, oppure
dall'operatore dell'azienda. La domanda la scrivono soltanto i verbi; l'applicazione la legge.

```mermaid
stateDiagram-v2
    [*] --> IN_ATTESA: la domanda dalla porta
    IN_ATTESA --> IN_ATTESA: la stessa domanda di nuovo
    IN_ATTESA --> CONFERMATA: il link, esito NUOVO o AGGANCIA
    IN_ATTESA --> RICHIESTA: il link, serve un operatore
    IN_ATTESA --> RIFIUTATA: il link, la veste era revocata
    RICHIESTA --> CONFERMATA: l'operatore approva
    RICHIESTA --> RIFIUTATA: l'operatore rifiuta, o la veste è revocata
    IN_ATTESA --> [*]: scade col suo token
    CONFERMATA --> [*]: si cancella dopo il termine
    RIFIUTATA --> [*]: si cancella dopo il termine
```

#### Che cosa l'azienda apre all'iscrizione

L'azienda la dice la **porta** da cui arriva la richiesta: una porta accesa, trovata da
`script.fn_porta_dell_indirizzo`. Chi si iscrive non sceglie l'azienda.

L'utility del conto si sceglie fra quelle che l'azienda tiene **aperte** all'iscrizione
(`anagrafiche.emittenti_fiscali_utilities.aperta_iscrizione`), che legge `anagrafiche.fn_utility_aperte_iscrizione`.
Nessuna aperta vuol dire iscrizione chiusa; una sola è l'utility del conto senza scelta; con più d'una la scelta è
obbligatoria. Un'utility che chiede il PDP non si apre, perché chi si iscrive da sé non ne ha uno e il suo cliente non
potrebbe nascere: lo impediscono due guard gemelli, uno per verso. Sulla riga dell'azienda,
`anagrafiche.trgfn_emittenti_fiscali_utilities_guard_aperta_senza_pdp` non apre un'utility che chiede il PDP; sul
catalogo, `config.trgfn_utilities_guard_pdp_su_aperta` non fa chiedere il PDP a un'utility che qualche azienda tiene
aperta.

#### ⛔ La domanda è anonima, e non dice chi esiste

La domanda la scrive `anagrafiche.fn_registra_iscrizione`, da una richiesta senza utente in sessione. Controlla, in
quest'ordine: che nessuno sia in sessione; il freno della provenienza; la porta; l'utility; lo stato dichiarato; la
**natura** dichiarata, che il ruolo cliente deve ammettere oggi con la stessa regola che la giudica quando il ruolo
nasce. La natura si giudica anche se il soggetto c'è già: il rifiuto dipende solo da ciò che si è scritto.

I dati si controllano con le **regole vere** della creazione del soggetto. Se il soggetto non c'è, il verbo prova a
crearlo in una sottotransazione che poi annulla (la *prova della nascita*): un dato sbagliato, un indirizzo che
manca, un codice fiscale incoerente rispondono subito, col codice e col campo della creazione vera, e non al link.
Nella prova scattano solo i vincoli differiti delle tabelle che la nascita scrive: i controlli che chi chiama ha già
in coda su altre tabelle aspettano il suo COMMIT. Se il soggetto c'è già, la prova non si fa: una domanda anonima non
scriverà mai sui suoi dati.

La risposta non dice mai se il soggetto o l'email esistono già. Anche un doppione nato nel frattempo, che la prova
incontra come `E_ADMIN_CF_DUPLICATO`, si tace: lo deciderà la conferma.

La domanda salva l'email minuscola e senza spazi, e l'identificativo nella forma di
`script.fn_identificativo_fiscale_forma`; almeno uno fra codice fiscale e partita IVA c'è sempre. Gli indirizzi
dichiarati stanno sulla domanda, nella grammatica delle madri degli indirizzi.

**Una domanda in attesa per chiave.** Porta, email, stato e identificativo fanno una sola domanda `IN_ATTESA`
(`uq_iscrizioni_in_attesa`). Una domanda nuova con la stessa chiave prende il posto di quella in attesa, con i
dati nuovi, e il token vecchio si cancella: il link di prima non vale più.

**Il token.** La domanda porta un token monouso di tipo `ISCRIZIONE` (`config.token_monouso`): il backend
manda la mail e passa al database solo l'hash, mai il token in chiaro. Il token scade dopo `iscrizione_token_ore`,
e con lui la domanda in attesa.

**Il freno.** Sopra c'è un freno per provenienza (`config.iscrizioni_provenienze`): troppe domande da un indirizzo
IP dentro una finestra di tempo accendono un blocco (`E_ISCRIZIONE_FRENATA`). Il passo è quello del login
(`script.fn_login_freno_passo`), coi parametri dell'iscrizione (`script.fn_iscrizione_parametri`). Conta solo le
domande che restano scritte: una domanda rifiutata annulla anche il suo conteggio. La riga della provenienza scade
alla più lontana fra l'ultima domanda più il termine della pulizia, la fine della finestra e la fine del blocco,
perché non sparisca mentre conta ancora.

#### Il link: la password solo se serve

La pagina del link chiede a `anagrafiche.fn_iscrizione_del_token`, senza consumare il token, se deve chiedere la
password: serve solo se la conferma creerà la credenziale dell'email. È un suggerimento alla pagina: la conferma
rilegge la decisione sotto il suo lucchetto.

La conferma (`anagrafiche.fn_conferma_iscrizione`) consuma il token e applica la decisione nella stessa
transazione. Un token che non vale, scaduto, usato, inesistente o di un altro tipo, risponde `E_TOKEN`, sempre
la stessa risposta. Se la conferma si ferma su un errore, anche il consumo si annulla e il link resta buono.

#### La decisione della conferma

Che cosa produce la conferma lo decide `anagrafiche.fn_esito_conferma_iscrizione`, senza scrivere. Il soggetto si
cerca con la chiave dell'indice unico dei soggetti, lo stato e l'identificativo composto da
`script.fn_id_fiscale_univoco_cf_piva`; la credenziale con l'email. Le regole, in quest'ordine:

| Caso | Esito | Motivo |
| --- | --- | --- |
| Il soggetto non c'è, la domanda è di una persona fisica, e la credenziale dell'email ha una veste su un'altra persona fisica (un altro codice fiscale) | `RICHIESTA` | `ALTRA_PERSONA` |
| Il soggetto non c'è | `NUOVO` | — |
| La veste `CLIENTE` della credenziale, sul ruolo cliente del soggetto e sull'azienda della domanda, è revocata | `RIFIUTATA` | `VESTE_REVOCATA` |
| La credenziale ha una veste su un'altra persona | `RICHIESTA` | `ALTRA_PERSONA` |
| Il soggetto è da verificare | `RICHIESTA` | `DA_VERIFICARE` |
| L'email non è fra i contatti del soggetto | `RICHIESTA` | `EMAIL_NON_TRA_I_CONTATTI` |
| Il soggetto non è un privato (`anagrafiche.fn_natura_e_privato`), o ha la partita IVA | `RICHIESTA` | `PARTITA_IVA` |
| Altrimenti | `AGGANCIA` | — |

⭐ Si aggancia da solo soltanto un **privato già verificato** che ha l'email della domanda fra i suoi contatti. Per
una partita IVA, una ditta individuale, una società o un ente un contatto non prova il potere di rappresentarli:
decide un operatore. La ditta individuale ci va anche se la sua partita IVA non è ancora scritta. La revoca tiene sempre, come per l'invito.

#### ⭐ Una madre per la conferma e per l'approvazione

La conferma col link e l'approvazione dell'operatore passano da una funzione sola,
`anagrafiche.fn_applica_conferma_iscrizione`. La strada la dice chi è in sessione: nessuno è la conferma, e la
domanda dev'essere `IN_ATTESA`; un operatore è l'approvazione, e la domanda dev'essere in `RICHIESTA`.

La madre blocca la riga della domanda e prende un lucchetto sulla **chiave del soggetto** (stato e identificativo),
poi decide. Due conferme dello stesso codice fiscale non creano due soggetti: la seconda aspetta, e trova il
soggetto della prima.

* **Alla conferma**, `RICHIESTA` passa la domanda all'operatore col suo motivo, e non nasce niente; `RIFIUTATA` la
  chiude. La password non si usa.
* **All'approvazione** chiude solo la revoca (`RIFIUTATA`). Ogni altro esito crea, anche quello che aveva portato
  la domanda all'operatore: approvare è la decisione di chi aveva il dubbio.

#### Che cosa nasce alla conferma

1. **Il soggetto**, se non c'è: lo crea `anagrafiche.fn_crea_soggetto_da_iscrizione` dalle porte di creazione dei
   soggetti, con l'email della domanda come contatto e gli indirizzi della domanda; poi la madre lo segna **da
   verificare**. Il soggetto che c'era non si tocca.
2. **Il cliente**, se il soggetto non è già cliente dell'azienda della domanda: il ruolo cliente del soggetto (che
   si crea se manca), il cliente sull'utility scelta, sotto l'azienda della porta, col conto di canale `PORTALE`
   e le condizioni di partenza dei parametri dell'azienda (`anagrafiche.fn_iscrizione_cliente_proposto`). Gli
   indirizzi della domanda restano del soggetto: la natura può volerne di tipi che il ruolo cliente non ammette.
   Il ruolo cliente senza indirizzi riceve come Fatturazione l'indirizzo del soggetto: Fatturazione, altrimenti
   Domicilio fiscale, altrimenti Sede legale. Se il cliente c'era, non ne nasce un altro, e la domanda non porta
   nessun cliente.
3. **La credenziale** dell'email (`anagrafiche.fn_applica_credenziale_dell_email`): quella che c'è si riusa, senza
   cambiarla. Una nuova, alla conferma, vuole la password che la persona ha scritto
   (`E_ISCRIZIONE_PASSWORD_MANCANTE`); all'approvazione nasce con una password inutilizzabile.
4. **La veste `CLIENTE`** sull'azienda della domanda: accesa alla conferma, e accesa all'approvazione se la
   credenziale c'era già; spenta all'approvazione di una credenziale nuova, e la madre chiede al backend di mandare
   l'invito (`serve_invito`): l'approvazione è un invito dell'operatore. Una veste che c'era spenta si riaccende.
5. **La domanda** diventa `CONFERMATA`, col soggetto, col cliente se è nato, con l'ora dell'esito e, se ha deciso
   un operatore, la sua firma.

Né la conferma né l'approvazione verificano il soggetto: è un gesto a parte.

#### L'operatore decide le domande in richiesta

Una domanda in `RICHIESTA` aspetta un operatore dell'azienda, che l'approva (`anagrafiche.fn_approva_iscrizione`)
o la rifiuta col motivo (`anagrafiche.fn_rifiuta_iscrizione`).

* **Il permesso.** Tutti e due vogliono il livello `TUTTO` sul cliente. L'approvazione lo vuole anche
  sull'indirizzo e sul contatto, che nascono col cliente, e lo chiede sempre, anche quando il soggetto c'è già:
  è il solo verbo del database che chiede da sé il livello dei figli.
* **Chi può decidere** lo dice una regola sola, `anagrafiche.fn_check_decisione_iscrizione`: la domanda
  dev'essere dell'azienda su cui lavora l'operatore, quella che riceverebbe il conto (`E_ISCRIZIONE_ALTRA_AZIENDA`),
  e dev'essere in `RICHIESTA` (`E_ISCRIZIONE_NON_IN_RICHIESTA`). La chiamano i due verbi, che ne sollevano il primo
  motivo, e la lista, riga per riga (`anagrafiche.vw_iscrizioni_azioni`): il pulsante spento e l'errore del verbo
  dicono la stessa frase. La lista mostra le domande di tutte le aziende del perimetro di chi legge, ma un
  operatore decide solo quelle della sua azienda di lavoro.
* **Due operatori sulla stessa domanda** non la decidono due volte: il rifiuto chiede alla regola dopo aver
  bloccato la riga, e per l'approvazione lo stato lo giudica di nuovo la madre, sotto il lucchetto della riga.

**Il codice e il testo.** `motivo` porta il **codice** del perché la domanda è passata dall'operatore, o
`VESTE_REVOCATA`; `motivo_rifiuto` il **testo** che l'operatore scrive rifiutando. Il rifiuto lascia il codice
dov'è: il codice dice perché la domanda è arrivata all'operatore, il testo perché l'operatore l'ha rifiutata. Il
testo c'è solo in una domanda rifiutata dall'operatore. Un `CHECK` lega il motivo allo stato: nessun motivo in
attesa, sempre un codice in richiesta.

#### Quanto resta una domanda

La domanda è un dato di lavoro: fuori dallo storico, e si cancella col framework della pulizia.

* `IN_ATTESA` scade col suo token: la scadenza la scrive il verbo della domanda, uguale a quella del token.
* `CONFERMATA` e `RIFIUTATA` si cancellano dopo il termine della regola `CLEANUP_AT` della tabella, contato
  dall'esito (`esito_at`).
* `RICHIESTA` non scade: aspetta l'operatore.

Un `CHECK` lega la scadenza allo stato: c'è sempre sulla domanda in attesa, manca su quella in richiesta. Il token
della domanda si cancella con lei.

#### Chi la vede

La domanda la scrivono solo i verbi; l'applicazione la legge. L'operatore vede le domande delle aziende del suo
perimetro (row level security sull'azienda della domanda); una sessione che non è di un operatore non ne vede
nessuna. La lista (`anagrafiche.vw_iscrizioni_lista`) gira coi diritti di chi legge, e mostra la domanda anche
quando chi legge non vede la porta, l'azienda, l'utility o la natura.
