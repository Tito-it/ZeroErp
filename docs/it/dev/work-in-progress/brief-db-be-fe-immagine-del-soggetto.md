# Brief — L'immagine del soggetto: logo dell'azienda, foto dell'operatore

## ⏭️ Chi riparte — aggiornato al 2026-12-28

**Riparte: la sessione DB, col giro del §3 (riga 1).** Niente è costruito. Il BE/FE aspetta la tabella e i due verbi.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 0 | ✅ | Le decisioni D-IS-1 … D-IS-7 (Tid, 2026-12-28) | §2 | — |
| 1 | sessione DB | La tabella, i due verbi, le policy, i pgTAP | §3 | — |
| 2 | Tid | `/verifica-db`, l'apply, la doc rigenerata | §3 | 1 |
| 3 | team BE/FE | Storage e miniature in comune, le rotte, il profilo | §4 | 2 |
| 4 | team BE/FE | Il componente, la barra in alto, la scheda dell'utente e del soggetto | §5 | 3 |
| 5 | Tid | Il collaudo a video, su telefono vero | §6 | 4 |
| 6 | chi chiude | Guide, standard FE, cataloghi BB, archiviazione | §7 | 5 |

**Decisioni aperte di Tid:** nessuna.
**Da committare:** questo brief e il rimando in `.codex/PROJECT_CONTEXT.md`.

> **Aperto il** 2026-12-28 · **Chi scrive:** sessione BE/FE (`dev/backend-tid`), su richiesta di Tid.
> **A chi:** la sessione DB (§3), poi il team BE/FE (§4, §5).
>
> **Brief vicini verificati:** [brief-negozio-area-clienti](brief-negozio-area-clienti.md) (`catalogo.articoli_immagini`)
> e [brief-fe-negozio-interfaccia](brief-fe-negozio-interfaccia.md) (il logo in testata). Le immagini dell'articolo sono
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

- [ ] La tabella, la FK, i vincoli, i trigger di standard
- [ ] La RLS (§3.3)
- [ ] I due verbi e la lettura «posso?» (§3.2)
- [ ] Le impronte nel profilo (§3.4)
- [ ] I codici d'errore nel catalogo: formato non ammesso, chi non può
- [ ] Il parametro del peso massimo in `config.parameters` (§4.3)
- [ ] Il commento di `brand_meta` (§3.5)
- [ ] La pagina `manual/` della tabella e la guida *Soggetti e ruoli anagrafici*

I pgTAP che contano:

1. una persona cambia la propria foto senza permessi sui soggetti; con la stessa sessione è rifiutata su un collega;
2. un operatore di A è rifiutato sul logo di B, e passa sul logo di A se può modificare i soggetti (D-IS-7);
3. la veste `CLIENTE` legge il logo della sua azienda e **zero** righe di un altro cliente e di un operatore;
4. la veste `CLIENTE` non scrive sull'immagine dell'azienda;
5. sostituire risponde la chiave di prima; togliere due volte risponde `NULL` e non solleva;
6. due soggetti con lo stesso file sono ammessi; SVG è rifiutato.

## 4. Il giro backend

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

- [ ] Telefono: azienda col logo, senza logo, «Tutti gli emittenti»; da operatore e da super admin
- [ ] Desktop: nome corto, nome su due righe, nome che si tronca
- [ ] Un logo orizzontale, uno quadrato, uno nero su trasparente
- [ ] Una foto dal telefono scattata in verticale: dritta
- [ ] Un operatore senza accesso alle anagrafiche vede il logo e cambia la propria foto
- [ ] Tolta l'immagine, tornano iniziali e nome

## 7. La chiusura

Guide *Emittenti fiscali*, *Risorse umane e accessi*, *Soggetti e ruoli anagrafici*; `frontend-standards.md` §Topbar; i
due cataloghi BB con gli indici rigenerati; una riga in [brief-negozio-area-clienti](brief-negozio-area-clienti.md) §3.3
col building block del §4.1.
