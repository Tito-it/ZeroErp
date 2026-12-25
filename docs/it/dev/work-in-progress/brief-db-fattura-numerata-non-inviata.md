# Brief DB — La fattura numerata e non ancora inviata

## ⏭️ Chi riparte — aggiornato al 2026-12-25, dopo l'apply della lista dei recuperi

**Riparte: la sessione DB**, con le richieste dei §13.7 e §13.8; in parallelo il team BE/FE, col resto del §13.2
(riga 4-bis). Il lato DB del passo 5 è chiuso: `20261224-46` e i quattro
CSV della lista dei recuperi sono **applicati** da Tid il 2026-12-25, pgTAP verdi dal runner, doc rigenerata,
committato su richiesta di Tid (§13.6, «Esito dell'apply»). I passi 1 … 4 sono applicati e committati; il racconto
dei giri chiusi è nell'archivio
[brief-db-fattura-numerata-non-inviata-storia](../work-done/2026/brief-db-fattura-numerata-non-inviata-storia.md),
con la stessa numerazione dei paragrafi.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | ✅ `/verifica-db` in una sessione nuova, fatta il 2026-12-24 | §13.6 «Esito della verifica critica» | — |
| 2 | Tid | ✅ apply di `20261224-46` coi quattro CSV `ui/lista_*`, pgTAP dal runner, doc auto-generata rigenerata, il 2026-12-25 | §13.6 «Esito dell'apply» | — |
| 3 | team BE/FE | ✅ blocco A, fatto il 2026-12-25: il file generato degli errori coi sei ripieghi, le quattro chiavi nei locales e le quindici chiavi delle colonne della lista (K-20). `check_i18n_keys` è verde | §13.2 A, «Esito» | — |
| 4 | team BE/FE | ✅ K-12, K-13 e K-14, fatti il 2026-12-25: la domanda, il gesto, la schermata dalla riga del contatore | §13.2 B, «Esito di K-12, K-13, K-14» | — |
| 4-bis | team BE/FE | ✅ La lista dei recuperi (K-20), fatta e committata il 2026-12-25 (§13.6, «Esito di K-20»). ✅ Il pannello dei legami (K-3), i lettori che il recupero cambia (K-15 … K-17) e il ricalcolo dopo il consumo del plafond (K-19) sono fatti e committati il 2026-12-25 | §13.2, «Esito di K-3, K-15 … K-17, K-19» | — |
| 4-ter | sessione DB | **il registro recuperabile**: un predicato in lettura, che il drawer legge per mostrare il pulsante solo dove il recupero esiste | §13.7 A | — |
| 4-quater | team BE/FE | leggere il predicato nel dettaglio del registro e accendere il pulsante da lì | §13.7 A | 4-ter |
| 4-quinquies | sessione DB | gli utenti `pgtap_…` super admin rimasti su dbdev: trovare chi li lascia, poi la pulizia con l'ok di Tid | §13.7 B | — |
| 4-septies | sessione DB | **l'annullo del lotto dopo un recupero**: la fattura col PDF superato esce dal lotto (deciso da Tid, 2026-12-25) | §13.8 | — |
| 4-sexies | Tid | la domanda 5 aperta da K-12 … K-14 | §13.2 B, «Domande aperte» | — |
| 5 | sessione DB | **un controllo nella numerazione: il riepilogo IVA contro le righe**. Il ricalcolo che mancava dopo il consumo del plafond (K-19) è ✅ risolto nel backend il 2026-12-25; la numerazione però non si accorgerebbe di un altro caso simile | §13.9 | — |
| 5-bis | sessione DB | un indice su `vendite.recuperi_numeri_fatture (fattura_id)` | §13.2, «Verifica critica» | — |
| 6 | Tid | il via al secondo giro, la strada A (S-7) | §2.1, §6 | 4 |

**Decisioni aperte di Tid:** nessuna. Senza fretta: la guida dello SDI (T-4) e la guida dei legami della fattura
(§5.1).
**Da committare:** niente. K-3, K-15 … K-17 (§13.2 C, «Esito»), il rimedio di K-19 (§13.9) e K-20 (§13.6, «Esito di K-20») sono committati il 2026-12-25 su `dev/backend-tid`. Il blocco A e K-12, K-13, K-14 sono committati il 2026-12-25 su `dev/backend-tid`, su
richiesta di Tid dopo la verifica critica, con le pagine API allineate (§13.2 B, «Esito»). La pulizia del brief, l'archivio, il passo 5 (§13) e la lista dei recuperi (§13.6) sono
in un commit solo, del 2026-12-25.

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-22. **A chi:** Tid e team DB.
> **Ultima revisione: 2026-12-25** (la lista dei recuperi è applicata; la pulizia del brief è del 2026-12-24: i
> giri chiusi sono nell'archivio).
> **Origine:** la chiusura di
> [brief-db-contatori-non-arretrano](../work-done/2026/brief-db-contatori-non-arretrano.md) (§3.4 e §4.1). Lì Tid ha
> deciso che il contatore di un registro va solo avanti, e che le due strade per una fattura numerata per errore e
> non ancora inviata si aprono a parte, in un brief solo (Tid, 2026-12-22).
> **Brief vicini verificati** (2026-12-22): nessuno in `work-in-progress/` tratta la fattura numerata e non inviata,
> la discesa del contatore o il ritorno da DEFINITIVA. Archiviato e letto per la storia:
> [brief-db-contatori-non-arretrano](../work-done/2026/brief-db-contatori-non-arretrano.md), che costruisce il guard
> di monotonia che questo sviluppo deve attraversare.
>
> **Guide verificate**: gli esiti, giro per giro, sono nell'archivio (testata, §4.3, §8.6, §10, §11.6 «Le guide»,
> §12.7 «Le guide e le pagine»). Due guide erano contraddette, e sono state riscritte come revoche decise da Tid:
> [numerazione-documenti-e-codici](../../guide/numerazione-documenti-e-codici.md) §6.7 (D-3) e
> [iva-risolutore-di-riga](../../guide/iva-risolutore-di-riga.md) (D-10). Le altre erano indietro e sono
> aggiornate, oppure coerenti. Restano senza una guida loro lo SDI e i legami della fattura (§5.1). Le guide del
> passo 5 sono nel §13.4: tutte coerenti.
>
> **Come si legge questo documento**: i titoli portano la numerazione di sempre, perché changeSet, pgTAP e pagine
> `manual/` citano i paragrafi. Un paragrafo che qui ha solo una riga di rimando è nell'archivio, per intero e con
> lo stesso numero.

## 1. Il problema

La fattura riceve il numero entrando in DEFINITIVA, e va allo SDI nello step dopo, INVIATA. Un errore trovato in
mezzo oggi si ripara solo con la nota di credito e una fattura nuova, come se la fattura fosse già uscita. Il
contatore non aiuta: dal 2026-12-22 la tabella non lo lascia abbassare (guard di monotonia, DELETE_BLOCK,
LOCK_COLUMNS), e un numero tolto a mano in mezzo alla sequenza lascerebbe un buco o un doppio.

Quasi sempre l'errore sta nel **contenuto** (righe, IVA, rate, cliente) e non nel numero.

| Quando | Rimedio | Il contatore |
| --- | --- | --- |
| L'errore avviene **durante** la numerazione | rollback: il motore è transazionale | torna indietro da solo, senza buchi |
| La fattura è **numerata (DEFINITIVA, o INVIATA col tentativo SDI non partito: D-2)** e non ancora inviata | strada A (§2.1) o procedura di recupero (§2.2) | fermo con la A; scende con la procedura |
| La fattura è **scartata dallo SDI** | si rimanda corretta con lo stesso numero e la stessa data (prassi fiscale, da confermare col commercialista) | fermo |
| La fattura è **arrivata allo SDI** | non si tocca (Tid, 2026-12-22): nota di credito e fattura nuova | va avanti |

## 2. Le due strade

### 2.1 Strada A — correggere tenendo numero e data

Si corregge il contenuto della fattura numerata e non inviata, senza toccare numero, data e contatore. È uno
sviluppo sulla macchina a stati della fattura, non sul contatore: il guard di monotonia non entra in gioco.

### 2.2 La procedura di recupero — liberare la coda

Costruita nei passi 1 … 4. Com'è oggi la descrive la guida della
[fatturazione](../../guide/fatturazione.md), nelle sezioni sul recupero dei numeri e sui tentativi di invio allo
SDI. La regola di Tid del 2026-12-22, la forma in due pezzi (domanda e verbo) e la gara con l'invio allo SDI sono
nell'[archivio](../work-done/2026/brief-db-fattura-numerata-non-inviata-storia.md), §2.2.

## 3. Le decisioni per Tid

Tutte decise, e costruite nei passi 1 … 4. Il testo, con le riscritture e le righe superate, è
nell'[archivio](../work-done/2026/brief-db-fattura-numerata-non-inviata-storia.md), dove ogni sigla ha il suo
paragrafo: D-2 … D-13 nel §3; C-1 … C-3 nel §4.3; S-1 … S-6 e S-8 nel §6; P-1 e P-2 nel §8.2; P-4 e P-5 nel §8.5;
Q-1 … Q-4 nel §10; V-P2-1 nel §10.1; R-1 … R-5 nel §11.5; D-RC-1 nel §11.7; T-1 … T-4 nel §12.4.

Qui restano le due che un giro deve ancora costruire o far confermare: D-1, che è la strada A, e le risposte
fiscali di D-4, che aspettano il commercialista. S-7, che fissa il perimetro della strada A, è nel §6.

* ✅ **D-1 — Come corregge la strada A: rigenerando dalle sorgenti** (Tid, 2026-12-22, dopo l'analisi critica).
  La fattura è una proiezione delle attività fatturabili: correggerla a mano la farebbe divergere dalla commessa.
  Si corregge la **sorgente** e il sistema **rigenera** il contenuto della fattura (righe, riepiloghi IVA,
  scadenze) **tenendo la testata**, con numero, data e registro. La modifica a mano resta al più un'eccezione per i
  campi che non vengono dalle sorgenti, da censire (§4).
  * **L'ostacolo da superare**: oggi rigenerare passa dal reset del lotto, che cancella e ricrea le fatture, e una
    fattura numerata non si cancella (`E_FATTURA_NUMERATA_NON_CANCELLABILE`). Serve una rigenerazione **sul posto**
    della fattura numerata, che svuota e ricalcola i satelliti senza toccare la testata. Va attraversato anche il
    congelamento dei satelliti (`trgfn_fattura_satellite_guard_congelamento`).
  * **Serve anche allo scarto SDI**: rimandare la fattura scartata corretta, con lo stesso numero, è la stessa
    operazione (nuovo tentativo in `vendite.fatture_sdi`).
  * Superata la domanda di partenza («quali campi si possono cambiare, restando in DEFINITIVA o tornando a
    EMESSA»): lo stato in cui avviene la rigenerazione resta da fissare nel censimento (§4).
* ✅ **D-4 — le risposte fiscali.** Il resto di D-4 (la data del contatore scende col numero) è costruito, ed è
  nell'archivio.
  * ✅ **Le risposte fiscali** (Tid, 2026-12-23; le quattro di prassi restano da far confermare al commercialista,
    senza fermare il giro):
    * **la scartata** si rimanda corretta con lo **stesso numero e la stessa data**, entro cinque giorni dallo
      scarto (circolare 13/E del 2018): il termine è un avviso;
    * **il numero mai trasmesso si riusa**: una fattura è emessa quando parte per lo SDI, prima è un documento
      interno. Restano la traccia senza scadenza (C-3) e l'avviso sul PDF scaricato (S-6);
    * **la data, di regola, non si cambia**: la fattura rinumerata tiene la sua. Se così parte fuori dal termine
      di trasmissione (12 giorni per l'immediata, il 15 del mese dopo per la differita) il programma **avvisa** e
      non ferma: la sanzione è di chi ha corretto tardi;
    * **il programma non cambia mai la data da solo** (Tid, 2026-12-23, confermato su un esempio). La data è una
      scelta dell'operatore; il programma controlla che non sia sbagliata e **propone l'intervallo ammesso**: non
      prima della fattura emessa che la precede nel secchio, non dopo quella emessa che la segue. Se la data
      vecchia non è più ammessa il programma **rifiuta** e dice fra quali date si può scegliere, non ne mette una
      lui. ⚠️ Corregge la regola qui sopra, dove le liberate «prendono una data nuova»: la sceglie l'operatore.
      Vale in generale: in queste situazioni il programma non fa nulla di automatico;
    * **il plafond della scartata** si cancella e si riconsuma come quello delle liberate (D-10, S-7).

## 4. Censimento

Chiuso il 2026-12-23. I fatti accertati (§4.1), i punti da chiudere (§4.2) e l'esito con C-1, C-2 e C-3 (§4.3)
sono nell'[archivio](../work-done/2026/brief-db-fattura-numerata-non-inviata-storia.md), §4.

## 5. Il giro

Il piano con le spunte e il dettaglio di ogni voce, com'era al 2026-12-24, è
nell'[archivio](../work-done/2026/brief-db-fattura-numerata-non-inviata-storia.md), §5.

* [x] Le decisioni: D-1 … D-13, S-1 … S-8, C-1 … C-3 (Tid, 2026-12-22 e 2026-12-23)
* [x] Il censimento, §4 (2026-12-23)
* [x] Primo pezzo, i legami della fattura (D-12): `20261223-31 … -40`, applicati e committati (2026-12-23)
* [ ] La procedura di recupero:
  * [x] il motivo generico dei legami che fermano: `20261223-61 … -63` (2026-12-23)
  * [x] passo 1, la domanda «che cosa si può recuperare»: `20261223-64 … -71` (2026-12-23)
  * [x] passo 2, il permesso, la traccia, il vincolo del ponte: `20261223-72 … -75` (2026-12-23)
  * [x] passo 3, il verbo: `20261223-87 … -99` (2026-12-24)
  * [x] il presidio rosso dopo il passo 3, la risalita dei motivi: `20261224-01`, `-02` (2026-12-24)
  * [x] passo 4, lo SDI e la mail intorno al recupero: `20261224-03 … -12` (2026-12-24)
  * [x] le guide, col verbo e col passo 4 (2026-12-24)
  * [x] passo 5, la richiesta al team BE/FE, scritta il 2026-12-24 (§13): la mail dopo lo SDI, la lista della procedura, il rifiuto dell'invio
    SDI su una fattura senza numero, il pannello dei legami, lo stato «in invio» scritto e confermato prima della
    chiamata allo SDI (S-6). I pezzi già scritti, da riunire: K-3 col suo contratto (§7), il contratto della
    domanda (§9), K-9 (§11), ciò che nasce dal passo 4 (§12.6, §12.7), la domanda sul ricalcolo dopo la
    spezzatura delle righe (§5.1)
  * [x] D-P5-1 accolta, la lista dei recuperi fatti: `20261224-46` e il seed della lista, scritti e provati sullo
    scratch il 2026-12-24 (§13.6)
  * [x] verifica (2026-12-24) e apply della lista dei recuperi (Tid, 2026-12-25)
  * [ ] il giro del team BE/FE sulla richiesta (§13.2)
* [x] Le righe del ponte che violano l'unicità su `fattura_id` (D-8): il vincolo `20261223-73` si ferma se trova
  doppioni, ed è applicato su dbdev (2026-12-23)
* [ ] Le risposte fiscali (§3, D-4) confermate dal commercialista: non ferma il giro
* [ ] Secondo giro, la strada A (S-7): analisi, poi il verbo; al team BE/FE la rigenerazione delle righe sul posto

### 5.1 Che cosa resta dichiarato dai giri chiusi

Raccolto dall'archivio il 2026-12-24, perché non si perda. Ogni voce dice dove sta il racconto.

**Portato nel passo 5** (2026-12-24: K-19 e blocco A del §13.2)

* **Il ricalcolo dopo la spezzatura delle righe** (archivio §4.3, S-2). Il consumo di plafond cambia `iva_id` e
  quantità delle righe con una `UPDATE` diretta, e dopo non ricalcola nessuno riepiloghi IVA, totali e rate: si
  rifanno solo nello step EMESSA. È un fatto del consumo, non di questo brief, e va al team BE/FE come domanda,
  perché il lotto rigenerato dopo un recupero ci ripassa. Non è ancora entrato in nessuna richiesta.
* **Lo stato delle richieste già fatte**, letto il 2026-12-24 su `dev/db-tid` in sola lettura. Fatte: K-1, K-2,
  K-4 … K-8 (le chiavi `recupero_reason` e `recupero_avviso` sono nei locales, `E_RECUPERO_TRACCIA_IMMUTABILE` è
  nel file generato degli errori). Aperte: K-3 (§7), K-9a e K-9b (§11), le chiavi e i codici del passo 4 (§12).

**Per Tid, senza fretta**

* la **guida dello SDI** (T-4): `config.stati_sdi`, `vendite.fatture_sdi`, `vendite.fn_fattura_partita_sdi` e
  `vendite.fn_fattura_inviata_sdi` non li cita nessuna guida loro. Oggi le regole stanno nella guida della
  fatturazione;
* la **guida dei legami della fattura**, e con lei quella della lineage (`vendite.fn_documento_lineage_archi`
  non è citata da nessuna guida): oggi c'è un paragrafo nella guida della fatturazione.

**Parte di uno sviluppo futuro**

* il tipo di legame `CONSUMO` (`vendite.tipi_legami_fattura`): i consumi non sono ancora sviluppati, nessun verbo
  scrive `vendite.attivita_consumi.fattura_id`, e il tipo ha `chi_disfa` NESSUNO. La frase **si riscrive quando i
  consumi vengono costruiti**: chi li costruisce decide chi stacca il legame (parte dello sviluppo dei consumi);
* il verbo per i passaggi di stato del tentativo SDI non esiste e non nasce qui: è del cantiere dell'invio allo
  SDI (archivio §12.2).

**Presidi dichiarati, non casi provati**

* i rami `E_RECUPERO_FONDO_CONTABILIZZATO` e l'avviso `PLAFOND_SOPRA_IL_TETTO` della domanda sono scritti e non
  hanno una fixture (archivio §8.4);
* le due regole che i guard tengono anche a porta aperta (la numerata non si cancella, il contatore non scende
  sotto il seme), il ramo «fattura dell'insieme fuori perimetro» del verbo e il rifiuto del nucleo con la regola
  `RECUPERO` su fatture non pronte: nessun chiamante lecito li raggiunge (archivio §11.6);
* la gara fra due sessioni, INSERT di un tentativo «in invio» contro un recupero in corso, è presidiata sulla
  forma (`FOR KEY SHARE` nel corpo del guard) e non eseguita; la prova del rosso col mutante sul caso 23 di
  `documenti/test-stampa-non-spedibile-v1` non è stata fatta (archivio §12.7);
* i limiti della risalita dei motivi: una domanda che ne legge un'altra in `FROM` non è una delega riconosciuta,
  e il contratto è il nome `motivi` col tipo `jsonb` (archivio §11.7);
* il piano della seconda lettura dei legami, che chiede trentaquattro rami invece di sei: l'`EXPLAIN` su dbdev
  dopo l'apply di `20261223-61` era da guardare, e l'esito non è scritto da nessuna parte (archivio §5).

## 6. Seconda analisi critica (2026-12-22)

S-1 … S-6 e S-8, decise e costruite, sono
nell'[archivio](../work-done/2026/brief-db-fattura-numerata-non-inviata-storia.md), §6. Qui restano S-7, che è il
secondo giro, e i fatti a lato.

### 6.2 Punti che mancano

* ✅ **S-7 — La strada A non ha un passo nel piano** (§5), e D-8 e lo scarto SDI ci contano. Tre cose da fissare:
  le righe le genera il backend (nel database le scrivono solo la pulizia e il ricalcolo IVA), quindi è una
  richiesta al team BE/FE che manca; rigenerare cancella le righe, e una riga col movimento di plafond non si
  cancella (FK senza `ON DELETE`), ma D-10 ammette la cancellazione solo per le liberate, con una ragione («mai
  arrivata allo SDI») che per la scartata non vale; manca la regola per la correzione che cambia la **testata**
  (un altro cliente, il segno che fa di una fattura una nota di credito, con un altro registro).
  **Decisa (Tid, 2026-12-23): la strada A è il secondo giro di questo brief**, dopo la procedura, con la sua
  analisi quando parte. Dopo S-1 e S-2 le restano due casi, in cui il numero va tenuto: la fattura sbagliata
  **sotto** una già inviata, e la fattura scartata dallo SDI. Tre regole fissate da ora:
    * la correzione che cambia la **testata** (cliente, registro, la fattura che diventa nota di credito) la
      strada A la rifiuta: lì servono nota di credito e fattura nuova;
    * il **plafond** della fattura si cancella e si riconsuma, come per le liberate (D-10). Per la scartata la
      ragione va confermata dal commercialista, col resto (§5);
    * la **rigenerazione delle righe** è del backend: entra nella richiesta al team BE/FE.

### 6.3 Fatti a lato

* Lo stato REGISTRATA (6, INVIATA → REGISTRATA per la fattura) esiste nella matrice e il brief non lo nomina: una
  fattura REGISTRATA blocca, qualunque sia il suo tentativo SDI.
* D-4, la data nuova: le rate nascono in EMESSA dalla data del documento, e l'anno del secchio viene dalla data.
  La fattura che prende una data nuova ha rate da rifare e, a cavallo d'anno, un altro secchio.
* La policy `rls_fatture_ba_ownership` mostra al cliente del portale le sue fatture senza filtro di stato. Le API
  del portale non sono costruite: quando arrivano, «uscita» deve valere anche lì.
* Guide da aggiungere in testata: [gestione-mail](../../guide/gestione-mail.md), «Quando un documento non si può
  spedire» (D-2 aggiunge un motivo); [cruscotti-fatturazione](../../guide/cruscotti-fatturazione.md) §7.6, oltre al
  §7.2 («le tre vie d'uscita», «un numero fiscale ferma tutto»); nella guida fatturazione anche «Quando il
  documento si congela», i «Vincoli» del rollback di step e «Le due strade, complementari»;
  [numerazione-documenti-e-codici](../../guide/numerazione-documenti-e-codici.md) §6.6, «I numeri già assegnati non
  si rifanno». [documenti-e-stampe](../../guide/documenti-e-stampe.md) passa da «da confrontare» a **contraddetta**
  (S-4).

## 7. Richiesta al team BE/FE — primo pezzo, i legami della fattura (2026-12-23)

K-1, K-2 e K-4 sono fatte: la richiesta e il loro esito sono
nell'[archivio](../work-done/2026/brief-db-fattura-numerata-non-inviata-storia.md), §7 e §9. Resta K-3, che entra
nella richiesta del passo 5.

| # | Che cosa | File | Quando |
| --- | --- | --- | --- |
| K-3 | Il pannello dei legami della fattura, per l'assistenza: una lettura di `vendite.fn_fatture_legami` con un gruppo di una fattura. Il modello esiste già per bolla e contratto (`legami_views`, «i legami per la conferma dell'annullo») | `backend/apps/vendite/api/legami_views.py`, le rotte della fattura, la scheda della fattura nel frontend | col giro della procedura: non blocca niente |

**Il contratto di K-3.** `vendite.fn_fatture_legami(<elenco di id fattura>)`, eseguibile dall'applicazione, legge
sotto la RLS di chi chiama. Una riga per legame, già ordinata da `ordine`:

* `tipo`, `famiglia`, `descrizione`: che cos'è. La descrizione è in italiano e viene dal vocabolario: se serve la
  traduzione, la chiave si costruisce dal `tipo` e la decide il team;
* `tabella`, `record_id`, `tramite_id`: dove sta, e per quale riga, rata o tentativo passa;
* `stato`: lo stato del record, dove ne ha uno;
* `controparte_fattura_id`, `controparte_stato`, `nel_gruppo`: la fattura dall'altra parte, quando c'è. Con una
  fattura sola `nel_gruppo` è sempre falso;
* `chi_disfa`, `come_si_disfa`: la regola e la frase per chi deve disfarlo;
* `ferma_pulizia`, `ferma_recupero`: le due risposte. Il pannello **le mostra**, non le ricalcola da `chi_disfa`.

⛔ Il pannello non tiene un suo elenco dei tipi né una sua regola di «ferma»: il vocabolario
`vendite.tipi_legami_fattura` è l'unico posto, e un tipo nuovo arriva al pannello da sé.

## 8. Proposta del resto della procedura — primo passo, la domanda (2026-12-23)

Applicata e committata il 2026-12-23 (`20261223-64 … -71`). Proposta, P-1 … P-5, che cosa è scritto e l'esito
della verifica sono nell'[archivio](../work-done/2026/brief-db-fattura-numerata-non-inviata-storia.md), §8. Il
contratto delle due funzioni che la lista leggerà è nel §9.

## 9. Richiesta al team BE/FE — la domanda di recupero (2026-12-23)

K-5, K-6 e K-7 sono fatte: la richiesta e l'esito del giro BE/FE sono
nell'[archivio](../work-done/2026/brief-db-fattura-numerata-non-inviata-storia.md), §9. Resta il contratto, che
serve alla lista della procedura.

**Classi dei codici nuovi**: `E_RECUPERO_CONTATORE_NON_TROVATO` è `NON_TROVATO`, `E_RECUPERO_REGISTRO_NON_DI_FATTURE`
è `DATO_ERRATO`, gli altri sette `CONFLITTO_STATO`. Solo i primi due si sollevano dalla domanda; gli altri sono
motivi dentro la risposta, e li solleverà il verbo.

**Il contratto, per chi leggerà la domanda col passo 5.** Due funzioni, eseguibili dall'applicazione, sotto la RLS
di chi chiama:

* `vendite.fn_recupero_fatture_punti_di_partenza(registro_id, anno, serie)`: i punti da proporre su un contatore,
  dall'ultimo numero all'indietro. `anno` è quello del contatore: `0` per un registro a numerazione continua;
* `vendite.fn_recupero_fatture_insieme(registro_id, anno, serie, numero_da)`: l'insieme di un punto.

Ogni riga: `numero_da`, `liberabile`, `lotti_ids`, `fatture_ids`, `contatori` (per contatore: `progressivo_id`,
`registro_id`, `registro_codice`, `anno`, `serie`, `last_numero`, `last_numero_nuovo`, `ultima_data`,
`ultima_data_nuova`), `motivi` (forma delle `fn_check_*`), `avvisi` (`avviso`, `avviso_key`, `dettaglio`, `valori`,
più `fatture` o `titoli`).

⛔ La lista non ricalcola niente: non decide da sé quali numeri sono liberabili, non filtra i lotti, non tiene un
elenco suo dei motivi. Mostra i punti che riceve, e si ferma dove si ferma la risposta.

⚠️ Chi leggerà la domanda col passo 5 passa a `t()` i `valori`, non il `dettaglio`: in queste risposte `dettaglio` è
un numero, e i segnaposto delle chiavi nuove sono posizionali.

## 10. Proposta del passo 2 — il permesso, la traccia, il vincolo del ponte (2026-12-23)

Applicato e committato il 2026-12-23 (`20261223-72 … -75`). Proposta, Q-1 … Q-4, che cosa è scritto, la verifica
e K-8 (fatta) sono nell'[archivio](../work-done/2026/brief-db-fattura-numerata-non-inviata-storia.md), §10.

## 11. Proposta del passo 3 — il verbo (2026-12-23)

Applicato e committato il 2026-12-24 (`20261223-87 … -99`), con la risalita dei motivi che ne è uscita
(`20261224-01`, `-02`, §11.7). Proposta, R-1 … R-5, che cosa è scritto, verifica, esito dell'apply e D-RC-1 sono
nell'[archivio](../work-done/2026/brief-db-fattura-numerata-non-inviata-storia.md), §11. Resta K-9: K-9a e K-9b
sono aperte (letto il 2026-12-24: le due chiavi non sono nei locales e i due codici non sono nel file generato),
K-9d entra nella richiesta del passo 5.

#### Al team BE/FE (K-9, da aggiungere alle richieste del §9)

| # | Che cosa | File | Quando |
| --- | --- | --- | --- |
| K-9a | Rigenerare il file generato degli errori: entrano `E_RECUPERO_INSIEME_CAMBIATO` e `E_RECUPERO_MOTIVO_OBBLIGATORIO` | `backend/apps/core/services/error_policies_generated.py` | dopo l'apply |
| K-9b | Due chiavi nei locales, italiano e inglese, per le etichette dei due eventi: `config.eventi_dominio.lotto_numeri_recuperati`, `config.eventi_dominio.lotto_testate_sganciate` | `frontend/src/locales/it.json`, `en.json` | dopo l'apply |
| K-9c | Da sapere: nell'elenco degli eventi di una stampa compare `SUPERATO`; nel giornale del lotto compaiono `LOTTO_NUMERI_RECUPERATI` e `LOTTO_TESTATE_SGANCIATE`. Una fattura può essere una bozza vuota fuori da ogni lotto | — | — |
| K-9d | La chiamata del verbo arriva col passo 5, con la lista della procedura. Il contratto: `vendite.fn_recupera_numeri_fatture(registro, anno, serie, numero di partenza, motivo, fatture attese)`, dove «fatture attese» sono gli id restituiti dalla domanda che l'operatore ha confermato. `E_RECUPERO_INSIEME_CAMBIATO` vuol dire «rileggi l'elenco e conferma di nuovo» | — | passo 5 |

## 12. Proposta del passo 4 — lo SDI e la mail intorno al recupero (2026-12-24)

Applicato e committato il 2026-12-24 (`20261224-03 … -12`). Proposta, T-1 … T-4, che cosa è scritto, verifica ed
esito dell'apply sono nell'[archivio](../work-done/2026/brief-db-fattura-numerata-non-inviata-storia.md), §12.
Restano i due elenchi di ciò che va al team BE/FE, che entrano nella richiesta del passo 5.

### 12.6 Che cosa va al team BE/FE (entra nella richiesta del passo 5)

* scrivere `IN_INVIO` e confermarlo (commit) **prima** della chiamata allo SDI; un UPDATE del tentativo che non
  trova la riga vuol dire «la fattura è stata recuperata»: non si spedisce;
* gestire il rifiuto del guard (codice nuovo), e con T-2 i due rifiuti in più;
* le `reason_key` nuove nei locales, il file generato degli errori;
* censire chi elenca gli stati SDI per codice (filtri, etichette): ne compare uno nuovo;
* con T-1: i test e i percorsi che spediscono la stampa di una fattura.

### 12.7 Che cosa è scritto (2026-12-24)

#### Che cosa va al team BE/FE (si aggiunge al §12.6, entra nella richiesta del passo 5)

* `reason_key` nuove nei locales: `documenti.generati.invia_email_reason.superato` e
  `documenti.generati.invia_email_reason.fattura_non_inviata_sdi`. Fino ad allora `check_i18n_keys` è rosso;
* il file generato degli errori (quattro codici nuovi, `CONFLITTO_STATO`);
* i due motivi arrivano anche da `POST …/bozze/da-documento/`, dall'aggiunta di un allegato di stampa e **dalla
  conferma** di una bozza: il drawer deve mostrare il rifiuto e lasciar togliere l'allegato;
* ⚠️ **da quando il passo è applicato nessuna stampa di fattura si spedisce per mail** finché l'invio allo SDI non
  scrive `INVIATA` (conseguenza dichiarata in S-6 e in T-1): i test e i percorsi BE/FE che spediscono la stampa di
  una fattura vanno censiti prima dell'apply sul loro ambiente. In sviluppo lo stato del tentativo si scrive a mano,
  su una fattura numerata;
* chi invia allo SDI: `IN_INVIO` scritto e confermato prima della chiamata; UPDATE a zero righe = fattura
  recuperata; dopo uno scarto un tentativo **nuovo** (`fn_prepare_sdi_payload(…, true)`), mai lo stato riportato
  indietro; `fattura_id` e `tentativo_num` non si scrivono in modifica;
* `vendite.fn_prepare_sdi_payload` chiamata con uno stato diverso da `DA_INVIARE` su un lotto con fatture senza
  numero ora è rifiutata (`E_SDI_TENTATIVO_FATTURA_SENZA_NUMERO`).

## 13. Passo 5 — la richiesta al team BE/FE della procedura (2026-12-24)

Via di Tid il 2026-12-24. **È il passaggio unico**: riunisce ciò che i passi 1 … 4 hanno lasciato per il team
(K-3, K-9, §12.6, §12.7) e ciò che serve perché la procedura si usi dall'applicazione. **Il DB è già cambiato**, ed
è applicato su dbdev: il backend emette oggi gli stessi codici e le stesse frasi di prima, e nessuna riga qui sotto
aspetta un altro giro DB. Nessun changeSet nasce da questo passo.

### 13.1 Il percorso, censito in lettura

Letto su `dev/db-tid` il 2026-12-24, backend e frontend, in sola lettura. I numeri di riga sono di quel giorno.

* **Nessuno chiama ancora le funzioni nuove.** `vendite.fn_recupera_numeri_fatture`,
  `fn_recupero_fatture_punti_di_partenza`, `fn_recupero_fatture_insieme`, `fn_fatture_legami`, le due tabelle della
  traccia, i due predicati dello SDI e l'azione `recupera_numeri_fatture` non compaiono in `backend/` né in
  `frontend/src/`, tranne che nei commenti del file generato degli errori.
* **I verbi d'uscita del lotto sono il modello del gesto.** View in `backend/apps/vendite/api/views.py`
  (`ApiRiportaLottoADraft`, riga 658), con `handle_post_json(…, require_idempotency_key=True)`; rotte in
  `urls_v1.py:406-422`; service `lotto_reset_service.py:44`; repository `pipeline_repository.py:3291-3376`, una
  `SELECT … FROM vendite.fn_…(%s)`. L'utente arriva al DB dalle GUC di sessione
  (`jwt_audit_authentication.py:223-228`), l'errore DB diventa risposta in `error_responses.py:41`.
* **I contatori di un registro si leggono già**: `ApiRegistroDetail` (`views_registri.py:203`) con
  `registri_repository.py:323` (`list_progressivi`). È la riga da cui parte la domanda: registro, anno, serie.
* **Il pannello dei legami ha un modello, non per la fattura.** `legami_views.py:42` (`build_legami_view`) serve
  sei documenti da `vendite.fn_documento_legami`, e nel frontend `_shared/annullo/legamiApi.js` con
  `DocumentoAnnulloLegamiDialog.vue`. La fattura non ha una view dei legami, e il suo dettaglio
  (`fatture_views.py:55`) non porta il blob `capabilities`.
* **Lo SDI non è costruito.** Nessun codice spedisce, e nessuno porta un tentativo a INVIATA, CONSEGNATA o
  SCARTATA. Il solo scrittore è il task `prepare_sdi_payload_lotto`, che apre il tentativo in `DA_INVIARE`
  (default in `pipeline_repository.py:2510`, `pipeline_service.py:739`, `pipeline_step_executor.py:1118`): coi
  guard del passo 4 resta valido com'è. `vendite.fatture_sdi` e `fatture_sdi_eventi` non hanno lettori né
  scrittori diretti. Nessun enum, filtro o mappa di colori elenca gli stati SDI per codice: `IN_INVIO` non rompe
  niente. La lista delle fatture del lotto legge lo stato SDI del ponte con una LEFT JOIN
  (`vendite_repository.py:3715`): dopo un recupero è vuoto, e lo regge.
* **La mail di una stampa ha tre porte**, tutte in `backend/apps/core/api/email_views.py`: la bozza dal documento
  (riga 235), l'allegato di stampa su una bozza (421), la conferma (363). Nel frontend il composer è
  `documenti/components/EmailDocumentoDrawer.vue`, e il pulsante sta in `DocumentiGeneratiSorgenteList.vue:189-197`
  col motivo da `useAzioneRiga('INVIA_EMAIL_DOCUMENTO')`.
* **Nessun test spedisce la stampa di una fattura.** I test che creano una bozza da una stampa usano la sorgente
  PREVENTIVO (`core/tests/db/test_email_bozza_invio_db.py:98-104`, `EmailDocumentoDrawer.spec.js`,
  `EmailDopoEmissione.spec.js`) o un mock. La regola «la fattura si spedisce dopo lo SDI» non ne rompe nessuno.
* **Gli eventi di una stampa non hanno lettori per codice**: il backend li scrive e basta. `SUPERATO` non rompe
  niente, e oggi non si vede da nessuna parte se non come motivo di blocco della mail.
* **Il giornale del lotto etichetta gli eventi dalla chiave del catalogo** (`vendite_repository.py:5632`,
  `GiornaleCella.vue:69`): i due eventi nuovi escono col codice nudo finché mancano le due chiavi.
* **Il consumo di plafond non ricalcola dopo la spezzatura** (`plafond_fattura_service.py:355-421`):
  `ricalcola_iva_lotto` e `genera_scadenze_lotto` girano nello step EMESSA, prima.

### 13.2 L'elenco chiuso

**A. Subito: sblocca i presidi, non cambia nessun comportamento**

| # | Che cosa | File |
| --- | --- | --- |
| K-9a, K-10 | Rigenerare il file generato degli errori (`genera_error_policies`), col ripiego di ogni codice. Mancano sei codici: `E_RECUPERO_INSIEME_CAMBIATO`, `E_RECUPERO_MOTIVO_OBBLIGATORIO` (K-9a), `E_SDI_TENTATIVO_FATTURA_SENZA_NUMERO`, `E_SDI_TENTATIVO_PARTITO_NON_TORNA`, `E_EMAIL_DOCUMENTO_SUPERATO`, `E_EMAIL_FATTURA_NON_INVIATA_SDI` (passo 4). Sono tutti `CONFLITTO_STATO`, tranne `E_RECUPERO_MOTIVO_OBBLIGATORIO`, che è `DATO_ERRATO` | `backend/apps/core/services/error_policies_generated.py`, `error_messages_fallback.py` |
| K-9b, K-11 | Quattro chiavi nei locales, italiano e inglese: `config.eventi_dominio.lotto_numeri_recuperati`, `config.eventi_dominio.lotto_testate_sganciate` (K-9b); `documenti.generati.invia_email_reason.superato`, `documenti.generati.invia_email_reason.fattura_non_inviata_sdi` (passo 4). ⚠️ Le due della mail si scrivono **senza segnaposto**: la riga della lista delle stampe porta `reason` e `reason_key` e non `valori` (`documenti.vw_documenti_generati_azioni`), e `useAzioneRiga.js:58-68` non ne passa. Il titolo del documento è già sulla riga. Finché mancano, `scripts/check_i18n_keys.py` è rosso | `frontend/src/locales/it.json`, `en.json` |

✅ **Esito del blocco A (team BE/FE, 2026-12-25, committato).** K-9a e K-10: `genera_error_policies`
rilanciato, sei codici in più e nessuna classe cambiata (1481 voci), `--check` allineato; sei frasi di ripiego
senza segnaposto in `error_messages_fallback.py`; i due cancelli dei ripieghi verdi
(`apps.core.tests.services.test_error_policies_classi`). K-9b e K-11: le quattro chiavi in `it.json` e `en.json`,
le due della mail senza segnaposto. Con loro le quindici `vendite.recuperi_numeri.col_*` di K-20, con le
etichette del seed: `scripts/check_i18n_keys.py` è verde. Della lista di K-20 restano view, repository e tab.

**B. La procedura nell'applicazione**

| # | Che cosa | File |
| --- | --- | --- |
| K-12 | **La domanda, in lettura.** Due letture sotto la RLS di chi chiama: i punti di partenza di un contatore (`vendite.fn_recupero_fatture_punti_di_partenza`) e l'insieme di un punto (`vendite.fn_recupero_fatture_insieme`). Contratto nel §9. La rotta sta sotto il registro, accanto alla lettura dei contatori che c'è già | `backend/apps/vendite/api/views_registri.py`, `urls_registri.py`, `db/registri_repository.py` (o un modulo vicino, a scelta del team) |
| K-13 | **Il gesto** (K-9d). `POST` con chiave di idempotenza, sul modello di `ApiRiportaLottoADraft`. La view dichiara `post_permission = "recupera_numeri_fatture"`: il permesso lo chiede comunque il verbo, ma senza la dichiarazione il pulsante non si spegne. Corpo: registro, anno del contatore, serie, numero di partenza, motivo, e `fatture_attese` = i `fatture_ids` della riga che l'operatore ha confermato. Contratto nel §13.3 | `backend/apps/vendite/api/views.py` o `views_registri.py`, rotte, `services/`, `db/pipeline_repository.py` |
| K-14 | **La schermata.** Si parte dalla riga di un contatore di un registro di fatture. Mostra i punti di partenza così come arrivano; per quello scelto, i lotti trascinati, le fatture, ogni contatore con `last_numero` → `last_numero_nuovo` e `ultima_data` → `ultima_data_nuova`, i `motivi` del punto che ferma e gli `avvisi`. Conferma forte, col motivo scritto obbligatorio. Su `E_RECUPERO_INSIEME_CAMBIATO` rilegge la domanda e chiede di confermare di nuovo. Motivi e avvisi con `labelOrCode` e `valori` (non `dettaglio`, §9). Il codename va in `vendite/constants.js:162-167`, e la voce si filtra con `useActionPermission` | `frontend/src/vendite/…` (scheda del registro o `ToolFatturazioneView.vue`, a scelta del team), `vendite/api/`, `vendite/constants.js`, i locales per i testi della schermata |
| K-20 | ✅ 2026-12-25 (§13.6, «Esito di K-20»). **La lista dei recuperi fatti** (D-P5-1, §13.6). Una lista configurabile di sola lettura, `lista_codice` `vendite.recuperi_numeri`, sulla vista `vendite.vw_recuperi_numeri`, sul modello di `vendite.fondi_fattura_da_decidere` (`views_fondi_fattura.py:46`, `FondiFatturaDaDecidereTab.vue`): view di lista ed export con lo stesso `lista_codice`, repository, tab accanto alla schermata del recupero. Quindici chiavi nei locales, `vendite.recuperi_numeri.col_*` (i codici sono nel §13.6): `check_i18n_keys` legge il CSV delle colonne, e le chiede da subito. La whitelist di ordinamento del repository porta le colonne che il seed dà per ordinabili: tutte tranne `motivo` e `registro_descrizione` (`scripts/gen_seed_lista.py --verifica-ordinamento vendite.recuperi_numeri`). La lista ha il perimetro dell'azienda e non il bollino multi-emittente: chi vede più aziende ne sceglie una. Nessuna azione di riga nel seed: se il team vuole il dettaglio delle fatture liberate (`vendite.recuperi_numeri_fatture`, in sola lettura sotto RLS), la colonna delle azioni è una riga di CSV da chiedere al DB | `backend/apps/vendite/api/`, `db/`, `urls`; `frontend/src/vendite/components/`, `api/`, `stores/`; `frontend/src/locales/it.json`, `en.json` |
| K-3 | **Il pannello dei legami della fattura**, per l'assistenza. Contratto nel §7. Una view in più da `build_legami_view` non basta: quella fabbrica legge `vendite.fn_documento_legami`, la fattura legge `vendite.fn_fatture_legami` con un gruppo di una fattura, e ha colonne sue (`chi_disfa`, `come_si_disfa`, `ferma_pulizia`, `ferma_recupero`) | `backend/apps/vendite/api/fatture_views.py`, `urls_fatture.py`, `db/vendite_repository.py`; `frontend/src/vendite/components/FatturaDrawer.vue` |

**✅ Esito di K-12, K-13, K-14 (team BE/FE, 2026-12-25, committato)**

*Backend.* Tre rotte sotto il registro, in `apps/vendite/api/views_recupero_numeri.py` (rotte in
`urls_registri.py`), col service `services/recupero_numeri_service.py` e il repository
`db/recupero_numeri_repository.py`:

| Metodo | Path | Che cosa fa |
| --- | --- | --- |
| `GET` | `/api/v1/vendite/registri/<id>/recupero-numeri/punti/?anno=&serie=` | I punti di partenza del contatore, così come li dà `vendite.fn_recupero_fatture_punti_di_partenza`: `{registro, anno, serie, punti}` |
| `GET` | `/api/v1/vendite/registri/<id>/recupero-numeri/insieme/?anno=&serie=&numero_da=` | La riga di `vendite.fn_recupero_fatture_insieme`, più `fatture` e `lotti`: gli stessi id di `fatture_ids` e `lotti_ids` coi campi per riconoscerli a video (numero, data, cliente, totale; codice del lotto) |
| `POST` | `/api/v1/vendite/registri/<id>/recupero-numeri/` | Il gesto: corpo `{anno, serie, numero_da, motivo, fatture_attese}`, `Idempotency-Key` obbligatoria, `post_permission = "recupera_numeri_fatture"`. Risponde con la riga del verbo |

* `anno` è obbligatorio (0 = numerazione continua) e non si deduce mai dalla data di oggi; `serie` assente o vuota è
  il contatore senza serie.
* Le due letture applicano il perimetro sul **registro** (`RegistriRepository.get_registro` con gli emittenti di chi
  chiama, 404 `E_VENDITE_NOT_FOUND`): `vendite.registri_fatturazione` non ha la RLS, e senza quel cancello un id
  altrui riceverebbe l'ultimo numero di un sezionale non suo. Il gesto non ripete né perimetro né permesso: li
  controlla il verbo.
* Il service controlla la sola **forma** del corpo (400 `E_VENDITE_VALIDATION` col campo). Il motivo assente o vuoto
  viaggia com'è: lo rifiuta il verbo, con `E_RECUPERO_MOTIVO_OBBLIGATORIO`. `fatture_attese` non si riordina e non
  si deduplica.
* La `serie` è un pezzo della chiave del contatore e viaggia com'è (revisione del 2026-12-25): le due letture
  la ripulivano dagli spazi e il gesto no, e la colonna non li vieta.
* Presìdi: `tests/api/test_recupero_numeri_api.py` (14), `tests/services/test_recupero_numeri_service.py` (6),
  `tests/db/test_recupero_numeri_db.py` (6, sul database provvisto: il mondo minimo dei pgTAP, la domanda, il gesto
  riuscito, i rifiuti `E_RECUPERO_MOTIVO_OBBLIGATORIO`, `E_RECUPERO_INSIEME_CAMBIATO`, `E_PERMESSO_NEGATO`, il
  registro fuori perimetro). Verdi, come i presìdi delle rotte (schema OpenAPI, rotte, azioni dichiarate) e mypy.
  ⚠️ `ruff` non è installato su questa macchina: lo passa il pre-commit.

*Frontend.* La schermata è il dialog `amministrazione/components/RecuperoNumeriDialog.vue`, aperto dal pulsante
«Recupera numeri» sulla riga del contatore nel drawer del registro (`RegistroNumerazioneDrawer.vue`): «si parte dalla
riga di un contatore», e lì l'emittente, il registro e il contatore sono già scelti. Il client è
`amministrazione/api/recuperoNumeri.js`.

* Mostra i punti come arrivano; il punto che ferma ha i suoi motivi e non si sceglie. Per il punto scelto: i
  contatori con `last_numero → last_numero_nuovo` e `ultima_data → ultima_data_nuova`, i lotti, le fatture, gli
  avvisi. Motivi e avvisi con `labelOrCode` e `valori`.
* Conferma forte con `MotivoDialog`, motivo obbligatorio. Al gesto partono `numero_da` e `fatture_ids`
  dell'**insieme** (a metà di un lotto il numero è quello a cui il database è sceso), con la chiave del gesto
  (`useChiaveGesto`).
* ⭐ Dopo un rifiuto del gesto la domanda si rifà e la conferma si richiede, **qualunque sia il codice**: il
  frontend resta cieco ai codici, e `E_RECUPERO_INSIEME_CAMBIATO` è il caso che lo chiede. Fa eccezione il rifiuto
  che nomina un campo (il motivo): lì il dialog del motivo resta aperto.
* Il pulsante c'è per chi ha l'azione e non è in sola lettura (`useActionPermission`). Dopo il recupero il drawer
  rilegge i soli contatori.
* Presìdi: `RecuperoNumeriDialog.spec.js` (10), `RegistroNumerazioneDrawer.spec.js` (5, invariata), `npm run lint`,
  `npm run guards`, `check_i18n_keys` verdi. Provata a video da Tid il 2026-12-25 (recuperi 21 e 22, §13.8).

*Pagine API* (`docs/it/backend/vendite/manual/`), allineate il 2026-12-25: `api_registri_numerazione` (le tre rotte, le
risposte, i rifiuti), `api_reset_lotto_draft` (`E_FATTURE_LEGAMI_FERMANO`, e il limite dopo un recupero: ⚠️ da togliere
col §13.8), `api_preventivi` (`righe_ids` con un elemento non valido è un 400).

*Tre scostamenti dalla riga di K-14, dichiarati.*

1. **La sede è il drawer del registro, in `amministrazione/`, non `frontend/src/vendite/…`.** La scheda del registro
   vive lì dal CRUD dei registri (rotte sotto `/vendite/`, maschera nel drawer dell'emittente), e
   `amministrazione -> vendite` non è un arco ammesso da `check-confini-domini`. Da «Tool fatturazione» la schermata
   avrebbe dovuto far scegliere emittente, registro e contatore, e la lista dei registri rifiuta (422) chi ha più
   emittenti nello scope senza indicarne uno.
2. **Il codename sta in `amministrazione/constants.js`** (`AZIONE_RECUPERA_NUMERI_FATTURE`), per lo stesso confine.
3. **La classe `.app-mini-table` è passata da scoped a `main.css`**: la tabellina dei contatori e quelle del dialog
   hanno la stessa forma (regola del 2 su un CSS; vedi la domanda 3).

**Domande aperte (per Tid)**

1. ✅ **La sede della schermata** (Tid, 2026-12-25): tutte e due. Resta la riga del contatore nel drawer del registro,
   e in «Tool fatturazione» la lista dei recuperi ha il pulsante che fa scegliere il registro (§13.6, «Esito di K-20»).
2. ✅ **«Registro di fatture»** (Tid, 2026-12-25): il pulsante si mostra solo dove il recupero esiste, e a dirlo è il
   DB. Richiesta nel §13.7 A.
3. ✅ **Regola del 2, CSS** (Tid, 2026-12-25): `.app-mini-table` resta in `main.css`.
4. ✅ **Regola del 2, backend** (Tid, 2026-12-25): estratto `PayloadValidator.interi_positivi`. Le copie erano
   cinque, non tre: anche `commesse_service._parse_ids_list` e `preventivi_views._parse_righe_ids`, che con un
   elemento non numerico dava un 500. Tutte passano dal BB.
5. **Il gesto dalle righe dei lotti?** Oggi si entra solo dal contatore. Un ingresso dal lotto DEFINITIVA («libera
   i numeri di questo lotto») è un'altra schermata, non chiesta da K-14: si segnala e basta.

**C. Ciò che il recupero cambia per chi legge già**

| # | Che cosa | File |
| --- | --- | --- |
| K-15 | **Una fattura può essere una bozza vuota fuori da ogni lotto** (la testata che la rigenerazione non ritrova, K-9c). Censito: testata, lista delle fatture e scheda non passano dal lotto, e la reggono. Due letture partono dal ponte e non la vedono più: la lista delle fatture del lotto (`vendite_repository.py:3786`, giusto così) e il giornale del lotto (`vendite_repository.py:5313-5316`), dove gli eventi di quella fattura spariscono dalla storia del lotto: resta `LOTTO_TESTATE_SGANCIATE`, che dice quante ne sono uscite. Da decidere nel team come la scheda della fattura dice «vuota, uscita dal lotto dopo un recupero»: oggi mostra una bozza senza righe e senza numero | `backend/apps/vendite/db/vendite_repository.py`, `frontend/src/vendite/components/FatturaDrawer.vue`, `FattureSearchTable.vue` |
| K-16 | **La stampa superata si deve vedere.** Oggi lo dice solo il motivo che spegne «invia per email». La lista delle stampe legge per ogni riga `documenti.fn_documento_generato_superato(id)`, eseguibile dall'applicazione, e mostra il segno. Il frontend non ricalcola dagli eventi | `backend/apps/documenti/db/documenti_repository.py:1425` (`list_documenti_per_sorgente`), `frontend/src/documenti/components/DocumentiGeneratiSorgenteList.vue` |
| K-17 | **I due motivi della mail arrivano da tre porte**: la bozza dal documento, l'allegato di stampa, la conferma di una bozza aperta prima del recupero. Il composer mostra il rifiuto e lascia togliere l'allegato. ⚠️ Da quando il passo 4 è applicato **nessuna stampa di fattura si spedisce per mail** finché l'invio SDI non scrive `INVIATA`: `EmailDopoEmissione.vue` sulla fattura trova sempre il motivo. In sviluppo lo stato del tentativo si scrive a mano, su una fattura numerata | `backend/apps/core/api/email_views.py` (235, 363, 421), `frontend/src/documenti/components/EmailDocumentoDrawer.vue`, `EmailDopoEmissione.vue` |

**D. Per il cantiere dell'invio allo SDI, quando nasce: regole, non lavoro di oggi**

| # | Che cosa |
| --- | --- |
| K-18 | Chi invia scrive `IN_INVIO` e lo conferma (commit) **prima** della chiamata allo SDI. Un `UPDATE` del tentativo che non trova righe vuol dire «la fattura è stata recuperata»: il file non si spedisce. Dopo uno scarto si apre un tentativo **nuovo** (`fn_prepare_sdi_payload(…, true)`), lo stato non torna indietro (`E_SDI_TENTATIVO_PARTITO_NON_TORNA`). `fattura_id` e `tentativo_num` non si scrivono in modifica (`E_COLONNA_NON_MODIFICABILE`). Un tentativo in uno stato diverso da `DA_INVIARE` su una fattura senza numero è rifiutato (`E_SDI_TENTATIVO_FATTURA_SENZA_NUMERO`), anche dentro `fn_prepare_sdi_payload`. Un tentativo partito non si cancella. Le regole sono nella guida della fatturazione, «I tentativi di invio allo SDI: partita, inviata» |

**✅ Esito di K-3, K-15 … K-17, K-19 (team BE/FE, 2026-12-25, committato)**

* **K-3.** `GET /vendite/fatture/<id>/legami/` (`ApiFatturaLegami`, `get_fattura_legami`,
  `VenditeRepository.list_fattura_legami`): le righe di `vendite.fn_fatture_legami` come arrivano, più il numero della
  controparte dalla sede unica del formato. Nel drawer della fattura c'è la scheda «Legami» (`FatturaLegamiTab.vue`):
  prima ciò che ferma, poi il resto, un gruppo per tipo e risposta col conto. ⛔ Nessuna regola nel backend né nel
  frontend. La `famiglia` arriva nella risposta e a video non si mostra.
* **K-15.** Il dettaglio porta `uscita_dal_lotto`: valorizzato se la fattura è senza numero, senza righe, fuori da ogni
  lotto e nella traccia dei recuperi. La scheda lo dice in testa, col numero e la data che portava e il giorno del
  recupero. Provato in lettura su dbdev: la 45105 risponde (109 - VX2), la 81407 no, perché è ancora nel lotto. La
  **lista** delle fatture non ha un segno: vorrebbe un campo in `vendite.vw_fatture_lista`, e si lega alla domanda del
  §13.8 su chi vede e chi chiude queste testate.
* **K-16.** Ogni riga della lista delle stampe porta `superata`, da `documenti.fn_documento_generato_superato`, e
  mostra il segno «Superata» accanto allo stato.
* **K-17.** Le tre porte rispondevano già col rifiuto del DB. Mancava che il motivo restasse a video: il composer lo
  tiene sopra gli allegati, finché l'operatore ne toglie uno o ritenta. `EmailDopoEmissione` non è montato sulla
  fattura, che non ha un'emissione dal drawer: lì non c'è niente da cambiare.
* **K-19.** Mancava un ricalcolo: provato e risolto nel backend, §13.9.

*Prove.* I test del blocco coi test sul DB vero accesi (`ZEROERP_TEST_DB_E2E=1`), le spec del pannello e di
`src/documenti`, eslint e mypy sui file toccati: verdi. La suite intera non è stata lanciata, e le schermate non sono
state provate a video.
*Guide.* `fatturazione` e `documenti-e-stampe` erano indietro, aggiornate nel giro; `gestione-mail`,
`audit-e-tracciabilita`, `automazione-db` e `modello-documento-di-vendita` coerenti. Coerenti anche
`termini-di-pagamento` (§5, «Quando il piano si rifà») e `gestione-dei-pagamenti`: dicono che il piano si rifà finché
la fattura è modificabile, e che una rata già citata da un incasso ferma l'operazione.

**Verifica critica di K-3, K-15 … K-17, K-19 e K-20 (2026-12-25, `/verifica` in una sessione nuova).** Corretti, coi
test rossi sul codice di prima:

* la scheda «Legami» non si rileggeva quando il drawer rileggeva la fattura: ora passa dal BB `useLetturaDocumento`;
* nella scelta del contatore l'errore di lettura restava a video alla riapertura e nascondeva il menu;
* nella procedura di recupero, chiusa e riaperta mentre rileggeva dopo un rifiuto, l'avviso «è stata riletta» passava
  all'apertura nuova.

*Che cosa si chiede alla sessione DB*: un indice su `vendite.recuperi_numeri_fatture (fattura_id)`. Il dettaglio di
una fattura senza numero cerca lì la sua uscita dal lotto (`get_fattura_uscita_dal_lotto`), e l'unico indice che porta
la colonna è `(recupero_id, fattura_id)`, che comincia dall'altra. La colonna non ha una FK, quindi la politica degli
indici FK non la vede. Non blocca nessuno.

**E. Una domanda, non un lavoro**

| # | Che cosa | File |
| --- | --- | --- |
| K-19 | Dopo la spezzatura delle righe coperte in parte dal plafond, nessuno ricalcola riepiloghi IVA, totali e rate: si rifanno solo nello step EMESSA, che gira prima. La numerazione non ricalcola: verifica che i totali tornino. È voluto, cioè la spezzatura non cambia mai i totali per aliquota e le rate, o manca un ricalcolo? Il lotto rigenerato dopo un recupero ripassa da lì. Se manca, è una richiesta che torna al DB tutta insieme. **✅ Risposta (2026-12-25): mancava, risolto nel backend, §13.9** | `backend/apps/vendite/services/plafond_fattura_service.py:355-421` |

Fuori da questo elenco, perché è il secondo giro: la rigenerazione delle righe sul posto della strada A (S-7).

### 13.3 Il contratto del gesto

`vendite.fn_recupera_numeri_fatture(registro, anno del contatore, serie, numero di partenza, motivo, fatture
attese)`, eseguibile dall'applicazione, una transazione. L'anno è quello del contatore: `0` per un registro a
numerazione continua. Restituisce una riga: `recupero_id`, `numero_da`, `lotti_ids`, `fatture_ids`, `contatori`
(la forma della domanda, prima e dopo), `avvisi`.

| Rifiuto | Vuol dire |
| --- | --- |
| `E_PERMESSO_NEGATO` | manca l'azione `recupera_numeri_fatture` |
| `E_VENDITE_CHIAMATA_NON_VALIDA` | un argomento obbligatorio è nullo, o l'elenco delle fatture attese è vuoto |
| `E_RECUPERO_MOTIVO_OBBLIGATORIO` | il motivo è vuoto |
| `E_RECUPERO_CONTATORE_NON_TROVATO` | il contatore non esiste, o il registro è fuori dal perimetro di chi chiama |
| `E_RECUPERO_REGISTRO_NON_DI_FATTURE` | il registro non numera fatture (lo solleva la domanda, che il verbo richiama) |
| `E_RECUPERO_INSIEME_CAMBIATO` | sotto i lucchetti l'insieme non è l'elenco atteso: si rilegge la domanda e si conferma di nuovo |
| `E_RECUPERO_SEQUENZA_NON_INTERA` | chi chiama non vede tutte le fatture della coda |
| il primo motivo della domanda | non è liberabile: lo stesso codice e la stessa frase che la domanda dà in `motivi` |

⛔ L'applicazione non decide che cosa è liberabile, non filtra i lotti e non tiene un elenco suo dei motivi: mostra
ciò che la domanda risponde, e manda al verbo l'elenco che l'operatore ha visto.

### 13.4 Guide verificate (`scripts/guide_coinvolte.py --oggetti`, 2026-12-24)

Sugli oggetti che la richiesta nomina: il verbo, le due funzioni della domanda, `vendite.fn_fatture_legami`,
`vendite.fatture_sdi`, `config.stati_sdi`, `vendite.fn_prepare_sdi_payload`, `vendite.recuperi_numeri`,
`script.fn_check_invia_email_documento`, `config.fn_email_bozza_da_documento`.

| Guida | Esito |
| --- | --- |
| [fatturazione](../../guide/fatturazione.md), «Recuperare i numeri di fatture non inviate» e «I tentativi di invio allo SDI» | coerente: descrive la domanda, il gesto, l'elenco atteso, le tre regole sui tentativi. È il testo a cui la richiesta rimanda |
| [documenti-e-stampe](../../guide/documenti-e-stampe.md) §6.1, [gestione-mail](../../guide/gestione-mail.md) | coerenti: i due motivi e le tre porte (aggiornate col passo 4) |
| [audit-e-tracciabilita](../../guide/audit-e-tracciabilita.md), [automazione-db](../../guide/automazione-db.md) | coerenti: nominano la traccia |
| nome senza guida: `vendite.fn_prepare_sdi_payload` | è la guida dello SDI che manca (T-4, §5.1) |

La doc applicativa del backend e del frontend non è stata aperta: la aggiorna il team col suo giro.

### 13.5 Un punto per Tid

✅ **Accolta da Tid il 2026-12-24, come da proposta, con lo sviluppo DB subito.** Le colonne le ha scelte la
sessione DB: che cosa è scritto è nel §13.6.

* **D-P5-1 — La traccia dei recuperi non ha un lettore nell'applicazione.** `vendite.recuperi_numeri` e
  `vendite.recuperi_numeri_fatture` sono in sola lettura per l'applicazione, sotto RLS, e nessuna schermata le
  mostra: chi ha fatto un recupero lo ritrova solo nel giornale del lotto (`LOTTO_NUMERI_RECUPERATI`), che scade
  con la pulizia a 750 giorni. La traccia è nata senza scadenza proprio per questo (C-3).
  * **Proposta**: una lista di sola lettura dei recuperi, nello stesso giro della schermata (K-14). La definizione
    della lista è un seed (`80_data/sql/ui/lista_definizione.csv` e i suoi fratelli): è lavoro DB, e lo fa la
    sessione DB quando il team dice quali colonne vuole.
  * **Alternativa**: resta fuori, e la traccia si legge dal database. Se Tid la scarta, il punto si cancella.

### 13.6 La lista dei recuperi fatti: che cosa è scritto (2026-12-24)

Scritto e provato sullo scratch (`zeroerp_ruoli`, da proprietario, in `ROLLBACK`). **Non applicato, non
committato.**

| File | Che cosa |
| --- | --- |
| `20_code/vendite/20261224-46-create-vw-recuperi-numeri` | `vendite.vw_recuperi_numeri`, `security_invoker`, sola lettura per l'applicazione: una riga per atto |
| `80_data/sql/ui/lista_definizione.csv` | la lista `vendite.recuperi_numeri`, id 129: schema `vendite`, vista `vw_recuperi_numeri`, col perimetro dell'azienda, senza bollino multi-emittente, misura `PAGINA` |
| `80_data/sql/ui/lista_colonna.csv` | quindici colonne, id 1299 … 1313 |
| `80_data/sql/ui/lista_preset.csv`, `lista_preset_colonna.csv` | il preset di sistema `recuperi_numeri_default` (id 129), ordinato per `data_recupero` dal più recente, con dodici colonne visibili e tre a scelta |
| `db/pgtap/vendite/test-recuperi-numeri-traccia-v1.sql` | da 16 a 20 casi |
| `docs/it/dbzero/vendite/manual/vw_recuperi_numeri.md` | pagina nuova |
| `docs/it/guide/fatturazione.md` | «Che cosa resta scritto»: i recuperi fatti si leggono in un elenco; la vista nel «Vedi anche» |

**Le colonne** (codice della colonna → campo della vista). Visibili nel preset: `recupero` → `recupero_id`
(identificatore), `data_recupero`, `registro` → `registro_codice`, `contatore_anno`, `serie`, `numero_da`,
`numero_a`, `fatture_liberate`, `lotti_riaperti`, `motivo`, `utente`, `emittente_fiscale` →
`emittente_ragione_sociale`. A scelta dell'operatore: `avvisi_accettati`, `plafond_movimenti_cancellati`,
`registro_descrizione`. La chiave di traduzione di ognuna è `vendite.recuperi_numeri.col_<codice>`.

**Le scelte fatte scrivendo**

* **La coda è del contatore chiesto, i conti sono dell'insieme.** `numero_a` è l'ultimo numero liberato sul
  contatore dell'atto; `fatture_liberate` e `lotti_riaperti` contano tutte le righe di
  `vendite.recuperi_numeri_fatture`, anche quelle su altri contatori. Un recupero libera lotti interi, e un lotto
  numera su più registri (P-1).
* **Chi ha fatto il recupero viene da `auth_user_id`, non da `user_insert`**, che è il proprietario: la traccia la
  scrive un verbo `SECURITY DEFINER`. Il nome utente viene da `script.fn_credenziali()`, la sola strada con cui una
  vista legge le credenziali, in `LEFT JOIN`: un atto resta nell'elenco anche se la credenziale non si legge.
* **Le tre fotografie jsonb non si espongono**: di avvisi e movimenti di plafond la vista dà il numero. I contatori
  prima e dopo restano nella tabella.
* **Il bollino multi-emittente nasce spento**, come vuole la guida delle liste (§11.6): la colonna dell'azienda
  c'è già, e il bollino si accende quando la lista è a video su dati veri.
* **Nessuna colonna delle azioni**: la lista è di sola lettura e oggi non ha un gesto di riga.
* **Registro e azienda sono in `JOIN`**, come nelle altre liste: chi vede l'atto vede il registro e l'azienda dello
  stesso perimetro. Se non li vedesse, la riga non uscirebbe: si sbaglia dal lato chiuso.

**La prova** (`scripts/prova_changeset.py`, col seed dei quattro CSV simulato da uno YAML nello scratchpad, generato
dai CSV dopo l'ultima modifica):

* l'estratto passa per intero e il catalogo torna identico;
* `vendite/test-recuperi-numeri-traccia-v1`: senza il lotto si interrompe al caso 14, col lotto **20 su 20**. I casi
  nuovi: 17 la forma della vista e la postura dell'applicazione; 18 una riga per atto, con una seconda fattura su un
  altro contatore e un altro lotto (entra nei conti, non nella coda); 19 la RLS attraverso la vista, per le tre
  vesti; 20 il seed della lista (legge la vista, ogni colonna attiva ha il suo campo nella vista, l'azienda è
  esposta, il preset ha colonne visibili);
* invariati senza e con il lotto: `ui/test-liste-preset-default-v1`, `ui/test-lista-definizione-multi-emittente-v1`,
  `ui/test-ui-legami-preset-v1`, `ui/test-lista-colonna-testi-non-vuoti-v1`,
  `ui/test-fn-lista-colonne-ricerca-full-v1`, `ui/test-lista-colonna-vuoto-ordinato-come-massimo-v1`,
  `ui/test-seed-primo-impianto-ui-installazione-v1`, `dbops/test-viste-app-solo-select-v1`,
  `dbops/test-comment-al-presente-v1`. I rossi che alcuni hanno già senza il lotto sono casi di perimetro, rossi da
  proprietario;
* gli id: 129 e 1299 … 1313 sono il massimo più uno nei CSV, su dbdev e sullo scratch (letto il 2026-12-24).

`pre-commit` sui file del giro: verde, tranne `check-i18n-keys`, rosso per 19 chiavi che sono del team BE/FE: le
quattro del blocco A e le quindici delle colonne (K-20). Il guard le legge dal CSV, quindi è rosso da ora.

**⚠️ Che cosa la prova non ha visto**

* **Il caricatore dei CSV**: il seed è entrato con `INSERT` generati dai CSV. I campi per riga sono contati con
  `csv.reader` dopo l'ultima scrittura (nessuna riga storta).
* **Le sequenze**: nella simulazione le ho riallineate a mano, come fa la rete di `90_end` dopo i seed con id
  esplicito. Senza, `ui/test-ui-legami-preset-v1` cade su una chiave duplicata.
* **Il ruolo**: il pgTAP della traccia ha il runner proprietario, e il perimetro si esercita col `FORCE` sulle due
  tabelle della traccia. Registro, azienda e credenziali la vista li legge lì da proprietario: che un operatore li
  veda come applicazione lo dice la lista a video, e non un test.
* **`gen_seed_lista.py --verifica`** confronta la lista con la vista sul database: si lancia dopo l'apply.

**Guide verificate** (`scripts/guide_coinvolte.py` sugli oggetti del giro): [fatturazione](../../guide/fatturazione.md)
era indietro, aggiornata; [configurazione-liste](../../guide/configurazione-liste.md) coerente (una lista nuova
nasce dal seed, col perimetro e senza bollino); [audit-e-tracciabilita](../../guide/audit-e-tracciabilita.md) e
[automazione-db](../../guide/automazione-db.md) coerenti, nominano la traccia e non il modo di leggerla.

**Esito della verifica critica (2026-12-24, `/verifica-db` in una sessione nuova).** Nessun difetto. Riletti la
vista, i quattro CSV e i casi 17 … 20. Rifatto: i campi per riga dei quattro CSV (nessuna riga storta, nessun id
doppio, solo `LF`); gli id 129 e 1299 … 1313 contro i massimi di dbdev e dello scratch (128 e 1298); la prova del
changeSet in coda al lotto di Q-S-2 col seed simulato rigenerato dai CSV, 20 su 20, e senza rossi nuovi
`ui/test-liste-preset-default-v1`, `ui/test-lista-colonna-testi-non-vuoti-v1`, `dbops/test-viste-app-solo-select-v1`,
`dbops/test-comment-al-presente-v1`. I `JOIN` su registro e azienda non possono nascondere un atto: sul catalogo
`vendite.registri_fatturazione`, `anagrafiche.soggetti_ruoli` e `anagrafiche.soggetti` non hanno la row security
(letto su dbdev), e `script.fn_credenziali()` è `INVOKER` con l'`EXECUTE` all'applicazione. Le fotografie `avvisi` e
`plafond_movimenti` sono `NOT NULL` con un `CHECK` che le vuole elenchi: `jsonb_array_length` non può sollevare.
Aggiunto il rimando inverso sulla pagina `manual/` di `script.fn_credenziali`, che elenca le viste che la leggono.

**Esito dell'apply (2026-12-25).** Tid ha applicato `20261224-46` coi quattro CSV `ui/lista_*`, lanciato i pgTAP
dal runner (verdi) e rigenerato la doc auto-generata, dopo la `/verifica-db` del 2026-12-24. Su dbdev il changeSet
è nel registro di Liquibase come `EXECUTED` (letto il 2026-12-25): il caricatore dei CSV, che la prova non aveva
visto, ha caricato le righe.

`scripts/gen_seed_lista.py --verifica vendite.recuperi_numeri`, lanciato dalla sessione DB su dbdev il 2026-12-25:
quindici colonne attive, quindici campi letti dalla vista, tutti esposti; la vista ne espone altri tre che la lista
non mostra (`auth_user_id`, `emittente_soggetto_ruolo_id`, `registro_id`).

Al primo lancio il comando segnalava tre colonne «configurate ma non nella vista», `recupero`, `registro` ed
`emittente_fiscale`: confrontava il **codice** della colonna col nome nella vista, e quelle tre hanno un codice
diverso dal campo che leggono. Il seed era giusto, il comando no: corretto lo stesso giorno, col via di Tid, ora
confronta il `campo_sorgente` delle colonne attive che leggono dalla vista (un'azione, una colonna calcolata e una
colonna `LINEAGE` restano fuori dal confronto, contate a parte). Rilanciato sulle 39 liste attive con una vista su
dbdev: nessuna segnalazione.

`--verifica-ordinamento vendite.recuperi_numeri` diceva «non mappata» finché il repository del backend non esisteva:
la riga in `WHITELIST_BE` è nata con K-20, e ora il comando dà la whitelist allineata nelle tre direzioni (15 colonne,
13 ordinabili).

**✅ Esito di K-20 (team BE/FE, 2026-12-25, committato).** La lista è a video e si esporta.

| Pezzo | Dove |
| --- | --- |
| Rotte | `GET /api/v1/vendite/registri/recuperi-numeri/` e `…/export/`, in `urls_registri.py`: `ApiRecuperiNumeriList` e `ApiRecuperiNumeriExport` (`views_recupero_numeri.py`), tutte e due con `lista_codice = vendite.recuperi_numeri` |
| Lettura | `RecuperoNumeriRepository.list_recuperi` (`recupero_numeri_repository.py`): `RECUPERI_ORDER_COLS`, `RICERCA_RECUPERI`, scope sull'emittente, ordine di partenza `data_recupero` discendente poi `recupero_id`. Il service la passa com'è |
| Schermata | Tab «Recuperi di numeri» di Tool fatturazione: `RecuperiNumeriTab.vue`, store `stores/recuperiNumeri.js` (`createListaStore` per scheda), client `api/recuperiNumeri.js`. Ricerca, ordinamento, personalizzazione delle colonne, export |
| Presìdi | `_RICERCHE` (`test_ricerca_full_seed`), la whitelist in `test_liste_configurabili_seed` e in `scripts/gen_seed_lista.py` |
| Test | `test_recupero_numeri_api.py` (sei casi nuovi), `test_recupero_numeri_db.py` (due: la riga dopo un recupero vero, ogni ordinamento nei due versi e la ricerca colonna per colonna; il rifiuto senza utente), `stores/recuperiNumeri.spec.js` |
| Doc | [api_registri_numerazione](../../backend/vendite/manual/api_registri_numerazione.md), «La lista dei recuperi fatti»; guida della fatturazione, «Che cosa resta scritto» |

Scostamenti dalla richiesta, e scelte:

- **Le rotte stanno sotto `registri/`**, accanto a quelle del gesto, e non in un ramo nuovo: view, service e
  repository sono quelli del recupero.
- **Il tab è in Tool fatturazione**, come la richiesta lo pensava, e ha anche il gesto (Tid, 2026-12-25: risposta
  alla domanda 1 di §13.2 B). Il pulsante «Recupera numeri» apre `RecuperoNumeriSceltaDialog.vue`: registro, poi
  contatore, poi la procedura di sempre (`RecuperoNumeriDialog`). Dalla riga del contatore resta com'era.
  `vendite -> amministrazione` non è un arco ammesso: il gesto arriva dal punto di estensione
  `RECUPERI_NUMERI_AZIONI`, iscritto in `amministrazione/iscrizioni.js`.
- ⚠️ **L'elenco dei registri filtra per famiglia `FATTURA`** (`listRegistriRecuperabili`). Restringe la scelta e non
  decide: a rifiutare resta il DB. Col predicato di §13.7 A il filtro si legge da lì.
- **Nessun filtro oltre la ricerca**: la colonna `filtrabile` del seed non è letta dalle liste, e la richiesta non
  ne chiede.
- **Una colonna d'ordinamento fuori whitelist dà l'ordine di partenza**, non un 400 (`sql_order_clause`).
- **Nessun guard sul canale di sistema nel repository**: la vista passa dalla RLS di chi chiama e lo scope
  applicativo si aggiunge sempre; senza utente la lettura rifiuta (`E_SCOPE_SENZA_UTENTE`, provato).
- **Nessuna azione di riga**: il dettaglio delle fatture liberate non è stato chiesto al DB.

Guide (`scripts/guide_coinvolte.py --oggetti vendite.vw_recuperi_numeri vendite.recuperi_numeri`):
[fatturazione](../../guide/fatturazione.md) era **indietro** (non diceva dove si legge l'elenco) ed è aggiornata
nello stesso giro; [audit-e-tracciabilita](../../guide/audit-e-tracciabilita.md) e
[automazione-db](../../guide/automazione-db.md) sono coerenti: nominano la traccia, non la schermata.

Verdi: i test del blocco coi test sul DB vero accesi, `check_mypy_baseline.py` (0 rilievi), lint e guard del
frontend, `check_i18n_keys`. Non fatto: la suite intera e la prova della schermata nel browser.

### 13.7 Richieste del team BE/FE alla sessione DB (2026-12-25)

**A. Il registro recuperabile (chiesta da Tid)**

*Il problema.* Il pulsante «Recupera numeri» sta su ogni riga della tabella dei contatori, nel drawer del registro. La
procedura vale per i soli registri di fatture: su un registro di DDT, ordini, resi, commesse o distinte la domanda
risponde sempre `E_RECUPERO_REGISTRO_NON_DI_FATTURE`. L'operatore apre un dialog che può solo rifiutare.

*Perché al DB.* La regola è scritta dentro `vendite.fn_recupero_fatture_contatore`
(`v_famiglia IS DISTINCT FROM 'FATTURA'`), e non si può chiedere senza passare da un contatore. Un
`famiglia_documento === 'FATTURA'` nel frontend ne sarebbe la seconda sede.

*Che cosa serve.* Una domanda in sola lettura sul **registro**: «la procedura di recupero vale per questo registro?».
Proposta di forma, da confermare: `script.fn_check_registro_recuperabile(p_registro_id)`, sorella di
`fn_check_registro_disattivabile` e `fn_check_registro_forma_modificabile`:

* zero motivi = la procedura vale; altrimenti un motivo nella forma delle `fn_check_*` (`codice`
  `E_RECUPERO_REGISTRO_NON_DI_FATTURE`, `reason`, `reason_key`, `valori`);
* `vendite.fn_recupero_fatture_contatore` rifiuta **leggendo lo stesso predicato**, così la regola resta in una sede;
* ⛔ non dice se oggi c'è qualcosa da liberare, né se chi chiede ha il permesso: al primo risponde
  `fn_recupero_fatture_punti_di_partenza`, al secondo l'azione `recupera_numeri_fatture`;
* eseguibile dall'applicazione, e usabile in lista: il backend la legge in un `LATERAL`, una riga per registro.

Va bene anche un'altra forma (per esempio un dato di `vendite.famiglie_documento`), se la sede resta una. ⚠️ Non
`ammette_regole_fiscali`: dice se la famiglia ammette i limiti di emissione e la politica della data, che è un'altra
domanda.

*Che cosa fa poi il team BE/FE.* `registri_repository.py` aggiunge il predicato a `_LATERAL_BLOCCHI`, accanto ai due
che ci sono, e il dettaglio porta `can_recuperare_numeri`. `RegistroNumerazioneDrawer.vue` mostra il pulsante solo col
valore vero: su un'altra famiglia il gesto non esiste, quindi si nasconde e non si spegne. Se la `reason_key` è nuova,
la chiave nei locales la scrive il team BE/FE.

*Un secondo lettore (2026-12-25).* La scelta del registro in Tool fatturazione filtra per famiglia `FATTURA`
(`listRegistriRecuperabili`): col predicato passa a un filtro della lista su quello.

*Ordine.* Prima il DB. Fino ad allora il pulsante resta com'è: non fa danni, il rifiuto arriva dalla domanda.

**B. Segnalazione: utenti di prova super admin rimasti su dbdev**

Fatti letti il 2026-12-25 sul database `zeroerp`:

* `auth_user` ha **136** utenti `pgtap_…`, tutti attivi e tutti `SUPER_ADMIN` per `script.fn_is_super_admin`; il più
  vecchio è del 2026-11-27, i due più recenti di oggi;
* i più recenti si chiamano «pgTAP Operatore override»: è l'etichetta con cui `dbops.fn_pgtap_scrivi_override` chiama
  `dbops.fn_pgtap_entra_come_super_admin`;
* nascono a coppie, a pochi secondi: il 24 e il 25 dicembre alle 03:03, il 24 anche alle 15:09. Negli stessi
  secondi della notte il backend riceve le chiamate di `dev.smoke`, quindi l'indiziato è un giro di smoke che chiama
  la fixture fuori da una transazione annullata. ⚠️ È un indizio, non una prova: chi lo lancia non è nel repo.

*Che cosa si chiede.* Trovare chi li lascia e fargli annullare la fixture; poi togliere i 136 utenti, che si portano
dietro soggetti, ruoli e profili. ⛔ La pulizia si fa con l'ok di Tid, dopo averne guardato il contenuto: qui non è
stato toccato niente.

### 13.8 Richiesta alla sessione DB: dopo un recupero il lotto si annulla, e la fattura ne esce (collaudo e decisione di Tid, 2026-12-25)

**Che cosa ha visto Tid.** Recuperato il numero 109 (contatore `FRONT-OFFICE` 2026/VX2, lotto `LTF-0012590`), il
lotto è in bozza ma «Annulla lotto» è spento: «Il lotto contiene fatture con legami che ne impediscono la pulizia:
vanno disfatti prima quelli.» Se invece rigenera la bozza e poi torna indietro, il lotto si pulisce. L'ipotesi di Tid:
il recupero non pulisce qualche legame.

**Che cosa dice il DB** (dbdev, 2026-12-25, in sola lettura; lotto 18204, in bozza)

| | Fattura 45105 | Fattura 81407 |
| --- | --- | --- |
| Recupero | n. 21, alle 12:15 | n. 22, alle 12:21 |
| Oggi | bozza vuota, senza numero, **fuori da ogni lotto** | bozza vuota, senza numero, nel lotto 18204 |
| PDF che restano | tre: 1967, 2001, 3466 | uno: 7748 |

* Il motivo è **il PDF**, e solo quello: `script.fn_check_lotto_annullabile(18204)` rende
  `E_FATTURE_LEGAMI_FERMANO` con un legame solo, tipo `PDF`.
* Il recupero fa ciò che il modello dichiara: il PDF non si cancella, prende l'evento `SUPERATO`, e «finché esiste la
  fattura non si cancella» (`come_si_disfa` del vocabolario). Ma nel vocabolario il PDF ha `ferma_pulizia`, e
  «Annulla lotto» passa da quella regola (`script.fn_check_lotto_fatture_demolibili` →
  `script.fn_check_fatture_legami_fermano_pulizia`), che non distingue un PDF valido da uno superato.
* ⚠️ **La rigenerazione non pulisce il legame: lo aggira.** Dopo il primo recupero il lotto ha una testata **nuova**
  (81407, nata alle 12:19), senza PDF, quindi annullabile. La vecchia (45105) è uscita dal lotto e resta nel DB come
  bozza vuota coi suoi tre PDF (la testata sganciata di K-9c e K-15). «Si pulisce tutto» vale per il lotto, non per la
  fattura.

**Due conseguenze**

1. Dopo un recupero, un lotto le cui fatture sono state stampate non si annulla. ⚠️ Rigenerare non è una strada
   sicura: di norma la rigenerazione **ritrova la testata per chiave e la riempie** (commento di
   `vendite.fn_lotto_proietta_stato_step`), PDF compreso, e allora si ferma anche «riporta in bozza», che legge la
   stessa check. Nel collaudo ha funzionato perché è nata una testata nuova (la data è passata dal 30-09 al 13-12).
2. La frase dice «vanno disfatti prima quelli», ma questo legame non lo disfa nessuno: il `chi_disfa` del PDF è
   `RECUPERO`, che è già passato. È un'istruzione che non si può eseguire.

**✅ Deciso da Tid (2026-12-25): la fattura esce dal lotto.** Annullando un lotto dopo un recupero, la fattura che ha
solo stampe superate si **sgancia** dal lotto e resta una bozza vuota, senza numero, coi suoi PDF. Né la fattura né i PDF
si cancellano: sono la traccia di un documento che può essere già uscito. È la regola che R-1 ha già dato alla
rigenerazione (`vendite.fn_lotto_proietta_stato_step`, evento `LOTTO_TESTATE_SGANCIATE`), portata sull'annullo.

*Che cosa si chiede al DB*

1. `script.fn_check_lotto_annullabile` non si ferma più per una fattura che ha **tutte** queste condizioni: senza numero,
   liberata da un recupero (`vendite.recuperi_numeri_fatture`), e fermata dai soli PDF, tutti superati
   (`documenti.fn_documento_generato_superato`). ⛔ Ogni altro legame che ferma continua a fermare, e così un PDF non
   superato.
2. `vendite.fn_annulla_lotto_da_draft` toglie quelle fatture dal lotto **prima** della pulizia, che poi cancella le
   altre. Dopo, il lotto annullato resta vuoto, come vuole la guida. Lo sgancio lascia lo stesso evento.
   ⚠️ Una fattura può essere stata riempita di nuovo da una rigenerazione: prima di uscire torna vuota, e le sue
   attività si liberano (`vendite.fn_svuota_fatture_by_ids` lo fa già per il recupero).
3. Lo sgancio è alla seconda occorrenza: conviene una sede sola, letta dai due verbi.
4. ⛔ Il vocabolario non cambia: il PDF tiene `ferma_pulizia`, perché la pulizia **cancella** la fattura. Cambia il
   verbo, che quella fattura non la cancella più.
5. pgTAP: recupero e annullo su una fattura stampata; lo stesso con un secondo legame che ferma (resta fermo); lotto
   misto, una fattura stampata e una no; il lotto annullato è vuoto; la fattura sganciata è vuota e tiene i PDF.
6. La guida [fatturazione](../../guide/fatturazione.md) va aggiornata nello stesso giro: oggi dice che l'annullo cancella
   tutte le fatture del lotto.

*Da decidere scrivendo, con una proposta.* «Riporta in bozza» si ferma per lo stesso PDF, su un lotto rigenerato dopo un
recupero. Non è chiesto da Tid. Proposta: la sessione DB verifica il caso e lo riporta, senza allargare il giro da sola.

*Lato BE/FE.* La frase `vendite.lotti.azione_reason.legami_fermano` dice per ora che, se è rimasto solo il PDF di un
recupero, il lotto non si può annullare. Quando la richiesta è applicata l'aggiunta si toglie, in italiano e in inglese, e con lei
l'avviso in `api_reset_lotto_draft` e `api_registri_numerazione`.

*Resta aperto.* Le testate sganciate si accumulano (45105 è la prima): chi le vede e chi le chiude. Si lega a K-15.

**Per rifare la prova.** Il lotto 18204 è ancora nello stato che blocca: ⚠️ una rigenerazione lo cambia. Letture:
`script.fn_check_lotto_annullabile(18204)`, `vendite.fn_fatture_legami(ARRAY[45105, 81407]::bigint[])`,
`vendite.recuperi_numeri` 21 e 22. Nessun pgTAP di `vendite/` chiama insieme il recupero e
l'annullo del lotto.

### 13.9 Il ricalcolo dopo il consumo del plafond (K-19): risolto nel backend, resta un controllo da chiedere al DB (2026-12-25)

**Mancava un ricalcolo, provato sul DB vero.** Fattura `EMESSA` da 1000 sotto un titolo con 400 di capienza: dopo il
consumo le righe dicevano 400 al titolo e 600 al 22%, il riepilogo ancora 1000 a zero. `fn_assign_numero_fattura` le
dava il numero con imposta **0,00** invece di **132,00**. Lo stesso con la capienza finita prima: 0,00 invece di 220,00.

*Perché.* Riepilogo, totali e rate nascono nello step EMESSA, quando la riga ha ancora l'IVA del titolo. Il consumo gira
nello step DEFINITIVA e porta all'ordinaria ciò che il plafond non copre. La numerazione confronta riepilogo, testata e
rate **fra loro**, mai con le righe; dopo, il ricalcolo è vietato (`congela_fiscale`).

**✅ Il rimedio (team BE/FE, 2026-12-25, committato).** Il ricalcolo sta nel consumo, non in due task in più nella pipeline:
`PlafondFatturaService.consuma_lotto` chiama `vendite.fn_ricalcola_fattura` e poi `vendite.fn_genera_scadenze_fattura`
sulle fatture in cui una riga ha cambiato codice IVA.

* **Nella stessa transazione del consumo**: se il ricalcolo è rifiutato (per esempio `E_SCADENZE_RATE_IMPEGNATE`) non
  resta né plafond consumato né riga spezzata. Con task separati resterebbero righe nuove e totali vecchi.
* **Solo sulle fatture cambiate**: le altre tengono le loro rate, con gli stessi id.
* Nessuna migrazione e nessuna modifica al seed: ⛔ i due task **non** vanno aggiunti allo step DEFINITIVA.

*Prove.* `vendite/tests/db/test_plafond_ricalcolo_db.py`, cinque casi sul DB vero in transazione annullata: copertura
parziale, capienza finita, copertura piena, numerazione dopo il ricalcolo, rifiuto che annulla il consumo. Rossi i tre
casi del difetto prima della modifica, tutti verdi dopo. Con i test unitari del servizio e il blocco della pipeline: 240
verdi. Verde anche lo smoke `smoke-consuma-plafond-lotto.py`. Non provati sul DB vero: un kit, un lotto con fondi e
arrotondamenti, una rata davvero impegnata, un giro di pipeline intero.

*Che cosa si chiede alla sessione DB*

1. Un controllo in `vendite.fn_assign_numero_fattura` che confronti il riepilogo IVA con le **righe**, per codice IVA. È
   la difesa che avrebbe fermato il caso, e vale per chiunque cambi una riga dopo il ricalcolo. Non blocca nessuno.
2. Il suo pgTAP: una riga che cambia IVA dopo il ricalcolo, e la numerazione che rifiuta.

*Fatto datato (dbdev, 2026-12-25, in lettura dal contesto di un operatore: 27 fatture visibili).* Nessuna riga viene da
un titolo IVA, quindi il difetto di K-19 qui non ha lasciato documenti sbagliati. Tre fatture definitive di giugno e
luglio (210, 244, 329) hanno il riepilogo a zero con righe per 200, 2000 e 500: è un caso noto e chiuso. Sono nate
prima del 2026-07-28, quando l'importo di riga non lo scriveva nessuno, e Tid ha deciso di non toccare quei dati
([brief-fix-importi-riga-fattura-zero](../work-done/2026/brief-fix-importi-riga-fattura-zero.md) §7). Il controllo
chiesto qui sopra non le riguarda: gira quando si assegna il numero, e loro ce l'hanno già.
