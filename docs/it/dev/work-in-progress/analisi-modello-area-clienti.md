# Analisi del modello — L'area clienti: una porta sola, l'iscrizione da sé, il documento scelto all'ordine

## ⏭️ Chi riparte — aggiornato al 2026-12-27

**Riparte: Tid, col via al primo lotto del negozio (riga 4) e col collaudo a video (riga 1).** Il modello degli
accessi è deciso e costruito su DB, backend e frontend. Il negozio è verificato e deciso nelle linee (§10), non
costruito: nessun team ha un giro aperto.

⭐ **2026-12-27** (sessione DB, su richiesta di Tid): verifica in sola lettura di ciò che esiste per il negozio e
sei decisioni di Tid (D-N1 … D-N6), al §10. La prima metà di D-M6 è chiusa da D-N1. Lo stesso giorno Tid conferma
la lettura di D-N1, decide come nasce l'ordine dal carrello (§10.4-bis), precisa D-N4 (l'ordine nato dal carrello nasce **confermato**, non in bozza) e porta la
logica di D-N5 anche su D-N2 (§10.4). Le decisioni del negozio sono tutte prese.

⭐ **2026-12-26** (sessione BE/FE, su richiesta di Tid): l'analisi è riletta contro il repo e **ripulita di ciò che è
chiuso**. Tid conferma che la guida multi-face è sul modello nuovo: la sua riscrittura non è più un passo. Le righe
dei passi fatti, la cronaca della testata, il censimento del costruito (§5) e i conteggi dei file sono tolti: stanno
nella storia di questo file (`git log`) e nei brief archiviati qui sotto.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | Il collaudo a video dell'area clienti: la porta, l'invito, l'ingresso «per chi», l'iscrizione da sé (§5-bis del copione), il secondo fattore di chi entra per un'azienda (§4-bis). Al 2026-12-26 è **da eseguire** | [copione](collaudo-in-app-accessi-clienti-invito-e-porta.md) | — |
| 2 | team BE/FE | **D-M9 (b)**, il secondo fattore *proposto con forza* al privato che entra con email e password: non costruito e non ancora in un brief | §7 | — |
| 3 | sessione DB | La doc manuale ancora ferma alle due vesti (classe C: si corregge quando il lavoro tocca l'oggetto): l'elenco al §5.2 | §5.2 | — |
| 4 | Tid | **Il negozio**: il via al primo lotto (§10.5). Le decisioni sono prese | §10 | — |
| 5 | sessione DB, poi team BE/FE | Il primo lotto del negozio: il catalogo in sola lettura col prezzo del cliente | §10.5 | 4, e il via di Tid |
| 6 | Tid | **D-M6, seconda metà**: a che cosa si lega la ricevuta. Con lei si decide che cosa diventano la porta `/api/v1/shop/token/` e il guard della ricevuta | §7 | le ricevute, fuori dal pilota |
| 7 | chi chiude | Archiviazione in `work-done/` | — | 1 … 6 |

**Decisioni aperte di Tid:** la seconda metà di D-M6 (§7).
**Da committare:** la revisione del 2026-12-27: questa pagina, `sviluppo-multi-face-da-completare.md`, la guida
`gestione-ordini.md` e la voce dell'area clienti in `.codex/PROJECT_CONTEXT.md`.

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
  - [ ] Il negozio come funzione dell'area clienti: verificato e deciso nelle linee il 2026-12-27 (§10), da costruire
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
> - [sviluppo-multi-face-da-completare](sviluppo-multi-face-da-completare.md): le API di dominio e la RLS del
>   fornitore restano lì; il suo §3.6 (la registrazione da sé) rimanda qui per il modello;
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
- `shop/manual/ricevute.md`, `shop/manual/trgfn_ricevute_guard_ba_canale.md`: si riscrivono con D-M6.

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
| D-M6 | Il negozio lo vedono tutti i clienti dell'area, o solo quelli abilitati? E la ricevuta a che cosa si lega, se non a un conto del canale shop? | 🟡 **Tid, 2026-12-27, la prima metà: lo vedono tutti i clienti che si iscrivono** (D-N1, §10.2). ⏳ La seconda, la ricevuta, resta aperta: le ricevute sono fuori dal pilota |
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
  resto del negozio non ne dipende (§10).
- **Le tabelle senza RLS** che il negozio leggerebbe (§10.3, S-4): finché non c'è una rotta, difende il permesso.

## 10. Il negozio del pilota — verifica e decisioni del 2026-12-27

> **Chi scrive:** sessione DB, 2026-12-27, su richiesta di Tid. **Che cos'è:** la verifica in sola lettura di ciò
> che esiste per un negozio dentro l'area clienti, e le decisioni che Tid ha preso leggendola. Niente è costruito.
> **Il caso che l'ha mossa:** un'azienda che tiene il proprio gestionale e fornisce estrazioni Excel di articoli,
> clienti e listini. Il percorso: import, catalogo col prezzo del cliente, carrello, ordine, esportazione Excel.
> Fuori perimetro: pagamento online, ricevute, resi, multilingua.
> **Come è stata fatta:** documenti e codice letti, e sole `SELECT` sul catalogo di PostgreSQL di `dbdev`
> (`pg_class`, `pg_policy`, `pg_proc`, `pg_index`). Sono letture della **struttura**, non conteggi.

### 10.1 Che cosa c'è e che cosa manca

| Passo | Stato | Che cosa dice il software |
| --- | --- | --- |
| Import di articoli, clienti, listini | manca | nessuna tabella di appoggio e nessun verbo di caricamento; nel backend `openpyxl` serve al solo export delle liste |
| Catalogo per il cliente | manca | le rotte di `catalogo` sono dell'operatore; `portale/` e `shop/` hanno la sola attivazione, e nessuna view usa `PortaleAPIView` o `ShopAPIView` |
| Prezzo del cliente | manca | il resolver c'è, ma un cliente non lo può usare (§10.3, S-1) |
| Carrello | manca | nessuna tabella |
| Ordine dall'area clienti | manca | il cliente legge i suoi ordini e non ne può scrivere (§10.3, S-2) |
| Conferma dell'operatore | c'è | `DRAFT → CONFERMATO` da «Emetti», con l'azione `emetti_ordine` |
| Esportazione Excel | c'è | l'export delle liste configurabili, ordini compresi. Non verificato se la forma basta al gestionale di origine |
| Isolamento del cliente | c'è, dove c'è una policy | ordini e satelliti, fatture, billing account, clienti, contatti, indirizzi, `shop.ricevute`: RLS accesa, ramo `CLIENTE` in sola lettura. I test: `rls/test-rls-cliente-perimetro-ordini-v1`, `rls/test-rls-cliente-perimetro-azienda-v1`, `rls/test-rls-clienti` (casi 8-11), `rls/test-rls-ordini-multipolicy`, `rls/test-rls-figli-del-ruolo-v1` |
| Il cliente «da completare» | c'è | `anagrafiche.soggetti.da_verificare`: ferma la fattura e la ricevuta, non l'ordine |

### 10.2 Le decisioni di Tid — 2026-12-27

| # | Domanda | Decisione |
| --- | --- | --- |
| D-N1 | Chi vede il negozio (la prima metà di D-M6) | **Tutti i clienti che hanno un accesso all'area**, iscritti da sé o invitati da un operatore: nessuna abilitazione a parte |
| D-N2 | Dove sta «vendibile» | **In una tabella per azienda**, non sull'articolo e non nel listino, **con la logica di D-N5**: la riga senza azienda vale per tutte, quella con l'azienda vale per quella. L'articolo resta comune a tutte le aziende |
| D-N3 | Il prezzo che manca | L'articolo **si vede**, e il cliente può **chiedere il prezzo**. Non è ordinabile finché il prezzo non gli è mostrato |
| D-N4 | Carrello e ordine | Il carrello sta **fuori dagli ordini, in una tabella sua**. Quando il cliente lo conferma nasce l'ordine, **già confermato**: non è mai una bozza. Confermare il carrello è confermare l'ordine, e nessun operatore lo approva |
| D-N5 | La chiave dell'import | Una **tabella** che lega il codice del gestionale di origine alla riga di ZeroErp, con l'azienda facoltativa: senza azienda la riga vale per tutte, con l'azienda vale per quella. La riga senza azienda è il ripiego |
| D-N6 | Il cliente da completare | **Può ordinare.** Si fermano l'invio della merce e la fattura, finché un operatore non lo verifica |

Che cosa revocano o completano:

- D-N1 chiude la prima metà di **D-M6**. La seconda (a che cosa si lega la ricevuta) resta aperta: le ricevute
  sono fuori dal perimetro del pilota.
- D-N2 chiude la 3.1 di [sviluppo-multi-face-da-completare](sviluppo-multi-face-da-completare.md) §3 nella parte
  sul catalogo. Il nome `vendibile_shop` che quel documento usa non esiste nel database né nel codice.
- D-N6 **estende** la regola del [soggetto da verificare](../../dbzero/anagrafiche/_soggetto-da-verificare.md),
  che oggi dice «l'ordine si accetta, si ferma solo il documento fiscale»: si aggiunge l'uscita della merce.
  È un cambio di modello, deciso qui. La nota si aggiorna quando il freno è costruito.

- D-N4 **revoca il passo «confermata da un operatore»** della richiesta di partenza, e apre una seconda strada
  d'emissione dell'ordine. La [guida del modello](../../guide/modello-documento-di-vendita.md) dice che un
  documento «si emette solo da Emetti»: è un cambio di modello, deciso qui, e la guida si aggiorna quando il
  verbo è costruito.

Le tre letture mie sono chiuse da Tid lo stesso giorno (§10.4).

### 10.3 I problemi che sono del software

Ciascuno è letto dalla struttura: vale finché la struttura non cambia, qualunque dato ci sia.

| # | Classe | Il problema | Dove si legge | Che cosa chiede |
| --- | --- | --- | --- | --- |
| S-1 | B | **Un cliente non può avere un prezzo.** Il resolver gira coi diritti di chi chiama, e listini, versioni, righe, matrice categoria-listino e contratti hanno la sola policy dell'operatore: chiamato da una veste `CLIENTE` non trova nessun listino | `vendite.fn_resolve_prezzo_listino_v2_esito` (`SECURITY INVOKER`); `rls_listini_ef_whitelist` e le sue sorelle | una porta di lettura del prezzo che ricava il conto **dalla veste**. ⛔ Mai un conto passato dalla richiesta: sarebbe il prezzo di un altro cliente a chi lo chiede (classe A) |
| S-2 | B | **Un cliente non può scrivere un ordine.** Le sue policy su `vendite.ordini` e sulle righe sono `FOR SELECT`, e gli ordini li creano solo lo smistamento del preventivo e la conversione dell'offerta | `rls_ordini_cliente_ownership`; `vendite.fn_push_preventivo_a_ordine`, `vendite.fn_genera_ordine_da_offerta` | ✅ **Tid, 2026-12-27**: il cliente fa nascere un ordine **solo dal carrello**, con un verbo solo (§10.4-bis). Le tabelle degli ordini restano in sola lettura per lui: nessuna policy di scrittura |
| S-3 | B | **L'ordine non può nascere accettato.** Ogni testata nasce nello stato iniziale, e chi la vuole più avanti la porta avanti coi passaggi della matrice nella stessa transazione. Il passaggio a `CONFERMATO` chiede l'azione `emetti_ordine`, che un cliente non ha | `script.trgfn_doc_stato_iniziale`; `config.transizioni_stati_ordini` | ✅ **Tid, 2026-12-27**: lo stesso verbo crea la bozza, copia le righe e la porta a `CONFERMATO` **nella stessa transazione** (§10.4-bis). L'eccezione sta sul **permesso** del passaggio, non sullo stato di nascita |
| S-4 | A | **Tabelle senza RLS che l'area clienti leggerebbe**: `anagrafiche.soggetti`, tutto `catalogo`, `vendite.promo_articoli`, `anagrafiche.categorie_clienti`. Oggi il cliente è fermato solo dal permesso dell'API, che gli chiude ogni rotta di dominio. Una rotta del negozio che leggesse `soggetti` senza filtro mostrerebbe i dati fiscali degli altri clienti | `pg_class.relrowsecurity` falso sulle quattro | le rotte del negozio non leggono `soggetti`; per il catalogo decide D-N2 (la tabella per azienda è il filtro) |
| S-5 | B | **Il cliente da verificare riceve la merce.** Il segno lo leggono l'emissione della fattura, la nascita della ricevuta e il cruscotto della competenza. Nessun verbo della bolla lo legge | i lettori di `da_verificare` in `pg_proc`: `script.fn_check_fattura_emettibile`, `shop.trgfn_ricevute_guard_soggetto_da_verificare`, `vendite.vw_dash_competenza_gruppi` | un freno sull'uscita della merce (D-N6), sulla stessa sede del freno della fattura |
| S-6 | B | **L'import non ha una chiave di ricarico.** L'articolo ha il solo `codice`, unico; il cliente ha `codice_cliente_importato`, facoltativo, con un indice **non** unico e nessun lettore; il soggetto è unico per stato e identificativo fiscale | `uq_articoli_codice`, `ix_clienti_cd_importato`, `uq_soggetto_idstato_id_fiscale_univoco` | la tabella di D-N5. Con lei si decide che cosa diventa `codice_cliente_importato` |
| S-7 | C | **L'ordine nasce numerato**, e una bozza scartata lascia un buco nel registro. È la differenza già dichiarata rispetto al modello del documento, dove il numero nasce all'emissione. Col carrello fuori dagli ordini (D-N4) un carrello abbandonato non consuma numeri | `vendite.trgfn_ordini_gen_numero` | niente per il pilota |
| S-8 | C | **I resti dello shop.** La porta `/api/v1/shop/token/` è montata con quattro rotte e non fa entrare nessuno (`RUOLI_SHOP` vuoto); il frontend ne tiene i percorsi fra le costanti. Il guard `shop.trgfn_ricevute_guard_ba_canale` è acceso e pretende un conto del canale `SHOP`; nessuna funzione scrive `shop.ricevute` | `backend/zeroerp_backend/urls.py`, `frontend/src/core/constants.js` | niente per il pilota; si decidono con la seconda metà di D-M6 |

Mancano, senza essere un difetto: la tabella del carrello, la tabella «vendibile per azienda», la richiesta del
prezzo dal cliente. Per quest'ultima c'è un vicino da guardare prima di progettare, la richiesta e l'approvazione
di un prezzo fra operatori ([gestione-listini](../../guide/gestione-listini.md) §6.2): non verificato se si adatta.

### 10.4 Le tre letture, confermate

1. **D-N1, «che si iscrivono».** ✅ **Confermata da Tid, 2026-12-27**: ogni cliente che ha un accesso all'area,
   iscritto da sé o invitato.
2. **D-N4, «già accettato».** ✅ **Precisata da Tid, 2026-12-27**: l'ordine nasce **confermato**, senza
   operatore. Lo stato è `CONFERMATO`: nel vocabolario degli ordini è quello dell'emissione, e uno stato
   «accettato» non c'è. Che cosa ne segue, tutto da costruire:
   - l'ordine confermato **non si modifica** (solo la data di consegna promessa): l'operatore che trova un errore
     lo annulla, con `emetti_ordine`, e non lo corregge;
   - il **PDF** della conferma d'ordine oggi lo produce la rotta «Emetti» del backend: la conferma del carrello
     lo deve produrre allo stesso modo, o l'ordine resta confermato senza stampa;
   - ogni riga arriva col **prezzo risolto**: è la regola di D-N3 (senza prezzo mostrato non si ordina), e il
     verbo la fa valere, non la pagina;
   - il cliente **da verificare** ottiene un ordine confermato (D-N6): il freno sta sulla merce e sulla fattura;
   - il **numero** nasce con l'ordine, come oggi (S-7), e non ci sono bozze scartate a lasciare buchi.
3. **D-N5, a che cosa si applica.** ✅ **Decisa da Tid, 2026-12-27**: la stessa logica vale per la chiave
   dell'import **e** per la tabella «vendibile» di D-N2. Per «vendibile» ne segue una cosa da progettare: se la
   riga senza azienda mette l'articolo in vetrina ovunque, un'azienda che non lo vuole ha bisogno di una riga sua
   che dica **no**. La tabella porta quindi il sì o il no, non la sola presenza della riga, e la riga dell'azienda
   vince su quella generale. Chi può scrivere la riga generale, che decide per tutte le aziende, è da dire nel
   brief del primo lotto.

Non verificato: il resolver **eseguito** da una sessione cliente (S-1 è letto dal testo delle policy); il guard
del perimetro dell'emittente all'inserimento di un ordine sotto una veste cliente; che cosa vede a video un
cliente dopo il login; se la creazione di un cliente si può ripetere senza errore.

### 10.4-bis Il carrello e l'ordine: come si costruisce (Tid, 2026-12-27)

**Deciso.** Il carrello resta una tabella sua. Il cliente lo conferma, e **un verbo solo** fa tutto, in una
transazione: crea la testata dell'ordine in bozza, copia le righe del carrello, porta l'ordine a `CONFERMATO`.
La bozza non la vede nessuno. È l'unica strada con cui un cliente fa nascere un ordine, e chiude S-2 e S-3
insieme.

**L'eccezione è sul permesso, in un punto solo.** Il verbo di stato dell'ordine
(`vendite.fn_cambia_stato_ordine`) chiede oggi due cose che un cliente non ha: l'azione `emetti_ordine` sul
passaggio `DRAFT → CONFERMATO`, e l'ordine nel perimetro dell'operatore (fuori perimetro: `E_ORD_NOT_FOUND`).
Lì si aggiunge la regola del cliente: chi conferma è la veste `CLIENTE`, dal suo carrello, per un conto del suo
perimetro. Ogni altro controllo resta com'è, e l'ordine nato dal carrello li passa tutti: almeno una riga,
aliquote, prezzi autorizzati (`vendite.trgfn_ordini_guard_transizione`).

Due strade scartate, da non riprovare:

- ⛔ **L'ordine che nasce già confermato, come eccezione per il carrello.** La testata nasce prima delle righe:
  nata confermata, il blocco delle righe fuori bozza (`vendite.trgfn_doc_righe_lock_fuori_bozza`) le rifiuta
  tutte, e l'ordine resta confermato e vuoto. In più i controlli della conferma non scattano. L'eccezione andrebbe
  aperta in tre punti comuni a tutti i documenti (la nascita, il blocco delle righe, il guard del passaggio) invece
  che in uno. È il caso che la [guida del modello](../../guide/modello-documento-di-vendita.md) §3 porta per la bolla.
- ⛔ **Il carrello come ordine in bozza, senza tabella nuova.** Ripensato e scartato lo stesso giorno. Oltre ai
  numeri bruciati e alle bozze abbandonate che restano annullate nell'elenco degli ordini: la riga d'ordine
  pretende un prezzo, e l'articolo che aspetta il prezzo non potrebbe stare nel carrello (contro D-N3); il
  prezzo si ferma al giorno in cui la riga entra; il cliente scriverebbe direttamente su testata, righe,
  componenti e indirizzi dell'ordine; l'operatore troverebbe i carrelli fra le sue bozze; un carrello aperto in
  un anno e confermato nel successivo porterebbe il numero del primo.

Che cosa costa la tabella a parte: il riepilogo prima della conferma (prezzi, IVA, componenti dei kit) richiama
le funzioni di prezzo e di IVA per articolo, senza un ordine sotto. Sono chiamabili per riga; non si riscrive
nessuna regola.

### 10.5 Il primo lotto

Il più piccolo che si collauda: **il catalogo in sola lettura col prezzo del cliente**, per un cliente invitato,
coi dati caricati a mano.

- DB: la tabella «vendibile», per azienda e col ripiego generale (D-N2, §10.4 punto 3), e la porta di lettura del prezzo (S-1), col suo pgTAP a due
  clienti che hanno prezzi diversi sullo stesso articolo;
- BE: una rotta di catalogo sotto `PortaleAPIView`, la prima che usa quella base;
- FE: una pagina.

Poi, in quest'ordine: l'import con la sua tabella (D-N5, S-6); il carrello e il verbo dell'ordine (D-N4, S-2,
S-3); il freno sulla merce (D-N6, S-5); la richiesta del prezzo (D-N3).

**Guide verificate** (2026-12-27):

| Guida / nota | Esito |
| --- | --- |
| [architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md) §5, §6, §7, §12 | coerente: dice che le API di dominio di portale e shop non ci sono |
| [gestione-ordini](../../guide/gestione-ordini.md) | **guida indietro**, corretta in questo giro: il §4.2 diceva che «Emetti» produce il numero, mentre l'ordine nasce numerato (§1, §6.3) |
| [gestione-listini](../../guide/gestione-listini.md) §3, §10 | coerente: il resolver vi è descritto per l'operatore |
| [`_soggetto-da-verificare`](../../dbzero/anagrafiche/_soggetto-da-verificare.md) | **D-N6 la estende**: cambio di modello deciso da Tid, la nota si aggiorna col freno |

Le altre guide che nominano gli oggetti del negozio (`scripts/guide_coinvolte.py` ne restituisce ventisei) si
leggono all'apertura di ciascun lotto.


---
{% include-markdown "signature-core.md" %}
