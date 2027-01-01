# Guida — Architettura Permessi e Autorizzazioni

> **Ultimo aggiornamento**: 31 dicembre 2026
>
> **Destinatari**: sviluppatori database, backend e analisti funzionali
>
> **Vedi anche** — schemi DB:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — il ponte multi-veste: un account, piu' vesti attive; la veste del cliente porta la sua azienda
> * [config.profili_accesso](/dbzero/config/tabelle/profili_accesso) — i profili di accesso (REPARTO / PORTALE / AD_HOC / SUPER_ADMIN)
> * [config.profili_accesso_aree](/dbzero/config/tabelle/profili_accesso_aree) / [config.profili_accesso_azioni](/dbzero/config/tabelle/profili_accesso_azioni) — cosa concede un profilo
> * [config.profili_accesso_bindings](/dbzero/config/tabelle/profili_accesso_bindings) — a chi e' legato un profilo
> * [config.aree_funzionali](/dbzero/config/tabelle/aree_funzionali) / [config.azioni_processo](/dbzero/config/tabelle/azioni_processo) — il catalogo delle aree e delle azioni
> * [config.area_model_overrides](/dbzero/config/tabelle/area_model_overrides) / [config.area_model_relations](/dbzero/config/tabelle/area_model_relations) — il catalogo degli oggetti e le relazioni padre/figlio fra loro
> * [config.user_override_aree](/dbzero/config/tabelle/user_override_aree) / [config.user_override_oggetti](/dbzero/config/tabelle/user_override_oggetti) / [config.user_override_azioni](/dbzero/config/tabelle/user_override_azioni) — le eccezioni individuali
> * [config.user_emittenti_fiscali](/dbzero/config/tabelle/user_emittenti_fiscali) — il perimetro di emittenti dell'operatore
> * [config.tabelle_gestibili](/dbzero/config/tabelle/tabelle_gestibili) — le tabelle del pannello di configurazione e delle tendine, ciascuna col suo oggetto
>
> **Vedi anche** — funzioni e trigger DB:
>
> * [script.fn_is_super_admin](/dbzero/script/funzioni/fn_is_super_admin) — il check di bypass
> * [anagrafiche.fn_guard_gestione_veste](/dbzero/anagrafiche/funzioni/fn_guard_gestione_veste) — chi puo' gestire una veste: il tipo e l'azienda della veste
> * [script.fn_get_profili_accesso_applicabili](/dbzero/script/funzioni/fn_get_profili_accesso_applicabili) — i profili applicabili a un utente
> * [script.fn_get_permessi_effettivi_aree](/dbzero/script/funzioni/fn_get_permessi_effettivi_aree) — la catena d'area, sede unica
> * [script.fn_livello_arriva_al_minimo](/dbzero/script/funzioni/fn_livello_arriva_al_minimo) — il confronto fra un livello e il minimo chiesto, sede unica
> * [script.fn_resolve_livello_area](/dbzero/script/funzioni/fn_resolve_livello_area) / [script.fn_resolve_livello_oggetto](/dbzero/script/funzioni/fn_resolve_livello_oggetto) — la catena risolta lato DB
> * [script.fn_get_permessi_effettivi_azioni](/dbzero/script/funzioni/fn_get_permessi_effettivi_azioni) / [script.fn_get_permessi_effettivi_oggetti](/dbzero/script/funzioni/fn_get_permessi_effettivi_oggetti) — la catena col tetto d'area, sede unica di resolver, mappe di `/me/` e pannello permessi
> * [script.fn_motivo_fuori_perimetro](/dbzero/script/funzioni/fn_motivo_fuori_perimetro) — il motivo di un rifiuto su un dato fuori dal perimetro: completo o generico (§6.5)
> * [script.fn_ruolo_visibile_a_chi_agisce](/dbzero/script/funzioni/fn_ruolo_visibile_a_chi_agisce) — quali ruoli di un soggetto giudica una regola (§6.5)
> * [script.fn_check_user_emittente_scope](/dbzero/script/funzioni/fn_check_user_emittente_scope) — la regola di scope emittente, sede unica
> * [script.fn_resolve_emittente_for_user](/dbzero/script/funzioni/fn_resolve_emittente_for_user) — l'azienda su cui agisce chi lavora: la scelta in alto se valida, poi la sua riga; vuota in «tutti»
> * [script.fn_get_emittenti_scope_pk_ids](/dbzero/script/funzioni/fn_get_emittenti_scope_pk_ids) / [script.fn_get_emittenti_scope_sr_ids](/dbzero/script/funzioni/fn_get_emittenti_scope_sr_ids) — gli emittenti nel perimetro dell'utente
> * [script.trgfn_guard_emittente_scope](/dbzero/script/funzioni/trgfn_guard_emittente_scope) — il write-guard di difesa in profondita'
> * [config.trgfn_parameter_overrides_guard_emittente_scope](/dbzero/config/funzioni/trgfn_parameter_overrides_guard_emittente_scope) — lo stesso perimetro sugli override dei parametri, una tabella senza RLS: guarda la riga prima e dopo, anche nel `DELETE`
> * [script.fn_change_user_emittenti_scope](/dbzero/script/funzioni/fn_change_user_emittenti_scope) — il verbo che sposta un operatore su un'azienda, riservato al SUPER_ADMIN
> * [config.fn_lega_profilo_identita](/dbzero/config/funzioni/fn_lega_profilo_identita) / [config.fn_slega_profilo_identita](/dbzero/config/funzioni/fn_slega_profilo_identita) / [config.fn_lega_profilo_reparto](/dbzero/config/funzioni/fn_lega_profilo_reparto) / [config.fn_slega_profilo_reparto](/dbzero/config/funzioni/fn_slega_profilo_reparto) — i verbi che danno e tolgono un profilo a un'identità o a un reparto, riservati al SUPER_ADMIN
> * [config.fn_scrivi_profilo_accesso](/dbzero/config/funzioni/fn_scrivi_profilo_accesso) — il verbo che scrive un profilo con le sue aree e azioni, riservato al SUPER_ADMIN
> * [config.fn_imposta_override_aree](/dbzero/config/funzioni/fn_imposta_override_aree) / [config.fn_imposta_override_azioni](/dbzero/config/funzioni/fn_imposta_override_azioni) / [config.fn_imposta_override_oggetti](/dbzero/config/funzioni/fn_imposta_override_oggetti) — i verbi che assegnano le eccezioni di un utente (aree, azioni, oggetti), riservati al SUPER_ADMIN
> * [dbops.fn_pgtap_fixture_crea_operatore](/dbzero/dbops/funzioni/fn_pgtap_fixture_crea_operatore) / [dbops.fn_pgtap_fixture_crea_utente_tecnico](/dbzero/dbops/funzioni/fn_pgtap_fixture_crea_utente_tecnico) — le fixture dei pgTAP senza permesso, chiuse dall'ambiente
> * [dbops.fn_pgtap_apri_distinta](/dbzero/dbops/funzioni/fn_pgtap_apri_distinta) — la fixture che apre la distinta contabile di un test dal building block della nascita, chiusa dall'ambiente
> * [dbops.fn_pgtap_crea_riga_contabile](/dbzero/dbops/funzioni/fn_pgtap_crea_riga_contabile) — la fixture che crea una riga contabile nello stato che serve al test
> * [anagrafiche.fn_crea_primo_amministratore](/dbzero/anagrafiche/funzioni/fn_crea_primo_amministratore) — il solo verbo senza guard: il primo SUPER_ADMIN, chiuso dalla sua condizione
> * [config.trgfn_user_emittenti_fiscali_guard_delete](/dbzero/config/funzioni/trgfn_user_emittenti_fiscali_guard_delete) — il guard del `DELETE` della riga di scope, e la porta del verbo
> * [script.fn_guard_azione](/dbzero/script/funzioni/fn_guard_azione) / [script.fn_guard_livello](/dbzero/script/funzioni/fn_guard_livello) / [script.fn_guard_livello_area](/dbzero/script/funzioni/fn_guard_livello_area) / [script.fn_guard_super_admin](/dbzero/script/funzioni/fn_guard_super_admin) / [script.fn_guard_utente_stesso](/dbzero/script/funzioni/fn_guard_utente_stesso) — il permesso nella prima riga di un verbo di scrittura
> * [script.fn_area_di_oggetto](/dbzero/script/funzioni/fn_area_di_oggetto) — l'area a cui appartiene un oggetto, sede unica per DB e backend
> * [vendite.fn_porta_reset_lotto_aperta](/dbzero/vendite/funzioni/fn_porta_reset_lotto_aperta) — la porta del reset del lotto: l'interruttore che apre solo al proprietario
> * [vendite.fn_applica_cancellazione_fondo_fattura](/dbzero/vendite/funzioni/fn_applica_cancellazione_fondo_fattura) — una primitiva riservata dietro tre verbi, ognuno col suo permesso; apre la porta delle righe contabili sulla riga
> * [vendite.fn_riallinea_figlia_fondo](/dbzero/vendite/funzioni/fn_riallinea_figlia_fondo) — riservata al proprietario: rifà totali e rate della fattura che riceve o perde un fondo, dopo che il verbo ha già chiesto il permesso
> * [vendite.fn_sync_contabili_fondo_fattura](/dbzero/vendite/funzioni/fn_sync_contabili_fondo_fattura) — una funzione del proprietario senza guard: conseguenza del ricalcolo della fattura, col perimetro sulla fattura figlia
> * [magazzino.trgfn_documento_interno_guard_stato_strada](/dbzero/magazzino/funzioni/trgfn_documento_interno_guard_stato_strada) / [magazzino.fn_documento_interno_blocca](/dbzero/magazzino/funzioni/fn_documento_interno_blocca) — la porta della registrazione dei documenti interni di magazzino, e la presa della testata che la spegne in ogni altro verbo
> * [script.fn_notify_permessi_catalogo](/dbzero/script/funzioni/fn_notify_permessi_catalogo) / [script.trgfn_notify_permessi_catalogo](/dbzero/script/funzioni/trgfn_notify_permessi_catalogo) — l'avviso al backend che il catalogo dei permessi è cambiato
> * [config.fn_pannello_scrivi](/dbzero/config/funzioni/fn_pannello_scrivi) / [config.fn_pannello_colonne_scrivibili](/dbzero/config/funzioni/fn_pannello_colonne_scrivibili) — il verbo del pannello di configurazione e le colonne che scrive
>
> **Vedi anche** — API e service backend:
>
> * [API tabelle di configurazione](/backend/core/manual/api_config_tables) — il pannello generico, col permesso chiesto sull'oggetto della tabella
>
> **Vedi anche** — guide correlate:
>
> * [Guida Soggetti & Ruoli Anagrafici](/guide/soggetti-e-ruoli-anagrafici) — il prerequisito anagrafico
> * [Architettura Multi-Face Auth](/guide/architettura-multi-face-auth) — il modello delle vesti
> * [Negozio dell'area clienti](/guide/negozio-area-clienti) — l'ordine che il cliente conferma da se'
> * [Contratto GUC `app.*`](/guide/contratto-guc-app) — i parametri di sessione PostgreSQL
> * [Risorse Umane e Accessi](/guide/risorse-umane-e-accessi) — il ciclo di vita degli operatori

---

## 1. Obiettivo

Definire un sistema di permessi per Zero ERP che sia:

- **scalabile** — nuovi moduli e azioni senza modifiche strutturali,
- **granulare** — controllo fino al singolo utente e singolo oggetto,
- **Circoscritto** — operativita' limitabile per emittente fiscale,
- **semplice da gestire** — pochi click per configurare un operatore,
- **coerente** — integrato con il modello soggetti/ruoli e schemi DB esistenti.

---

## 2. Concetti chiave

### 2.1 Area funzionale = Schema DB

Ogni schema del database corrisponde automaticamente a un'**area funzionale**.
Le API Django ereditano l'area dallo schema del model che servono.

| Schema DB     | Area funzionale | Esempi di oggetti                      |
| ------------- | --------------- | -------------------------------------- |
| `anagrafiche` | Anagrafiche     | soggetti, clienti, contatti, emittenti |
| `vendite`     | Vendite         | fatture, ordini, lotti                 |
| `shop`        | Negozio         | vetrina, categorie, richieste di prezzo |
| `acquisti`    | Acquisti        | ordini acquisto, DDT in ingresso       |
| `catalogo`    | Catalogo        | articoli, listini                      |
| `config`      | Configurazione  | parametri, tipi ruoli, qualifiche      |
| `contabilita` | Contabilita'    | movimenti, piano conti                 |
| `magazzino`   | Magazzino       | giacenze, movimenti magazzino          |
| `pagamenti`   | Pagamenti       | rimesse, incassi, scadenze             |
| `storico`     | Storico         | log, archivi                           |
| `core`        | Core            | funzioni dbops/scripts                 |

Questo mapping e' **automatico**: Django conosce lo schema di ogni model
dalla `Meta.db_table`. Nessuna configurazione manuale per il caso standard.

La tabella `config.area_model_overrides` (vedi sezione 4.3) e' il **catalogo
degli oggetti**: dice quali model si possono personalizzare per operatore e,
per ciascuno, a quale area appartengono. Un model fuori catalogo vale come
la sua area.

### 2.2 Tre livelli di accesso per area

| Livello      | Significato                                    |
| ------------ | ---------------------------------------------- |
| **TUTTO**    | CRUD completo su tutti gli oggetti dell'area   |
| **LETTURA**  | Solo visualizzazione (`view_*`)                |
| **BLOCCATO** | Nessun accesso, l'area non e' nemmeno visibile |

Questi tre livelli coprono il **90% delle esigenze quotidiane** e rendono
la configurazione di un operatore immediata: una riga per area, un radio button.

### 2.3 Azioni di processo (permessi puntuali)

Oltre al CRUD esistono azioni che richiedono abilitazione esplicita,
indipendentemente dal livello sull'area. Anche avendo TUTTO su vendite,
un operatore potrebbe non poter eseguire azioni critiche.

Esempi:

| Azione                 | Area      | Descrizione                                  |
| ---------------------- | --------- | -------------------------------------------- |
| `genera_fatture_lotti` | vendite   | Generazione delle fatture da un lotto        |
| `numera_fatture_lotti` | vendite   | Numerazione delle fatture di un lotto        |
| `recupera_numeri_fatture` | vendite | Recupero dei numeri di fatture numerate e mai inviate. Nessun profilo la riceve alla nascita |
| `correggi_fattura_numerata` | vendite | Correzione di una fattura numerata, tenendo numero e data. Nessun profilo la riceve alla nascita |
| `dichiara_fatture_inviate` | vendite | Dichiarazione a mano che una fattura numerata è stata inviata, quando è uscita per una strada che il programma non vede. Da lì il numero non si libera più. Nessun profilo la riceve alla nascita |
| `emetti_ddt`           | vendite   | Emissione o annullo di una bolla             |
| `registra_distinta`    | pagamenti | Registrazione contabile di una distinta      |
| `registra_magazzino`   | magazzino | Inventario, rettifica, trasferimento interno |
| `rispondi_prezzo_negozio` | shop   | Risposta o rifiuto a una richiesta di prezzo del negozio, e ripartenza dell'avviso al cliente. Distinta da `prezzo_override_manuale`, che è delle vendite |
| `vedi_agenda_reparto`  | pratiche  | Consultazione dell'agenda di tutto il reparto. Nessun profilo la riceve alla nascita |

Le azioni sono righe di `config.azioni_processo`, la sola sede del catalogo:
non hanno un legame con i permessi di Django (`auth_permission`). Ognuna ha un
**codename** unico in tutto il catalogo, scritto senza il nome dell'area
davanti, l'**area** a cui appartiene e il **livello minimo d'area** che chiede
(il tetto, §3). Il backend chiede un'azione per codename: la dichiara la view
per il metodo che la richiede, oppure la porta la riga del passaggio di stato
di un documento (§7.4). Un'azione che non serve più non si cancella: si spegne
(`attivo = false`), e il catalogo tiene la sua storia.

### 2.4 Ereditarieta' dal reparto

L'unita' organizzativa (reparto) definisce un **profilo di accesso di default**
che tutti gli operatori del reparto ereditano automaticamente.

**Scelta architetturale: ereditarieta', non template.**

Questo significa che:

- Modificando il profilo del reparto, **tutti gli operatori** del reparto
  vengono aggiornati automaticamente.
- Le eccezioni individuali (override per utente) hanno **sempre priorita'**
  sul profilo ereditato.
- Non serve manutenzione individuale quando cambia una policy aziendale.

> **ATTENZIONE:** modificare il profilo di un reparto ha impatto immediato
> su tutti gli operatori associati. Prima di cambiare il livello di un'area
> su un reparto con molti operatori, verificare che non ci siano conseguenze
> indesiderate. L'interfaccia di gestione dovrebbe mostrare il numero di
> operatori impattati prima di confermare la modifica.

---

## 3. Regola di risoluzione permessi

Quando un operatore tenta un'azione, il sistema risolve i permessi in due
tempi: prima trova il valore **specifico** della voce (l'oggetto o l'azione),
poi lo confronta con il livello della sua **area**. La regola generale e' che
**il livello dell'area e' un tetto**: un permesso specifico puo' solo
**restringere** quello della sua area, mai allargarlo. In assenza di
configurazione il default e' restrittivo.

Il livello di un'**area** si risolve cosi':

1. **Override individuale sull'area** — se esiste ed e' valido oggi, vale.
2. **Profilo** — altrimenti il livello che il profilo applicabile
   all'operatore (ad hoc, di reparto o di portale, in quest'ordine) da'
   a quell'area.
3. **Default sicuro** — se nessuna delle regole precedenti applica,
   l'accesso e' `BLOCCATO`.

Per un **singolo oggetto** (model):

1. **Valore specifico** — l'override individuale sull'oggetto, se esiste;
   altrimenti il livello dell'area.
2. **Tetto** — il risultato e' il **piu' restrittivo** fra il valore
   specifico e il livello dell'area dell'oggetto. Un override `TUTTO` su un
   oggetto di un'area in `LETTURA` vale `LETTURA`; un override `BLOCCATO`
   su un oggetto di un'area in `TUTTO` vale `BLOCCATO`.

L'area di un oggetto e' quella dichiarata nel catalogo degli oggetti
(`config.area_model_overrides`) o, se l'oggetto non e' a catalogo, quella
del suo schema. La decide sempre `script.fn_area_di_oggetto`, mai il
chiamante.

Per le **azioni di processo** la risoluzione e' binaria (l'azione puo' essere
solo concessa o negata):

1. **Valore specifico** — l'override individuale sull'azione se esiste,
   altrimenti l'abilitazione del profilo, altrimenti **negata**.
2. **Tetto** — l'azione e' concessa solo se, oltre al valore specifico, il
   livello dell'area dell'azione arriva al **livello minimo** che l'azione
   dichiara (`config.azioni_processo.livello_minimo_area`). Il minimo e'
   `TUTTO` per le azioni che scrivono, e puo' essere `LETTURA` per una di
   sola consultazione. Con l'area `BLOCCATO` nessuna di queste azioni e'
   concessa.

⭐ **Un'azione puo' non avere un tetto.** Alcune azioni stanno in un'area ma
le usa chi lavora in altre: spedire una mail (`invia_email`) sta nell'area
della configurazione, dove sta la posta, ma lo fa chi lavora sulle vendite,
sugli acquisti, sul magazzino, e non ha un livello su quell'area. Per queste
azioni il minimo dichiarato e' `BLOCCATO`, che si legge «nessun tetto»:
l'azione vale per chi ce l'ha abilitata (override o profilo), qualunque sia
il suo livello sull'area, anche chiusa. Non e' un'azione «per tutti»: resta
negata a chi non ce l'ha. E non e' mai «limitata dall'area».

Il tetto vale **da qualunque parte venga** il valore specifico: override
individuale o profilo.

⭐ **Un override fermato dal tetto non si cancella: resta scritto e
dormiente.** Torna valido da solo quando l'area si riapre — perche' scade un
override d'area, cambia il profilo o cambia il reparto. Per questo nessuna
regola rifiuta, in scrittura, un override piu' permissivo della sua area: il
livello dell'area puo' cambiare dopo. Il pannello permessi dell'operatore
mostra queste voci con l'etichetta «limitata dall'area».

ℹ️ Il **super admin** precede il tetto e passa su tutto cio' che il catalogo
ha. Un'area che `config.aree_funzionali` non ha, un'azione che
`config.azioni_processo` non ha, un'azione **ritirata** e un'area **spenta**
(`attivo = false`) sono negate anche a lui: un nome sbagliato in un chiamante
si vede con qualunque utente, e cio' che e' spento e' spento per tutti. Con
l'area si chiudono le sue azioni, anche quelle senza tetto, e i suoi oggetti: anche un oggetto
la cui area, quella che gli assegna `script.fn_area_di_oggetto`, il catalogo non ha. Restano prima
di tutto anche il controllo di contesto (una sessione che non e' di veste
operatore non ha livelli) e l'identita' operatore attiva.

La catena col tetto ha una **sede sola** a DB:
[script.fn_get_permessi_effettivi_azioni](/dbzero/script/funzioni/fn_get_permessi_effettivi_azioni)
per le azioni e
[script.fn_get_permessi_effettivi_oggetti](/dbzero/script/funzioni/fn_get_permessi_effettivi_oggetti)
per gli oggetti. Le leggono i resolver puntuali usati dal backend
(`fn_check_azione_processo`, `fn_resolve_livello_oggetto`), le mappe che
`/me/` consegna al frontend e il pannello permessi. Il frontend non ricalcola
la catena: legge i livelli gia' risolti.

Anche la catena d'area ha una sede sola,
[script.fn_get_permessi_effettivi_aree](/dbzero/script/funzioni/fn_get_permessi_effettivi_aree):
la leggono il livello su un'area (`fn_resolve_livello_area`), la mappa d'area
di `/me/` (`fn_get_user_permissions_map`) e il riepilogo della lista operatori.
Oltre al livello dice se sull'area c'e' una scelta di qualcuno (un override o
un profilo) o solo il default. E il confronto «il livello arriva al minimo» e'
scritto una volta,
in [script.fn_livello_arriva_al_minimo](/dbzero/script/funzioni/fn_livello_arriva_al_minimo):
lo leggono il tetto d'area sulle azioni e i guard dei verbi.

Un livello cambiato mentre l'operatore lavora lo applica **subito** il backend,
alla chiamata dopo. Lo schermo lo sa quando rilegge `/me/`, e lo rilegge in tre
momenti: al primo rifiuto per un livello, all'apertura di una creazione che
scrive anche altri oggetti (un cliente con i suoi indirizzi e contatti) e quando
la pagina torna in primo piano. Fino al 2026-12-12 lo rileggeva solo al login e
al ricaricamento: un pulsante restava acceso su un permesso gia' tolto, e
l'operatore se ne accorgeva al salvataggio.

> Il default e' sempre il piu' restrittivo: se non c'e' configurazione,
> l'accesso e' negato.

---

## 4. Modello dati

### 4.1 Tabella `config.aree_funzionali`

> Struttura completa: [aree_funzionali](/dbzero/config/tabelle/aree_funzionali)

Catalogo delle aree funzionali del sistema. Ogni riga mappa uno schema DB
a un'area logica con codice, descrizione e ordinamento per l'interfaccia.

**A cosa serve:** e' la tabella di riferimento per tutte le regole di accesso.
Un'area nuova e' un modulo nuovo: nasce nel seed del database (il CSV della
tabella) insieme al suo schema, e da quel momento e' configurabile nei profili
reparto e negli override utente.

⛔ **Non si modifica dal pannello di configurazione.** `schema_db` e' la chiave
con cui si risolvono i livelli: cambiarla stacca profili e override di
un'area intera. Per questo la tabella sta nelle tendine ma non nel pannello
(§7.5), come i profili di accesso.

**Un'area spenta** (`attivo = false`) e' chiusa a tutti, super admin compreso
(§3). Si spegne solo quando niente di attivo la usa piu', e si riaccende dallo
stesso CSV: dall'applicazione nessuno puo' chiudersi fuori.

⛔ **E non si modifica dall'applicazione.** La possiede il CSV: il nome
dell'area (`descrizione`) e l'ordine (`ordinamento`) si cambiano li', e il
migrate successivo li porta in tutte le schermate dei permessi. L'applicazione
la legge soltanto: e' fra le tabelle in sola lettura per l'app (§7.4).

**Esempio di uso:** per ottenere l'elenco delle aree attive utilizzabili
nell'interfaccia di configurazione, si filtra per quelle contrassegnate come
attive e si ordina in base al campo di ordinamento per mantenere la
presentazione coerente fra maschere e menu.

### 4.2 Tabella `config.azioni_processo`

> Struttura completa: [azioni_processo](/dbzero/config/tabelle/azioni_processo)

Registro delle azioni di processo gestibili nell'interfaccia permessi.
Ogni azione e' collegata a un'area funzionale e al `codename` del permesso
Django corrispondente (`auth_permission`).

**A cosa serve:** rende visibili all'interfaccia di gestione le azioni definite
nel codice Django (`Meta.permissions`). Il flag `pericolosa` segnala le azioni
che richiedono conferma aggiuntiva (es. generazione massiva fatture).

**Esempio di uso:** per popolare una maschera di sole azioni pericolose
raggruppate per area, si interroga la tabella incrociata con
`aree_funzionali` e si filtra sul flag di pericolosita' oltre a quello
di attivazione. Il risultato tipico e' una lista ordinata per area e poi
per descrizione dell'azione.

⛔ **Non si modifica dall'applicazione.** La possiede il CSV, come le aree
(§4.1): un'azione nuova nasce nel seed insieme al codice che la applica, e
l'area e il livello minimo d'area di un'azione si cambiano li'. Il livello
minimo decide il permesso di tutti quelli che hanno l'azione: per questo la
tabella e' in sola lettura per l'app (§7.4).

### 4.3 Tabella `config.area_model_overrides`

> Struttura completa: [area_model_overrides](/dbzero/config/tabelle/area_model_overrides)

Il catalogo degli oggetti. Ogni riga e' un model (app label e nome) con due
informazioni:

* **l'area a cui appartiene**. Di norma coincide con lo schema; un model
  si assegna a un'area diversa nel CSV del catalogo, scegliendola fra le
  aree funzionali, e da quel momento la risoluzione dei permessi usa quella;
* **se e' riservato**. Un oggetto riservato e' a catalogo ma non si
  personalizza per operatore: sono le tabelle del kernel dei permessi
  (profili, binding, gli override stessi, le identita' digitali, lo scope
  emittenti), dove un override aprirebbe un blocco ricorsivo — un
  amministratore che si toglie da solo il diritto di rimediare.

⭐ **Un override per oggetto esiste solo per un oggetto a catalogo e non
riservato**, e lo garantisce il database: qualunque percorso di scrittura
che provi a salvarne uno diverso viene rifiutato. Un oggetto fuori catalogo
— per esempio la chiave di una tabella del pannello di configurazione —
vale come la sua area.

**Quando un oggetto entra a catalogo.** Solo quando **tutte** le porte che
applicano il livello lo chiedono: le rotte del backend, i pulsanti del
frontend e, per le tabelle del pannello, il verbo di scrittura. Un oggetto a
catalogo che una porta non chiede e' un override che mente: il pannello lo
mostra, e quella porta risponde con il livello dell'area. Per la stessa
ragione il **billing account non e' a catalogo**: si gestisce dentro la
scheda cliente, e il suo permesso e' sempre quello del cliente.

⛔ **Non si modifica dall'applicazione.** La possiede il CSV, come le aree
(§4.1) e le azioni (§4.2). Spostare un oggetto in un'area dove un operatore ha
`TUTTO`, o togliere il riservato a una tabella del kernel, cambierebbe i
permessi di tutti: il catalogo e' in sola lettura per l'app (§7.4).

**Le relazioni fra oggetti.** Un oggetto puo' essere un pezzo di altri, come gli
indirizzi lo sono di un cliente e di un fornitore. Il legame sta in
[area_model_relations](/dbzero/config/tabelle/area_model_relations), e serve a
mostrare il figlio accanto ai suoi padri nella matrice dei permessi.

* ⭐ **Il padre raggruppa, non limita**: il livello del figlio resta il suo
  override sotto il tetto della sua area (§3), qualunque sia il livello del padre.
* Un figlio puo' avere piu' padri, tutti della **stessa area**. I livelli sono due:
  un figlio non e' mai padre.
* Indirizzi, contatti e conti bancari stanno sotto il soggetto, il cliente, il
  fornitore, il reseller e il vettore. Il PSP e' un ruolo come gli altri, ma sta nell'area
  Pagamenti, quindi non e' un loro padre. Un ruolo nuovo che entra a catalogo in
  Anagrafiche porta con se' le sue relazioni.
* La possiede il CSV, come il catalogo.

**Le porte di un sotto-oggetto: anche la nascita del padre.** Indirizzi
(`anagrafiche.indirizzo`, del soggetto e del ruolo), contatti
(`anagrafiche.contatto`) e conti bancari (`anagrafiche.conto_bancario`) hanno il
loro livello, che vale **da qualunque scheda** li si apra:

* le rotte e il drawer del figlio chiedono il livello del figlio, non quello del
  soggetto, del cliente o del fornitore;
* ⭐ **una rotta che fa nascere il padre chiede `TUTTO` anche sui figli che
  scrive** (`<metodo>_figli_scritti`, §6.2): un soggetto nasce col suo contatto, un
  ruolo con la copia degli indirizzi obbligatori. Vale sempre, anche se la richiesta
  non porta figli. Il cambio di natura di un soggetto lo chiede solo quando porta
  indirizzi: senza, il soggetto si modifica anche con gli indirizzi in lettura;
* la scheda del padre **non restituisce** i figli che per chi legge sono `BLOCCATO`:
  li dà vuoti, e lo schermo dice che l'accesso e' bloccato, non che non ce ne sono;
* scegliere un indirizzo da un altro dominio (il magazzino, un documento di
  vendita) e' una lettura: basta `LETTURA`, con `BLOCCATO` la scelta e' spenta.

⚠️ Il livello dei sotto-oggetti lo applicano le rotte e i pulsanti, non il database:
le scritture di `anagrafiche` non passano da un verbo con guard (§7.4). Un processo
o un collegamento diretto al database non lo incontra. Fa eccezione l'approvazione di
una domanda d'iscrizione: `anagrafiche.fn_approva_iscrizione` chiede da se' `TUTTO`
sul cliente, sull'indirizzo e sul contatto.

**Esempio di uso:** l'amministratore vuole che un operatore del reparto
Vendite, che ha `TUTTO` sull'area, veda le offerte in sola lettura. Sceglie
l'oggetto «offerta commerciale» fra quelli personalizzabili e gli assegna
`LETTURA`: l'operatore continua a lavorare su fatture e preventivi, e sulle
offerte trova i pulsanti di modifica spenti e l'API che rifiuta le
scritture.

### 4.4 Tabella `config.profili_accesso_aree`

> Struttura completa: [profili_accesso_aree](/dbzero/config/tabelle/profili_accesso_aree)

Cuore dell'ereditarieta': definisce il livello di accesso (`TUTTO`, `LETTURA`,
`BLOCCATO`) che ogni profilo (REPARTO, PORTALE, AD_HOC) ha su ciascuna
area funzionale. Per i profili di tipo REPARTO, tutti gli operatori del
reparto bound al profilo via `profili_accesso_bindings` ereditano
questi livelli automaticamente.

**Esempio di uso:** per il reparto Amministrazione, la configurazione
tipica prevede livello `TUTTO` sull'area Vendite (gli amministrativi
emettono fatture) e livello `LETTURA` sull'area Acquisti (possono
consultare ordini e DDT di ingresso ma non modificarli). Il profilo
REPARTO `REPARTO_AMM` (collegato all'unita organizzativa via
`profili_accesso_bindings.unita_organizzativa_id`) registra una riga
in `profili_accesso_aree` per ciascuna coppia profilo/area, e tutti gli
operatori del reparto ereditano automaticamente questi livelli senza
ulteriori configurazioni.

Quando serve rivedere il profilo completo di un reparto, si consulta
questa tabella filtrata per `profilo_accesso_id` e ordinata per area:
il risultato e' la "scheda permessi" del profilo, pronta per essere
mostrata in interfaccia o esportata in audit.

### 4.5 Tabella `config.profili_accesso_azioni`

> Struttura completa: [profili_accesso_azioni](/dbzero/config/tabelle/profili_accesso_azioni)

Azioni di processo abilitate a livello di profilo. Funziona in coppia con
`profili_accesso_aree`: il livello area controlla il CRUD, questa tabella
controlla le azioni puntuali.

**Esempio di uso:** per abilitare la generazione fatture al reparto
Amministrazione, si registra il profilo con riferimento al
`profilo_accesso_id` (REPARTO_AMM), all'azione identificata dal suo
codename Django (es. `genera_fattura`) e al flag di abilitazione. Da
quel momento tutti gli operatori del reparto vedranno il pulsante di
generazione attivo senza ulteriori override individuali.

**Chi scrive i profili e i loro legami.** Il legame dice chi ha un profilo, il
contenuto del profilo (le sue aree e azioni) dice che cosa concede: scrivere l'uno o
l'altro e' dare poteri. Per questo `config.profili_accesso`, `profili_accesso_aree`,
`profili_accesso_azioni` e `profili_accesso_bindings` sono in sola lettura per
l'applicazione (§7.4), e li scrivono i verbi del SUPER_ADMIN:
`config.fn_scrivi_profilo_accesso` il profilo con aree e azioni,
`config.fn_lega_profilo_identita` / `fn_slega_profilo_identita` il legame di
un'identita', `config.fn_lega_profilo_reparto` / `fn_slega_profilo_reparto` quello di
un reparto. Ognuno chiede il SUPER_ADMIN nella prima riga. La creazione di un
operatore lega il profilo SUPER_ADMIN dentro lo stesso verbo
(`anagrafiche.fn_crea_operatore`), che chiede anche lui il SUPER_ADMIN. Un legame
verso il profilo SUPER_ADMIN scritto direttamente, che farebbe un amministratore,
si ferma sul privilegio.

### 4.6 Tabella `config.user_override_aree`

> Struttura completa: [user_override_aree](/dbzero/config/tabelle/user_override_aree)

Override individuale per utente su un'area funzionale. Sovrascrive il profilo
ereditato dal reparto. Supporta validita' temporale (`valido_dal`, `valido_al`)
per deleghe o restrizioni temporanee.

**Esempio di uso:** una delega temporanea per sostituire il responsabile
acquisti in ferie si registra come override individuale sull'area
Acquisti, livello `TUTTO`, con motivo esplicito (es. "Delega
sostituzione ferie responsabile acquisti") e validita' limitata al
periodo di assenza (es. dall'1 al 31 marzo). Superata la data di fine,
l'override decade automaticamente e l'utente torna al livello ereditato
dal reparto.

### 4.7 Tabella `config.user_override_oggetti`

> Struttura completa: [user_override_oggetti](/dbzero/config/tabelle/user_override_oggetti)

Override individuale per utente su un singolo model/oggetto, il livello di
granularita' piu' fine. **Restringe** il livello dell'area, non lo allarga
(§3): un override piu' permissivo dell'area resta scritto ma vale il livello
dell'area finche' l'area non si riapre.

**Esempio di uso:** un operatore junior dell'area Anagrafiche con
livello `TUTTO` generale, ma che non deve poter modificare i clienti,
riceve un override individuale sul model specifico `anagrafiche.clienti`
a livello `LETTURA`, con motivo descrittivo (es. "Operatore junior:
puo' vedere i clienti ma non modificarli"). L'override vale solo per
quel model: tutti gli altri model dell'area restano con il livello del
profilo del reparto. Chi ha `TUTTO` sul cliente e `BLOCCATO` sul conto bancario
lavora sulla scheda del cliente e non ne vede i conti (§4.3).

### 4.8 Tabella `config.user_override_azioni`

> Struttura completa: [user_override_azioni](/dbzero/config/tabelle/user_override_azioni)

Override individuale per azioni di processo. Sovrascrive l'abilitazione
ereditata dal profilo. Utile per concedere o negare azioni specifiche
a singoli operatori. ⚠️ Una concessione vale solo se l'area dell'azione
arriva al minimo che l'azione dichiara (§3): sotto un'area chiusa l'override
resta scritto e dormiente.

**Esempio di uso:** se un operatore di un reparto a cui l'azione non e'
stata abilitata deve comunque poter approvare fatture, si registra un
override individuale sull'azione (identificata dal suo codename Django),
con abilitazione positiva e motivo (es. "Autorizzato dal responsabile
vendite"). Il motivo e' obbligatorio, come per ogni override: vedi qui sotto.

**Chi scrive gli override.** Un override utente da' a una persona un potere
che il suo profilo non le da': un operatore che potesse scriverne uno per se'
si alzerebbe il livello da solo. Per questo le tre tabelle
(`user_override_aree`, `user_override_oggetti`, `user_override_azioni`) sono in
sola lettura per l'applicazione (§7.4), e le scrivono i verbi del SUPER_ADMIN:
`config.fn_imposta_override_aree`, `config.fn_imposta_override_oggetti` e
`config.fn_imposta_override_azioni`. Ognuno chiede il SUPER_ADMIN nella prima
riga, come la schermata di amministrazione, e **sostituisce l'elenco** degli
override di un utente con quello che riceve: l'elenco vuoto toglie tutte le
eccezioni di quel tipo. I tre verbi scrivono attraverso una primitiva sola,
`config.fn_applica_imposta_override`, che l'applicazione non esegue: le regole
di una voce stanno li', una volta per le tre tabelle.

**Ogni override ha un motivo.** L'audit dice chi ha scritto l'eccezione e
quando; *perche'* lo dice solo il motivo, e un'eccezione ai permessi che
nessuno sa piu' spiegare e' un'eccezione che nessuno osa togliere. Per questo
la primitiva rifiuta una voce senza un motivo di testo non vuoto
(`E_OVERRIDE_MOTIVO_OBBLIGATORIO`, sul campo `motivo`) e lo scrive ripulito
dagli spazi. Vale per le tre tabelle e anche per la voce che **toglie**
(`BLOCCATO`, `abilitata = false`): una restrizione e' un'eccezione al profilo
quanto una concessione. Togliere una voce, invece, non chiede motivo: tolta
l'eccezione resta il profilo, che non ha niente da spiegare, e chi l'ha tolta
lo dice lo storico.

La regola sta nella primitiva e non sulle colonne, che restano facoltative: le
righe scritte prima della regola possono non avere il motivo. La riscrittura
dell'elenco di quell'utente, che le rimanda tutte, lo chiede anche per loro: la
schermata dei permessi chiede un motivo al salvataggio e lo scrive sulle voci
cambiate e su quelle che non l'hanno. Lo stesso vale per i builder dei pgTAP,
che riscrivono le voci che l'utente ha gia'.

### 4.9 Tabella `config.user_emittenti_fiscali`

> Struttura completa: [user_emittenti_fiscali](/dbzero/config/tabelle/user_emittenti_fiscali)

Ambito operativo: l'assegnazione fra operatore ed emittente fiscale e' **1-a-1**
(`UNIQUE (auth_user_id)`), e la regola e' **fail-closed**: se l'operatore non ha
righe **non vede nessun emittente** — la riga mancante e' un errore di
configurazione, non un permesso. L'unico attore legittimamente multi-emittente e'
il `SUPER_ADMIN`, che passa da `fn_is_super_admin` e non da questa tabella.

**Esempio di uso:** per abilitare un operatore sull'emittente 3, il SUPER_ADMIN
gli assegna l'emittente col verbo `script.fn_change_user_emittenti_scope`, che
scrive la riga con `auth_user_id` ed `emittente_fiscale_id`. Ogni tentativo di
operare su un emittente diverso viene bloccato: a livello di policy per le
letture, e per difesa in profondita' dai trigger DB sulle scritture.

**Chi la scrive.** Scrivere la riga e' dare l'accesso a un'azienda, toglierla e'
toglierlo: per questo il verbo chiede il SUPER_ADMIN nella prima riga (§7.4). La
riga di un utente acceso si toglie solo dalla porta del verbo; l'emittente di una
riga non si cambia (lucchetto di colonna), si sposta togliendo la riga e
scrivendone un'altra. La tabella e' in sola lettura per l'applicazione: un `INSERT`
diretto, che a un operatore senza riga darebbe un'azienda, si ferma sul privilegio.
L'utente tecnico di un processo riceve la sua azienda alla nascita, dal verbo
`script.fn_crea_utente_tecnico`, che chiede anch'esso il SUPER_ADMIN.

Chi resta senza assegnazione si conta in `dbops.vw_operatori_senza_emittente`, che
**deve restare a zero righe**.

---

## 5. Separazione delle responsabilita'

| Livello                | Responsabilita'                                                    | Dove                                  |
| ---------------------- | ------------------------------------------------------------------ | ------------------------------------- |
| **Django/DRF**         | Autenticazione, enforcement permessi sulle API, scope emittente nelle letture | Permission classes, repository (`add_emittente_scope_condition`) |
| **DB (config/script)** | Source of truth per profili, aree, override, ambito emittente      | Tabelle config, ENUM, funzioni script |
| **DB (trigger)**       | Defense-in-depth: vincoli di coerenza, guard su ambito emittente   | Trigger sulle tabelle operative       |
| **DB (verbi)**         | Il permesso applicato alla scrittura, dove il dominio lo adotta    | Funzioni di scrittura con guard (§7.4) |

Il flusso di una richiesta attraversa, nell'ordine, cinque passaggi:

1. **Autenticazione DRF** — validazione del token JWT e identificazione
   dell'utente.
2. **Permission class principale** — risolve il livello di accesso
   sull'area/oggetto richiesto: override sull'oggetto, poi il livello
   dell'area (override o profilo) come tetto (§3).
3. **Permission class delle azioni** — per le azioni di processo,
   verifica l'abilitazione considerando profilo, eventuali override
   individuali e il tetto dell'area dell'azione.
4. **Scope emittente nella lettura** — il repository aggiunge alla query
   la condizione sul perimetro dell'utente (BB `add_emittente_scope_condition`,
   che legge `script.fn_get_emittenti_scope_*`); sulle tabelle del perimetro
   la RLS applica la stessa regola dal DB.
5. **View/Serializer** — esegue la logica applicativa; ogni eventuale
   tentativo di operare fuori perimetro viene intercettato come
   ulteriore difesa dai trigger DB al momento di INSERT/UPDATE. Sulle
   tabelle chiuse all'applicazione la scrittura passa dal **verbo**, che
   ricontrolla il permesso (§7.4).

---

## 6. Enforcement Django

> **L'enforcement non assume "un utente = un operatore interno".** Il sistema
> riconosce quattro vesti applicative (operatore, cliente, fornitore portale,
> api client) e determina la veste corrente dalla **sessione JWT** (claim
> `identita_id`). La veste del cliente e' una sola, `CLIENTE`, che si entri dal
> portale o dallo shop, e appartiene a un'azienda: chi e' cliente di due aziende ha
> due vesti. I nomi di prima, `CLIENTE_PORTALE` e `SHOP_CUSTOMER`, restano nel tipo
> ma sono ritirati: chi li scrive riceve `E_RUOLO_APPLICATIVO_RITIRATO`. La
> risoluzione dei permessi e' la stessa per tutte le vesti, ma la **sorgente** del
> profilo di accesso cambia: reparto per gli operatori, profilo preset per il
> cliente e per il fornitore.
> Riferimento: [Architettura Multi-Face Auth](/guide/architettura-multi-face-auth).

### 6.1 Funzione di risoluzione permessi (cuore del sistema)

Il `PermissionResolver` e' il componente centrale lato backend che, dato
un utente autenticato (con identita attiva) e una richiesta, calcola il
livello di accesso effettivo seguendo la catena descritta in sezione 3.

**Ingressi del resolver:**

* `auth_user_id` (dalla richiesta autenticata)
* `identita_id` (dal JWT claim custom `identita_id`)
* `ruolo_applicativo` (dalla riga `identita_digitali` corrente)
* `area` o `azione` oggetto della verifica

La tripla `(auth_user_id, identita_id, ruolo_applicativo)` e' necessaria
perche' un `auth_user` puo' avere piu' identita attive in vesti diverse:
il resolver deve sapere per conto di **quale veste** si sta risolvendo.

**Cosa fa, in pratica:**

* **Mappa livello → verbi HTTP.** `TUTTO` ammette view/add/change/delete;
  `LETTURA` ammette solo view; `BLOCCATO` non ammette nulla. E' il
  traduttore fra la terminologia di business (livello di accesso) e i
  permessi tecnici Django.
* **Risoluzione del profilo di accesso.** Il resolver interroga l'helper
  DB `script.fn_get_profili_accesso_applicabili(auth_user_id)` che
  restituisce l'elenco dei `profili_accesso` applicabili, uniti da tre
  sorgenti in ordine di priorita' (dal piu' specifico al piu' generale):
  1. **Binding AD_HOC**: un profilo agganciato direttamente alla
     specifica `identita_digitale` (override massima priorita'). ⛔ Solo
     su una veste `OPERATORE`, come il `SUPER_ADMIN`: fuori dall'operatore una
     persona ha una veste per soggetto e per azienda, e un profilo personale
     raccolto per credenziale e tipo varrebbe per tutte
     (`E_PROFILO_PERSONALE_SOLO_OPERATORE`)
  2. **Binding per reparto**: profilo ereditato dall'unita' organizzativa
     (solo per OPERATORE; richiede catena `identita → risorsa_umana → UO`)
  3. **Binding per ruolo applicativo**: profilo di default della veste
     (`CLIENTE_STANDARD` per `CLIENTE`, `FORNITORE_PORTALE_STANDARD` per
     `FORNITORE_PORTALE`; sulla veste `OPERATORE`, un profilo base per tutti gli
     operatori). Un ruolo ritirato non si lega a un profilo: lo rifiuta il
     vincolo `chk_profili_accesso_bindings_ruolo_non_ritirato`

  Per i permessi da operatore contano solo i profili della veste
  `OPERATORE`: un operatore che e' anche cliente non porta nei suoi
  permessi il profilo della veste cliente. Per ogni area e azione vince il
  profilo di priorita' piu' bassa, e sotto una veste ce n'e' al massimo uno
  per priorita'. La regola sta in `script.fn_get_permessi_ereditati_aree` /
  `_azioni`, che servono sia i resolver sia la colonna «ereditato» del
  pannello permessi.
* **Risoluzione livello su area.** Prende il livello dal profilo piu'
  specifico applicabile (tabella `profili_accesso_aree`). Se esistono
  override individuali sull'area (`user_override_aree`), questi prevalgono
  rispettando la finestra temporale `valido_dal`/`valido_al`. Default
  sicuro: `BLOCCATO`.
* **Risoluzione livello su oggetto (model).** L'override sul singolo
  model (`user_override_oggetti`) vale al posto del livello dell'area, ma
  sotto il suo tetto (§3): puo' solo **restringere**. Un operatore puo'
  avere `TUTTO` sull'area Anagrafiche e `LETTURA` solo sul model
  `clienti`; un override `TUTTO` sui `clienti` con l'area in `LETTURA`
  vale `LETTURA`. Se non esiste override sul model, vale il livello
  dell'area.
* **Verifica azione di processo.** Prima gli override individuali
  sull'azione (`user_override_azioni`), poi la configurazione dal
  profilo (`profili_accesso_azioni`); in assenza di entrambi l'azione
  e' negata. Anche concessa, l'azione passa solo se l'area arriva al
  livello minimo che l'azione dichiara (§3).
* **SUPER_ADMIN bypass.** Se l'identita dell'utente ha un binding attivo a
  un profilo di tipo `SUPER_ADMIN`, la risoluzione restituisce `TUTTO`
  su ogni area a catalogo e accesa e sui suoi oggetti, e concede ogni azione
  non ritirata di quelle aree, senza consultare il resto della catena.
  L'helper `script.fn_is_super_admin(auth_user_id)` espone il check in
  un'unica query STABLE. Il profilo e' di una **persona**: non si lega mai
  all'identita' tecnica di un processo (`E_SUPER_ADMIN_SU_VESTE_TECNICA`), e
  il check non la conta.

**Punti di attenzione:**

* Il resolver non distingue fra vesti nel meccanismo: la catena "override →
  profilo → default" e' identica per operatore e portale. Cio' che cambia
  e' la **sorgente del profilo** (reparto vs preset per ruolo applicativo
  vs ad-hoc).
* Ogni lettura rispetta la finestra temporale degli override: un
  override scaduto non viene applicato, e un override futuro non ha
  effetto fino alla sua data di inizio.
* Il resolver e' di sola lettura: non modifica mai le tabelle config.
  E' invocato ad ogni richiesta API; per questo le query sono ottimizzate
  con indici mirati, l'helper `fn_get_profili_accesso_applicabili`
  restituisce un set unificato, e la mappa finale permessi viene
  calcolata una sola volta per richiesta (cache per-request).
* **La cache fra una richiesta e l'altra, e chi la svuota.** Il backend
  conserva i permessi risolti per qualche minuto (cache Redis, per utente).
  Quando qualcosa li cambia, la cache va svuotata subito, altrimenti per
  quei minuti l'utente lavora coi permessi vecchi. Chi la svuota dipende da
  cosa è cambiato:

  | Cosa cambia | Chi avvisa | Cosa si svuota |
  | --- | --- | --- |
  | un override dell'utente, dal pannello | l'applicazione stessa | quell'utente |
  | il profilo di un reparto, dal pannello | l'applicazione stessa | il reparto |
  | il reparto di una persona | il database (canale `cambio_reparto`) | quell'utente |
  | il catalogo o i profili: aree, azioni (anche il loro livello minimo d'area), oggetti, profili e loro legami | il database (canale `permessi_catalogo`) | tutti |

  ⭐ Gli avvisi del database partono **da qualunque scrittore**: applicazione,
  aggiornamento del seed al migrate, correzione a mano. Partono al commit e
  non partono se la scrittura viene annullata. Li raccoglie il processo
  sempre acceso `listen_permessi`, che a ogni avvio e a ogni riconnessione
  svuota comunque la cache di tutti: un avviso partito mentre il processo era
  fermo (per esempio un migrate fatto col backend spento) è perso, perché il
  database non lo conserva.
  ⚠️ Con `listen_permessi` fermo, ciò che avvisa il database (ultime due righe
  della tabella) arriva solo alla scadenza della cache: una revoca può restare
  servita fino a `PERMISSIONS_CACHE_TTL` secondi (300 di default).
  ⚠️ Una correzione a mano su una tabella **per utente** (per esempio
  l'identità digitale) non avvisa nessuno: dopo, si chiama
  `script.fn_notify_permessi_catalogo('manuale')`, che svuota la cache di
  tutti.

### 6.2 Permission class DRF

Ci sono tre permission class, una per ciascun namespace API, e tutte chiedono la
veste corrente allo stesso `PermissionResolver`. Le view del pannello di amministrazione
ne usano una quarta, descritta sotto le tre:

* **`ZeroERPPermission`** — per le rotte di dominio, `/api/v1/<dominio>/` (operatori interni)
* **`PortaleBasePermission`** — per `/api/v1/portale/` (clienti, fornitori)
* **`ShopBasePermission`** — per `/api/v1/shop/` (endpoint pubblici; nessuna veste
  autenticata è ammessa oggi)

Nessuna contiene logica di business:

* `ZeroERPPermission` traduce l'azione DRF in una richiesta di verifica
  area/azione, e la decide il resolver;
* `PortaleBasePermission` e `ShopBasePermission` verificano solo che la **veste
  corrente** sia ammessa in quel namespace (es. la prima rifiuta un JWT con
  `ruolo_applicativo = OPERATORE`). Non controllano area né azione: quali righe
  si vedono lo decide la RLS (§6.3).

⛔ In `ZeroERPPermission` la rotta senza area (`skip_area_check`) è aperta alla sola veste `OPERATORE`.
Le altre vesti passano solo dove la view dichiara `ogni_veste = True`: le rotte su sé stessi, elencate in
`test_skip_area_check_registro` (Q-PROFILO-1, Tid 2026-12-12). Prima lo skip apriva a chiunque fosse
autenticato, e da quando un cliente ha un token suo voleva dire anche al cliente.

**Come funziona `ZeroERPPermission`:**

* **Mapping azione DRF → verbo.** `list` e `retrieve` richiedono `view`,
  `create` richiede `add`, `update` e `partial_update` richiedono
  `change`, `destroy` richiede `delete`. Questo tipo di accesso e' poi
  confrontato con i verbi ammessi dal livello (TUTTO/LETTURA/BLOCCATO).
* **Il superuser Django non concede niente.** Il flag `is_superuser` di
  Django non apre nessuna porta: l'unico privilegio d'amministrazione è il
  profilo `SUPER_ADMIN`, che il database vede (`script.fn_is_super_admin`) e
  che le funzioni di risoluzione trattano già come «tutto». Un secondo
  privilegio che il database non conosce farebbe passare un endpoint e poi
  fermare il verbo che quell'endpoint chiama.
* **Azioni custom.** Se la view dichiara un permesso esplicito per
  l'azione (es. route "genera-fatture" con `genera_fatture_permission
  = 'genera_fattura'`), la permission class chiama direttamente la
  verifica azione di processo.
* **Azioni CRUD standard.** Per le azioni CRUD si risale al model del
  queryset, si determina l'area funzionale (tramite `app_label`/
  `model_name`) e si consulta il livello effettivo. Il livello viene
  quindi tradotto in insieme dei verbi ammessi: se il verbo richiesto
  non e' nell'insieme, l'accesso e' negato.

**La quarta: `IsAdminZeroERP`, per le view di amministrazione.** Le view che
ereditano da `AdminAPIView` (il pannello Amministrazione software) passano da
`IsAdminZeroERP`, che decide una cosa sola: l'utente ha il profilo
`SUPER_ADMIN`, altrimenti 403. Non consulta aree né azioni di processo.
⛔ Per questo un `<metodo>_permission` su una view di amministrazione **non lo
valuta nessuno**: chi arriva è già `SUPER_ADMIN`, che le azioni le ha tutte, e
chi non lo è non arriva. Una riga di `config.azioni_processo` nominata solo da
una view di amministrazione non concede niente a nessuno. Se un verbo deve
aprirsi a un operatore, la view passa a `DomainAPIView`, con l'`area_funzionale`
e il `<metodo>_permission`; finché resta di amministrazione, l'azione a catalogo
è solo la sede per quel giorno, e la view lo dichiara (es. `processo_avvia`, su
«Esegui ora» dei processi).

**I presidi.** Tre test tengono allineate le azioni dichiarate, il catalogo e chi
le legge (`backend/apps/core/tests/db/test_azioni_processo_dichiarate_e_lette.py`):

* **P-1** — una view che `ZeroERPPermission` non valuta non dichiara né un
  `<metodo>_permission` né un `<metodo>_passaggio`; e una view che la catena
  valuta li dichiara solo sulle chiavi che serve (il metodo HTTP che implementa,
  o l'action del viewset). ⛔ La catena legge la dichiarazione con la chiave
  della richiesta: un `post_permission` su una view che serve solo `DELETE` non
  lo chiede nessuno, e il gesto ricade sul livello d'area (il caso di
  `ApiFondoFatturaDelete`, corretto il 2026-11-14);
* **P-2** — ogni azione dichiarata da una view, e ogni azione passata a
  `PermissionResolver.check_azione`, è un `permission_codename` attivo del seed
  di `config.azioni_processo`. Un argomento di `check_azione` che non è un
  letterale né una costante di modulo è un rosso, salvo che la funzione che lo
  inoltra sia dichiarata nel test con la provenienza dei suoi valori;
* **P-3** (sul DB vero) — ogni azione attiva ha almeno un lettore: il backend,
  una riga di una matrice di transizioni (ogni colonna
  `azione_processo_codename` di una tabella, trovata per nome; una vista non è
  una matrice), il corpo di una funzione del
  database, oppure una riga del registro delle azioni seminate prima del loro
  verbo, col motivo. Oggi in quel registro c'è solo `processo_avvia`; la riga
  esce il giorno in cui l'azione trova un lettore.

**Determinazione dell'area di un model.** Per default, l'area coincide
con lo schema DB (uguale a `app_label` Django). Se per quel model
esiste un override in `area_model_overrides`, si usa l'area dichiarata
dall'override; questo copre i rari casi in cui la convenzione
automatica non e' corretta. La regola sta in una funzione sola,
`script.fn_area_di_oggetto`: la chiama il resolver del backend e la
chiamano i verbi del DB.

**I figli che una nascita scrive.** Una view che fa nascere un padre coi suoi
figli li dichiara per metodo: `post_figli_scritti = (("anagrafiche", "indirizzo"),
("anagrafiche", "contatto"))`. Dopo il permesso del padre, la permission class chiede
la scrittura su ognuno; chi non ce l'ha riceve 403 `E_PERMESSO_NEGATO`, lo stesso
codice del guard dei verbi. La dichiarazione la leggono anche i tool dell'assistente
e il presidio `backend/apps/core/tests/test_catalogo_oggetti_rotte.py`, che tiene
l'elenco delle nascite. Il controllo che dipende dal corpo della richiesta usa
`richiedi_livello_oggetto`, nella view.

**Oggetto ricavato dalla richiesta.** Una view che serve piu' oggetti con la
stessa rotta — il pannello di configurazione, dove l'oggetto dipende dalla
tabella nell'URL — dichiara `oggetto_permesso_da_richiesta()`: la permission
class chiede il livello su quell'oggetto, in lettura e in scrittura, al posto
dell'area fissa della classe. Valutata senza una richiesta (sulla sola classe,
come fanno i tool dell'assistente) la view nega.

### 6.3 Ambito dati: whitelist EF per operatori, RLS per il cliente e il fornitore

Il filtro "quali righe l'utente vede tra quelle dell'area" e' implementato
in modo **diverso per veste**: una regola di perimetro per ogni veste, scritta
nelle policy RLS del database.

**Operatori interni.** Il perimetro degli emittenti lo applica il
repository nella query: il building block `add_emittente_scope_condition` (`apps/core/db/emittente_scope_helpers.py`), che legge il perimetro da `script.fn_get_emittenti_scope_pk_ids` / `_sr_ids` (perimetro `user_emittenti_fiscali`
intersecato con l'emittente attivo della sessione). Semantica del BB: perimetro
`NULL` dal DB = nessuna restrizione (l'admin globale), lista vuota =
**fail-closed**. Se l'operatore non ha righe non passa **niente**, e la riga
mancante e' un errore di configurazione (§4.9). Un perimetro chiesto **senza un
utente** non si apre: il BB lo rifiuta con `E_SCOPE_SENZA_UTENTE`, e le letture
con perimetro non hanno un valore di default per l'utente.

**Sul lato DB la stessa regola e' una policy RLS.** Per lo scope emittente degli
operatori le tabelle del perimetro hanno la RLS **attiva** (`ENABLE`, senza `FORCE`:
ne resta fuori solo il proprietario delle tabelle, cioe' le migrazioni e i lavori
di manutenzione, §7.6). Le policy sono **`FOR ALL` con `WITH CHECK`**, non solo
`FOR SELECT`: con la RLS attiva una scrittura che nessuna policy permette viene
negata, quindi senza `WITH CHECK` ogni INSERT o UPDATE di un operatore finirebbe in
deny-all. I lavori automatici che toccano i dati di un'azienda non sono esenti:
girano come l'applicazione, con un utente tecnico di quell'azienda, dentro il suo
perimetro. Su `billing_account` la policy di inserimento e'
**gate-only**: verifica i permessi, senza decidere il contenuto della riga.

**Clienti.** Il perimetro della veste `CLIENTE` sono **i conti del suo soggetto
con l'azienda della veste**. Ogni riga che il
cliente puo' vedere arriva a un conto (la fattura, l'ordine, le loro righe, le
note), e la policy chiede che quel conto sia nel perimetro: una regola sola per
tutte le tabelle del cliente, col cancello `app.ruolo_applicativo = 'CLIENTE'`. Il
canale da cui e' nato un documento non conta: il portale e lo shop vedono le
stesse cose. Dalla veste su un'azienda non si vedono i conti dell'altra. Il filtro
non e' nel repository: e' **nel DB tramite Row Level Security** (cfr. §7.1 e §7.2
per la difesa DB e [Multi-Face
Auth §6](/guide/architettura-multi-face-auth#6-row-level-security-la-difesa-al-livello-giusto)
per il dettaglio). Il backend non filtra a mano: la policy RLS lo fa per
tutte le query.

**Fornitori portale.** Il perimetro e' il soggetto-ruolo del fornitore, con lo
stesso meccanismo RLS.

**Le vesti stesse sono nel perimetro dell'azienda.** La veste del cliente e' un
dato dell'azienda a cui appartiene: l'operatore la vede, la scrive e la gestisce
solo se quell'azienda e' nel suo perimetro, e la persona vede le proprie. Le vesti
degli operatori e dei processi le vedono tutti. La stessa regola segue i legami
della veste (il profilo personale): si
vedono e si scrivono se si vede la loro veste. Le regole che decidono su **tutte**
le vesti di una credenziale (se l'account resta acceso, se una credenziale e' di
una persona o di un sistema) girano coi diritti del proprietario: un operatore di
un'azienda che spegne una veste non spegne la credenziale che un'altra azienda
tiene aperta. Il dettaglio delle vesti e dei loro stati sta in [Risorse umane e
accessi](/guide/risorse-umane-e-accessi).

**Superuser Django.** Nessun trattamento a parte: il perimetro lo decide il
profilo. Chi deve vedere tutte le aziende è `SUPER_ADMIN` con lo scope globale.

L'effetto e' trasparente: la view non deve sapere dello scope — gli
basta (per operatori) dichiarare il campo emittente, e per il cliente e il
fornitore non deve fare **nulla**, la RLS applica i filtri automaticamente a
ogni SELECT.

### 6.4 Propagazione identita al DB: JWT + GUC

Il middleware `JwtAuditAuthentication` propaga l'identita della sessione
JWT ai parametri di sessione PostgreSQL (GUC), in modo che i trigger DB
e le policy RLS possano sapere per conto di chi stanno eseguendo
un'operazione. Il middleware e' la "spia" che rende possibile
l'enforcement al livello piu' basso dello stack.

**GUC propagati:**

| GUC                       | Popolato da                                      | Usato da                                      |
| ------------------------- | ------------------------------------------------ | --------------------------------------------- |
| `app.current_user_id`     | `auth_user.id` del JWT                           | Verbi, trigger di scope, viste e policy RLS, attraverso `script.fn_utente_di_sessione` |
| `app.current_identita_id` | Claim JWT `identita_id`                          | Policy RLS del cliente e del fornitore, attraverso `script.fn_identita_di_sessione` |
| `app.ruolo_applicativo`   | `identita_digitali.ruolo_applicativo` della riga | Gate policy RLS (`OPERATORE`, `CLIENTE`, `FORNITORE_PORTALE`), permessi e liste, attraverso `script.fn_ruolo_applicativo_di_sessione` |
| `app.soggetto_ruolo_id`   | `identita_digitali.soggetto_ruolo_id` della riga | Helper scope (quando serve il SR dell'utente) |
| `app.jwt_user`            | Username Django                                  | Audit log legacy                              |

**Invariante tutto-o-niente.** I 3 GUC del multi-face
(`current_identita_id`, `ruolo_applicativo`, `soggetto_ruolo_id`) sono
popolati insieme o **nessuno**. Il middleware fail-closed con 401 se la
lettura da `identita_digitali` tramite `identita_id` del JWT fallisce.
Le policy RLS assumono tripla coerente o fail-closed. L'helper
`script.fn_current_identita_context()` legge campo per campo: un valore
che manca e' `NULL`, e chi la usa controlla quelli che gli servono. Un valore
che c'e' ma e' fuori dal suo dominio (una veste che non esiste, un id non
numerico) e' un errore, `E_SCRIPT_CHIAMATA_NON_VALIDA`: lo sollevano le sedi
della veste e dell'identita', da cui leggono anche le policy e i permessi
([Contratto GUC §4.4](/guide/contratto-guc-app#44-una-sede-per-ogni-valore)).

**Come funziona, in pratica:**

* Ad ogni richiesta autenticata, prima dell'esecuzione della view, il
  middleware: (1) valida il JWT, (2) legge `identita_id` dal claim custom,
  (3) interroga `identita_digitali` per ricavare `ruolo_applicativo` e
  `soggetto_ruolo_id`, (4) imposta i 4 GUC sulla connessione corrente.
  Gli `SET LOCAL` sono scoperati a fine transazione — no pool pollution.
* Un JWT **senza** claim `identita_id` viene comunque tollerato: il middleware lo
  riconosce e deriva l'identita' da `auth_user_id`. E' la via di compatibilita' per
  i token emessi prima dell'introduzione del claim, e si esaurisce col refresh del
  token.
* I trigger DB e le policy RLS leggono i GUC per risalire all'utente,
  alla sua veste e al suo SR. Il contratto dei GUC e' centralizzato in
  una scheda dedicata: [Contratto GUC app.*](/guide/contratto-guc-app).

### 6.5 Una modifica che tocca un'altra azienda

Alcuni dati sono comuni a tutte le aziende: il soggetto, l'articolo, la distinta. Chi li modifica dalla propria azienda
puo' toccare anche il lavoro di un'altra, che non vede. La regola distingue tre casi:

| La modifica… | Che cosa succede | Esempio |
| --- | --- | --- |
| renderebbe **sbagliato** un dato di un'azienda fuori dal perimetro | e' rifiutata, con un messaggio generico | la natura nuova vieta un indirizzo che il soggetto ha come cliente di un'altra azienda |
| lascerebbe all'altra azienda solo qualcosa **da completare** | passa, e non dice niente | la natura nuova chiede un indirizzo che a quel cliente manca |
| non tocca le altre aziende | passa | il telefono del proprio fornitore |

Un dato condiviso non e' quindi bloccato perche' e' condiviso: conta l'effetto della modifica sull'altra azienda.

**Che cosa legge chi e' fermato.** Che la modifica non e' possibile dal suo profilo e che deve rivolgersi a un
amministratore. Il messaggio non dice che c'entra un'altra azienda, ne' quale, ne' quanti dati la fermano o di che tipo:
gia' sapere che quel soggetto e' cliente di qualcun altro e' un'informazione che non gli spetta. Vale per tutto cio'
che arriva al client: la frase, il codice dell'errore, i valori e il dettaglio.

**Chi la fa.** Chi ha nel perimetro tutte le aziende coinvolte, oppure il `SUPER_ADMIN`. A loro il motivo arriva
completo, perche' devono sapere che cosa correggere. Il rifiuto non sparisce: prima si sistema il dato, poi si fa la
modifica.

⭐ **Un'eccezione: chiudere un legame di distinta.** Il `SUPER_ADMIN` che ha scelto un'azienda legge, conferma e chiude i
prezzi di **tutte** le aziende, ognuno col suo nome accanto, senza togliere la scelta. Serve perche' gli articoli e la
distinta si aprono solo con un'azienda scelta: senza l'eccezione nessuno potrebbe chiudere un legame prezzato da due
aziende. Vale solo per questo verbo ([Distinta dei kit](/guide/distinta-dei-kit) §4.3): il perimetro non cambia.

⭐ **Una seconda eccezione: leggere le richieste.** Chi e' fermato puo' mandare una
[richiesta all'amministratore](/guide/gestione-pratiche). Il `SUPER_ADMIN` che ha scelto un'azienda legge comunque le
richieste di **tutte**, con
[pratiche.fn_richieste_amministratore_di_tutte_le_aziende](/dbzero/pratiche/funzioni/fn_richieste_amministratore_di_tutte_le_aziende):
senza, quelle delle altre gli resterebbero invisibili. L'eccezione e' della sola lettura: per prendere in carico e
rispondere passa all'azienda della richiesta.

**Il rifiuto dice su quale oggetto e' avvenuto**, quando lo conosce: e' l'oggetto che l'operatore sta modificando, e da li'
parte la richiesta: il messaggio d'errore offre «Chiedi all'amministratore», e la risposta arriva nella sua agenda. Non e' mai
quello dell'altra azienda. Per chiedere non serve l'area `pratiche`.

**Se il motivo e' anche nella propria azienda**, chi agisce lo legge per intero, ma solo per la parte che vede.

**Come si costruisce.** Una check compone il motivo completo e, quando il dato e' fuori dal perimetro di chi agisce, lo
passa a [script.fn_motivo_fuori_perimetro](/dbzero/script/funzioni/fn_motivo_fuori_perimetro): la funzione lo rende
com'e' al `SUPER_ADMIN` e ai processi, e generico agli altri, col codice unico `E_MODIFICA_RISERVATA_AMMINISTRATORE`.
Il codice e' lo stesso per ogni rifiuto di questo tipo. La usano il cambio di natura, la correzione dell'identificativo
fiscale e lo spegnimento del soggetto, lo spegnimento del PSP, i conti e il punto di prelievo dell'istanza, il punto di
prelievo occupato da un altro cliente, la chiusura di un legame di distinta e quella di una conversione fra unita' di misura.

Causa e soluzione di un messaggio arrivano al client come la frase: seguono la stessa regola.

I rifiuti «e' ancora usato» (una riga che non si disattiva perche' altre la usano, un articolo che non cambia struttura)
guardano tutte le aziende, ma non dicono di chi sono i dati, quanti sono o di che tipo: restano com'erano.

---

## 7. Defense-in-depth DB

Il database non si fida del backend. Fa due cose diverse:

* **il perimetro** — *quali righe*: il guard di ambito emittente e le
  policy RLS (§7.1, §7.2);
* **il permesso** — *chi puo' scrivere*: nei domini che adottano il modello
  «una scrittura = un verbo», la funzione che scrive controlla il livello o
  l'azione di chi agisce, e l'applicazione non puo' scrivere quelle tabelle
  per altra via (§7.4).

La regola resta una sola: DB e backend chiamano le stesse funzioni di
risoluzione (§7.3). I **punti di applicazione** sono due.

### 7.1 Funzione di verifica ambito emittente

> Struttura completa: [fn_check_user_emittente_scope](/dbzero/script/funzioni/fn_check_user_emittente_scope)

La funzione `script.fn_check_user_emittente_scope(p_auth_user_id, p_emittente_id)`
verifica se un utente e' autorizzato a operare su un dato emittente fiscale. La
usano il write-guard (§7.2) e i verbi che chiedono «questa riga e' nel perimetro?»
su un documento preciso.

La **sede delle regole** pero' non e' lei: e'
[fn_get_emittenti_scope_pk_ids](/dbzero/script/funzioni/fn_get_emittenti_scope_pk_ids),
che calcola il perimetro dell'utente (super admin, veste di operatore, aziende
assegnate, azienda scelta nella sessione). `fn_check_user_emittente_scope` lo
compone con [fn_scope_ef_perimetro](/dbzero/script/funzioni/fn_scope_ef_perimetro),
il confronto dell'azienda col perimetro. Le **policy RLS** non la chiamano: fanno
la stessa composizione da se', col perimetro calcolato una volta per istruzione.
Una regola del perimetro si corregge quindi in `fn_get_emittenti_scope_pk_ids`, e
arriva a tutti e due i lati; una correzione scritta solo in
`fn_check_user_emittente_scope` arriverebbe al guard e ai verbi, non alle policy.

I rami, nell'ordine:

1. **Nessun utente** → `FALSE`: chi non dice per conto di chi agisce non vede
   e non scrive niente. Anche un lavoro automatico ha un utente, quello tecnico
   della sua azienda.
2. **Un emittente diverso da quello scelto nella sessione** → `FALSE`: se
   l'utente ha selezionato un'azienda, lavora solo su quella. Le due
   eccezioni non stanno qui, ma nel verbo che chiude un legame di distinta e nella lettura
   delle richieste all'amministratore (§6.5).
3. **`SUPER_ADMIN`** → `TRUE`: e' l'unico punto in cui la selezione puo'
   restringere chi vede tutto.
4. **Utente senza una veste di operatore attiva** → `FALSE`.
5. **Nessuna riga** in `user_emittenti_fiscali` → `FALSE` (fail-closed, §4.9).
6. **Almeno una riga** → `TRUE` solo se l'emittente e' fra quelle elencate.

**Esempio di uso:** chiamando la funzione con l'identificativo dell'utente e quello
dell'emittente si ottiene `TRUE` o `FALSE` secondo i rami qui sopra. Il check e'
riutilizzabile da viste, report e altre funzioni DB che devono filtrare dati in
base all'ambito dell'utente corrente.

**Su quale azienda agisce chi lavora.** La funzione qui sopra risponde «puo'
lavorare su questa azienda?». La domanda vicina, «su quale azienda sta lavorando
adesso?», ha una sede sua:
[fn_resolve_emittente_for_user](/dbzero/script/funzioni/fn_resolve_emittente_for_user).
L'azienda di un valore operativo (un parametro, una soglia, la valuta, l'emittente
di una scrittura) e':

1. quella **del documento**, quando c'e' un documento;
2. altrimenti quella **di chi agisce**: l'azienda scelta in alto, se l'utente la
   puo' scegliere, poi l'azienda della sua riga in `user_emittenti_fiscali`.

In «tutti gli emittenti» la risposta e' vuota. Una lettura salta il livello
dell'azienda, e una scrittura si rifiuta con `E_EMITTENTE_NON_RISOLTO`: «tutti»
e' sola lettura.

⛔ **Il gestore globale non e' l'azienda di nessuno che agisca.** La predefinita
dell'installazione, cioe' la riga senza billing account di
`emittenti_fiscali_billing_account`, risponde a un'altra domanda: di quale
azienda e' un billing account che non ne dice una. Non si usa come ripiego per
chi non ha un'azienda. Il super admin senza azienda scelta e l'operatore non
ancora configurato non hanno un'azienda su cui scrivere, e il loro profilo
(`fn_get_user_profile`) non ne mostra nessuna.

⭐ **Una riga che è di una persona, non dell'azienda.** Negli eventi dell'agenda (`pratiche.eventi_agenda`) il
`SUPER_ADMIN` non ha un trattamento suo: un evento «solo io» lo legge soltanto chi l'ha creato. Chi l'ha creato lo legge con qualunque azienda
scelta, anche diversa da quella dell'evento. Per quelli condivisi col reparto valgono insieme il reparto e l'azienda. La regola è in
[fn_scope_evento_agenda](/dbzero/script/funzioni/fn_scope_evento_agenda).

### 7.2 Trigger guard per ambito emittente

> Struttura completa: [trgfn_guard_emittente_scope](/dbzero/script/funzioni/trgfn_guard_emittente_scope)

I trigger guard sulle tabelle operative (es. fatture, ordini) utilizzano
la funzione di verifica per impedire operazioni su emittenti non autorizzati.
Il trigger legge l'identificativo dell'utente corrente dal parametro di
sessione impostato dal middleware Django e blocca l'operazione se
l'utente non e' nell'ambito consentito.

**Esempio di uso — cosa succede in pratica:**

Si immagini un utente limitato agli emittenti 1 e 3 che tenti di
inserire una fattura per l'emittente 5, aggirando per errore il filtro
applicativo. Al momento della scrittura su `vendite.fatture`:

1. Il middleware Django ha gia' propagato nella sessione PostgreSQL
   l'identificativo dell'utente.
2. Il trigger guard `BEFORE INSERT` sulla tabella fatture legge quel
   parametro di sessione e chiama la funzione di verifica emittente
   con l'utente corrente e l'emittente richiesto.
3. La funzione risponde "non autorizzato".
4. Il trigger solleva un errore di autorizzazione e annulla la scrittura.

L'operazione viene quindi negata anche se il backend avesse un bug che
l'ha lasciata passare ai livelli superiori.

**E se nella sessione non c'e' nessun utente?** La scrittura si ferma, con un
messaggio che dice proprio questo: *il processo non dichiara chi agisce*. Passa
solo chi la RLS lascerebbe passare comunque, cioe' il proprietario delle tabelle
quando lavora in prima persona. Se la scrittura arriva da una funzione che gira
con i diritti del proprietario (`SECURITY DEFINER`) ma per conto di qualcun altro,
quella eccezione non vale: senza un utente, una riga che appartiene a un'azienda
non si scrive.

**E se chi scrive e' un cliente?** Un cliente dell'area clienti non ha un ambito di
aziende: scritta da lui, una riga che appartiene a un'azienda e' rifiutata come quella
di un operatore fuori ambito (`E_SCOPE_EMITTENTE`), sugli ordini come sulle tabelle dei
pagamenti. C'e' una sola strada per cui passa: quando la scrittura arriva da un verbo
che gira con i diritti del proprietario (`SECURITY DEFINER`), cioe' da una funzione che
ha gia' deciso che cosa quel cliente puo' scrivere, e solo se l'azienda della riga e'
quella di un conto del cliente stesso
([fn_veste_cliente_su_emittente](/dbzero/script/funzioni/fn_veste_cliente_su_emittente)).
E' il caso dell'ordine che il cliente conferma dal carrello del negozio
([Negozio dell'area clienti](/guide/negozio-area-clienti)): l'ordine nasce a suo nome,
sull'azienda del suo conto. Chi legge l'autore di un ordine non puo' piu' dare per
scontato che sia un operatore.

**Una tabella per azienda senza RLS: gli override dei parametri.** Il guard qui
sopra lavora accanto a una policy: la policy toglie di mezzo le righe delle altre
aziende, e il guard giudica l'azienda che si scrive. `config.parameter_overrides`
e' configurazione letta da tutti e non ha la RLS, quindi ha un guard suo,
[trgfn_parameter_overrides_guard_emittente_scope](/dbzero/config/funzioni/trgfn_parameter_overrides_guard_emittente_scope),
che guarda la riga **prima** e **dopo** la scrittura e copre anche la
cancellazione. La regola e' la stessa (`fn_check_user_emittente_scope`): chi ha
scelto un'azienda non modifica ne' cancella l'override di un'altra. Senza un
utente in sessione passa solo il proprietario della tabella quando lavora in
prima persona, come sopra.

Sulla stessa tabella un secondo guard,
[trgfn_parameter_overrides_guard_soglia](/dbzero/config/funzioni/trgfn_parameter_overrides_guard_soglia),
protegge i parametri che sono **soglie di autorizzazione** (lo sconto massimo senza
approvazione): i loro override, anche quello personale, li scrive solo un super admin.
Nessuno si alza la soglia da solo
([le soglie di autorizzazione](/guide/configurazione-e-gestione-parametri)).

### 7.3 Funzioni di risoluzione permessi lato DB

Per scenari in cui il DB deve risolvere i permessi autonomamente (trigger guard,
funzioni di validazione), esistono funzioni SQL che risolvono la catena (le
stesse che chiama il backend: non sono una copia):

* [fn_resolve_livello_area](/dbzero/script/funzioni/fn_resolve_livello_area) — il livello effettivo di un utente su un'area
* [fn_resolve_livello_oggetto](/dbzero/script/funzioni/fn_resolve_livello_oggetto) — il livello su un singolo model, sotto il tetto dell'area dell'oggetto
* [fn_check_azione_processo](/dbzero/script/funzioni/fn_check_azione_processo) — se un'azione di processo e' concessa, sotto il tetto dell'area dell'azione

Si chiamano con l'utente e l'area, l'oggetto o il codename dell'azione. Le
prime due restituiscono il livello (`TUTTO`, `LETTURA`, `BLOCCATO`), la terza
un si' o un no. Tutte e tre applicano la catena del §3, nello stesso ordine:

1. il **controllo di contesto**: una sessione che non e' di veste operatore
   non ha livelli;
2. l'**identita' operatore attiva**: senza, il livello e' `BLOCCATO` e
   l'azione e' negata;
3. il **catalogo**: un'area che `config.aree_funzionali` non ha, o che e'
   spenta, e' `BLOCCATO` per tutti, con le sue azioni e i suoi oggetti; lo
   stesso un'azione che il catalogo non ha o che e' ritirata;
4. il **super admin**, che ha tutto cio' che il catalogo ha acceso;
5. l'**override individuale** valido alla data operativa;
6. l'**ereditato** dal profilo della sola veste `OPERATORE` (ad hoc, di
   reparto o di portale, in quest'ordine di priorita'), che danno
   `script.fn_get_permessi_ereditati_aree` / `_azioni`;
7. il **default sicuro**: `BLOCCATO`, o azione negata.

Per l'area la catena la leggono da `fn_get_permessi_effettivi_aree`. Per
l'oggetto e l'azione il risultato passa poi sotto il tetto dell'area. Le
due catene col tetto le leggono da `fn_get_permessi_effettivi_oggetti` e
`fn_get_permessi_effettivi_azioni` (§3); i guard dei verbi le usano tramite
`fn_guard_livello`, `fn_guard_livello_area` e `fn_guard_azione` (§7.4).

### 7.4 Il permesso nel verbo di scrittura

Calcolare i permessi non basta: una scrittura che il backend autorizza per
errore — un endpoint col permesso dichiarato male, un tool dell'assistente
legato alla rotta sbagliata — il database la eseguirebbe comunque. Il modello
che chiude il buco e' **una scrittura = un verbo**.

**Il verbo.** Ogni operazione di scrittura di un dominio che adotta il modello
e' una funzione DB. Nella **prima riga** dichiara il suo permesso con uno dei
guard, senza controlli scritti a mano:

| Guard | Quando | Chi decide |
| --- | --- | --- |
| `script.fn_guard_azione` | operazioni di processo (registra, emetti, cambia stato…): il verbo **e'** l'azione | `fn_check_azione_processo` |
| `script.fn_guard_livello` | operazioni semplici (crea, modifica): il verbo dichiara l'**oggetto** su cui scrive e il livello minimo | `fn_resolve_livello_oggetto`, con l'area da `fn_area_di_oggetto` |
| `script.fn_guard_livello_area` | il verbo di un endpoint che decide sull'**area**, senza un oggetto: il verbo dichiara l'area e il livello minimo | `fn_resolve_livello_area` |
| `script.fn_guard_super_admin` | le porte che non sono un'area del catalogo (la gestione accessi, riservata al SUPER_ADMIN) | `fn_is_super_admin` |
| `script.fn_guard_utente_stesso` | le cose **proprie** di una persona (il dispositivo del secondo fattore): chi agisce dev'essere lei | il confronto con la credenziale su cui si agisce |

I cinque guard si comportano allo stesso modo: l'utente arriva come parametro
(il verbo lo legge con `script.fn_utente_di_sessione`, la sede unica della
lettura di `app.current_user_id`), la regola la decide la funzione
di risoluzione che usa anche il backend, e il rifiuto e' `E_PERMESSO_NEGATO`,
lo stesso codice del backend — anche quando l'utente manca (fail-closed).

**Il permesso sulla veste guarda l'azienda.** I verbi che gestiscono la veste di
un'altra persona (l'invito, la revoca, il ritiro della revoca, l'invito segnato
come spedito) chiedono il permesso a
[`anagrafiche.fn_guard_gestione_veste`](/dbzero/anagrafiche/funzioni/fn_guard_gestione_veste),
che guarda la veste e non solo il suo tipo. Per una veste `CLIENTE` chiede il
livello `TUTTO` sul cliente **e** l'azienda della veste nel perimetro di chi agisce
(la stessa regola di §7.1): l'operatore di un'azienda non tocca la veste che il
cliente ha su un'altra, e lo dice `E_SCOPE_EMITTENTE`. Per il fornitore chiede
`TUTTO` sul fornitore; per l'operatore e le altre vesti, il `SUPER_ADMIN`. La
veste nasce da una funzione sola,
[`anagrafiche.fn_crea_veste`](/dbzero/anagrafiche/funzioni/fn_crea_veste), che non
controlla il permesso ed e' riservata al proprietario: l'applicazione ci arriva
dal verbo dell'invito,
[`anagrafiche.fn_invita_veste`](/dbzero/anagrafiche/funzioni/fn_invita_veste), che
chiede prima il permesso.

⚠️ **Un verbo senza guard, dichiarato: il primo amministratore.**
[`anagrafiche.fn_crea_primo_amministratore`](/dbzero/anagrafiche/funzioni/fn_crea_primo_amministratore)
gira come proprietario e non chiama nessun guard, perche' sul primo impianto non c'e'
ancora nessuno che possa avere un permesso. Al posto del guard lo chiude la sua
condizione: si apre solo se nessuna veste ha mai avuto un legame SUPER_ADMIN, e si
chiude da sola alla nascita del primo. Un verbo nuovo senza guard non si appoggia a
questo: e' l'unico caso in cui chi agisce, per costruzione, non esiste.

⚠️ **Verbi senza guard, dichiarati: i link anonimi.** Chi apre un link non ha ancora
una sessione: il permesso e' il token, o la stessa risposta per tutti.

* [`anagrafiche.fn_accetta_invito_veste`](/dbzero/anagrafiche/funzioni/fn_accetta_invito_veste)
  consuma il token e accende la veste che il token porta, nella stessa transazione. Una
  veste revocata la ferma il guard della tabella. L'accensione da sola,
  [`anagrafiche.fn_accendi_veste`](/dbzero/anagrafiche/funzioni/fn_accendi_veste),
  non chiede il token: e' riservata al proprietario, e l'applicazione non la esegue.
* [`anagrafiche.fn_invito_del_token`](/dbzero/anagrafiche/funzioni/fn_invito_del_token) e
  [`anagrafiche.fn_reset_del_token`](/dbzero/anagrafiche/funzioni/fn_reset_del_token) dicono se
  un link vale, senza consumarlo.
* [`anagrafiche.fn_conferma_reset_password`](/dbzero/anagrafiche/funzioni/fn_conferma_reset_password)
  consuma il token e scrive la password.
* [`anagrafiche.fn_emetti_reset_password`](/dbzero/anagrafiche/funzioni/fn_emetti_reset_password)
  registra il link di reset di una credenziale accesa. Non restituisce il link, che va solo
  all'email della credenziale.

L'emissione di un **invito** invece ha il suo guard:
[`anagrafiche.fn_emetti_invito_veste`](/dbzero/anagrafiche/funzioni/fn_emetti_invito_veste)
chiede il permesso sulla veste, come la revoca.

⚠️ **Una funzione del proprietario senza guard, dichiarata: il sync del fondo fattura.**
[`vendite.fn_sync_contabili_fondo_fattura`](/dbzero/vendite/funzioni/fn_sync_contabili_fondo_fattura)
scrive la distinta contabile dei fondi, le sue righe e il legame col lotto, che
l'applicazione legge soltanto, e per questo gira come proprietario. Non chiede un
permesso, perche' non e' un gesto: e' la **conseguenza del ricalcolo** della fattura
figlia (`vendite.fn_ricalcola_totali_fattura`), e il gesto, il ricalcolo, ha la sua
porta. L'applicazione la esegue perche' il ricalcolo gira coi diritti di chi lo chiama;
una chiamata diretta non decide niente di nuovo, porta nella distinta i fondi gia' assegnati
alla fattura, lo stesso esito del ricalcolo. Il perimetro invece lo rimette lei, sulla fattura figlia: una fattura fuori dal
perimetro di chi ricalcola risponde `E_FATTURA_NON_TROVATA`, come la row security. E
all'ingresso spegne le GUC delle porte «GUC + proprietario» (sotto, «Le porte»).

⚠️ **Funzioni senza guard per i test, dichiarate: le fixture dei pgTAP.**
[`dbops.fn_pgtap_fixture_crea_operatore`](/dbzero/dbops/funzioni/fn_pgtap_fixture_crea_operatore)
e [`dbops.fn_pgtap_fixture_crea_utente_tecnico`](/dbzero/dbops/funzioni/fn_pgtap_fixture_crea_utente_tecnico)
creano un operatore (anche SUPER_ADMIN) o un utente tecnico con le regole dei loro
verbi, senza il loro permesso: il primo SUPER_ADMIN di un test non ha nessuno da cui
farsi creare. [`dbops.fn_pgtap_crea_veste`](/dbzero/dbops/funzioni/fn_pgtap_crea_veste)
fa nascere una veste dalla funzione che la crea, senza l'invito;
[`dbops.fn_pgtap_imposta_veste`](/dbzero/dbops/funzioni/fn_pgtap_imposta_veste)
e [`dbops.fn_pgtap_cancella_veste`](/dbzero/dbops/funzioni/fn_pgtap_cancella_veste)
mettono una veste nello stato del caso, o la tolgono;
[`dbops.fn_pgtap_inserisci_veste`](/dbzero/dbops/funzioni/fn_pgtap_inserisci_veste)
inserisce la riga nuda che prova i controlli della tabella. Servono perche' l'applicazione
non scrive le vesti; una veste revocata non la toccano.
[`dbops.fn_pgtap_scrivi_pagamenti`](/dbzero/dbops/funzioni/fn_pgtap_scrivi_pagamenti) e
[`dbops.fn_pgtap_cancella_pagamenti`](/dbzero/dbops/funzioni/fn_pgtap_cancella_pagamenti)
scrivono e tolgono le righe delle tabelle di `pagamenti` che l'applicazione legge soltanto
(movimenti, sistemazioni, matrici e cataloghi degli stati, centri, mandati, la testata
della distinta, i suoi legami coi lotti e le sue righe, i canali d'incasso), per provare i trigger della tabella; il
guard di perimetro le giudica come ogni scrittura.
[`dbops.fn_pgtap_crea_riga_contabile`](/dbzero/dbops/funzioni/fn_pgtap_crea_riga_contabile)
passa dalla prima per una riga contabile nello stato del caso.
[`dbops.fn_pgtap_scrivi_registro`](/dbzero/dbops/funzioni/fn_pgtap_scrivi_registro) fa lo
stesso per alcuni registri di `dbops`; quelli il cui testo il proprietario esegue ne restano fuori.
[`dbops.fn_pgtap_apri_distinta`](/dbzero/dbops/funzioni/fn_pgtap_apri_distinta) apre la
distinta di cui un test ha bisogno chiamando il building block della nascita, che
l'applicazione non esegue: la nascita la giudicano comunque i trigger della tabella.
Girano come proprietario e l'applicazione le esegue. Al posto del guard
le chiude l'**ambiente**: partono solo dove sono ammessi i dati di sviluppo, come il
provisioning, e in PRODUZIONE rifiutano (`E_DATI_DI_SVILUPPO_IN_PRODUZIONE`).
L'ambiente l'applicazione non lo cambia. Il limite e' quello del provisioning: su
un'installazione di sviluppo l'applicazione puo' crearsi un SUPER_ADMIN di fixture.

Una forma sola per le operazioni di processo, una per quelle semplici:
`azioni_processo` non si riempie di azioni che ripetono il livello, e
l'amministratore ragiona come sempre, per area, azione e oggetto.

**Il verbo non si aggira.** Il verbo protegge solo se non si puo' aggirare:

* l'applicazione perde `INSERT`/`UPDATE`/`DELETE` sulle tabelle che il verbo
  protegge. La postura si dichiara nel loop dei grant, non con un `REVOKE`
  sparso: l'elenco delle tabelle in sola lettura per l'app e' la lista
  `v_tabelle_sola_lettura_app` del loop;
* lo schema **`dbops`** e' in sola lettura per intero, tranne le poche tabelle che
  l'applicazione scrive (`v_dbops_scritte_dall_app` nel loop). I suoi registri dicono al
  proprietario che cosa eseguire: indici, vincoli, lucchetti di colonna, storico. Chi li
  scrivesse da applicazione passerebbe a proprietario al primo processo notturno. La
  regola e' dello schema, quindi un registro nuovo nasce chiuso;
* dove anche **leggere** e' una strada (i token monouso, `config.token_monouso`),
  l'applicazione non ha nessun privilegio: la lista e' `v_tabelle_nessun_accesso_app`.
  Quello che le serve sapere glielo dice un verbo;
* sulle **viste** l'applicazione ha solo `SELECT`, in tutto il database: una
  vista aggiornabile che gira coi permessi del suo proprietario scriverebbe la
  tabella sotto, e aggirerebbe la sola lettura. Una vista non e' una strada per
  scrivere: la scrittura passa da un verbo;
* il verbo gira come **proprietario** (`SECURITY DEFINER`), e il perimetro che
  la RLS non applica piu' lo rimette il verbo o il guard di ambito;
* l'applicazione esegue **solo i verbi**, non le primitive che i verbi usano:
  altrimenti il controllo si aggira chiamando la primitiva. Una primitiva che piu'
  verbi condividono non chiede permessi: lo chiede ogni verbo, il suo. Il fondo
  fattura cade dalla stessa primitiva da tre verbi (il gesto «cancella il fondo» con
  la sua azione, l'annullo di una sistemazione col livello sull'area `pagamenti`, il
  reset del lotto col suo permesso), e nessuno dei tre pretende il permesso degli
  altri. Dove la primitiva serve anche all'applicazione, le si mette davanti un verbo:
  `pagamenti.fn_prendi_lucchetti_fatture` è riservata, e chi crea più righe passa da
  [`pagamenti.fn_prenota_fatture_distinta`](/dbzero/pagamenti/funzioni/fn_prenota_fatture_distinta), che chiede il
  livello e controlla il perimetro. Un guard che deve sapere se e' attraversato da un verbo lo chiede a
  `script.fn_is_proprietario_tabella`;
* un guard che lascia passare una scrittura quando una GUC e' accesa e' una
  **porta**, e si scrive come dice «Le porte», in fondo a questa sezione.

**Il backend chiede, non decide due volte.** L'endpoint tiene il suo controllo:
risponde 403 subito, con un messaggio utile, prima di aprire la transazione.
Non e' una seconda copia della regola, perche' chiama le stesse funzioni.

**Chi lo adotta.** I domini nuovi nascono cosi'; quelli esistenti ci passano
quando un lavoro tocca le loro scritture, uno alla volta. ⚠️ Un dominio **a
meta'** — alcune tabelle chiuse, altre ancora scrivibili dall'app — lo
dichiara nella sua guida, con l'elenco delle tabelle aperte.

⛔ **Cosa non protegge.** L'identita' la dichiara il backend: le GUC `app.*` le
imposta la connessione dell'applicazione, e codice su quella connessione le
puo' impostare a un altro utente. Il modello protegge da un backend **che
sbaglia**, non da un backend **compromesso** — lo stesso limite delle policy
RLS di perimetro.

⛔ **Perche' non una policy RLS sul livello.** Una tabella non e'
un'operazione: un operatore in `LETTURA` su un'area, con un'azione di processo
concessa, deve poter scrivere le tabelle che quell'azione tocca, e una policy
vede solo «UPDATE su questa tabella». Un'area non e' uno schema: un'operazione
scrive anche in altri schemi. E le funzioni `SECURITY DEFINER` la
scavalcherebbero. Il permesso appartiene all'**operazione**, e a DB
l'operazione ha un nome solo: la funzione che la esegue.

#### Le porte

Un guard che protegge una regola («una riga d'ordine evasa non si cancella»)
ha spesso una **porta**: la condizione con cui lascia passare l'operazione
legittima che la regola altrimenti ferma. Una porta chiede **due cose
insieme**: una GUC che dice **quale operazione su quale riga**, e
che a scrivere sia il **proprietario** della tabella
(`script.fn_is_proprietario_tabella`). La sola GUC non chiude niente, perche'
l'applicazione la puo' accendere da se', con un `set_config`, e poi scrivere
la tabella direttamente. Le GUC delle porte stanno di solito in `zeroerp.*`, e non sono
quelle d'identita' ([Contratto GUC](/guide/contratto-guc-app)): non dicono chi
e' l'utente.

| Porta | Chi la apre | Come la riconosce il guard | Dove |
| --- | --- | --- | --- |
| **Del flusso, sulla riga** | un verbo `SECURITY DEFINER`, dopo il suo permesso e il suo perimetro | la GUC porta la **chiave della riga** e il guard la confronta con la riga che giudica; e chi scrive e' il proprietario | la pubblicazione dei template, lo scope emittenti, la riconsegna di un reso, le righe contabili del fondo, la registrazione dei documenti interni di magazzino |
| **Interruttore del proprietario** (eccezione dichiarata) | una primitiva riservata, che la spegne prima di uscire | la GUC accesa, e chi scrive e' il proprietario | il reset dei lotti |
| **Di manutenzione**, dagli strumenti DBA | uno strumento lanciato come `zeroerp_owner`; l'applicazione non lo esegue | la GUC, e il proprietario | la toponomastica e gli indirizzi di una via ([Riclassificazione vie](/guide/riclassificazione-vie)) |
| **Di manutenzione del framework** | la sessione del migratore | `script.fn_porta_manutenzione_aperta`, che lascia una riga in `dbops.porte_manutenzione_passaggi` | il lucchetto di colonna, il blocco `DELETE`, il seed di primo impianto, l'append-only dei log di vendita ([Automazione DB](/guide/automazione-db), «Le porte di manutenzione») |
| **Sola GUC** (scelta dichiarata) | l'applicazione | la sola GUC | il legame di una riga di bolla in bozza; il bypass del `tx_id`, che non e' una porta |

**La porta sulla riga.** E' la forma di regola. Se il guard ha anche
un'eccezione per il seed, la riconosce dalla **sessione del migratore**
(`dbops.fn_sessione_del_migratore`), non dal proprietario: dentro un verbo
`SECURITY DEFINER` il proprietario e' chiunque lo chiami. Le chiavi che le
porte portano: la pubblicazione dei template, l'id del modello; lo scope
emittenti, l'`auth_user_id` dell'operatore che il verbo sposta; la riconsegna
di un reso, l'id del reso, e l'esenzione vale per i soli articoli di quel
reso; le righe contabili del giro dei fondi, l'id dell'atto che la primitiva
sta cancellando, e il guard la onora solo sulle righe di quell'atto; la
registrazione dei documenti interni di magazzino, l'id del documento, in una
GUC per famiglia (`zeroerp.magazzino_posting_inventario`,
`zeroerp.magazzino_posting_rettifica`, `zeroerp.magazzino_posting_trasferimento`).
Con quella GUC il guard della transizione lascia passare a «registrato» solo la
testata che la GUC nomina, e il guard delle righe lascia scrivere, a documento
confermato, solo le righe di quella testata.

**Una porta che un verbo puo' ereditare: la si spegne.** La seconda condizione,
il proprietario, la soddisfa **ogni** verbo `SECURITY DEFINER`, non solo quello
che apre la porta. Una GUC che l'applicazione accende da se' prima di chiamare un
altro verbo sullo stesso documento passerebbe quindi tutte e due le condizioni,
dentro un gesto che non registra niente. I documenti interni di magazzino lo
chiudono cosi': ogni verbo su un documento che esiste (modifica, cambio di stato,
eliminazione, le righe) prende la testata da
[`magazzino.fn_documento_interno_blocca`](/dbzero/magazzino/funzioni/fn_documento_interno_blocca),
che per prima cosa **spegne la GUC della sua famiglia**; solo la registrazione
(`magazzino.fn_posta_*`) la accende, dopo il suo permesso e dopo aver preso la
testata nel perimetro, e la spegne prima di uscire.

⚠️ **Un'eccezione dichiarata: la porta del reset dei lotti.** Li' la GUC resta un
**interruttore**, perche' i guard che la leggono stanno su molte tabelle e ognuno
dovrebbe risalire dalla sua riga al lotto per una strada diversa. Il limite lo
danno il proprietario e la durata: i guard la onorano solo se a scrivere e' il
proprietario (`vendite.fn_porta_reset_lotto_aperta`), e la accende solo la pulizia
del lotto, una primitiva riservata, che la spegne prima di uscire. Le sole
scritture che la porta vede sono quelle della pulizia.

**Le porte di manutenzione** servono a una correzione fuori dal flusso. Quelle
degli strumenti DBA si aprono come le altre, con la GUC e il proprietario: la
manutenzione la fa chi si collega come `zeroerp_owner`. Quelle dei trigger del
framework (il lucchetto, il blocco `DELETE`, il seed di primo impianto) si
aprono solo alla sessione del migratore, e lasciano traccia di ogni passaggio.

⚠️ **Due strade restano con la sola GUC, e sono scelte dichiarate** nella guida del
loro dominio: il legame di una riga di bolla **in bozza**, perche' la bozza la scrive
l'applicazione e niente e' ancora partito ([Gestione DDT](/guide/gestione-ddt),
«Chi toglie un legame»); e il bypass del `tx_id`, che non e' una porta: il trigger
non rifiuta mai una scrittura, decide solo quale `tx_id` timbrare
([tx_id](/guide/tx_id_implementation_guide)). Nessun'altra porta si apre con la
sola GUC (dal 2026-11-27); una strada nuova che lo fa e' un'eccezione, e la
dichiara la guida del suo dominio, col perche'.

Come si scrive una porta nuova, coi suoi pgTAP: [Linee guida
trigger](/linee-guida-trigger), «Una porta nel guard».

### 7.5 Il pannello di configurazione: un verbo generico

Il pannello «Gestione tabelle» manutiene decine di vocabolari di schemi
diversi con un solo form. Scrive con un verbo generico,
`config.fn_pannello_scrivi`, nella forma sull'oggetto:

* **la lista e' un dato del DB**: `config.tabelle_gestibili` ha una riga per
  tabella, con due capacita' distinte — `lookup` (serve le tendine
  dell'applicazione) e `pannello` (si manutiene dal pannello). Un pannello
  implica il lookup. Backend e frontend leggono la lista da li';
* **ogni riga nomina il suo oggetto** con la convenzione `(schema, tabella)`
  — per esempio `('magazzino', 'causali')` — e il verbo chiede `TUTTO` su
  quell'oggetto, cioe' sull'area a cui la tabella appartiene. Chi ha `TUTTO`
  solo su Configurazione non scrive le causali di magazzino;
* **le colonne scrivibili le dice una funzione**,
  `config.fn_pannello_colonne_scrivibili`: la usa il verbo per accettare i
  campi e il backend per costruire il form. Un campo che non si scrive e'
  rifiutato col suo nome, non scartato;
* **dove le righe le porta il programma, dal pannello non ne nascono**
  (`ammette_righe_nuove` spento nella lista): il pannello cambia solo le
  colonne dell'installazione. Per le causali di magazzino la descrizione e
  l'ordine; il verso e le regole, che il codice interpreta, restano al
  programma;
* **i cataloghi di tutte le aziende li scrive solo un SUPER_ADMIN**
  (`solo_super_admin` nella lista): i centri di riscossione, i due cataloghi degli
  stati contabili, i termini di pagamento. Il livello sull'area non basta, perche'
  una modifica cambia il lavoro di ogni azienda;
* **niente tabelle con perimetro**: il verbo, da proprietario, non vede la
  RLS, e ricopiare in un verbo generico le policy di ogni tabella ne farebbe
  una seconda sede. Le tabelle con RLS stanno nelle tendine e si scrivono dai
  loro endpoint; il verbo lo verifica da se', non si fida della lista;
* **fuori dal pannello anche cio' che ha un'altra porta o un altro padrone**:
  le tabelle con una gestione propria e il suo cancello (i profili di
  accesso, riservati al SUPER_ADMIN, e le altre con endpoint dedicati) e i
  vocabolari di sistema che il seed possiede e il codice interpreta per
  codice. Un pannello che li scrivesse sarebbe una seconda strada che salta
  il cancello della prima — nel caso dei profili, un modo per alzarsi i
  privilegi.

### 7.6 Chi si collega al database

Tutto cio' che questa guida descrive — profili, perimetri, verbi — vale per le
persone e per i processi che passano dall'applicazione. Sotto, il database ha
pochi **utenti tecnici**, sempre gli stessi in ogni installazione, ognuno con un
compito solo:

| Utente del database | Chi lo usa | Che cosa puo' fare |
| --- | --- | --- |
| `zeroerp_app` | l'applicazione, per ogni richiesta e per i lavori automatici | solo cio' che profili, perimetro e RLS permettono all'utente in sessione |
| `zeroerp_owner` | le migrazioni e i lavori di manutenzione | e' il proprietario di tutto; la RLS non lo filtra |
| `zeroerp_job` | il programmatore dei lavori notturni (pgAgent) | solo avviare i lavori previsti, che girano come proprietario |
| `zeroerp_log` | il canale che scrive i registri degli errori | solo aggiungere righe ai registri |

Due conseguenze per i permessi:

* **Nessun utente del database scavalca il perimetro.** Non esiste un utente
  «passepartout» per i lavori notturni: un lavoro che tocca i dati di un'azienda
  gira come l'applicazione, con l'utente tecnico di quell'azienda
  ([I lavori automatici](/guide/processi-automatici-classe-e-identita)). Il
  controllo `dbops.vw_processi_che_bypassano` resta vuoto finche' e' cosi'.
* **Il proprietario non lavora per conto di nessuno.** E' l'unico che la RLS
  non filtra, e per questo fa solo migrazioni e manutenzione. Il controllo
  `maintenance.vw_job_run_da_superuser` segnala un lavoro notturno eseguito da un
  amministratore del server invece che da `zeroerp_job`.

I nomi, le regole e la loro installazione: [Provisioning ruoli DB](/dev/backend/provisioning-db-roles)
e [Installazione](/installazione).

---

## 8. Interfaccia di gestione (mockup concettuale)

### 8.1 Configurazione reparto

La schermata di configurazione di un reparto mostra in un'unica
maschera tutto cio' che gli operatori del reparto erediteranno.

L'intestazione indica il reparto (es. "Amministrazione") e il numero
di operatori attualmente associati, cosi' l'amministratore sa in
partenza l'impatto di ogni modifica.

Nella prima sezione viene mostrata la matrice **Aree funzionali x
Livello**: per ogni area (Anagrafiche, Vendite, Acquisti, Catalogo,
Configurazione, Contabilita', Magazzino, Pagamenti, Storico, Core)
l'amministratore seleziona uno tra `TUTTO`, `LETTURA` o `BLOCCATO`.
Una configurazione tipica del reparto Amministrazione puo' essere
`TUTTO` su Anagrafiche, Vendite e Pagamenti; `LETTURA` su Acquisti,
Catalogo, Contabilita' e Storico; `BLOCCATO` su Configurazione,
Magazzino e Core.

Nella seconda sezione compare l'elenco delle **Azioni di processo**
disponibili, ciascuna con un flag di abilitazione. Le azioni marcate
come pericolose (es. "Genera fatture da lotti") sono evidenziate
graficamente perche' meritano attenzione specifica: tipicamente
restano disabilitate a livello di reparto e vengono concesse solo
puntualmente come override a singoli operatori.

Al salvataggio viene mostrato esplicitamente il numero di operatori
che subiranno l'effetto della modifica (es. "Impatta 5 operatori"),
cosi' l'amministratore conferma consapevolmente una variazione che
ridistribuisce permessi a piu' persone.

### 8.2 Configurazione utente

La schermata di configurazione di un singolo operatore mostra sia cio'
che **eredita** dal reparto sia cio' che il reparto ha modificato
specificamente per lui.

L'intestazione riporta nome dell'utente, reparto di appartenenza e
l'emittente fiscale su cui puo' operare (es. "ACME S.r.l."). Se non ne ha
nessuno, l'assenza va mostrata come **configurazione mancante**, non come
"nessun limite": senza riga l'operatore non vede nessun emittente (§4.9).

La prima sezione e' la matrice **Aree x Livello**, identica per forma
a quella di reparto, ma con una distinzione visiva tra livello
ereditato e livello forzato da override. Ogni riga ha un pulsante
"override" che, attivato, consente di alzare o abbassare il livello
solo per quell'utente.

La sezione **Eccezioni oggetto** (opzionale) elenca gli override
individuali su singoli model. E' la forma di controllo piu' fine:
puo' lasciare un operatore con `TUTTO` sull'area Anagrafiche ma
riportarlo a `LETTURA` solo sul model `clienti`. Questa lista resta
vuota di default e cresce solo per casi giustificati.

La sezione **Azioni** ricalca la stessa logica: mostra le azioni
abilitate dal profilo del reparto e consente all'amministratore di
forzare eccezioni puntuali con pulsante "override" e motivo
descrittivo (obbligatorio per tracciabilita' audit).

---

## 9. Diagrammi ER

Il modello dati e' suddiviso in tre diagrammi per leggibilita'.

### 9.1 Profilo reparto — ereditarieta'

Il cuore del sistema: ogni reparto (`unita_organizzative`) ha un profilo
che definisce il livello di accesso per area e le azioni di processo abilitate.
Tutti gli operatori del reparto ereditano questo profilo automaticamente.

```mermaid
erDiagram
    unita_organizzative {
        int id PK
        varchar codice
        varchar descrizione
    }

    aree_funzionali {
        int id PK
        varchar codice
        varchar schema_db
    }

    azioni_processo {
        int id PK
        int area_id FK
        varchar permission_codename
        boolean pericolosa
    }

    profili_accesso {
        int id PK
        enum tipo "REPARTO|PORTALE|AD_HOC|SUPER_ADMIN"
        varchar codice UK
        varchar descrizione
        boolean attivo
    }

    profili_accesso_bindings {
        int id PK
        int profilo_accesso_id FK
        int unita_organizzativa_id FK "se tipo=REPARTO"
        enum ruolo_applicativo "se tipo=PORTALE"
        bigint identita_digitale_id FK "se tipo=AD_HOC"
        boolean attivo
    }

    profili_accesso_aree {
        int id PK
        int profilo_accesso_id FK
        int area_id FK
        enum livello
    }

    profili_accesso_azioni {
        int id PK
        int profilo_accesso_id FK
        int azione_id FK
        boolean abilitata
    }

    profili_accesso ||--o{ profili_accesso_bindings : "bind a UO/ruolo/identita"
    profili_accesso ||--o{ profili_accesso_aree : "livello per area"
    profili_accesso ||--o{ profili_accesso_azioni : "azioni abilitate"
    unita_organizzative ||--o{ profili_accesso_bindings : "profilo REPARTO"
    aree_funzionali ||--o{ profili_accesso_aree : "livello per area"
    azioni_processo ||--o{ profili_accesso_azioni : "abilitazione"
    aree_funzionali ||--o{ azioni_processo : "contiene"
```

### 9.2 Catena identita' e profilo di accesso

`auth_user` e' collegato al resto del modello tramite il bridge **generico**
`identita_digitali`: un `auth_user` puo' avere N identita attive, una per
`ruolo_applicativo` (e, per il cliente, una per azienda). Ogni identita si aggancia
a un `soggetti_ruoli` (dipendente, cliente, fornitore); quella del cliente porta
anche l'azienda (`emittente_soggetto_ruolo_id`). Il profilo di accesso si ottiene
tramite `profili_accesso_bindings`, che ammette tre modalita' di aggancio: diretta
all'identita (AD_HOC), per ruolo applicativo (il preset del cliente e del
fornitore), per unita' organizzativa (ereditarieta' reparto per operatori).

Il bridge non ha alternative: `risorse_umane_auth_user`, la tabella che teneva il
ponte "solo dipendenti", **non esiste in nessuna forma**. Tutti i lettori passano da
`identita_digitali` (`ruolo_applicativo = 'OPERATORE'` per gli operatori interni).

```mermaid
erDiagram
    auth_user {
        int id PK
        varchar username
        varchar email
        boolean is_superuser
        boolean is_active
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
    }

    soggetti_ruoli {
        bigint id PK
        uuid soggetto_id FK
        int tipo_ruolo_id FK
    }

    risorse_umane {
        bigint id PK
        bigint soggetto_ruolo_id FK
        int qualifica_id FK
        int unita_organizzativa_id FK
    }

    unita_organizzative {
        int id PK
        varchar codice
    }

    profili_accesso {
        int id PK
        enum tipo
        varchar codice
    }

    profili_accesso_bindings {
        bigint id PK
        int profilo_accesso_id FK
        int unita_organizzativa_id FK
        bigint identita_digitale_id FK
        enum ruolo_applicativo
    }

    user_override_aree {
        bigint id PK
        int auth_user_id FK
        int area_id FK
        enum livello
        date valido_dal
        date valido_al
    }

    user_override_oggetti {
        bigint id PK
        int auth_user_id FK
        varchar app_label
        varchar model_name
        enum livello
    }

    user_override_azioni {
        bigint id PK
        int auth_user_id FK
        int azione_id FK
        boolean abilitata
    }

    auth_user ||--o{ identita_digitali : "ha N vesti"
    soggetti_ruoli ||--o{ identita_digitali : "veste su SR"
    soggetti_ruoli ||--o| risorse_umane : "se ruolo RIS_UMANA"
    risorse_umane }o--|| unita_organizzative : "appartiene a"

    profili_accesso ||--o{ profili_accesso_bindings : "assegnato da"
    identita_digitali ||--o{ profili_accesso_bindings : "binding AD_HOC"
    unita_organizzative ||--o{ profili_accesso_bindings : "binding reparto"

    auth_user ||--o{ user_override_aree : "override area"
    auth_user ||--o{ user_override_oggetti : "override oggetto"
    auth_user ||--o{ user_override_azioni : "override azione"
```

> **Lettura.** Per un operatore: `auth_user` → `identita_digitali(OPERATORE)`
> → `soggetti_ruoli(RIS_UMANA)` → `risorse_umane` → `unita_organizzative` →
> `profili_accesso_bindings(per UO)` → profilo reparto (diagramma 9.1). Se
> esistono override individuali sull'`auth_user`, hanno priorita' massima.
>
> Per un cliente: `auth_user` → `identita_digitali(CLIENTE, azienda)`
> → `profili_accesso_bindings(per ruolo_applicativo=CLIENTE)` →
> profilo preset `CLIENTE_STANDARD`. Nessuna catena verso `risorse_umane` ne'
> `unita_organizzative`: il cliente non ha reparto. Il preset e' lo stesso su
> ogni azienda; cio' che cambia da una veste all'altra e' il perimetro (§6.3).
>
> Per SUPER_ADMIN: `auth_user` → `identita_digitali(OPERATORE)` →
> `profili_accesso_bindings(AD_HOC, identita_digitale_id=X, profilo=9100)`.
> La presenza di questo binding scatena il bypass totale nel resolver
> (cfr. §6.1, helper `script.fn_is_super_admin`).

### 9.3 Ambito emittente fiscale e override model

Due meccanismi ortogonali: la whitelist emittenti fiscali limita
l'**ambito operativo** dell'utente, mentre `area_model_overrides` e' il
catalogo degli oggetti personalizzabili e dell'area a cui ciascuno
appartiene.

```mermaid
erDiagram
    auth_user {
        int id PK
        varchar username
    }

    user_emittenti_fiscali {
        bigint id PK
        int auth_user_id FK
        bigint emittente_fiscale_id FK
    }

    emittenti_fiscali {
        bigint id PK
        bigint soggetto_ruolo_id FK
    }

    aree_funzionali {
        int id PK
        varchar codice
        varchar schema_db
    }

    area_model_overrides {
        int id PK
        varchar app_label
        varchar model_name
        int area_id FK
        boolean riservato
    }

    area_model_relations {
        int id PK
        varchar padre_app_label FK
        varchar padre_model_name FK
        varchar figlio_app_label FK
        varchar figlio_model_name FK
        int area_id FK
    }

    user_override_oggetti {
        bigint id PK
        int auth_user_id FK
        varchar app_label FK
        varchar model_name FK
    }

    auth_user ||--o{ user_emittenti_fiscali : "scope"
    emittenti_fiscali ||--o{ user_emittenti_fiscali : "limita a"
    aree_funzionali ||--o{ area_model_overrides : "assegna l'area"
    area_model_overrides ||--o{ user_override_oggetti : "solo se non riservato"
    area_model_overrides ||--o{ area_model_relations : "padre o figlio, nella stessa area"
```

> **Nota:** `user_emittenti_fiscali` e' l'assegnazione **1-a-1** fra operatore ed
> emittente (al massimo una riga per utente) ed e' **fail-closed** (§4.9): senza
> righe non si vede nessun emittente, e la riga mancante e' un errore di
> configurazione. Chi ne e' privo si conta in `dbops.vw_operatori_senza_emittente`,
> che **deve restare a zero righe**.
> Un override per oggetto punta al catalogo: senza la sua riga, o con la
> riga riservata, non si salva (§4.3).

---

## 10. Riepilogo architettura

**Modello capability:**

* **Aree funzionali** → `config.aree_funzionali` (schema DB = area, automatico)
* **Profili di accesso** → `config.profili_accesso` (tipo REPARTO / PORTALE / AD_HOC), contenitore capability generalizzato
* **Livello accesso area** → `config.profili_accesso_aree` (TUTTO / LETTURA / BLOCCATO per profilo)
* **Azioni di processo** → `config.azioni_processo` + `config.profili_accesso_azioni` (abilitate per profilo)
* **Assegnazione profilo** → `config.profili_accesso_bindings` con tre modalita' (AD_HOC / ruolo_applicativo / unita_organizzativa), priorita' AD_HOC > ruolo_applicativo > reparto

**Modello identita:**

* **Bridge identita** → `anagrafiche.identita_digitali` (1 auth_user ↔ N vesti attive), con `ruolo_applicativo` per ogni identita e l'azienda sulla veste del cliente; le vesti del cliente sono sotto il perimetro dell'azienda
* **Bypass SUPER_ADMIN** → binding AD_HOC al profilo `SUPER_ADMIN` (id 9100) + helper `script.fn_is_super_admin`; il resolver ritorna TUTTO su ogni area a catalogo e accesa, e concede ogni azione non ritirata di quelle aree
* **Propagazione identita** → `JwtAuditAuthentication` + JWT claim `identita_id`; popola GUC `app.current_identita_id`, `app.ruolo_applicativo`, `app.soggetto_ruolo_id` (tripla tutto-o-niente)

**Override individuali (invariati):**

* **Override utente area** → `config.user_override_aree`, sovrascrive profilo con validita' temporale
* **Override utente oggetto** → `config.user_override_oggetti`, sovrascrive area per singolo model
* **Override utente azione** → `config.user_override_azioni`, sovrascrive profilo per singola azione

**Scope dati:**

* **Ambito operatore** → `config.user_emittenti_fiscali` + le policy `rls_<tabella>_ef_whitelist`, **fail-closed**: senza righe non si vede nessun emittente
* **Ambito cliente e fornitore** → le policy sul perimetro dei conti (i conti del soggetto con l'azienda della veste) e sul soggetto-ruolo del fornitore (RLS nativa PostgreSQL, no filtro manuale lato BE)

**Enforcement:**

* **Permission class API** → `ZeroERPPermission` (rotte di dominio) / `PortaleBasePermission` (portale) / `ShopBasePermission` (shop), una per namespace
* **Ambito dati operatore** → condizione di scope nei repository (`add_emittente_scope_condition`, il perimetro degli emittenti) + RLS sulle tabelle del perimetro
* **Defense-in-depth** → trigger DB + RLS policy + scope functions `script.fn_scope_*`; fail-closed su tripla GUC incoerente
* **Utenti del database** → quattro utenti tecnici fissi (§7.6), nessuno dei quali scavalca la RLS lavorando per conto di un'azienda
* **Permesso nella scrittura** → verbi DB con `fn_guard_azione` / `fn_guard_livello` / `fn_guard_livello_area` / `fn_guard_super_admin` nella prima riga; tabelle protette in sola lettura per l'app (loop dei grant); il pannello di configurazione scrive col verbo generico `config.fn_pannello_scrivi`

---

## 11. Nota sulla scelta architetturale: ereditarieta'

Il sistema adotta il modello a **ereditarieta'** per i profili reparto.
Questa scelta:

**Semplifica la manutenzione:** un cambio di policy aziendale si applica
modificando il profilo del reparto, senza toccare i singoli utenti.

**Richiede attenzione:** modificare il profilo di un reparto ha impatto
immediato su tutti gli operatori associati. L'interfaccia deve sempre
mostrare il numero di operatori impattati prima di confermare modifiche.

**Preserva la flessibilita':** le eccezioni individuali (override) hanno
sempre priorita' sul profilo ereditato, permettendo personalizzazioni
puntuali senza compromettere il modello generale.

Questo pattern e' analogo al fallback per contesto gia' adottato nella
gestione contatti (default soggetto -> ruolo -> utility) e risulta
coerente con la filosofia di Zero ERP.

---

## 12. Evoluzioni future

- **Row-Level Security (RLS):** attiva per lo **scope emittente degli operatori** su
  fatture, scadenze, lotti, ordini, preventivi, contratti, offerte, documenti
  generati, pratiche e billing account. Le policy del **cliente** (la veste
  `CLIENTE`, sui conti della sua azienda) stanno sulle stesse tabelle e si aprono
  solo a una sessione con quella veste; le vesti e i loro legami sono sotto il
  perimetro dell'azienda (§6.3).
- **Ambito per unita' organizzativa sui dati:** limitare la visibilita' delle righe
  per reparto.
- **Workflow permissions:** stati avanzati (es. transizione BOZZA → EMESSA) come
  azioni di processo.
- **Audit trail permessi:** log storico delle modifiche ai profili e agli override.
- **Dashboard permessi operatore:** la vista riepilogativa "cosa puo' fare questo
  utente" e' coperta dall'endpoint dei permessi effettivi (§13) e dal pannello
  per area dell'operatore, dove un figlio ha una riga sola, dopo i suoi padri,
  con i padri nominati («di: …»).

---

## 13. Diagnostica: cosa puo' fare questo utente

### 13.1 L'endpoint dei permessi effettivi

`/api/v1/amm-software/operatori/{id}/permessi-effettivi/` (solo SUPER_ADMIN) restituisce
la risoluzione per l'operatore indicato, letta dalle funzioni DB che usano anche i
resolver (`script.fn_get_permessi_effettivi_azioni` e `..._oggetti`):

* `azioni` — per ogni azione attiva: se è abilitata da sola, il livello dell'area e
  quello minimo che chiede, se è abilitata davvero e se il tetto dell'area la ferma;
* `oggetti` — per ogni model di `config.area_model_overrides`: l'override, il livello
  dell'area, quello specifico, quello applicato e se il tetto dell'area lo ferma.

Il livello di un'area è l'override o l'ereditato, che il pannello mostra già. Fino al
2026-12-01 c'era anche un riepilogo per area in `core`
(`users/{id}/permessi-effettivi/`), ritirato perché nessuno lo chiamava.

Serve quando un operatore risulta `BLOCCATO` su un model specifico e bisogna
distinguere la causa: override oggetto, profilo dell'area, tetto dell'area o
configurazione assente. Per il tetto, il pannello permessi dell'operatore mostra
la voce come «limitata dall'area».

Se un operatore ha `TUTTO` sul cliente, sul fornitore o sul soggetto e la
**creazione** gli viene rifiutata (`E_PERMESSO_NEGATO`, col «Salva» spento e il motivo
a schermo), la causa e' un figlio: `indirizzo` o `contatto` non sono in `TUTTO`
(§4.3). Lo stesso per «Approva» su una domanda d'iscrizione, che crea un cliente.

### 13.2 L'audit degli override

`/permessi-audit/` traccia la timeline degli override. La storia vive nelle tabelle
dello schema `storico`, fra cui `storico.user_override_oggetti`. Il chi e il quando li
scrive l'audit; il perche' e' il `motivo` della voce, obbligatorio (§4.8, «Ogni
override ha un motivo»): una voce tolta tiene il suo ultimo motivo nella storia.

### 13.3 Due difese che non si vedono a schermo

Spiegano rifiuti altrimenti incomprensibili, e vale la pena conoscerle prima di
diagnosticarli:

* **Anti-lockout sull'ultimo `SUPER_ADMIN`.** Il sistema tiene sempre almeno
  un amministratore **senza scadenza**: una veste `SUPER_ADMIN` utilizzabile
  oggi, senza data di fine sulla veste e sul rapporto di lavoro, con la
  credenziale non bloccata. Lo presidiano quattro guard, uno per ogni strada
  da cui la garanzia si perde (il legame al profilo, la veste, il rapporto di
  lavoro, il blocco della credenziale): una scrittura che lascerebbe il
  sistema senza un amministratore così si rifiuta con
  `E_PROFILO_ULTIMO_SUPER_ADMIN`. Le scritture che migliorano la garanzia
  passano sempre. La regola per intero sta nella nota
  [«Resta sempre almeno un SUPER_ADMIN che non scade»](/dbzero/anagrafiche/_ultimo-super-admin)
  e nella guida [Risorse umane e accessi](/guide/risorse-umane-e-accessi),
  §«L'ultimo amministratore non scade».
* **Piu' vesti, un solo accesso.** Un `auth_user` puo' avere insieme un'identita'
  `OPERATORE` e una `CLIENTE` attive (es. un dipendente che e' anche cliente
  B2B della sua azienda), o due vesti `CLIENTE` su due aziende. Il login resta possibile finche' **almeno una** veste e'
  utilizzabile: la veste disattivata viene bloccata dalle policy, senza spegnere
  l'account.

---

{% include-markdown "signature-core.md" %}
