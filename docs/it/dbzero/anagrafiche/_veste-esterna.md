### 🧩 La veste esterna: nascita, invito, revoca

> **Ultimo aggiornamento**: 23 dicembre 2026

Una **veste esterna** è la veste con cui una persona entra nel software da fuori: `CLIENTE`, nell'area clienti
di un'azienda, e `FORNITORE_PORTALE`, nel portale dei fornitori. La veste del cliente è **per azienda**: porta
l'azienda da cui il cliente entra (`emittente_soggetto_ruolo_id`), e lo stesso cliente che compra da due aziende
ha due vesti. La veste del fornitore non ha azienda.

La veste dell'operatore ha la sua madre (`anagrafiche.fn_crea_operatore`), ma il resto del ciclo è lo stesso per
ogni veste: il link dell'invito, l'invito spedito, la revoca e il nuovo invito passano dagli stessi verbi, e il
permesso lo chiede lo stesso guard.

#### Il ciclo di una veste

```mermaid
flowchart LR
    I["invito<br/>fn_invita_veste"] --> S["spenta"]
    S --> E["link emesso<br/>fn_emetti_invito_veste"]
    E --> M["mail partita<br/>fn_segna_invito_inviato"]
    M --> A["link aperto<br/>fn_accetta_invito_veste"]
    E --> A
    A --> ON["accesa"]
    ON --> R["revocata<br/>fn_revoca_veste"]
    S --> R
    R --> E
```

Una veste **nasce spenta** e la accende la persona, aprendo il link: nessuno entra da una porta prima di
averla accettata. La revoca la spegne e ci lascia un segno; se ne esce solo con un nuovo invito, che toglie il
segno, lascia la veste spenta e manda un link nuovo.

#### La madre e il verbo

La veste esterna la scrive una funzione sola, la **madre** `anagrafiche.fn_crea_veste`: controlla che gli
argomenti ci siano e che il tipo sia esterno, e scrive la riga, spenta o accesa secondo chi chiama. Non chiede
permessi ed è **riservata al proprietario**: l'applicazione non la esegue. La chiamano il verbo dell'invito, la
conferma di una domanda d'iscrizione (che accende subito la veste di chi ha provato la sua email) e i dati di
sviluppo. Tutto il resto lo dicono i guard della tabella: la coerenza fra tipo, ruolo e azienda, l'unicità fra
le vesti accese, la revoca, il conto del cliente con l'azienda.

L'applicazione ci arriva dal **verbo dell'invito**, `anagrafiche.fn_invita_veste`. L'amministratore invita
un'email su un ruolo d'impresa: il verbo chiede il permesso prima di scrivere, trova o crea la credenziale
dell'email (con le regole della credenziale, il consenso al riuso e la stessa persona) e fa nascere la veste
spenta. Rende la veste, la credenziale e se la credenziale c'era già: da qui il backend sceglie il link, la
scelta della password o l'attivazione con un clic.

Se la quaterna (credenziale, ruolo, tipo, azienda) ha già la sua veste, l'invito **la rende così com'è**,
spenta, accesa o revocata, e non ne crea un'altra: l'invito di un referente già invitato è un reinvio. Il link lo
emette l'emissione, che rifiuta la veste accesa e toglie il segno della revoca. Il reinvio di una veste che c'è
già può anche passare direttamente dall'emissione del link, che non chiede il consenso al riuso.

#### Chi può gestire una veste

Il permesso sui gesti dell'amministratore (invitare, emettere il link, segnare l'invito spedito, revocare,
togliere la revoca) lo decide `anagrafiche.fn_guard_gestione_veste`, dall'utente della sessione, sul tipo della
veste e sulla sua azienda:

| Tipo di veste | Chi la gestisce | Rifiuto |
| --- | --- | --- |
| `CLIENTE` | chi ha il livello `TUTTO` sui clienti **e** l'azienda della veste nel suo perimetro | `E_PERMESSO_NEGATO` per il livello, `E_SCOPE_EMITTENTE` per l'azienda |
| `FORNITORE_PORTALE` | chi ha il livello `TUTTO` sui fornitori; l'azienda non conta | `E_PERMESSO_NEGATO` |
| `OPERATORE`, e ogni altro tipo | il SUPER_ADMIN | `E_PERMESSO_NEGATO` |

L'operatore di un'azienda non invita, non revoca e non reinvita la veste che un cliente ha su un'altra. Il
perimetro è quello canonico dello scope emittente (`script.fn_scope_ef_via`, modo `soggetto_ruolo`): anche il SUPER_ADMIN
che lavora su un'azienda tocca solo le vesti di quella; senza azienda di lavoro le tocca tutte. Senza utente in
sessione la risposta è `E_PERMESSO_NEGATO`: il guard chiude, non apre.

Il guard prende il tipo e l'azienda, non l'id della veste, perché l'invito lo chiede prima che la veste esista.
Il permesso viene prima di ogni altro controllo: chi non lo ha riceve il rifiuto del permesso, anche su una
veste già accesa o su un'azienda senza porta.

#### La porta principale dell'azienda

Il link dell'invito di una veste `CLIENTE` parte dall'indirizzo della **porta principale** della sua azienda:
un link altrove porterebbe il cliente dove la sua veste non si apre. Per questo l'invito e il nuovo invito di una
veste con l'azienda non partono se l'azienda non ha una porta principale (`E_AZIENDA_SENZA_PORTA`, da
`script.fn_url_porta_principale`). Il fornitore non ha azienda, e si invita anche senza porte.

#### Il link dell'invito

Il link è un token monouso di `config.token_monouso` che porta la sua veste. Il database riceve solo l'hash,
mai il token in chiaro.

* **Emetterlo.** `anagrafiche.fn_emetti_invito_veste` toglie il segno della revoca (se c'è), spegne gli inviti
  ancora pendenti di **quella** veste e scrive il nuovo, in una transazione: o tutti e due, o nessuno. L'invito
  di una veste non spegne quello di un'altra della stessa credenziale, né il suo reset. Una veste già accesa non
  si invita, perché l'accesso c'è già: per l'operatore decide `script.fn_check_operatore_invitabile`, la stessa
  regola che spegne il pulsante (`E_INVITO_OPERATORE`, col motivo); per le altre vesti `E_INVITO_PORTALE`. Il
  tipo del token lo sceglie la porta, fra quelli che `config.tipi_token_monouso` dice invito: il reset, la
  domanda d'iscrizione e un tipo che l'elenco non ha rispondono `E_SCRIPT_CHIAMATA_NON_VALIDA`.
* **Leggerlo senza consumarlo.** `anagrafiche.fn_invito_del_token` dice alla pagina del link di chi è e quale
  veste porta. È un suggerimento: l'accettazione rilegge tutto sotto il suo lucchetto.
* **Accettarlo.** `anagrafiche.fn_accetta_invito_veste` consuma il token e accende la sua veste
  (`anagrafiche.fn_accendi_veste`), nella stessa transazione. Credenziale e veste vengono dal token, non da chi
  chiama, e la veste deve essere fra quelle della porta da cui si apre il link.

Leggere e accettare il link sono gesti **anonimi**: chi apre il link non ha una sessione, e il permesso è il
token. Un token che non vale (scaduto, usato, inesistente, di un altro tipo), che non porta una veste, o la cui
veste non è della porta, ha una risposta sola, `E_TOKEN`, senza dire quale dei casi. Se l'accensione viene
rifiutata, si annulla anche il consumo, e il token resta da usare.

⭐ **Prima la veste, poi il token.** L'emissione, l'accettazione e la revoca prendono il lucchetto sulla veste
prima di toccare i suoi token: due gesti insieme sulla stessa veste si mettono in fila invece di bloccarsi a
vicenda.

#### L'invito spedito

Il database non spedisce la mail: la spedisce il backend, e dopo l'invio lo segna sulla veste con
`anagrafiche.fn_segna_invito_inviato` (`invito_inviato_at`), col permesso della veste. Il gesto non tocca lo
stato della veste né il segno della revoca. Serve allo stato della veste (`script.fn_stato_veste`): un invito
pendente con la mail partita è `PENDING`, senza è `NON_SPEDITO`.

#### La revoca e il nuovo invito

Quando l'amministratore chiude la porta a una persona, con `anagrafiche.fn_revoca_veste`, la veste si spegne e
**ricorda di essere stata revocata**: `revocata_at` (quando) e `revocata_da_user_id` (chi, l'utente della
sessione). Il segno si mette anche su una veste mai accesa con l'invito ancora pendente, e su una veste già
revocata resta quello di prima. La revoca spegne gli inviti pendenti della veste: un link già spedito risponde
`E_TOKEN`. Le sessioni aperte le chiude il backend, nella stessa transazione. Se alla credenziale resta un'altra
veste utilizzabile, la credenziale resta accesa ed entra da quella porta.

Finché il segno c'è, sulla **quaterna** della veste (credenziale, ruolo d'impresa, tipo di veste, azienda) non
c'è una veste accesa: non si riaccende la revocata, e non nasce né si accende un'altra veste al suo posto. Lo
impone, a ogni scrittura e anche al proprietario, `anagrafiche.trgfn_identita_digitali_guard_revoca`
(`E_VESTE_REVOCATA`). L'azienda conta anche quando è vuota: la revoca della veste di un cliente su un'azienda
non ferma la sua veste su un'altra.

Si torna solo con un **nuovo invito**: l'emissione del link chiama `anagrafiche.fn_togli_revoca_veste`, che
toglie il segno da tutta la quaterna, e la veste resta spenta finché la persona non apre il link. La stessa
funzione la usa la riattivazione di un utente tecnico. Il segno, fuori da questi verbi, non si scrive e non si
toglie: lo dice la scheda della tabella.

#### Il conto del cliente con l'azienda

Una veste `CLIENTE` apre al cliente i conti del suo ruolo con l'azienda della veste: una veste su un'azienda con
cui il cliente non ha conti non aprirebbe niente. Per questo, alla fine della transazione in cui la veste nasce
o cambia ruolo, tipo o azienda, e in quella in cui si accende, il cliente deve avere almeno un billing account con quell'azienda
(`anagrafiche.trgfn_identita_digitali_guard_conto_azienda`, `E_VESTE_AZIENDA_SENZA_CONTO`). Il controllo è
**differito**, perché il conto e la veste possono nascere nella stessa transazione, in qualunque ordine.

#### Il conto che cambia azienda dopo

L'azienda di un conto cambia in un modo solo: modificando l'azienda sul suo collegamento, finché il conto non ha
documenti (il collegamento non si cancella, non passa a un altro conto, e il billing account non si cancella né
cambia ruolo). Se il conto che se ne va era l'ultimo del ruolo con quell'azienda, e lì il cliente ha una veste
**accesa**, lo spostamento si rifiuta alla fine della transazione con lo stesso codice
(`anagrafiche.trgfn_efba_guard_vesti_accese_conto`, `E_VESTE_AZIENDA_SENZA_CONTO`): prima si revoca l'accesso, o
si apre un altro conto con quell'azienda. Una veste spenta o revocata non ferma lo spostamento: resta
sull'azienda di prima, e la ferma il guard della veste quando si riaccende, perché il guard controlla anche
l'**accensione** (il link dell'invito, la conferma di un'iscrizione). La revoca e lo spegnimento passano
sempre.
