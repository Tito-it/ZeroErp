# Analisi del modello — Il negozio dell'area clienti: catalogo col prezzo del cliente, carrello, ordine, import

## ⏭️ Chi riparte — aggiornato al 2026-12-27

**Riparte: dal piano di sviluppo, [brief-negozio-area-clienti](brief-negozio-area-clienti.md).** Le decisioni D-N1 … D-N17 sono prese, e il lavoro si segue di là: chi
riparte, l'ordine dei giri e le decisioni Q-1 … Q-6 sui dettagli (§7 di là). Questa pagina resta il modello: decisioni, problemi, strade
scartate.

⭐ **2026-12-27, il riscontro col brief dell'interfaccia** (sessione DB, su richiesta di Tid): al §10. Le cinque
richieste di [brief-fe-negozio-interfaccia](brief-fe-negozio-interfaccia.md) §5.1 hanno una risposta, l'analisi
guadagna quattro punti che le mancavano (S-9, S-10, la consegna, l'articolo «usato») e Tid decide D-N14 …
D-N17.

⭐ **2026-12-27, la rilettura critica** (sessione DB, su richiesta di Tid): al §9. Tid decide D-N7 (una tabella
sola per i codici esterni), D-N10 (l'ordine del cliente da verificare non esce nell'esportazione) e D-N11 (il
canale dell'ordine nato dal carrello è `SHOP`), e **scarta** che il cliente scelga il conto con cui compra. Al
suo posto, **D-N9**: il conto lo trova il sistema dall'utility, e se le utility sono più d'una si seleziona
l'utility (precisato lo stesso giorno: si seleziona il cliente, §9.1). L'esportazione entra nel piano.

⭐ **2026-12-27** (sessione DB, su decisione di Tid): questa analisi è **scorporata** dal §10 di
[analisi-modello-area-clienti](analisi-modello-area-clienti.md), che resta l'analisi degli accessi. Il testo
delle decisioni e dei problemi è quello di là, cambiano solo i numeri delle sezioni (la tavola in fondo alla
testata). Nello stesso giro entrano i tre documenti di aprile sull'import, che l'analisi non citava (§7).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | tutti | Lo sviluppo, in due giri DB e due BE/FE | [brief-negozio-area-clienti](brief-negozio-area-clienti.md) | — |
| 2 | chi chiude | L'archiviazione, insieme al brief | [brief-negozio-area-clienti](brief-negozio-area-clienti.md) §8 | 1 |

**Decisioni aperte di Tid:** nessuna per il negozio. La seconda metà di D-M6 (a che cosa si lega la ricevuta) resta in
[analisi-modello-area-clienti](analisi-modello-area-clienti.md) §7: le ricevute sono fuori dal pilota e non
fermano nessun lotto di qui.
**Da committare:** il riscontro del 2026-12-27: questa pagina, `brief-fe-negozio-interfaccia.md` e la voce del
negozio in `.codex/PROJECT_CONTEXT.md`.

**Il posto nell'ordine degli sviluppi** (Tid, 2026-12-27): il negozio è il **passo 2** della
[roadmap](a-roadmap-2026.md), dopo il primo blocco della gestione operativa. Passa davanti se il pilota ha
un cliente che aspetta; il lotto DB della fase 1 può partire durante il collaudo a video delle pratiche.

## 0. Il piano da percorrere

> ⚠️ **Superato il 2026-12-27** da [brief-negozio-area-clienti](brief-negozio-area-clienti.md), che unisce le fasi in due giri: si spunta di là. Qui resta l'elenco
> dei pezzi, per confronto.

- **Fase 0 — Il modello** (Tid)
  - [x] Le sei decisioni del negozio, D-N1 … D-N6, e le tre letture confermate — 2026-12-27 (§2, §4, §5)
  - [x] D-N7, D-N8, D-N9, D-N10, D-N11, e il «no» al cliente che sceglie il conto — 2026-12-27 (§2, §7, §9)
  - [x] D-N12, il prezzo del gestionale di origine, e D-N13, la risposta alla richiesta del prezzo — 2026-12-27
    (§9.3)
  - [x] D-N14, D-N15, D-N16 — 2026-12-27 (§10.2)
  - [x] D-N17, le categorie del negozio — 2026-12-27 (§10.3)
- **Fase 1 — Il primo lotto: il catalogo col prezzo del cliente** (§6)
  - [ ] DB: la tabella «vendibile» e la porta di lettura del prezzo, con imponibile, aliquota e prezzo con IVA, col
    pgTAP a due clienti, uno dei quali con un titolo IVA (S-1, S-9)
  - [ ] DB: la tabella delle immagini dell'articolo (§10.1)
  - [ ] DB: l'elenco delle categorie del negozio e il legame con gli articoli, più d'una per articolo (D-N17, §10.3)
  - [ ] DB: le tabelle nuove che puntano all'articolo fra le escluse di `catalogo.fn_articolo_usato` (§10.2)
  - [ ] DB: il segno delle utility che hanno un negozio (D-N9, §9.1)
  - [ ] BE: le rotte del catalogo sotto `PortaleAPIView`
  - [ ] FE: il catalogo e la scheda. Gli schermi e il piano del frontend:
    [brief-fe-negozio-interfaccia](brief-fe-negozio-interfaccia.md)
  - [ ] BE/FE: le pagine dell'operatore per «vendibile» con le categorie, immagini e descrizioni
- **Fase 2 — L'import, con anteprima e conferma** (D-N5, D-N7, D-N8, D-N12, S-6)
  - [ ] La tabella della chiave e il caricamento di articoli, clienti e listini
  - [ ] BE/FE: la pagina dell'operatore con l'anteprima e la conferma
- **Fase 3 — Il carrello e l'ordine** (D-N4, S-2, S-3; §5)
  - [ ] La tabella del carrello e il verbo unico che fa nascere l'ordine confermato
  - [ ] La scelta dell'indirizzo di consegna fra quelli che il cliente ha già (D-N16)
  - [ ] Il PDF della conferma d'ordine dalla conferma del carrello, spedito per mail (D-N14, S-10)
- **Fase 4 — Il freno per il cliente da verificare** (D-N6, D-N10, S-5)
  - [ ] Il freno sull'uscita della merce
  - [ ] L'esportazione degli ordini verso il gestionale di origine: coi suoi codici (D-N5), e senza gli ordini
    dei clienti da verificare (D-N10)
- **Fase 5 — La richiesta del prezzo** (D-N3)
  - [ ] L'articolo senza prezzo si vede, e il cliente chiede il prezzo
  - [ ] BE/FE: la pagina dell'operatore che risponde alle richieste (D-N13)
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
> - [sviluppo-multi-face-da-completare](../work-done/2026/sviluppo-multi-face-da-completare.md): archiviato il 2026-12-29. Per il
>   negozio rimandava già qui; le fatture del cliente sono in [analisi-modello-area-clienti](analisi-modello-area-clienti.md) §11;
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

Decise dopo la rilettura critica dello stesso giorno (§9):

| # | Domanda | Decisione |
| --- | --- | --- |
| D-N7 | La chiave dell'import è una sola per tutte le origini? | **Una tabella sola.** L'origine del codice (il gestionale del cliente oggi, un fornitore domani) è un dato della riga |
| D-N10 | Il cliente da verificare e l'esportazione degli ordini | **Il suo ordine non esce** nell'esportazione finché un operatore non lo verifica. È D-N6 applicata al punto in cui, nel percorso di partenza, la merce parte davvero: il gestionale di origine |
| D-N11 | Il canale dell'ordine nato dal carrello | **`SHOP`**: dice che l'ordine l'ha fatto il cliente da solo |
| D-N8 | L'import passa da anteprima e conferma? | **Sì.** Caricamento, anteprima, conferma, applicazione: il file non tocca le tabelle finché un operatore non conferma (§7) |
| D-N9 | Con quale conto compra, e a quale prezzo, il cliente che ha più conti | **Lo trova il sistema, dall'utility**: il conto è quello che il cliente ha per l'utility del negozio. All'ingresso si seleziona il **cliente**, che ha una sola utility e un solo conto (precisato il 2026-12-27, §9.1). Nella prima forma: se le utility sono più d'una, si seleziona l'utility; un cliente ha una sola istanza per utility, quindi il conto è uno. Il cliente non sceglie mai il conto (§9.1) |

| D-N12 | Dove finisce il prezzo che il gestionale di origine dà a un cliente | **Il listino del gestionale diventa un listino**, con una versione a ogni carico confermato, e il cliente ci arriva dalla **categoria del suo conto**. Il prezzo solo di un cliente è un **contratto**, scritto da un operatore: l'import non lo scrive, e l'anteprima lo elenca (§9.3) |
| D-N13 | Dove si scrive il prezzo dato in risposta a una richiesta del cliente | **Sulla riga del carrello**, come prezzo a mano dell'operatore, con una scadenza. Vale per quell'acquisto; sull'ordine arriva con origine `MANUALE` (§9.3) |

Decise col riscontro dell'interfaccia (§10):

| # | Domanda | Decisione |
| --- | --- | --- |
| D-N14 | Come riceve il cliente il PDF della conferma d'ordine | **Per mail**, come le altre comunicazioni. ~~Dal negozio non si scarica~~: l'ordine si rilegge a video fra «I miei ordini». ⚠️ **Rivista da Tid il 2026-12-30**: la mail resta, e il PDF **si scarica anche** dal dettaglio dell'ordine, come per le fatture (R-14 del [brief](brief-negozio-area-clienti.md) §9) |
| D-N15 | Immagini e descrizione per il cliente: comuni o per azienda | **Comuni a tutte le aziende**, come l'articolo. Per azienda resta la sola tabella «vendibile» (D-N2) |
| D-N16 | L'indirizzo di consegna | Il cliente **sceglie fra gli indirizzi che ha già**. Nel pilota non ne inserisce di nuovi |
| D-N17 | Da dove viene la categoria del negozio | **Da un elenco del negozio**, separato da gruppo e tipologia. Un articolo può stare in **più categorie**: non si duplica mai un articolo per mostrarlo in due posti (§10.3) |

Aperte: nessuna.

Che cosa revocano o completano:

- D-N1 chiude la prima metà di **D-M6**, che sta in
  [analisi-modello-area-clienti](analisi-modello-area-clienti.md) §7. La seconda (a che cosa si lega la ricevuta) resta aperta: le ricevute
  sono fuori dal perimetro del pilota.
- D-N2 chiude la 3.1 di [sviluppo-multi-face-da-completare](../work-done/2026/sviluppo-multi-face-da-completare.md) §3 nella parte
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
| S-1 | B | **Un cliente non può avere un prezzo.** Il resolver gira coi diritti di chi chiama, e listini, versioni, righe, matrice categoria-listino e contratti hanno la sola policy dell'operatore: chiamato da una veste `CLIENTE` non trova nessun listino | `vendite.fn_resolve_prezzo_listino_v2_esito` (`SECURITY INVOKER`); `rls_listini_ef_whitelist` e le sue sorelle | una porta di lettura del prezzo che ricava il conto **dalla veste**. ⛔ Mai un conto passato dalla richiesta: sarebbe il prezzo di un altro cliente a chi lo chiede (classe A). ⚠️ Con più conti la veste non basta a dire quale: lo dice il cliente scelto all'ingresso (D-N9, §9.1) |
| S-2 | B | **Un cliente non può scrivere un ordine.** Le sue policy su `vendite.ordini` e sulle righe sono `FOR SELECT`, e gli ordini li creano solo lo smistamento del preventivo e la conversione dell'offerta | `rls_ordini_cliente_ownership`; `vendite.fn_push_preventivo_a_ordine`, `vendite.fn_genera_ordine_da_offerta` | ✅ **Tid, 2026-12-27**: il cliente fa nascere un ordine **solo dal carrello**, con un verbo solo (§5). Le tabelle degli ordini restano in sola lettura per lui: nessuna policy di scrittura |
| S-3 | B | **L'ordine non può nascere accettato.** Ogni testata nasce nello stato iniziale, e chi la vuole più avanti la porta avanti coi passaggi della matrice nella stessa transazione. Il passaggio a `CONFERMATO` chiede l'azione `emetti_ordine`, che un cliente non ha | `script.trgfn_doc_stato_iniziale`; `config.transizioni_stati_ordini` | ✅ **Tid, 2026-12-27**: lo stesso verbo crea la bozza, copia le righe e la porta a `CONFERMATO` **nella stessa transazione** (§5). L'eccezione sta sul **permesso** del passaggio, non sullo stato di nascita |
| S-4 | A | **Tabelle senza RLS che l'area clienti leggerebbe**: `anagrafiche.soggetti`, tutto `catalogo`, `vendite.promo_articoli`, `anagrafiche.categorie_clienti`. Oggi il cliente è fermato solo dal permesso dell'API, che gli chiude ogni rotta di dominio. Una rotta del negozio che leggesse `soggetti` senza filtro mostrerebbe i dati fiscali degli altri clienti | `pg_class.relrowsecurity` falso sulle quattro | le rotte del negozio non leggono `soggetti`; per il catalogo decide D-N2 (la tabella per azienda è il filtro) |
| S-5 | B | **Il cliente da verificare riceve la merce.** Il segno lo leggono l'emissione della fattura, la nascita della ricevuta e il cruscotto della competenza. Nessun verbo della bolla lo legge | i lettori di `da_verificare` in `pg_proc`: `script.fn_check_fattura_emettibile`, `shop.trgfn_ricevute_guard_soggetto_da_verificare`, `vendite.vw_dash_competenza_gruppi` | un freno sull'uscita della merce (D-N6), sulla stessa sede del freno della fattura |
| S-6 | B | **L'import non ha una chiave di ricarico.** L'articolo ha il solo `codice`, unico; il cliente ha `codice_cliente_importato`, facoltativo, con un indice **non** unico e nessun lettore; il soggetto è unico per stato e identificativo fiscale | `uq_articoli_codice`, `ix_clienti_cd_importato`, `uq_soggetto_idstato_id_fiscale_univoco` | la tabella di D-N5. Con lei si decide che cosa diventa `codice_cliente_importato` |
| S-7 | C | **L'ordine nasce numerato**, e una bozza scartata lascia un buco nel registro. È la differenza già dichiarata rispetto al modello del documento, dove il numero nasce all'emissione. Col carrello fuori dagli ordini (D-N4) un carrello abbandonato non consuma numeri | `vendite.trgfn_ordini_gen_numero` | niente per il pilota |
| S-8 | C | **I resti dello shop.** La porta `/api/v1/shop/token/` è montata con quattro rotte e non fa entrare nessuno (`RUOLI_SHOP` vuoto); il frontend ne tiene i percorsi fra le costanti. Il guard `shop.trgfn_ricevute_guard_ba_canale` è acceso e pretende un conto del canale `SHOP`; nessuna funzione scrive `shop.ricevute` | `backend/zeroerp_backend/urls.py`, `frontend/src/core/constants.js` | niente per il pilota; si decidono con la seconda metà di D-M6 |
| S-9 | A | **Il cliente legge un'IVA sbagliata, senza errore.** Il risolutore IVA gira coi diritti di chi chiama, e i titoli IVA del cliente (`anagrafiche.soggetti_titoli_iva` e i suoi ambiti) hanno la sola policy dell'operatore. Chiamato da una veste `CLIENTE` non trova il titolo e risponde con l'aliquota ordinaria: a un esportatore abituale il negozio mostrerebbe l'IVA che non paga | `vendite.fn_resolve_iva_riga`, `vendite.fn_resolve_iva_riga_it` (`SECURITY INVOKER`); `rls_soggetti_titoli_iva_ef_whitelist` | la porta del prezzo (S-1) risolve anche l'IVA, coi suoi diritti e per il soggetto della veste. Il pgTAP costruisce un cliente col titolo |
| S-10 | B | **Dalla sessione del cliente la conferma non si stampa e non si spedisce.** Stampe e posta hanno la sola policy dell'operatore, e i verbi della bozza di mail chiedono l'azione `invia_email`. In più la guida dice che una mail d'azienda passa sempre da una bozza, confermata da un operatore | `rls_documenti_generati_ef_whitelist`, `rls_email_outbox_ambito`, `config.fn_email_bozza_da_documento`; [gestione-mail](../../guide/gestione-mail.md), «Invio diretto vs bozza» | una strada per la conferma nata dal carrello: chi stampa e chi spedisce, senza un operatore (§10.2) |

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
     lo deve produrre allo stesso modo, o l'ordine resta confermato senza stampa. Al cliente arriva per mail (D-N14);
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

✅ I primi due punti sono provati il 2026-12-27 ([brief-negozio-area-clienti](brief-negozio-area-clienti.md) §3.1). Il testo com'era:

Non verificato: il resolver **eseguito** da una sessione cliente (S-1 è letto dal testo delle policy); il guard
del perimetro dell'emittente all'inserimento di un ordine sotto una veste cliente; che cosa vede a video un
cliente dopo il login; se la creazione di un cliente si può ripetere senza errore.

## 5. Il carrello e l'ordine: come si costruisce (Tid, 2026-12-27)

**Deciso.** Il carrello resta una tabella sua. Il cliente lo conferma, e **un verbo solo** fa tutto, in una
transazione: crea la testata dell'ordine in bozza, copia le righe del carrello, porta l'ordine a `CONFERMATO`.
La bozza non la vede nessuno. È l'unica strada con cui un cliente fa nascere un ordine, e chiude S-2 e S-3
insieme.

> ⚠️ **Corretto dalla prova del 2026-12-27** ([brief-negozio-area-clienti](brief-negozio-area-clienti.md) §3.1, §3.2). Il cliente si ferma già alla nascita
> dell'ordine, per `script.trgfn_guard_emittente_scope`: l'eccezione va lì. Per lo stato non ne serve nessuna: il verbo del
> carrello usa `script.fn_doc_scrivi_stato`, e `vendite.fn_cambia_stato_ordine` non si tocca. Il paragrafo qui sotto è la
> strada di prima.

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

> ⚠️ **Superato il 2026-12-27**: niente primo lotto da solo, il giro DB 1 porta tutta la vendita ([brief-negozio-area-clienti](brief-negozio-area-clienti.md) §2, §3).

⚠️ Il perimetro qui sotto è quello di partenza: il riscontro con l'interfaccia lo allarga (§10, e il piano al §0).

Il più piccolo che si collauda: **il catalogo in sola lettura col prezzo del cliente**, per un cliente invitato,
coi dati caricati a mano.

- DB: la tabella «vendibile», per azienda e col ripiego generale (D-N2, §4 punto 3), e la porta di lettura del prezzo (S-1), col suo pgTAP a due
  clienti che hanno prezzi diversi sullo stesso articolo;
- BE: una rotta di catalogo sotto `PortaleAPIView`, la prima che usa quella base;
- FE: una pagina.

Poi, in quest'ordine: l'import con la sua tabella (D-N5, D-N7, D-N8, D-N12, S-6); il carrello e il verbo dell'ordine (D-N4, S-2,
S-3); il freno sulla merce e sull'esportazione (D-N6, D-N10, S-5); la richiesta del prezzo (D-N3, D-N13).

La porta del prezzo guarda il conto del cliente scelto all'ingresso (D-N9, §9.1).

## 7. L'import: i documenti vicini, e le due decisioni prese

Tre analisi di aprile parlano dell'import da file esterni. Nessuna è costruita: nel database non c'è lo schema
`import`, né una tabella di codici esterni, né una tabella di appoggio (letto dalla doc del DB il 2026-12-27).
Le decisioni del negozio sono successive, e dove si toccano vincono loro.

| Documento | Che cosa dice | Esito |
| --- | --- | --- |
| [sviluppo-listini-da-flussi](sviluppo-listini-da-flussi.md) (2026-04-15) | L'import di listini, articoli e promo dai fornitori: uno schema `import` con il flusso (il file, col suo hash) e le sue righe; ogni riga porta la **chiave esterna** del fornitore; il percorso è caricamento → anteprima → conferma → applicazione. Lascia aperto come dalla chiave esterna si arriva alla riga interna (§5) | **vicino, non contraddetto**: D-N5 risponde proprio alla domanda che lascia aperta, ma per un'altra origine (il gestionale del cliente, non il fornitore). Se la risposta è una sola per le due origini è **D-N7**; se il percorso con anteprima vale anche qui è **D-N8** |
| [listini-fornitori](listini-fornitori.md) (aprile 2026) | La mappatura fra il codice dell'articolo del fornitore e l'articolo interno, con una tabella di appoggio per l'import | **vicino**: è la stessa idea di D-N5 (un codice di fuori che porta a una riga di dentro), scritta per il fornitore. Entra in **D-N7** |
| [integrazione-con-sistemi-esterni](integrazione-con-sistemi-esterni.md) (2026-04-17) | Quando un dato che arriva da fuori passa da un'area di appoggio con revisione, e quando scrive diretto: quattro domande (mittente certo, schema rigido, codici già noti, validazione umana) | **coerente con D-N4**: gli scenari 1 e 3 dicono che l'ordine di un cliente identificato, su catalogo chiuso, nasce confermato. La nota dello scenario 3 sull'approvazione sopra una soglia è **superata** da D-N4 (nessun operatore approva). Per l'import è il criterio di **D-N8** |

### D-N7 e D-N8, decise

| # | Domanda | Le strade | Proposta della sessione DB |
| --- | --- | --- | --- |
| D-N7 | **La chiave dell'import è una sola per tutte le origini?** D-N5 lega il codice del gestionale di origine alla riga di ZeroErp, con l'azienda facoltativa. I due documenti di aprile hanno ciascuno una forma sua per il codice del fornitore | (a) una tabella sola: l'origine (il gestionale del cliente, un fornitore) è un dato della riga, e i flussi dei fornitori la useranno quando partono; (b) la tabella di D-N5 nasce per il negozio, e i flussi dei fornitori tengono la loro | ✅ **Tid, 2026-12-27: (a), una tabella sola.** È la stessa regola, e scritta due volte andrebbe tenuta allineata in due posti. Costa pensare ora la colonna dell'origine. ⚠️ Non verificato: se la tabella va scritta con la grammatica della [sorgente polimorfa](../../guide/sorgente-polimorfa.md), come chiede la nota del 2026-11-08 in `sviluppo-listini-da-flussi` §2.3. Si legge all'apertura del lotto |
| D-N8 | **L'import passa da anteprima e conferma?** Il §1 registra che una tabella di appoggio non c'è; il §6 prevede la sola tabella della chiave | (a) caricamento → anteprima → conferma → applicazione, come `sviluppo-listini-da-flussi` §4: il file non tocca le tabelle finché un operatore non conferma; (b) scrittura diretta, ripetibile grazie alla chiave di D-N5 | ✅ **Tid, 2026-12-27: (a), l'import passa da anteprima e conferma.** Il file non tocca le tabelle finché un operatore non conferma. È più lavoro di (b) e sposta in avanti il lotto dell'import: scelto sapendolo |

D-N7 è riportata in `sviluppo-listini-da-flussi` e in `listini-fornitori`, D-N8 in
`sviluppo-listini-da-flussi` e in `integrazione-con-sistemi-esterni` (2026-12-27).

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

## 9. La rilettura critica del 2026-12-27: sette decisioni prese

> **Chi scrive:** sessione DB, 2026-12-27, su richiesta di Tid («analisi critica»). Ogni punto è riletto contro
> le decisioni già prese e verificato sulle guide e sulla doc del DB. I punti che la rilettura ha fatto cadere
> non sono qui.

### 9.1 Il conto del negozio — D-N9, decisa

**Il fatto.** Il prezzo non è del cliente: è del suo **conto di fatturazione**. La categoria commerciale sta sul
conto, il contratto è del conto, e il resolver chiede anche l'utility
([gestione-listini](../../guide/gestione-listini.md) §1, §2.2, §2.3). Un conto è la coppia (istanza, utility): un
cliente ha più conti perché ha **più utility** (gas, energia, «Base» per il commercio), e la veste `CLIENTE` li
vede tutti (`script.fn_get_identita_ba_perimetro`). S-1 chiedeva una porta che «ricava il conto dalla veste»: la
veste dà i conti, e serve l'utility per dire quale.

✅ **Deciso da Tid, 2026-12-27.**

1. **Il conto del negozio lo trova il sistema, dall'utility.** Il negozio mostra e prezza per una utility, e il
   conto è quello che il cliente ha per quella utility con l'azienda della veste. Resta vero il divieto di S-1:
   nessun conto arriva dalla richiesta.
2. **Se il cliente ha più utility, l'utility si seleziona.** Si seleziona l'utility, cioè che cosa si compra: non
   il conto e non la condizione commerciale. Il conto ne discende.
3. **Un cliente è legato a una sola istanza per ogni utility**, quindi data l'utility il conto è uno solo.

⛔ **Scartato da Tid, da non riproporre: il cliente sceglie il conto con cui compra.** Era la prima forma di
questa domanda, ed era posta male: parlava di «più conti» senza dire che differiscono per l'utility. Scartato
anche il **listino unico del negozio**: toglie il prezzo del cliente, da cui il caso è partito.

✅ **Precisato da Tid, 2026-12-27: all'ingresso si seleziona il cliente.** Due contatori del gas sono **due
clienti diversi**, non un cliente con due conti. Lo garantisce la struttura: un cliente ha un conto solo
(`uq_clienti_billing_account`), e un conto ha una utility sola (`uq_billing_instance_utility`). Scelto il cliente,
utility e conto sono decisi, con o senza punto di fornitura.

⚠️ Corregge il testo di prima, che chiamava «cliente» il **soggetto** e lasciava aperto il caso di due conti della
stessa utility. I punti 1 … 3 si leggono così: il soggetto può avere più clienti, di solito uno per utility, a volte
due della stessa.

- **La veste è del soggetto con un'azienda, non del cliente**: il login di oggi fa scegliere il soggetto, e la veste
  vede tutti i suoi clienti. La scelta del cliente è un passo in più, da costruire. Se il cliente è uno, si salta. Gli
  schermi: [brief-fe-negozio-interfaccia](brief-fe-negozio-interfaccia.md) §2.2.
- La voce da scegliere dice l'**utility**, e l'indirizzo della fornitura quando due clienti hanno la stessa.
- Dalla richiesta arriva il **cliente**. La porta del prezzo lo accetta solo se il suo conto è nel perimetro della
  veste, e utility e conto li ricava lei: il divieto di S-1 resta. Il pgTAP prova il cliente di un altro soggetto,
  rifiutato.
- Il carrello è **uno per cliente**: un ordine ha un conto solo.

⚠️ Da dire nel brief del primo lotto: quali utility dell'azienda hanno un negozio (proposta della sessione DB: un
segno in `anagrafiche.emittenti_fiscali_utilities`, accanto a `aperta_iscrizione`), e se un cliente cessato si può
ancora scegliere. Si scelgono i soli clienti la cui utility ha il segno.

### 9.2 Le altre tre decisioni prese

Sono D-N7, D-N10 e D-N11, nella tabella del §2. Che cosa ne segue:

- **D-N10** porta l'esportazione dentro il piano, da cui mancava: il §1 la segnava «non verificato se la forma
  basta» e nessuna fase la riprendeva. Oggi è l'export generico delle liste, che del segno «da verificare» non sa
  niente. Per tornare al gestionale di origine deve anche portare **i suoi codici**, cioè leggere la tabella di
  D-N5. Va nel lotto del freno (§0, fase 4).
- **D-N11**: il valore `SHOP` esiste già nel tipo `config.canale_origine`, e resta un dato, non un confine
  ([analisi-modello-area-clienti](analisi-modello-area-clienti.md) §3.6).

### 9.3 D-N12 e D-N13, decise

✅ **Approvate da Tid il 2026-12-27**, come proposte dalla sessione DB lo stesso giorno. Qui il ragionamento e
le strade scartate, da non riprovare.

**Che cosa c'è già, per tutte e due.** Il resolver ha tre stadi chiusi, e ogni stadio dà al massimo una risposta
([gestione-listini](../../guide/gestione-listini.md) §3): la promo; il **contratto** del conto; la **categoria**
del conto, che dalla matrice porta a un listino con una variazione facoltativa. Accanto c'è il **prezzo a mano**:
su ogni documento un operatore che ha l'azione `prezzo_override_manuale` scrive un prezzo, che resta con origine
`MANUALE` e passa dai limiti di sconto e maggiorazione (§6 della stessa guida). Nessuna delle due decisioni
aggiunge uno stadio o una tabella di prezzi.

#### D-N12 — Dove finisce il prezzo che il gestionale di origine dà a un cliente

**Deciso: il listino del gestionale diventa un listino, e il cliente ci arriva dalla categoria del suo conto.**

| Che cosa arriva dal gestionale | Dove va in ZeroErp | Perché |
| --- | --- | --- |
| Un listino con nome (il «listino 2», il «listino rivenditori») | un **listino**; ogni carico confermato è una **versione** nuova | le versioni ci sono già, e l'anteprima di D-N8 è il confronto fra la versione in vigore e quella in arrivo |
| «Questo cliente ha il listino 2» | la **categoria** del conto del negozio, che la matrice lega a quel listino | è lo stadio 2 del resolver: nessun documento per cliente, si ricarica quante volte si vuole |
| Uno sconto uguale per un gruppo di clienti | la **variazione** della riga di matrice di quella categoria | c'è già, firmata, in percentuale o a valore |
| Un prezzo **solo di quel cliente** su un articolo, o uno sconto solo suo | un **contratto**, scritto da un operatore | è lo stadio 1, ed è l'unico posto del modello per una condizione individuale. L'import **non** lo scrive: l'anteprima elenca queste righe come «da contratto» e non le applica |

Perché l'import non scrive i contratti. Il contratto è un documento: si attiva solo con «Emetti» e col suo PDF,
da attivo non si modifica, e per cambiare un prezzo si cessa e se ne apre uno nuovo
([gestione-contratti](../../guide/gestione-contratti.md) §3.1, §3.2). Un carico che lo riscrive a ogni giro
produrrebbe una catena di contratti numerati per cliente, per condizioni che nessuno ha firmato qui.

Scartata: **una categoria per cliente con un listino dedicato**. Non chiede codice, ma piega la categoria, che è
la politica commerciale di un gruppo e decide anche chi partecipa alle promo, a fare da contratto.

⚠️ Il costo, detto chiaro: se nel gestionale di origine i prezzi individuali sono la regola e non l'eccezione, i
contratti a mano non reggono. Allora serve un lotto in più, il contratto che nasce dall'import, ed è una
decisione a sé: un cambio al ciclo di vita del contratto, non un dettaglio del carico.

#### D-N13 — Dove si scrive il prezzo dato in risposta a una richiesta del cliente

**Deciso: sulla riga del carrello, come prezzo a mano dell'operatore.**

1. L'articolo senza prezzo entra nel carrello come riga **in attesa del prezzo** (è ciò che D-N3 chiede, e il
   motivo per cui il §5 scarta il carrello come ordine in bozza).
2. Un operatore risponde scrivendo il prezzo **su quella riga**, con una scadenza. Gli serve la stessa azione del
   prezzo a mano, `prezzo_override_manuale`, e valgono gli stessi limiti.
3. Il cliente vede il prezzo e conferma il carrello. Il verbo prende, riga per riga, il prezzo del resolver o,
   dove il resolver non ne dà, la risposta ancora valida; sulla riga dell'ordine quella arriva con origine
   `MANUALE`, come un prezzo scritto a mano da un operatore.
4. Con una riga in attesa, o con una risposta scaduta, il carrello non si conferma: lo ferma il verbo.

La risposta vale **per quell'acquisto**. Chi vuole dare a quel cliente un prezzo che resta usa gli strumenti che
ci sono: mette l'articolo nel listino, e vale per tutta la categoria, oppure apre un contratto. Da quel momento
il resolver lo trova, e la richiesta non serve più.

Scartate:

- **Rispondere con un preventivo**, che il cliente accetta e da cui nasce l'ordine. È il documento giusto per
  «un prezzo offerto in attesa di risposta», ma apre una seconda strada verso l'ordine oltre al carrello (contro
  D-N4), spezza in due ordini il carrello che ha righe col prezzo e righe senza, e chiede di aprire i preventivi
  ai clienti: oggi hanno la sola policy dell'operatore.
- **Riusare l'approvazione del prezzo fra operatori** (gestione-listini §6.2): vive su una riga di documento, e
  il carrello non è un documento.
- **Scrivere la risposta nel listino o in un contratto in automatico**: una risposta data a un cliente
  diventerebbe il prezzo di tutta la categoria, oppure un contratto che nessuno ha deciso di aprire.

⚠️ Non verificato: i limiti di sconto e maggiorazione oggi li controlla il servizio del backend rispetto al
prezzo suggerito dal resolver, e qui un prezzo suggerito non c'è. Come si applicano a una risposta è da dire nel
brief del lotto.

### 9.4 Righe per i brief dei lotti

- **Primo lotto, «vendibile».** L'articolo porta già `attivo`, `obsoleto_dal` e `is_solo_componente`: un articolo
  spento, obsoleto o solo componente non va in vetrina anche col sì di D-N2. Il brief dice come i segni si
  combinano.
- **Primo lotto, i «non verificato» del §4.** Due reggono S-1 e il §5 (il resolver eseguito da una sessione
  cliente; il guard del perimetro dell'emittente all'inserimento sotto una veste cliente): si provano prima di
  scrivere il brief, non dopo.
- **Lotto del carrello, «dal suo carrello».** È una delle tre condizioni dell'eccezione del §5. La policy degli
  ordini del cliente (`rls_ordini_cliente_ownership`) filtra per conto e non per stato: il cliente vede anche le
  bozze che un operatore gli prepara. Il brief dice da che cosa il verbo di stato riconosce il carrello, e porta
  un test: il cliente che chiama `vendite.fn_cambia_stato_ordine` su una bozza dell'operatore è rifiutato. Una
  strada da guardare, non verificata: il carrello come sorgente dell'ordine
  ([sorgente polimorfa](../../guide/sorgente-polimorfa.md)).
- **Lotto del carrello, il prezzo.** Il guard della conferma non pone vincoli sul prezzo
  (`vendite.trgfn_ordini_guard_transizione`, regola 2): che ogni riga arrivi col prezzo risolto lo garantisce il
  solo verbo del carrello, come dice il §4.

## 10. Il riscontro col brief dell'interfaccia — 2026-12-27

> **Chi scrive:** sessione DB, su richiesta di Tid. Le cinque richieste sono quelle di
> [brief-fe-negozio-interfaccia](brief-fe-negozio-interfaccia.md) §5.1. Letti la doc del DB e, in sola lettura, le
> policy di `dbdev`. S-9 e S-10 sono letti dalla struttura, non eseguiti da una sessione cliente.

### 10.1 Le cinque richieste

| # | Era già nell'analisi? | Riscontro |
| --- | --- | --- |
| R-FE-1, le immagini | no | **Accolta, primo lotto**: una tabella nuova, comune a tutte le aziende (D-N15), con l'ordine e la principale. `documenti.template_asset` non si riusa, perché è di un'azienda, ma la forma è la stessa: il file nello storage; tipo, peso e impronta nel DB |
| R-FE-2, la descrizione estesa | no | **La sede c'è**: `vendite.articoli_descrizioni_aggiuntive`, più testi ordinati per articolo, da 255 caratteri l'uno, nata anche per i cataloghi. Comune a tutte le aziende (D-N15). Oggi nessuna vista, rotta o pagina la usa. Il brief del lotto dice se i 255 caratteri bastano o se si allarga |
| R-FE-3, il prezzo con IVA | solo il prezzo (S-1) | **Accolta, primo lotto**: la porta restituisce imponibile, aliquota e prezzo con IVA, e risolve l'IVA lei (S-9) |
| R-FE-4, la categoria | no | **Accolta, primo lotto**: un elenco del negozio, con più categorie per articolo (D-N17, §10.3) |
| R-FE-5, la quantità | no | **C'è già**: `catalogo.articoli_uom_operativa` porta per ogni unità dell'articolo il fattore (la scatola da 50 pezzi), l'uso in vendita, il passo, i decimali e il divieto di frazione. Sulle righe d'ordine li fa valere `script.trgfn_qta_from_operativa`. La lettura del catalogo li espone; la riga del carrello segue le stesse regole ([unita-di-misura](../../guide/unita-di-misura.md) §5) |

### 10.2 Ciò che l'analisi non diceva

- **La conferma per mail (D-N14).** ⚠️ La strada è scelta in [brief-negozio-area-clienti](brief-negozio-area-clienti.md) §3.5: un processo con l'utente tecnico,
  che passa dalla bozza. L'eccezione alla guida non serve più. Il testo com'era: Toglie il bisogno di aprire al cliente la lettura delle stampe, ma non S-10:
  il PDF e la mail nascono da un gesto del cliente, e oggi le due strade chiedono un operatore. Da dire nel brief del
  lotto del carrello:
  - chi stampa e chi spedisce. L'ordine non deve dipendere dalla mail: se la stampa o l'invio falliscono,
    l'ordine resta confermato e l'invio si riprova;
  - la regola «una mail d'azienda passa sempre da una bozza» prende un'eccezione: è un cambio alla guida
    [gestione-mail](../../guide/gestione-mail.md), da aggiornare quando la strada è costruita;
  - a quale indirizzo. Proposta della sessione DB: un contatto già registrato del cliente
    (`config.fn_email_destinatari_proposti`), mai un indirizzo scritto nel carrello.
- **L'indirizzo di consegna (D-N16).** Il cliente legge già i propri indirizzi (`rls_indirizzi_self_ownership`), e
  l'ordine ne tiene la fotografia in `vendite.ordini_indirizzi`. Il verbo del carrello controlla che l'indirizzo
  scelto sia del cliente.
- **L'articolo «usato».** `catalogo.fn_articolo_usato` conta ogni tabella che punta all'articolo, tranne quelle
  escluse per nome, e un articolo usato non cambia più struttura. Immagini e «vendibile» sono anagrafica: vanno
  fra le escluse. Per la riga del carrello lo decide il brief del suo lotto.
- **Il totale con IVA.** Il prezzo unitario con IVA, arrotondato e moltiplicato per la quantità, può differire di
  centesimi dal totale del documento. Il totale viene dal riepilogo, mai dalla somma dei prezzi mostrati.
- **Le pagine dell'operatore** (vendibile, immagini e descrizioni, anteprima dell'import, risposta alle
  richieste di prezzo): non erano in nessuno dei due documenti. Ora sono nel piano (§0).

### 10.3 D-N17 — Le categorie del negozio, decisa

La categoria è ciò che il cliente tocca per filtrare il catalogo. Oggi l'articolo ha due classificazioni, tutte e
due comuni alle aziende, e tutte e due **decidono anche l'IVA**: un titolo del cliente può valere per un gruppo o
per una tipologia ([iva-risolutore-di-riga](../../guide/iva-risolutore-di-riga.md) §3.1).

| Strada | A favore | Contro |
| --- | --- | --- |
| (a) il gruppo (`gruppo_voce_id`) | c'è già | è un totalizzatore per riepiloghi e contabilità: al cliente mostrerebbe voci come i bolli |
| (b) la tipologia (`tipo_voce_id`) | c'è già, ed è più vicina alla merce | spostare un articolo per ordinare la vetrina può farlo entrare o uscire da un titolo IVA; nomi interni; uguale per tutte le aziende |
| (c) una categoria del negozio: un elenco suo, legato agli articoli vendibili | la vetrina si riordina senza toccare IVA e riepiloghi; segue D-N2, quindi può cambiare per azienda | due tabelle in più (l'elenco e il legame), e l'articolo va assegnato (nella stessa pagina di «vendibile», o dall'import) |

✅ **Tid, 2026-12-27: (c), con più categorie per articolo.** La prima proposta della sessione DB era (b): cade per
il legame con l'IVA. Scartata da Tid anche la categoria unica per articolo: per mostrare lo stesso articolo in due
posti costringerebbe a crearne un doppione, con prezzo, giacenza e IVA suoi.

Come si costruisce, proposta della sessione DB per il brief del primo lotto:

- un **elenco** delle categorie, a un livello solo, con l'ordine in cui si mostrano;
- un **legame** fra la riga «vendibile» e le categorie, quante servono. Legandole a quella riga e non
  all'articolo, il ripiego di D-N2 vale da solo: la riga dell'azienda, se c'è, vince su quella generale e porta le
  sue categorie, senza sommarle;
- senza filtro l'articolo compare **una volta sola**; col filtro, in ognuna delle sue categorie;
- un articolo vendibile senza categorie si vede lo stesso, nel catalogo intero e nella ricerca.

Da dire nel brief: se l'elenco è comune o può avere categorie di una sola azienda e, in quel caso, il controllo che la
riga di un'azienda non prenda la categoria di un'altra.

---
{% include-markdown "signature-core.md" %}
