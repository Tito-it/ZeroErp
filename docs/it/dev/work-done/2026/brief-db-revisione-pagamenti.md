# Brief DB — Revisione dello schema `pagamenti`: la chiusura

## ⏭️ Chi riparte — aggiornato al 2026-12-18

**Archiviato il 2026-12-18 (Tid): non riparte nessuno da qui.** Resta aperto solo il collaudo a video con un operatore, che ha il
suo documento: il [copione](../../work-in-progress/collaudo-in-app-incassi-distinte-e-sistemazioni.md), in `work-in-progress/`,
dice chi riparte e dove va ciò che trova. Il team BE/FE ha fatto R-CH-1 … R-CH-3 il 2026-12-18 (§23, `dev/backend-tid`), riviste
con `/verifica` e committate lo stesso giorno. `20261217-31` (D-CH-1) è applicato da Tid il 2026-12-17, coi pgTAP verdi e la doc
rigenerata; la suite intera è stata fatta prima di quel changeSet. Nessun debito residuo: D8 (b), i crediti da rimborsare, è
parte dello scadenzario (D-CH-2), e il caso che D-CH-1 non copre è dichiarato nella pagina `manual/` del guard.

**Il giro dei metadati e R-DB-G5-1 sono applicati** il 2026-12-17 da Tid (`20261216-58 … -63`, §21.1; `-64 … -67`, §21.2), su
scratch e dbdev, coi pgTAP verdi e la doc rigenerata. Per il BE/FE non c'è niente da fare.

**Il giro 5, le anagrafiche, è applicato** il 2026-12-16 da Tid (`20261216-30 … -47`, §20.12, §20.13), su scratch e dbdev, coi
pgTAP verdi e la doc rigenerata. Le sue sette ricadute BE/FE sono scritte il 2026-12-16 (§20.10, `dev/backend-tid`), coi test
verdi sul database vero, committate e in `Tito-dev` (PR #488).
Riviste con `/verifica` lo stesso giorno (§20.10).
Le ricadute BE/FE del giro 4b sono fatte, riviste e
committate il 2026-12-16 (§19.10, `dev/backend-tid`). La nota per la sessione DB (📮) entra nel giro 5 (§20.6, punto 7).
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
| 7a | sessione DB | ✅ Giro 5, le anagrafiche: il disegno di dettaglio (2026-12-16) | §20.5 … §20.11 | — |
| 7b | **Tid** | ✅ D-G5-1 (a), D-G5-2 (a), D-G5-3 (a), il via e il range (2026-12-16) | §20.8 | 7a |
| 7c | team BE/FE, poi Tid | ✅ R-G5-1: la filiale del canale letta dal conto (2026-12-16) | §20.10 | 7b |
| 7d | sessione DB | ✅ Giro 5, la costruzione: 18 changeSet, CSV, pgTAP, guide, prove (2026-12-16) | §20.12 | 7b |
| 7e | Tid | ✅ `/verifica-db`, apply, pgTAP verdi, doc rigenerata e commit (2026-12-16) | §20.12, §20.13 | 7d |
| 8 | team BE/FE, poi Tid | ✅ Le altre ricadute del giro 5, R-G5-2 … R-G5-7, con revisione e commit (2026-12-16) | §20.10 | 7e |
| 8b | sessione DB | ✅ R-DB-G5-1: i `null` annidati. D-META-1 (a) di Tid, building block, quindici nascite, pgTAP, prove (2026-12-17) | §21.2 | — |
| 9a | sessione DB | ✅ Il giro dei metadati: sei changeSet, presidio, prove (2026-12-17) | §21.1 | 7e |
| 9b | Tid | ✅ D-META-2 (b) sul `20261216-45`, apply di `20261216-58 … -67`, pgTAP verdi, doc rigenerata e commit (2026-12-17) | §21.1 … §21.3 | 8b, 9a |
| 10 | sessione DB | ✅ I presidi che nessun giro ha portato: undici pgTAP, nessun changeSet (2026-12-17) | §22 | 7e |
| 11a | Tid | ✅ La suite pgTAP intera (2026-12-17) | §23 | 1 … 10 |
| 11b | sessione DB | ✅ Il copione riscritto, le decisioni marcate nel brief degli incassi (2026-12-17) | §23 | — |
| 11c | Tid | ➡️ Il collaudo a video con un operatore: passa al copione, che resta aperto (2026-12-18) | §23 | 11b, 11f |
| 11e | Tid | ✅ D-CH-1 (a): `20261217-31` applicato, pgTAP verdi, doc rigenerata (2026-12-17) | §23 | — |
| 11f | team BE/FE, poi Tid | ✅ R-CH-1 … R-CH-3: il testo, la tendina di «Apri distinta», il codice nuovo (2026-12-18), con `/verifica` e commit | §23 | 11e |
| 11d | sessione DB | ✅ I residui e l'archiviazione, senza aspettare il collaudo (Tid, 2026-12-18). Ciò che il collaudo trova lo dice il copione | §23 | — |

**Decisioni aperte di Tid:** nessuna. Quelle già prese per i giri rimasti sono al §19.1, al §19.8, al §20.1 e al §20.8.
**Da committare:** l'archiviazione (2026-12-18): lo spostamento in `work-done/2026/`, i link, la voce di `PROJECT_CONTEXT.md`, il copione. Il passo 11f (R-CH-1 … R-CH-3) è committato il 2026-12-18 su `dev/backend-tid`, col commit che porta questa riga; i passi 11b e 11e col commit precedente. I presidi (§22, `943898cfd`) sono in `Tito-dev` con la PR #499; il giro dei metadati, R-DB-G5-1 e la modifica al `20261216-45` ci sono già. Le ricadute BE/FE del giro 5 sono in `Tito-dev` (PR #488). Il giro 4b e le sue ricadute BE/FE sono in `Tito-dev` con
le PR #483 … #485, il giro 5 lato DB con la #487.

> **Ultima revisione:** 2026-12-18 (archiviato da Tid; il collaudo resta nel suo copione). **Spostato** da `work-in-progress/`
> il 2026-12-18, senza riscrivere il contenuto: i link relativi sono ricalcolati sulla cartella nuova. **Chi scrive:** sessione DB (`dev/db-tid`). **A chi:** Tid, team DB, team BE/FE.
> **Origine:** richiesta di Tid, 2026-12-12: una revisione dello schema `pagamenti` sullo stile di
> [brief-db-revisione-magazzino](brief-db-revisione-magazzino.md).
>
> **Storia.** Tutto ciò che è chiuso fra il 2026-12-12 e il 2026-12-16 sta in
> [brief-db-revisione-pagamenti-storia](brief-db-revisione-pagamenti-storia.md), con la numerazione
> originale. Questo documento numera **dal §18**: un rimando «§n» fino a 17 è nella storia.
>
> **Brief vicini verificati:**
> [brief-incassi-riconciliazione-rate-promemoria](../../work-in-progress/brief-incassi-riconciliazione-rate-promemoria.md), sede delle decisioni
> D1 … D20 del dominio: qui si completano o si revocano, e si marcano là alla chiusura (§23). Non si riaprono D4
> (abbinamento automatico) né D6 (import del flusso).
> [collaudo-in-app-incassi-distinte-e-sistemazioni](../../work-in-progress/collaudo-in-app-incassi-distinte-e-sistemazioni.md): il copione a video.
> [piano-be-fe-distinta-ricerca-rate](../../work-in-progress/piano-be-fe-distinta-ricerca-rate.md): nessun punto in comune.
> [registro-residui-aperti](../../work-in-progress/registro-residui-aperti.md): su quale documento si può registrare un incasso (Q-4, si aspetta
> SDI) resta là.
> [brief-db-immutabilita-parla-per-prima](brief-db-immutabilita-parla-per-prima.md), archiviato: ha il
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
  * [x] Le ricadute BE/FE (§19.10), 2026-12-16
* **Giro 5** (§20)
  * [x] Il disegno di dettaglio, con «Garanzie ritirate» per Q4 (b) e Q7 (b) (2026-12-16, §20.5 … §20.11)
  * [x] D-G5-1 (a), D-G5-2 (a) e D-G5-3 (a) (Tid, 2026-12-16, §20.8)
  * [x] Il via di Tid e il range (2026-12-16)
  * [x] La costruzione e la prova sullo scratch (2026-12-16, §20.12)
  * [x] `/verifica-db` (2026-12-16, §20.13)
  * [x] Apply, pgTAP come app, doc rigenerata (Tid, 2026-12-16)
  * [x] Le ricadute BE/FE (§20.10), 2026-12-16
* **Il giro dei metadati** (§21)
  * [x] L'elenco rigenerato dal catalogo, i testi, i changeSet, il presidio e le prove (2026-12-17, §21.1)
  * [x] `/verifica-db`, insieme a R-DB-G5-1 (2026-12-17, §21.3)
  * [x] Apply, pgTAP verdi, doc rigenerata, commit (Tid, 2026-12-17)
* **R-DB-G5-1**, i `null` annidati (§21.2)
  * [x] D-META-1 (a), Tid (2026-12-17)
  * [x] Il building block, le quindici nascite, i pgTAP, la doc e le prove (2026-12-17)
  * [x] Apply, pgTAP verdi, doc rigenerata, commit (Tid, 2026-12-17)
* [x] I presidi rimasti (§22), 2026-12-17
* **La chiusura** (§23)
  * [x] La suite intera (Tid, 2026-12-17)
  * [x] Il copione e le decisioni marcate (2026-12-17)
  * ➡️ Il collaudo a video: passa al copione, che resta aperto (Tid, 2026-12-18)
  * [x] D-CH-1 (a) (Tid, 2026-12-17)
  * [x] D-CH-1, la costruzione e la prova (2026-12-17)
  * [x] D-CH-1, l'apply, i pgTAP e la doc (Tid, 2026-12-17)
  * [x] R-CH-1 … R-CH-3 (BE/FE, `/verifica` e commit, 2026-12-18)
  * [x] D-CH-3, le due guide (2026-12-17)
  * [x] D-CH-2 (a): allo scadenzario (Tid, 2026-12-17)
  * [x] I residui e l'archiviazione (Tid, 2026-12-18)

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

  Per l'XML la domanda è nella voce «Builder XML SDI» di [registro-residui-aperti](../../work-in-progress/registro-residui-aperti.md).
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

**Perché non ritorni.** La regola è in [linee-guida-sql](../../../linee-guida-sql.md), fra quelle sui lucchetti. Il presidio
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
* **S-A3** (il loader è un altro: §20.5) — resta metà: l'indice unico su `codice_interno` c'è; il loader `20260213-05` ha ancora per chiave `codice`, quindi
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

### 20.4 Prima di scrivere (✅ fatto il 2026-12-16: §20.8 e §20.11)

* **Guide**: `gestione-dei-pagamenti` (i «non copre» del centro e del canale), `gestione-conti-bancari`,
  `architettura-permessi-e-autorizzazioni`, `uso-di-obsoleto`.
* **Da chiedere a Tid al disegno**: se la bandiera del SUPER_ADMIN si accende anche su `config.termini_pagamento`. È nel
  pannello con le colonne di calcolo scrivibili anche su un termine in uso, ed è la stessa domanda di Q2 fuori da questo
  schema (§9.2).

### 20.5 Il disegno di dettaglio: che cosa si è visto (2026-12-16)

Riletti sul catalogo di dbdev i corpi vivi, i vincoli, i trigger e i lettori di `enti_incasso`, dei cataloghi e del mandato.
Solo letture: niente di questo paragrafo è ancora provato con un changeSet.

**Cinque cose che il §20.2 non diceva:**

* **Il ripensamento ricopia il canale.** `fn_ripensa_righe` crea la distinta nuova con l'`ente_incasso_id` di quella
  sbagliata. Un divieto secco «niente distinte su un canale ritirato» renderebbe incorreggibile ogni incasso vecchio di quel
  canale. Il ripensamento deve passare; una distinta nuova e un rimborso no.
* **L'unicità per azienda vuole una colonna.** L'azienda del canale oggi si ricava dal conto, con due join, e un indice unico
  non attraversa le tabelle. Il valore derivato non può divergere: il conto di un legame è bloccato
  (`E_CONTO_LEGAME_IMMUTABILE`) e ogni ruolo ha un solo emittente (`uq_emittenti_fiscali_ruolo`).
* **La filiale sul canale è una copia.** `conti_bancari.bank_branch_id` è `NOT NULL`: dal conto la filiale si legge sempre.
* **La corsa sul conto.** «Nessuna distinta nomina il canale» e «nasce una distinta su quel canale» sono due controlli in due
  sessioni. Senza un lucchetto comune il canale può cambiare azienda mentre la distinta nasce con quella di prima.
* **S-A3 è in due posti.** I due cataloghi li caricano due mirror: `20260821-30`, ri-ancorato, e `20260213-05`, ancora
  `runOnChange`. La chiave `codice` sulle righe è voluta, perché quel CSV non porta `id`: in tutti e due diventa
  `codice_interno`, che è unico e non cambia.

### 20.6 Le forme

**1. Il canale, la tabella.**

| Che cosa | Come | Chiude |
| --- | --- | --- |
| `emittente_soggetto_ruolo_id`, nuova | `NOT NULL`, FK verso `emittenti_fiscali(soggetto_ruolo_id)`, la scrive un trigger `a10` dal conto. Conto che non è di una nostra azienda: `E_ENTE_INCASSO_CONTO_NON_DI_EMITTENTE` | S-A6 |
| Guard di scope | Quello comune, `trgfn_guard_emittente_scope`, sulla colonna nuova. Serve anche coi verbi: copre gli scrittori futuri | S-A7 |
| `UNIQUE (emittente_soggetto_ruolo_id, codice)` | Al posto di `uq_enti_incasso_codice` | S-A10 |
| `bank_branch_id` | Si elimina, col `CHECK`, la FK, la riga in `dbops.fk_index_policy` e i trigger generati che la nominano | S-A9 |
| `centro_riscossione_id` | `NOT NULL`, e mai un centro interno. Vale nei due versi: un centro con canali non diventa interno | S-A8 |
| `soggetto_ruolo_id` | Nullo fuori da `PSP`: `CHECK`, più il messaggio di dominio nel guard PSP | S-A15 |
| `obsoleto_dal`, nuova | La data del ritiro | S-A4 |
| Storico | Ambito `SR` sulla colonna nuova | S-A14 |

Con il centro obbligatorio `E_ENTE_INCASSO_SENZA_CENTRO` non è più raggiungibile: si toglie il ramo e si ritira il codice.

**2. L'identità (Q4).** Un guard `a05`, dichiarato al presidio dell'immutabilità: conto, centro e tipo non cambiano se una
distinta, in qualunque stato, nomina il canale (`E_ENTE_INCASSO_IDENTITA_IMMUTABILE`). Vale anche per il ruolo del PSP (D-G5-2).
`codice` e `descrizione` restano modificabili: sono l'etichetta, e `codice_interno` è già fermo.

**3. Il ritiro (Q3).** È la data `obsoleto_dal` scritta dal verbo di modifica, come per i magazzini. Si rifiuta se c'è una
distinta non finale. Su un canale ritirato:

* una distinta nuova e un rimborso si rifiutano; il ripensamento passa;
* il guard del PSP e `vw_psp_dettaglio.canali_attivi` non lo contano più: il PSP si può chiudere;
* chi lo spegne con `attivo` e ha una storia riceve già `E_ATTIVO_BLOCK_SI_RITIRA`, dal guard comune.

**4. I due lucchetti.** Il verbo di modifica prende la riga del canale `FOR UPDATE`, da sola, e poi legge il resto (regola del
§19.13). La distinta che nasce prende il canale `FOR KEY SHARE` **prima** di ricavarne l'azienda. Chi arriva secondo aspetta, e
rilegge.

**5. I verbi.** `pagamenti.fn_crea_ente_incasso` e `pagamenti.fn_modifica_ente_incasso`, sulla forma di
`magazzino.fn_crea_magazzino` e `fn_modifica_magazzino`: del proprietario, livello `TUTTO` su `pagamenti`, elenco chiuso dei
campi, fuori perimetro `E_ENTE_INCASSO_NON_TROVATO`. L'app resta con la sola lettura, nelle tre sedi della postura.

**6. Il pannello (Q2).** `config.tabelle_gestibili.solo_super_admin`, `NOT NULL DEFAULT false`, accesa sui tre cataloghi di
`pagamenti`. `config.fn_pannello_scrivi` la legge e chiede il SUPER_ADMIN. La lettura non cambia.

**7. La nota del BE (📮 §19.10).** `fn_get_ripensamento_fuori_capienza` guadagna `importo_rata`, in coda. Cambia il tipo reso,
quindi si toglie e si ricrea coi suoi `GRANT`. La pagina di `vw_rate_fuori_capienza` dice che l'etichetta segue il segno
di `importo_rata`.

**S-G12** si conferma, ma da un'altra strada: con l'app in sola lettura il rifiuto arriva dal `GRANT`, prima della policy. Il ramo
`num_nulls(…) = 1` non serve più e la policy legge la colonna nuova.

### 20.7 Garanzie ritirate

| Che cosa smette di essere vero | Chi ci contava | Che cosa si fa |
| --- | --- | --- |
| «`attivo` basta a dire che un canale è usabile» (Q3) | guard PSP, `vw_psp_dettaglio`, la nascita della distinta, il rimborso, le tendine | Il DB legge anche `obsoleto_dal`; le tendine sono nella richiesta BE/FE |
| «Il codice da solo identifica il canale» (Q5) | `uq_enti_incasso_codice`, tradotto nel BE; gli elenchi che mostrano solo il codice | Vincolo nuovo; chi vede più aziende deve leggere anche l'azienda |
| «La filiale sta sul canale» (Q5) | il `SELECT` e il form del canale | Si legge dal conto |
| «Il conto di un canale si può correggere» (Q4) | il form del canale | Solo prima della prima distinta. Poi si ritira il canale e se ne crea un altro |
| «`iban_snapshot` è l'IBAN della firma» (Q7) | nessun lettore nel database oltre al guard che lo scrive; due `COMMENT` | Il comportamento non cambia. I testi si correggono al §21 (M15); l'IBAN di allora sta nello storico |

### 20.8 Le decisioni per Tid — ✅ prese il 2026-12-16: (a), (a), (a)

**D-G5-1 — il SUPER_ADMIN anche su `config.termini_pagamento`?**

* **(a), consigliata: sì.** Le colonne di calcolo sono scrivibili anche su un termine in uso. Costa un valore nel CSV.
* (b) No: resta a chi gestisce il pannello.

Nel pannello ci sono anche i cataloghi di stato dei documenti (`config.stati_doc_…`, `stati_sdi`, `stati_pratiche` e altri), con la
stessa domanda. Riguardano tutti i domini: non entrano in questo giro, e la bandiera nuova è pronta quando si decide.

**D-G5-2 — il PSP di un canale è parte della sua identità?**

* **(a), consigliata: sì.** Dopo la prima distinta non si cambia: altrimenti gli incassi passati risultano di un altro prestatore.
* (b) No: si corregge sempre.

**D-G5-3 — quale data di ritiro si accetta?**

* **(a), consigliata: non futura, e non prima dell'ultima distinta del canale**, come per i magazzini. Il ritiro vale da subito, e il
  controllo «nessuna distinta aperta» si fa una volta sola. Le distinte del ripensamento non contano.
* (b) Anche futura: fra oggi e quella data possono nascere altre distinte, quindi il controllo andrebbe rifatto alla scadenza.

**Il via alla costruzione, e il range**: servono circa 25 numeri. Il primo libero il 2026-12-16 è `20261216-30`.

### 20.9 Il piano dei file (✅ costruito il 2026-12-16: §20.12)

| Gruppo | Che cosa |
| --- | --- |
| `00_schema` | Colonne nuove e vincoli di `enti_incasso`; via `bank_branch_id` coi trigger generati (`IF EXISTS`); `solo_super_admin` |
| `20_code`, guard | Azienda dal conto, scope, identità, ritiro, centro interno nei due versi, PSP, nascita della distinta |
| `20_code`, verbi | I due verbi nuovi, il controllo del ritiro, `fn_pannello_scrivi`, `fn_get_ripensamento_fuori_capienza` |
| `20_code`, lettori | `vw_psp_dettaglio`, policy di `enti_incasso` |
| `80_data` | Codici d'errore, `tabelle_gestibili`, `fk_index_policy`, `storico_set_storicizza`, `storico_scope_policy`, chiave del mirror `20260821-30` |
| `90_end` | Postura: sola lettura per l'app e i due verbi; con lei il loop di `ci_apply` e `provision_zeroerp.sql` |

**I pgTAP.** Uno nuovo per il giro, più i casi che seguono:

* crea, modifica e ritira come app; fuori perimetro «non trovato»; scrittura diretta rifiutata;
* identità ferma con una distinta, libera senza; stesso codice in due aziende sì, nella stessa no;
* su un canale ritirato: distinta no, rimborso no, ripensamento sì, chiusura del PSP sì;
* i tre cataloghi: operatore no, SUPER_ADMIN sì, `codice_interno` nessuno dei due;
* i quattro codici `E_ENTE_INCASSO_…` del §22, asseriti per codice; il blocco dello spegnimento di canali e centri.

Si adeguano i nove file che scrivono `enti_incasso` a mano, `test-porta-pagamenti-postura-v1`, il presidio dell'immutabilità e le
fixture `fn_pgtap_scrivi_pagamenti` e `fn_pgtap_cancella_pagamenti`. La corsa del §20.6, punto 4, si prova con due sessioni:
nessun pgTAP la vede.

### 20.10 La richiesta al team BE/FE

> L'apply è del 2026-12-16: è tutto sbloccato, e R-G5-1 viene per prima. Completa il §20.3.

* [x] **R-G5-1 — urgente, l'apply è fatto (2026-12-16).** `_ENTE_INCASSO_SELECT` (`backend/apps/pagamenti/db/pagamenti_repository.py`) legge la filiale
  dal conto: `cb.bank_branch_id` al posto di `e.bank_branch_id`, nella colonna e nel join su `bank_branches`. ⛔ Finché
  resta com'è, l'elenco e il dettaglio dei canali vanno in errore.
* [x] **R-G5-2 — la scrittura dai verbi.** Fra l'apply e questa modifica, creare e modificare un canale dà un errore di permesso.

  | Gesto | Chiamata | Rende |
  | --- | --- | --- |
  | nuovo canale | `pagamenti.fn_crea_ente_incasso(p_dati jsonb)` | l'`id` |
  | modifica e ritiro | `pagamenti.fn_modifica_ente_incasso(p_id, p_dati jsonb)` | un `jsonb`: `id` e le colonne modificabili |

  I campi ammessi li dice `pagamenti.fn_enti_incasso_colonne_ammesse('crea' | 'modifica')`, che sostituisce `_CAMPI` in
  `enti_incasso_service.py`: `codice`, `descrizione`, `tipo`, `centro_riscossione_id`, `soggetto_ruolo_id`,
  `soggetto_ruolo_conto_bancario_id`, `formato_flusso`, `regole_match`, `meta`; solo in modifica anche `attivo` e
  `obsoleto_dal`. `bank_branch_id` non c'è più. L'azienda non si manda: viene dal conto. Un campo fuori elenco è
  `E_CAMPO_NON_AMMESSO`. In modifica `p_dati` è un delta: si mandano i soli campi cambiati, e una chiave a `null` scrive `NULL`.
  Serve il livello `TUTTO` sull'area `pagamenti`.
* [x] **R-G5-3 — il form.** `CanaleIncassoDrawer.vue` perde la filiale, guadagna il ritiro (`obsoleto_dal`), rende obbligatorio il
  centro, chiede il prestatore solo per il tipo `PSP`, e ferma conto, centro, tipo e prestatore dopo la prima distinta.
  `script.fn_check_ente_incasso_ritirabile` dice prima del gesto se il ritiro passa. I suoi motivi sono tre chiavi i18n da
  aggiungere ai testi: `pagamenti.canali.ritiro.blocco.data_futura`, `….prima_di_una_distinta`, `….con_distinte_aperte`.
* [x] **R-G5-4 — le tendine.** Quelle che scelgono un canale (`ApriDistintaDialog.vue`, `ConfermaSistemazioneDialog.vue`)
  escludono i ritirati; i filtri degli elenchi li tengono. Il `SELECT` deve quindi rendere `obsoleto_dal`, e anche l'azienda
  (`emittente_soggetto_ruolo_id`): da ora due aziende possono avere un canale con lo stesso `codice`.
* [x] **R-G5-5 — il pannello.** `config.tabelle_gestibili.solo_super_admin`: dove è `true` (i tre cataloghi di `pagamenti` e
  `config.termini_pagamento`) chi non è SUPER_ADMIN legge e non scrive. Il database rifiuta comunque.
* [x] **R-G5-6 — gli errori.** In `enti_incasso_service.py` il vincolo `uq_enti_incasso_codice` diventa
  `uq_enti_incasso_emittente_codice`. Codici nuovi: `E_ENTE_INCASSO_CONTO_NON_DI_EMITTENTE`, `E_ENTE_INCASSO_IDENTITA_IMMUTABILE`,
  `E_ENTE_INCASSO_CENTRO_INTERNO`, `E_ENTE_INCASSO_RUOLO_SOLO_PSP`, `E_CENTRO_RISCOSSIONE_CON_CANALI`,
  `E_ENTE_INCASSO_RITIRO_DATA_FUTURA`, `E_ENTE_INCASSO_RITIRO_PRIMA_DI_UNA_DISTINTA`, `E_ENTE_INCASSO_RITIRO_CON_DISTINTE_APERTE`.
  Ritirato: `E_ENTE_INCASSO_SENZA_CENTRO` (`error_messages_fallback.py`, `error_policies_generated.py`). Una distinta su un
  canale ritirato è `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA`, che esiste già.
* [x] **R-G5-7 — il ripensamento.** `fn_get_ripensamento_fuori_capienza` rende in coda `importo_rata`: la usa `RipensaRigaDialog.vue`.

#### Risposta del team BE/FE (2026-12-16)

* **R-G5-1** — elenco e dettaglio dei canali leggono la filiale dal conto. Il form la mostra in sola lettura.
* **R-G5-2** — creare e modificare un canale passano dai due verbi. I campi ammessi li dice il database; il backend dichiara
  solo il tipo di ogni campo, e un test confronta i due elenchi. Il form manda i soli campi cambiati.
* **R-G5-3** — il form: il centro è obbligatorio e quelli interni non si propongono, il prestatore si chiede solo su `PSP`, e il
  ritiro usa il componente comune di magazzini ed emittenti (`AttivoRitiroCampi`). Dopo la prima distinta conto, centro, tipo e
  prestatore sono spenti, col motivo scritto. Il dettaglio dice anche se oggi il canale si può ritirare, e perché no, con le tre
  chiavi richieste. Per i centri interni il lookup `pagamenti.centri_riscossione` porta una colonna in più, `interno`.
* **R-G5-4** — le due tendine propongono solo i canali in uso, col filtro nuovo `ritirato=false` fatto dal backend. Quando i
  canali sono di più aziende, la voce dice anche l'azienda. I filtri degli elenchi tengono i ritirati, e l'elenco dei canali li
  segna «Ritirato».
* **R-G5-5** — chi non è SUPER_ADMIN apre le quattro tabelle in sola lettura, col motivo, e non vede «Nuovo».
* **R-G5-6** — policy rigenerate, gli otto codici nuovi hanno il messaggio di riserva, il codice ritirato è tolto. Il codice
  doppio nella stessa azienda accende il campo.
* **R-G5-7** — la finestra del ripensamento sceglie la frase dal segno di `importo_rata`. Chiude la seconda 📮 del §19.10.

**Guide:** le sei del §20.11 sono coerenti con ciò che è stato scritto. Aggiornate le pagine API `api_pagamenti`, `api_psp`,
`api_config_tables` e `api_lookup_codici`, e i cataloghi dei building block.

**Provato:** i test del blocco, backend sul database vero e frontend, e i controlli di qualità del codice.
**Non provato:** il collaudo a video. I passi nuovi sono in
[collaudo-in-app-incassi-distinte-e-sistemazioni](../../work-in-progress/collaudo-in-app-incassi-distinte-e-sistemazioni.md), da 1.2 a 1.8.

#### La revisione BE/FE (`/verifica`, 2026-12-16)

**Corretto**, nel form del canale (`CanaleIncassoDrawer.vue`), ognuno col suo test:

* alla seconda apertura la tendina dei conti restava vuota, e un canale nuovo non si poteva configurare;
* un canale di un'azienda diversa da quella di lavoro, col conto non più agganciabile, perdeva il conto a video senza dirlo;
* aprendo due canali in fretta, la risposta del primo poteva riempire il form del secondo;
* un rifiuto sul prestatore non accendeva il campo.

In `api_pagamenti` il codice del canale non ha più il limite di 50 caratteri, che il backend non applica; il passo 1.2 del
collaudo diceva che la filiale si legge già scegliendo il conto, e si legge invece riaprendo il canale.

**Guide:** rilanciato `guide_coinvolte.py --oggetti`: le stesse sei del §20.11, coerenti col codice BE/FE.

**Richiesta al team DB, R-DB-G5-1 — i `null` dentro `regole_match` e `meta`.** `pagamenti.fn_crea_ente_incasso` passa
`jsonb_strip_nulls(p_dati)` alla scrittura, e quella funzione toglie i `null` **a ogni livello**: un canale creato con
`regole_match = {"a": null}` nasce con `{}`, mentre la modifica lo conserva. La regola dichiarata («una chiave a `null` prende
il `DEFAULT`») riguarda le sole chiavi di primo livello. La stessa chiamata sta almeno in `pagamenti.fn_crea_riga_contabile`,
`magazzino.fn_crea_magazzino` e `magazzino.fn_aggiungi_inventario`: vanno censite insieme. Letto nel corpo delle funzioni, non
provato sul database. Il form oggi non manda né `regole_match` né `meta`.

### 20.11 Guide verificate (2026-12-16)

`guide_coinvolte.py --oggetti` sugli oggetti del giro: sei guide, nessun orfano, nessuna contraddetta oltre alle decisioni del §20.1.
Aggiornate con la costruzione il 2026-12-16, con in più `termini-di-pagamento` (il pannello al solo SUPER_ADMIN) e
`linee-guida-sql` (un esempio che nominava la policy vecchia). Delle note di dominio (`dbzero/<schema>/_*.md`) nessuna nomina i
canali, i centri o il pannello.

| Guida | Esito |
| --- | --- |
| `gestione-dei-pagamenti` | ✅ aggiornata: il centro, il canale, «Chi scrive», e il limite del dominio scritto a metà dall'app, che cade |
| `gestione-conti-bancari` | ✅ aggiornata: la filiale del canale, e il conto fermo dopo la prima distinta |
| `uso-di-obsoleto` | ✅ aggiornata: il canale fra le tabelle che si ritirano |
| `architettura-permessi-e-autorizzazioni` | ✅ aggiornata: i due verbi, e le tabelle del pannello per il solo SUPER_ADMIN |
| `pgtap-come-si-scrive-un-test` | ✅ aggiornata: le fixture dei pagamenti comprendono il canale |
| `storicizzazione-tabelle` | riletta, coerente: non elenca le tabelle di `pagamenti` |

### 20.12 La costruzione (2026-12-16)

Diciotto changeSet, `20261216-30 … -47`. **Applicati** il 2026-12-16 da Tid, su scratch e dbdev. Il primo numero libero è `-48`.

| Numeri | Che cosa |
| --- | --- |
| `-30`, `-31` | La forma di `enti_incasso`; `solo_super_admin`. Senza rollback dichiarato, come altri `ALTER` di `00_schema` |
| `-32`, `-33` | L'azienda dal conto e il guard di scope; l'identità ferma dopo la prima distinta |
| `-34`, `-35` | Il controllo del ritiro e il suo guard; niente distinte nuove su un canale ritirato, salvo il ripensamento |
| `-36` | Un centro interno non ha canali, nei due versi |
| `-37` … `-39` | Il PSP: solo sul tipo `PSP`; guard e vista contano i canali accesi e non ritirati |
| `-40`, `-41` | La distinta che nasce blocca il canale prima di leggerne l'azienda; via il ramo del centro mancante |
| `-42` | I due verbi e l'elenco delle colonne ammesse |
| `-43` | `importo_rata` in `fn_get_ripensamento_fuori_capienza` |
| `-44` … `-47` | La policy sull'azienda; il pannello; le fixture pgTAP; la postura |

Modificati: cinque CSV (`codici_errore`, `messaggi_errore`, `tabelle_gestibili`, `storico_set_storicizza`,
`storico_scope_policy`), i mirror `20260925-30`, `20260821-30` e `20260213-05`, `ci_apply/20260205-41`, `provision_zeroerp.sql`.

**Dove la costruzione si scosta dal disegno:** il rimborso su un canale ritirato lo ferma il guard della distinta, non una
modifica a `fn_conferma_sistemazione`. Il rimborso crea una distinta, quindi la regola sta in una sede sola.

**I pgTAP.** Nuovo: `pagamenti/test-enti-incasso-verbi-e-ritiro-v1` (47 casi). Adeguati dodici file che scrivevano il canale a
mano o ne asserivano la forma di prima.

**Provato**, su copie usa e getta e in `ROLLBACK`:

* i diciotto changeSet in ordine, con i CSV simulati; il test nuovo e gli adeguati verdi come `zeroerp_app`;
* l'annullamento dei changeSet, in ordine inverso, senza errori;
* la corsa con due sessioni, quattro casi: ritiro e cambio di centro contro distinta che nasce, distinta contro ritiro e
  cambio di conto. Chi arriva secondo aspetta e riceve il rifiuto giusto.

**Senza esito:** la suite pgTAP intera, prima e dopo, su una copia usa e getta. Era in corso alla consegna e il risultato non è
stato scritto. Resta nella chiusura (§23).

**Non provato:** l'apply vero di Liquibase col suo caricatore di CSV, e i dati di dbdev.

**Che cosa resta:**

* [x] changeSet, CSV, pgTAP, guide, prove (2026-12-16)
* [x] `/verifica-db` (2026-12-16, §20.13)
* [x] R-G5-1 in `Tito-dev` (team BE/FE): committata il 2026-12-16 su `dev/backend-tid` (`a6babecb5`), entrata con la PR #488
* [x] apply, `db-ci-apply`, pgTAP, doc rigenerata, commit (Tid, 2026-12-16)

### 20.13 La revisione (`/verifica-db`, 2026-12-16)

**Corretto:**

* `-34`: il controllo del ritiro riconosceva la distinta di un ripensamento dal solo `meta`, il trigger del `-35` anche da
  `origine = 'GENERATA'`. Due predicati diversi per la stessa regola: ora sono uguali.
* Sei pagine `manual/` che il giro lasciava indietro: `trgfn_enti_incasso_guard_conto_incasso` (il conto di chi non è una nostra
  azienda ora è rifiutato), `vendite_contabili`, `fn_apri_distinta`, `fn_modifica_distinta`, `fn_ripensa_righe` e
  `fn_conferma_sistemazione` (il canale ritirato).
* Due pagine indietro dal giro 4b: `fn_conferma_sistemazione` e `vw_eccedenze_da_sistemare` dichiaravano come scoperti casi che
  il 4b ha chiuso (eccedenza impegnata, segno del fondo, residuo della destinazione, totale zero).

**Provato** sullo scratch, da owner, in `ROLLBACK`, coi CSV e le automazioni simulati (storico compreso):

* il test nuovo, 47 su 47;
* i 402 file pgTAP vicini (`pagamenti`, `dbops`, pannello, emittenti, filiali, centri, termini), prima e dopo. Nessun
  rosso nuovo che venga dai changeSet. I rossi nuovi stanno in tre file che da owner non possono essere verdi, perché provano la RLS e i `GRANT`:
  `rls/test-rls-pagamenti-perimetro`, `test-porta-pagamenti-postura-v1` e `test-distinta-numerazione-registro-v1`;
* altri due file si interrompono allo stesso modo anche senza i changeSet: `test-clienti-garanzia-tipo-catalogo-v1` e
  `test-veste-revocata-v1`.

**Dopo l'apply** (Tid, 2026-12-16): pgTAP verdi come app, quindi anche la RLS e i `GRANT`; il caricatore CSV di Liquibase ha
girato. **Non provato:** la ricostruzione da zero.

---

## 21. Il giro dei metadati

I `COMMENT` si riscrivono interi, al presente, secondo `linee-guida-sql.md` §5d, dopo i giri di codice: un oggetto che il 4b o
il 5 riscrive prende lì il suo testo nuovo. Riletto sul catalogo di dbdev il 2026-12-16.

⚠️ L'elenco qui sotto è quello di partenza. Che cosa si è fatto davvero è al §21.1.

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

### 21.1 La costruzione (2026-12-17)

Sei changeSet, `20261216-58 … -63`, applicati il 2026-12-17. Nessuna istruzione cambia: per il BE/FE non c'è niente da fare.

| ChangeSet | Che cosa |
| --- | --- |
| `-58` | 65 `COMMENT`: centri, canali, cataloghi degli stati, matrici, mandati, `sistemazioni` |
| `-59` | 37 `COMMENT`: distinta, lotti, righe, movimento, con le loro policy, trigger e funzioni |
| `-60` | `vw_rate_fuori_capienza` e `vw_saldi_rate` |
| `-61` | Quattro guard di `pagamenti`: `COMMENT` e commenti del corpo |
| `-62` | `script.fn_check_riga_contabile_eliminabile`, lo stesso |
| `-63` | `anagrafiche.trgfn_sepa_mandati_guard`, lo stesso |

M10 e M17 erano già chiuse dal giro 4b. Tutte le altre voci della tabella sono chiuse qui.

**Falsi che l'elenco non aveva:**

* `trgfn_sistemazioni_guard_atto_terminale` rimandava alla correzione guidata, ritirata: ora nomina il ripensamento;
* `righe_lavorabili` diceva che sotto una `CHIUSA` le righe si lavorano ancora;
* la policy delle distinte e altri testi dicevano che l'operatore «scrive»: l'applicazione legge soltanto;
* il registro della distinta era chiamato `DISTINTA`: la famiglia è `DISTINTA_INCASSO`;
* M2, M3, M9, M15 e la correzione guidata stavano anche nei commenti dei **corpi**, non solo M6.

**Il presidio:** `pagamenti` entra in `dbops/test-comment-al-presente-v1`, con la check di `script` fra gli oggetti fuori schema.

**Provato** sullo scratch, da proprietario, in `ROLLBACK`: i sei changeSet per intero; il presidio da 3 rossi a verde; i 14 pgTAP
vicini, stesso esito con e senza; nei sei corpi le istruzioni sono identiche, tolti i commenti; il rollback riporta
catalogo e corpi com'erano. L'apply vero è del 2026-12-17.

**Restano senza `COMMENT`** le colonne delle cinque viste, come nelle altre famiglie già riscritte: non erano nell'elenco.

**Guide verificate** (`guide_coinvolte.py --oggetti`, 2026-12-17), contro i testi nuovi:

* `gestione-dei-pagamenti`, letta per intero: **coerente**. L'azienda che la guida fa venire dal lotto la passa
  `fn_get_or_create_vendite_contabile` a `fn_get_emittente_distinta` come azienda data: i due testi dicono la stessa cosa;
* `gestione-conti-bancari` (i mandati SEPA), `uso-di-obsoleto` (il canale, gli stati, gli elenchi) e
  `pgtap-come-si-scrive-un-test` (le fixture di `pagamenti`), lette nelle sole parti che toccano questi oggetti: **coerenti**.

Nelle pagine `manual/` i falsi si sono cercati per parola, non con una rilettura: «correzione guidata» resta in tre pagine,
nelle note storiche.

### 21.2 R-DB-G5-1 — i `null` annidati, e D-META-1

La richiesta è al §20.10. Confermata su PostgreSQL: `jsonb_strip_nulls` toglie i `null` a ogni livello, mentre la regola
dichiarata («una chiave a `null` prende il `DEFAULT`») riguarda solo il primo.

**Il censimento** (2026-12-17). La stessa regola è scritta in quindici funzioni di nascita, quelle che passano i dati ricevuti a
`script.fn_scrivi_riga_da_jsonb`:

* **perdono dati, cinque**, perché ammettono una colonna `jsonb`: `pagamenti.fn_crea_ente_incasso` (`regole_match`, `meta`) e
  `magazzino.fn_crea_magazzino`, `fn_crea_ubicazione`, `fn_crea_lotto`, `fn_crea_asset` (`meta`);
* **non ne perdono, dieci**, perché ammettono solo colonne semplici: `pagamenti.fn_crea_riga_contabile`, le sei
  `magazzino.fn_aggiungi_…` dei documenti interni, `anagrafiche.fn_crea_billing_account`, `fn_crea_specializzazione_ruolo`,
  `fn_crea_cliente`.

⛔ La cura non sta in `fn_scrivi_riga_da_jsonb`: lì un `null` in modifica vuol dire «scrivi `NULL`».

**D-META-1 — dove sta la regola? Deciso: (a), Tid, 2026-12-17.**

* **(a), consigliata: un building block in `script`** che toglie le chiavi a `null` del solo primo livello, usato da tutte e
  quindici. La regola ha una sede sola, e una colonna `jsonb` aggiunta domani a un elenco non riapre il difetto.
* (b) Il building block solo nelle cinque che perdono dati: meno funzioni ricreate, ma dieci copie della regola restano.

**La costruzione (2026-12-17).** Quattro changeSet, applicati il 2026-12-17: gli altri tre pretendono il primo.

| ChangeSet | Che cosa |
| --- | --- |
| `-64` | `script.fn_togli_chiavi_null`, il building block: pura, `IMMUTABLE`, solo il primo livello |
| `-65` | Le dieci nascite di `magazzino` |
| `-66` | Le tre di `anagrafiche` |
| `-67` | Le due di `pagamenti` |

Nei corpi cambia solo quella chiamata (e due righe di commento che nominavano la vecchia); firme, GRANT e `COMMENT` restano.
**Che cosa cambia per chi chiama:** un `null` dentro `regole_match` o `meta` ora si conserva. Per il BE/FE non c'è niente da fare.

**Il presidio:** `script/test-fn-togli-chiavi-null-v1` (10 casi): nessuna funzione che scrive una riga da jsonb usa
`jsonb_strip_nulls`, e le quindici chiamano il building block. Il comportamento lo provano il caso 48 di
`pagamenti/test-enti-incasso-verbi-e-ritiro-v1` e i casi 23 e 24 di `magazzino/test-colonne-ammesse-e-nascita-anagrafiche-v1`.

**Provato** sullo scratch, da proprietario, in `ROLLBACK`: il caso 48 e il 23 sono rossi senza i changeSet e verdi con; gli altri
pgTAP che toccano queste funzioni, lanciati coi dieci changeSet insieme, danno gli stessi conteggi con e senza; il rollback
riporta funzioni, GRANT e `COMMENT` com'erano. L'apply vero e i pgTAP di Tid, verdi, sono del 2026-12-17.
`anagrafiche/test-clienti-garanzia-tipo-catalogo-v1` da proprietario si interrompe anche senza questi changeSet.

**Guide verificate** (`guide_coinvolte.py --oggetti` sulle quindici, 2026-12-17): nessuna descrive che cosa succede a un `null`
annidato, quindi nessuna è indietro: `gestione-dei-pagamenti` letta per intero; `gestione-magazzino`, `generazione-cliente`,
`gestione-delle-istanze-utility` cercate sui punti che nominano queste funzioni. `soggetti-e-ruoli-anagrafici`,
`architettura-multi-face-auth`, `pgtap-come-si-scrive-un-test` e la nota `_emittente-del-billing-account` nominano funzioni il
cui comportamento non cambia. Aggiornate le pagine `manual/` del canale, delle quattro anagrafiche di magazzino e di
`fn_scrivi_riga_da_jsonb`; nuova quella del building block.

### 21.3 La verifica (`/verifica-db`, 2026-12-17)

Corretto prima dell'apply, solo testi:

* `-58`: `lavorata` la leggono anche `script.fn_check_riga_ripensabile` e `script.fn_check_scarto_chiudibile`;
  `is_registrabile` anche `pagamenti.fn_modifica_distinta`. Il `COMMENT` non li nominava;
* `-61`, `trgfn_sistemazioni_guard_atto_terminale`: `chk_sistemazioni_eseguita` non guarda `user_esecuzione`. La svuota
  `fn_annulla_sistemazione`, e nessun vincolo la controlla;
* `-61`, `trgfn_vendite_contabili_righe_marca_fondo_eseguito`: il corpo citava strade verso `POSTATA` che non esistono
  (correzione a mano, import, seconda registrazione);
* documentazione: `linee-guida-sql.md` §5d (l'elenco degli schemi del presidio era fermo a `ui`), la pagina di
  `vendite_contabili_righe_stati` e la data su quella di `fn_scrivi_riga_da_jsonb`.

**Riprovato** sullo scratch, da proprietario, in `ROLLBACK`: i dieci changeSet e 55 pgTAP, nessuna asserzione peggiora.

Corretto dopo l'apply: `script/test-rubinetto-primo-motivo-v1` contava 78 funzioni sull'helper del primo motivo. Sono 79 dal
`20261216-35`, il guard del ritiro dei canali.

**D-META-2 — il `20261216-45`. Deciso: (b), Tid, 2026-12-17.** Il changeSet era applicato e pushato, e la CI era rossa al cancello
`guardrail_forme_changeset.py`: `p_tabella` ha perso il `%TYPE`, `p_id` è un id nudo senza la ragione. Una
modifica al file riscrive la firma e aggiunge `validCheckSums: ANY`. La firma risultante è identica a quella
viva, ma di regola un changelog pushato non si modifica.

* (a), consigliata: si ripristina il file e si aggiungono in testa le due righe `# type-perso: ammesso — …` e
  `# id-senza-type: ammesso — …`. Sono commenti YAML, il checksum non cambia. Un changeSet nuovo ri-ancora la firma a corpo
  identico, come il `20261125-48` per il `-39`.
* **(b)** Si tiene la modifica: un file solo, ma il checksum del `-45` non si controlla più.

Col cancello rosso la CI si fermava prima di Liquibase e dei pgTAP: la corsa dopo il push è la prima che prova la ricostruzione
da zero coi changeSet di questi giri.

## 22. I presidi (2026-12-17)

Nessun changeSet: cambiano solo i pgTAP e le pagine `manual/`. Per il BE/FE non c'è niente da fare.

L'elenco del 2026-12-16 era in parte superato: i quattro codici dei canali, il blocco dello spegnimento di canali e centri e il
lucchetto di `codice_interno` li aveva già chiusi il giro 5. Il censimento è stato quindi rifatto dal catalogo: i codici sollevati
dalle funzioni di `pagamenti`, dai trigger delle sue tabelle e dalle check di `script` sullo stesso dominio, cercati nei pgTAP.
Mancavano **dodici** codici di questo schema, cinque dei quali l'elenco non nominava; in più `E_CONFIG_MANCANTE` nella conferma ed
`E_DATA_ERRATA` sui mandati, asseriti altrove ma non qui. Quasi tutti avevano già un test, che però si accontentava di `P0001` o di un pezzo di frase: si è corretto quello.

| Codice | Dove si asserisce |
| --- | --- |
| `E_SISTEMAZIONE_TRANSIZIONE_NON_AMMESSA` | `test-sistemazioni-registro`, 11 e 14 (nuovo: da `BOZZA` verso un altro stato) |
| `E_CONFIG_MANCANTE` nella conferma | `test-sistemazioni-giro-completo`, 13 e 13-bis (nuovi: senza il centro delle compensazioni) |
| `E_CONTABILE_DATI_OBBLIGATORI` | `test-sistemazioni-giro-completo`, 4; `test-fn-get-or-create-vendite-contabile`, 8 e 10 (nuovo: la data) |
| `E_CONTABILE_SISTEMAZIONE_CON_LOTTO` | `test-sistemazioni-giro-completo`, 9 |
| `E_CONTABILE_STATO_NON_CONFIGURATO` | `test-fn-get-or-create-vendite-contabile`, 11 e 12 (nuovi: stato assente, stato spento) |
| `E_CONTABILE_RIAPERTURA_NON_MANUALE` | `test-contabili-origine-e-quadratura`, 8 |
| `E_RIGA_CONTABILE_ABBINAMENTO_INCOMPLETO` | `test-righe-contabili-guard-dati`, 2 e 3 |
| `E_RIGA_CONTABILE_TRANSIZIONE_NON_AMMESSA` | `test-contabile-validabile-v1`, 14 |
| `E_DATA_ERRATA` e `chk_sepa_mandati_date` di `sepa_mandati` | `test-sepa-mandati-date-v1` (file nuovo, 8 casi) |
| `E_CONTABILE_CANALE_DI_ALTRO_EMITTENTE`, `E_CONTABILE_EMITTENTE_OBBLIGATORIO` | `test-distinta-numerazione-registro-v1`, 9, 10 e 15 |
| `E_RATA_NON_TROVATA` | `test-fn-get-saldi-rate-v1`, 6 |
| `E_RIGA_CONTABILE_RATA_INCOERENTE` | `test-abbinamento-rata`, 2 |
| `E_SISTEMAZIONE_ANNULLO_NON_AMMESSO` | `test-sistemazione-annullo-riporto`, 13 (nuovo) |

**Un verde falso, trovato così.** Il caso 9 di `test-sistemazioni-giro-completo` pescava «l'ultimo lotto» dal database. Senza lotti
il rifiuto era `E_CONTABILE_LOTTO_ALTRA_AZIENDA`, di un altro guard: il presidio dichiarato non girava. Ora il lotto si costruisce,
nella stessa azienda della distinta.

**Provato** sullo scratch, in `ROLLBACK`, da proprietario e come app: gli undici file sono verdi come app. Da proprietario
`test-distinta-numerazione-registro-v1` ha due rossi, gli stessi di prima: provano la RLS. Prova di mutazione, da proprietario: tolta
la regola, diventa rosso il caso che la dichiara. Non è stata fatta per `E_RATA_NON_TROVATA`, `E_CONTABILE_EMITTENTE_OBBLIGATORIO`,
il centro mancante nel caso 8 e lo stato assente nel caso 11. I due cancelli statici dei pgTAP sono verdi.

**Restano scoperti, dichiarati:**

* `E_CONTABILE_STATO_NON_CONFIGURATO` è asserito in una sola delle cinque funzioni che lo sollevano: nelle altre quattro lo stato è
  scritto nel corpo, e spegnerlo lo vietano i guard sulle righe che lo usano;
* le unicità del mandato attivo, che nascono col cantiere SDD (S-A13);
* undici codici di building block comuni (`script.trgfn_storico_generic`, `dbops.trgfn_tx_id_managed` e altri), fuori da questo
  schema.

**Guide verificate** (`guide_coinvolte.py --oggetti`, 2026-12-17): `gestione-dei-pagamenti`, `uso-di-obsoleto`,
`gestione-conti-bancari`, `pgtap-come-si-scrive-un-test`. Nessuna è indietro: non cambia nessun comportamento. Corrette sette pagine
`manual/`; quella di `transizioni_stati_contabile_riga` diceva, già a torto, che nessun test prova il rifiuto del guard.

✅ Il blocco di riga e la lettura dello stato nella stessa frase: presidio scritto il 2026-12-16 (§19.13).

## 23. La chiusura

* [x] La suite pgTAP intera, una volta (Tid, 2026-12-17).
* [x] Il copione [collaudo-in-app-incassi-distinte-e-sistemazioni](../../work-in-progress/collaudo-in-app-incassi-distinte-e-sistemazioni.md) aggiornato al
  ripensamento, ai verbi e alle sistemazioni del 4b (2026-12-17). Scritto da guida, brief e testi a video: nessun passo è stato
  eseguito.
* ➡️ Il collaudo a video con un operatore (Tid), passato al copione il 2026-12-18, che resta aperto in `work-in-progress/`: i giri BE/FE dell'elenco degli incassi da risolvere, del ripensamento con la
  forzatura e delle righe dai verbi non l'hanno avuto (§14.19, §14.19-bis, §15.10).
* [x] Nel [brief degli incassi](../../work-in-progress/brief-incassi-riconciliazione-rate-promemoria.md) sono marcate le decisioni completate (D14-c,
  R-16.1, Q-A/γ) e revocate (C-4, D20-b, parte di D3-a e di D12-d), con un riquadro in testa al suo §2-bis (2026-12-17). In più
  **D20-c**, che l'elenco non nominava: a distinta chiusa la scartata non si riprende, si ripensa. C-4 e Q-A/γ sono marcate anche
  nei brief archiviati dove sono nate.
* [x] Le decisioni qui sotto (Tid, 2026-12-17): D-CH-1, D-CH-2 e D-CH-3 prese.
* [x] La voce in `.codex/PROJECT_CONTEXT.md` lascia il posto a quella del collaudo, e questo documento va in `work-done/2026/`
  accanto alla storia (Tid, 2026-12-18).

### Le decisioni per Tid

**D-CH-1 — una distinta manuale su un centro interno. ✅ Decisa da Tid, 2026-12-17: (a).** Costruita e applicata, sotto. Trovata il 2026-12-17 aggiornando il copione (§7 là). Il giro 5 ha tolto i
centri interni dai canali (S-A8), ma una distinta **senza canale** si apre ancora su `Fondi Fattura` o `Compensazione`: nessun guard
di `vendite_contabili` guarda le bandiere del centro, e la tendina di `ApriDistintaDialog.vue` li offre. Ciò che vi si registra salda
la fattura ma resta fuori dall'`incassato`.

* **(a)** Il database lo rifiuta alla nascita di una distinta `MANUALE` o `AUTOMATICA`, con un codice suo, e la finestra non li
  propone più (il lookup ha già la colonna `interno`, la usa il form del canale). **Raccomandata:** completa S-A8, e la guida dice già
  che quei due centri li usa solo il sistema. È un changeSet, il suo pgTAP e una richiesta al BE/FE. Le `GENERATA` restano ammesse.
* (b) Solo la finestra: la regola resta senza una sede nel database.
* (c) Com'è, dichiarato nella guida.

**D-CH-2 — D8 del brief degli incassi. ✅ Decisa da Tid, 2026-12-17: (a), allo scadenzario.** Una prima chiusura, lo stesso giorno,
poggiava su una spiegazione sbagliata della sessione DB: che un credito grande da rimborsare si vedesse in «Eccedenze». Riletta `fn_get_eccedenze_fatture`: la
vista tiene solo i documenti il cui residuo ha **attraversato** lo zero. Una nota di credito non ancora rimborsata non c'è.

* Chiusa: come la nota di credito entra nel saldo per rata (una rata negativa), e come si rimborsa (una riga negativa di una distinta,
  con la rata cercata per cliente).
* Rimandata: **dove si vedono i crediti ancora da rimborsare**. La rotta `GET /pagamenti/rate/` ha già i dati, manca la pagina: è lo
  scadenzario (brief incassi §3.4).
* **(a)** Resta nel brief degli incassi come parte dello scadenzario, uno sviluppo futuro. **Scelta:** non blocca la chiusura
  di questo brief. (b) Si costruisce subito una pagina delle note di credito da rimborsare.

**D-CH-3 — i residui fuori da questo schema. ✅ Chiusa** (Tid, 2026-12-17: le prime due si sistemano, la terza si scarta). Riscritta la
testata della guida `numerazione-documenti-e-codici`, con «Vedi anche» e senza link ai brief; la guida `fatturazione` ha il capitolo
sulle soglie della fattura minima.

### D-CH-1, la costruzione (2026-12-17)

| File | Che cosa fa |
| --- | --- |
| `20_code/pagamenti/20261217-31` | `trgfn_vendite_contabili_guard_centro_interno` e il suo trigger `a10`, solo `INSERT`, su ogni origine diversa da `GENERATA` |
| `codici_errore.csv`, `messaggi_errore.csv` (id 1715) | `E_CONTABILE_CENTRO_INTERNO`, `DATO_ERRATO`, campo `centro_riscossione_id` |
| `test-distinta-giro-2a-v1` | 18a … 18e: il verbo sui due centri, l'automatica, la generata che nasce, il controllo sulla banca |

Basta la nascita: centro e origine sono lucchetti `a03`. Tre pgTAP costruivano una distinta manuale su un centro interno, e sono
adeguati: `test-abbinamento-rata` (ora `GENERATA`), `test-contabile-guard-ente-centro-v1` (ora `CASSA`),
`test-fn-check-registro-disattivabile-v1` (prendeva il primo centro per id).

**Provato** sullo scratch in `ROLLBACK`, da proprietario, col seed simulato: i 51 pgTAP che nominano distinte o centri danno lo stesso
esito con e senza, e i casi 18a … 18c sono rossi senza il changeSet. **Applicato** da Tid il 2026-12-17: il changeSet è su scratch e dbdev, i quattro pgTAP qui sopra sono verdi, la doc è
rigenerata. Le distinte già nate non si toccano.

**Non copre:** un centro con distinte manuali, ma senza canali, può ancora diventare interno (solo un SUPER_ADMIN). Dichiarato nella
pagina `manual/` del guard.

### La richiesta al team BE/FE

* [x] **R-CH-1 — il testo della distinta registrata.** `pagamenti.distinte.stato_info.chiusa`, in `it.json` e `en.json`, dice «si
  corregge con una distinta di segno opposto»: oggi si **ripensa**. Nessuna urgenza, va con R-CH-2.
* [x] **R-CH-2 — la tendina dei centri di «Apri distinta»** (`ApriDistintaDialog.vue`): non propone i centri interni, col filtro
  `interno` che `CanaleIncassoDrawer.vue` usa già sullo stesso lookup. Sbloccata.
* [x] **R-CH-3 — il codice nuovo**, sbloccata: `error_policies_generated.py` rigenerato, il messaggio di riserva in
  `error_messages_fallback.py`, la riga in `api_pagamenti.md`. Il campo `centro_riscossione_id` la finestra lo accende già.

### Risposta del team BE/FE (2026-12-18)

| Richiesta | Che cosa si è fatto | File |
| --- | --- | --- |
| R-CH-1 | La riga di stato della distinta registrata dice «una riga sbagliata si ripensa», con la parola dell'azione «Ripensa» | `frontend/src/locales/it.json`, `en.json` |
| R-CH-2 | La tendina dei centri filtra `interno = false`, come quella del canale. Il centro derivato da un canale non è mai interno (`E_ENTE_INCASSO_CENTRO_INTERNO`), quindi il filtro non nasconde il valore derivato | `ApriDistintaDialog.vue` |
| R-CH-3 | Policy rigenerate dal catalogo (il diff è il solo codice nuovo, `DATO_ERRATO`); ripiego senza `%s`; in `api_pagamenti.md` il paragrafo dell'apertura e la riga della tabella degli errori | `error_policies_generated.py`, `error_messages_fallback.py`, `api_pagamenti.md` |
| Prova | Test DB nuovo dal service vero: su ogni centro interno `crea_distinta` è rifiutata con `E_CONTABILE_CENTRO_INTERNO`, status 400, campo `centro_riscossione_id`, e il lookup marca `interno` quei centri e nessun altro | `test_riga_elimina_e_transizioni_db.py` (27 test verdi) |

Il [copione del collaudo](../../work-in-progress/collaudo-in-app-incassi-distinte-e-sistemazioni.md) è allineato: §2.3 e §4.4 attendono il comportamento
nuovo, il §7 non ha più punti noti. Guida `gestione-dei-pagamenti`: **coerente** (dice già che una distinta a mano non nasce su un
centro interno).

**Guide verificate** (`guide_coinvolte.py --oggetti`, 2026-12-17): `gestione-dei-pagamenti` aggiornata: una
distinta a mano non nasce su un centro interno. `fatturazione` e
`numerazione-documenti-e-codici` aggiornate con D-CH-3. `pgtap-come-si-scrive-un-test` e `uso-di-obsoleto` **coerenti**.
