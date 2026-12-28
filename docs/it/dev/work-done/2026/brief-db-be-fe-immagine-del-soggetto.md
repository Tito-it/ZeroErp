# Brief — L'immagine del soggetto: logo dell'azienda, foto dell'operatore

## ✅ Chiuso e archiviato — 2026-12-29

**Riparte: nessuno, da qui.** DB e BE/FE sono fatti; la suite Django intera l'ha lanciata Tid (2026-12-29): due rossi, corretti e
riprovati coi loro test e coi presidi di `core`, senza un secondo giro intero. I punti del collaudo non provati (§6) sono nel
[registro](../../work-in-progress/registro-residui-aperti.md).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 0 | ✅ | Le decisioni D-IS-1 … D-IS-7 (Tid, 2026-12-28) | §2 | — |
| 1 | ✅ | La tabella, i due verbi, le policy, i pgTAP: scritti e provati (2026-12-28) | §3.7 | — |
| 1-bis | ✅ | `/verifica-db` in una sessione nuova (2026-12-28): nessun difetto nel codice, due pagine e due guide completate | §3.7 | — |
| 2 | ✅ | l'apply, il pgTAP come applicazione, la doc rigenerata (Tid, 2026-12-28) | §3.7 | — |
| 3 | ✅ | Storage e miniature in comune, le rotte, il profilo (2026-12-29) | §8 | — |
| 4 | ✅ | Il componente, la barra in alto, la scheda dell'utente e del soggetto (2026-12-29) | §8 | — |
| 4-bis | ✅ | `/verifica` in una sessione nuova (2026-12-29): quattro difetti corretti | §8.1 | — |
| 5 | ✅ Tid | Il collaudo a video: provati il logo dell'azienda emittente e lo schermo piccolo (2026-12-29); gli altri punti passano al registro | §6 | — |
| 6 | ✅ | La suite Django (Tid) e l'archiviazione (2026-12-29) | §7 | — |

**Decisioni aperte di Tid:** nessuna.
**Da committare:** niente. Il giro BE/FE è nello stesso commit degli eventi dell'agenda (2026-12-29), coi file in comune.

> **Aperto il** 2026-12-28 · **Chi scrive:** sessione BE/FE (`dev/backend-tid`), su richiesta di Tid.
> **A chi:** la sessione DB (§3), poi il team BE/FE (§4, §5).
>
> **Brief vicini verificati:** [brief-negozio-area-clienti](../../work-in-progress/brief-negozio-area-clienti.md) (`catalogo.articoli_immagini`)
> e [brief-fe-negozio-interfaccia](../../work-in-progress/brief-fe-negozio-interfaccia.md) (il logo in testata). Le immagini dell'articolo sono
> un'altra entità: molte per articolo, con un ordine e una principale. In comune hanno la forma della riga e il building
> block del §4.1: chi arriva secondo lo riusa.
>
> **Guide verificate** (`scripts/guide_coinvolte.py`, diciassette guide e quattro note; qui quelle che descrivono ciò che
> si tocca, le altre nominano gli stessi oggetti per altri temi e si rileggono all'apertura del giro DB):
>
> - *Soggetti e ruoli anagrafici*, §«Il soggetto non ha un emittente fiscale» — coerente: l'immagine è del soggetto, comune
>   a tutte le aziende. **Guida indietro** su ciò che si aggiunge: va nominata;
> - *Emittenti fiscali*, §«Chi fa che cosa» e §«Il soggetto» — la barra in alto va aggiornata. Vedi D-IS-7;
> - *Risorse umane e accessi* — descrive il badge con le iniziali: **guida indietro** a fine giro;
> - *Documenti e stampe*, §2.4 Asset — coerente: gli asset delle stampe non si toccano (D-IS-2);
> - nota *Il soggetto acceso* — coerente: l'immagine è una parte del soggetto, come i contatti. Non ferma lo
>   spegnimento e si modifica anche a soggetto spento.

---

## 1. Che cosa si costruisce

Un soggetto può avere **un'immagine**. Per un'azienda è il logo, per una persona la foto. L'azienda emittente è un
soggetto con un ruolo, e l'operatore lo è tramite la sua risorsa umana: una sede sola serve tutti, clienti e fornitori
compresi. Chi non ha l'immagine mostra ciò che mostra oggi (nome, iniziali).

Fuori: più immagini per soggetto (logo quadrato, versione per sfondo scuro), il ritaglio a video, il logo nella pagina
di login. Se servirà una seconda immagine, si aggiunge un tipo alla tabella.

## 2. Le decisioni

| # | Che cosa | Decisione |
| --- | --- | --- |
| D-IS-1 | Dove sta | Una tabella a parte, `anagrafiche.soggetti_immagini`, al più una riga per soggetto (Tid, 2026-12-28) |
| D-IS-2 | Il logo delle stampe | Resta in `documenti.template_asset`. Quella riga è di un'azienda, il file non cambia e non si cancella, perché ci si regge la ristampa fedele. Una foto si deve poter sostituire e togliere (Tid, 2026-12-28) |
| D-IS-3 | I formati | PNG, JPEG, WebP. **Niente SVG**: può contenere codice, e qui caricano in tanti (Tid, 2026-12-28) |
| D-IS-4 | La foto dell'operatore | La cambia anche **l'operatore stesso**, la propria, dalla sua scheda (Tid, 2026-12-28) |
| D-IS-5 | La barra in alto, desktop e tablet | Logo, e accanto il nome in caratteri più piccoli, al massimo su due righe (Tid, 2026-12-28) |
| D-IS-6 | La barra in alto, telefono | Solo il logo. Senza logo resta il nome troncato (Tid, 2026-12-28) |
| D-IS-7 | Chi cambia il logo di un'azienda emittente | Il super admin, e l'operatore che può modificare i soggetti **solo se quell'azienda è la sua** (Tid, 2026-12-28). Il soggetto è comune a tutte le aziende: con la regola generale un operatore di A cambierebbe il logo di B, che gli utenti di B vedono in ogni pagina |

## 3. Il giro DB

> ⚠️ I §3.1 … §3.5 sono la richiesta com'era. Dove il costruito è diverso o più preciso, vale il §3.7.

### 3.1 La tabella

`anagrafiche.soggetti_immagini`. Nomi e forma sono una proposta; la forma del file è quella di `documenti.template_asset`.

| Colonna | Che cosa porta |
| --- | --- |
| `id` | la chiave |
| `soggetto_id` | FK a `anagrafiche.soggetti`, **unica**; non cambia dopo la nascita |
| `mime_type` | uno dei tre formati di D-IS-3, che esistono in `config.formati_file` |
| `file_name`, `file_size_bytes` | come sul template asset |
| `storage_key` | la chiave nello storage, unica |
| `sha256` | l'impronta. **Non** unica: due soggetti possono avere lo stesso logo |
| audit, `tx_id` | come da standard |

Da scegliere lato DB, secondo gli standard: come si dichiarano i formati ammessi (una tabella di abbinamento come
`tipi_asset_documento_formati`, oppure altro). Il BE li legge dal DB e non li ricopia.

⚠️ **La storicizzazione.** Il file vecchio viene cancellato: una riga di storico porterebbe una chiave senza file. Se la
tabella si storicizza, lo si scrive nel commento; il BE non offre comunque il ritorno a un'immagine di prima.

### 3.2 I verbi

Il permesso sta nel verbo (guida *Architettura permessi*, §7.4). Firme proposte:

| Verbo | Che cosa fa | Risponde |
| --- | --- | --- |
| `anagrafiche.fn_imposta_immagine_soggetto(p_soggetto_id, p_mime_type, p_file_name, p_file_size_bytes, p_storage_key, p_sha256)` | crea la riga o la sostituisce | la `storage_key` **di prima**, o `NULL` |
| `anagrafiche.fn_togli_immagine_soggetto(p_soggetto_id)` | cancella la riga | la `storage_key` tolta, o `NULL` se non c'era |

La chiave di prima serve al BE per cancellare il file **dopo** il commit. Il DB non tocca lo storage.

Chi può, nell'ordine:

1. il super admin;
2. la persona collegata, **sul proprio soggetto** e su nessun altro (D-IS-4), anche senza permessi sui soggetti;
3. chi può modificare il soggetto, con la stessa regola e lo stesso livello della modifica dei suoi dati;
4. se il soggetto è un'azienda emittente, la regola 3 si stringe secondo D-IS-7.

Serve anche una lettura «posso cambiarla?», con lo stesso corpo del verbo: la usa il pulsante a video.

### 3.3 Chi legge

- **L'operatore** vede l'immagine di ogni soggetto, come vede il soggetto.
- **Il cliente** (la veste `CLIENTE`) vede solo il logo dell'azienda della sua veste e l'immagine del proprio soggetto.
  Mai quella di un operatore o di un altro cliente. `anagrafiche.soggetti` non ha RLS (S-4 dell'analisi del negozio):
  la tabella nuova nasce **con** la sua.

### 3.4 Il profilo dell'utente

La barra in alto deve sapere, senza una chiamata in più, se l'azienda e la persona hanno un'immagine. La funzione del
profilo (`script.fn_get_user_profile`) porta l'impronta di tutte e due, o `NULL`. L'impronta fa anche da versione: quando
cambia, il browser ricarica. Serve pure nell'elenco delle aziende fra cui sceglie il super admin: quella è una query del
BE (`emittente_attivo_repository.list_selezionabili`), e la aggiunge il BE.

### 3.5 I commenti da correggere

`anagrafiche.emittenti_fiscali.brand_meta` è descritta come «i dati d'impaginazione dei documenti (**logo**, contatti,
note)». Il logo ha già la sua sede per le stampe (`template_asset`) e ora una per il video: la parola va tolta dal
commento e dalla pagina `manual/`, o qualcuno lo metterà lì.

### 3.6 Il piano da spuntare

- [x] La tabella, la FK, i vincoli, i trigger di standard (2026-12-28)
- [x] La RLS (§3.3) (2026-12-28)
- [x] I due verbi e la lettura «posso?» (§3.2) (2026-12-28)
- [x] Le impronte nel profilo (§3.4) (2026-12-28)
- [x] I codici d'errore nel catalogo: formato non ammesso; «chi non può» usa i codici che c'erano (2026-12-28)
- [x] Il parametro del peso massimo in `config.parameters` (§4.3) (2026-12-28)
- [x] Il commento di `brand_meta` (§3.5) (2026-12-28)
- [x] Le pagine `manual/` e la guida *Soggetti e ruoli anagrafici* (2026-12-28)
- [ ] L'apply, e i pgTAP come applicazione (Tid)

I pgTAP che contano:

1. una persona cambia la propria foto senza permessi sui soggetti; con la stessa sessione è rifiutata su un collega;
2. un operatore di A è rifiutato sul logo di B, e passa sul logo di A se può modificare i soggetti (D-IS-7);
3. la veste `CLIENTE` legge il logo della sua azienda e **zero** righe di un altro cliente e di un operatore;
4. la veste `CLIENTE` non scrive sull'immagine dell'azienda;
5. sostituire risponde la chiave di prima; togliere due volte risponde `NULL` e non solleva;
6. due soggetti con lo stesso file sono ammessi; SVG è rifiutato.

### 3.7 Che cosa è costruito (2026-12-28)

| ChangeSet | Che cosa |
| --- | --- |
| `20261227-68`, `-75` | `config.soggetti_immagini_formati` e il suo seed: PNG, JPEG, WebP. Il BE legge da qui, con `config.formati_file` |
| `-69`, `-71` | `anagrafiche.soggetti_immagini` e le due policy (operatore, cliente), sola lettura |
| `-70` | `script.fn_get_identita_soggetti_perimetro` e `script.fn_scope_soggetto_perimetro`, per la policy del cliente |
| `-72` | la check «posso?» e i due verbi |
| `-73` | `script.fn_get_user_profile`: `soggetto.immagine_sha256` ed `emittente.immagine_sha256` |
| `-74` | il commento di `brand_meta` senza il logo |
| `-76`, `-77` | la postura (sola lettura per l'app) e il lucchetto su `soggetto_id` |

Nei CSV: `E_SOGGETTO_IMMAGINE_FORMATO_NON_AMMESSO`, il parametro `soggetto_immagine_upload_max_mb` (5), il lucchetto,
l'eccezione ATTIVO. Il pgTAP è `db/pgtap/anagrafiche/test-soggetti-immagini-v1.sql` (33 asserzioni).

**Scelte fatte costruendo:**

- **La lettura «posso?»** è `anagrafiche.fn_check_immagine_soggetto_modificabile(soggetto_id)`: elenco vuoto = può. I verbi
  ne sollevano il primo motivo.
- **Nessuno storico**: chi ha messo l'immagine lo dice l'audit.
- **Un soggetto con l'immagine non si cancella** (`ON DELETE RESTRICT`): a cascata il file resterebbe nello storage.
- **Il rifiuto di D-IS-7 non nomina l'altra azienda**: `E_MODIFICA_RISERVATA_AMMINISTRATORE`, la forma comune dei rifiuti
  fuori perimetro, col soggetto come bersaglio. Senza livello è `E_PERMESSO_NEGATO`. Nessuna chiave i18n nuova.
- **La propria immagine la cambia da sé solo l'operatore** (D-IS-4 parla di lui): il cliente la vede e non la scrive. Il
  §3.2 diceva «la persona collegata», più largo.
- **La regola «la propria» legge la veste della sessione**: senza `app.current_identita_id` non vale.
- **La stessa `storage_key` di prima è rifiutata**: il BE cancellerebbe il file appena scritto.
- **La veste del fornitore** non vede immagini: il §3.3 non la nomina.

**La prova (2026-12-28, scratch, in `ROLLBACK`):** estratto intero, poi il pgTAP e ventinove test vicini o trasversali.
Da proprietario la RLS non si esercita: le policy sono provate con `FORCE` nella transazione, e allora è rosso il solo
test 3, che chiede `FORCE` spento. Tre mutanti (senza eccezione ATTIVO, senza la regola di D-IS-7, policy del cliente
larga) fanno cadere i casi giusti. Seed e automazioni erano simulati; il caricamento dei CSV e la
corsa come applicazione li ha provati l'apply (Tid, 2026-12-28).

**La verifica in una sessione nuova (2026-12-28):** il pgTAP è 33 su 33 anche con la RLS, forzata solo mentre si legge. Mancavano le
pagine `manual/` di `fn_get_identita_soggetti_perimetro` e `fn_scope_soggetto_perimetro`, scritte. **Guide indietro**, aggiornate:
*Architettura multi-face auth* §5.2 e *Contratto GUC app*, che elencano i perimetri del cliente.

## 4. Il giro backend

> ⚠️ Il §4 e il §5 sono il progetto. Dove il costruito è diverso o più preciso, vale il §8.

> **Dal giro DB (2026-12-28), da fare nel vostro giro:**
>
> - rigenerare le policy d'errore: c'è `E_SOGGETTO_IMMAGINE_FORMATO_NON_AMMESSO` (DATO_ERRATO, campo `mime_type`);
> - i verbi si chiamano con la veste nella sessione, o «la propria» immagine è rifiutata;
> - il pulsante legge `anagrafiche.fn_check_immagine_soggetto_modificabile`;
> - l'impronta della barra è in `/me/`: `soggetto.immagine_sha256`, `emittente.immagine_sha256`. Il cliente non ha il
>   blocco `emittente`: il logo della sua azienda lo legge dalla tabella, che la RLS gli apre;
> - la guida *Risorse umane e accessi* e la barra in *Emittenti fiscali* si aggiornano a fine giro FE (§7).

### 4.1 Lo storage e la miniatura diventano comuni

Oggi stanno nel modulo documenti: `DocumentStorage` / `get_storage` in `services/storage/` e `_miniatura_png` in
`template_service.py`. È la seconda occorrenza (la terza saranno le immagini dell'articolo): si estraggono in una sede
comune, e `documenti` li usa da lì. La miniatura solleva oggi un codice dei documenti: nella sede comune il codice lo
decide chi chiama.

### 4.2 Le rotte

| Rotta | Che cosa fa |
| --- | --- |
| `GET soggetti/<id>/immagine/` | la miniatura, con `ETag` dall'impronta e `Cache-Control: private, no-cache`, come `ApiAssetMiniatura`. ⛔ Il permesso si controlla **prima** dell'`ETag` |
| `PUT soggetti/<id>/immagine/` | carica o sostituisce |
| `DELETE soggetti/<id>/immagine/` | toglie |
| le stesse tre sul **proprio** soggetto | per la scheda dell'utente: il soggetto lo prende dalla sessione, mai dal corpo |

⚠️ La lettura del logo e della foto propria deve funzionare anche per chi non ha accesso all'area anagrafiche: la barra
in alto la vedono tutti. Le rotte dell'area da sole non bastano.

### 4.3 Il caricamento

- Il formato si riconosce dai **byte**, non dal nome né dal tipo dichiarato.
- L'immagine si **ricodifica** e si riduce a un lato massimo. Così spariscono i metadati EXIF: la foto di un telefono
  porta la posizione di dove è stata scattata. L'orientamento si applica prima di toglierli.
- Il peso massimo è un parametro nuovo in `config.parameters`, non quello degli asset, che è pensato per i PDF: va
  chiesto al DB nel giro 1 (proposta: 5 MB). Le dimensioni massime in pixel si controllano prima di aprire l'immagine.
- La chiave nello storage contiene il soggetto e un pezzo casuale: due soggetti con lo stesso file non condividono la
  chiave, e ricaricare lo stesso file non scrive sopra a quello che si sta per cancellare.
- L'ordine: si scrive il file, si chiama il verbo, si fa commit, **poi** si cancella il file di prima. Se il verbo
  rifiuta, si cancella il file appena scritto.

## 5. Il giro frontend

### 5.1 Un componente solo

`ImmagineSoggetto`: riceve il soggetto, l'impronta e il ripiego (iniziali, icona o nome). Il file si legge con la
chiamata autenticata, come fa oggi la miniatura degli asset. La cache è per soggetto e impronta, e si svuota al logout.
Se il file non si carica mostra il ripiego, senza un errore a video.

### 5.2 La barra in alto

| | Con il logo | Senza logo | «Tutti gli emittenti» |
| --- | --- | --- | --- |
| **Desktop e tablet** | logo, e il nome piccolo al massimo su due righe | icona del palazzo e nome piccolo | icona del palazzo e il testo |
| **Telefono** | solo il logo | il nome troncato, come oggi | icona del palazzo e «Tutti» |

- La barra resta alta 48 px. Il logo è alto circa 32 px e largo quanto serve, fino a un massimo: molti loghi sono
  orizzontali.
- Il logo sta su un riquadro **bianco** con gli angoli arrotondati: la barra è scura, e un logo nero su fondo trasparente
  non si vedrebbe.
- Il nome che non entra in due righe si tronca, e intero compare al passaggio del mouse.
- **Chi sceglie l'azienda** (il super admin senza assegnazione): sul telefono il logo è il pulsante che apre l'elenco, con
  una freccina. Nell'elenco ogni voce ha logo e nome.
- **Chi non sceglie**: sul telefono toccare il logo mostra il nome intero.
- Il nome dell'azienda è sempre letto dai lettori di schermo, anche quando a video c'è solo il logo.

I file: `AppTopbar.vue`, `EmittenteAttivoSelect.vue`.

### 5.3 Gli altri punti

- **Badge dell'operatore e `SchedaUtentePopover`**: la foto al posto delle iniziali. Nella scheda si carica, si cambia e
  si toglie la propria. Il segno del super admin resta com'è.
- **Scheda del soggetto**: si carica, si cambia e si toglie, se la lettura «posso?» dice di sì.
- **Area clienti**: il logo in testata, quando nasce il suo layout. Il lavoro è nel brief dell'interfaccia; da qui prende
  il componente.
- Dopo un cambio, la barra e la scheda si aggiornano senza ricaricare la pagina.

## 6. Il collaudo a video

> ⚠️ Chiuso il brief, i punti senza spunta si seguono nel registro dei residui, non qui.

- [x] Il logo caricato sul soggetto di un'azienda emittente: funziona (Tid, 2026-12-29)
- [x] Schermo piccolo, azienda col logo: compare il solo logo (Tid, 2026-12-29)
- [ ] Telefono, gli altri casi: azienda senza logo, «Tutti gli emittenti»; da operatore e da super admin
- [ ] Desktop: nome corto, nome su due righe, nome che si tronca
- [ ] Un logo orizzontale, uno quadrato, uno nero su trasparente
- [ ] Una foto dal telefono scattata in verticale: dritta
- [ ] Un operatore senza accesso alle anagrafiche vede il logo e cambia la propria foto
- [ ] Tolta l'immagine, tornano iniziali e nome

## 7. La chiusura

Guide *Emittenti fiscali*, *Risorse umane e accessi*, *Soggetti e ruoli anagrafici*; `frontend-standards.md` §Topbar; i
due cataloghi BB con gli indici rigenerati; una riga in [brief-negozio-area-clienti](../../work-in-progress/brief-negozio-area-clienti.md) §3.3
col building block del §4.1.

## 8. Che cosa è costruito nel giro BE/FE (2026-12-29)

**Le rotte** (contratto in `docs/it/backend/anagrafiche/manual/api_soggetti.md` §16): `soggetti/<id>/immagine/` col livello
sul soggetto; `immagine-propria/`, dalla sessione; `emittenti-fiscali/<id>/logo/`, in più rispetto al §4.2, perché la barra
la vede anche chi non ha l'area anagrafiche.

**Scelte fatte costruendo:**

- **La miniatura è di 256 px, non 128**: con 128 un logo 5:1 sarebbe alto 25 px, meno dei 32 della barra. Gli asset dei
  modelli restano a 128: il lato è un parametro.
- **Il file originale non si conserva mai**, nemmeno se è già piccolo: porta i metadati. Resta il solo profilo colore, o i
  colori di una foto cambiano. Lato massimo 1024 px, 40 milioni di pixel.
- **Il JPEG a più fotogrammi dei telefoni** (`MPO`) è trattato da JPEG; un HEIC no, e il selettore di file chiede i tre
  formati (gli iPhone convertono da sé).
- **Lo storage tiene i codici `E_DOCUMENTI_STORAGE_FAILED` e i parametri `documenti_storage_*`** anche in `core`: è lo
  stesso storage. Rinominarli è un lavoro del DB, e non serve a questo.
- **La terza copia della pulizia dei file orfani** non è nata: `cancella_file_orfani`, e le due di `documenti` ritirate.
- **Dopo un cambio il profilo si rilegge con `rileggiProfilo`**, non con `aggiornaPermessi`: chiudere il selettore di file
  riporta il fuoco alla pagina, che rilegge già i permessi, e quella lettura sarebbe partita prima della scrittura.
- **Il logo dell'azienda per la veste `CLIENTE` non ha una rotta**: la tabella glielo apre (RLS), ma chi lo mostra è il
  layout dell'area clienti, che non c'è ancora. Parte dello sviluppo del negozio.

**Le misure della barra** sono provate montando la topbar vera in Chromium a 390, 820 e 1400 px (loghi orizzontali e
quadrati, nomi lunghi, super admin). Sotto i 1024 px il logo è largo al massimo 4rem. A 390 px, per il super admin, il
titolo dell'area si riduce alla sua icona: da guardare al collaudo.

**Prove:** `test_soggetto_immagine_db` (dalle rotte al DB vero, sette casi), `test_immagini`, `ImmagineSoggetto.spec`,
`EmittenteAttivoSelect.spec`.

### 8.1 La verifica in una sessione nuova (2026-12-29)

| Classe | Che cosa | Correzione |
| --- | --- | --- |
| A | un file tagliato a metà era accettato e conservato col resto grigio, se il processo aveva già stampato un PDF: WeasyPrint accende `LOAD_TRUNCATED_IMAGES` di Pillow per tutto il processo | `core/services/immagini.py` legge pretendendo il file intero, e rimette l'opzione com'era |
| A | un PNG grigio a 16 bit diventava tutto bianco, senza errore: Pillow taglia invece di scalare | si porta a 8 bit prima di convertirlo |
| B | un'immagine oltre il limite di Pillow (179 milioni di pixel) era rifiutata con «il formato image/png non è ammesso» | dice che ha troppi pixel |
| B | togliendo l'immagine, con lo storage non configurato l'errore arrivava dopo che la riga era già tolta | lo storage si apre prima del verbo |

Ognuno ha un test, rosso sul codice di prima. **Guida indietro**, aggiornata: *Architettura multi-face auth* §7.1 elenca le
rotte aperte a ogni veste, e non nominava la propria immagine.
