# Brief DB — Revisione dello schema `pagamenti`: ciò che resta da fare

## ⏭️ Chi riparte — aggiornato al 2026-12-16

**Riparte la sessione DB**, con due cose: la riga di `ui.lista_colonna` per `eccedenza_disponibile` (§18, R-G4a-3: chiave e
whitelist sono pronte) e il giro 4b, gli atti di sistemazione (§19): il contenuto è deciso, manca il disegno di dettaglio
sul catalogo. Le quattro ricadute BE/FE del giro 4a sono fatte e committate il 2026-12-16 (`dev/backend-tid`).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | team BE/FE | ✅ R-G4a-1 … R-G4a-4 (2026-12-16): la posizione netta, i documenti a totale zero, la colonna nuova, i testi | §18 | — |
| 2 | **sessione DB** ⏭️ | La riga di `ui.lista_colonna` per `eccedenza_disponibile`, con `ordinabile = t`, e l'etichetta della 609 | §18, R-G4a-3 | — (la PR di `dev/backend-tid` col passo 1) |
| 3 | **sessione DB** ⏭️ | Giro 4b, il disegno di dettaglio: la conferma, il riporto intero, i lucchetti | §19 | — |
| 4 | Tid | Il via alla costruzione del 4b e il range dei changeSet | §19 | 3 |
| 5 | sessione DB, poi Tid | Giro 4b: costruzione e prova, `/verifica-db`, apply, pgTAP come app, doc rigenerata | §19 | 4 |
| 6 | team BE/FE | Le ricadute del 4b | §19.4 | 5 |
| 7 | sessione DB, poi Tid | Giro 5, le anagrafiche: disegno, via, costruzione, apply. Non dipende dal 4b | §20 | — |
| 8 | team BE/FE | Le ricadute del giro 5: i canali dai verbi, i form del pannello | §20.3 | 7 |
| 9 | sessione DB | Il giro dei metadati (`COMMENT`) | §21 | 5, 7 |
| 10 | sessione DB | I presidi che nessun giro ha portato | §22 | 5, 7 |
| 11 | Tid, sessione DB | La chiusura: suite intera, collaudo a video, residui, archiviazione | §23 | 1 … 10 |

**Decisioni aperte di Tid:** nessuna. Quelle che reggono i giri rimasti sono al §19.1 e al §20.1.
**Da committare:** niente. Il giro 4a lato DB è nella PR #480; le sue ricadute BE/FE sono committate su `dev/backend-tid`, da
portare in integrazione.

> **Ultima revisione:** 2026-12-16. **Chi scrive:** sessione DB (`dev/db-tid`). **A chi:** Tid, team DB, team BE/FE.
> **Origine:** richiesta di Tid, 2026-12-12: una revisione dello schema `pagamenti` sullo stile di
> [brief-db-revisione-magazzino](../work-done/2026/brief-db-revisione-magazzino.md).
>
> **Storia.** Tutto ciò che è chiuso fra il 2026-12-12 e il 2026-12-16 sta in
> [brief-db-revisione-pagamenti-storia](../work-done/2026/brief-db-revisione-pagamenti-storia.md), con la numerazione
> originale. Questo documento numera **dal §18**: un rimando «§n» fino a 17 è nella storia.
>
> **Brief vicini verificati:**
> [brief-incassi-riconciliazione-rate-promemoria](brief-incassi-riconciliazione-rate-promemoria.md), sede delle decisioni
> D1 … D20 del dominio: qui si completano o si revocano, e si marcano là alla chiusura (§23). Non si riaprono D4
> (abbinamento automatico) né D6 (import del flusso).
> [collaudo-in-app-incassi-distinte-e-sistemazioni](collaudo-in-app-incassi-distinte-e-sistemazioni.md): il copione a video.
> [piano-be-fe-distinta-ricerca-rate](piano-be-fe-distinta-ricerca-rate.md): nessun punto in comune.
> [registro-residui-aperti](registro-residui-aperti.md): su quale documento si può registrare un incasso (Q-4, si aspetta
> SDI) resta là.
> [brief-db-immutabilita-parla-per-prima](../work-done/2026/brief-db-immutabilita-parla-per-prima.md), archiviato: ha il
> presidio dell'ordine dei lucchetti, a cui si dichiarano quelli nuovi del giro 5.
>
> **Guide verificate:** quelle dei giri chiusi sono nella storia (§5, §13-§17). Quelle del 4b e del 5 sono al §19.5 e al
> §20.4, da confermare con `guide_coinvolte.py` al disegno.

## Il senso di questo lavoro

Lo schema `pagamenti` è il posto da cui passa ogni incasso. La revisione è nata per controllare tre cose, in quest'ordine:
che cosa la documentazione dice, se lo dice giusto, se il codice fa davvero quello. Il censimento ha trovato 59 segnalazioni
di codice (una ritirata), e molte erano lo stesso difetto: l'applicazione scriveva da sé in tutte le tabelle, e ogni regola
si poteva aggirare.

Da lì la decisione che regge tutto (Q1 (a), Tid): **una scrittura è un verbo**. Le tabelle si leggono e basta; per scrivere
si chiama una funzione del proprietario, che chiede il permesso e il perimetro prima di fare qualunque cosa. Le altre regole
del modello, che i giri rimasti non devono rompere:

* **Il movimento è il fatto.** Nasce solo registrando una distinta e non si modifica. Chi ha sbagliato **ripensa**: una
  distinta nuova con lo storno e, se serve, la destinazione giusta (Q8 (d), Q11, Q20).
* **Registrare chiude sempre.** Anche il denaro di cui non si sa il padrone si registra, come movimento da attribuire.
* **Una regola ha una sede sola.** La capienza è `script.fn_check_importo_in_capienza`; i saldi e l'eccedenza sono
  `pagamenti.fn_get_saldi_rate`, `fn_get_saldi_fatture` e `fn_get_eccedenze_fatture`; i lucchetti sulle fatture sono
  `pagamenti.fn_prendi_lucchetti_fatture`. Chi ha bisogno della regola la chiama, non la riscrive.
* **La coerenza si rifiuta, la capienza si segnala.** Un cliente può pagare due volte, e il programma lo chiede; una rata di
  un'altra fattura no.
* **Il perimetro lo rimette il verbo.** Una funzione del proprietario non è soggetta alla RLS: controlla lei l'azienda
  dell'oggetto, e fuori perimetro risponde «non trovato».

**Che cosa è già fatto** (il dettaglio è nella storia):

| Giro | Che cosa | Dove |
| --- | --- | --- |
| 0 | Pagine `manual/` e guida `gestione-dei-pagamenti` riscritte al presente | §9 |
| 1 | La porta: registrazione, conferma e creazione degli atti sono verbi | §13 |
| 2a, 2b | La distinta dai verbi; la registrazione dichiarata, il ripensamento, la scartata chiusa, gli incassi da risolvere | §14 |
| 3 | Le righe dai cinque verbi; la capienza anche senza rata | §15 |
| 4a | I saldi in una sede sola, l'eccedenza con la sua parte disponibile, i movimenti visibili al cliente | §17 |

**Che cosa manca al disegno:** gli atti di sistemazione leggono ancora una regola loro e il riporto non arriva al cliente
(4b); i canali d'incasso li scrive ancora l'applicazione, e chiunque gestisca il pannello può spostare le bandiere dei
cataloghi di sistema (5).

## Il piano da percorrere

Si spunta una voce quando è fatta, nello stesso turno, con la data.

* [x] Giri 0, 1, 2a, 2b, 3, 4a (2026-12-12 … 2026-12-16)
* [x] Le ricadute BE/FE del giro 4a (§18), 2026-12-16; resta la riga di catalogo della colonna (passo 2)
* **Giro 4b** (§19)
  * [ ] Il disegno di dettaglio, con le guide e il censimento degli scrittori di `vendite.fatture_fondi_fattura`
  * [ ] Il via di Tid e il range
  * [ ] La costruzione e la prova sullo scratch, coi casi del §19.3
  * [ ] `/verifica-db`, apply, pgTAP come app, doc rigenerata
  * [ ] Le ricadute BE/FE (§19.4)
* **Giro 5** (§20)
  * [ ] Il disegno di dettaglio, con «Garanzie ritirate» per Q4 (b) e Q7 (b)
  * [ ] Il via di Tid e il range
  * [ ] La costruzione e la prova sullo scratch
  * [ ] `/verifica-db`, apply, pgTAP come app, doc rigenerata
  * [ ] Le ricadute BE/FE (§20.3)
* [ ] Il giro dei metadati (§21)
* [ ] I presidi rimasti (§22)
* [ ] La chiusura (§23)

## 18. La richiesta al team BE/FE del giro 4a

> **Da:** sessione DB. **A:** team BE/FE (`dev/backend-tid`). **Sbloccata** dall'apply del 2026-12-16. Si risponde qui sotto.

Nessuna rottura: le colonne di prima restano, con gli stessi tipi.

* [x] **R-G4a-1 — `eccedenza_cliente` può essere negativa.** È la posizione netta del cliente presso l'azienda: positiva a suo
  credito, negativa a suo debito. Il drawer (`frontend/src/pagamenti/components/SistemazioneDrawer.vue:363`) e l'etichetta
  `pagamenti.eccedenze.col_eccedenza_cliente` (`it.json`, `en.json`) dicono «Eccedenza cliente»: si propone «Posizione netta
  cliente». L'ordinamento predefinito (`eccedenza_cliente` decrescente: `views.py:1177`, `sistemazioni_service.py:98`,
  `pagamenti_repository.py:2110`) mette in fondo i clienti a debito: è un ordine coerente, da confermare a video.
* [x] **R-G4a-2 — I documenti a totale zero entrano nell'elenco.** Fino al giro 4b la conferma li rifiuta, e il suo messaggio
  arriva all'operatore com'è.
* [x] **R-G4a-3 — La colonna `eccedenza_disponibile`**, la parte che nessuna decisione confermata ha già impegnato. La vista la
  espone già, e il repository legge `v.*`. Serve prima la chiave i18n, poi la riga di `ui.lista_colonna`, che fa la sessione
  DB. Nel drawer conviene come importo proposto al posto di `eccedenza`.
* [x] **R-G4a-4 — I testi del backend sul saldo del documento.** Nessun codice cambia. Elenco chiuso:
  * `backend/apps/pagamenti/db/pagamenti_repository.py:1425-1439`: `fn_get_saldo_fattura` ora è `STABLE` e non chiama più
    `fn_get_saldo_fattura_contabili`; tutte e due leggono le righe da `fn_get_righe_in_lavorazione`. Il divieto di unirle
    resta giusto: la seconda lettura non serve a nessuno.
  * `docs/it/backend/pagamenti/manual/api_pagamenti.md` §5, sul saldo del documento: «la sorella `_contabili` la chiama al suo
    interno» non è più vero.
  * La stessa pagina, `GET …/eccedenze/`: manca la colonna `eccedenza_disponibile`, `eccedenza_cliente` è la posizione netta
    col segno, e in elenco entrano i documenti a totale zero.

**Da sapere, per il portale:** con la veste `CLIENTE` saldo e incassato sono veri, `in_lavorazione` è sempre zero, perché le
righe delle distinte restano interne. Quella colonna non si mostra al cliente.

### Risposta del team BE/FE (2026-12-16)

* **R-G4a-1** — etichetta «Posizione netta cliente» (`Customer net position`), in elenco e nel drawer. Nel drawer una frase
  spiega il segno. L'ordinamento predefinito resta decrescente, coi clienti a debito in fondo: si conferma nel collaudo a
  video (§23).
* **R-G4a-2** — nessuna modifica al codice: il rifiuto della conferma (`E_SISTEMAZIONE_ECCEDENZA_INSUFFICIENTE`) arriva col
  messaggio del database. Scritto nella pagina API.
* **R-G4a-3** — chiave `pagamenti.eccedenze.col_eccedenza_disponibile` in `it.json` e `en.json`; `eccedenza_disponibile` è
  nella whitelist d'ordinamento (`ECCEDENZE_SORT_COLUMNS`); il drawer la mostra e la propone come importo. A zero il campo
  nasce vuoto, perché lo zero il database lo rifiuta. Test: `SistemazioneDrawer.spec.js`.
  📮 **Alla sessione DB**, nella lista 53 di `ui.lista_colonna`:
  * la riga nuova nasce con `ordinabile = t`: col valore `f` il presidio `test_seed_offre_tutto_cio_che_il_backend_sa_ordinare`
    fallisce, perché la whitelist la conosce già;
  * la colonna 609 (`eccedenza_cliente`) ha ancora `etichetta` «Eccedenza cliente»: va portata a «Posizione netta cliente»,
    come la chiave i18n.
* **R-G4a-4** — corretti il commento di `get_saldo_documento` e i punti della pagina API. In più è corretta la descrizione di
  `chi_e_in_credito` (pagina API e OpenAPI), che legava il verso al tipo di documento: lo dice il segno del residuo.
* **Portale** — nessuna pagina del portale mostra `in_lavorazione`.
* **Guida** `gestione-dei-pagamenti`: coerente, già aggiornata col giro 4a.

## 19. Il giro 4b — gli atti di sistemazione

Una **sistemazione** decide che fine fa un'eccedenza: la si rimborsa, la si compensa con un altro documento, la si riporta su
una fattura futura. Oggi la decisione si può prendere due volte sullo stesso denaro, e il riporto non arriva al cliente. I
fatti qui sotto sono provati con un caso costruito sullo scratch il 2026-12-15 (§16); dopo il 4a i corpi degli atti sono gli
stessi.

### 19.1 Le decisioni già prese

* **D-G4-1 (a)** (Tid, 2026-12-15): si riporta solo su una fattura **ancora modificabile**. Su una già emessa la conferma
  rifiuta e indica la compensazione, che è lo strumento per due documenti fermi.
* **D-G4-2 (a)** (Tid, 2026-12-15): il credito riportato **può superare** il totale della destinazione. La condizione 7 di
  `vendite.fn_assign_numero_fattura` confronta la natura con `totale_doc` e non più con `totale_a_pagare`: la natura è
  fiscale, il credito riguarda solo come si salda. Vale nei due versi, anche per una nota di credito con un debito riportato
  più grande. Rivede la condizione del 2026-08-18.
* **S-D5**: sulla destinazione di una compensazione non si forza. È una decisione interna, non un fatto del mondo: si
  rifiuta con un codice nuovo.

### 19.2 Che cosa si costruisce

**La conferma** (`pagamenti.fn_conferma_sistemazione`):

* **S-D1** — legge l'eccedenza **disponibile** da `pagamenti.fn_get_eccedenze_fatture` e perde la sua copia della regola. Oggi
  due compensazioni da 100 sulla stessa eccedenza di 100 si confermano tutte e due. Con la stessa modifica si confermano i
  documenti a totale zero, che l'elenco già mostra. ⛔ Non «saldo meno in lavorazione meno i fondi»: in quella somma un
  incasso nuovo annulla una compensazione già decisa, e il riporto si conta due volte (§16.2).
* **I lucchetti**: origine e destinazione insieme, con `fn_prendi_lucchetti_fatture`, prima di leggere. ⛔ Non `FOR UPDATE`:
  non aspetterebbe chi usa la fila dei lucchetti.
* **S-D5** — lo spazio e il verso della destinazione, con `script.fn_check_importo_in_capienza`. Oggi 100 si compensano su un
  documento che ne deve 10, senza segnale.

**Il riporto intero** (S-D2). Cambiare il solo segno non basta: l'eccedenza scende e il credito sparisce, perché nessuno
scrive la riga sulla fattura di destinazione. Servono insieme, nella stessa transazione:

* il fondo col segno giusto, `sign(saldo) * abs(importo)`: il negativo è il credito riportato;
* la riga in `vendite.fatture_fondi_fattura` sulla destinazione, e il ricalcolo della fattura;
* la colonna nuova `fondo_source_id` su `vendite.fatture_fondi_fattura`, scritta da **tutti e due** gli scrittori (la
  conferma e `vendite.fn_applica_fondi_fattura`). `vendite.fn_applica_cancellazione_fondo_fattura` cancella per quella: oggi
  cancella per coppia destinazione e origine, e con due riporti fra le stesse fatture annullarne uno toglie tutti e due;
* l'annullo, che dopo aver tolto la riga ricalcola la destinazione;
* D-G4-1 e D-G4-2, con la guida `fatturazione` e la pagina di `fn_assign_numero_fattura`.

Col segno giusto la parte disponibile conta il riporto senza altre modifiche.

**I vincoli di `sistemazioni`** (S-D13): `CHECK (importo > 0)` al posto di «diverso da zero», perché ogni lettore usa già il
valore assoluto; l'indice su `fattura_destinazione_id`, che non c'è, si decide nella politica degli indici delle FK
(`dbops.fk_index_policy`) e non con un `CREATE` a mano.

**I lucchetti ordinati e le richieste del BE** (§15.8, §15.11):

* `vendite.fn_sync_contabili_fondo_fattura` prende i lucchetti delle fatture uno alla volta, nell'ordine degli atti: con un
  ripensamento contemporaneo i due possono fermarsi a vicenda. Li prende tutti prima, con `fn_prendi_lucchetti_fatture`.
* **R-DB-5** — `da-rate/` crea le righe in ordine di `fattura_id`, il ripensamento prende i lucchetti in ordine di
  `hashtext(fattura_id)`: stesso rischio. Il BE non può rimediare, perché il building block è riservato al proprietario.
  Serve una porta che prenda i lucchetti di tutte le fatture prima del giro, o un verbo che riceva l'elenco delle righe. Si
  sceglie al disegno. È letto sul codice, non provato con due sessioni.
* **R-DB-6** — una riga con la fattura e importo **zero** riceve prima la domanda della capienza, confermabile, e solo dopo il
  rifiuto vero. `trgfn_vendite_contabili_righe_guard_rata` deve tacere sullo zero, come già fa sul `NULL`.
* Riscrivendo `fn_applica_fondi_fattura`, si corregge il commento nel corpo che chiama `VOLATILE` la funzione della capienza.

### 19.3 I pgTAP da costruire

* Due atti sulla stessa eccedenza: il secondo si rifiuta. Con un incasso nuovo in lavorazione, pure.
* La compensazione oltre lo spazio della destinazione, e nel verso sbagliato.
* Il documento a totale zero con un residuo: si conferma.
* Il riporto **fino alla registrazione della distinta del fondo**: l'eccedenza scende, la destinazione scala. Il test di oggi
  si ferma alla nascita del fondo, e per questo era verde.
* Due riporti fra le stesse fatture, annullato uno: l'altro resta.
* Il riporto su una fattura emessa: si rifiuta. Il credito più grande del totale: la fattura si numera.
* Tutti asseriti **per codice** (§22, area D).

### 19.4 Che cosa andrà al team BE/FE

La richiesta si scrive al disegno. Si sa già che conterrà:

* i codici d'errore nuovi della conferma, ognuno con la sua chiave i18n;
* una domanda: che cosa scrivono l'**XML** e la **stampa** per una fattura con `totale_doc` positivo e `totale_a_pagare`
  negativo. Il design delle note di credito prevedeva `abs()` sull'importo: qui farebbe risultare un debito;
* la forma di R-DB-5, se è una porta che il BE deve chiamare.

### 19.5 Prima di scrivere

* **Guide**: `gestione-dei-pagamenti` (il blocco «non copre» delle eccedenze si toglie quasi tutto), `fatturazione` (la
  condizione 7). `termini-di-pagamento` e `architettura-permessi-e-autorizzazioni` da rileggere.
* **Censimenti**: chi scrive e chi ricopia `vendite.fatture_fondi_fattura` (clone, revisione, lotto), prima di aggiungere la
  colonna; chi legge il segno dei fondi; i pgTAP che scrivono `sistemazioni` con un importo negativo.
* **Da misurare**: i tempi di `vw_eccedenze_da_sistemare` su molti documenti.
* **Limite conosciuto**, dal giro 3: se una fattura ancora in bozza cambia cliente fra l'atto e la registrazione, la distinta
  `GENERATA` resta ferma finché il cliente non torna quello di prima. Il messaggio propone di riabbinare la riga, e lì non si
  può (§15.9).

## 20. Il giro 5 — le anagrafiche

I canali d'incasso (`enti_incasso`), i centri di riscossione, i due cataloghi degli stati e i mandati SEPA. Il canale porta il
conto, e il conto decide di quale azienda è ogni sua distinta: chi lo sposta cambia il perimetro di distinte già scritte.

Riletto sul catalogo di dbdev il 2026-12-16: l'app ha ancora `INSERT`, `UPDATE` e `DELETE` su `enti_incasso`, l'ultima tabella
del dominio che scrive da sé.

### 20.1 Le decisioni già prese (Tid, 2026-12-13)

| Domanda | Decisione |
| --- | --- |
| **Q2** — i tre cataloghi nel pannello | Centri e stati li scrive solo il **SUPER_ADMIN**; l'operatore li legge (§8.2) |
| **Q3 (a)** — un canale con una storia | Si **ritira** (`obsoleto_dal`) e non si spegne; il ritiro chiede nessuna distinta non finale. Il centro resta com'è, e la pagina lo dice |
| **Q4 (b)** — un canale cambia conto o centro | Solo finché nessuna distinta lo nomina |
| **Q5** — la forma del canale | La filiale si deriva dal conto; il codice è unico per azienda; il ruolo è nullo fuori da `PSP` |
| **Q7 (b)** — il mandato SEPA cambia conto | Ammesso con lo stesso UMR; la storia la tiene lo storico, e i testi smettono di promettere l'IBAN della firma |

### 20.2 Che cosa si costruisce

* **`enti_incasso` in sola lettura**, coi verbi di creazione, modifica e ritiro. È l'ultimo pezzo di Q1 (a).
* **S-A1** (Q2) — oggi i tre cataloghi sono nel pannello con le bandiere scrivibili e le righe nuove ammesse. Accendere
  `is_registrabile` su `BOZZA` registra senza validare; spostare `is_fondo_fattura` riscrive all'indietro l'incassato. La
  proposta della sessione DB: una bandiera su `config.tabelle_gestibili` che fa chiedere a `config.fn_pannello_scrivi` il
  SUPER_ADMIN. Così la schermata resta e il guard è uno solo. Vale anche per le colonne arrivate dopo il censimento
  (`nascita_ammessa`, `is_registrata`, `ha_movimento`, `codice_interno_alla_registrazione`). Il lucchetto di `codice_interno`
  resta anche per il SUPER_ADMIN.
* **S-A3** — resta metà: l'indice unico su `codice_interno` c'è; il loader `20260213-05` ha ancora per chiave `codice`, quindi
  un codice rinominato si scontra col ricaricamento del CSV.
* **S-A4, S-A5** (Q3, Q4) — il ritiro del canale, e il lucchetto su conto, centro e tipo quando c'è storia. Il guard del PSP
  conta i canali non ritirati. I lucchetti si dichiarano al presidio dell'immutabilità.
* **S-A6** — il guard del conto controlla solo l'uso `INCASSO`: deve pretendere che il legame sia di un'azienda nostra, o
  il canale nasce e ogni sua distinta fallisce dopo. Completa D5.
* **S-A7** — `enti_incasso` senza guard di scope: fuori perimetro risponde un errore di permesso invece di uno di dominio. Coi
  verbi lo rimette il verbo; si decide al disegno se il guard serve ancora.
* **S-A8** — `centro_riscossione_id` obbligatorio, e mai un centro interno (fondo, compensazione).
* **S-A9, S-A10, S-A15** (Q5) — filiale, unicità del codice, ruolo. Oggi l'unicità è su tutto il database e il rifiuto rivela
  il codice di un'altra azienda.
* **S-A12** (Q7) — il trigger fa già la cosa decisa; restano falsi i testi (M15, §21).
* **S-A14** — `enti_incasso` senza storico: si storicizza.
* **S-G12**, ritirata: si conferma con un caso eseguito come `zeroerp_app` che il ramo `num_nulls(…) = 1` della policy fa
  parlare il `NOT NULL` sul canale senza conto.

⛔ **S-A13 non entra**: i controlli del mandato (appartenenza al cliente, unicità dell'UMR, date) nascono col verbo del
cantiere SDD. La tabella oggi è in sola lettura.

**«Garanzie ritirate»**: la sezione si scrive al disegno per Q4 (b) e Q7 (b), coi lettori di ciò che smette di essere fermo.

### 20.3 Che cosa andrà al team BE/FE

* `enti_incasso_service.crea_ente_incasso` e `aggiorna_ente_incasso` (`ApiEntiIncasso`, `ApiEnteIncassoDetail`) passano ai
  verbi: oggi fanno `INSERT` e `UPDATE` di 11 colonne, `attivo` compreso (§10.2).
* Il form del canale perde la filiale e guadagna il ritiro.
* I form del pannello sui tre cataloghi diventano in sola lettura per chi non è SUPER_ADMIN.
* I codici d'errore nuovi, con le chiavi i18n.

### 20.4 Prima di scrivere

* **Guide**: `gestione-dei-pagamenti` (i «non copre» del centro e del canale), `gestione-conti-bancari`,
  `architettura-permessi-e-autorizzazioni`, `uso-di-obsoleto`.
* **Da chiedere a Tid al disegno**: se la bandiera del SUPER_ADMIN si accende anche su `config.termini_pagamento`. È nel
  pannello con le colonne di calcolo scrivibili anche su un termine in uso, ed è la stessa domanda di Q2 fuori da questo
  schema (§9.2).

## 21. Il giro dei metadati

I `COMMENT` si riscrivono interi, al presente, secondo `linee-guida-sql.md` §5d, dopo i giri di codice: un oggetto che il 4b o
il 5 riscrive prende lì il suo testo nuovo. Riletto sul catalogo di dbdev il 2026-12-16.

**Dicono ancora il falso** (la numerazione M è del §7; M3 è chiusa per la funzione ritirata):

| # | Dove | Che cosa |
| --- | --- | --- |
| M1 | `vendite_contabili.codice` | «`VC_` + istante, lo compone il `DEFAULT`»: è il numero di registro `DIS-…` |
| M2 | `trgfn_vendite_contabili_lotti_guard_sistemazione` | «Distinta interna, visibile a tutti»; «tutte e tre le destinazioni»: il riporto non genera distinta |
| M3 | `script.fn_check_riga_contabile_eliminabile` | «Stessa catena di scope (via contabile)»: la funzione è ritirata |
| M6 | `trgfn_vendite_contabili_righe_marca_fondo_eseguito`, `COMMENT` e corpo | «Quella tabella non ha RLS»: ce l'ha |
| M9 | `trgfn_vendite_contabili_righe_guard_stato_dati`, `vendite_contabili_righe_stati.richiede_abbinamento` | «Quando arriverà `scadenza_id`»: c'è |
| M10 | `fn_annulla_sistemazione` | Attribuisce al guard di transizione ciò che fa `guard_atto_terminale`. Nomina anche la correzione guidata, ritirata. Lo riscrive il 4b |
| M12 | `sistemazioni.stato` | «I due esiti sono terminali»: c'è il varco del riporto |
| M14 | Le due matrici e i loro `meta` | `ABBINATA → DA_ABBINARE` è spenta; `DA_ATTRIBUIRE` manca dal percorso della riga |
| M15 | `sepa_mandati.iban_snapshot`, `anagrafiche.trgfn_sepa_mandati_guard` | «Resta quello con cui il mandato è nato» (Q7 (b)) |
| M16 | `trgfn_vendite_contabili_righe_guard_contenuto` | «Sotto una `CHIUSA` l'importo resta modificabile»; nomina la tardiva, ritirata |
| M17 | `vendite.fn_genera_scadenze_fattura` | «Una riga senza rata non incontra nessuna capienza»; e «base negativa = zero rate» accanto a «una rata» |

Già corrette dai giri, riscrivendo l'oggetto: M4, M5, M7, M8, M11, M13.

**Con marcatori** (nomi di brief, sigle, date): 10 funzioni, la tabella `sistemazioni` e le due matrici, le viste `vw_rate_fuori_capienza` e
`vw_saldi_rate`, l'indice `uq_centri_riscossione_compensazione`, 20 colonne, le più fitte su `vendite_contabili` e
`vendite_contabili_righe`. L'elenco si rigenera dal catalogo all'inizio del giro.

**Senza `COMMENT`**: `sistemazioni.user_esecuzione`; `id`, `stato_da_id`, `stato_a_id`, `attivo` delle due matrici; le colonne
d'audit di tutte le tabelle.

## 22. I presidi

Codici d'errore che nessun pgTAP asserisce **per codice**: un test che controlla solo «solleva qualcosa» passerebbe anche con
un altro errore. Lo strumento è `dbops.fn_pgtap_codice_errore`. Cercati per nome sui file pgTAP il 2026-12-16.

| Area | Codici | Chi li porta |
| --- | --- | --- |
| Canali e mandati | `E_ENTE_INCASSO_PSP_SOGGETTO_RUOLO_OBBLIGATORIO`, `E_ENTE_INCASSO_PSP_RUOLO_NON_PSP`, `E_ENTE_INCASSO_PSP_NON_CENSITO`, `E_ENTE_INCASSO_CONTO_NON_DI_INCASSO`; `E_DATA_ERRATA` di `sepa_mandati` (dal §6.6, non ricontrollato) | giro 5 |
| Sistemazioni | `E_SISTEMAZIONE_NON_CONFERMABILE`, `E_SISTEMAZIONE_ECCEDENZA_INSUFFICIENTE`, `E_SISTEMAZIONE_DOCUMENTI_INCOERENTI`, `E_SISTEMAZIONE_MOTIVO_OBBLIGATORIO`, `E_SISTEMAZIONE_TRANSIZIONE_NON_AMMESSA`, `E_SISTEMAZIONE_RIPORTO_NON_POSSIBILE`; `E_CONFIG_MANCANTE` nella conferma (dal §6.6, non ricontrollato) | giro 4b |
| Distinta e righe | `E_CONTABILE_RIAPERTURA_NON_MANUALE`, `E_CONTABILE_SISTEMAZIONE_CON_LOTTO`, `E_CONTABILE_DATI_OBBLIGATORI`, `E_CONTABILE_STATO_NON_CONFIGURATO`, `E_RIGA_CONTABILE_ABBINAMENTO_INCOMPLETO`, `E_RIGA_CONTABILE_TRANSIZIONE_NON_AMMESSA` | passo 10 |

Senza test di comportamento al censimento: il blocco dello spegnimento di canali e centri (giro 5), `chk_sepa_mandati_date`, il
lucchetto di `codice_interno` sui due cataloghi.

## 23. La chiusura

* [ ] La suite pgTAP intera, una volta (Tid).
* [ ] Il collaudo a video con un operatore: i giri BE/FE dell'elenco degli incassi da risolvere, del ripensamento con la
  forzatura e delle righe dai verbi non l'hanno avuto (§14.19, §14.19-bis, §15.10). Il copione
  `collaudo-in-app-incassi-distinte-e-sistemazioni` è precedente al ripensamento: va aggiornato prima.
* [ ] Nel brief degli incassi si marcano, col rimando, le decisioni **completate** (D14-c, R-16.1, la regola del nucleo Q-A/γ) e
  quelle **revocate**: C-4, D20-b, D3-a (da Q8 (d)), la parte di D12-d sul cliente della riga (da Q12 (a)). D8 è stantia: la
  nota di credito ha una rata dal 2026-09-17, i rimborsi esistono dal 2026-08-22. La chiude Tid.
* [ ] I residui in un brief nuovo in `work-in-progress/`, con un rimando breve nel registro. Candidati trovati lavorando, fuori
  da questo schema: la forma della guida `numerazione-documenti-e-codici` (niente «Vedi anche», link ai brief); le soglie del
  minimo dei fondi, che la guida `fatturazione` non porta; `script.fn_stato_scadenza_id` senza Scopo né firma (§2, §9.2, §9.3).
* [ ] La voce in `.codex/PROJECT_CONTEXT.md` si toglie, e questo documento va in `work-done/2026/` accanto alla storia.
