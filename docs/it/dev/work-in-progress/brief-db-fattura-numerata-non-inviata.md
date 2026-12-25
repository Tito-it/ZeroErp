# Brief DB — La fattura numerata e non ancora inviata

## ⏭️ Chi riparte — aggiornato al 2026-12-25, dopo il collaudo a video di Tid

**Riparte: Tid**, con i pgTAP come applicazione. «Recupera numeri» e il successivo «Annulla lotto» sono collaudati a video. Il giro DB (`20261224-64 … -83`) è applicato, e il
BE/FE lo legge (§13.11). Il racconto dei giri chiusi è nell'archivio
[brief-db-fattura-numerata-non-inviata-storia](../work-done/2026/brief-db-fattura-numerata-non-inviata-storia.md),
con la stessa numerazione dei paragrafi.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | ✅ fatto (2026-12-25): a video «Recupera numeri» funziona, e dopo il recupero il lotto si annulla | §13.11 | — |
| 2 | Tid | lanciare i pgTAP come applicazione | §13.10 | — |
| 3 | Tid | lanciare una volta lo smoke dei preventivi col suo utente (`SMOKE_USER`): il `cleanup` è cambiato. Senza fretta | §13.11 | — |
| 4 | sessione DB | dopo il giro delle 03:03, controllare che non siano nati utenti `pgtap_…` | §13.7 B | la notte |
| 5 | sessione DB | `fn_escludi_documento_da_giro`: nel consuntivo, quante fatture sono uscite vuote invece di cancellarsi. Non bloccante; poi il BE/FE lo mostra | §13.11 «Richiesta al DB» | — |
| 6 | Tid | la domanda 5: il gesto anche dalle righe dei lotti? | §13.2 | — |
| 7 | Tid | il via al secondo giro, la strada A (S-7) | §2.1, §6 | — |

**Decisioni aperte di Tid:** la riga 6. Senza fretta: la guida dello SDI (T-4) e la guida dei legami
della fattura (§5.1).
**Da committare:** niente. Il giro BE/FE (§13.11) e il `cleanup` dello smoke dei preventivi sono committati.

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-22. **A chi:** Tid e team DB.
> **Ultima revisione: 2026-12-25** (il giro BE/FE che legge il giro DB dello stesso giorno: §13.11).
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
> passo 5 sono nell'archivio, §13.4 e gli esiti del §13.2 e del §13.6.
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
  * [x] passo 5, la richiesta al team BE/FE (2026-12-24) e la lista dei recuperi fatti, D-P5-1: `20261224-46`,
    applicato il 2026-12-25 ([archivio](../work-done/2026/brief-db-fattura-numerata-non-inviata-storia.md), §13)
  * [x] il giro del team BE/FE sulla richiesta: K-3, K-9 … K-17, K-19, K-20 (2026-12-25)
  * [ ] le richieste nate dal giro BE/FE e dal collaudo:
    * [x] scritte e provate sullo scratch, `20261224-64 … -82`: §13.7 A, §13.8 (tutte e tre le porte), §13.9, l'indice del
      §13.2 (2026-12-25)
    * [x] trovato chi lascia gli utenti `pgtap_…`: §13.7 B (2026-12-25)
    * [x] applicate su dbdev, doc rigenerata: §13.10 (2026-12-25)
    * [ ] i pgTAP lanciati come applicazione: §13.10
    * [ ] il lato BE/FE: §13.7 A e B, §13.8
    * [x] l'elenco dei dati di prova da pulire, chiesto da Tid: §13.7 B (2026-12-25)
    * [x] la causa fermata nella fixture, `20261224-83`, e lo script di pulizia provato su dbdev: §13.7 B (2026-12-25)
    * [x] la pulizia lanciata da Tid: §13.7 B (2026-12-25)
    * [ ] il controllo dopo un giro notturno: §13.7 B
* [x] Le righe del ponte che violano l'unicità su `fattura_id` (D-8): il vincolo `20261223-73` si ferma se trova
  doppioni, ed è applicato su dbdev (2026-12-23)
* [ ] Le risposte fiscali (§3, D-4) confermate dal commercialista: non ferma il giro
* [ ] Secondo giro, la strada A (S-7): analisi, poi il verbo; al team BE/FE la rigenerazione delle righe sul posto

### 5.1 Che cosa resta dichiarato dai giri chiusi

Raccolto dall'archivio il 2026-12-24, e il 2026-12-25 per il passo 5, perché non si perda. Ogni voce dice dove sta il racconto.

**Dal giro BE/FE del passo 5** (2026-12-25)

* **non provate a video**: la lista dei recuperi, la scheda «Legami», l'avviso sulla bozza uscita dal lotto, il segno
  «Superata», il motivo che resta nella mail. La suite intera non è stata lanciata (archivio §13.2 e §13.6);
* **K-19, non provati sul DB vero**: un kit, un lotto con fondi e arrotondamenti, una rata davvero impegnata, un giro
  di pipeline intero (archivio §13.9);
* la **lista delle fatture** non ha un segno per la bozza uscita dal lotto: vorrebbe un campo in
  `vendite.vw_fatture_lista`, e si lega alla domanda aperta del §13.8;
* il **bollino multi-emittente** della lista dei recuperi è spento: si accende quando la lista è a video su dati veri
  (archivio §13.6).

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

K-1 … K-4 sono fatte. La richiesta, il contratto di `vendite.fn_fatture_legami` e l'esito sono
nell'[archivio](../work-done/2026/brief-db-fattura-numerata-non-inviata-storia.md), §7, §9 e §13.2.

## 8. Proposta del resto della procedura — primo passo, la domanda (2026-12-23)

Applicata e committata il 2026-12-23 (`20261223-64 … -71`). Proposta, P-1 … P-5, che cosa è scritto e l'esito
della verifica sono nell'[archivio](../work-done/2026/brief-db-fattura-numerata-non-inviata-storia.md), §8. Il
contratto delle due funzioni è nell'archivio, §9.

## 9. Richiesta al team BE/FE — la domanda di recupero (2026-12-23)

K-5, K-6 e K-7 sono fatte. La richiesta, l'esito del giro BE/FE e il contratto delle due funzioni della domanda sono
nell'[archivio](../work-done/2026/brief-db-fattura-numerata-non-inviata-storia.md), §9.

## 10. Proposta del passo 2 — il permesso, la traccia, il vincolo del ponte (2026-12-23)

Applicato e committato il 2026-12-23 (`20261223-72 … -75`). Proposta, Q-1 … Q-4, che cosa è scritto, la verifica
e K-8 (fatta) sono nell'[archivio](../work-done/2026/brief-db-fattura-numerata-non-inviata-storia.md), §10.

## 11. Proposta del passo 3 — il verbo (2026-12-23)

Applicato e committato il 2026-12-24 (`20261223-87 … -99`), con la risalita dei motivi che ne è uscita
(`20261224-01`, `-02`, §11.7). Proposta, R-1 … R-5, che cosa è scritto, verifica, esito dell'apply e D-RC-1 sono
nell'[archivio](../work-done/2026/brief-db-fattura-numerata-non-inviata-storia.md), §11, con K-9 (fatta: esito nel §13.2 dell'archivio).

## 12. Proposta del passo 4 — lo SDI e la mail intorno al recupero (2026-12-24)

Applicato e committato il 2026-12-24 (`20261224-03 … -12`). Proposta, T-1 … T-4, che cosa è scritto, verifica ed
esito dell'apply sono nell'[archivio](../work-done/2026/brief-db-fattura-numerata-non-inviata-storia.md), §12.
I due elenchi per il team BE/FE (§12.6, §12.7) sono lì; ciò che vale ancora, per il cantiere dell'invio allo SDI, è
K-18 (§13.2).

## 13. Passo 5 — la richiesta al team BE/FE della procedura (2026-12-24)

Chiuso e committato il 2026-12-25. La richiesta, il percorso censito (§13.1), l'elenco con gli esiti (§13.2), il
contratto del gesto (§13.3), le guide (§13.4), D-P5-1 (§13.5) e la lista dei recuperi fatti (§13.6) sono
nell'[archivio](../work-done/2026/brief-db-fattura-numerata-non-inviata-storia.md), §13. Qui resta ciò che è aperto.

### 13.2 Che cosa resta dell'elenco

**Una richiesta alla sessione DB** — ✅ scritta il 2026-12-25: `ix_recuperi_numeri_fatture_fattura` (`20261224-64`)

Un indice su `vendite.recuperi_numeri_fatture (fattura_id)`. Il dettaglio di
una fattura senza numero cerca lì la sua uscita dal lotto (`get_fattura_uscita_dal_lotto`), e l'unico indice che porta
la colonna è `(recupero_id, fattura_id)`, che comincia dall'altra. La colonna non ha una FK, quindi la politica degli
indici FK non la vede. Non blocca nessuno.

**Una domanda per Tid**

5. **Il gesto dalle righe dei lotti?** Oggi si entra da due punti: la riga del contatore nel drawer del registro, e
   Tool fatturazione, tab «Recuperi di numeri», dove si scelgono registro e contatore (K-20). Un ingresso dal lotto DEFINITIVA («libera
   i numeri di questo lotto») è un'altra schermata, non chiesta da K-14: si segnala e basta.

**D. Per il cantiere dell'invio allo SDI, quando nasce: regole, non lavoro di oggi**

| # | Che cosa |
| --- | --- |
| K-18 | Chi invia scrive `IN_INVIO` e lo conferma (commit) **prima** della chiamata allo SDI. Un `UPDATE` del tentativo che non trova righe vuol dire «la fattura è stata recuperata»: il file non si spedisce. Dopo uno scarto si apre un tentativo **nuovo** (`fn_prepare_sdi_payload(…, true)`), lo stato non torna indietro (`E_SDI_TENTATIVO_PARTITO_NON_TORNA`). `fattura_id` e `tentativo_num` non si scrivono in modifica (`E_COLONNA_NON_MODIFICABILE`). Un tentativo in uno stato diverso da `DA_INVIARE` su una fattura senza numero è rifiutato (`E_SDI_TENTATIVO_FATTURA_SENZA_NUMERO`), anche dentro `fn_prepare_sdi_payload`. Un tentativo partito non si cancella. Le regole sono nella guida della fatturazione, «I tentativi di invio allo SDI: partita, inviata» |

⚠️ Finché l'invio allo SDI non scrive `INVIATA`, **nessuna stampa di fattura si spedisce per mail** (S-6, T-1). In
sviluppo lo stato del tentativo si scrive a mano, su una fattura numerata.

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

*✅ Esito DB (2026-12-25, applicato).* `script.fn_check_registro_recuperabile(p_registro_id)` nella forma proposta
(`20261224-73`): `[]` se vale, altrimenti un motivo. `vendite.fn_recupero_fatture_contatore` rifiuta leggendola
(`-74`), con lo stesso codice e la stessa frase.

* La `reason_key` è nuova: **`amministrazione.registri_fatturazione.recupero_blocco.non_di_fatture`**, con un valore, il
  codice del registro. ⚠️ `check_i18n_keys` diventa rosso quando la doc del DB è rigenerata e la chiave non è ancora nei
  locales: le due cose vanno nello stesso push, o la chiave prima.
* Un registro assente o inesistente solleva `E_VENDITE_CHIAMATA_NON_VALIDA`, come le due sorelle: nel `LATERAL` si passa
  l'id di una riga che c'è.
* Il `dettaglio` porta `registro_id`, `codice` e `famiglia`.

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

*✅ Trovato (2026-12-25, in sola lettura).* È **`backend/scripts/tests/smoke-test-guida-inversione-preventivi.sh`**, nella
funzione `seed()`. La prova: gli utenti ora sono 140, e per **140 su 140** un preventivo `SMOKE_GUIDA-…` nasce meno di un
secondo prima dell'utente. Nascono a coppie perché lo smoke chiama `seed` due volte.

* *Il meccanismo.* `seed` chiama `dbops.fn_pgtap_crea_preventivo_con_righe(…, 'EMESSO', …)` in autocommit. Per portare il
  preventivo a emesso la fixture concede l'azione `emetti_preventivo` a chi agisce, e la concessione la scrive un super
  admin costruito apposta. In un pgTAP sparisce col `ROLLBACK`; qui resta.
* *Resta anche altro.* L'eccezione `emetti_preventivo` su `dev.smoke`, col motivo «Fixture pgTAP»; e i preventivi
  stessi: su dbdev ce ne sono **222**, dal 2026-11-08. Il `cleanup` dello smoke prova a cancellarli, ma un preventivo
  emesso non si cancella (`trg_preventivi_a10_guard_delete_solo_bozza_dlt`), e l'errore finisce in `/dev/null`.
* *Che cosa si chiede al team BE/FE.* Che `seed` non passi dalla fixture per emettere: il preventivo si costruisce in bozza
  con la sua riga, e lo emette il verbo vero (`vendite.fn_cambia_stato_preventivo`) con un permesso che `dev.smoke` ha
  dal provisioning. E un `cleanup` che non nasconda i propri errori. ⚠️ I preventivi emessi non si cancellano comunque:
  lo smoke parla con l'API su dati confermati, quindi va deciso che fine fanno (per esempio annullarli).

*L'elenco (dbdev, 2026-12-25, in sola lettura; chiesto da Tid, che dà un secondo ok prima di ogni cancellazione).*

| Che cosa | Quanti | Come si riconosce |
| --- | --- | --- |
| utenti | 140 | `django.auth_user.username LIKE 'pgtap%'`: tutti «pgTAP Operatore override», attivi, nessuno è mai entrato |
| ciò che ogni utente si porta dietro | 140 identità, 140 legami al profilo `SUPER_ADMIN`, 140 risorse umane, 140 ruoli, 140 soggetti, 140 contatti, 280 indirizzi | dalle chiavi esterne, a partire dall'utente |
| preventivi | 222: 111 accettati, 111 rifiutati, con una riga e un riepilogo IVA ciascuno | `vendite.preventivi.numero LIKE 'SMOKE_GUIDA%'`: un cliente e un'azienda soli |
| eccezione di permesso | 1 | `emetti_preventivo` su `dev.smoke`, motivo «Fixture pgTAP» |

Nient'altro punta a loro: nessuna pratica, commessa, mail, stampa o atto li nomina con una chiave esterna, e nessun
documento nomina quei preventivi come sorgente. Lo storico e i diari, che non hanno chiavi, non sono stati guardati.

✅ **Deciso da Tid (2026-12-25): si tolgono gli utenti e l'eccezione di `dev.smoke`; i preventivi restano.** L'utente
`dev.smoke` non si tocca: è quello con cui girano gli smoke.

* *La causa si ferma dal DB*, senza aspettare il BE: `dbops.fn_pgtap_porta_a_stato` (`20261224-83`) concede l'azione del
  passaggio **solo a chi non ce l'ha**. `dev.smoke` è super admin e ce l'ha già, quindi lo smoke non lascia più niente.
  pgTAP: test 5 e 6 di `dbops/test-fn-pgtap-porta-a-stato-v1`.
* *La pulizia* è `scripts/sql/una-tantum/2026/sql-una-tantum-utenti-pgtap-rimasti-su-dbdev.sql`. Di suo **prova e annulla**;
  cancella solo con `-v esegui=1`, e allora pretende `20261224-83` applicato. Si ferma se trova un utente di un'altra forma o
  una tabella non prevista che punta a loro.
* *Provata su dbdev* (2026-12-25, transazione annullata): 140 utenti con 140 identità, profili, risorse umane, ruoli, soggetti
  e contatti, 280 indirizzi, e 1 eccezione. Dopo, `dev.smoke` può ancora emettere un preventivo.
* *Che cosa resta al BE/FE, senza fretta*: il `cleanup` dello smoke non riesce a cancellare i suoi preventivi e nasconde
  l'errore. Ogni giro ne lascia due.

✅ **Fatto (2026-12-25, 18:07).** Applicato `20261224-83`, Tid ha lanciato lo script con `esegui=1`. Riletto dopo: zero utenti
`pgtap_…`, nessuna eccezione su `dev.smoke`. Lo script è archiviato in `scripts/sql/una-tantum/2026/`. Resta il controllo
dopo il giro delle 03:03: se nascono utenti nuovi, li crea anche qualcos'altro.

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

**✅ Esito DB (2026-12-25, applicato: §13.10).**

✅ **Deciso da Tid (2026-12-25, sera): si aprono anche le altre due porte.** «Riporta in lavorazione» svuota la fattura e la
lascia nel lotto; «togli la fattura» la svuota e la fa uscire.

| Porta | La fattura con soli PDF superati | Le altre |
| --- | --- | --- |
| annulla il lotto | si svuota ed esce dal lotto | si cancellano |
| riporta in lavorazione | si svuota e resta nel lotto | si cancellano |
| togli la fattura | si svuota ed esce dal lotto | non toccate |

* *Quali fatture si conservano* lo dice una funzione sola, `vendite.fn_fatture_da_conservare` (`20261224-65`), letta dalle
  check e dai verbi. Prende il **gruppo che si disfa insieme**: il lotto, o la fattura sola. Così «togli la fattura» si
  ferma se nel lotto c'è la sua nota di credito, e l'annullo no.
* *Le check* (`-67 … -70`): le due funzioni dei motivi prendono in coda un parametro facoltativo, le fatture che chi chiama
  non cancella. Lo passano la sede dei motivi del lotto, che serve annullo e ritorno in bozza, e la check della fattura.
  Il guard della pulizia non lo passa: lì si cancella davvero.
* *Il lavoro comune* sta in `vendite.fn_cleanup_fatture_conservando` (`-79`): svuota **tutto il gruppo insieme**, poi
  cancella le altre. Insieme perché la nota di credito e la sua fattura possono stare una fra le conservate e una fra le
  altre. Lo svuotamento è `vendite.fn_riporta_fatture_in_bozza` (`-78`), uscito dai passi 5 e 6 del recupero (`-80`).
* *Lo sgancio* ha una sede, `vendite.fn_lotto_sgancia_fatture` (`-66`): la chiamano annullo, «togli la fattura» e
  `vendite.fn_lotto_proietta_stato_step` (`-71`). Le tre primitive sono riservate al proprietario (`-77`).
* *I risultati* hanno le colonne di prima. `deleted_fatture` conta le sole cancellate: «togli la fattura» può rendere 0. Il
  giornale di «riporta in lavorazione» dice quante si sono svuotate (`fatture_svuotate`).
* *La pulizia non cambia firma.* `90_end/20261125-22` nomina `vendite.fn_cleanup_fatture_by_ids` con la firma di oggi, e su un
  database ricostruito da zero gira dopo `20_code`: un parametro in più lo avrebbe fermato.
* *Corretto dalla verifica (2026-12-25).* Il marchio del giro passava due volte, allo svuotamento e alla pulizia.
  `emit_batch_id` resta sull'attività libera, quindi le attività emesse dal giro e non ancora in fattura si contavano
  due volte in `updated_attivita`, che la schermata del lotto mostra all'operatore. Ora dopo lo svuotamento la
  pulizia non riceve il marchio. Il caso è nel test 9 di `test-annulla-lotto-dopo-recupero-v1`.

*In più per il BE/FE.* Il messaggio dopo «annulla» e «riporta in lavorazione» dice «{fatture} fatture eliminate»: con una
fattura conservata il conto è più basso, ed è giusto, ma l'operatore non sa dove è finita. Con «togli la fattura» il conto
può essere 0 su un'operazione riuscita: non va letto come «niente fatto».

**Per rifare la prova.** Il lotto 18204 è ancora nello stato del collaudo, e ora si può annullare: ⚠️ una rigenerazione lo cambia. Letture:
`script.fn_check_lotto_annullabile(18204)`, `vendite.fn_fatture_legami(ARRAY[45105, 81407]::bigint[])`,
`vendite.recuperi_numeri` 21 e 22.

### 13.9 Il ricalcolo dopo il consumo del plafond (K-19): risolto nel backend, resta un controllo da chiedere al DB (2026-12-25)

Il consumo del plafond ora rifà riepilogo, totali e rate delle fatture a cui cambia l'IVA, nella stessa transazione:
il difetto, il rimedio e le prove sono nell'[archivio](../work-done/2026/brief-db-fattura-numerata-non-inviata-storia.md), §13.9. Resta il buco che
lo lasciava passare: la numerazione confronta riepilogo, testata e rate **fra loro**, mai con le righe.

*Che cosa si chiede alla sessione DB*

1. Un controllo in `vendite.fn_assign_numero_fattura` che confronti il riepilogo IVA con le **righe**, per codice IVA. È
   la difesa che avrebbe fermato il caso, e vale per chiunque cambi una riga dopo il ricalcolo. Non blocca nessuno.
2. Il suo pgTAP: una riga che cambia IVA dopo il ricalcolo, e la numerazione che rifiuta.

*✅ Esito DB (2026-12-25, applicato).* L'ottava condizione di `vendite.fn_assign_numero_fattura` (`20261224-75`): per
ogni codice IVA la somma degli imponibili delle righe deve essere imponibile più arrotondamento del riepilogo. Il motivo
entra nell'errore di sempre (`E_FATTURA_NON_NUMERABILE_INCOERENTE`) e nomina il codice e i due importi. pgTAP: test 10
(la riga cambia IVA: rifiutata per quel solo motivo, e il ricalcolo la ripara) e 11 (tre righe su due codici: passa).

*Fatto datato (dbdev, 2026-12-25, in lettura dal contesto di un operatore: 27 fatture visibili).* Nessuna riga viene da
un titolo IVA, quindi il difetto di K-19 qui non ha lasciato documenti sbagliati. Tre fatture definitive di giugno e
luglio (210, 244, 329) hanno il riepilogo a zero con righe per 200, 2000 e 500: è un caso noto e chiuso. Sono nate
prima del 2026-07-28, quando l'importo di riga non lo scriveva nessuno, e Tid ha deciso di non toccare quei dati
([brief-fix-importi-riga-fattura-zero](../work-done/2026/brief-fix-importi-riga-fattura-zero.md) §7). Il controllo
chiesto qui sopra non le riguarda: gira quando si assegna il numero, e loro ce l'hanno già.

### 13.10 Il giro DB del 2026-12-25: che cosa si è applicato e che cosa resta da provare

**Applicato su dbdev da Tid (2026-12-25)**, nell'ordine del changelog: `20261224-64 … -83`, il CSV `config/eventi_dominio.csv` (la nota di
`LOTTO_TESTATE_SGANCIATE`) e la passata `ci_apply/20260205-41`. `scripts/sql/provision_zeroerp.sql` ha la voce nuova.
La doc è rigenerata: cinque funzioni nuove, due firme cambiate.

| File | Che cosa |
| --- | --- |
| `00_schema/vendite/20261224-64` | l'indice del §13.2 |
| `20_code/vendite/20261224-65`, `-66`, `-78`, `-79` | quali fatture si conservano; lo sgancio; il ritorno in bozza; la pulizia che conserva |
| `20_code/script/20261224-67 … -70` | le due firme col parametro in coda; le check del lotto e della fattura |
| `20_code/vendite/20261224-71`, `-72`, `-80`, `-81`, `-82` | il passo della pipeline, l'annullo, il recupero, «riporta in lavorazione», «togli la fattura» |
| `20_code/script/20261224-73`, `20_code/vendite/20261224-74` | il registro recuperabile |
| `20_code/vendite/20261224-75`, `-76` | l'ottava condizione; tre COMMENT |
| `20_code/dbops/20261224-83` | la fixture che concede l'azione solo a chi non ce l'ha (§13.7 B) |
| `90_end/20261224-77` | le tre primitive riservate al proprietario |

**Provato sullo scratch** (`scripts/prova_changeset.py`, transazione annullata, da proprietario): l'estratto intero gira, e
i pgTAP toccati, in testa all'estratto: trentuno nel primo giro, diciotto rilanciati dopo l'apertura delle altre due porte. I rossi rimasti sono asserzioni sul permesso o sulla RLS, che da
proprietario falliscono per costruzione: `test-recupera-numeri-fatture` 8-10, `test-recupero-fatture-domanda` 30,
`test-reset-fattura-plafond-consumato` 9, e i quattro già rossi senza l'estratto in `test-porta-reset-lotto-e-fondo` (tre)
e `test-tipi-legami-fattura` (uno).

**Da lanciare**, come applicazione:

* nuovo: `vendite/test-annulla-lotto-dopo-recupero-v1`;
* cambiati: `vendite/test-numerazione-guard-coerenza-v1`, `vendite/test-recupero-fatture-domanda-v1`,
  `vendite/test-cleanup-fattura-copertura-figlie-v1`, `vendite/test-reset-fattura-plafond-consumato-v1`,
  `vendite/test-arrotondamento-ambito-idempotenza-v1`, `script/test-rubinetto-primo-motivo-v1`,
  `pagamenti/test-sistemazioni-giro-4b-v1`, `dbops/test-fn-pgtap-porta-a-stato-v1`;
* da guardare: `vendite/test-recupera-numeri-fatture-v1`, `vendite/test-riporta-lotto-a-draft-v1`,
  `vendite/test-elimina-fattura-da-lotto-v1`, `vendite/test-stato-fiscale-dal-vocabolario-v1`, `vendite/test-porta-reset-lotto-e-fondo-v1`,
  `vendite/test-tipi-legami-fattura-v1`.

**Riletto su dbdev dopo l'apply**: le tre primitive sono chiuse all'app, le due domande aperte; la nota nuova del CSV c'è;
`script.fn_check_lotto_annullabile(18204)` rende `[]`, quindi «Annulla lotto» sul lotto del collaudo si accende.

**Non provato**: i pgTAP come applicazione; la gara fra due sessioni; a video «riporta in lavorazione» e «togli la
fattura» dopo un recupero («Annulla lotto» è collaudato: §13.11).

**Guide verificate** (2026-12-25): [fatturazione](../../guide/fatturazione.md) era indietro, aggiornata (l'annullo, le
condizioni di numerazione, il ritorno in bozza di una fattura);
[cruscotti-fatturazione](../../guide/cruscotti-fatturazione.md) §7.6 era indietro, aggiornata dalla verifica (che cosa fa
le tre vie d'uscita su una fattura recuperata e già stampata);
[modello-documento-di-vendita](../../guide/modello-documento-di-vendita.md) e
[numerazione-documenti-e-codici](../../guide/numerazione-documenti-e-codici.md) coerenti. Nessuna contraddetta.

### 13.11 Il giro BE/FE sulle richieste del DB (2026-12-25)

**Il registro recuperabile (§13.7 A).** Lista e dettaglio dei registri portano `can_recuperare_numeri`, da
`script.fn_check_registro_recuperabile`; la lista ha il filtro `recuperabile`. Il drawer mostra «Recupera numeri» solo
col valore vero, e la scelta del registro in Tool fatturazione filtra su quello, non più sulla famiglia. La chiave
`recupero_blocco.non_di_fatture` è nei due locales.

**Le fatture che il reset non elimina (§13.8).** I tre endpoint (annulla, riporta in lavorazione, togli la fattura)
rendono in più **`fatture_conservate`**. I verbi non lo dicono, quindi il backend lo chiede a
`vendite.fn_fatture_da_conservare` subito prima, sullo stesso gruppo che il verbo disfa. Se ce ne sono, il messaggio
d'esito dice quante e dove sono finite: fuori dal lotto, oppure nel lotto, vuote. Anche le tre conferme lo dicono
prima. Tolti l'aggiunta a `legami_fermano` e l'avviso nelle due pagine API.

**Provato**: test di service, API e spec dei file toccati; sul database vero, in transazione annullata, il verdetto e
il filtro del registro, e i tre reset dopo un recupero su una fattura stampata.

**Collaudato a video da Tid (2026-12-25).** «Recupera numeri» funziona, e dopo il recupero «Annulla lotto» si può fare.
Il gesto sta anche in Tool fatturazione, tab «Recuperi di numeri». **Non risultano provati a video** «riporta in
lavorazione» e «togli la fattura» dopo un recupero; il messaggio del secondo, nel drawer del lotto, non ha nemmeno uno
spec.

**Rivisto** con `/verifica` (2026-12-25): nessun difetto nel codice; corretti la guida della fatturazione, le pagine API e
i commenti rimasti indietro. Il conto di `fatture_conservate` gira coi permessi dell'operatore e il verbo da
proprietario: le policy delle tabelle lette seguono la stessa azienda che il verbo pretende, quindi non divergono.

**Lo smoke dei preventivi (§13.7 B).** ✅ Deciso da Tid (2026-12-25): i preventivi emessi restano, due per giro. Il
`cleanup` toglie le sole pratiche, in una transazione, e lo dichiara; un suo errore si vede e fa fallire lo smoke.
Provato col codice dello script: `seed` e `cleanup` su dbdev in transazione annullata (la pratica sparisce, il
preventivo resta), e un errore forzato. **Non lanciato** lo smoke intero: servono le credenziali del suo utente.

**Richiesta al DB, non bloccante.** `vendite.fn_escludi_documento_da_giro` compone «togli la fattura»: se la bozza del
documento tolto era recuperata e stampata, `fatture_cancellate` è 0 e il messaggio dice «0 bozze cancellate», senza
dire che la fattura è uscita vuota. Per dirlo serve un conto in più nel consuntivo della funzione.

**Guide verificate** (2026-12-25): [fatturazione](../../guide/fatturazione.md) era indietro sul pulsante, che dava
«accanto a ogni contatore»: aggiornata dalla verifica. Coerenti
[cruscotti-fatturazione](../../guide/cruscotti-fatturazione.md) §7.6 e
[numerazione-documenti-e-codici](../../guide/numerazione-documenti-e-codici.md) §6.
