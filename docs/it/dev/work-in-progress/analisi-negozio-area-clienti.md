# Analisi del modello — Il negozio dell'area clienti: catalogo col prezzo del cliente, carrello, ordine, import

## ⏭️ Chi riparte — aggiornato al 2026-12-27

**Riparte: Tid, col via al primo lotto (riga 1).** Il negozio è verificato e deciso nelle linee, non costruito:
nessun team ha un giro aperto. Le sei decisioni del negozio (D-N1 … D-N6) sono prese; restano aperte le due
sull'import (D-N7, D-N8, §7), che non fermano il primo lotto.

⭐ **2026-12-27** (sessione DB, su decisione di Tid): questa analisi è **scorporata** dal §10 di
[analisi-modello-area-clienti](analisi-modello-area-clienti.md), che resta l'analisi degli accessi. Il testo
delle decisioni e dei problemi è quello di là, cambiano solo i numeri delle sezioni (la tavola in fondo alla
testata). Nello stesso giro entrano i tre documenti di aprile sull'import, che l'analisi non citava (§7).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | Il via al primo lotto: il catalogo in sola lettura col prezzo del cliente | §6 | — |
| 2 | sessione DB, poi team BE/FE | Il primo lotto: la tabella «vendibile», la porta di lettura del prezzo, una rotta, una pagina | §6 | 1 |
| 3 | Tid | **D-N7** e **D-N8**: la chiave dell'import è una sola per tutti i flussi? L'import passa da anteprima e conferma? | §7 | — (prima del lotto dell'import) |
| 4 | sessione DB, poi team BE/FE | L'import con la sua tabella (D-N5, S-6) | §6 | 2, 3 |
| 5 | sessione DB, poi team BE/FE | Il carrello e il verbo dell'ordine (D-N4, S-2, S-3) | §5 | 4 |
| 6 | sessione DB, poi team BE/FE | Il freno sulla merce per il cliente da verificare (D-N6, S-5) | §3 | 5 |
| 7 | sessione DB, poi team BE/FE | La richiesta del prezzo dal cliente (D-N3) | §3 | 6 |
| 8 | chi chiude | Le due guide che le decisioni cambiano (§2), il collaudo a video, l'archiviazione in `work-done/` | §0, fase 6 | 2 … 7 |

**Decisioni aperte di Tid:** D-N7 e D-N8 (§7). La seconda metà di D-M6 (a che cosa si lega la ricevuta) resta in
[analisi-modello-area-clienti](analisi-modello-area-clienti.md) §7: le ricevute sono fuori dal pilota e non
fermano nessun lotto di qui.
**Da committare:** lo scorporo del 2026-12-27: questa pagina, `analisi-modello-area-clienti.md`,
`sviluppo-multi-face-da-completare.md`, `sviluppo-listini-da-flussi.md`, `listini-fornitori.md`,
`integrazione-con-sistemi-esterni.md`, `registro-residui-aperti.md`, `mappa-concentrica.md` e la voce dell'area
clienti in `.codex/PROJECT_CONTEXT.md`.

**Il posto nell'ordine degli sviluppi** (Tid, 2026-12-27): il negozio è il **passo 2** della
[roadmap](a-roadmap-2026.md), dopo il primo blocco della gestione operativa. Passa davanti se il pilota ha
un cliente che aspetta; il lotto DB della fase 1 può partire durante il collaudo a video delle pratiche.

## 0. Il piano da percorrere

- **Fase 0 — Il modello** (Tid)
  - [x] Le sei decisioni del negozio, D-N1 … D-N6, e le tre letture confermate — 2026-12-27 (§2, §4, §5)
  - [ ] D-N7 e D-N8, sull'import (§7)
- **Fase 1 — Il primo lotto: il catalogo col prezzo del cliente** (§6)
  - [ ] DB: la tabella «vendibile» e la porta di lettura del prezzo, col pgTAP a due clienti
  - [ ] BE: una rotta di catalogo sotto `PortaleAPIView`
  - [ ] FE: una pagina. Gli schermi e il piano del frontend: [brief-fe-negozio-interfaccia](brief-fe-negozio-interfaccia.md)
- **Fase 2 — L'import** (D-N5, S-6; aspetta D-N7 e D-N8)
  - [ ] La tabella della chiave e il caricamento di articoli, clienti e listini
- **Fase 3 — Il carrello e l'ordine** (D-N4, S-2, S-3; §5)
  - [ ] La tabella del carrello e il verbo unico che fa nascere l'ordine confermato
  - [ ] Il PDF della conferma d'ordine dalla conferma del carrello
- **Fase 4 — Il freno sulla merce** (D-N6, S-5)
  - [ ] Il freno sull'uscita della merce per il cliente da verificare
- **Fase 5 — La richiesta del prezzo** (D-N3)
  - [ ] L'articolo senza prezzo si vede, e il cliente chiede il prezzo
- **Fase 6 — Doc e collaudo**
  - [ ] La [guida del modello](../../guide/modello-documento-di-vendita.md) con la seconda strada d'emissione
    dell'ordine, quando il verbo è costruito (§2)
  - [ ] La nota del [soggetto da verificare](../../dbzero/anagrafiche/_soggetto-da-verificare.md) con l'uscita
    della merce, quando il freno è costruito (§2)
  - [ ] Il collaudo a video
  - [ ] Archiviazione in `work-done/`

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-27, su richiesta di Tid. **A chi:** Tid; poi la sessione DB
> e il team BE/FE.
> **Che cos'è:** la verifica in sola lettura di ciò che esiste per un negozio dentro l'area clienti, e le
> decisioni che Tid ha preso leggendola. Niente è costruito.
> **Origine:** il §10 di [analisi-modello-area-clienti](analisi-modello-area-clienti.md), scritto il 2026-12-27 e
> scorporato lo stesso giorno. Di là restano il modello degli accessi (una porta, la veste, l'iscrizione, il
> documento scelto all'ordine) e D-M6, di cui D-N1 chiude la prima metà.
> **Il caso che l'ha mossa:** un'azienda che tiene il proprio gestionale e fornisce estrazioni Excel di articoli,
> clienti e listini. Il percorso: import, catalogo col prezzo del cliente, carrello, ordine, esportazione Excel.
> Fuori perimetro: pagamento online, ricevute, resi, multilingua.
> **Come è stata fatta:** documenti e codice letti, e sole `SELECT` sul catalogo di PostgreSQL di `dbdev`
> (`pg_class`, `pg_policy`, `pg_proc`, `pg_index`). Sono letture della **struttura**, non conteggi.
> **Brief vicini verificati:**
>
> - [analisi-modello-area-clienti](analisi-modello-area-clienti.md): la madre. Tiene gli accessi e la seconda
>   metà di D-M6; del negozio non tiene più niente, e rimanda qui;
> - [sviluppo-multi-face-da-completare](sviluppo-multi-face-da-completare.md): le API di dominio del portale e la
>   RLS del fornitore restano lì; per il negozio (§2.4, §3.1, §4) rimanda qui;
> - [sviluppo-listini-da-flussi](sviluppo-listini-da-flussi.md), [listini-fornitori](listini-fornitori.md),
>   [integrazione-con-sistemi-esterni](integrazione-con-sistemi-esterni.md): tre analisi di aprile sull'import da
>   file esterni, nessuna costruita. Toccano D-N5 e l'import: l'esito di ciascuna e le due decisioni che ne
>   escono al §7.
>
> **Guide verificate:** gli esiti al §8.

**I numeri delle sezioni, prima e dopo lo scorporo.** Chi arriva da un rimando al §10 dell'analisi madre:

| Di là | Qui |
| --- | --- |
| §10.1 | §1 |
| §10.2 | §2 |
| §10.3 | §3 |
| §10.4 | §4 |
| §10.4-bis | §5 |
| §10.5 | §6, e le guide al §8 |

---

## 1. Che cosa c'è e che cosa manca

| Passo | Stato | Che cosa dice il software |
| --- | --- | --- |
| Import di articoli, clienti, listini | manca | nessuna tabella di appoggio e nessun verbo di caricamento; nel backend `openpyxl` serve al solo export delle liste |
| Catalogo per il cliente | manca | le rotte di `catalogo` sono dell'operatore; `portale/` e `shop/` hanno la sola attivazione, e nessuna view usa `PortaleAPIView` o `ShopAPIView` |
| Prezzo del cliente | manca | il resolver c'è, ma un cliente non lo può usare (§3, S-1) |
| Carrello | manca | nessuna tabella |
| Ordine dall'area clienti | manca | il cliente legge i suoi ordini e non ne può scrivere (§3, S-2) |
| Conferma dell'operatore | c'è | `DRAFT → CONFERMATO` da «Emetti», con l'azione `emetti_ordine` |
| Esportazione Excel | c'è | l'export delle liste configurabili, ordini compresi. Non verificato se la forma basta al gestionale di origine |
| Isolamento del cliente | c'è, dove c'è una policy | ordini e satelliti, fatture, billing account, clienti, contatti, indirizzi, `shop.ricevute`: RLS accesa, ramo `CLIENTE` in sola lettura. I test: `rls/test-rls-cliente-perimetro-ordini-v1`, `rls/test-rls-cliente-perimetro-azienda-v1`, `rls/test-rls-clienti` (casi 8-11), `rls/test-rls-ordini-multipolicy`, `rls/test-rls-figli-del-ruolo-v1` |
| Il cliente «da completare» | c'è | `anagrafiche.soggetti.da_verificare`: ferma la fattura e la ricevuta, non l'ordine |

## 2. Le decisioni di Tid — 2026-12-27

| # | Domanda | Decisione |
| --- | --- | --- |
| D-N1 | Chi vede il negozio (la prima metà di D-M6) | **Tutti i clienti che hanno un accesso all'area**, iscritti da sé o invitati da un operatore: nessuna abilitazione a parte |
| D-N2 | Dove sta «vendibile» | **In una tabella per azienda**, non sull'articolo e non nel listino, **con la logica di D-N5**: la riga senza azienda vale per tutte, quella con l'azienda vale per quella. L'articolo resta comune a tutte le aziende |
| D-N3 | Il prezzo che manca | L'articolo **si vede**, e il cliente può **chiedere il prezzo**. Non è ordinabile finché il prezzo non gli è mostrato |
| D-N4 | Carrello e ordine | Il carrello sta **fuori dagli ordini, in una tabella sua**. Quando il cliente lo conferma nasce l'ordine, **già confermato**: non è mai una bozza. Confermare il carrello è confermare l'ordine, e nessun operatore lo approva |
| D-N5 | La chiave dell'import | Una **tabella** che lega il codice del gestionale di origine alla riga di ZeroErp, con l'azienda facoltativa: senza azienda la riga vale per tutte, con l'azienda vale per quella. La riga senza azienda è il ripiego |
| D-N6 | Il cliente da completare | **Può ordinare.** Si fermano l'invio della merce e la fattura, finché un operatore non lo verifica |

Che cosa revocano o completano:

- D-N1 chiude la prima metà di **D-M6**, che sta in
  [analisi-modello-area-clienti](analisi-modello-area-clienti.md) §7. La seconda (a che cosa si lega la ricevuta) resta aperta: le ricevute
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

Le tre letture mie sono chiuse da Tid lo stesso giorno (§4).

## 3. I problemi che sono del software

Ciascuno è letto dalla struttura: vale finché la struttura non cambia, qualunque dato ci sia.

| # | Classe | Il problema | Dove si legge | Che cosa chiede |
| --- | --- | --- | --- | --- |
| S-1 | B | **Un cliente non può avere un prezzo.** Il resolver gira coi diritti di chi chiama, e listini, versioni, righe, matrice categoria-listino e contratti hanno la sola policy dell'operatore: chiamato da una veste `CLIENTE` non trova nessun listino | `vendite.fn_resolve_prezzo_listino_v2_esito` (`SECURITY INVOKER`); `rls_listini_ef_whitelist` e le sue sorelle | una porta di lettura del prezzo che ricava il conto **dalla veste**. ⛔ Mai un conto passato dalla richiesta: sarebbe il prezzo di un altro cliente a chi lo chiede (classe A) |
| S-2 | B | **Un cliente non può scrivere un ordine.** Le sue policy su `vendite.ordini` e sulle righe sono `FOR SELECT`, e gli ordini li creano solo lo smistamento del preventivo e la conversione dell'offerta | `rls_ordini_cliente_ownership`; `vendite.fn_push_preventivo_a_ordine`, `vendite.fn_genera_ordine_da_offerta` | ✅ **Tid, 2026-12-27**: il cliente fa nascere un ordine **solo dal carrello**, con un verbo solo (§5). Le tabelle degli ordini restano in sola lettura per lui: nessuna policy di scrittura |
| S-3 | B | **L'ordine non può nascere accettato.** Ogni testata nasce nello stato iniziale, e chi la vuole più avanti la porta avanti coi passaggi della matrice nella stessa transazione. Il passaggio a `CONFERMATO` chiede l'azione `emetti_ordine`, che un cliente non ha | `script.trgfn_doc_stato_iniziale`; `config.transizioni_stati_ordini` | ✅ **Tid, 2026-12-27**: lo stesso verbo crea la bozza, copia le righe e la porta a `CONFERMATO` **nella stessa transazione** (§5). L'eccezione sta sul **permesso** del passaggio, non sullo stato di nascita |
| S-4 | A | **Tabelle senza RLS che l'area clienti leggerebbe**: `anagrafiche.soggetti`, tutto `catalogo`, `vendite.promo_articoli`, `anagrafiche.categorie_clienti`. Oggi il cliente è fermato solo dal permesso dell'API, che gli chiude ogni rotta di dominio. Una rotta del negozio che leggesse `soggetti` senza filtro mostrerebbe i dati fiscali degli altri clienti | `pg_class.relrowsecurity` falso sulle quattro | le rotte del negozio non leggono `soggetti`; per il catalogo decide D-N2 (la tabella per azienda è il filtro) |
| S-5 | B | **Il cliente da verificare riceve la merce.** Il segno lo leggono l'emissione della fattura, la nascita della ricevuta e il cruscotto della competenza. Nessun verbo della bolla lo legge | i lettori di `da_verificare` in `pg_proc`: `script.fn_check_fattura_emettibile`, `shop.trgfn_ricevute_guard_soggetto_da_verificare`, `vendite.vw_dash_competenza_gruppi` | un freno sull'uscita della merce (D-N6), sulla stessa sede del freno della fattura |
| S-6 | B | **L'import non ha una chiave di ricarico.** L'articolo ha il solo `codice`, unico; il cliente ha `codice_cliente_importato`, facoltativo, con un indice **non** unico e nessun lettore; il soggetto è unico per stato e identificativo fiscale | `uq_articoli_codice`, `ix_clienti_cd_importato`, `uq_soggetto_idstato_id_fiscale_univoco` | la tabella di D-N5. Con lei si decide che cosa diventa `codice_cliente_importato` |
| S-7 | C | **L'ordine nasce numerato**, e una bozza scartata lascia un buco nel registro. È la differenza già dichiarata rispetto al modello del documento, dove il numero nasce all'emissione. Col carrello fuori dagli ordini (D-N4) un carrello abbandonato non consuma numeri | `vendite.trgfn_ordini_gen_numero` | niente per il pilota |
| S-8 | C | **I resti dello shop.** La porta `/api/v1/shop/token/` è montata con quattro rotte e non fa entrare nessuno (`RUOLI_SHOP` vuoto); il frontend ne tiene i percorsi fra le costanti. Il guard `shop.trgfn_ricevute_guard_ba_canale` è acceso e pretende un conto del canale `SHOP`; nessuna funzione scrive `shop.ricevute` | `backend/zeroerp_backend/urls.py`, `frontend/src/core/constants.js` | niente per il pilota; si decidono con la seconda metà di D-M6 |

Mancano, senza essere un difetto: la tabella del carrello, la tabella «vendibile per azienda», la richiesta del
prezzo dal cliente. Per quest'ultima c'è un vicino da guardare prima di progettare, la richiesta e l'approvazione
di un prezzo fra operatori ([gestione-listini](../../guide/gestione-listini.md) §6.2): non verificato se si adatta.

## 4. Le tre letture, confermate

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

## 5. Il carrello e l'ordine: come si costruisce (Tid, 2026-12-27)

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

## 6. Il primo lotto

Il più piccolo che si collauda: **il catalogo in sola lettura col prezzo del cliente**, per un cliente invitato,
coi dati caricati a mano.

- DB: la tabella «vendibile», per azienda e col ripiego generale (D-N2, §4 punto 3), e la porta di lettura del prezzo (S-1), col suo pgTAP a due
  clienti che hanno prezzi diversi sullo stesso articolo;
- BE: una rotta di catalogo sotto `PortaleAPIView`, la prima che usa quella base;
- FE: una pagina.

Poi, in quest'ordine: l'import con la sua tabella (D-N5, S-6), dopo D-N7 e D-N8 (§7); il carrello e il verbo dell'ordine (D-N4, S-2,
S-3); il freno sulla merce (D-N6, S-5); la richiesta del prezzo (D-N3).

## 7. L'import: i documenti vicini, e le due decisioni aperte

Tre analisi di aprile parlano dell'import da file esterni. Nessuna è costruita: nel database non c'è lo schema
`import`, né una tabella di codici esterni, né una tabella di appoggio (letto dalla doc del DB il 2026-12-27).
Le decisioni del negozio sono successive, e dove si toccano vincono loro.

| Documento | Che cosa dice | Esito |
| --- | --- | --- |
| [sviluppo-listini-da-flussi](sviluppo-listini-da-flussi.md) (2026-04-15) | L'import di listini, articoli e promo dai fornitori: uno schema `import` con il flusso (il file, col suo hash) e le sue righe; ogni riga porta la **chiave esterna** del fornitore; il percorso è caricamento → anteprima → conferma → applicazione. Lascia aperto come dalla chiave esterna si arriva alla riga interna (§5) | **vicino, non contraddetto**: D-N5 risponde proprio alla domanda che lascia aperta, ma per un'altra origine (il gestionale del cliente, non il fornitore). Se la risposta è una sola per le due origini è **D-N7**; se il percorso con anteprima vale anche qui è **D-N8** |
| [listini-fornitori](listini-fornitori.md) (aprile 2026) | La mappatura fra il codice dell'articolo del fornitore e l'articolo interno, con una tabella di appoggio per l'import | **vicino**: è la stessa idea di D-N5 (un codice di fuori che porta a una riga di dentro), scritta per il fornitore. Entra in **D-N7** |
| [integrazione-con-sistemi-esterni](integrazione-con-sistemi-esterni.md) (2026-04-17) | Quando un dato che arriva da fuori passa da un'area di appoggio con revisione, e quando scrive diretto: quattro domande (mittente certo, schema rigido, codici già noti, validazione umana) | **coerente con D-N4**: gli scenari 1 e 3 dicono che l'ordine di un cliente identificato, su catalogo chiuso, nasce confermato. La nota dello scenario 3 sull'approvazione sopra una soglia è **superata** da D-N4 (nessun operatore approva). Per l'import è il criterio di **D-N8** |

### Le due decisioni aperte

| # | Domanda | Le strade | Proposta della sessione DB |
| --- | --- | --- | --- |
| D-N7 | **La chiave dell'import è una sola per tutte le origini?** D-N5 lega il codice del gestionale di origine alla riga di ZeroErp, con l'azienda facoltativa. I due documenti di aprile hanno ciascuno una forma sua per il codice del fornitore | (a) una tabella sola: l'origine (il gestionale del cliente, un fornitore) è un dato della riga, e i flussi dei fornitori la useranno quando partono; (b) la tabella di D-N5 nasce per il negozio, e i flussi dei fornitori tengono la loro | **(a)**: è la stessa regola, e scritta due volte andrebbe tenuta allineata in due posti. Costa pensare ora la colonna dell'origine. ⚠️ Non verificato: se la tabella va scritta con la grammatica della [sorgente polimorfa](../../guide/sorgente-polimorfa.md), come chiede la nota del 2026-11-08 in `sviluppo-listini-da-flussi` §2.3. Si legge all'apertura del lotto |
| D-N8 | **L'import passa da anteprima e conferma?** Il §1 registra che una tabella di appoggio non c'è; il §6 prevede la sola tabella della chiave | (a) caricamento → anteprima → conferma → applicazione, come `sviluppo-listini-da-flussi` §4: il file non tocca le tabelle finché un operatore non conferma; (b) scrittura diretta, ripetibile grazie alla chiave di D-N5 | **(a)**: delle quattro domande di `integrazione-con-sistemi-esterni`, un'estrazione Excel non ha uno schema rigido, e al primo carico i suoi codici non sono ancora noti. ⚠️ È più lavoro di (b), e sposta in avanti il lotto dell'import |

Qualunque sia la risposta, i tre documenti di aprile si aggiornano nello stesso giro in cui Tid decide.

## 8. Le guide

Verificate il 2026-12-27.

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
