# Analisi del modello — L'area clienti: una porta sola, l'iscrizione da sé, il documento scelto all'ordine

## ⏭️ Chi riparte — aggiornato al 2026-12-31

**Riparte: Tid, col collaudo a video (riga 1).** Il modello degli accessi è deciso e costruito su DB, backend e
frontend: nessun team ha un giro aperto. Il **negozio** non sta più qui: ha la sua analisi,
[analisi-negozio-area-clienti](analisi-negozio-area-clienti.md).

⭐ **2026-12-31** (sessione DB, su richiesta di Tid): le fatture nell'area clienti hanno il loro brief,
[brief-area-clienti-fatture-e-saldi](brief-area-clienti-fatture-e-saldi.md). Il lavoro si segue lì: qui restano le decisioni
già prese (§11.1). Leggendo ciò che esiste sono nate sette domande, D-F7 … D-F13: Tid le ha decise lo stesso giorno (valgono le
proposte; gli ordini entrano nello stesso giro), e per D-F10 a video va la descrizione della modalità di
pagamento, senza l'etichetta «Addebito» (§5 del brief).

⭐ **2026-12-30** (sessione BE/FE, su decisione di Tid): le fatture nell'area clienti hanno il via e le decisioni sulla pagina
(§11.1). Riparte anche la **sessione DB**, da R-F2, R-F3 e R-F4 (riga 5).

⭐ **2026-12-29** (sessione DB, su decisione di Tid): `sviluppo-multi-face-da-completare` è archiviato. Le sue voci ancora aperte
sui clienti passano qui, al §11: le fatture nell'area clienti e i residui degli accessi. Il portale fornitore passa
all'[analisi degli acquisti](analisi-simmetria-acquisti-vendite.md) §11-bis.

⭐ **2026-12-27, lo scorporo** (sessione DB, su decisione di Tid): il §10, il negozio, è uscito in
[analisi-negozio-area-clienti](analisi-negozio-area-clienti.md). Qui restano gli accessi e la seconda metà di D-M6. Le righe
del negozio sono tolte dalla tabella qui sotto, e i rimandi al §10 portano di là (la tavola dei numeri al §10).

⭐ **2026-12-27** (sessione DB, su richiesta di Tid): verifica in sola lettura di ciò che esiste per il negozio e
sei decisioni di Tid (D-N1 … D-N6). La prima metà di D-M6 è chiusa da D-N1. Lo stesso giorno Tid conferma
la lettura di D-N1, decide come nasce l'ordine dal carrello, precisa D-N4 (l'ordine nato dal carrello nasce
**confermato**, non in bozza) e porta la logica di D-N5 anche su D-N2. Tutto questo ora si legge nell'analisi
del negozio (§2, §4, §5).

⭐ **2026-12-26** (sessione BE/FE, su richiesta di Tid): l'analisi è riletta contro il repo e **ripulita di ciò che è
chiuso**. Tid conferma che la guida multi-face è sul modello nuovo: la sua riscrittura non è più un passo. Le righe
dei passi fatti, la cronaca della testata, il censimento del costruito (§5) e i conteggi dei file sono tolti: stanno
nella storia di questo file (`git log`) e nei brief archiviati qui sotto.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | Il collaudo a video dell'area clienti: la porta, l'invito, l'ingresso «per chi», l'iscrizione da sé (§5-bis del copione), il secondo fattore di chi entra per un'azienda (§4-bis). Al 2026-12-26 è **da eseguire** | [copione](collaudo-in-app-accessi-clienti-invito-e-porta.md) | — |
| 2 | team BE/FE | **D-M9 (b)**, il secondo fattore *proposto con forza* al privato che entra con email e password: non costruito e non ancora in un brief | §7 | — |
| 3 | sessione DB | La doc manuale ancora ferma alle due vesti (classe C: si corregge quando il lavoro tocca l'oggetto): l'elenco al §5.2 | §5.2 | — |
| 4 | Tid | **D-M6, seconda metà**: a che cosa si lega la ricevuta. Con lei si decide che cosa diventano la porta `/api/v1/shop/token/` e il guard della ricevuta | §7 | le ricevute, fuori dal pilota |
| 5 | team BE/FE | **Le fatture nell'area clienti**: elenco, dettaglio, PDF, e che cosa resta da pagare. Disegno approvato e D-S3 decisa (Tid, 2026-12-29); non iniziate. Le decisioni sulla pagina, D-F1 … D-F6 (Tid, 2026-12-30). ⭐ Dal 2026-12-31 il piano è nel [brief delle fatture](brief-area-clienti-fatture-e-saldi.md) | §11.1 | il via di Tid al giro DB, poi R-F2, R-F3 e R-F4 dalla sessione DB. Lo scarico del PDF è scritto (R-14 del brief del negozio, §17: `shop.fn_fattura_pdf`, da applicare); la base dell'area clienti ([brief del negozio](brief-negozio-area-clienti.md) §5.1) |
| 6 | team BE/FE, sessione DB | I residui degli accessi | §11.2 | ciascuno il suo momento |
| 7 | chi chiude | Archiviazione in `work-done/` | — | 1 … 6 |

**Decisioni aperte di Tid:** la seconda metà di D-M6 (§7); le domande del §11.3, nessuna bloccante.
**Da committare:** il passaggio del 2026-12-29 (§11, l'archiviazione e i rimandi corretti); lo scorporo del 2026-12-27: questa pagina, `analisi-negozio-area-clienti.md` e i documenti
che vi rimandano (l'elenco nella sua testata).

## 0. Il piano da percorrere

- **Fase 0 — Il modello** (Tid): ✅ deciso il 2026-11-25 e il 2026-11-28 (§2, §7).
- **Fase 1 — DB**: ✅ chiusa il 2026-12-12. Il [brief DB unico](../work-done/2026/brief-db-accessi-area-clienti.md),
  il suo [archivio](../work-done/2026/brief-db-accessi-area-clienti-storia.md) e i
  [residui](../work-done/2026/brief-db-accessi-area-clienti-residui.md) (chiusi il 2026-12-14). Resta, voluto, il guard
  della ricevuta (`shop.trgfn_ricevute_guard_ba_canale`), che aspetta D-M6.
- **Fase 2 — BE/FE**
  - [x] Una porta clienti, la scelta «per chi», l'iscrizione da sé e la conferma dell'email, i ritiri dello shop —
    2026-12-12. La porta `/api/v1/shop/token/` resta montata ma non apre a nessuna veste: che cosa diventa è D-M6
  - [x] Il secondo fattore obbligatorio per chi entra per un'azienda (D-M5) — 2026-12-18,
    [brief-db-secondo-fattore-vesti-aziendali](../work-done/2026/brief-db-secondo-fattore-vesti-aziendali.md)
  - [ ] Il secondo fattore proposto con forza al privato, secondo D-M9 (b) — non costruito, senza brief
  - [x] Il negozio come funzione dell'area clienti: verificato e deciso nelle linee il 2026-12-27, e **uscito da
    questo piano** lo stesso giorno. Si costruisce col piano di
    [analisi-negozio-area-clienti](analisi-negozio-area-clienti.md) §0
- **Fase 3 — Doc e collaudo**
  - [x] La guida multi-face sul modello nuovo, le altre guide coi loro esiti (§6) — confermato da Tid il 2026-12-26
  - [ ] La doc manuale del DB (§5.2)
  - [ ] Il collaudo a video
  - [ ] Archiviazione in `work-done/`

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-11-25, su richiesta di Tid; rivista dalla sessione BE/FE il
> 2026-12-26. **A chi:** Tid; poi la sessione DB e il team BE/FE.
> **Origine:** l'analisi critica di R-4 (la veste revocata) in
> [brief-be-accessi-credenziale-e-vesti](../work-done/2026/brief-be-accessi-credenziale-e-vesti.md) §1.3. Discutendo come un cliente
> sconosciuto entra nello shop, Tid ha deciso che l'iscrizione è da sé, che il documento lo sceglie il cliente e
> che portale e shop non sono più due porte.
> **Brief vicini verificati:**
>
> - [analisi-negozio-area-clienti](analisi-negozio-area-clienti.md): il negozio dentro l'area clienti, scorporato da qui il
>   2026-12-27. Tiene D-N1 … D-N6, i problemi S-1 … S-8 e i lotti;
> - [sviluppo-multi-face-da-completare](../work-done/2026/sviluppo-multi-face-da-completare.md): archiviato il 2026-12-29. Le voci
>   aperte sui clienti sono al §11; il fornitore è nell'[analisi degli acquisti](analisi-simmetria-acquisti-vendite.md)
>   §11-bis;
> - [piano-autenticazione-provider-esterni-oauth](piano-autenticazione-provider-esterni-oauth.md): l'accesso con
>   Google, Microsoft, Apple. D-M9 ne chiude Q-8 e Q-9; ciò che D-M9 non dice è la sua Q-8-bis. La regola «mai
>   collegare un provider per sola email» (§B.5.2) vale anche qui;
> - archiviati, per il lavoro fatto: [brief-db-accessi-area-clienti](../work-done/2026/brief-db-accessi-area-clienti.md),
>   [brief-db-secondo-fattore-vesti-aziendali](../work-done/2026/brief-db-secondo-fattore-vesti-aziendali.md),
>   [brief-be-accessi-credenziale-e-vesti](../work-done/2026/brief-be-accessi-credenziale-e-vesti.md),
>   [sviluppo-portale-shop](../work-done/2026/sviluppo-portale-shop.md).
>
> **Guide verificate:** gli esiti al §6.

---

## 1. Il problema in poche righe

Fino al dicembre 2026 un cliente entrava in ZeroErp da **due porte diverse**: il portale, pensato per le aziende, e
il negozio online, pensato per i privati. Le due porte avevano due vesti diverse, due login, due regole su che cosa
si vede, e documenti diversi: fatture nel portale, ricevute nel negozio. In più, un cliente che nessuno aveva
invitato non aveva nessuna strada per entrare: l'iscrizione da sé non esisteva.

La separazione era nata il 2026-04-20 per una ragione precisa: **il privato non deve vedere gli acquisti della sua
azienda**. Quella ragione si risolve meglio con l'anagrafica: Mario privato e Rossi Srl sono già **due soggetti
diversi**. Due porte per separarli non servono, e hanno un costo: ogni regola (iscrizione, revoca, visibilità,
documento) va scritta due volte.

## 2. Le decisioni di Tid — 2026-11-25

| # | Decisione |
| --- | --- |
| R-1 | **Iscrizione libera per il cliente nuovo**, privato o con partita IVA: nascono anagrafica, cliente e accesso spento; l'email di conferma lo accende al primo accesso. Nessun intervento dell'operatore |
| R-2 | **Cliente già in anagrafica**: si aggancia da solo solo se l'email dell'iscrizione è già fra i suoi contatti; altrimenti diventa una richiesta, che l'operatore approva con l'invito |
| R-3 | **La partita IVA iscritta da sé resta «da completare»** e non si fattura finché un operatore non la verifica |
| M-1 | **L'email resta la chiave d'ingresso**: non si aggiunge un nome utente. Contro le password rubate protegge il **secondo fattore** |
| M-2 | **Il documento si sceglie all'ordine**: chi compra per un'azienda riceve la fattura sempre; un privato riceve la ricevuta, e la fattura se la chiede |
| M-3 | **Una sola porta clienti.** Che cosa si vede lo decide il **soggetto**, non il canale; il negozio diventa una funzione dell'area clienti |

Perché M-1 e non un nome utente: il nome utente non è un segreto (se lo assegniamo noi viaggia per email, se lo
sceglie la persona è di solito quello che usa ovunque), e il recupero della password passa comunque dall'email.
Indovinare chi è iscritto è già impedito: il login risponde allo stesso modo che il nome esista o no (R-7 del
piano accessi), e l'iscrizione risponde sempre «ti abbiamo scritto».

## 3. Il modello

### 3.1 I pezzi

Ogni accesso di un cliente mette insieme gli stessi pezzi, per un privato come per un'azienda:

| Pezzo | Che cos'è | Di chi è |
| --- | --- | --- |
| **Credenziale** | email e password: *chi* entra | sempre di una **persona**, una sola per persona |
| **Soggetto** | l'anagrafica: il privato, oppure l'azienda | di chi compra |
| **Cliente** | «questo soggetto è nostro cliente», con il suo conto di fatturazione | del soggetto |
| **Veste cliente** | la porta che fa entrare quella credenziale **per quel cliente** | lega credenziale e cliente |

- **Privato**: la persona *è* il soggetto.
- **Azienda**: la persona è il **referente**, il soggetto è l'azienda. La credenziale resta della persona; se il
  referente cambia, si dà la veste a un'altra persona e l'azienda non cambia.

### 3.2 Una porta, una veste per ogni cliente

```text
Mario (una credenziale, una email, una password)
 ├─ veste cliente → Mario, privato          vede i suoi ordini, ricevute e fatture
 └─ veste cliente → Rossi Srl (referente)    vede ordini, fatture e scadenze di Rossi Srl

Dopo il login, se le vesti sono più d'una, Mario sceglie «per chi» entra,
come un operatore sceglie l'azienda. Da lì vede solo i dati di quel soggetto.
```

- La **visibilità** la decide il soggetto della veste scelta: tutto ciò che è suo, da qualunque parte sia nato
  (dall'operatore, dall'area clienti, dal negozio), **presso l'azienda della veste**. Ogni azienda ha la sua porta
  (D-IS-1-bis), il cliente vede solo ciò che ha con quell'azienda (D-IS-4, Tid, 2026-12-03), e l'azienda sta
  **sulla veste**, non solo sulla porta (D-VA-1, Tid, 2026-12-03): lo stesso soggetto, cliente di due aziende, ha
  una veste `CLIENTE` per ciascuna
  ([archivio del brief DB](../work-done/2026/brief-db-accessi-area-clienti-storia.md) §5.9).
- L'**unicità** è per credenziale, soggetto, tipo di veste e azienda: una veste accesa per ciascun cliente, e più
  referenti per lo stesso cliente (D-M7). Prima era per credenziale e tipo, e Mario non poteva essere insieme
  cliente privato e referente di Rossi Srl.
- Il **negozio** (catalogo, carrello, ordine) è una funzione dell'area clienti, non una porta. Quali clienti la
  vedono è D-M6.
- I **fornitori** restano una porta a sé: è un altro rapporto, con altri dati. La stessa generalizzazione (un
  referente di due fornitori) vale anche per loro (D-M8).

### 3.3 L'iscrizione da sé

Un meccanismo solo, per privati e partite IVA:

```text
1. EMAIL           la persona scrive la sua email
                   → risposta sempre uguale: «ti abbiamo scritto»

2. CHI SEI         privato:  nome, cognome, codice fiscale
                   azienda:  ragione sociale, partita IVA, codice fiscale, sede, SDI o PEC

3. ESISTI GIÀ?     si cerca il soggetto per codice fiscale e partita IVA
                   ├─ no → si crea il soggetto nuovo                        (R-1)
                   └─ sì → l'email è già fra i suoi contatti?
                           ├─ sì → ci si aggancia                           (R-2)
                           └─ no → diventa una RICHIESTA per l'operatore    (R-2)

4. COSA NASCE      il cliente (se non c'è), la credenziale (se l'email non ne ha già una),
                   la veste cliente SPENTA. Azienda: cliente «da completare»  (R-3)

5. CONFERMA        email con un link: chi clicca prova che la casella è sua
                   → la veste si accende → primo accesso

6. DOPO            azienda: l'operatore verifica i dati → fatturabile
```

⚠️ **I passi 3 e 4 si fanno alla conferma** (D-IS-3, Tid, 2026-12-03,
[brief-db-accessi-area-clienti](../work-done/2026/brief-db-accessi-area-clienti.md) §5.6.5): fino al clic la domanda aspetta in una
tabella a parte, che non è anagrafica, e quella mai confermata scade senza lasciare niente. Così un'email scritta
male, un robot o un estraneo che scrive il codice fiscale di un altro non lasciano soggetti né conti, che non si
cancellano.

- **L'azienda del cliente iscritto da sé** viene dall'indirizzo della porta, l'utility fra quelle aperte
  all'iscrizione (Tid, 2026-11-28; brief DB §5.6.4).
- **L'email già nota** non crea una seconda credenziale: si aggiunge solo la veste, e il link la accende senza
  chiedere una password nuova. È lo stesso «un clic» dell'invito.
- Per questo il pulsante **«Attiva shop»** del portale **è ritirato**: chi è già cliente e vuole entrare anche come
  privato fa l'iscrizione, e il passo 2 mette la veste sul soggetto giusto. Il pulsante la metteva sul cliente del
  portale, cioè sull'azienda.
- **La revoca tiene** (R-4): se ai passi 3 e 4 si ritrova una veste che l'amministratore ha revocato, l'iscrizione
  si ferma. Si torna solo con un nuovo invito dell'operatore.
- **L'iscrizione e l'invito sono la stessa cosa vista da due lati**: l'invito la fa partire l'operatore, che conosce
  già il cliente; l'iscrizione la fa partire la persona. Da «cosa nasce» in poi i passi sono gli stessi.

### 3.4 Il documento si sceglie all'ordine

Il documento dipende da **chi compra**, cioè dal soggetto per cui Mario è entrato:

| Entra per | Documento |
| --- | --- |
| un'azienda (o la sua partita IVA, per l'attività) | **fattura**, sempre: è un obbligo di chi vende, non una scelta |
| sé, da privato | **ricevuta**; la **fattura** col codice fiscale, se la chiede all'ordine |

La scelta «per chi» del §3.2 decide già quasi tutto: resta solo la domanda «vuoi la fattura?» al privato. Anche i
prezzi (IVA inclusa per il privato, esclusa per l'azienda) seguono il soggetto, non il canale.

⚠️ La regola fiscale è scritta a grandi linee, e va confermata dal commercialista prima di costruire il checkout:
documento dovuto alla vendita online al privato, fattura su richiesta, tempi.

### 3.5 La sicurezza

- La chiave d'ingresso è l'**email** (M-1, conferma della D-9 del 2026-09-24).
- Il **secondo fattore** è della credenziale e vale per tutte le sue vesti. Quando è obbligatorio lo dicono D-M5
  (chi entra per un'azienda: sempre) e D-M9 (il privato).
- Il **freno** contro le iscrizioni automatiche e la **pulizia** delle iscrizioni mai confermate sono parte
  dell'iscrizione, non un'aggiunta successiva.

### 3.6 Che cosa resta del canale

Il canale di origine (operatore, portale, negozio) **resta come dato**: dice da dove è nato un ordine, e serve alle
statistiche e alle regole commerciali. **Non decide più chi vede cosa.** Resta immutabile.

## 4. Che cosa revoca, che cosa conferma

| Decisione esistente | Data | Esito |
| --- | --- | --- |
| «Lo shop è un canale B2C autonomo, non vetrina del portale» (decisione 1, `work-done/2026/pr-b-shop-b2c-cambio-modello.md` §1.1) | 2026-04-20 | **revocata** da M-3: il negozio è una funzione dell'area clienti |
| «Un credenziale, più vesti; la veste la sceglie la porta di login» (decisione 2) | 2026-04-20 | **confermata nella prima metà**; la seconda cambia: la porta clienti è una, e la veste si sceglie «per chi» |
| «Il portale vede tutto, lo shop solo lo shop» (decisione 3) | 2026-04-20 | **revocata** da M-3: la visibilità la decide il soggetto |
| «Lo shop emette ricevute, mai fatture; conti separati per canale» (decisione 4) | 2026-04-20 | **revocata** da M-2: il documento si sceglie all'ordine. Le ricevute restano, come documento del privato |
| «Al massimo una veste accesa per credenziale e tipo» (invariante del §1.2 dello stesso documento) | 2026-04-20 | **revocata**: diventa «per credenziale e soggetto» (§3.2) |
| D-9: portale e shop entrano con l'email (`work-done/2026/analisi-accessi-credenziale-e-vesti.md`) | 2026-09-24 | **confermata** da M-1 |
| D-4: «"mai attivata" resta attivabile dal pulsante come oggi» (stessa analisi) | 2026-09-24 | **superata**: il pulsante è ritirato (§3.3). La metà sulla revoca resta |
| Guida multi-face §8.2: «chi ha già una credenziale attiva lo shop dal profilo, con conferma via email» | — | **assorbita**: è il passo 5 dell'iscrizione, per tutti |
| S67: la veste dello shop nasce accesa o spenta? (`brief-db-revisione-anagrafiche` §16.3) | 2026-11-22 | **chiusa**: la veste cliente nasce spenta, la accendono la conferma o l'invito |

## 5. Il costruito

Il modello è costruito. Dove si legge:

- **come funziona oggi**: la guida [architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md)
  (§3.1 la veste, §5 il perimetro, §6.4 il canale, §7.3 il login per porta, §8 l'invito e l'iscrizione);
- **come ci si è arrivati**, col censimento dei lettori e le garanzie ritirate: il
  [brief DB](../work-done/2026/brief-db-accessi-area-clienti.md) e il suo
  [archivio](../work-done/2026/brief-db-accessi-area-clienti-storia.md).

### 5.1 Che cosa resta del modello vecchio, voluto

| Oggetto | Perché resta | Fino a |
| --- | --- | --- |
| `shop.ricevute`, `shop.trgfn_ricevute_guard_ba_canale` | la ricevuta vuole ancora un conto del canale shop | D-M6: la ricevuta è il documento del privato, legata al soggetto |
| la porta `/api/v1/shop/token/` e il namespace `/api/v1/shop/` | montati, ma non aprono a nessuna veste; l'attivazione dello shop serve i soli link già spediti | D-M6 |
| i valori `CLIENTE_PORTALE` e `SHOP_CUSTOMER` nel tipo `config.ruolo_applicativo` | un valore non si toglie da un tipo: la tabella li rifiuta | — |
| `canale_origine` su conti, ordini e fatture, immutabile | è un dato (§3.6), non più un confine | — |

### 5.2 La doc manuale del DB ancora indietro

Pagine sotto `docs/it/dbzero/*/manual` che descrivono ancora le due vesti, rilette il 2026-12-26. È lavoro della
sessione DB, di classe C: si corregge quando il lavoro tocca l'oggetto.

- `vendite/manual/ordini.md`: nomina la policy `rls_ordini_shop`, ritirata, e il gate `CLIENTE_PORTALE`;
- `vendite/manual/fatture.md`: dice che `rls_fatture_ba_ownership` ammette `CLIENTE_PORTALE` e non lo shop;
- `anagrafiche/manual/trgfn_identita_digitali_guard_coerenza.md`: la tabella «quale ruolo pretende ogni veste» ha
  ancora `CLIENTE_PORTALE`, `SHOP_CUSTOMER`;
- `config/manual/profili_accesso.md`, `profili_accesso_bindings.md`, `profili_accesso_aree.md`,
  `profili_accesso_azioni.md`: il preset `SHOP_CUSTOMER_STANDARD`, tolto dal `20261203-57`;
- `config/manual/trgfn_profili_accesso_bindings_guard_coerenza.md`: gli esempi coi tipi ritirati;
- ✅ `shop/manual/`: riscritte sullo stato di oggi il 2026-12-28; si aggiornano quando D-M6 è decisa;
- `anagrafiche/manual/billing_account.md` e `clienti.md`: nominano `rls_billing_account_shop` e `rls_clienti_shop`, ritirate
  (trovate il 2026-12-28).

⚠️ L'elenco viene da una ricerca dei nomi `SHOP_CUSTOMER` e `rls_ordini_shop`: una pagina che descrive il modello
vecchio senza nominarli non c'è.

### 5.3 Che cosa non è cambiato

Una persona, una credenziale; l'invito e l'attivazione con un clic; la revoca (R-4); il secondo fattore e il freno
dei tentativi, che sono della credenziale; la porta dei fornitori; la porta degli operatori.

## 6. Le guide

Gli esiti giro per giro stanno nel [brief DB](../work-done/2026/brief-db-accessi-area-clienti.md), alle voci «Guide
verificate». Qui lo stato al 2026-12-26.

| Guida / nota | Esito |
| --- | --- |
| [architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md) | era **contraddetta** (il cambio di modello del §2); ✅ ora è sul modello nuovo, aggiornata giro per giro, **confermato da Tid il 2026-12-26**. Ciò che dice del namespace `/api/v1/shop/` (§7.1, §7.3, §12) è lo stato vero, e cambia con D-M6 |
| [architettura-permessi-e-autorizzazioni](../../guide/architettura-permessi-e-autorizzazioni.md), [contratto-guc-app](../../guide/contratto-guc-app.md), [risorse-umane-e-accessi](../../guide/risorse-umane-e-accessi.md) | riallineate nei giri: nominano la veste `CLIENTE`, e i due nomi di prima solo come ritirati |
| [generazione-cliente](../../guide/generazione-cliente.md) | coerente: l'iscrizione crea il cliente col verbo che la guida descrive |
| [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md) | coerente, ed è la base del modello: privato e azienda sono due soggetti. Porta il soggetto «da verificare» (R-3) |
| `_sincronizzazione-accesso`, `_ultimo-super-admin` | coerenti: la regola «la credenziale è accesa se almeno una veste è utilizzabile» non cambia |

## 7. Le decisioni: prese, e quella aperta

| # | Domanda | Esito |
| --- | --- | --- |
| D-M4 | Il nome della veste cliente unica: si tiene `CLIENTE_PORTALE` o si rinomina? | ✅ **Tid, 2026-11-25: si rinomina, `CLIENTE`** |
| D-M5 | Il secondo fattore è obbligatorio per chi entra per un'azienda? | ✅ **Tid, 2026-11-25: sì.** Il secondo fattore è della credenziale: chi ha anche una veste aziendale lo usa sempre. Per i privati: D-M9. ✅ **Costruita** (2026-12-18, [brief DB](../work-done/2026/brief-db-secondo-fattore-vesti-aziendali.md)): sul soggetto della veste e non sul profilo (la veste `CLIENTE` è una sola per privati e aziende), il motivo `SOGGETTO` di `script.fn_totp_obbligatorio` |
| D-M6 | Il negozio lo vedono tutti i clienti dell'area, o solo quelli abilitati? E la ricevuta a che cosa si lega, se non a un conto del canale shop? | 🟡 **Tid, 2026-12-27, la prima metà: lo vedono tutti i clienti che hanno un accesso all'area, iscritti da sé o invitati** (D-N1, [analisi-negozio-area-clienti](analisi-negozio-area-clienti.md) §2 e §4). ⏳ La seconda, la ricevuta, resta aperta: le ricevute sono fuori dal pilota. Che cosa va chiuso insieme a lei (SH-1 … SH-7) è nel [brief del negozio](brief-negozio-area-clienti.md) §10.2 |
| D-M7 | Un'azienda può avere più referenti con accesso (più vesti accese sullo stesso cliente)? | ✅ **Tid, 2026-11-25: sì.** Costruita |
| D-M8 | La stessa generalizzazione (un referente per più soggetti) vale per la porta dei fornitori? | ✅ **Tid, 2026-11-25: sì**, con lo stesso indice; la porta resta separata |
| D-M9 | **L'accesso sicuro dei privati.** Il secondo fattore lo si impone anche a loro, o si offre l'accesso con Google, Microsoft, Apple? | ✅ **Tid, 2026-11-28: come proposto.** La proposta: il privato sceglie fra (a) un provider, e allora la sicurezza dell'accesso è del provider (secondo fattore, passkey) e l'email è già verificata, senza la nostra email di conferma; (b) email e password, col secondo fattore **proposto con forza ma non imposto**. Diventa obbligatorio se un giorno si salvano metodi di pagamento. Per le aziende il nostro secondo fattore resta obbligatorio anche dopo il provider (Q-9 del piano OAuth, proposta di aprile). Fatti a sostegno: il pagamento con carta lo conferma la banca (3-D Secure) e i dati della carta non passano da ZeroErp, quindi l'account privato rubato espone dati personali, non pagamenti. L'accesso con Google chiede una dipendenza nuova (`django-allauth`, ok di Tid) e la verifica delle condizioni del provider. ⏳ **Non costruita**: (a) è il piano OAuth, (b) non ha un brief |
| D-VA-1 | La veste del cliente porta l'azienda, o l'azienda sta solo sulla porta? | ✅ **Tid, 2026-12-03: sulla veste** (§3.2) |
| — | Con più aziende emittenti, sotto quale nasce il cliente iscritto da sé? | ✅ **Tid, 2026-11-28:** l'azienda viene dall'indirizzo della porta (§3.3) |
| — | Un brief DB per il modello e uno per gli accessi (T9), o uno solo? | ✅ **Tid, 2026-11-25: un brief solo**, con R-4 come primo giro |

## 8. Ricadute sugli altri documenti

Tutte recepite; restano qui perché i documenti archiviati rimandano a questa sezione.

- [brief-be-accessi-credenziale-e-vesti](../work-done/2026/brief-be-accessi-credenziale-e-vesti.md): **R-4 resta**, e vale per la
  veste cliente unica e per l'iscrizione. **A-6 è chiusa per ritiro** del pulsante che riaccendeva lo shop. Le
  decisioni D-R1, D-R2, D-R4, D-R5 restano; D-R3 e D-R6 sono assorbite dal §3.3.
- [brief-db-revisione-anagrafiche](../work-done/2026/brief-db-revisione-anagrafiche.md) §17.1, T9: S67 chiusa da questa analisi
  (§4).
- [sviluppo-portale-shop](../work-done/2026/sviluppo-portale-shop.md) §1.4 e §3.2: superati dal §3.3 e dal §3.4.

## 9. Rischi ancora aperti

- **La regola fiscale** del §3.4, da confermare dal commercialista prima del checkout.
- **Il negozio.** Le sue API di dominio non sono costruite, e finché la seconda metà di D-M6 non è decisa la
  ricevuta resta legata al canale: ciò che si costruisse oggi sulla ricevuta o sulla porta shop si rifarebbe. Il
  resto del negozio non ne dipende ([analisi-negozio-area-clienti](analisi-negozio-area-clienti.md)).
- **Le tabelle senza RLS** che il negozio leggerebbe (S-4, nell'analisi del negozio §3): finché non c'è una rotta,
  difende il permesso.

## 10. Il negozio — scorporato il 2026-12-27

⚠️ Questa sezione è **uscita dall'analisi** il 2026-12-27, su decisione di Tid: il negozio ha la sua,
[analisi-negozio-area-clienti](analisi-negozio-area-clienti.md). Qui restano il modello degli accessi e la seconda
metà di D-M6 (§7). Niente è stato riscritto: il testo è lo stesso, coi numeri delle sezioni cambiati.

| Era qui | Ora è, nell'analisi del negozio |
| --- | --- |
| §10.1 Che cosa c'è e che cosa manca | §1 |
| §10.2 Le decisioni di Tid, D-N1 … D-N6 | §2 |
| §10.3 I problemi che sono del software, S-1 … S-8 | §3 |
| §10.4 Le tre letture, confermate | §4 |
| §10.4-bis Il carrello e l'ordine | §5 |
| §10.5 Il primo lotto, e le guide verificate | §6 e §8 |

Com'era la sezione prima dello scorporo: la storia di questo file (`git log`).

## 11. Passato qui da «multi-face, da completare» — 2026-12-29

Le voci ancora aperte di [sviluppo-multi-face-da-completare](../work-done/2026/sviluppo-multi-face-da-completare.md),
archiviato lo stesso giorno, rilette sul codice. Il negozio e «I miei ordini» stanno nel
[brief del negozio](brief-negozio-area-clienti.md), le scadenze nel
[brief degli incassi](brief-incassi-riconciliazione-rate-promemoria.md) §3.3.

### 11.1 Le fatture nell'area clienti

> ⭐ **Dal 2026-12-31 il lavoro si segue nel [brief delle fatture](brief-area-clienti-fatture-e-saldi.md).** Questa sezione
> resta la sede delle decisioni D-S3 e D-F1 … D-F6. ⚠️ R-F3 («le bozze vanno escluse») è precisata di là: anche la
> fattura «emessa», non ancora numerata, va esclusa (§4, F-1), e la regola va nella policy (§6.2). Le scadenze del
> cliente, che erano nel brief degli incassi, sono assorbite nello stesso brief.

Il cliente vede le sue fatture: elenco, dettaglio, PDF. Il database le filtra già per la veste `CLIENTE` (policy
`rls_fatture_ba_ownership` e quelle delle tabelle figlie): il backend non riscrive il filtro.

- [ ] BE: elenco e dettaglio sotto `PortaleAPIView`
- [ ] BE: il PDF. Da decidere se si riusa la ristampa fedele dell'operatore sotto la base del portale, o una rotta sua
- [ ] FE: le pagine, nel layout dell'area clienti che nasce col negozio
- [ ] La prova completa: un cliente che chiede i dati di un altro riceve **zero righe**, non un 403. Si scrive con la
  prima rotta dell'area clienti che legge dati, anche se è del negozio

Conviene farle insieme alle scadenze: sono la stessa pagina per chi guarda che cosa deve pagare.

**Il disegno, 2026-12-29** (chiesto e approvato da Tid). Quattro schermi nella
[bozza a video](https://claude.ai/artifact/HproJQckYSkSUoGYtiWAKM), copia in
[allegati/negozio-bozza-interfaccia](allegati/negozio-bozza-interfaccia/README.md): l'elenco col residuo in testa, il
dettaglio con rate e pagamenti ricevuti, «Da pagare» rata per rata, «Niente da pagare». Regole che il disegno applica:

- «Fatture» è una voce sua nella barra: serve anche al cliente senza negozio;
- `in_lavorazione` non si mostra: per la veste cliente è sempre zero e non vuol dire «niente in arrivo»
  ([gestione dei pagamenti](../../guide/gestione-dei-pagamenti.md), «I saldi»: **coerente**). Al suo posto un avviso: i
  pagamenti compaiono quando sono registrati;
- ~~una fattura con l'addebito diretto dice «Addebito» e non invita a fare un bonifico~~ — ritirata da Tid il
  2026-12-31 (D-F10 del brief delle fatture): a video va la descrizione della modalità di pagamento;
- totali, residui e «scaduto» arrivano dal backend: il frontend non somma e non confronta date.

Che cosa c'è già nel DB: fatture, rate (`rls_fatture_scadenze_ba_ownership`) e movimenti registrati
(`rls_vendite_movimenti_ba_ownership`) si leggono con la veste `CLIENTE`, e i saldi li danno
`pagamenti.fn_get_saldi_fatture` e `fn_get_saldi_rate`.

| # | Da chiarire col team DB, prima delle rotte |
| --- | --- |
| R-F1 | ⚠️ **Non serve più** (D-F1, 2026-12-30): l'IBAN dell'azienda non si mostra. Torna se un giorno lo si vuole a video, tutto o nelle ultime cifre |
| R-F2 | Le letture della pagina (D-F2 … D-F4), calcolate dal database: il **totale da pagare** e lo **scaduto** su tutte le fatture del soggetto; l'**elenco** a pagine, col filtro «tutte / da pagare / scadute» e il periodo sulla data della fattura (estremi compresi), e il totale delle righe coerente coi filtri. Per ogni fattura: numero, data, scadenza (la prossima rata non pagata; se tutto è pagato, l'ultima), importo, residuo, modalità di pagamento, e il segno «addebito diretto» |
| R-F3 | **Le bozze vanno escluse.** Verificato il 2026-12-30: `rls_fatture_ba_ownership` limita il cliente alle fatture dei suoi conti e non guarda lo stato, quindi una bozza passerebbe. Il team DB dice se l'esclusione sta nella policy (vale per ogni lettura, tabelle figlie comprese) o nella lettura, prima che la rotta apra |
| R-F4 | **La mail della fattura chiesta dal cliente** (D-F5), al solo contatto dell'anagrafica. Passata qui il 2026-12-30 da R-14 del [brief del negozio](brief-negozio-area-clienti.md) (Q-23, §16.2): la sessione del cliente non può creare una bozza di mail, e il processo delle conferme del negozio lavora sullo stato del carrello, che una fattura non ha. Serve dove registrare la richiesta, e chi la lavora: lo decide il team DB insieme a R-F2 |

| # | Domanda | Decisione (Tid, 2026-12-29) |
| --- | --- | --- |
| D-S3 | Pagare **online** dalla fattura (carta, PagoPA), o solo vedere che cosa resta e come fare il bonifico? | **Vedere e fare il bonifico**, per ora: il pagamento online è fuori dal perimetro deciso, e vuole un fornitore di pagamenti e un cantiere suo. Disegnato così |

**Le decisioni sulla pagina** (Tid, 2026-12-30):

| # | Che cosa | Decisione |
| --- | --- | --- |
| D-F1 | L'IBAN su cui pagare | **Non si mostra.** La pagina dice quanto resta, e rimanda alle coordinate che il cliente ha già. ⚠️ Precisa D-S3 («come fare il bonifico»): il disegno di «Da pagare» si adegua |
| D-F2 | In testa | Il **totale da pagare** e lo **scaduto**. Sono due aree che si toccano: portano all'elenco già filtrato, sulle fatture da pagare o sulle sole scadute |
| D-F3 | L'elenco | **Uno solo**, lo stesso per tutte, da pagare e scadute: cambia il filtro. Per ogni fattura: numero, data, scadenza, importo da pagare, modalità di pagamento, download |
| D-F4 | I filtri | Anche il **periodo**, sulla data della fattura, con `FiltriLista` e `FiltroPeriodo` come sugli ordini (R-13 del [brief del negozio](brief-negozio-area-clienti.md) §9): in riga sullo schermo largo, dietro l'icona dei filtri sul telefono |
| D-F5 | Il PDF | Si **scarica** dalla pagina, e si può chiedere **per mail**. La mail va al contatto del cliente già in anagrafica, mai a un indirizzo scritto a video |
| D-F6 | L'avviso sul saldo | Accanto al totale si dice a che giorno vale, e che un pagamento recente può non esserci ancora. Testo confermato da Tid: «Situazione al {data}. I pagamenti più recenti potrebbero non essere ancora registrati.» |

Lo **scarico del PDF vale anche per l'ordine** (Tid, 2026-12-30): rivede D-N14 ([analisi del
negozio](analisi-negozio-area-clienti.md) §2). La richiesta al DB è una sola per i due documenti: R-14 del
[brief del negozio](brief-negozio-area-clienti.md) §9, scritta lo stesso giorno (§17). Il PDF di una fattura si scarica
solo dopo l'invio allo SDI (Q-22). La mail su richiesta è R-F4, qui sopra.

### 11.2 I residui degli accessi

| # | Che cosa | Chi | Quando |
| --- | --- | --- | --- |
| A-1 | L'email «password modificata» (`CAMBIO_PASSWORD_CONFERMA`) parte dal recupero password, non dal cambio fatto dal profilo | BE | col primo lavoro sugli accessi |
| A-2 | `dbops.sessioni_utente`: la riga del login normale non dice con quale veste si è entrati. Il cambio di veste scrive già le due vesti in `dettaglio` | BE | come sopra |
| A-3 | Il pannello degli accessi web si apre dalle schede di cliente e fornitore: manca nel menu di riga delle due liste | FE | come sopra |
| A-4 | Le risposte che portano documenti del cliente non devono restare nella cache del browser: la regola va scritta per le rotte dell'area clienti | BE | con la prima rotta (§11.1) |
| A-5 | Le guide d'uso dell'area clienti e del portale fornitore | chi costruisce | con le rispettive pagine |

### 11.3 Le domande senza decisione

Nessuna blocca il lavoro di oggi: l'area clienti in più lingue; l'accesso dei programmi esterni (veste `API_CLIENT`); le
notifiche dentro l'applicazione per il cliente; il legame fra la veste e il contatto in anagrafica. Che cosa vede
l'agente è dell'[analisi dell'agente](analisi-ruolo-agente.md).



---
{% include-markdown "signature-core.md" %}
