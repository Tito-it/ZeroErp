# Brief BE/FE/DB — Verifica di sicurezza del 2026-12-25: i rilievi e chi li chiude

## ⏭️ Chi riparte — aggiornato al 2026-12-26

**✅ CHIUSO il 2026-12-26 e archiviato.** Non riparte nessuno: rilievi, metà DB, metà BE/FE, collaudo a video, log di nginx su
`backend-dev`, vhost di produzione e guida di installazione sono fatti. Ciò che la verifica non ha coperto è in §8.
Decisioni D-VS-1 … D-VS-10 prese da Tid il 2026-12-25, D-VS-11 … D-VS-14 il 2026-12-26.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ | il commit di S-1, S-1b, S-3 … S-11, B-16 e B-26, dopo la revisione (2026-12-25; ciò che non è provato è detto nei singoli rilievi) | §3 | — |
| 2 | ✅ | ricaricare il backend di sviluppo (2026-12-26) | — | — |
| 3a | ✅ | la metà DB di S-2, S-10 e B-29: `20261224-84 … -92` e `20261225-10` applicati, pgTAP verdi, `/verifica-db` fatta, doc rigenerata (2026-12-25) | §6.8 … §6.10 | — |
| 3b | ✅ | S-5 in RLS: `/verifica-db` fatta, `20261226-01 … -20` e i due CSV applicati, pgTAP verdi, doc rigenerata, commit (2026-12-26) | §6.13 | — |
| 3f | ✅ | S-5 in RLS: il censimento dei lettori e i test sul database vero (2026-12-26). Ne esce la riga 3g | §6.14 | — |
| 3g | ✅ | D-VS-13 e D-VS-14: `20261226-42 … -47` applicati, `/verifica-db` fatta, pgTAP verdi, doc rigenerata, commit (2026-12-26) | §6.15 | — |
| 3e | ✅ | il nome dei file dei template: `20261226-48`, applicato (2026-12-26) | §6.15 | — |
| 3h | ✅ | la chiave i18n, la policy e il ripiego del codice nuovo; il numero assente nel nome del file: scritto e provato (2026-12-26), `/verifica` fatta in un'altra sessione, commit (2026-12-26) | §6.17 | — |
| 3i | ✅ | collaudato (Tid, 2026-12-26); a video: l'anteprima di una bolla in bozza (`ddt.pdf`) e di un documento numerato (il numero nel nome); il cambio di natura da un operatore, su un soggetto con un titolo IVA presentato a un'altra azienda (la frase generica nella tendina); nel drawer del modello, l'esempio sotto «Pattern nome file» | §6.17 | 3h |
| 3c | ✅ | L-1: `20261225-11 … -13` applicati, `/verifica-db` fatta, pgTAP verdi, doc rigenerata, commit (2026-12-25) | §6.12 | — |
| 3d | ✅ | L-1: i quattro test scrivono i registri con la fixture del DB (2026-12-26); entrano in `Tito-dev` insieme al lavoro DB | §6.12 | — |
| 4 | ✅ | S-2, B-29 e L-2 (D-VS-10), 2026-12-26 | §6.14 | — |
| 4b | ✅ | a video: il drawer dei parametri, da amministratore e da operatore; tutto a posto (Tid, 2026-12-26) | §6.14 | — |
| 4d | ✅ | la colonna «Codice» a 420, applicata con la riga 3g (2026-12-26). Dal collaudo di Tid: nella lista delle impostazioni la colonna «Codice» è stretta. In `80_data/sql/ui/lista_colonna.csv`, id 1120 (lista 108, `code`): `larghezza_default` da 220 a **420**, che contiene il codice più lungo (49 caratteri a spaziatura fissa). Nessuna modifica FE: la larghezza la decide il catalogo | §6.15 | — |
| 4e | ✅ | dal collaudo (Tid, 2026-12-26): quanti utenti e quante categorie cliente hanno un valore loro, come due colonne della lista delle impostazioni. `20261226-51` e due CSV applicati, pgTAP verdi, doc rigenerata, commit, collaudato a video (Tid, 2026-12-26) | §6.16 | — |
| 4f | ✅ | a video: nel drawer dei parametri, l'elenco di chi ha un valore suo; collaudato (Tid, 2026-12-26) | §6.14 | — |
| 4g | ✅ | la `/verifica-db` di `20261226-51`, fatta (Tid, 2026-12-26) | §6.16 | — |
| 4c | ✅ | la `/verifica` in un'altra sessione e il commit della metà BE/FE (2026-12-26) | §6.14 | — |
| 5 | ✅ | la revisione (`/verifica`) e il commit dei rilievi bassi (2026-12-25) | §4.1 | — |
| 6 | ✅ | `zeroerp-log.conf` in nginx su `backend-dev` (B-9): attivo, il token esce `***` nel log (Tid, 2026-12-26). Ogni altra macchina che espone ZeroErp lo rifà | §7 | — |
| 6b | ✅ | nel repo: il vhost di produzione, provato con un nginx temporaneo, e «Andare in produzione» nella guida di installazione (2026-12-26) | §6.18 | — |
| 7 | ✅ | la suite intera, con rossi solo di altri lavori, e l'archiviazione (2026-12-26) | §6.18 | — |

**Decisioni aperte di Tid:** nessuna.
**Da committare:** niente. La metà BE/FE di §6.15 (riga 3h, §6.17) è committata il 2026-12-26. L'elenco delle personalizzazioni (riga 4f) è committato il 2026-12-26. La metà BE/FE è nel commit del 2026-12-26, insieme al giro BE/FE di
`brief-db-progressivo-numerico-sui-documenti` (`pagamenti_repository.py` porta modifiche di tutti e due).

> **Brief vicini verificati (2026-12-25):** nessuno aperto sul tema. In `work-done/2026/` stanno
> [brief-be-fe-sicurezza-header-token-mfa](brief-be-fe-sicurezza-header-token-mfa.md)
> (chiuso il 2026-10-02: header, token, secondo fattore; questo brief non ne riapre le decisioni) e
> [analisi-sicurezza-aggiornata](analisi-sicurezza-aggiornata.md) (assistente AI,
> chiusa: S-8 è un punto che quell'analisi non aveva visto).
> [brief-be-documenti-risorse-esterne-render-pdf](brief-be-documenti-risorse-esterne-render-pdf.md)
> ha chiuso le risorse esterne del render; S-1 è sul sorgente del template, che lì non era in perimetro.
>
> **Guide verificate (2026-12-25):** [sicurezza](../../../guide/sicurezza.md), **aggiornata** (§7); [sicurezza e qualità statica](../../sicurezza-e-qualita-statica.md), coerente;
> [architettura multi face auth](../../../guide/architettura-multi-face-auth.md) §3.2 e §7,
> **aggiornata**; [documenti e stampe](../../../guide/documenti-e-stampe.md), guida indietro,
> **aggiornata** con S-1; [configurazione liste](../../../guide/configurazione-liste.md) §2.4,
> **aggiornata** con S-9; [soggetti e ruoli](../../../guide/soggetti-e-ruoli-anagrafici.md), non diceva dei figli del ruolo, **aggiornata** con S-5; [integrazione AI](../../../guide/integrazione-ai.md), **aggiornata** con S-8;
> [configurazione Django](../../backend/configurazione-django.md) sezione Nginx, **guida indietro** (§7).

---

## 1. Che cosa è stato fatto, e i suoi limiti

Verifica in **sola lettura** del backend e del frontend contro ciò che le guide dichiarano, più una
ricerca delle classi di difetto che le guide non coprono. Quattro revisioni per area (login e
sessione; permessi e perimetro; injection, file e template; frontend), più gli strumenti statici e
la configurazione.

* **Nessuno scenario è stato eseguito contro l'applicazione.** «Confermato» vuol dire percorso
  letto per intero nel codice e nella doc del DB. Fa eccezione S-1, provato su un motore
  configurato come quello del progetto.
* La colonna «Riletto» dice se il rilievo è stato ricontrollato sul codice da chi ha scritto
  questo brief, oltre che dalla revisione che l'ha trovato. Un rilievo non riletto si rilegge
  prima di correggerlo.
* **Fatti datati, 2026-12-25** (non sono motivi): 798 rotte nell'URLconf, di cui 33 fuori dai due
  permessi di default; 264 `# noqa: S608` fuori dai test, tutti classificati; 86 versioni di
  template nel DB di sviluppo.

### Strumenti statici (2026-12-25)

| Strumento | Esito |
| --- | --- |
| `ruff check .` (regole `S` comprese) | zero rilievi |
| `npm audit --audit-level=high` | zero vulnerabilità |
| `pip-audit` sui due lock | la sola CVE-2026-137940 su `pillow`, già esclusa in CI il 2026-12-22 (nessuna versione la chiude; `ImageMath` non è usato) |
| `manage.py check --deploy` | il solo `W004`, HSTS a `0` su `backend-dev` per scelta |

---

## 2. Che cosa regge

Detto una volta, perché chi corregge non lo rimetta in discussione.

* **SQL injection: nessuna.** Ordinamento, filtri, nomi di tabella e di funzione vengono da
  whitelist chiuse nel codice o dal catalogo in sola lettura per l'app; i valori sono parametri.
  La configurazione delle liste non viene mai interpolata.
* **Permessi fail-closed**: una view senza area è negata; un metodo non previsto passa prima dai
  permessi. Nessuna via per darsi profili o permessi, nessun mass assignment.
* **Fra aziende**: nessun accesso sulle tabelle sotto RLS; la connessione è `zeroerp_app`, senza
  bypass; i GUC si azzerano a ogni richiesta.
* **Login**: nessun modo di avere una sessione senza password, di saltare il secondo fattore o di
  assumere una veste non propria. Veste e ruolo si rileggono dal DB a ogni richiesta.
* **Cookie del refresh**: `HttpOnly`, `SameSite=Strict`, e il rinnovo pretende `X-Requested-With`.
* **Token monouso**: `secrets`, hash a DB, consumo sotto lucchetto; i link non partono dall'`Host`.
* **Render PDF**: il fetcher ammette solo `asset:` e `data:`.
* **Frontend**: access solo in memoria, zero `v-html` con regola in errore, corpo delle email
  mostrato come testo, anteprime in `iframe sandbox`, store azzerati al logout, build senza
  sourcemap né segreti.
* **Configurazione**: `settings.py` corrisponde alla guida (segreti obbligatori, DEBUG spento di
  default, niente admin, IP dal solo proxy fidato).

---

## 3. I rilievi da critico a medio

| # | Gravità | Riletto | Rilievo | Chi |
| --- | --- | --- | --- | --- |
| S-1 | critica | sì | Il sorgente del template esegue codice sul server | BE ✅ |
| S-2 | alta | sì | Un operatore si alza da solo la soglia di sconto | DB + BE |
| S-3 | medio-alta | sì | La revoca non è atomica rispetto al rinnovo del refresh | BE ✅ |
| S-4 | media | sì | Il documento generato non è legato alla sorgente del path | BE ✅ |
| S-5 | media | no | I figli del ruolo non hanno perimetro | BE ✅; RLS ✅ (§6.13) |
| S-6 | media | sì | Formule nelle celle degli export | BE ✅ |
| S-7 | media | sì | Il logout fallito si presenta come riuscito | FE ✅ |
| S-8 | media | no | La conferma dell'assistente AI non è legata alla proposta | BE + FE ✅ |
| S-9 | media | no | La colonna `BLOCCATO` arriva nel JSON della lista | BE ✅ |
| S-10 | media | no | Il freno del login ha come chiave l'IP esatto | BE ✅, poi DB |
| S-11 | media | sì | `.dockerignore` non esclude i segreti di oggi | BE ✅ |

### S-1 — Il sorgente del template esegue codice sul server ✅

`render_service._render_html_with_jinja` compilava il sorgente con l'`Environment` normale di
Jinja2. Il sorgente lo scrive chi ha l'azione `documenti_template_manage`: un'espressione che
risale dagli oggetti del motore agli interni di Python (`cycler.__init__.__globals__.os`) esegue
comandi con l'utente del backend, e l'output torna nel PDF. Da lì si leggono `.env.systemd` e, con
la connessione dell'app, i dati di ogni azienda.

**Fatto il 2026-12-25**: `ImmutableSandboxedEnvironment`. La `SecurityError` è una `TemplateError`
ed esce come `E_DOCUMENTI_RENDER_FAILED`. Test 29-31 di `test_render_service.py`: cinque strade di
risalita rifiutate (viste rosse prima della correzione), il context non modificabile, i costrutti
dei template standard ammessi. I template a seed e le versioni del DB di sviluppo chiamano il solo
metodo `.get()` e non toccano attributi con l'underscore (letto il 2026-12-25: è un controesempio
che non c'è, non la prova che nessuna installazione ne abbia).

**S-1b, il nome del file ✅ (2026-12-25).** `document_generation_service.py:1218` espandeva
`file_name_pattern` con `str.format(pattern, **context)`: un pattern attraversa gli attributi degli
oggetti del context (`{documento.__class__}`), e `AttributeError` non è fra le eccezioni
catturate. Stesso permesso di S-1. Ora si
sostituiscono i soli segnaposto semplici `{nome}`. La sandbox non mette tetti a tempo e memoria: un
ciclo enorme nel template resta un costo per il processo, accettato (D-VS-6).

### S-2 — Un operatore si alza da solo la soglia di sconto

`ParameterOverrideView` (`core/api/views_parameters.py:293-413`) ha `skip_area_check`, e il ramo
`scope=user` non chiede né amministratore né azione. Il gate dei prezzi
(`vendite/services/_pricing_gate_helpers.py:151-167`) risolve `VENDITE_MAX_SCONTO_PCT` e
`VENDITE_MAX_MAGGIORAZIONE_PCT` partendo dall'override personale. Un operatore con
`prezzo_override_manuale` scrive il proprio override a 100 e da lì non incontra più
`E_PRICING_SCONTO_ECCESSIVO` né la pratica di approvazione.

Il trigger `guard_ammette_override` non lo ferma: i due parametri hanno `ammette_override = true`,
perché l'override per utente è previsto. Manca **chi** lo può scrivere: un parametro che è una
soglia di autorizzazione non lo scrive l'interessato. La forma è D-VS-1; la regola va
nel DB oltre che nella view, come ogni permesso dei domini nuovi.

**Metà DB applicata il 2026-12-25**: §6.8. **BE/FE fatto il 2026-12-26**: §6.14.

### S-3 — La revoca non è atomica rispetto al rinnovo del refresh ✅

`blocca_token_sessioni` (`core/services/revoca_token.py:77-110`) legge gli `OutstandingToken` e poi
scrive la blacklist, senza lucchetto; il rinnovo (`core/api/auth_views.py:607-724`) ruota senza
lucchetto e senza transazione. `sessione_aperta` il lucchetto ce l'ha, ma il rinnovo non passa di lì.

* Un refresh rubato, rinnovato nell'istante di un cambio password o di un «revoca tutte», lascia
  un successore fuori dalla blacklist.
* Da lì il rinnovo guarda firma, blacklist, `is_active` e veste: non `bloccata_at`, non il cambio
  password.
* Ogni rotazione rifà la scadenza: la sessione non ha una fine assoluta dal login.
* Un refresh già ruotato e ripresentato dà 401, ma la famiglia `sid` resta viva: il riuso non si
  rileva.

Correzione: rinnovo e revoca sullo stesso lucchetto (la riga dell'utente), il rinnovo che rilegge
lo stato della sessione a DB, una scadenza assoluta, la chiusura del `sid` al riuso (D-VS-2 per le
ultime due). Spegnere la veste o l'utente funziona già sempre.

**Fatto il 2026-12-25.** Rinnovo, revoca e scelta della veste prendono lo stesso lucchetto sulla
riga dell'utente (`lucchetto_sessioni`); la sessione finisce 12 ore dopo il login, rinnovi compresi;
un refresh già ruotato che torna dopo più di 10 secondi chiude la sessione (`RIUSO_REFRESH`).
Trovato nel farlo: la revoca per veste non vedeva una sessione mai rinnovata, perché il registro dei
token teneva la forma senza veste; corretto. Test sul DB vero in `test_sessione_fine_e_riuso_db`.
La fila fra due connessioni reali è provata dal 2026-12-26, con B-29 (§6.14).

**Revisione del 2026-12-25 (`/verifica`).** La riga di audit (`session_audit_service._log_event`) inghiotte
i suoi errori, e ora gira dentro il lucchetto: un INSERT fallito lasciava la transazione guasta e si
portava via la blacklist appena scritta (500 al posto del 401, sessione ancora aperta). L'INSERT ha il
suo savepoint; lo prova `test_l_audit_che_fallisce_non_annulla_la_chiusura`, visto rosso prima.
**Lettore adeguato (ok Tid, 2026-12-25)**: il pannello delle sessioni attive teneva la finestra di un
giorno cablata nella query, e una sessione finita alle 12 ore vi restava «attiva». Ora la finestra è
`REFRESH_TOKEN_LIFETIME`, letta dalle impostazioni (`_parametri_sessioni_attive`); provato sul DB vero
in `test_oltre_la_durata_della_sessione_non_e_attiva`, visto rosso prima. Resta una stima per eccesso
(la fine vera è a 12 ore dal login, e dopo un cambio di veste è quella ereditata): accettata.

### S-4 — Il documento generato non è legato alla sorgente del path ✅

`documenti/api/sorgente_documenti_views.py` (`:382`, `:409`, `:428`, `:457`, `:507`) risolve la
sorgente del path con `_resolve_contesto(sorgente_id)` e poi passa al service il solo
`documento_id`; `get_documento_generato` (`documenti_repository.py:1534`) filtra per id ed
emittente. Il commento a `:419-422` promette «documento di altra sorgente → 404».

Chi ha `vendite.preventivo` in lettura e `vendite.fattura` bloccato scarica il PDF di una fattura
dal path di un suo preventivo; lo stesso per ristampa, allegati (lettura e aggiunta) e file. Resta
dentro l'emittente: il perimetro regge due volte. Correzione: tipo e chiave della sorgente, già
risolti, entrano nel `WHERE`.

**Fatto il 2026-12-25**: tipo e chiave della sorgente sono obbligatori nel service e nel `WHERE`, per
i cinque usi. La chiave è l'id o l'uid secondo la sorgente (il preventivo è a uid). Provato sul DB vero.

### S-5 — I figli del ruolo non hanno perimetro ✅

Le rotte `anagrafiche/ruoli/<sr_id>/conti-bancari/`, `…/contatti/`, `…/indirizzi/` accettano
qualunque `soggetto_ruolo_id`: i service non ricevono l'utente e le tabelle non hanno RLS. Altrove
il backend nasconde il ruolo cliente fuori perimetro (`_RUOLO_CL_SCOPE_SQL`,
`soggetti_repository.py:96-107`). Un operatore del solo emittente A legge IBAN e intestazione dei
clienti del solo emittente B, e con livello TUTTO modifica il legame del conto.

È un difetto solo se i figli del ruolo cliente sono dato dell'azienda: la guida
`soggetti-e-ruoli-anagrafici.md` dichiara soggetto e ruolo senza emittente e non diceva dei figli.
La risposta è D-VS-3: lo sono.

**Fatto il 2026-12-25** (D-VS-3: i figli seguono il ruolo). Le dieci view nascono da
`FigliDelRuoloAPIView`, che risponde 404 `E_ANAG_NOT_FOUND` prima di toccare il figlio; un
test-registro lo pretende da ogni rotta sotto `ruoli/<soggetto_ruolo_id>/`.
La regola **non** è `_RUOLO_CL_SCOPE_SQL`: quella chiede la riga `clienti`, che nella fase del
preventivo non c'è ancora, e chi scrive il preventivo avrebbe perso gli indirizzi. Il ruolo cliente
si vede se è visibile un suo **billing account**, come le istanze. Un ruolo cliente senza nessun
conto lo vede solo chi non ha restrizioni. Provato sul DB vero.

### S-6 — Formule nelle celle degli export ✅

`ui/services/lista_export_service.py:254-260` (CSV) e `:277-290` (XLSX) scrivono i valori come
sono. Un testo che inizia per `=`, `+`, `-`, `@` diventa una formula per chi apre il file; con
openpyxl la cella nasce di tipo formula. La sorgente è chiunque scriva un campo di testo mostrato
in una lista; se lo sia anche la domanda d'iscrizione anonima non è stato seguito fino in fondo.
Correzione nel solo punto d'uscita: apice davanti nel CSV, tipo stringa forzato nell'XLSX.

**Fatto il 2026-12-25** nel punto d'uscita, coi test 12-14 di `test_lista_export_service`.

### S-7 — Il logout fallito si presenta come riuscito ✅

`frontend/src/stores/auth.js:329-340` ingoia l'errore di `POST /auth/logout/` e pulisce la sola
memoria della pagina. Il cookie del refresh lo cancella solo il backend: resta valido, e il guard
su `/login` ripristina la sessione dal cookie (`router/index.js:768-774`). Su una macchina
condivisa chi apre l'applicazione entro la vita del refresh entra come l'utente precedente.
Correzione: dire all'operatore che l'uscita non è completata, e non mostrargli il login come
sessione chiusa.

**Fatto il 2026-12-25**: se il server non conferma, la pagina resta dov'è e l'operatore legge che
l'uscita non è completata. Un 401 vuol dire sessione già chiusa. Test 18 di `auth.spec.js`.

### S-8 — La conferma dell'assistente AI non è legata alla proposta ✅

`ai_assistant_service.py:78-93` tiene una sola conferma pendente, e l'ultima sovrascrive;
`_execute_confirmation` (`:443-506`) non confronta il `confirmation_id` generato a `:344-367`, e
il frontend non lo manda (`stores/ai.js:90`). Con due proposte nella stessa conversazione il server
esegue l'ultima, qualunque «Conferma» si prema; due conferme concorrenti eseguono due volte.
Permessi e RLS dell'utente restano. Correzione: la conferma porta l'identificativo, confrontato e
consumato in modo atomico.

**Fatto il 2026-12-25**: una voce in cache per proposta, con l'identificativo nella chiave; si consuma
prima di eseguire, e la seconda conferma non trova niente. Il pannello mostra ogni proposta col suo
riepilogo e i suoi pulsanti. Test 14-16 di `test_ai_assistant_service`, `ai.spec.js`.

### S-9 — La colonna `BLOCCATO` arriva nel JSON della lista ✅

`ui.fn_lista_colonne_livello` è letta dalla configurazione della lista e dall'export; niente in
`base_views.py` toglie il campo dalla risposta. La guida `configurazione-liste.md` §2.4 dice che la
colonna bloccata «non arriva alla lista». Il campo va tolto dal payload in un punto solo (D-VS-4).

**Fatto il 2026-12-25** (D-VS-4: il campo non parte). La base view registra la lettura, e
`success_response` toglie i campi dalle righe: ogni view con `lista_codice` è coperta. Resta `id`, la
chiave tecnica, e resta il campo che alimenta anche una colonna permessa. Provato sul DB vero con un
permesso di profilo. Nello stesso giro ritirato l'alias `task_runs` dei task run del lotto, che
ripeteva le righe fuori da `results`. **Resta** B-30.

### S-10 — Il freno del login ha come chiave l'IP esatto ✅ (BE)

Freno per provenienza e throttle (`request_context.py:185-195`, `throttling.py:43-44`,
`fn_check_blocco_login`) usano l'indirizzo intero. Chi cambia indirizzo sorgente non li fa mai
scattare: resta l'attesa crescente sulla credenziale, che si può usare contro il titolare fallendo
apposta a ogni riapertura della finestra. Da una sola macchina serve IPv6 sul vhost (un prefisso
/64 dà 2^64 indirizzi). Correzione: provenienza IPv6 normalizzata al /64; l'esenzione dall'attesa
per le provenienze già entrate con successo è **D-VS-5**.

**Fatto il 2026-12-25, lato BE**: freno e throttle contano un IPv6 per la sua rete /64
(`chiave_di_provenienza`); registri e audit tengono l'indirizzo intero. **Resta al DB** l'esenzione
di D-VS-5 (§6): il BE non cambia, la firma delle due funzioni basta.
**Applicata il 2026-12-25**: §6.9.

### S-11 — `.dockerignore` non esclude i segreti di oggi ✅

Esclude `.env`, ritirato il 2026-11-28, e solo alla radice. Un `docker build` da una macchina di
lavoro copia nell'immagine `backend/.env.systemd`, `backend/var/backup-env/`,
`backend/var/documenti/`, `backend/logs/` e `backend/.venv`. L'immagine della CI è pulita perché
nasce da un checkout senza quei file. Nello stesso giro: il `Dockerfile` non ha `USER`, e gunicorn
gira come root nel container.

**Scritto il 2026-12-25, non provato**: `.dockerignore` riscritto e container con l'utente `zeroerp`
(uid 10001). Sulla macchina di sviluppo Docker non c'è: lo prova lo smoke test della CI. ⚠️ Un volume
montato su `/app/logs` o `/app/var/documenti` va reso scrivibile a quell'uid.

---

## 4. I rilievi bassi

⚠️ La rilettura sul codice è nel §4.1 e corregge questa tabella dove differisce (B-7, B-13, B-14).
B-16 e B-26 sono chiusi (2026-12-25).
L'esito di ogni altro rilievo è nel §4.1.

| # | Rilievo | Dove | Correzione |
| --- | --- | --- | --- |
| B-1 | `SIMPLE_JWT` senza `SIGNING_KEY`: JWT, sfide del login e HMAC del nome tentato dipendono tutti da `SECRET_KEY` (riletto) | `settings.py:294-307` | una chiave dei JWT ruotabile da sola |
| B-2 | Corsa fra controllo del freno e registrazione del tentativo: in una raffica parallela passano più tentativi del tetto | `auth_views.py:370-411`, `password_con_freno.py:451-469` | registrare prima di verificare, stornare al successo |
| B-3 | La sfida della scelta veste vale 5 minuti anche dopo un cambio o reset password | `sfida_secondo_fattore.py:126-150` | un'impronta dell'hash della password nella sfida |
| B-4 | Cambio emittente: il refresh del cookie è confrontato per `user_id`, non per `sid` e `identita_id`; il `jti` resta lo stesso (plausibile: manca l'effetto sotto veste CLIENTE) | `emittente_attivo_views.py:128-183` | confrontare `sid`, e ruotare |
| B-5 | La conferma del secondo fattore non conta i codici sbagliati. È una scelta scritta (`secondo_fattore_service.py:211-214`, riletto) che dà la sessione per del titolare | idem | contare, e dopo N errori azzerare la configurazione |
| B-6 | Reset password: l'invio SMTP è sincrono, il tempo di risposta dice se la credenziale esiste | `password_reset_views.py:153-197` | spedire fuori dalla richiesta |
| B-7 | Login: una credenziale senza password utilizzabile risponde prima (plausibile) | `credenziale_ingresso.py:91` | un hash a vuoto anche in quel ramo |
| B-8 | L'access vale fino a 10 minuti dopo logout, revoca e blocco dell'admin; dichiarato solo per il reset | `jwt_audit_authentication.py:293-362` | rileggere `bloccata_at`, o dichiararlo in guida |
| B-9 | I token di iscrizione e di attivazione stanno nel path e finiscono in chiaro in `dbops.request_log` e nell'access log di nginx | `urls.py:197-199`, `request_log_middleware.py:77` | mascherare il segmento, o portarlo nel corpo |
| B-10 | Un `TypeError` interno esce come 400 col testo dell'eccezione; alcuni `IntegrityError` portano nomi di vincolo e colonna nel `detail` | `error_translator.py:111-118` e i sette punti elencati dalla revisione | `TypeError` come `E_GENERICO`; niente `str(IntegrityError)` nel `detail` pubblico |
| B-11 | `sanitize_email_html` ha un solo chiamante, l'anteprima del template; il corpo di bozze e registro torna non ripulito (oggi il FE lo mostra come testo) | `amm_software/api/email_views.py:513` | ripulire alla lettura |
| B-12 | Upload letti per intero in memoria prima del controllo di dimensione | `documenti/api/multipart_helpers.py`, `core/api/email_views.py:415` | `uploaded.size` prima della `read()` |
| B-13 | Asset SVG serviti inline col MIME dichiarato dal client | `template_service.py:299-300`, `documenti/api/views.py:935` | `Content-Disposition: attachment`, o rasterizzare |
| B-14 | Un a-capo nell'oggetto della mail non inietta header, ma l'eccezione sfugge all'`except` e la riga non passa a FAILED | `email_service.py:487-511` | rifiutare CR/LF alla bozza, catturare `email.errors.MessageError` |
| B-15 | Una bozza di ambito OPERATORE parte dalla casella di un altro reparto: `unita_organizzativa_id` arriva dal payload | `core/api/email_views.py:209-222` | ricavarlo da `script.fn_get_uo_id_for_user`, come `EmailBozzaDaDocumentoView` |
| B-16 | I tool AI `cerca_soggetti` e `dettaglio_soggetto` non passano `emittente_ids`, che di default è «nessuna restrizione» | `ai_assistant/tools/anagrafiche_tools.py`, `soggetti_repository.py:284, 1140` | ✅ fatto: il perimetro della rotta gemella, e nessun default |
| B-17 | `ui_preset_manage` e `ui_permesso_manage` scrivono preset e livelli di colonna di qualunque emittente e profilo | `ui/api/views_admin.py:123-279` | check di perimetro, o dichiarare le azioni globali |
| B-18 | La rotta d'invito dà `auth_user_id`, username e vesti di un'email a chi ha `add` su cliente | `anagrafiche/api/views_invito_portale.py:126-154` | al non-admin solo ciò che serve al consenso |
| B-19 | Quattro rotte `skip_area_check` di pagamenti danno saldo e rate a chi ha `pagamenti` bloccato (decisione dichiarata) | `pagamenti/api/views.py:1107, 1134, 1262, 1303` | `oggetto_concede(("vendite","fattura"),"view")` |
| B-20 | Il registro degli skip guarda solo le view sotto `ZeroERPPermission`: una view nuova con `AllowAny` non entra in nessun presidio | `core/tests/test_skip_area_check_registro.py:197-198` | registro chiuso delle view fuori dai due permessi di default |
| B-21 | Le POST con `post_accesso="view"` non girano in sola lettura | `sola_lettura_middleware.py:37` | aprire la sola lettura quando la chiamata non è in scrittura |
| B-22 | Approva e rifiuta iscrizione distinguono «non esiste» da «di un'altra azienda» | `anagrafiche.fn_rifiuta_iscrizione`, `fn_approva_iscrizione` | una sola risposta |
| B-23 | Il `percorso` dell'allegato di pratica arriva dal corpo e si salva com'è (oggi nessuno lo apre) | `pratiche/api/views.py:1049-1060` | lo genera il server |
| B-24 | Le schede aperte restano in `sessionStorage` quando la sessione muore dal guard | `router/index.js:785-789`, `stores/tabs.js:412-481` | `clearTokens()` nel ramo «sessione assente» |
| B-25 | Il ritento dopo 401 non confronta l'identità dell'access rinnovato (plausibile: serve un browser senza `BroadcastChannel`) | `core/api.js:161-165`, `core/sessione.js:170-186` | confrontare l'identità, e ripartire dal boot se cambia |
| B-26 | Il commento sulla regola `vue/no-v-html` dice che i token stanno in `localStorage` (riletto) | `eslint.config.js:141-142` | ✅ fatto |
| B-27 | «Mai `localStorage` diretto» non ha un presidio meccanico | `eslint.config.js` | `no-restricted-globals` fuori da `core/storage.js` |
| B-28 | Con il listener dei permessi fermo, una revoca resta servita dalla cache fino a 300 s | `permissions_cache.py` | proprietà da dichiarare |
| B-29 | Corsa fra login e revoca (o blocco dell'admin): un login con la password vecchia, verificata un istante prima, apre una sessione che la revoca non vede; il rinnovo non rilegge `bloccata_at` | `auth_views.py`, `revoca_token.py` | al DB una lettura del solo blocco, da rileggere sotto il lucchetto (§6) |
| B-30 | Il campo di una colonna `BLOCCATO` non parte, ma chi chiama l'API a mano può ancora ordinare o filtrare per quel campo, e dedurne il valore | repository delle liste, `colonna_ordinamento` | rifiutare la chiave nella sede unica dell'ordinamento; censire i filtri |

### 4.1 Rilettura sul codice ed esito (2026-12-25)

| Esito | Rilievi |
| --- | --- |
| ✅ Corretti | B-14, B-9, B-4, B-3, B-24, B-30, B-10, B-15, B-20, B-27, B-6, B-17 |
| ✅ Detti in guida | B-8, B-11, B-28 |
| ✅ Corretto il 2026-12-26 (§6.10, §6.14) | B-29 |
| Non si correggono | B-1, B-2, B-5, B-7, B-12, B-13, B-18, B-19, B-21, B-22, B-23, B-25 |

**Che cosa fa ora il codice**

* **B-14** (medio, non basso: una mail che sollevava fermava a ogni giro tutte quelle dopo di lei).
  L'oggetto va su una riga (`oggetto_su_una_riga`), `MessageError` scrive `FAILED`, e
  `send_pending_emails` isola ogni mail.
* **B-9**. I token di reset, attivazione e iscrizione viaggiano nel corpo di una POST; le rotte GET col
  token nel percorso sono ritirate, e un test le vieta. L'indirizzo della **pagina** porta ancora il
  token: lo maschera `backend/deploy/nginx/zeroerp-log.conf`. Provato con nginx su `backend-dev` (Tid, 2026-12-26).
* **B-4**. Il cambio di emittente vuole il refresh della stessa sessione e della stessa veste, lo ruota,
  e lavora sotto `lucchetto_sessioni`. ⚠️ Limite accettato: un'altra scheda che rinnova nello stesso
  istante può ricevere un 401, come già nel cambio di veste.
* **B-3**. La sfida porta un'impronta della password: cambiata quella, la sfida non vale più.
* **B-24**. All'arrivo sul login senza sessione si svuotano le schede.
* **B-30**. Ordinare per un campo bloccato è un 400 `order_by_invalid`. ⚠️ I filtri delle singole pagine
  restano: è dichiarato in `configurazione-liste.md` §2.4.
* **B-10**. Un `TypeError` è un 500 generico; il testo di un `IntegrityError` non esce nel `detail`.
  **Revisione (`/verifica`)**: nove punti facevano `int(...)` sul valore grezzo del corpo, due lo cercavano in
  un insieme, e contavano sul 400 di prima: una lista, un oggetto o un `null` erano diventati un 500. Ora
  leggono il valore col building block (`test_interi_del_corpo_sbagliati`, visto rosso prima).
* **B-15**. Il reparto di una bozza è quello di chi scrive, il corpo non lo nomina più; `REPARTO` senza
  un reparto è un 400 sul campo `ambito`.
* **B-20**. Registro chiuso delle view fuori dalle due catene di permessi, ognuna con la ragione: 33.
* **B-27**. Una regola ESLint vieta `localStorage` e `sessionStorage` fuori da `core/storage.js`.
* **B-6**. Ricerca, token e mail del reset partono dopo la risposta (BB `dopo_la_risposta`), quindi il
  tempo è lo stesso per tutti. Non dal giro delle mail in coda: passa ogni cinque minuti, e la persona
  aspetterebbe. ⚠️ Un guasto in quel punto va solo nel log, e la persona richiede il link. Il tempo non
  è stato misurato contro un server vero.
* **B-17** (D-VS-7). Il preset di un'azienda lo legge e lo scrive solo chi la vede.

**Perché gli altri no**

* **B-7 non esiste**: Django 6.1.4 calcola un hash a vuoto anche per una password non utilizzabile
  (`verify_password`).
* **B-13 non è sfruttabile**: la miniatura vuole l'access nell'header, e il FE la mostra in un `<img>`.
* **B-5, B-18, B-19** sono decisioni già scritte. **B-12** ha il tetto di 30 MB di nginx.
  **B-23** si chiude quando le pratiche avranno l'upload vero.

---

## 5. Decisioni di Tid (2026-12-25; D-VS-11 … D-VS-14 il 2026-12-26)

| # | Decisione | Rilievo |
| --- | --- | --- |
| D-VS-1 | L'override personale di un parametro che è una **soglia di autorizzazione** lo scrive solo chi amministra. Le soglie si marcano con un flag sul parametro, controllato anche dal DB. Gli altri parametri con `ammette_override` restano liberi | S-2 |
| D-VS-2 | La sessione dura **al massimo 12 ore dal login**, rinnovi compresi. Il riuso di un refresh già ruotato **chiude la sessione**, con qualche secondo di tolleranza per due schede che rinnovano insieme | S-3 |
| D-VS-3 | Conti bancari, contatti e indirizzi **seguono il ruolo cliente**: chi non vede quel cliente non vede nemmeno i suoi figli | S-5 |
| D-VS-4 | `BLOCCATO` è un permesso **sul dato**: il campo non parte dal server. La guida resta com'è | S-9 |
| D-VS-5 | Una provenienza da cui la credenziale è **già entrata con successo** è esente dall'attesa crescente; lì resta il freno per provenienza | S-10 |
| D-VS-6 | Nessun tetto al costo di un render, per ora | S-1 |
| D-VS-7 | Il preset di un'**azienda** lo legge e lo scrive solo chi vede quell'azienda. Preset di sistema e di ruolo, e livelli di colonna, restano globali, dichiarati in guida. Con la stessa risposta, l'ok al giro dei bassi | B-17 |
| D-VS-8 | La soglia personale di un altro utente la scrive chi amministra, **scegliendo l'utente nel drawer** delle impostazioni (§6.8, punto 4) | S-2 |
| D-VS-9 | I registri di `dbops` sono in **sola lettura** per l'app, tranne le tabelle che scrive per mestiere; il `CHECK` di `dll_command` ammette un comando solo (§6.11) | L-1 |
| D-VS-10 | Le rotte `job-runs` e `audit-log` sono riservate al **SUPER_ADMIN**. Rivede la scelta del 2026-07-21, che le apriva all'area `core` (§6.11) | L-2 |
| D-VS-11 | La bolla **senza cliente** non può avere per destinatario il ruolo cliente di un'azienda che chi scrive non vede: il database la rifiuta (§6.13) | S-5 |
| D-VS-13 | Il cambio di natura giudica gli indirizzi obbligatori dei **soli ruoli che chi agisce vede**; degli altri non dice niente (§6.14, §6.15) | S-5 |
| D-VS-14 | Un dato di un'azienda che chi agisce non vede **ferma** il cambio, con un messaggio generico; il SUPER_ADMIN legge il motivo completo (§6.14, §6.15) | S-5 |
| D-VS-12 | La storia degli indirizzi e dei conti di un ruolo la legge **solo chi non ha restrizioni**: la riga può essere di più aziende, e una versione ne congela una sola (§6.13) | S-5 |

---

## 6. Richieste al team DB

Le decisioni sono prese (§5): la sessione DB può partire.

1. ✅ applicata (§6.8). **S-2** (D-VS-1): un flag su `config.parameters` che marca le soglie di autorizzazione, acceso
   almeno su `VENDITE_MAX_SCONTO_PCT` e `VENDITE_MAX_MAGGIORAZIONE_PCT` (la sessione DB censisce le
   altre), e il trigger di `config.parameter_overrides` che, su un parametro così marcato, rifiuta
   l'override personale scritto da chi non amministra, in inserimento, modifica e cancellazione.
   **Cambia per primo il DB**; il BE poi legge il flag nella view e nella lista delle impostazioni.
2. **S-5** (D-VS-3): il BE ha chiuso le rotte (2026-12-25): il ruolo cliente si vede se è visibile un
   suo billing account. ✅ applicata (§6.13). Al DB si chiedeva se la stessa regola va
   anche in RLS su `soggetti_ruoli_conti_bancari` e sui contatti e indirizzi del ruolo, come
   seconda difesa.
3. ✅ fatte (§6.11). **Tre letture che la verifica non ha fatto**, perché sono del DB:
   * l'SQL dinamico dentro le funzioni PL/pgSQL (`EXECUTE`), in particolare
     `dbops.fn_conta_presidio*`, `dbops.fn_get_lookup_codici`, `ui.fn_lista_colonne_ricerca_full`;
   * `dbops.audit_log` non ha RLS, e lo leggono le rotte `ApiAuditLog`, `ApiJobRuns`,
     `ApiTaskRegistry`: contiene dati di più emittenti?
   * le funzioni `dbops.fn_pgtap_*` (fixture che creano super admin e concedono azioni) sono
     eseguibili da `zeroerp_app` sul DB di sviluppo: il guard che le chiude «dall'ambiente» non è
     stato letto.
4. ✅ applicata (§6.9). **S-10** (D-VS-5): `script.fn_check_blocco_login`, passo 3: l'attesa crescente non si applica quando
   la credenziale è **già entrata con successo da quella provenienza**; lì resta il freno sulla coppia.
   Oggi il successo cancella la riga della coppia, quindi serve una memoria del successo, con una
   durata. Per un nome che non esiste l'esenzione non c'è mai. Dal 2026-12-25 il BE passa un IPv6
   già ridotto alla rete /64: nessuna firma cambia.
5. ✅ applicata (§6.10). **B-29**: una lettura del solo blocco dell'amministratore per una credenziale, che il BE chiami al
   rinnovo sotto il lucchetto.
6. ✅ applicata (§6.15). **Dato di seed da guardare**: i `file_name_pattern` dei template non hanno il segnaposto del numero
   (`fattura-.pdf`, `ordine-.pdf`), quindi il file scaricato non porta il numero del documento.
7. **Censimento dei lettori**, quando S-2 e S-5 cambiano una garanzia: l'elenco dei lettori lato
   BE lo fa il team BE all'arrivo del giro.

### 6.8 S-2, la metà DB (2026-12-25): fatto, e che cosa chiede al BE/FE

**Applicato il 2026-12-25:**

| ChangeSet | Che cosa |
| --- | --- |
| `20261224-84` | `config.parameters.soglia_autorizzazione`, `NOT NULL DEFAULT false` |
| `20261224-85` | il guard `config.trgfn_parameter_overrides_guard_soglia`: gli override di una soglia li scrive solo un super admin, altrimenti `E_PERMESSO_NEGATO` |
| `20261224-86` | `script.fn_list_parameters_for_user` espone `soglia_autorizzazione`, in coda |
| `parameters.csv` e il suo mirror | la colonna, `true` sulle due soglie di prezzo |

**Scelte, oltre la lettera di D-VS-1:**

* il guard vale per **ogni ambito**, non solo per il personale: gruppo, categoria ed emittente alzano la
  stessa soglia, e la view li riserva già a chi amministra;
* vale anche per la **cancellazione**: togliere l'override restrittivo messo dall'amministratore alza la soglia;
* il default `false` resta sulla colonna: «libero» è la regola, e i parametri veri nascono dal CSV, che la
  dichiara riga per riga. Così la fixture BE `parametro_di_prova.py` non si rompe.

**Censimento delle soglie** (i parametri con `ammette_override = true`, letti uno per uno il 2026-12-25): le
sole soglie sono `VENDITE_MAX_SCONTO_PCT` e `VENDITE_MAX_MAGGIORAZIONE_PCT`. Gli altri sono valori proposti o
configurazione. I limiti di peso e numero degli allegati (`documenti_*_max_mb`, `email_allegat*`) e lo storage
(`documenti_storage_*`) non lo sono: chi li legge non passa l'utente, quindi un override personale lì non ha
effetto.

**Dato del 2026-12-25**: su dbdev le due soglie hanno un override ciascuna, nessuno personale. Niente da
bonificare lì; su un'altra installazione gli override personali già scritti restano, e li rivede chi amministra.

**Provato** sullo scratch, in `ROLLBACK`: `test-parameter-overrides-guard-soglia-v1` 21 su 21, con la sessione
«non proprietaria» simulata nei casi 17 e 18 (la prova gira da owner); le 66 righe del CSV si ricaricano;
adeguati `test-parameters-vendite-limiti-prezzi` e `test-parameter-overrides-fk-surrogate-dispatch-v1`, che
scrivevano una soglia da operatore. **Confermato** come applicazione dopo l'apply (Tid, 2026-12-25).

**Richieste al BE/FE:**

1. `core/api/views_parameters.py`, `ParameterOverrideView` e `ParameterOverrideDeleteView`: con `scope=user` su
   una soglia chiedere `_is_admin`, come per gli altri due scope. Senza, la scrittura si ferma lo stesso nel DB,
   con `E_PERMESSO_NEGATO`. La `DELETE` riceve l'id dell'override: il flag si legge dal suo parametro.
2. La lista delle impostazioni: `soglia_autorizzazione` arriva già dalla funzione (`SELECT p.*`); va nella
   descrizione OpenAPI e in `docs/it/backend/core/manual/api_parameter_settings.md` (tabella dei permessi, §2, §3, §4).
3. FE: `core/utils/parameterLevel.js` (accanto ad `ammettePersonalizzazione`), `ImpostazioniSearchTable.vue` e
   `ImpostazioniOverrideDrawer.vue`: a chi non amministra una soglia si apre in sola consultazione.
4. **D-VS-8** (decisa): chi amministra sceglie l'utente nel drawer. Oggi `scope=user` scrive solo l'override di **chi chiama**. Fino a oggi una soglia
   personale la scriveva l'interessato; chiusa quella strada, dall'applicazione nessuno può più dare a un singolo
   utente un limite suo, che la guida dei parametri prevede («l'eccezione individuale si configura al livello
   utente»). Quindi: chi amministra può indicare l'utente (`django_user_id`) nel `POST` e nella `DELETE` con
   `scope=user`, e il drawer gli offre la scelta; chi non amministra e indica un altro utente riceve un rifiuto.
   Il drawer mostra il valore e l'id dell'override dell'utente **scelto**, non di chi guarda: la lista oggi li
   dà per chi chiama, e la funzione DB accetta già l'utente come parametro. Al DB non serve altro.

**Guide verificate:** configurazione e gestione parametri, architettura dei permessi §7.2, gestione listini §6:
indietro, aggiornate nello stesso giro. Documenti e stampe, integrazione AI, guida del `tx_id`: nominano la
tabella per altri parametri, coerenti.

### 6.9 S-10, l'esenzione dall'attesa (2026-12-25): fatto, e che cosa chiede al BE

D-VS-5 rivede **D-B4** del 2026-09-24 (`brief-db-blocco-login-per-credenziale` §9: «non ora: aggiunge una
memoria delle provenienze buone»).

**Applicato il 2026-12-25:**

| ChangeSet | Che cosa |
| --- | --- |
| `20261224-87`, `-88` | `config.credenziali_provenienze_note`: le provenienze da cui la credenziale è già entrata, con la scadenza alla nascita |
| `20261224-89` | `script.fn_provenienza_nota`, la regola in una sede sola |
| `20261224-90` | `script.fn_check_blocco_login`: l'attesa non si applica da una provenienza nota; blocco e freno restano |
| `20261224-91` | `script.fn_registra_tentativo_login`: un accesso riuscito ricorda la provenienza; `attesa_secondi` è 0 da una nota |
| `20261224-92`, il loop dei grant, `provision_zeroerp.sql` | all'app solo SELECT, nelle tre sedi |
| `automation_rules_tbl.csv` (id 34), `fk_index_policy.csv` | la scadenza a 30 giorni; la UNIQUE copre la FK |

**Scelte:**

* **30 giorni** dall'ultimo accesso, rinnovati a ogni accesso: un indirizzo passa di mano. Il termine sta solo
  nella regola `CLEANUP_AT`: cambiarlo è una cella del CSV;
* **il reset della password non dimentica** le provenienze note: sotto attacco è il rimedio del titolare;
* la memoria non si legge da `dbops.sessioni_utente`: la scrive l'app, tiene l'IPv6 intero e non la rete /64;
* la riga di `config.credenziali` nasce anche al primo accesso riuscito.

**Limite dichiarato:** chi prova dalla stessa rete del titolare può capire che il nome esiste (oltre il tetto un
nome inesistente aspetta, il suo no).

**Provato** sullo scratch, in `ROLLBACK`: `test-login-provenienza-nota-v1` 14 su 14,
`test-credenziale-login-tempo-v1` 9 su 9; verdi gli altri test del login e i presidi di `dbops`.
`test-credenziali-porta-v1`: i casi «come app → 42501» sono rossi da owner per costruzione, e verdi come
applicazione dopo l'apply (Tid, 2026-12-25).

**Al BE:** nessuna modifica al codice, le firme non cambiano. Da allineare `auth_views_audit.md` e
`api_multi_veste_token.md`: `E_LOGIN_ATTESA` non arriva da una provenienza nota.

**Guide verificate:** sicurezza, architettura multi-face §3.2, risorse umane e accessi: indietro, aggiornate.
`_iscrizione.md`: coerente (usa il passo del freno, non l'attesa).

### 6.10 B-29, la lettura del solo blocco (2026-12-25): fatto, e che cosa chiede al BE

**Applicato il 2026-12-25:** `20261225-10`, `script.fn_credenziale_bloccata(auth_user_id) → boolean`. Vero solo
per il blocco dell'**amministratore**. Freno e attesa non contano: nascono dalle password sbagliate di chiunque,
e al rinnovo chiuderebbero la sessione del titolare. Per questo non si riusa `fn_check_blocco_login`.

**Provato** sullo scratch, in `ROLLBACK`: `test-credenziale-blocco-admin-v1`, 21 su 21 (nuovi i casi 17-21).

**Perché basta una lettura** (codice BE letto il 2026-12-25): `AccessiService.blocca_credenziale` scrive il blocco
e poi chiude le sessioni sotto `lucchetto_sessioni`, nella stessa transazione. Chi apre o rinnova sotto lo stesso
lucchetto o viene prima, e il blocco trova il suo token, o viene dopo, e la lettura vede il blocco.

**Richieste al BE:**

1. **Rinnovo**, `core/api/auth_views.py`, `AuditTokenRefreshView.post`: dentro `lucchetto_sessioni`, accanto a
   `_veste_utilizzabile`, chiamare la funzione. Se è vera: `blocca_token_sessioni` sul `sid` e 401, come per la
   veste spenta.
2. **Apertura**, `apri_sessione`: oggi emette il refresh **senza** il lucchetto. È la metà della corsa che la sola
   funzione non chiude. Emissione dentro `lucchetto_sessioni`, dopo aver riletto sotto il lucchetto:
   * il blocco, con la funzione → `E_CREDENZIALE_BLOCCATA`;
   * la password: l'hash di `auth_user` dev'essere ancora quello verificato (`impronta_password`, che la sfida usa
     già). Un cambio password nell'istante del login è lo stesso difetto.

   Passano di lì il login, il secondo passo e la scelta della veste (`scelta_veste_views.py:158`).
   ⚠️ Il rifiuto si solleva fuori dal blocco se dentro si è scritto qualcosa, come fa già il rinnovo.
3. **Cambio password**, `change_password_view.py:134`: il refresh nuovo nasce dopo `apply_new_password`, fuori dal
   lucchetto della revoca. Un blocco dell'amministratore in quell'istante non lo vede. Cambio, revoca, lettura del
   blocco ed emissione vanno sotto un `lucchetto_sessioni` solo.
4. Test con due connessioni reali: è ciò che S-3 dichiara «non provato».

### 6.11 Le tre letture (2026-12-25)

Solo lettura, sul catalogo vivo di dbdev e sul codice BE. Nessuno scenario eseguito.

| Lettura | Esito |
| --- | --- |
| SQL dinamico nelle funzioni PL/pgSQL | **nessuna injection dai parametri**. Un rilievo sulle tabelle da cui nasce l'SQL: L-1 |
| `dbops.audit_log` senza RLS | **non contiene dati per azienda**, salvo un caso ai margini. Il rilievo è sul giornale accanto: L-2 |
| le funzioni `fn_pgtap_*` eseguibili dall'app | **chiuse in produzione**. Nessun rilievo |

**Come è stata fatta la prima.** Tutte le funzioni PL/pgSQL con un `EXECUTE` che l'app può eseguire, trigger
esclusi: per ognuna i punti in cui un valore entra nel testo senza `%I`, `%L` o `USING`. Le `SECURITY DEFINER`
hanno tutte il `search_path` fissato. I valori entrano come parametri; i nomi vengono dal catalogo di sistema, da
mappe chiuse nel codice, o passano da `%I`. Delle tre nominate nel §6.3: `fn_conta_presidio*` conta solo le viste
a catalogo e quota i nomi, `fn_get_lookup_codici` accetta due colonne e due versi, `ui.fn_lista_colonne_ricerca_full`
non ha SQL dinamico. I corpi delle `INVOKER` sono stati letti per punti sospetti, non riga per riga.

**Funzioni di test.** Le undici `SECURITY DEFINER` rifiutano in `PRODUZIONE` prima di scrivere
(`E_DATI_DI_SVILUPPO_IN_PRODUZIONE`); `fn_pgtap_crea_riga_contabile` non lo ripete, perché scrive solo passando da
`fn_pgtap_scrivi_pagamenti`, che lo fa. Le altre girano coi privilegi dell'app. L'ambiente sta in
`dbops.installazione`, che l'app non scrive. Il codice applicativo non le chiama. ⚠️ Vale se l'installazione è
dichiarata `PRODUZIONE`: su una macchina esposta e dichiarata `SVILUPPO` il cancello è aperto per costruzione.

#### L-1 — L'app può scrivere il testo SQL che il proprietario esegue (media)

`dbops.fk_index_policy.dll_command` si esegue com'è (`dbops.apply_fk_index_policy`), e in
`dbops.automazione_overlap` le colonne `key_expressions` e `where_predicate` entrano nel DDL senza quotatura
(`dbops.fn_apply_automazione_overlap`: «DDL di fiducia»). Li lanciano il migrate e i job pianificati
`maintenance.proc_apply_fk_index_policy_job` e `proc_automations_overlap_job`, `SECURITY DEFINER` del proprietario.

* Il `CHECK` su `dll_command` guarda solo l'inizio: `CREATE INDEX … ON a.b(c); <altro comando>` lo supera
  (provata la sola espressione regolare).
* L'app ha `INSERT, UPDATE, DELETE` su tutte e due, e su quasi tutti i registri di `dbops`: anche quelli che
  accendono i lucchetti di colonna, il blocco del `DELETE`, la mappa dello storico, i presidi.

**Che cosa succede, se succede.** Nessuna rotta scrive quelle tabelle: serve già poter eseguire SQL come app. Da
lì, però, si passa a proprietario al primo job, cioè si scavalca la RLS e ogni porta. Il modello dichiara di
proteggere da un backend che sbaglia e non da uno manomesso (guida dei permessi §7.4): questa è la differenza fra
perdere i dati che l'app vede e perdere il database.

**D-VS-9** (decisa, 2026-12-25): i registri di `dbops` in **sola lettura** per l'app, nelle tre sedi della postura
(linee guida SQL §11.8), tranne le tabelle che l'app scrive per mestiere (`request_log`, `sessioni_utente`,
`idempotency_keys`, `ai_query_log`, `coda_lavori`, `transaction_ids`, `processi`; l'elenco si chiude censendo gli
scrittori, funzioni `INVOKER` comprese). Assorbe il residuo «postura in sola lettura di `dbops.presidi`». Il `CHECK`
di `dll_command` si stringe nello stesso giro: un comando solo, senza `;`.

#### L-2 — Il giornale delle corse dice i nomi delle altre aziende (bassa)

`GET /tracciamento/job-runs/` legge `maintenance.job_run_log`, senza RLS, e lo apre a chi ha l'area `core` in
lettura. `message` ed `error_detail` portano ciò che il processo ha scritto: su dbdev, per esempio, i codici delle
aziende con la coda di stampa ferma, e i dettagli grezzi di un errore di PostgreSQL. La schermata «Processi
automatici» è riservata al `SUPER_ADMIN` proprio perché quei dati nominano tutte le aziende: la rotta è più larga
della sua schermata.

`GET /tracciamento/audit-log/` ha lo stesso cancello. `dbops.audit_log` registra esecuzioni delle automazioni
(tabella, regola, esito); può contenere valori di righe solo nel `dettaglio` di una sovrapposizione trovata da
`fn_apply_automazione_overlap`. Il registro dei task è un catalogo: niente da dire.

**D-VS-10** (decisa, 2026-12-25): `job-runs` e `audit-log` riservati al `SUPER_ADMIN` (`AdminAPIView`), come la
schermata e come `error_log`. Rivede la scelta del 2026-07-21 (`views_tracciamento.py`: «leggibile da chi ha l'area
core»). Solo BE, nessun changeSet: `ApiAuditLog` e `ApiJobRuns` in `core/api/views_tracciamento.py`, i loro test, e
la pagina API che dichiara l'area. Prima si censisce chi le chiama.

### 6.12 L-1, i registri di `dbops` in sola lettura (2026-12-25): applicato, restano i quattro test del BE

- [x] censimento degli scrittori (2026-12-25)
- [x] i tre changeSet, le altre due sedi della postura, i pgTAP, la doc (2026-12-25)
- [x] prova in `ROLLBACK` sullo scratch e, come app, su un clone usa e getta (2026-12-25)
- [x] `/verifica-db`, apply su dbdev, pgTAP verdi, doc rigenerata (Tid, 2026-12-25)
- [x] i quattro test del BE (2026-12-26)

| ChangeSet | Che cosa fa |
| --- | --- |
| `00_schema/20261225-11` | il `CHECK` di `dll_command` descrive il comando **intero**: un indice, le sue colonne, al più «colonna non nulla», il `;` in fondo. D-VS-9 diceva «senza `;`»: ogni riga del CSV e la scoperta lo mettono in coda, quindi è ammesso **solo** come ultimo carattere |
| `20_code/20261225-12` | `dbops.fn_pgtap_scrivi_registro`, la fixture per i test che girano come app; rifiuta in `PRODUZIONE` |
| `90_end/20261225-13` | la revoca, i privilegi di default dello schema, e il `COMMENT` del guard di `emittente_modi`, che si motivava col giro dei grant |

**La regola è dello schema, non un elenco di tabelle chiuse**: un registro nuovo nasce chiuso. Le altre due sedi sono
aggiornate (loop `20260205-41`, elenco `v_dbops_scritte_dall_app`; `provision_zeroerp.sql`, fase post), e gli elenchi per
tabella di `dbops` che c'erano prima sono ritirati, perché la regola li copre.

**Che cosa l'app scrive ancora**, dal censimento: `ai_query_log`, `coda_lavori`, `idempotency_keys`, `request_log`,
`sessioni_utente` (il backend) e `processi_accensione` (`dbops.fn_imposta_accensione_processo`, `INVOKER`: il permesso
resta del backend, com'è deciso dal 2026-10-16). `audit_log` ed `error_log` restano in sola aggiunta. Rispetto all'elenco
di D-VS-9 il censimento ne **toglie due**: `transaction_ids`, che scrive solo `dbops.fn_generate_tx_id` (`DEFINER`), e
`processi`, che scrive solo il seed.

**Garanzie ritirate**: nessuna. Il giro toglie un privilegio, non una proprietà dei dati.

**Guide verificate**: [permessi](../../../guide/architettura-permessi-e-autorizzazioni.md) §7.4 e
[come si scrive un pgTAP](../../../guide/pgtap-come-si-scrive-un-test.md), indietro, **aggiornate**; linee guida SQL §8.7 e
§11.8, **aggiornate**; [tracciamento dei processi](../../../guide/analisi-tracciamento-processi-e-job.md), indietro (mostrava
tre `INSERT` nei registri della pipeline), **aggiornata**; [automazione DB](../../../guide/automazione-db.md) §1.1, coerente (dice già che quei cataloghi li scrive
solo la migrazione).

**Prove.** In `ROLLBACK` sullo scratch, da owner: tutti i pgTAP toccati verdi, tranne i casi che provano l'app. Poi su un
clone dello scratch in un cluster temporaneo, col login `zeroerp_app`: 266 file (la cartella `dbops`, quelli toccati e quelli
che nominano i registri), nessuna regressione. Sei file hanno lo stesso esito prima e dopo, per limiti del clone; un
settimo (il costo sotto il JIT) dipendeva dal catalogo gonfio del clone, ed è verde dopo un `VACUUM`. Ogni sede, da sola, lascia la stessa
postura; il rollback riporta a quella di partenza; il presidio vede una tabella riaperta, una nuova scrivibile e i
privilegi di default riaperti. **Non provati**: la costruzione da zero, e i test Django.

**pgTAP del giro**, verdi dopo l'apply (Tid, 2026-12-25): `dbops/test-dbops-sola-lettura-app-v1` (nuovo) e i diciassette adeguati, cioè i file di
`db/pgtap/` cambiati in questo giro. Due casi non provavano più quello che dicevano, e sono riscritti: il 10 di
`script/test-canale-log-v1` (scriveva `dbops.processi`, che non ha più il trigger del `tx_id`) e
`dbops/test-emittente-modi-solo-migrazione-v1` (si sarebbe tutto saltato).

**Revisione** (`/verifica-db`, 2026-12-25). Nessun difetto nei tre changeSet: gli scrittori `INVOKER`, i lucchetti di riga
(che chiedono il privilegio `UPDATE`) e le scritture del backend sono ricensiti, e non ne manca nessuno; le righe del CSV e
quelle di dbdev passano il `CHECK` nuovo. Corretti il `COMMENT` e le due pagine del guard di `emittente_modi`, la guida del
tracciamento, le testate di due pgTAP di postura.

#### Richiesta al BE: quattro test

Il codice applicativo non cambia. Quattro test sul database vero costruiscono il caso scrivendo un registro come app, e dopo
l'apply rispondono «permesso negato»:

| File | Scrive | Diventa |
| --- | --- | --- |
| `core/tests/db/test_processi_filtro_vivo_db.py` (`_ritira`) | `UPDATE dbops.processi` | la fixture, col terzo parametro |
| `core/tests/db/test_processi_vuole_identita.py` (test 3) | `UPDATE dbops.processi` | idem |
| `vendite/tests/db/test_rollback_step_automatico_db.py` (`setUp`) | `INSERT dbops.pipeline_task_registry` | la fixture, una chiamata per task |
| `vendite/tests/db/test_date_consegna_righe_db.py` (`_ferma_data_sulle_righe`) | `INSERT dbops.lock_columns_conditional` | la fixture |

```sql
SELECT dbops.fn_pgtap_scrivi_registro('dbops.processi',
           jsonb_build_object('attivo', true, 'obsoleto_dal', script.fn_data_operativa()),
           jsonb_build_object('codice', 'FATTURAZIONE_GIRO'));
```

Rende la riga scritta, `NULL` se non ne trova: prende il posto del controllo su `rowcount`. **Cambia per primo il DB**, perché
la fixture nasce con lui. ⚠️ Fra il push del DB e quello del BE la CI del backend è rossa su questi quattro file, e solo
su questi: i due lavori entrano insieme in `Tito-dev`.

### 6.13 S-5 in RLS (2026-12-26): applicato, resta il censimento del BE

- [x] storia, lettori DB, viste, guard, storico (2026-12-26)
- [x] D-VS-11 e D-VS-12 (Tid, 2026-12-26)
- [x] i venti changeSet, i due CSV, i pgTAP, la doc (2026-12-26)
- [x] prova come app su un clone dello scratch (2026-12-26)
- [x] revisione, `/verifica-db` (2026-12-26): due lettori sfuggiti, corretti nella `-08`
- [x] apply su dbdev e sullo scratch, pgTAP verdi (Tid, 2026-12-26)
- [x] doc rigenerata (Tid, 2026-12-26)
- [x] il BE censisce i suoi lettori (2026-12-26, §6.14)

**La regola** è quella del BE (`ruolo_in_perimetro`): la riga di un ruolo cliente si vede e si scrive se è visibile un suo
billing account; gli altri ruoli, e i contatti del solo soggetto, da ogni azienda. Vale per `anagrafiche.contatti`,
`anagrafiche.indirizzi` e `anagrafiche.soggetti_ruoli_conti_bancari`. La veste `CLIENTE` legge i figli del suo ruolo.

**Non revoca una decisione.** «La row security è spenta di proposito» su `soggetti_ruoli_conti_bancari` (agosto 2026) era un
fatto annotato nel guard dei canali d'incasso, che diceva anche che cosa fare quando si accende: diventare `SECURITY DEFINER`.

| ChangeSet | Che cosa fa |
| --- | --- |
| `20_code/…-01 … -04` | le quattro funzioni della regola; `script.fn_ruolo_in_perimetro` la dice per un ruolo solo |
| `…-05`, `-10 … -12` | indirizzo, contatto e conto di un ruolo nascosto sono un **errore** (`E_SOGGETTO_RUOLO_NON_TROVATO`), non quelli del soggetto |
| `…-06`, `-07` | il cambio di natura conta gli indirizzi dei ruoli di ogni azienda |
| `…-08`, `-09` | sei guard e un predicato che confonderebbero «non c'è» con «non lo vedo» diventano `SECURITY DEFINER` |
| `…-13` | la mail non si propone a una parte che chi scrive non vede |
| `…-14`, `-15` | il modo `RISERVATO` dello storico (D-VS-12); le due madri ci passano dal CSV |
| `…-16` | sette viste prendono `security_invoker`: da proprietario leggevano oltre la policy |
| `…-17` | le nove policy, e la row security accesa |
| `…-18` | il guard del destinatario della bolla (D-VS-11): `E_PADRE_INESISTENTE`, sul campo |
| `…-19`, `-20` | due fixture: il ruolo cliente ha il suo conto prima degli indirizzi, come in produzione |

Nessun codice d'errore nuovo. In `rls_perimetro_debito.csv` entrano `acquisti.ordini` e `acquisti.ddt_indirizzi`, figlie di
`anagrafiche.indirizzi` senza perimetro: si armano col cantiere acquisti.

**Il debito dello storico.** Le versioni scritte prima restano senza azienda, come quelle nuove: le legge solo chi non ha
restrizioni. Il super admin che ha scelto un'azienda di lavoro non le vede.

**Limite dichiarato:** `anagrafiche.conti_bancari` (l'IBAN) e i dati del soggetto restano senza perimetro: la policy
nasconde **di chi** è il conto, non che l'IBAN esista. `istanze_utilities` resta fuori, come prima.

**Garanzie ritirate**

| Proprietà che i lettori davano per scontata | Lettori DB |
| --- | --- |
| chi legge i figli di un ruolo li vede tutti | adeguati qui sopra; non ne dipendono i blocchi «ha figli» e «padre esistente» (cercano fuori dalla RLS), `fn_crea_cliente` (scrive il conto prima dei figli), le iscrizioni (entrano da funzioni `DEFINER`), la ricerca universale (chiede prima se il cliente si vede) |
| la storia di un indirizzo o di un legame di conto la legge ogni operatore | nessun lettore DB |

**Guide verificate**: [soggetti e ruoli](../../../guide/soggetti-e-ruoli-anagrafici.md), [DDT](../../../guide/gestione-ddt.md) §7.1,
[indirizzi](../../../guide/gestione-degli-indirizzi.md), [storicizzazione](../../../guide/storicizzazione-tabelle.md) e linee guida SQL
§10.3, indietro, **aggiornate**; [contatti](../../../guide/gestione-dei-contatti.md),
[conti bancari](../../../guide/gestione-conti-bancari.md), [pagamenti](../../../guide/gestione-dei-pagamenti.md) e
[mail](../../../guide/gestione-mail.md), coerenti.

**Prove.** Tutto su un clone dello scratch in un cluster temporaneo, coi CSV simulati; sullo scratch e su dbdev niente. Col
login vero `zeroerp_app`: 876 pgTAP, quelli che nominano indirizzi, contatti, conti, policy o le fixture dei documenti,
nessuna regressione. Cinque non sono verdi, con lo stesso esito senza questo giro: `dbops/test-conta-presidio-per-variante-v1` e
`dbops/test-riferimenti-morti-v1` (limiti del clone), `vendite/test-fn-contratto-righe-preview-nuovi-campi-v1`,
`vendite/test-numero-prefisso-registro-v1`, `vendite/test-progressivo-liste-miste-v1` (dell'altro cantiere, non ancora
applicato). Il rollback riporta lo schema identico, privilegi compresi. Cinque mutazioni (una vista senza
`security_invoker`, la policy spenta, un guard e il conteggio tornati `INVOKER`, il trigger della bolla spento) fanno tutte
rosso il test nuovo. **Costo** (4000 ruoli cliente costruiti, operatore): una pagina da 50 righe di
`vw_soggetti_ruoli_dettaglio` da 0,44 a 0,64 ms, la vista intera da 4,5 a 20 ms. **Non provati**: la costruzione da zero, i
test Django, il caricamento vero dei CSV.

**Revisione** (`/verifica-db`, 2026-12-26). Due lettori sfuggiti al censimento, tutti e due provati con un caso costruito e
corretti nella `-08` prima dell'apply:

* `anagrafiche.trgfn_soggetti_guard_obbligatori_ruoli` guarda ogni ruolo del soggetto quando ne cambia la natura. Il ruolo
  cliente di un'altra azienda sembrava senza indirizzi, e il cambio era rifiutato con `E_INDIRIZZO_OBBLIGATORIO_MANCANTE`
  (caso 22).
* `script.fn_indirizzo_documento_fuori_cliente` legge il ruolo dell'indirizzo d'origine. L'indirizzo nascosto di un altro
  cliente dava «nessun motivo», e il guard dei documenti lo lasciava legare (caso 23).

Rilanciati come applicazione, su un clone nuovo con la `-08` corretta: il test nuovo 23 su 23 (22 e 23 rossi senza la
correzione) e gli altri 875 pgTAP dell'elenco, quattro non verdi e con lo stesso esito senza questo giro:
`vendite/test-fn-contratto-righe-preview-nuovi-campi-v1`, `vendite/test-numero-prefisso-registro-v1`, e due dell'altro
cantiere non ancora applicato, `vendite/test-progressivo-liste-miste-v1` e `vendite/test-srf-una-riga-rows-v1`. Il rollback
riporta lo schema identico.

**pgTAP del giro**, verdi dopo l'apply (Tid, 2026-12-26): `rls/test-rls-figli-del-ruolo-v1` (nuovo, 23 casi) e i nove adeguati, cioè i
file di `db/pgtap/` cambiati in questo giro; poi `rls/test-rls-viste-security-invoker`, `rls/test-rls-perimetro-scoperto`,
`dbops/test-storico-scope-policy-v1`, `storico/test-storico-scope-congelato-v1` e `dbops/test-trigger-definer-non-montabili-v1`.

#### Richiesta al BE

1. **Censire i lettori** di `anagrafiche.contatti`, `anagrafiche.indirizzi`, `anagrafiche.soggetti_ruoli_conti_bancari` e delle
   loro viste che contano su «li vedo tutti». Letto dalla sessione DB il 2026-12-26, senza trovarne uno che si rompa:
   `soggetti_repository.py`, `conti_bancari_repository.py`, `views_indirizzi_ruolo.py`, `pagamenti_repository.py` (i conti
   delle nostre aziende si vedono sempre), `portale_repository.py`, `_indirizzi_repo_mixin.py`.
2. **I test sul database vero** che costruiscono un ruolo cliente senza conto: un operatore non ne scrive più i figli.
   `dbops.fn_pgtap_crea_soggetto_ruolo` gli dà il conto da sé; un `INSERT` diretto no.
3. **Due commenti indietro**: `pagamenti_repository.py` ed `enti_incasso_service.py` dicono che
   `soggetti_ruoli_conti_bancari` ha la row security spenta. Il loro cancello resta necessario: i conti delle aziende si
   vedono da tutte.
4. **Facoltativo**: `ruolo_in_perimetro` può chiedere a `script.fn_ruolo_in_perimetro` invece di riscrivere la regola.

### 6.14 La metà BE/FE del 2026-12-26: fatto, e una richiesta al DB

**S-2.** `POST` e `DELETE` dell'override con `scope=user`: su una soglia, o per un altro utente (`django_user_id`,
D-VS-8), serve un amministratore, altrimenti 403 `E_PERMISSION_DENIED`. `GET settings/` accetta `django_user_id` (admin) e
`code`: è la riga che il drawer legge per l'utente scelto. Nel drawer chi amministra sceglie l'operatore, ne vede la
catena, il valore e lo può togliere; a chi non amministra una soglia si apre in sola consultazione, e il menu di riga non
offre di rimuoverla.

**B-29.** `apri_sessione` emette sotto `lucchetto_sessioni`, dopo aver riletto blocco e password; il rinnovo rilegge il
blocco; il cambio password sta tutto sotto un lucchetto. Oltre la richiesta di §6.10:

* l'impronta è quella dell'oggetto appena autenticato, non una rilettura: una password cambiata in quell'istante passerebbe
  per buona;
* l'accesso riuscito si chiude **fuori** dal lucchetto, e `blocca_credenziale` prende il lucchetto **prima** del verbo: le
  righe `auth_user` e `config.credenziali` si prendono in un ordine solo, o due gesti si fermano a vicenda;
* un reset arrivato durante un cambio password ferma il cambio: chi conosceva la password di prima non riscrive la nuova.

**L-2.** `audit-log` e `job-runs` sono `AdminAPIView`. Chi le chiama: nessuna schermata, solo
`smoke-test-tracciamento.sh`, che ora dichiara di volere un SUPER_ADMIN.

**Il censimento di §6.13.** Letti tutti i lettori applicativi delle tre tabelle e delle loro viste:

| Lettore | Esito |
| --- | --- |
| rotte `ruoli/<id>/…` (contatti, indirizzi, conti) | non dipendono: il cancello `FigliDelRuoloAPIView` viene prima. La regola ora la chiede al DB (`script.fn_ruolo_in_perimetro`), la copia SQL è ritirata |
| `assign_ruolo` | non dipende: il ruolo cliente lo rifiuta già |
| canali d'incasso (`pagamenti_repository`, `enti_incasso_service`) | non dipendono: i conti sono di ruoli delle nostre aziende. Corretti i due commenti |
| indirizzi dei documenti (`_indirizzi_repo_mixin`) | non dipende: `LEFT JOIN`, su una riga nascosta manca la sola etichetta del tipo d'origine |
| invito al portale, viste di dettaglio del ruolo | non dipendono: partono da un ruolo che chi chiede vede |
| ⛔ `indirizzi_obbligatori_mancanti` (cambio di natura) | **si rompe**: qui sotto |

#### Richiesta al DB: gli indirizzi mancanti di un ruolo che non si vede

`anagrafiche.fn_indirizzi_obbligatori_mancanti_ruolo` è `SECURITY INVOKER` e cerca gli indirizzi con un `NOT EXISTS` su
`anagrafiche.indirizzi`: sotto RLS «non lo vedo» diventa «manca». La chiama
`fn_indirizzi_obbligatori_mancanti_soggetto_e_ruoli`, cioè il form del cambio di natura.

Provato come `zeroerp_app`, in transazione annullata: un cliente dell'azienda B, coi suoi indirizzi completi. All'operatore
di B la funzione risponde «nessuno»; a quello di A risponde che al ruolo cliente manca `FATT`. Il form chiede un indirizzo
che c'è già, e la scrittura su quel ruolo il database la rifiuta. Classe B: l'operatore è fermo su un messaggio falso.

**D-VS-13 (decisa da Tid il 2026-12-26): (b).** Il cambio di natura giudica gli indirizzi obbligatori dei soli ruoli che chi
agisce vede. Degli altri non dice niente e non si ferma: anche un messaggio senza il nome dell'azienda direbbe all'operatore
che quel soggetto è cliente di qualcun altro. Se a quel cliente l'indirizzo manca davvero, lo completa chi lo gestisce.

Che cosa cambia, in due sedi che devono restare d'accordo (ciò che il form chiede è ciò che il salvataggio pretende):

| Sede | Oggi | Deve |
| --- | --- | --- |
| `anagrafiche.fn_indirizzi_obbligatori_mancanti_soggetto_e_ruoli` (il form) | scorre tutti i ruoli del soggetto | saltare quelli per cui `script.fn_ruolo_in_perimetro` è falsa |
| `anagrafiche.trgfn_soggetti_guard_obbligatori_ruoli` (il commit) | `SECURITY DEFINER`, giudica tutti i ruoli: se l'indirizzo manca davvero, ferma l'operatore di A | saltare gli stessi ruoli |

* `fn_indirizzi_obbligatori_mancanti_ruolo` resta com'è: non serve più renderla `SECURITY DEFINER`.
* ⚠️ `fn_ruolo_in_perimetro` è falsa sui ruoli cliente anche **senza una veste in sessione**. Un cambio di natura fatto da un
  processo o dalla manutenzione non deve per questo saltare il controllo: lì si giudicano tutti i ruoli.
* pgTAP: cliente di B completo, e cliente di B senza `FATT`, col cambio fatto da A: lista vuota e commit che passa. Cliente di A
  senza `FATT`: lista e rifiuto come oggi. Senza sessione: rifiuto.
* Da allineare nello stesso giro: `dbzero/anagrafiche/_indirizzi-obbligatori.md` (la riga «cambia la natura del soggetto: tutti
  i suoi ruoli»), `_cambio-di-natura.md`, R9 di `guide/gestione-degli-indirizzi.md`, i `COMMENT` delle due funzioni.
* Il BE e il FE non cambiano: la lista arriva già filtrata.

**Come se ne accorge l'altra azienda.** Letto nel codice, non provato: all'emissione. `vendite.fn_snapshot_indirizzi_fattura`
cerca l'indirizzo su istanza, ruolo e soggetto, col ripiego dello slot; se un tipo obbligatorio non si trova da nessuna parte,
la fattura si ferma con `E_INDIRIZZO_FATTURA_MANCANTE`. Prima di allora l'anagrafica non segnala niente.

**D-VS-14 (decisa da Tid il 2026-12-26): blocco con messaggio generico.** Due motivi di `fn_check_cambio_natura_soggetto` parlano già oggi, per scelta, di dati di altre
aziende: `E_CAMBIO_NATURA_TITOLI_ALTRI_EMITTENTI` (quanti titoli IVA) e `E_CAMBIO_NATURA_INDIRIZZI_RUOLO_NON_AMMESSI` (tipo,
ruolo e quanti indirizzi, contati in ogni azienda). Il caso è diverso: lì c'è un dato che la natura nuova **vieta**, non uno
che manca, e tacere lascerebbe un dato vietato. Il cambio resta fermo, ma quando il dato è di un'azienda che chi agisce non vede il rifiuto
è generico: niente tipo, ruolo né quantità, né nella frase né in `dettaglio` e `valori`, e rimanda all'amministratore. Sui dati
che chi agisce vede, i motivi restano quelli di oggi. È lavoro DB, insieme a D-VS-13. Poi il BE/FE: le frasi
di `cambio_natura_blocco` in `it.json` e `en.json` (oggi quella dei titoli dice quanti sono e che sono di altre aziende), i
ripieghi in `error_messages_fallback.py` e, se nasce un codice nuovo, la sua policy.

**Chi ha una personalizzazione si vede (Tid, 2026-12-26).** Salvata una soglia per un utente, né la lista né il drawer lo
dicevano più; lo stesso per le categorie cliente. BE/FE fatto: `GET parameters/settings/personalizzazioni/`, solo
`SUPER_ADMIN`, e l'elenco nel drawer (`PersonalizzazioniParametro`). **Richiesta al DB**, per la lista 108
(`config.parametri_impostazioni`):

* `script.fn_list_parameters_for_user` rende in coda `utenti_personalizzati` e `categorie_personalizzate` (interi): gli
  override **accesi** del parametro con `django_user_id`, e con `categoria_cliente_id`. NULL quando sono zero, così la cella
  resta vuota;
* NULL anche per chi non è `SUPER_ADMIN`: conta chi è **in sessione**, non `p_django_user_id`, che può essere un altro utente;
* due colonne in `ui.lista_colonna`, «Utenti» («Utenti con un valore personale») e «Categorie» («Categorie cliente con un
  valore loro»), dopo «Mio»; non ordinabili, perché la whitelist del BE oggi ha solo `code` e `description`.

✅ Applicato il 2026-12-26: §6.16.

Il BE legge `p.*` e la lista è a catalogo: per mostrarle non serve altro codice. Le chiavi i18n ci sono già:
`config.impostazioni.col_utenti_personalizzati` e `config.impostazioni.col_categorie_personalizzate`.

**La regola generale (Tid, 2026-12-26)** sta in `guide/architettura-permessi-e-autorizzazioni.md` §6.5. Gli altri rifiuti da
allineare hanno il loro brief, `brief-db-be-fe-messaggi-cross-azienda`: chi costruisce D-VS-14 ne legge prima il §4 (un codice
neutro, una sede sola).

**Prove.** Test senza DB: `apps.core` 2133, `apps.anagrafiche` (api e service) 703, `apps.amm_software` 216. Sul database vero: i moduli
toccati, e quelli di `anagrafiche`, `vendite`, `pagamenti`, `portale` e `core` che nominano indirizzi, contatti o conti.
Frontend: 454 test, lint e guard. Mypy a zero. ⚠️ Le suite sul database vero non girano in parallelo fra loro: costruiscono
gli stessi mondi e vanno in deadlock. Il drawer è collaudato a video (Tid, 2026-12-26). **Non provati**: gli smoke, la suite intera.

**Revisione del 2026-12-26 (`/verifica`, altra sessione).** Un difetto di classe A nel drawer: un nome scritto e non scelto
dalla tendina lasciava attivo il Salva, e la soglia andava all'utente scelto prima, o a chi amministra. `OperatoreLookup`
ora dichiara la scelta in sospeso (`v-model:in-sospeso`), e il drawer ferma salvataggio e rimozione. Aggiunte le etichette di
`emittente_selector` e `natura_richiesta` nel pannello di configurazione, che tenevano rosso `test_config_panel_registro_db`.

### 6.15 Il cambio di natura e l'azienda che non si vede, il nome dei file (2026-12-26): applicato

- [x] storia, guide, lettori (2026-12-26)
- [x] i sette changeSet, i tre CSV, i pgTAP, le pagine (2026-12-26)
- [x] prova come app su un clone dello scratch (2026-12-26)
- [x] `/verifica-db`, in una sessione nuova (2026-12-26): nessun difetto nei corpi; esito sotto, «La revisione»
- [x] apply su dbdev e sullo scratch, pgTAP verdi (Tid, 2026-12-26)
- [x] doc rigenerata, commit (2026-12-26)
- [x] il BE/FE (richiesta in fondo): §6.17 (2026-12-26)

| ChangeSet | Che cosa fa |
| --- | --- |
| `20_code/…-42` | `script.fn_ruolo_visibile_a_chi_agisce`: come `fn_ruolo_in_perimetro`, ma senza una veste in sessione risponde sì |
| `…-43` | `script.fn_motivo_fuori_perimetro`: il motivo completo al SUPER_ADMIN e ai processi, uno generico agli altri. È la sede unica che `brief-db-be-fe-messaggi-cross-azienda` §4 chiedeva |
| `…-44` | `fn_indirizzi_ruoli_non_ammessi_conta` divide gli indirizzi fra i ruoli che chi agisce vede e gli altri (cambia la forma: `DROP` e `CREATE`) |
| `…-45` | `fn_check_cambio_natura_soggetto`: i motivi sui dati che non si vedono vanno in coda e passano dalla `-43`; di generici ne resta uno |
| `…-46`, `-47` | D-VS-13: la lista del form e il controllo al commit guardano gli stessi ruoli |
| `80_data/…-48` | i sei modelli standard portano il numero del documento nel nome del file; l'offerta, che non ha un numero, il codice |

CSV: `E_MODIFICA_RISERVATA_AMMINISTRATORE` (`NON_PERMESSO`, frase 1775); la frase di `E_CAMBIO_NATURA_TITOLI_ALTRI_EMITTENTI`,
che ora legge solo il SUPER_ADMIN con un'azienda di lavoro scelta; la colonna «Codice» a 420 (riga 4d).

**Scelte da guardare.**

* Il codice è `NON_PERMESSO` (403), non `CONFLITTO_STATO` come gli altri motivi del cambio: è il perimetro di chi agisce, come
  `E_SOGGETTO_ID_FISCALE_ALTRA_AZIENDA`.
* Il motivo vero **non** finisce nel log dell'errore: chi deve saperlo riapre il cambio da SUPER_ADMIN.
* Le copie dei modelli fatte dalle aziende tengono il loro nome di file: sono dati loro, come per ogni evoluzione dello
  standard. Chi vuole il numero lo scrive nel suo modello. I file già generati non cambiano nome.

**Trovato e non toccato.** Il motivo `E_CAMBIO_NATURA_CON_DOCUMENTI` nomina il tipo del documento anche quando è di un'azienda
che chi agisce non vede. D-VS-14 parla dei due motivi su titoli e indirizzi: questo è nel censimento dell'altro brief (§3).

**Garanzie ritirate**

| Proprietà che i lettori davano per scontata | Lettori DB |
| --- | --- |
| dopo un cambio di natura ogni ruolo del soggetto ha i suoi indirizzi obbligatori | `vendite.fn_snapshot_indirizzi_fattura` non ci conta: se il tipo obbligatorio manca si ferma con `E_INDIRIZZO_FATTURA_MANCANTE` (§6.14). Gli altri guard degli obbligatori giudicano la scrittura che li fa scattare, non lo stato di prima |

**Guide verificate**: [permessi](../../../guide/architettura-permessi-e-autorizzazioni.md) §6.5, [indirizzi](../../../guide/gestione-degli-indirizzi.md)
R9, [soggetti e ruoli](../../../guide/soggetti-e-ruoli-anagrafici.md), le note `_cambio-di-natura`, `_indirizzi-obbligatori`,
`_titolo-iva-per-natura` e linee guida SQL §12.3: indietro, **aggiornate**. `_dati-societari`, `_tipo-indirizzo-ammesso` e
[documenti e stampe](../../../guide/documenti-e-stampe.md) (non parla del nome del file): coerenti.

**Prove.** Su un clone dello scratch in un cluster temporaneo, coi CSV simulati, col login `zeroerp_app`; sullo scratch e su
dbdev niente. Il test nuovo, `rls/test-rls-cambio-natura-altra-azienda-v1`, 16 su 16; i due adeguati,
`rls/test-rls-figli-del-ruolo-v1` (18) e `anagrafiche/test-soggetti-titoli-iva-tipo-soggetto-v1` (15), 23 e 22. Cinque
mutazioni (ogni ruolo visibile, nessuna veste = nascosto, motivo sempre completo, SUPER_ADMIN come gli altri, guard al commit
senza predicato) fanno tutte rosso il test nuovo. 659 pgTAP vicini, prima e dopo: cambiano solo due di quei test, da rosso a
verde; 15 file non sono verdi, con lo stesso esito senza questo giro. Il rollback riporta lo schema identico. I tre CSV
si ricaricano per intero senza rifiuti. **Non provati**: la costruzione da zero, il caricamento vero dei CSV, i test Django, la
stampa di un documento col nome nuovo.

**La revisione** (`/verifica-db`, 2026-12-26). I changeSet non sono cambiati. Aggiunti e corretti:

* il pgTAP della `-48`, che non ne aveva: `documenti/test-template-standard-nome-file-numero-v1` (2), rosso senza il changeSet e
  verde con, da owner sullo scratch;
* `codici_errore.csv`: le note di `E_TIPO_SOGGETTO_CON_TITOLI_IVA_NON_AMMESSI` e di `E_CAMBIO_NATURA_INDIRIZZI_RUOLO_NON_AMMESSI`
  non nominavano il codice generico;
* le pagine di `soggetti` e `soggetti_ruoli`, che dicevano «ogni ruolo»; le due pagine dei titoli non ammessi e la nota
  `_titolo-iva-per-natura`, ferme a quando la natura si poteva togliere;
* nella testata del test nuovo, i casi rossi da owner: 8, 9, 10 e 13.

#### Richiesta al BE/FE

**Cambia per primo il DB.** Fino al giro BE/FE la frase esce dal database e la tendina mostra il codice.

1. **La chiave i18n**, in `it.json` e `en.json`: `common.azione_reason.riservata_amministratore`. Proposta: «Questa modifica non è
   possibile dal tuo profilo: rivolgiti a un amministratore.» Senza, `scripts/check_i18n_keys.py` è rosso appena la doc è rigenerata.
2. **La policy e il ripiego** di `E_MODIFICA_RISERVATA_AMMINISTRATORE`: rigenerare `error_policies_generated.py`, e la voce in
   `error_messages_fallback.py`.
3. **Due frasi**: `cambio_natura_blocco.titoli_iva_altri_emittenti` (it, en) e il ripiego di
   `E_CAMBIO_NATURA_TITOLI_ALTRI_EMITTENTI`. Le legge solo il SUPER_ADMIN con un'azienda di lavoro scelta: «deve chiuderli un
   amministratore» non vale più. Il rimedio è togliere la scelta dell'azienda e chiudere i titoli.
4. **Il numero assente nel nome del file**: `_format_nome_file` scrive `None` quando la chiave c'è ma è vuota, per esempio
   l'anteprima di una bolla in bozza («ddt-None.pdf»). E un numero con una barra, dal prefisso o dal suffisso del registro, va
   reso adatto a un nome di file.
5. **La pagina `api_soggetti.md`**, la tabella dei motivi: il codice nuovo, e chi legge i due di oggi.

### 6.16 Quanti hanno un valore loro, nella lista delle impostazioni (2026-12-26): applicato

- [x] changeSet, due CSV, pgTAP, pagine (2026-12-26)
- [x] prova sullo scratch, in `ROLLBACK` (2026-12-26)
- [x] `/verifica-db`, in una sessione nuova: fatta (Tid, 2026-12-26)
- [x] apply, pgTAP verdi (Tid, 2026-12-26)
- [x] doc rigenerata, commit (2026-12-26)
- [x] a video, da SUPER_ADMIN e da operatore (Tid, 2026-12-26)

| Che cosa | Dove |
| --- | --- |
| `script.fn_list_parameters_for_user` rende in coda `utenti_personalizzati` e `categorie_personalizzate` | `20_code/script/20261226-51` (`DROP` e `CREATE`, parametri invariati) |
| le colonne «Utenti» e «Categorie» della lista 108, dopo «Mio»: id 1314 e 1315, ordine 72 e 74, non ordinabili | `ui/lista_colonna.csv` |
| le stesse nel preset di sistema 108, visibili | `ui/lista_preset_colonna.csv` |

* Conta chi è **in sessione**, con `script.fn_is_super_admin`: vuote per gli altri, senza utente e in una sessione di
  un'altra veste. Zero è vuoto.
* Le colonne sono a catalogo, uguali per tutti: chi non è SUPER_ADMIN le vede sempre vuote, e può nasconderle dalla sua vista.
* Una categoria o un utente spenti contano finché il loro override è acceso, come nell'elenco del drawer.

**Guide verificate**: [parametri](../../../guide/configurazione-e-gestione-parametri.md), indietro, **aggiornata**;
[permessi](../../../guide/architettura-permessi-e-autorizzazioni.md) §7.2, coerente. Aggiornate la pagina della funzione e
`api_parameter_settings.md` §2.

**Prove**, sullo scratch da owner, coi due CSV riletti per intero da un upsert simulato. Il test nuovo,
`script/test-fn-list-parameters-personalizzati-v1`, 9 su 9; tre mutazioni (conteggi per tutti, override spenti contati, l'utente
passato al posto di quello in sessione) lo fanno rosso. I 49 pgTAP vicini, quelli che nominano la funzione o le tabelle delle
liste, danno lo stesso esito senza e con questo lavoro. Fra i 46 delle liste, 7 hanno rossi già presenti, da owner. Il rollback ricrea il testo del `20261224-86`. Dopo l'apply i
pgTAP sono verdi (Tid, 2026-12-26) e le due colonne sono nel catalogo di dbdev. **Non provati**: i test Django (sul server DB manca
`backend/.env.systemd`). La lista a video è collaudata (Tid, 2026-12-26).

**Al BE/FE non serve codice.** Le due chiavi i18n ci sono già.

### 6.17 La metà BE/FE di §6.15 (2026-12-26): fatto

I cinque punti della richiesta:

1. `common.azione_reason.riservata_amministratore` in `it.json` e `en.json`, col testo proposto.
2. `error_policies_generated.py` rigenerato: il codice nuovo (`NON_PERMESSO`) e le tre note cambiate a catalogo, nient'altro. Il
   ripiego sta in `error_messages_fallback.py`.
3. `titoli_iva_altri_emittenti` (it, en) dice il rimedio vero: togliere la scelta dell'azienda e chiudere i titoli. Il ripiego si
   ferma al fatto, come la frase a catalogo.
4. `_format_nome_file`: un dato **vuoto** cade coi separatori che lo precedono (`ddt-{ddt[numero]}.pdf` dà `ddt.pdf`; se non resta
   niente, il codice del modello); una chiave **assente** resta un errore, perché lì è sbagliato il pattern. I caratteri vietati nei nomi di
   file diventano `-`, su tutto il nome: `12/2026` dà `fattura-12-2026.pdf`. Vale per generazione e anteprima.
5. `api_soggetti.md` §13, la tabella dei motivi; `api_documenti_templates.md`, il nome del file.

**Trovato e corretto nello stesso campo.** Nel drawer del modello l'esempio e il suggerimento del «Pattern nome file» contenevano `{numero}`,
che vue-i18n legge come un parametro: a video usciva `preventivo-.pdf`. Ora si vede `{preventivo[numero]}`, che è anche il
segnaposto giusto (`{numero}` da solo nei dati non c'è), e il testo non parla più di `str.format`, ritirato con S-1b.

**Guide verificate:** [documenti e stampe](../../../guide/documenti-e-stampe.md) non parla del nome del file: coerente.

**La revisione** (`/verifica`, 2026-12-26). Corretti in `_format_nome_file`: il codice del modello, che è testo libero, faceva da nome
senza passare dalla pulizia dei caratteri vietati (`DDT/2026.pdf`); un pattern senza `.pdf` dava un file senza estensione.

**Prove.** `test_document_generation_service` (quattro test nuovi, due della revisione) e i tre moduli delle policy d'errore, due sul database vero; mypy sui
due file; `cambioNatura.spec.js`; `check_i18n_keys.py`, che era rosso sulla chiave nuova, è pulito. A video è collaudato (riga 3i, Tid, 2026-12-26). **Non provata**: la
suite intera (riga 7).

### 6.18 Il vhost di produzione e la guida di installazione (2026-12-26): fatto

* **`backend/deploy/nginx/zeroerp-produzione.conf`**: HTTPS, build statica, CSP stretta, log mascherato, 404 su admin, Swagger,
  `/media/` e `/static/`. Si cambiano il nome del sito e i due file del certificato.
* **`backend/deploy/nginx/zeroerp-ratelimit.conf`**: le zone erano ricopiate in tre documenti; ora il file è uno, e i documenti lo copiano.
* **[Installazione](../../../installazione.md), «Andare in produzione»**: che cosa procurarsi, le variabili, la build, nginx, le copie di
  sicurezza, la verifica. `DJANGO_SECURE_HSTS_SECONDS`, obbligatoria con `DEBUG=0`, mancava dagli elenchi delle variabili.
* `configurazione-django.md` tiene il solo vhost di sviluppo e rimanda; allineati il play-book, che non copiava `zeroerp-log.conf`, e
  la pagina della demo.

**Prove**, con un nginx temporaneo su porte alte e un backend finto: `nginx -t`; pagina, percorso del router e file della build 200, file
mancante in `assets/` 404; i percorsi chiusi 404; CSP presente anche sui file; un `X-Forwarded-For` dichiarato dal client non passa; 308 da HTTP;
429 dal settimo tentativo di login; 27 MB passano, 32 MB danno 413; i token escono `***`. **Non provato**: su una macchina di
produzione, che non c'è ancora.

**La suite intera** (2026-12-26). vitest 2196 su 2196, build di produzione e documentazione verdi. Django, 8331 test sul database vero: rossi
in cinque, nessuno di questo brief.

* Tre vengono dal giro DB `9b6b55198` (la fattura «successiva»), già su dbdev e non ancora letto dal BE: `test_error_codes_db_policy_guardrail`,
  `test_error_policies_divergenza_db`, `test_correzione_fattura_db`.
* `test_recupero_numeri_db` usa `transaction.savepoint()`, deprecata: è rosso solo con `DJANGO_DEPRECATION_GATE=1`, come in CI.
* `test_lookup_limiti` da solo è verde: nella suite trova la misura di pagina lasciata nel contesto da un altro test.

Gli ultimi due sono corretti lo stesso giorno, nei soli test.

I pgTAP non si sono lanciati qui (`backend-dev` non ha le credenziali): valgono quelli verdi dopo ogni apply (Tid).

---

## 7. Le guide che dicono più del codice

Si allineano nello stesso giro del rilievo che le tocca: o si corregge il codice, o la guida.

| Guida | Dice | Il codice fa | Rilievo |
| --- | --- | --- | --- |
| `guide/sicurezza.md`, cancello 2 | «All'uscita il biglietto viene annullato» | solo se la chiamata di logout riesce | S-7 ✅ |
| idem | «Il titolare, dalla sua macchina, può entrare lo stesso» | vale per il freno, non per l'attesa crescente | S-10 ✅ riscritta con D-VS-5 (§6.9) |
| idem, in coda ai cancelli | «il testo delle email che arriva da fuori viene ripulito» | `bleach` solo sull'anteprima del template; il corpo si mostra come testo | B-11 ✅ |
| `guide/architettura-multi-face-auth.md` §3.2 | il blocco dell'admin colpisce «la credenziale su tutte le porte» | l'access già emesso vale fino a scadenza | B-8 ✅ |
| `guide/configurazione-liste.md` §2.4 | la colonna bloccata «non arriva alla lista» | arrivava nel JSON | S-9 ✅ |
| `dev/backend/configurazione-django.md`, Nginx (`:295-297`) | la CSP attiva nel blocco è quella di sviluppo, quella di produzione è commentata | c'era solo il demo, con la CSP stretta | ✅ §6.18 |
| manuali API: export, documenti per sorgente, ristampa, template, throttling, logout, cambio password, login e refresh, envelope | il comportamento di prima di S-1 … S-10 | quello nuovo | ✅ allineati il 2026-12-25 |
| `backend/.env.example` | non nomina `DJANGO_API_EXPOSE_TECHNICAL_DETAILS` né i throttle del login | i default sono sicuri; `backend-dev` li ha allargati | ✅ |

Per i log (B-9): ogni vhost include `zeroerp-log.conf` e usa il suo `log_format`, come fa il demo; la
sezione Nginx di `configurazione-django.md` dice come.

Per la CSP: il vhost di produzione è versionato accanto a quello demo, con la politica stretta come
riga attiva (§6.18).

---

## 8. Non coperto

* L'esecuzione degli scenari contro l'applicazione.
* L'iscrizione da sé e l'emissione dell'invito oltre le classi delle view; le funzioni DB dei
  token (`fn_accetta_invito_veste`, `fn_emetti_reset_password`, `fn_consuma_token`, …).
* Le circa 250 rotte di sola lettura di `vendite`, verificate per classi (RLS, DEFINER, viste) e
  non una per una; il corpo dei 113 handler di amministrazione.
* `views_pricing.py:162, 266` (`ba_id` ed emittente dal payload); `EmailPrepareView` sui template
  di sistema.
* La configurazione reale di Nginx in produzione, fuori dal repo.
* L'assistente AI oltre a permessi e conferma: prompt injection, e i dati che escono verso il
  provider (nome dell'operatore, domanda, risultati dei tool).
* I controlli di permesso visti solo nel frontend e non incrociati col backend: prezzo forzato a
  mano nel payload di righe e listini, correzione della struttura di un articolo bloccato, libera
  blocco merce, genera e numera fatture a lotti, revoca di una sessione per `jti`.
