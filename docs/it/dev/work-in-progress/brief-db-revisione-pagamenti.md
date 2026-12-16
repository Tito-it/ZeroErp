# Brief DB — Revisione dello schema `pagamenti`: ciò che resta da fare

## ⏭️ Chi riparte — aggiornato al 2026-12-16

**Riparte la sessione DB**, col giro 5, le anagrafiche (§20). Le ricadute BE/FE del giro 4b sono fatte, riviste e
committate il 2026-12-16 (§19.10, `dev/backend-tid`). Nella risposta c'è una nota per la sessione DB (📮).
Il giro 4b è chiuso lato DB: i changeSet `20261214-98 … 20261215-14` e `20261216-06 … -09` e la colonna `eccedenza_disponibile`
della lista 53 (§18, R-G4a-3) sono applicati il 2026-12-16 da Tid, su scratch e dbdev, con i pgTAP verdi e la doc rigenerata.
Le quattro ricadute BE/FE del giro 4a sono fatte e committate il 2026-12-16 (`dev/backend-tid`).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | team BE/FE | ✅ R-G4a-1 … R-G4a-4 (2026-12-16): la posizione netta, i documenti a totale zero, la colonna nuova, i testi | §18 | — |
| 2 | sessione DB, poi Tid | ✅ La colonna `eccedenza_disponibile` nella lista 53, accesa nel preset, e l'etichetta della 609: applicate il 2026-12-16 | §18, R-G4a-3 | — |
| 3 | sessione DB | ✅ Giro 4b, il disegno di dettaglio (2026-12-16) | §19.6 … §19.11 | — |
| 4 | **Tid** | ✅ D-G4b-1 (a), D-G4b-2 (a), D-G4b-3 (a) e il via alla costruzione (2026-12-16) | §19.8 | — |
| 5a | sessione DB | ✅ Giro 4b, la costruzione: 16 changeSet, CSV, pgTAP, guide, prove (2026-12-16) | §19.12 | — |
| 5b | Tid | ✅ Apply (4b e i CSV di R-G4a-3), pgTAP verdi, doc rigenerata (2026-12-16). `/verifica-db` e commit (2026-12-16, §19.14) | §19.12 | 5a |
| 5c | sessione DB, poi Tid | ✅ Le dodici funzioni del blocco in join: tre changeSet, presidio, regola nelle linee guida, prove, apply, pgTAP verdi, doc e commit (2026-12-16) | §19.13 | — |
| 5d | sessione DB, poi Tid | ✅ La corsa su «cancella il fondo»: un changeSet, provato con due sessioni; apply, pgTAP verdi, doc e commit (2026-12-16) | §19.14 | — |
| 6 | team BE/FE, poi Tid | ✅ Le ricadute del 4b: R-G4b-1 … R-G4b-6, con revisione e commit (2026-12-16) | §19.10 | — |
| 7 | **sessione DB** ⏭️, poi Tid | Giro 5, le anagrafiche: disegno, via, costruzione, apply. Non dipende dal 4b | §20 | — |
| 8 | team BE/FE | Le ricadute del giro 5: i canali dai verbi, i form del pannello | §20.3 | 7 |
| 9 | sessione DB | Il giro dei metadati (`COMMENT`) | §21 | 5, 7 |
| 10 | sessione DB | I presidi che nessun giro ha portato | §22 | 5, 7 |
| 11 | Tid, sessione DB | La chiusura: suite intera, collaudo a video, residui, archiviazione | §23 | 1 … 10 |

**Decisioni aperte di Tid:** nessuna sul 4b. Quelle già prese per i giri rimasti sono al §19.1, al §19.8 e al §20.1.
**Da committare:** le ricadute BE/FE del giro 4b, su `dev/backend-tid`. Il giro 4b è su `dev/db-tid` dal 2026-12-16, da pushare. Il giro 4a lato DB è nella PR #480, le sue
ricadute BE/FE nella PR #481.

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
* [x] Le ricadute BE/FE del giro 4a (§18), 2026-12-16; la riga di catalogo della colonna è applicata (passo 2)
* **Giro 4b** (§19)
  * [x] Il disegno di dettaglio, con le guide e il censimento degli scrittori di `vendite.fatture_fondi_fattura` (2026-12-16,
    §19.6 … §19.11)
  * [x] D-G4b-1, D-G4b-2 e D-G4b-3 (Tid, 2026-12-16)
  * [x] Il via di Tid e il range (2026-12-16)
  * [x] La costruzione e la prova sullo scratch, coi casi del §19.3 (2026-12-16, §19.12)
  * [x] Apply, pgTAP, doc rigenerata (Tid, 2026-12-16)
  * [x] `/verifica-db` (2026-12-16, §19.14)
  * [x] Commit (2026-12-16)
  * [x] Le dodici funzioni del blocco in join: costruzione e prove (2026-12-16, §19.13)
  * [x] La corsa su «cancella il fondo»: costruzione e prove (2026-12-16, §19.14)
  * [x] Apply di `20261216-06 … -09`, pgTAP, doc rigenerata, commit (Tid, 2026-12-16)
  * [x] Le ricadute BE/FE (§19.10), 2026-12-16; il commit è di Tid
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

  ✅ **Risposta della sessione DB (2026-12-16)**: fatto nei CSV di `80_data/sql/ui`, senza changeSet nuovi (li ricaricano i
  mirror). In `lista_colonna.csv` la colonna **1282**, con `ordinabile = t`, ordine 45 (subito dopo «Eccedenza») e priorità
  91; la 609 ora dice «Posizione netta cliente». In `lista_preset_colonna.csv` la 1282 è **accesa** nel preset 53 (decisione
  di Tid): fuori dal preset sarebbe nata spenta. Provato sullo scratch in `ROLLBACK`, coi trigger veri. Il modulo
  `test_liste_configurabili_seed` non è stato lanciato (sul server DB non c'è la venv del backend): lo fa la CI. Guida
  `configurazione-liste`: coerente.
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

⚠️ Completato dal disegno di dettaglio (§19.6 … §19.11), che corregge tre punti: i lucchetti del riporto, l'indice di S-D13 e
l'ordine del ricalcolo. Dove i due divergono vale il disegno.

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

### 19.6 Il disegno di dettaglio: che cosa si è visto (2026-12-16)

Riletti sul catalogo i corpi vivi della conferma, dell'annullo, degli scrittori dei fondi, del ricalcolo, del generatore delle
rate e della numerazione. I fatti 🧪 sono provati sullo scratch, in `ROLLBACK`, da proprietario, coi corpi di oggi: fattura
d'origine da 100 con 200 registrati, destinazione da 500 in bozza col suo piano rate, riporto di 30.

**Cinque difetti che il §19.2 non aveva:**

* **S-E1** 🧪 **Il ricalcolo non rifà il piano rate.** `fn_ricalcola_totali_fattura` porta la destinazione a 470, le rate restano
  a 500. Su una destinazione col piano già generato la numerazione si ferma (condizione 3). La conferma e l'annullo devono
  rigenerarlo.
* **S-E2** 🧪 **Un piano rate con un incasso non si rigenera, e lo dice un errore grezzo.** Se una rata della destinazione ha un
  movimento o una riga, il `DELETE` di `fn_genera_scadenze_fattura` si ferma su `fk_vendite_movimenti_scadenza`. Vale già oggi
  per il lotto; col riporto diventa un gesto dell'operatore.
* **S-E3** 🧪 **Il fondo annullato dal sync lascia il credito al cliente, e la sua riga si registra lo stesso.** Se la sorgente
  risulta coperta, `fn_sync_contabili_fondo_fattura` porta il fondo ad `ANNULLATO`. Ma la riga in `fatture_fondi_fattura` resta, la
  figlia tiene i suoi -30, e resta viva anche la riga contabile da -30, abbinata sotto una distinta già validata. Riguarda
  anche i fondi **automatici**, oggi.
* **S-E4** 🧪 **«Cancella il fondo» non ricalcola la figlia.** Dopo la primitiva i fondi valgono 0 e il totale resta 470. È
  lo stesso difetto dell'annullo, sul verbo pubblico `vendite.fn_cancella_fondo_fattura`.
* **S-E5** 🧪 **Due documenti in valute diverse si compensano.** `trgfn_sistemazioni_guard_dati` confronta cliente e azienda, non la
  valuta. I fondi automatici la pretendono uguale.

**Uno letto sul codice, non provato con due sessioni:**

* **S-E6, il lucchetto della fila non basta per il riporto.** La fila (`fn_prendi_lucchetti_fatture`) mette in ordine chi legge lo
  spazio, non chi cambia lo **stato** della destinazione: fra il controllo «è modificabile» e la scrittura, un'altra sessione
  può portarla oltre la soglia. Serve anche il lucchetto sulla riga della fattura, e va preso **prima** della fila: il ricalcolo
  aggiorna la fattura e poi, dal sync, entra in fila. Nell'ordine opposto i due si fermano a vicenda.

**Vicoli ciechi**, da non riprovare:

* Un importo con tre decimali non è un difetto: la colonna di `sistemazioni` arrotonda da sé ai centesimi (20,005 si
  conferma come 20,01). Nessun `CHECK` sui centesimi.
* `EMESSA` non vuol dire numerata: è pre-fiscale, e il numero arriva con `DEFINITIVA`. La soglia di D-G4-1 resta
  `congela_fiscale`, la stessa che usa `fn_check_fondo_cancellabile` per l'annullo.
* L'indice su `sistemazioni.fattura_destinazione_id` (S-D13) è già deciso in `dbops.fk_index_policy`: `SENZA_INDICE`, dal
  2026-08-22. Nessun lettore nuovo filtra per quella colonna: resta così.

**Il censimento di `vendite.fatture_fondi_fattura`**: nel database un solo scrittore (`fn_applica_fondi_fattura`), un solo
cancellatore (`fn_applica_cancellazione_fondo_fattura`), un solo lettore (`fn_get_totale_fondi_fattura`). Nessun clone e
nessuna revisione la ricopia, e il backend non la scrive. Tre pgTAP ci inseriscono a mano: `test-fondo-fattura-cancellazione`,
`test-fattura-utils-critical-termini`, `test-rls-fatture-residuo`.

### 19.7 Le forme

**La colonna.** `vendite.fatture_fondi_fattura.fondo_source_id`, FK verso `fatture_fondi_fattura_source`, `UNIQUE`: un fondo si
applica una volta sola, e l'indice della FK è quello. **Nullable**, perché la tabella ammette già un fondo senza provenienza
(`riferimento_fattura_id` è nullable). Le righe esistenti si agganciano per destinazione, origine e tipo, solo dove la
corrispondenza è unica. La primitiva cancella per questa colonna, e la coppia sparisce.

**Il riallineamento della figlia, una sede sola.** Funzione nuova `vendite.fn_riallinea_figlia_fondo(p_fattura_id)`, riservata al
proprietario. La chiamano in tre: conferma, annullo, «cancella il fondo». Ricalcola i totali se la fattura li ha già, e
rigenera le rate se la testata ha un termine di pagamento (corretto alla costruzione: §19.12). Se non li ha ancora, li farà il lotto, che legge già i fondi. Il reset del lotto non la
chiama: quella fattura sta per essere cancellata.

**Il sync prima dei totali** (S-E3). `fn_ricalcola_totali_fattura` chiama il sync **in testa**, e poi somma i fondi: il sync non
legge i totali della figlia. Quando annulla un fondo automatico, il sync toglie anche la riga applicata e la riga contabile.
Così il totale nasce già senza quel credito. Per il riporto decide D-G4b-1.

**Il piano rate impegnato** (S-E2). Il rifiuto sta in `fn_genera_scadenze_fattura`, prima del `DELETE`, col codice nuovo
`E_SCADENZE_RATE_IMPEGNATE`: conferma, annullo e lotto lo ereditano (alla costruzione il rifiuto traduce la FK: §19.12). Contano tutte le righe che puntano una rata, anche
scartate o spente, perché la FK le conta tutte.

**La conferma**, nell'ordine:

1. permesso, GUC spente, atto `FOR UPDATE`, perimetro, stato `BOZZA` (come oggi);
2. solo per il riporto: la fattura di destinazione `FOR NO KEY UPDATE`, e la soglia `congela_fiscale`. Oltre la soglia si rifiuta
   e si indica la compensazione (`E_SISTEMAZIONE_DESTINAZIONE_CONGELATA`);
3. `fn_prendi_lucchetti_fatture` su origine e destinazione insieme;
4. l'eccedenza **disponibile** da `fn_get_eccedenze_fatture` (S-D1). L'errore resta `E_SISTEMAZIONE_ECCEDENZA_INSUFFICIENTE`, e
   dice la parte disponibile;
5. compensazione: il residuo della destinazione (saldo meno in lavorazione) passa da `script.fn_check_importo_in_capienza`.
   Un totale non ancora calcolato è «nessuno spazio», non un via libera. Codice nuovo
   `E_SISTEMAZIONE_DESTINAZIONE_NON_CAPIENTE` (S-D5), senza forzatura;
6. riporto: il fondo con `sign(saldo) * abs(importo)`, la riga sulla destinazione col suo `fondo_source_id`, poi il
   riallineamento;
7. l'atto a `CONFERMATA`. ⚠️ Nel riporto va scritto **prima** del riallineamento, perché il sync deve trovare il fondo già
   trattenuto dal suo atto.

**L'annullo** prende gli stessi lucchetti nello stesso ordine, cancella il fondo con la primitiva e riallinea la destinazione.

**Il sync** prende in testa, con una chiamata sola, i lucchetti di tutte le sorgenti della figlia.
**Limite dichiarato:** un lotto ricalcola molte fatture in una transazione, e fra una e l'altra l'ordine non è globale. Lo
stallo è possibile contro una conferma sulla stessa figlia: PostgreSQL ne ferma uno con un errore, e il gesto si ripete.

**La numerazione** (D-G4-2): la condizione 7 legge `totale_doc`. Le altre sei non cambiano: 3, 4 e 6 restano vere perché il
riallineamento rifà totali e rate.

**La riga a zero** (R-DB-6): il guard della rata tace su un importo zero, dopo la coerenza e prima della capienza.

**R-DB-5: una porta, non un verbo con l'elenco.** `da-rate/` ha un esito **per riga** (D19-d): le buone entrano, le altre tornano
col loro errore. Un verbo unico sull'elenco romperebbe quel contratto. La porta è `pagamenti.fn_prenota_fatture_distinta(p_contabile_id,
p_fattura_ids)`: permesso `TUTTO` sull'area, distinta nel perimetro e bloccata **per prima** (come fa `fn_crea_riga_contabile`),
poi i lucchetti delle fatture. Le fatture fuori perimetro si ignorano in silenzio: il rifiuto lo dà il verbo della riga. Il
BE la chiama prima del giro, nella stessa transazione.
La transazione unica c'è solo con l'idempotenza forte accesa (`DJANGO_API_STRONG_IDEMPOTENCY_ENABLED`, letto il 2026-12-16). Con
l'interruttore spento ogni riga è una transazione a sé: lo stallo non si presenta, e la porta non serve e non fa danno.

**Il `CHECK` di S-D13**: `importo > 0` al posto di `importo <> 0`. Se una macchina ha un atto negativo, il changeSet si ferma e lo
dice: non si converte in silenzio un atto che può essere terminale.

### 19.8 Le decisioni per Tid — ✅ prese il 2026-12-16: (a), (a), (a)

**D-G4b-1 — il credito di un riporto confermato sparisce dall'origine: che cosa succede?** Capita se, dopo la conferma, l'incasso
in più viene ripensato su un'altra fattura. Oggi il fondo cade da solo e l'atto resta `CONFERMATA` (S-E3).

* **(a), raccomandata: il riporto regge.** Il sync non tocca un fondo trattenuto da una sistemazione. Registrando, l'origine torna a
  debito, e quel debito si vede come ogni altro. Chi vuole disfarlo annulla l'atto, finché la destinazione è modificabile. Una
  decisione di una persona la disfa una persona.
* (b) il riporto cade insieme al suo atto, da solo, durante un ricalcolo: l'operatore lo scopre dal registro.

**D-G4b-2 — che data ha la distinta di un riporto?** Oggi il sync le dà la data della **fattura d'origine**, pensata per i fondi
automatici, che nascono dalla fattura appena prima. Un riporto può arrivare un anno dopo.

* **(a), raccomandata: il giorno della conferma** (`data_assegnazione` del fondo), come rimborso e compensazione. Le tre strade dicono
  la stessa cosa, e un ricalcolo non sposta la data. I fondi automatici restano come oggi.
* (b) la data della fattura d'origine, per tutti i fondi: un movimento di oggi risulta di un periodo passato.

**D-G4b-3 — due documenti in valute diverse si sistemano fra loro?** (S-E5)

* **(a), raccomandata: no**, né compensazione né riporto. Lo dice il guard alla nascita dell'atto, con
  `E_SISTEMAZIONE_VALUTE_DIVERSE`. Un cambio pretende un tasso e una differenza, che qui non esistono.
* (b) sì, alla pari: 20 euro coprirebbero 20 dollari.

### 19.9 Il piano dei file

⚠️ Superato dall'elenco vero al §19.12: i file sono 16, e i `COMMENT` stanno con le funzioni.

Nell'ordine di esecuzione, circa 17 changeSet. I codici d'errore nuovi vanno nei CSV, senza changeSet.

| # | Dove | Che cosa |
| --- | --- | --- |
| 1 | `00_schema/vendite` | `fondo_source_id`, l'aggancio delle righe esistenti, FK e `UNIQUE` |
| 2 | `00_schema/pagamenti` | `CHECK (importo > 0)` su `sistemazioni` |
| 3 | `20_code/vendite` | `fn_genera_scadenze_fattura`: il piano impegnato |
| 4 | `20_code/vendite` | `fn_applica_fondi_fattura`: scrive la colonna; il commento su `VOLATILE` |
| 5 | `20_code/vendite` | `fn_sync_contabili_fondo_fattura`: lucchetti in testa, annullamento intero, D-G4b-1, D-G4b-2 |
| 6 | `20_code/vendite` | `fn_ricalcola_totali_fattura`: il sync in testa |
| 7 | `20_code/vendite` | `fn_applica_cancellazione_fondo_fattura`: per `fondo_source_id` |
| 8 | `20_code/vendite` | `fn_riallinea_figlia_fondo` (nuova) |
| 9 | `20_code/vendite` | `fn_cancella_fondo_fattura`: riallinea |
| 10 | `20_code/vendite` | `fn_assign_numero_fattura`: la condizione 7 |
| 11 | `20_code/pagamenti` | `trgfn_sistemazioni_guard_dati`: D-G4b-3 |
| 12 | `20_code/pagamenti` | `trgfn_vendite_contabili_righe_guard_rata`: lo zero |
| 13 | `20_code/pagamenti` | `fn_conferma_sistemazione` |
| 14 | `20_code/pagamenti` | `fn_annulla_sistemazione` |
| 15 | `20_code/pagamenti` | `fn_prenota_fatture_distinta` (nuova) |
| 16-17 | `20_code` | I `COMMENT` delle tabelle e delle funzioni che cambiano contratto |

Quattro codici nuovi: `E_SISTEMAZIONE_DESTINAZIONE_CONGELATA`, `E_SISTEMAZIONE_DESTINAZIONE_NON_CAPIENTE`,
`E_SISTEMAZIONE_VALUTE_DIVERSE`, `E_SCADENZE_RATE_IMPEGNATE`.

**pgTAP in più rispetto al §19.3**, uno per ogni S-E: le rate seguono il totale dopo conferma e annullo; il piano impegnato si
rifiuta per codice; il fondo automatico annullato dal sync non lascia né credito né riga; «cancella il fondo» riallinea; le valute
diverse; l'importo zero arriva al suo rifiuto; la destinazione senza totali e senza rate si conferma e il lotto la completa.
Da adeguare: `test-sistemazione-annullo-riporto` (il caso 2 verifica il segno) e i tre che inseriscono a mano nella tabella.
Con due sessioni vere, fuori da pgTAP: S-E6 e R-DB-5.

**Garanzie ritirate:** nessuna. Cambia un'identità: `natura = NOTA_CREDITO` non implica più un totale a pagare negativo, e una
`FATTURA` può averlo. Nel database il solo lettore che contava sul legame è la condizione 7. Lato applicativo si chiede al
BE (§19.10).

### 19.10 La richiesta al team BE/FE

> **Da:** sessione DB. **A:** team BE/FE (`dev/backend-tid`). **Sbloccata** dall'apply del 2026-12-16. Si risponde qui sotto.

* **R-G4b-1** — i quattro codici nuovi: chiave i18n e messaggio di riserva.
* **R-G4b-2** — `da-rate/` chiama `pagamenti.fn_prenota_fatture_distinta` prima di `run_fan_out`, nella stessa transazione, con la
  distinta e tutte le fatture del giro.
* **R-G4b-3** — censisci i lettori di `totale_a_pagare` e `natura_doc_id` che contano su «una fattura ha il totale a pagare positivo»:
  stampa, XML, liste, colori. Per l'XML la domanda si scrive nel cantiere SDI, che è sospeso.
* **R-G4b-4** — il drawer: la conferma di un riporto cambia totale e rate della destinazione. Chi la mostra la rilegge.
* **R-G4b-5** — «cancella il fondo» ora può rifiutare con `E_SCADENZE_RATE_IMPEGNATE`.
* **R-G4b-6** — il testo di `E_SISTEMAZIONE_ECCEDENZA_INSUFFICIENTE` è cambiato («ancora disponibile»): si rigenerano
  `error_policies_generated.py` e i messaggi di riserva, che nascono dai CSV.

#### Risposta del team BE/FE (2026-12-16)

* **R-G4b-1** — i quattro codici sono nelle policy rigenerate e hanno il messaggio di riserva. Chiavi i18n: nessuna, perché il
  frontend non ne ha per i codici d'errore. Il messaggio arriva dal database.
* **R-G4b-2** — `da-rate/` prenota la distinta e tutte le fatture prima della prima riga. La transazione la apre il service,
  quindi non dipende dall'impostazione dell'idempotenza. L'ordinamento del giro per fattura è tolto: non proteggeva dal
  ripensamento, che usa un altro ordine. Provato anche sul database vero (`RigheDaRateDbTests`), con una sessione sola.
  Il test che vietava al service ogni transazione ora ammette solo questa funzione.
* **R-G4b-3** — un lettore contava sul legame: le frasi della rata (`frontend/src/pagamenti/etichette.js`). Su una fattura con
  rata negativa avrebbero detto «di troppo» invece di «da rimborsare». Ora decide il segno dell'importo della rata, e la natura
  resta il ripiego dove quell'importo manca. Gli altri lettori non dipendono dal legame:
  * la stampa: il template vigente non stampa `totale_a_pagare`, e la tabella delle scadenze porta l'importo col segno;
  * le liste delle fatture e dei fondi, il drawer della fattura, il piano rate e il saldo: numeri col segno, nessun colore;
  * `chi_e_in_credito`: lo dice il database dal segno del residuo;
  * la pipeline e il tag della natura: leggono la natura per l'IVA e per il nome del documento, non per il segno.

  Per l'XML la domanda è nella voce «Builder XML SDI» di [registro-residui-aperti](registro-residui-aperti.md).
* **R-G4b-4** — dopo la conferma di un riporto, o il suo annullo, il drawer avvisa le altre schede: si rileggono l'elenco
  fatture, il drawer della fattura e il suo saldo. Lo stesso fa «cancella il fondo». La finestra di conferma del riporto ha una
  frase sua: diceva «non si torna indietro», che per il riporto è falso. Corretto anche il testo che mandava alla «correzione
  guidata», ritirata.
* **R-G4b-5** — nessuna modifica al codice: il rifiuto arriva col messaggio e la soluzione del database. Scritto nella pagina API.
* **R-G4b-6** — policy rigenerate e messaggio di riserva allineato a «ancora disponibile».

**Trovato per strada:** l'export non partiva da tre schermate (gli atti di una sistemazione, i titoli IVA del soggetto, i titoli
IVA sfondati), perché ascoltavano un evento che la finestra di export non emette. Corretto.

**Guide:** `architettura-permessi-e-autorizzazioni`, `fatturazione` e `termini-di-pagamento` sono coerenti, già aggiornate col
giro 4b. `gestione-dei-pagamenti` era indietro su un punto, aggiornata il 2026-12-16: se in credito è l'azienda, il riporto
**alza** il totale della destinazione.

**Dalla revisione (2026-12-16):** la finestra di conferma del riporto diceva «il suo totale scende», falso quando in credito è
l'azienda: ora dice che cambia. Aggiunti i test sulla transazione unica di `da-rate/`, sulla rilettura del saldo, sulla frase della
conferma e sull'evento della finestra di export, letto su tutte le schermate che la montano. L'ascolto «questa fattura è cambiata»,
uguale nel drawer e nella sezione del saldo, è ora il building block `useEntitaCambiata` (ok Tid).

**Non provato:** il collaudo a video; la prenotazione di `da-rate/` con due sessioni in concorrenza; la regola «il drawer della
fattura chiuso non rilegge» e l'avviso di `FondiFatturaDaDecidereTab`, che non hanno un test. Se la rilettura in background
fallisce, il drawer della fattura si chiude.

📮 **Alla sessione DB:**

* la nota di `pagamenti.vw_rate_fuori_capienza` (`manual/`) dice che l'etichetta si sceglie per natura: ora si sceglie dal segno
  di `importo_rata`;
* `pagamenti.fn_get_ripensamento_fuori_capienza` non rende l'importo della rata. Nella finestra del ripensamento la frase del
  residuo negativo usa quindi ancora la natura, ed è sbagliata su una fattura con rata negativa. Si chiede la colonna
  `importo_rata`; poi il frontend la passa in `frontend/src/pagamenti/components/RipensaRigaDialog.vue`.

### 19.11 Guide verificate (2026-12-16)

`guide_coinvolte.py --oggetti` su 14 oggetti. Nessuna è contraddetta oltre a D-G4-2, che Tid ha già deciso.

| Guida | Esito |
| --- | --- |
| `gestione-dei-pagamenti` | **guida indietro**: i quattro «non copre» delle eccedenze cadono; si aggiungono il riallineamento della destinazione e la soglia del riporto |
| `fatturazione` | **guida indietro**: la condizione 7, e il piano rate impegnato fra i rifiuti |
| `termini-di-pagamento` | **guida indietro**: il piano rate si rigenera anche per un riporto, e si ferma se una rata ha un incasso |
| `architettura-permessi-e-autorizzazioni` | da completare: due funzioni nuove, una riservata al proprietario e una porta col livello `TUTTO` |

Orfani: `vendite.fatture_fondi_fattura` e `vendite.fn_applica_fondi_fattura`. La prima è un concetto del dominio (il fondo applicato):
si aggiunge al «Vedi anche» di `gestione-dei-pagamenti` nello stesso giro.

Le quattro guide sono aggiornate nello stesso giro (2026-12-16).

### 19.12 La costruzione (2026-12-16)

| ChangeSet | Che cosa |
| --- | --- |
| `20261214-98` | `fatture_fondi_fattura.fondo_source_id`, aggancio delle righe esistenti, `UNIQUE`, FK |
| `20261214-99` | `sistemazioni`: `CHECK (importo > 0)` |
| `20261215-01` … `-08` | `vendite`: piano rate impegnato, scrittore dei fondi, sync, ricalcolo, primitiva, `fn_riallinea_figlia_fondo`, «cancella il fondo», condizione 7 |
| `20261215-09` … `-13` | `pagamenti`: guard delle valute, guard della rata, conferma, annullo, `fn_prenota_fatture_distinta` |
| `20261215-14` | `90_end`: la postura delle due funzioni nuove. Le altre due sedi sono il loop di `ci_apply` e `provision_zeroerp.sql` |

Fuori dai changeSet: quattro codici nuovi e un testo cambiato nei CSV degli errori (id 1702 … 1705).

**Dove il codice è diverso dal disegno:**

* `fn_riallinea_figlia_fondo` rigenera le rate se c'è il **termine di pagamento**, non «se ha già un piano»: una fattura coperta
  per intero da un riporto non ha rate, e all'annullo le servono di nuovo.
* Il piano impegnato si riconosce dalla **violazione della FK** e non cercando le righe: il generatore gira coi diritti di chi
  chiama, e la row security gli nasconderebbe righe che la FK vede.
* Nella conferma il blocco della fattura e la lettura della soglia sono **due istruzioni**. In una sola, se la fattura si congela
  durante l'attesa, PostgreSQL rilegge la riga bloccata ma non lo stato in join, e la soglia risulta non superata. Trovato
  con le due sessioni: nessun pgTAP lo vede.

* Nei corpi ricreati di `fn_genera_scadenze_fattura` e `fn_assign_numero_fattura` nove variabili ereditate col tipo nudo sono
  ancorate con `%TYPE` alla loro colonna.

**Le prove.** Su un cluster PostgreSQL 19 usa-e-getta, clone dello scratch, con i changeSet eseguiti dal proprietario, poi il
loop dei GRANT, e i test lanciati **come app**:

* `pagamenti/test-sistemazioni-giro-4b-v1` (nuovo): 54 su 54. Adeguati `test-sistemazione-annullo-riporto`,
  `test-fondo-fattura-cancellazione` e `test-porta-pagamenti-postura-v1`: verdi.
* La suite intera, prima e dopo, stessi 1278 file: nessuna regressione. Quattro file si fermano nei due giri allo stesso modo;
  due di questi erano stalli da esecuzione in parallelo, e da soli passano. La FK nuova pretende i suoi due trigger su `attivo`: li crea
  da sé il runner delle automazioni in coda alla migrazione, provato sul clone (`test-automazione-attivo-senza-filtro-nome-v1`
  verde solo dopo quel passo).
* Due sessioni vere. Due conferme sulla stessa eccedenza: la seconda aspetta e si rifiuta. Conferma contro fattura che si
  congela: rifiutata dalla soglia (S-E6). Conferma contro ricalcolo della stessa destinazione: 15 giri, nessuno stallo, conti
  giusti. **R-DB-5**: due giri di righe in ordine opposto si fermano a vicenda 6 volte su 6 senza la prenotazione, 0 su 6 con.
* `vw_eccedenze_da_sistemare` con 20.000 fatture e 1.111 eccedenze: 0,13 s da proprietario, 0,95 s come app. La vista non è
  cambiata in questo giro.

**Applicato il 2026-12-16 da Tid**, su scratch e dbdev: 16 changeSet, i quattro codici d'errore, la colonna della lista 53 col suo
posto nel preset. pgTAP verdi e doc rigenerata, riferiti da Tid.

**Non provato:** l'aggancio di `20261214-98` su righe vere: `fatture_fondi_fattura` era vuota su tutti e due i database. Una riga
senza corrispondenza unica resterebbe a `NULL`, con un avviso.

**Fuori giro: il blocco in join, verificato il 2026-12-16.** Lette tutte le istruzioni del database che bloccano una riga e nella
stessa frase leggono altre tabelle: 26, in 25 funzioni su 117 con un blocco di riga (la prima stima, 20 funzioni, era una ricerca
per testo). **La soglia che si apre non si ripete**: nessuna usa un `LEFT JOIN`, e nessuna scrive un dato sbagliato.

* **Dodici funzioni danno un messaggio falso.** Leggono lo stato in join con la riga bloccata: se un'altra sessione cambia lo stato
  durante l'attesa, il join non trova più la riga e la risposta è «non esiste» invece del motivo vero. Provato con due sessioni su
  `fn_modifica_distinta`: «La distinta contabile 2660 non esiste», e un attimo dopo «è validata: la testata non si modifica».
  In `pagamenti`: `fn_modifica_distinta`, `fn_registra_distinta_interna`. In `vendite`: `fn_attiva_versione_listino`,
  `fn_elimina_versione_listino`, `fn_programma_chiusura_versione_listino`, `fn_cessa_contratto` e i sei `fn_cambia_stato_` di
  commessa, contratto, lotto, offerta, ordine, preventivo. **Corrette lo stesso giorno: §19.13.**
* **`script.fn_subentro_cliente`**, letto e non provato: se il cliente precedente cambia stato durante l'attesa non viene chiuso, e la
  funzione risponde «nessuno da chiudere». Il vincolo `ex_clienti_no_overlap_stesso_pdp` ferma poi il cliente nuovo. In più il suo
  `FOR UPDATE`, senza `OF`, blocca anche la riga del catalogo degli stati, e mette in fila subentri che non si toccano. Nel backend
  non la chiama nessuno: la usano solo i pgTAP.
* Le altre dodici sono a posto: il join è su una chiave che non cambia, oppure la condizione sta sulla riga bloccata e
  PostgreSQL la ricontrolla.

### 19.13 Le dodici funzioni del blocco in join (2026-12-16)

Via di Tid il 2026-12-16. In ogni funzione la riga si blocca da sola, si controlla che esista, e solo dopo si legge lo stato. Dove il
perimetro dell'emittente stava nella lettura, ora sta nel blocco: la riga di un altro emittente non si blocca e non si vede.
Firme, rifiuti, `GRANT` e `COMMENT` non cambiano: per il BE/FE non c'è niente da fare.

| ChangeSet | Funzioni |
| --- | --- |
| `20261216-06` | `pagamenti`: `fn_modifica_distinta`, `fn_registra_distinta_interna` |
| `20261216-07` | `vendite`: i sei `fn_cambia_stato_` e `fn_cessa_contratto` |
| `20261216-08` | `vendite`: `fn_attiva_versione_listino`, `fn_elimina_versione_listino`, `fn_programma_chiusura_versione_listino` |

**Perché non ritorni.** La regola è in [linee-guida-sql](../../linee-guida-sql.md), fra quelle sui lucchetti. Il presidio
`dbops/test-presidio-blocco-e-stato-in-join-v1` legge i corpi di tutte le funzioni ed era rosso prima dei tre changeSet. Ha una sola eccezione, `script.fn_subentro_cliente`, e pretende che serva ancora. Limite: riconosce le tabelle di
stato dal nome (`stati_…`, `…_stati`).

**Le prove**, su un cluster PostgreSQL 19 usa-e-getta, clone dello scratch dopo l'apply del 4b:

* Due sessioni su tutte e dodici, coi corpi di prima e con quelli nuovi: una cambia lo stato, l'altra chiama la funzione e
  aspetta. Prima rispondevano tutte «non esiste» o «non trovato»; ora rispondono tutte come a riga ferma.
* I 92 pgTAP che nominano le dodici funzioni o le distinte, come app: verdi prima e dopo. Cambia solo il presidio, da rosso a verde.
* Il rollback riporta il catalogo di `pagamenti` e `vendite` identico a prima.

**Applicati il 2026-12-16 da Tid**, su scratch e dbdev, con `20261216-09` (§19.14): pgTAP verdi, presidio compreso, e doc
rigenerata.

**Guide verificate** (`guide_coinvolte.py --oggetti` sulle dodici, 2026-12-16). Tutte **coerenti**, perché nessuna descrive il
blocco o il messaggio falso: `gestione-dei-pagamenti`, `gestione-listini`, `fatturazione`, `gestione-commesse`,
`gestione-ordini`, `gestione-preventivi`, `modello-documento-di-vendita`, `pgtap-come-si-scrive-un-test`.
Non li cita nessuna guida: `fn_cambia_stato_contratto`, `fn_cambia_stato_offerta`, `fn_cessa_contratto`,
`fn_programma_chiusura_versione_listino`.

### 19.14 La verifica (`/verifica-db`, 2026-12-16)

Sul giro 4b, già applicato, e sui tre changeSet del §19.13, prima del loro apply.

**Corretto:** la guida `fatturazione` non nominava il piano rate impegnato, che il §19.11 dava per aggiornato; aggiunte qui
sopra le guide del §19.13.

**La corsa su «cancella il fondo»**, chiusa subito con `20261216-09` (decisione di Tid, 2026-12-16).
`vendite.fn_cancella_fondo_fattura` (`20261215-07`) leggeva la fattura che ha il fondo **prima** di bloccare l'atto. Se in quel
momento un lotto stava assegnando il fondo, il verbo leggeva «nessuna fattura», aspettava, e la primitiva toglieva il fondo
appena applicato senza che nessuno ricalcolasse: il totale teneva un importo sparito, e la numerazione lo rifiutava
(condizione 6). Ora il verbo blocca la fattura, poi l'atto, e rilegge da lui la fattura prima di cancellarlo. Se è cambiata
blocca quella vera, dopo l'atto: al peggio PostgreSQL ferma uno dei due gesti, e si ripete. Firma, rifiuti, `GRANT` e
`COMMENT` non cambiano: per il BE/FE non c'è niente da fare.

Provata con due sessioni vere, come app, su un clone usa-e-getta dello scratch: fattura da 500, fondo da 20, il lotto tiene l'atto
per tre secondi. Col corpo di prima restano totale e rate a 520 con zero fondi; col nuovo tornano a 500, tre volte su tre. Se il
lotto ha già finito, 500 con tutti e due. Un pgTAP non la può provare: ha una sessione sola. I sei pgTAP che nominano il verbo
danno lo stesso esito con e senza. Guide: la sola `gestione-dei-pagamenti`, coerente.

**Provato** sullo scratch, da proprietario, in `ROLLBACK`: i tre changeSet per intero; il presidio da rosso a verde; dodici pgTAP
vicini, stesso esito con e senza. I corpi del rollback coincidono con quelli vivi su scratch e dbdev.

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
| Sistemazioni | ✅ cinque codici su sei asseriti in `test-sistemazioni-giro-4b-v1` (2026-12-16). Restano `E_SISTEMAZIONE_TRANSIZIONE_NON_AMMESSA` (dai verbi risponde prima `E_SISTEMAZIONE_IMMUTABILE`) ed `E_CONFIG_MANCANTE` nella conferma | passo 10 |
| Distinta e righe | `E_CONTABILE_RIAPERTURA_NON_MANUALE`, `E_CONTABILE_SISTEMAZIONE_CON_LOTTO`, `E_CONTABILE_DATI_OBBLIGATORI`, `E_CONTABILE_STATO_NON_CONFIGURATO`, `E_RIGA_CONTABILE_ABBINAMENTO_INCOMPLETO`, `E_RIGA_CONTABILE_TRANSIZIONE_NON_AMMESSA` | passo 10 |

Senza test di comportamento al censimento: il blocco dello spegnimento di canali e centri (giro 5), `chk_sepa_mandati_date`, il
lucchetto di `codice_interno` sui due cataloghi.

✅ Il blocco di riga e la lettura dello stato nella stessa frase: presidio scritto il 2026-12-16 (§19.13).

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
