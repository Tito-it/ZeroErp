# Brief DB — La fattura numerata e non ancora inviata

## ⏭️ Chi riparte — aggiornato al 2026-12-23, dopo l'apply di `20261223-61 … -63`

**Il motivo generico dei legami è applicato** (Tid, 2026-12-23): `20261223-61`, `-62` e `-63` su dbdev, verifica
critica fatta, pgTAP verdi, doc rigenerata, committato. Con questo sono chiusi il primo pezzo (i legami della
fattura) e il primo passo della procedura (il motivo generico).

**Da dove si riparte: la sessione DB, dal resto della procedura di recupero** (§5, voce «La procedura», «Il
resto»). Il prossimo numero libero è `20261223-64` (si rilancia `scripts/prossimo_changeset.py`: l'altra sessione
ha `-41 … -60`). Il primo atto è la **proposta in chat**, in parole semplici, e **nessun changeSet prima dell'ok di
Tid** (Tid, 2026-12-23: «prima di iniziare con gli yaml avvisami»). L'ordine proposto dei passi:

1. la **domanda** «che cosa si può recuperare»: quali fatture numerate e non inviate sono liberabili, a lotti
   interi e sopra il seme (D-3, D-9), con gli avvisi (PDF scaricato, titolo sopra il tetto) e col motivo dei legami
   sulla regola `ferma_recupero`, riusando il pezzo di `-61`;
2. la **tabella della traccia** (C-3) e l'**azione di permesso** della procedura (S-8);
3. il **verbo**: le porte (D-3, D-9, D-10), le due righe del lotto nella matrice (D-8), la pulizia che svuota le
   fatture senza cancellarle e riporta lotto e fatture in bozza (D-6, C-1, C-2), contatore e data indietro;
4. ciò che sta intorno: guard su `fatture_sdi` (D-13), stato SDI «in invio» (S-6), evento «superato» del PDF (S-4);
5. guide e richiesta al team BE/FE della procedura.

**Aperto fuori dal DB**: ⚠️ `scripts/check_i18n_keys.py` è **rosso** dopo la rigenerazione della doc (verificato il
2026-12-23): mancano nei locales le due chiavi di K-4 (§7), `vendite.lotti.azione_reason.legami_fermano` e
`vendite.lotti.azione_reason.fattura_legami_fermano`. Le aggiunge il team BE/FE, insieme a K-1. Resta anche la
bonifica del ponte lotto–fattura (D-8) e la conferma del commercialista. Il resto del blocco è quello di prima.

⚠️ Superato dal blocco qui sopra (applicato il 2026-12-23), resta come storia del giro:

**Il motivo generico dei legami è scritto e provato sullo scratch, non applicato** (2026-12-23, ok di Tid alla
proposta): `20261223-61` e `-62`, le due righe nei CSV degli errori (`E_FATTURE_LEGAMI_FERMANO`, frase id 1745),
cinque casi in più nel pgTAP dei legami, pagine e guida allineate; dettaglio nel §5, voce «La procedura».
**Tocca a Tid**: applicare `-61`, `-62` e `-63` (col mirror dei due CSV), lanciare i pgTAP elencati nel §5, rigenerare
la doc. ⚠️ Dopo la rigenerazione `check_i18n_keys` chiede due chiavi nei locales del frontend: K-4 del §7, da
fare prima o insieme. Poi la sessione DB prosegue con la procedura (prossimo numero libero `20261223-64`).

**Verifica critica di `-61` e `-62` fatta** (2026-12-23, `/verifica-db`, sessione di revisione): corpo di partenza
uguale al vivo di dbdev, attributi di `pg_proc` invariati, riprovati sullo scratch col catalogo errori simulato dal
CSV (test dei legami 20 su 21, il 6 rosso da proprietario per costruzione; `test-elimina-fattura-da-lotto`,
`test-riporta-lotto-a-draft`, `test-cleanup-fattura-copertura-figlie`, `test-rubinetto-primo-motivo` senza
differenze). Due correzioni: il COMMENT di `vendite.fn_cleanup_fatture_by_ids` nominava i due soli motivi di prima,
ora lo dice `20261223-63` col terzo, insieme ai commenti dentro il corpo, che ne nominavano due anche loro (il
corpo è quello vivo, cambiano solo righe di commento; attributi e ACL invariati, provato sullo scratch); la pagina `vendite/manual/fn_cleanup_fatture_by_ids.md` parlava ancora di «due
controlli» e di «due check». Censito: nessun pgTAP asserisce l'elenco **esatto** dei motivi di una fattura numerata
o incassata (i quattro che li leggono cercano un motivo o contano «almeno uno»). Le chiavi esterne dei tipi che il
motivo nomina sono tutte NO ACTION: la pulizia si fermava già lì, sul 23503. Il PDF non ha una chiave esterna
(sorgente polimorfa), ma `documenti.documenti_generati` monta il guard della sorgente con `BLOCCA`: la cancellazione
della fattura si fermava già su `E_SORG_ORIGINE_REFERENZIATA`. Il motivo nuovo non ferma quindi niente che prima
passasse: dà un nome, e la strada per disfare, a rifiuti che c'erano.

**Il ritiro dei due controlli è applicato** (Tid, 2026-12-23): `20261223-35 … -40` su dbdev, pgTAP verdi, doc
auto-generata rigenerata, committato. **Decisa la strada B** (Tid, 2026-12-23, §5): gli altri legami che fermano
hanno **un motivo solo, generico**, con l'elenco dei legami e la frase «come si disfa» del vocabolario; si fa
come primo passo della procedura. **Il primo pezzo è chiuso** (2026-12-23): scritte le tre pagine `manual/`,
aggiornata la guida della fatturazione, scritta la richiesta al team BE/FE (§7); queste ultime **non sono
committate**. **Range nuovo dato da Tid (2026-12-23): da `20261223-61`.** **Riparte: Tid**, con l'ok alla proposta
del primo passo della procedura, il motivo generico dei legami: la sessione DB la presenta in chat e **non scrive
changeSet prima del suo ok** (Tid, 2026-12-23: «prima di iniziare con gli yaml avvisami»). Al team BE va subito K-1 del §7: la CI del
backend resta rossa finché non rigenera il file degli errori. Il resto del blocco è quello di prima.

**Verifica critica fatta** (2026-12-23, sessione di revisione): `-35 … -40` riprovati sullo scratch, verdi coi soli
rossi di perimetro da proprietario. Due correzioni, nel §5: la check dei legami legge `ferma_pulizia` per tutti e
due i motivi, e il test dei legami ha due casi in più (16 test). Trovate due ricadute da mettere nel passo della
documentazione: cinque pagine `manual/` e il file generato degli errori del BE (§5).

**Riparte: Tid**, con la forma di D-12 riscritta (2026-12-23): i legami della fattura stanno a parte dalla lineage
generale, sono la mappa completa con «come si disfa» e coi pezzi, per assistenza e procedura. La forma è
confermata (vocabolario dei tipi come tabella di configurazione, funzione, presidio). Il primo pezzo è partito (via di Tid, 2026-12-23, range da
`20261223-31`): la tabella dei tipi (`-31`), il suo seed (`-32`), la porta di sola lettura (`-33`), la funzione
`vendite.fn_fatture_legami` (`-34`) e il pgTAP sono **applicati su dbdev e verdi** (Tid, 2026-12-23). Tid ha riletto la
mappa dei 40 tipi (va bene; i consumi non sono ancora sviluppati, e il tipo CONSUMO lo dice). ⚠️ Superato dal blocco in cima (applicato il 2026-12-23): ~~**Tocca a Tid**: applicare `20261223-35 … -40`~~ (il ritiro dei due controlli vecchi: i loro due motivi li dà ora
`script.fn_check_fatture_legami_fermano_pulizia`, che legge i legami) e lanciare i sei pgTAP del §5. `-31 … -34`
sono applicati e verdi; `CONTROPARTE` e `CODA_STAMPA` a `FATTURA` sono confermati (Tid, 2026-12-23). Poi: doc
auto-generata, guida, richiesta al team BE/FE; e resta da decidere se dare un motivo agli altri legami che
fermano (§5). Le risposte fiscali sono decise (D-4,
2026-12-23): la data la cambia solo l'operatore, il programma controlla e propone l'intervallo, e fuori termine avvisa. Il censimento è fatto (2026-12-23, §4.3)
e C-1, C-2 e C-3 sono decise: la fattura liberata **non si cancella**, la testata resta, torna in bozza col lotto
e si riusa; la traccia ha una tabella sua. ⚠️ D-6 e D-8 riscritte si leggono con le correzioni del §4.3. S-3, S-4, S-6, S-7 e S-8 sono decise
(Tid, 2026-12-23), il testo sta nel §6. S-1, S-2 e S-5
sono decise (Tid, 2026-12-22): il lotto liberato torna in **bozza** e si rigenera, e «liberabile» si decide sul
numero, non sullo stato. D-6 e D-8 sono riscritte nel §3. Il resto del blocco è quello di prima.

**Riparte: la sessione DB**, col censimento del §4.2: la verifica dell'analisi (2026-12-22) ha riaperto D-6 e D-8, e
ne è nata la serie D-10 … D-13, tutta decisa da Tid (D-10 e D-11 confermate il 2026-12-22).
**Aperto, lo sviluppo non è iniziato.**

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | ✅ Confermate D-10 (il movimento del plafond si cancella) e D-11 (il fondo blocca solo verso una fattura già numerata), 2026-12-22 | §3 | — |
| 2 | sessione DB | Censimento: i punti aperti che il §4 elenca, partendo dai fatti già accertati dalla verifica (§4.1); le guide senza esito | §4 | — |
| 3 | Tid | La prassi dello scarto SDI, la data delle fatture rinumerate e il termine di trasmissione (D-4), col commercialista; se e dove scrivere la guida dello SDI | §3 | — |
| 4 | sessione DB | Primo pezzo: i legami della fattura (D-12), prima della procedura | §5 | 2 |
| 5 | sessione DB | Il giro della procedura, dal piano a spunta, con la richiesta al team BE/FE (la mail della fattura dopo lo SDI, la lista della procedura, il rifiuto dell'invio SDI su una fattura senza numero) | §5 | 4 |

**Decisioni aperte di Tid:** nessuna del §3, del §4.3 o del §6. D-1 … D-9 decise il 2026-12-22 dopo l'analisi critica; D-6 e D-8
riscritte, D-10 … D-13 decise il 2026-12-22 dopo la verifica. Restano la conferma del commercialista, la guida dello
SDI e se scrivere la guida della lineage (passo 3 e testata). **Da committare.**

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-22. **A chi:** Tid e team DB.
> **Origine:** la chiusura di
> [brief-db-contatori-non-arretrano](../work-done/2026/brief-db-contatori-non-arretrano.md) (§3.4 e §4.1). Lì Tid ha
> deciso che il contatore di un registro va solo avanti, e che le due strade per una fattura numerata per errore e
> non ancora inviata si aprono a parte, in un brief solo (Tid, 2026-12-22).
> **Brief vicini verificati** (2026-12-22): nessuno in `work-in-progress/` tratta la fattura numerata e non inviata,
> la discesa del contatore o il ritorno da DEFINITIVA. Archiviato e letto per la storia:
> [brief-db-contatori-non-arretrano](../work-done/2026/brief-db-contatori-non-arretrano.md), che costruisce il guard
> di monotonia che questo sviluppo deve attraversare.
>
> **Guide verificate** (`scripts/guide_coinvolte.py --oggetti` su `vendite.fatture`, `vendite.fn_assign_numero_fattura`,
> `vendite.trgfn_fatture_guard_numero_fiscale`, `vendite.registri_fatturazione_progressivi`,
> `vendite.fatturazione_lotti`, 2026-12-22):
>
> * [fatturazione](../../guide/fatturazione.md): **lo sviluppo la contraddice**, ed è un cambio di modello. Il
>   «Gate fiscale» dice che DEFINITIVA è irreversibile, e «Perché prima del progressivo» che dopo la numerazione si
>   ripara solo con la nota di variazione. Tid ha chiesto la procedura di recupero il 2026-12-22: la guida si
>   aggiorna nel giro che la costruisce;
> * [numerazione-documenti-e-codici](../../guide/numerazione-documenti-e-codici.md) §6.7: **lo sviluppo la
>   contraddice** nello stesso punto. «Un contatore va solo avanti» avrà un'eccezione, la coda liberata (§2.2);
> * [cruscotti-fatturazione](../../guide/cruscotti-fatturazione.md) §7.2, fuori dall'elenco dello strumento: dice che
>   il numero «non si riusa e non si buca». Stessa contraddizione;
> * [integrazione-ai](../../guide/integrazione-ai.md), [architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md),
>   [architettura-permessi-e-autorizzazioni](../../guide/architettura-permessi-e-autorizzazioni.md),
>   [gestione-dei-pagamenti](../../guide/gestione-dei-pagamenti.md),
>   [pgtap-come-si-scrive-un-test](../../guide/pgtap-come-si-scrive-un-test.md): da confrontare al primo giro. Le
>   prime quattro nominano le fatture o i lotti; i pagamenti contano per i satelliti (§3, D-6);
> * note di dominio: nessuna. `vendite.trgfn_fatture_guard_numero_fiscale` non è citato da nessuna guida.
>
> ⚠️ **Aggiunte dall'analisi critica** (2026-12-22, `guide_coinvolte.py --oggetti` anche su `vendite.fatture_sdi`,
> `vendite.fatture_stampa_coda`, `vendite.fatturazione_lotti_fatture`, `config.stati_doc_fiscale_transizioni` e i
> guard della fattura): [modello-documento-di-vendita](../../guide/modello-documento-di-vendita.md),
> [documenti-e-stampe](../../guide/documenti-e-stampe.md), [automazione-db](../../guide/automazione-db.md),
> [sorgente-polimorfa](../../guide/sorgente-polimorfa.md): da confrontare nel censimento (§4), come le cinque sopra,
> che restano senza esito. Nessuna guida cita `vendite.fatture_sdi`, `trgfn_fatture_guard_data_numerata`,
> `trgfn_fatture_numerata_non_annulabile` e `trgfn_lotto_fatture_guard_stato_coerente`. Per `fatture_sdi`, che è un
> concetto del dominio, manca una guida dello SDI: decide Tid se e dove scriverla.
> A lato, da verificare nel censimento: la matrice ammette per la **fattura** EMESSA → INVIATA (riga 7,
> `solo_fattura`), mentre la guida fatturazione dice «`1→2→8→3`».
>
> ⚠️ **Aggiunte dalla verifica dell'analisi** (2026-12-22, `guide_coinvolte.py --oggetti` su
> `anagrafiche.soggetti_titoli_iva_movimenti`, `pagamenti.vendite_contabili`, `pagamenti.vendite_contabili_righe`,
> `pagamenti.sistemazioni`, `vendite.fatture_fondi_fattura`, `vendite.fatture_fondi_fattura_source`,
> `vendite.fn_documento_lineage_archi`, `vendite.fatture_righe`, `vendite.fatturazione_pipeline`,
> `vendite.fatturazione_lotti_fatture`, `script.fn_check_lotto_riportabile_a_draft`):
>
> * [iva-risolutore-di-riga](../../guide/iva-risolutore-di-riga.md): **lo sviluppo la contraddice**: è la revoca di
>   D-10, confermata da Tid il 2026-12-22. La guida dice che il registro del plafond è «solo aggiunte» e che il consumo è un atto contabile;
> * [gestione-dei-pagamenti](../../guide/gestione-dei-pagamenti.md): da confrontare nel censimento, per le distinte
>   GENERATA e i fondi (D-11). La guida dice che le righe di una generata le scrive solo il sistema: il ritiro dalla
>   procedura è il sistema, quindi in prima lettura è coerente;
> * [gestione-pratiche](../../guide/gestione-pratiche.md), [numerazione-documenti-e-codici](../../guide/numerazione-documenti-e-codici.md)
>   (per le distinte), [righe-del-documento](../../guide/righe-del-documento.md), [uso-di-obsoleto](../../guide/uso-di-obsoleto.md):
>   da confrontare nel censimento;
> * [sorgente-polimorfa](../../guide/sorgente-polimorfa.md) §8, «Per chi costruisce grafi tra documenti»: la regola
>   che i legami della fattura (D-12) devono seguire;
> * nomi che nessuna guida cita: `vendite.fn_documento_lineage_archi` e `script.fn_check_lotto_riportabile_a_draft`.
>   La lineage è un concetto del dominio senza una guida sua: decide Tid se scriverla, insieme ai legami di D-12.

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

La regola di Tid (2026-12-22):

> Una procedura eccezionale toglie il numero alle fatture, che tornano senza numero. Parte **in ordine dalla più
> grande emessa** e scende, e **solo sulle fatture non inviate**. Esempio: numerate 1 … 200, la 180 è stata inviata
> allo SDI. Si possono liberare solo le fatture 181 … 200.

Detto come regola: si libera solo una **coda** della sequenza, sopra il numero più alto già inviato, senza buchi. Il
contatore scende all'ultimo numero che resta.

**La forma** (Tid, 2026-12-22): «una procedura che indica il primo numero liberabile, e poi va in sequenza fino alla
fine». Due pezzi, sul modello `fn_check_*` più verbo che il progetto usa già:

1. **la domanda**: per ogni secchio dice il **primo numero liberabile** e l'ultimo emesso (200). Non scrive niente.
   La lista la usa per mostrare la scelta e il motivo del limite: «la 180 è stata inviata».
   ⚠️ Corretta il 2026-12-22 dopo l'analisi critica, per le decisioni D-2, D-6, D-7 e D-8: il primo liberabile non
   è «il più alto inviato più uno». È il primo numero sopra **ogni** fattura che blocca, alzato al **primo numero
   di un lotto intero** (D-8). Bloccano: un tentativo SDI partito (D-2), un incasso o una nota di credito che la
   cita (D-6), il seme di un secchio vicino (D-7). La domanda restituisce i motivi alla maniera di `fn_check_*`, uno
   per fattura che blocca, col suo codice;
2. **il verbo**: riceve il secchio e il numero da cui partire, `N`, con `N` almeno uguale al primo liberabile. Libera
   **tutte** le fatture da `N` all'ultima, in una sola transazione e sotto il lock del contatore
   (`vendite.fn_blocca_sequenza_progressivo`). Rifiuta un `N` sotto il primo liberabile e un `N` oltre l'ultima.
   Rifiuta anche se, fra la domanda e il verbo, una fattura della coda è stata inviata: la condizione si ricontrolla
   sotto il lock.
   ⚠️ Aggiunto il 2026-12-22: la gara è con **chi spedisce allo SDI**, non con chi numera. Il lock del contatore la
   chiude solo se anche l'invio prende lo stesso lock, o un `FOR UPDATE` sulle fatture e sui loro tentativi
   `fatture_sdi`. Va verificato nel censimento (§4).
   ⚠️ Verificato il 2026-12-22, e la gara è peggio: nessuna funzione DB porta un tentativo a INVIATA, CONSEGNATA o
   SCARTATA (l'unica che scrive `fatture_sdi` è `vendite.fn_prepare_sdi_payload`, che apre il `DA_INVIARE`), e
   `zeroerp_app` ha INSERT, UPDATE e DELETE diretti su `fatture_sdi` e `fatture_sdi_eventi`. Non c'è un lock da
   condividere. **La soluzione (Tid concorda, 2026-12-22)**, in tre pezzi:
   * il verbo prende `FOR UPDATE`, non `FOR NO KEY UPDATE`, sulle fatture della coda: blocca anche l'INSERT di un
     tentativo nuovo, che attraverso `fk_fatture_sdi_fattura` chiede un `FOR KEY SHARE` sulla fattura;
   * il verbo prende `FOR UPDATE` sui tentativi già esistenti, e solo dopo ricontrolla la condizione;
   * un guard su `vendite.fatture_sdi` rifiuta un tentativo INVIATA, CONSEGNATA o SCARTATA su una fattura senza
     numero. La metà BE (gestire quel rifiuto) va al team BE/FE come richiesta.

Non si sceglie una fattura qualunque della coda: si sceglie **da dove** partire, e il resto viene da sé. La coda
liberata non lascia buchi, e il contatore scende a `N − 1`.

## 3. Le decisioni per Tid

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
* ✅ **D-2 — «Inviata» vuol dire: un tentativo SDI partito** (Tid, 2026-12-22, dopo l'analisi critica).
  * ⚠️ Superata la prima formulazione («INVIATA e ogni stato dopo»): lo step INVIATA **non spedisce**, il suo task
    `prepare_sdi_payload_lotto` apre il tentativo in `vendite.fatture_sdi` con stato `DA_INVIARE`. L'invio vero sta
    in `fatture_sdi`.
  * **La regola**: una fattura è inviata se ha in `vendite.fatture_sdi` un tentativo in stato INVIATA, CONSEGNATA o
    SCARTATA. `DA_INVIARE` non conta. La SCARTATA conta, perché il suo numero è usato e si rimanda con lo stesso
    numero (D-1).
  * **Conseguenza**: liberare una fattura con un tentativo `DA_INVIARE` deve ritirare quel tentativo, che porta
    nel tracciato il numero vecchio (§4).
  * ⚠️ **Conseguenza trovata dalla verifica** (2026-12-22): con questa regola è liberabile anche una fattura già
    nello stato fiscale INVIATA, il cui tentativo è ancora `DA_INVIARE`. D-8 parlava solo del ritorno da DEFINITIVA.
    Tid ha scelto di coprirla: D-8 ammette anche INVIATA → EMESSA (strada B, 2026-12-22; ⚠️ dal 2026-12-22 la
    destinazione è la bozza, vedi la riscrittura di D-8). Il tentativo
    `DA_INVIARE` si cancella con i suoi eventi (`fatture_sdi_eventi`), e torna vuoto anche il secondo stato SDI,
    quello del ponte (`fatturazione_lotti_fatture.stato_sdi_id`, scritto da `fn_prepare_sdi_payload`).
  * ✅ **La copia per mail** (Tid, 2026-12-22, con le precisazioni): la mail della fattura parte **solo
    dopo** l'invio allo SDI, così ogni fattura spedita per mail è già inviata e la procedura non ha un motivo in più.
    Precisazioni, accolte: (a) «dopo» = ultimo tentativo INVIATA o CONSEGNATA, non SCARTATA (si aspetta il nuovo
    invio) e non solo CONSEGNATA (la mancata consegna è proprio il caso in cui la copia serve); (b) il PDF scaricato
    e mandato a mano fuori dal sistema non si può fermare: rischio residuo dichiarato, responsabilità di chi lo fa;
    (c) il controllo sta nel verbo DB della mail, con un motivo; la metà BE/FE (pulsante spento col motivo) va al
    team BE/FE come richiesta.
* ✅ **D-3 — La discesa del contatore passa dalla porta del guard di monotonia, con lo stesso pass di D-9** (Tid,
  2026-12-22, dopo l'analisi critica). Porta «GUC transazionale + proprietario», aperta solo dentro il verbo di
  recupero. Scartata la regola sui dati nel guard («non sotto il numero più alto ancora assegnato nel secchio»),
  che leggeva i documenti con la RLS.
* ✅ **D-4 — `ultima_data` scende con lui** (Tid, 2026-12-22), alla data più alta fra le fatture che restano numerate
  nel secchio: altrimenti il cancello delle date tiene fermo un pavimento che non c'è più. La ammette il guard di
  monotonia con lo stesso pass (D-3), nella stessa transazione e sotto lo stesso lock.
  * ⚠️ Superata dalla verifica (2026-12-22): **La data delle fatture rinumerate**: nessuna regola speciale, la dà la
    numerazione normale. Allo SDI non sono mai arrivate (D-2); da confermare col commercialista, insieme allo scarto.
  * **Il fatto**: la numerazione non dà la data. `vendite.fn_assign_numero_fattura` legge `f.data` e non la scrive;
    la data nasce con la testata (`fn_get_or_create_fattura_header` → `fn_calcola_data_documento`, dalla
    `data_documento` del lotto) o la cambia `fn_imposta_data_documento_lotto`.
  * ✅ **La regola** (Tid, 2026-12-22, strada A): la fattura rinumerata **tiene la data vecchia**. Fa eccezione un
    altro lotto numerato nel frattempo nello stesso secchio: ha una data più recente, e il cancello delle date
    rifiuterebbe le liberate, che prenderebbero numeri più alti con una data più vecchia. In quel caso prendono una
    **data nuova**. Scartata la strada B: il secchio non numera altri lotti finché ce n'è uno liberato.
  * Per il commercialista, oltre allo scarto: una fattura che parte allo SDI molto dopo la sua data può superare il
    termine di trasmissione.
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
* ✅ **D-5 — La procedura è solo delle fatture, note di credito comprese** (Tid, 2026-12-22).
  * Il contatore è condiviso: lo stesso motore (`vendite.fn_assegna_numero_documento` → `fn_get_next_progressivo`)
    numera fatture, DDT, ordini, resi, commesse e documenti contabili. DDT, ordini e resi non vanno allo SDI, e il
    loro «uscito» è un altro: per loro il contatore resta «solo avanti», senza eccezioni.
  * La nota di credito è una fattura (stessa tabella, `natura_doc_id` diversa, registro suo) e va allo SDI: la
    procedura la copre senza lavoro in più.
  * **Il pass di D-3 porta il secchio** (registro, anno, serie) che il verbo fa scendere: la porta del guard di
    monotonia si apre solo per quel secchio, e solo su un registro di fatture.
* ✅ **D-6 — La fattura che torna senza numero: che cosa si ritira e che cosa blocca** (Tid, 2026-12-22, dopo
  l'analisi critica). Passa dal guard del numero fiscale (`trgfn_fatture_guard_numero_fiscale`, e i due fratelli
  `trgfn_fatture_guard_data_numerata`, `trgfn_fatture_numerata_non_annulabile`) e dalla matrice degli stati
  (DEFINITIVA → EMESSA, oggi non ammessa). Il lotto che la contiene è la proposta successiva (D-8).
  * **Si ritirano e si rifanno, nella stessa transazione**: il PDF e la coda di stampa (`vendite.fatture_stampa_coda`),
    il tentativo SDI `DA_INVIARE` (D-2), le scadenze e i riepiloghi IVA (rigenerati, D-1).
  * **Bloccano, con un motivo della domanda**: gli **incassi** registrati sulla fattura, e la **nota di credito**
    che la cita (c'è già `E_FATTURA_RETTIFICATA_SENZA_NUMERO`).
  * Gli incassi bloccano anche se non dovrebbero esserci (Tid): una fattura in un qualunque stato SDI è già esclusa.
    Il blocco resta perché il modello li ammette su una fattura non inviata: è un presidio.
  * Le mail già spedite non chiedono lavoro: con D-2 la mail parte solo dopo lo SDI.
  * L'elenco esatto lo chiude il censimento (§4), con tutto ciò che nel database punta alla fattura.
  * ⚠️ **Riaperta e riscritta dalla verifica** (2026-12-22). I due elenchi sopra non bastano. La parte «si
    ritirano» confondeva i prodotti di EMESSA con quelli di DEFINITIVA, e «bloccano» elencava due legami su dieci.
    La regola nuova, sotto, la sostituisce. Le righe sopra restano per la storia.
  * ✅ **Si ritira ciò che ha prodotto lo step da cui si torna** (Tid, 2026-12-22). Tornare a EMESSA vuol dire
    disfare i quattro task dello step DEFINITIVA (pipeline 4 e 6): `consuma_plafond_lotto` (D-10), `numera_fatture`
    (il numero, D-9), `popola_fatture_rettifiche` (il ponte `vendite.fatture_rettifiche` della nota liberata),
    `stampa_documenti_lotto` (PDF e `vendite.fatture_stampa_coda`). Da INVIATA (D-2) si disfa anche
    `prepare_sdi_payload_lotto`. Scadenze, riepiloghi IVA e fondi sono prodotti di EMESSA: tornando a EMESSA
    restano validi, e si rifanno solo se la fattura si rigenera.
    * **La sede** (proposta, da fissare nel giro): la colonna `rollback` di `vendite.fatturazione_pipeline`, che
      esiste per ogni step ed è oggi vuota ovunque, con `auto_step_rollback`. È la lista dei task che disfano uno
      step, che il modello ha già.
  * ✅ **Bloccano** (Tid, 2026-12-22):
    * gli **incassi** registrati sulla fattura (invariato);
    * la **nota di credito** che la cita. Il legame vero è per riga, `fatture_righe.riga_rettificata_id`, ed è
      quello che legge l'arco N della lineage: `vendite.fatture_rettifiche` nasce solo dopo la numerazione;
    * il **reso con accredito** su una riga della fattura (`resi_righe_accrediti`, `attivita_fatturabili` e
      `commesse_attivita` per `fattura_riga_rettificata_id`): l'accredito nasce **prima** della nota. La domanda
      esiste già: `script.fn_check_fatture_con_rettifiche`;
    * la **contabilità**: una riga contabile POSTATA o una distinta CHIUSA (D-11).
  * ✅ **Non bloccano** (Tid, 2026-12-22): le compensazioni, i rimborsi, i riporti (`pagamenti.sistemazioni`) e i
    fondi. Le condizioni sono in D-11.
  * Il vincolo tecnico che regge la lista: `fk_fatture_righe_riga_rettificata` non ha `ON DELETE`. Una riga citata
    da un reso o da una nota non si cancella, e rigenerare la fattura vuol dire cancellarne le righe.
  * ⚠️ **Riscritta il 2026-12-22, dopo la seconda analisi critica** (S-2 e S-5 del §6; Tid). Sono superate la
    regola «si ritira ciò che ha prodotto lo step da cui si torna», la frase «scadenze, riepiloghi IVA e fondi
    restano validi» e la sede nella colonna `rollback`. Restano le liste «bloccano» e «non bloccano». Le righe
    superate restano per la storia.
  * **Perché**: `consuma_plafond_lotto` non scrive solo il registro. Mentre la fattura è ancora EMESSA cambia l'IVA
    delle righe e divide in due quelle coperte in parte (`riga_capofila_id`). Tolto il movimento, le righe restano
    divise, e un consumo rilanciato su di loro non dà il risultato di una fattura nata pulita: la parte ordinaria
    è esclusa dal giro e resta con l'IVA anche se il plafond è tornato capiente, la parte col titolo può essere
    divisa di nuovo. La fattura liberata non si può quindi tenere com'è.
  * ✅ **La regola** (Tid, 2026-12-22): **la fattura liberata si cancella e rinasce dalle sorgenti**. È la regola
    che la fattura ha già: non torna indietro di stato, si cancella e si rifà. Il verbo, nella stessa transazione
    e sotto il lock del contatore:
    1. toglie il numero dalle fatture della coda (D-9) e fa scendere contatore e data (D-3, D-4);
    2. cancella i movimenti di plafond di quelle fatture (D-10);
    3. cancella il tentativo SDI `DA_INVIARE` coi suoi eventi (D-2): `fk_fatture_sdi_fattura` non ha `ON DELETE`;
    4. fa la pulizia che «riporta in lavorazione» fa già (`vendite.fn_cleanup_fatture_by_ids`, con la sua porta):
       cancella le fatture coi loro satelliti, libera le attività fatturabili e ripristina i fondi col criterio di
       sempre (`vendite.fn_check_fondo_cancellabile`);
    5. porta il lotto in bozza (D-8).
  * **Che cosa sparisce con la fattura**: righe, riepiloghi IVA, scadenze, note, il ponte delle rettifiche, la coda
    di stampa (`ON DELETE CASCADE`) e il diario della fattura (`vendite.fatture_log`). Al giro successivo la
    fattura rinasce con un altro id, e i task di EMESSA e DEFINITIVA rigirano su righe intere.
  * **Le liste «bloccano» e «non bloccano» non cambiano**, e hanno una ragione in più: la riga citata da una nota di
    credito, da un reso o da un movimento non si cancella. I blocchi li dà la domanda, **prima**: la pulizia non
    deve trovare niente che la fermi a metà.
  * **Non serve più la colonna `rollback`** della pipeline: niente task di ritiro, il lavoro lo fa il verbo. La
    guida fatturazione resta vera («le uscite dell'operatore sono verbi»).
  * **Da fissare nel giro**:
    * la sede della **traccia** (i numeri liberati, i movimenti di plafond cancellati): non può essere
      `vendite.fatture_log`, che sparisce con la fattura. Serve una sede che le sopravvive, sul lotto;
    * se il verbo **chiama** `fn_riporta_lotto_a_draft` o ne condivide il nucleo. Una seconda copia della pulizia
      no (regola del 2);
    * il **PDF** già generato, che il database non lascia cancellare: resta, marcato come superato (S-4,
      decisa il 2026-12-23).
* ✅ **D-9 — Il numero della fattura si toglie da una porta sola** (Tid, 2026-12-22, decisione nuova dall'analisi
  critica).
  * **Revoca dichiarata**: `trgfn_fatture_guard_numero_fiscale` dice «Nessuna GUC di bypass». La regola si revoca
    il 2026-12-22 per la sola procedura di recupero.
  * **La porta**: «GUC transazionale + proprietario», la stessa di D-3. La accende il verbo di recupero e vale solo
    nella sua transazione. Un pass, due porte: il guard del numero fiscale e il guard di monotonia del contatore.
  * **Che cosa lascia fare**: solo `numero` → NULL. Restano vietati, anche col pass, la DELETE, il cambio a un
    altro numero e il cambio di registro, anno o serie. I due fratelli (`trgfn_fatture_guard_data_numerata`,
    `trgfn_fatture_numerata_non_annulabile`) si censiscono nel §4: si allineano alla stessa porta o non servono.
    ⚠️ Risolto dalla verifica (2026-12-22): **non servono**. Il guard della data scatta su `OLD.numero IS NOT NULL`
    e una data che cambia; quello dell'annullamento su `COALESCE(NEW.numero, OLD.numero)` e una destinazione
    ANNULLATA. L'UPDATE che toglie il numero passa da tutti e due, a una condizione: non tocca la data e non porta ad
    ANNULLATA nella stessa istruzione. Il pgTAP lo fissa.
  * **La forma della porta esiste già**: `vendite.fn_porta_reset_lotto_aperta(regclass)` («GUC + proprietario»,
    INVOKER, la GUC accesa solo dentro una primitiva chiusa). Anche lo spegnimento in apertura dei verbi esiste:
    `vendite.fn_riporta_lotto_a_draft` fa `set_config(…, '', true)` sulle sue due GUC. La porta nuova segue quella
    forma.
  * ⚠️ **Il tranello noto delle porte «GUC + proprietario»**: dentro un altro verbo SECURITY DEFINER scrive il
    proprietario, e la GUC l'app può accenderla da sé prima della chiamata. Ogni altro verbo DEFINER che scrive
    `vendite.fatture` o `vendite.registri_fatturazione_progressivi` deve spegnere la GUC, e serve il pgTAP del
    controesempio (GUC accesa dall'app davanti al verbo).
* ✅ **D-8 — Si liberano solo lotti interi** (Tid, 2026-12-22, decisione nuova dall'analisi critica).
  * **Il vincolo**: le fatture seguono lo stato del loro lotto (`trgfn_lotto_fatture_guard_stato_coerente`,
    `E_LOTTO_FATTURE_STATO_INCOERENTE`, DEFERRED). La coda si definisce sul secchio, il lotto no: più lotti numerano
    nello stesso secchio, e una coda che parte a metà di un lotto lo spezzerebbe. Per il lotto, inoltre,
    DEFINITIVA → EMESSA non esiste, e in DEFINITIVA è `CHIUSO` (`chiude_lotto`).
  * **La regola**: il primo numero liberabile è il primo numero di un lotto di cui nessuna fattura blocca (D-2,
    D-6). Il lotto torna intero da DEFINITIVA a EMESSA e si riapre; da lì valgono i verbi di oggi (riporta in
    lavorazione, rigenera, rinumera). La domanda dice il motivo («si parte dalla 186: il lotto della 185 contiene la
    180, inviata»).
  * **Scartata**: far uscire dal lotto la sola fattura liberata (più lavoro, su corse dei task e pipeline).
  * Una fattura sbagliata in un lotto che non si libera resta correggibile con la strada A (D-1).
  * ⚠️ **Completata dalla verifica** (2026-12-22). «Da lì valgono i verbi di oggi» era vero a metà:
    `script.fn_check_lotto_riportabile_a_draft`, il controllo di «riporta in lavorazione», rifiuta anche per le
    **righe già rettificate** (motivo 4) e per il **plafond consumato** (motivo 5). Tutti e due nascono prima del
    numero. Il motivo 4 è un blocco della domanda (D-6), e quindi su un lotto liberato non c'è. Il motivo 5 lo toglie
    il ritiro del consumo (D-10). Con D-6 e D-10, il lotto liberato si può riportare in lavorazione.
  * ✅ **Da dove si torna** (Tid, 2026-12-22): da DEFINITIVA **e da INVIATA** (D-2, strada B). Nella matrice
    `config.stati_doc_fiscale_transizioni` entrano quattro righe: DEFINITIVA → EMESSA e INVIATA → EMESSA, ciascuna
    per il lotto (`solo_lotto`) e per la fattura (`solo_fattura`).
  * **Che cosa vuol dire «si riapre»**, da fissare nel giro: il lotto ha tre assi più una data.
    `stato_doc_fiscale_id` è l'asse fiscale, quello della matrice. `stato_lotto` è il job, col suo vocabolario e
    le sue transizioni (`config.transizioni_stati_lotto_job`). `stato_operativo` vale APERTO, CHIUSO o ERRORE.
    `riaperto_il` la scrive oggi solo `fn_riporta_lotto_a_draft`. Il ponte ha i suoi `stato_doc_fiscale_id`,
    `stato_sdi_id` e `stato_esecuzione`.
  * ✅ **Una fattura sta in un lotto solo** (Tid, 2026-12-22, strada A). Lo schema del ponte la ammette in più
    lotti: l'unicità è su (`lotto_id`, `fattura_id`), e il guard di coerenza lo scrive («ammette 1:N, anche se oggi
    è 1:1»). Entra un vincolo di unicità su `fatturazione_lotti_fatture.fattura_id`, e il commento del guard si
    corregge. Il database non è in produzione: le righe che oggi lo violassero si sistemano con delle query, senza
    un changeSet di bonifica (Tid, 2026-12-22). Scartata la strada B, che liberava insieme tutti i lotti collegati.
  * ⚠️ **Riscritta il 2026-12-22, dopo la seconda analisi critica** (S-1 e S-2 del §6; Tid). Sono superati «il
    lotto torna da DEFINITIVA a EMESSA», le quattro righe della matrice e il paragrafo «che cosa vuol dire si
    riapre». Restano i lotti interi, la lettura dei motivi 4 e 5 e l'unicità su `fattura_id`. Le righe superate
    restano per la storia.
  * ✅ **«Liberabile» si decide sul numero, non sullo stato** (Tid, 2026-12-22). Un lotto entra nella procedura
    perché **ha fatture numerate**. I casi sono tre, e il verbo li tratta allo stesso modo:
    * il lotto **fermo a metà della numerazione**: `numera_fatture` numera una fattura per volta, ognuna nella sua
      transazione, e lo stato passa a DEFINITIVA solo dopo i task dello step. Se lo step si ferma, il lotto è
      ancora EMESSA e alcune fatture hanno già il numero;
    * il lotto **DEFINITIVA**;
    * il lotto **INVIATA** con i tentativi SDI ancora `DA_INVIARE` (D-2).
  * Per il lotto fermo a metà resta la strada di oggi: corretta la causa, si rilancia lo step, che riprende dalla
    fattura a cui si era fermato. La procedura serve quando l'errore sta in una fattura già numerata.
  * ✅ **Il lotto liberato torna in bozza** (Tid, 2026-12-22), non a EMESSA: le sue fatture si cancellano e
    rinascono (D-6). Il lotto resta lo stesso e resta aperto, come dopo «riporta in lavorazione»: bozza,
    `stato_operativo` APERTO, `riaperto_il` scritto, le corse dei task chiuse ad ANNULLATO, così il giro nuovo non
    le salta. Il lotto fermo a metà passa da EMESSA a bozza, col passaggio che c'è già.
  * **La matrice** `config.stati_doc_fiscale_transizioni`: nessuna riga nuova per la **fattura**. Per il **lotto**
    (`solo_lotto`) entrano DEFINITIVA → DRAFT e INVIATA → DRAFT; EMESSA → DRAFT c'è già (riga 2). L'azione di
    permesso è un'azione sua, chiesta dal verbo (S-8, decisa il 2026-12-23).
  * **I lotti interi restano**: il primo numero liberabile è il primo numero di un lotto di cui nessuna fattura
    blocca. Di quel lotto si liberano tutte le fatture numerate; quelle rimaste senza numero (lo step fermo a
    metà, una fattura in errore) seguono il lotto in bozza con la stessa pulizia.
  * **La data** (D-4) non cambia: viene dal lotto (`data_documento`), quindi le fatture rinate tengono quella
    vecchia. La data nuova, quando serve, si dà sul lotto in bozza con `fn_imposta_data_documento_lotto`.
  * **Costo dichiarato**: si rigenera tutto il lotto, non la sola fattura sbagliata, con le regole di oggi. Le
    fatture non sono mai uscite (D-2), quindi nessuno ha in mano il contenuto vecchio.
* ✅ **D-10 — Il consumo di plafond della fattura liberata si cancella** (Tid, 2026-12-22, dopo la verifica;
  confermata da Tid il 2026-12-22). ⚠️ Allargata il 2026-12-23 (S-3): si cancellano **tutti** i movimenti della
  fattura liberata, consumi e restituzioni, senza bloccare; il titolo che resta sopra il tetto è un avviso.
  * **Il fatto**: `consuma_plafond_lotto` gira nello step DEFINITIVA e scrive un movimento FATTURA per riga in
    `anagrafiche.soggetti_titoli_iva_movimenti`. Quel registro è «solo aggiunte»: il trigger
    `trg_soggetti_titoli_iva_movimenti_a03_append_only_upd_dlt` (`script.trgfn_prevent_modification_generic`)
    rifiuta UPDATE e DELETE a chiunque, proprietario compreso, e per costruzione non ha porte. In più
    `script.fn_check_annullo_movimento_titolo_iva` (motivo 1) annulla solo le forzature: il movimento di un
    documento «si corregge dal documento, con una nota di credito».
  * **Le due strade confrontate**: tutte e due chiedono una porta sul registro.
    * **Movimento opposto** (`annulla_movimento_id`, la forma che esiste per le forzature). Servirebbero tre
      cambi: l'unicità `uq_stiva_movimenti_documento`, che rifiuta un secondo movimento sulla stessa (titolo, tipo,
      fattura, riga); l'idempotenza di `fn_consuma_plafond_titolo_iva_righe`, che trovando il movimento vecchio non
      riconsumerebbe; il distacco dalla riga (`fattura_riga_id`), senza il quale la fattura non si rigenera più.
      Il distacco è un UPDATE, che il registro rifiuta.
    * **Cancellazione** («annullo della riga»). Unicità, idempotenza, FK sulla riga e accumulatore (che gestisce
      già la DELETE) funzionano come sono.
  * ✅ **La scelta** (Tid, 2026-12-22, confermata sulla proposta della verifica, come la strada più semplice): la
    **cancellazione**. Si cancellano solo i movimenti
    FATTURA delle fatture liberate, e solo dentro la procedura, con lo stesso pass di D-3 e D-9. Il trigger generico
    si sostituisce, su questa tabella, con un guard proprio che ha quella porta. La traccia va nel log della fattura
    (`vendite.fatture_log`; ⚠️ superato il 2026-12-22: la fattura liberata si cancella col suo diario, la sede
    della traccia è da fissare, vedi la riscrittura di D-6). La ragione sul modello: la fattura non è mai arrivata allo SDI (D-2), quindi il suo
    consumo, come il suo numero, non è mai diventato un fatto fiscale. Alla rinumerazione `consuma_plafond_lotto`
    rigira e riconsuma.
  * **Revoca dichiarata**: il registro «solo aggiunte», per la sola procedura di recupero. Vedi la guida
    [iva-risolutore-di-riga](../../guide/iva-risolutore-di-riga.md) in testata. Il tranello delle porte di D-9 vale
    anche qui: ogni verbo DEFINER che scrive il registro spegne la GUC.
* ✅ **D-11 — Contabili e fondi: che cosa blocca** (Tid, 2026-12-22, dopo la verifica; la regola dei fondi
  confermata da Tid il 2026-12-22).
  * **La contabile**: la distinzione «interna» esiste già. `pagamenti.vendite_contabili.origine` vale MANUALE,
    AUTOMATICA o **GENERATA**, cioè prodotta dal sistema per fondi, rimborsi, compensazioni e ripensamenti.
    «Contabilizzata» ha due segni nel modello: la riga POSTATA (che porta il fondo a ESEGUITO, stato terminale, con
    `pagamenti.trgfn_vendite_contabili_righe_marca_fondo_eseguito`), oppure la distinta CHIUSA (`is_registrata`).
  * ✅ **La regola** (Tid, 2026-12-22): una contabile **contabilizzata blocca**. Una GENERATA non contabilizzata si
    ritira con la fattura, con lo stesso mezzo del reset di oggi (`fn_riporta_lotto_a_draft` ha già la porta
    `zeroerp.allow_contabile_riga_delete_override`; `vendite.fn_applica_cancellazione_fondo_fattura` cancella prima
    le righe, poi il fondo).
  * **Compensazioni, rimborsi, riporti** (`pagamenti.sistemazioni`) non bloccano (Tid). Nascono dall'eccedenza di
    un documento, cioè da un incasso o da una restituzione oltre il dovuto (`pagamenti.vw_eccedenze_da_sistemare`):
    dal lato della fattura d'origine la bloccano già gli incassi, e la distinta di un rimborso o di una
    compensazione, se contabilizzata. Resta da verificare nel censimento la fattura che **riceve** un riporto (un
    fondo MANUALE): rigenerandola, il ricalcolo dei fondi deve rimetterlo.
  * **I fondi** (`vendite.fatture_fondi_fattura_source`, da fattura sorgente a figlia: l'addebito sotto soglia, il
    canone RAI):
    * la liberata **riceve** un fondo: nessun problema, il fondo è un prodotto di EMESSA e resta valido;
    * la liberata **dà** un fondo a una fattura F: se la correzione cambia l'importo, anche il fondo su F va
      rifatto. Se F non è numerata, si ricalcola. Se F è numerata è congelata, e porterebbe un importo che non è
      più vero. Nello stesso secchio non capita: F viene dopo, quindi o sta nella coda e si libera con lei, o è
      inviata e la liberata sta sotto di lei. Il caso vero è F in un altro registro;
    * ✅ **la regola** (Tid, confermata il 2026-12-22): il fondo blocca solo quando la fattura che lo riceve è già
      numerata. Il fondo ESEGUITO blocca comunque, perché è contabilizzato.
* ✅ **D-12 — I legami della fattura stanno in un punto solo, calcolato come la lineage** (Tid, 2026-12-22, dopo la
  verifica). ⚠️ Riscritta il 2026-12-23 (Tid), in coda: niente archi nuovi nella lineage generale, i legami
  della fattura sono cosa della fatturazione e stanno a parte. Dei «due pezzi» qui sotto il primo è superato.
  * **Il bisogno** (Tid): ogni legame fra la fattura e qualcos'altro deve essere descritto e facile da trovare. I
    legami sono la nota di credito, il reso, il fondo, il riporto, il plafond, la contabile e l'incasso. Oggi ogni
    controllo li cerca da sé: `fn_check_fatture_con_rettifiche`, `fn_check_fatture_con_plafond_consumato`, e la
    procedura sarebbe la terza. È la regola del 2.
  * ✅ **Nessuna tabella nuova** (Tid, 2026-12-22). La lineage non è una tabella: `vendite.fn_documento_lineage_archi`
    calcola gli archi dai legami che esistono (FK e colonne `sorgente_*`), e la vista ne è la proiezione. I legami
    della fattura esistono già come FK. Una tabella che li ricopiasse sarebbe una seconda copia da tenere allineata,
    e prima o poi direbbe una cosa diversa dalla prima. Scartata anche una tabella polimorfica nuova, che oggi non
    esiste.
  * **I due pezzi**:
    * **archi nuovi nella lineage**, per i legami fra documenti: il fondo (da sorgente a figlia,
      `fatture_fondi_fattura_source`) e il riporto (da origine a destinazione, `pagamenti.sistemazioni`). Ci sono già
      l'arco N (fattura → fattura che la rettifica, per riga) e l'arco S (reso → fattura);
    * **una funzione «i legami della fattura»**, calcolata: una riga per legame, con il tipo, la controparte, lo
      stato e se blocca la liberazione, col motivo. Prende gli archi della lineage e aggiunge ciò che non è un
      documento: plafond, contabile, incasso.
  * **La leggono**: la domanda della procedura, il «riporta in lavorazione» (che ritira i suoi due controlli separati
    nello stesso giro) e il pannello della fattura (richiesta al team BE/FE). Le regole di blocco di D-6 e D-11
    stanno così in un posto solo.
  * **Ordine**: è il primo pezzo, prima della procedura (passo 4 della testata). La regola da seguire è
    [sorgente-polimorfa](../../guide/sorgente-polimorfa.md) §8.
  * ⚠️ **Riscritta il 2026-12-23** (Tid). Tre scelte prese, e la forma confermata lo stesso giorno.
    * ✅ **La lineage generale non si tocca.** Risponde a «da quale documento nasce questo» e serve a tutti i
      documenti. I legami della fattura rispondono a «che cosa c'è attaccato a questa fattura, dove sta e come si
      disfa»: sono cosa della fatturazione e stanno a parte. Niente archi nuovi per fondo e riporto.
    * ✅ **È la mappa completa**: ogni voce dice anche **come si disfa**; dentro ci sono anche i **pezzi** della
      fattura; la leggono l'**assistenza** e la **procedura**.
    * **Le tre famiglie** (dal catalogo di dbdev, 2026-12-23: le FK verso `vendite.fatture` e verso i suoi
      satelliti, più i legami per sorgente; nessuna tabella ha un `fattura_id` senza FK):
      * **pezzi della fattura**, che nascono e muoiono con lei: righe, riepiloghi IVA, rate (`fatture_scadenze`),
        indirizzi, note, atti (`fatture_atti`), rettifiche di testata (`fatture_rettifiche`), diario
        (`fatture_log`), quota di arrotondamento (`fatture_arrotondamenti_scope`);
      * **atti dei passi**, ciò che la pipeline le ha fatto: i fondi applicati (EMESSA); il consumo o la
        restituzione di plafond, il numero col contatore, la coda di stampa e il PDF (DEFINITIVA); il tentativo SDI
        coi suoi eventi (INVIATA);
      * **legami con altro**, che esiste anche senza di lei: il lotto (il ponte), le attività fatturabili e i
        consumi (`attivita_consumi`), la commessa, la nota di credito che la rettifica (per riga), l'accredito di
        un reso, l'attività di commessa rettificata, il fondo verso un'altra fattura (sorgente e figlia), il riporto
        (`pagamenti.sistemazioni`), l'incasso (`pagamenti.vendite_movimenti`, anche per rata), la riga di distinta
        (`pagamenti.vendite_contabili_righe`, anche per rata e per fondo).
    * ✅ **La forma** (Tid, 2026-12-23; l'elenco dei tipi è una tabella di configurazione, e non contraddice
      «nessuna tabella nuova», che vieta la copia dei legami):
      * un **vocabolario dei tipi di legame**, una riga per tipo: famiglia, tabella dove sta, passo che lo crea,
        come si disfa, se di regola ferma. Non è una copia dei legami, che restano dove sono: è la descrizione dei
        tipi, letta dalla funzione, dal pannello e dalla guida. «Come si disfa» sta lì, in un posto solo;
      * una **funzione** che, dato un gruppo di fatture, restituisce una riga per legame trovato: tipo,
        controparte, stato, se si può disfare e perché no. Lavora su un gruppo perché «ferma» dipende da chi si
        libera insieme (la nota di credito dentro o fuori dalla coda);
      * un **presidio**: ogni FK verso `vendite.fatture` e verso i suoi satelliti deve avere il suo tipo nel
        vocabolario. Una tabella nuova attaccata alla fattura non si dimentica.
    * La leggono la domanda della procedura, il controllo del lotto e la pulizia (che ritirano
      `fn_check_fatture_con_rettifiche` e `fn_check_fatture_con_plafond_consumato`, chiamati in due punti) e il
      pannello della fattura (richiesta al team BE/FE).
* ✅ **D-13 — La gara con l'invio allo SDI** (Tid concorda, 2026-12-22): la soluzione in tre pezzi del §2.2.
* ✅ **D-7 — Il seme è un pavimento della coda** (Tid, 2026-12-22, dopo l'analisi critica). Dopo un cambio di
  `reset_policy` due secchi dello stesso registro e della stessa serie danno numeri alla stessa sequenza fiscale
  (lo stesso anno solare del documento, che è nella chiave `uq_fatture_numero`). I pericoli sono due:
  * **scendere sotto il seme** nel secchio nuovo: 201 … 210 nati dal seme 200. Liberati tutti, il contatore
    tornerebbe a 0 e ridarebbe l'1, già usato;
  * **liberare nel secchio vecchio** quando il nuovo è già andato avanti: liberare 181 … 200 mentre il nuovo è a 210
    lascia un buco nella sequenza (180, poi 201).
  * **La regola, una sola per i due casi**: il primo liberabile è **maggiore** di
    `vendite.fn_seme_secchio_progressivo(registro, anno, serie)` del secchio, cioè del più alto `last_numero` dei
    secchi che possono scontrarsi con lui. Il contatore non scende mai sotto quel valore. È un motivo della domanda
    («il registro ha cambiato modo di numerare: sotto la 201 non si libera»). Si riusa la funzione esistente, sotto
    il lock di `fn_blocca_sequenza_progressivo` che prende già il verbo.

La **sequenza è il secchio** (`registro`, `anno` del secchio, `serie`): «la più grande» e «l'ultima inviata» si
cercano lì dentro.

## 4. Censimento

Da fare: le decisioni sono prese (2026-12-22). Che cosa deve trovare è nel passo 1 della testata, e ogni decisione
del §3 dice il suo pezzo («da censire», «§4»).

⚠️ Aggiornato il 2026-12-22, dopo la verifica: il censimento parte dai fatti del §4.1 e chiude i punti del §4.2.

### 4.1 Fatti già accertati dalla verifica (2026-12-22, catalogo di dbdev)

Sono **struttura**, non conteggi: FK, vincoli, corpi delle funzioni, seed della pipeline e della matrice.

* **Confermati**: la matrice non ha DEFINITIVA → EMESSA; la riga 7 (EMESSA → INVIATA, `solo_fattura`) esiste. Il
  guard del numero dice «Nessuna GUC di bypass». Esistono `E_FATTURA_NUMERATA_NON_CANCELLABILE`,
  `E_FATTURA_NUMERO_NON_MODIFICABILE`, `E_FATTURA_RETTIFICATA_SENZA_NUMERO` e `E_LOTTO_FATTURE_STATO_INCOERENTE`.
  `uq_fatture_numero` è su (`registro_id`, `anno`, `COALESCE(serie, '')`, `numero`). Esistono
  `fn_blocca_sequenza_progressivo(bigint, varchar)` e `fn_seme_secchio_progressivo(bigint, smallint, varchar)`.
  In DEFINITIVA il lotto è `chiude_lotto`, e lo stato DEFINITIVA è `congela_fiscale`.
* **Le fatture nascono solo dentro un lotto**, note di credito comprese: l'unica funzione applicativa che inserisce
  in `vendite.fatture` è `vendite.fn_get_or_create_fattura_header(p_lotto_id, p_attivita_id)`.
* **I task per step** (`vendite.fatturazione_pipeline`, MASSIVO e GIORNALIERO uguali): DRAFT prende le attività,
  genera le righe e fa lo snapshot degli indirizzi; EMESSA genera e applica i fondi, ricalcola l'IVA e genera le
  scadenze; DEFINITIVA consuma il plafond, numera, popola le rettifiche e stampa; INVIATA prepara il payload SDI.
  La colonna `rollback` è vuota su tutte le righe.
* **Gli stati SDI** (`config.stati_sdi`): `DA_INVIARE`, INVIATA, CONSEGNATA, SCARTATA (codice interno). L'unica
  funzione DB che scrive `fatture_sdi` è `vendite.fn_prepare_sdi_payload`, e `zeroerp_app` ha DML diretto su
  `fatture_sdi` e `fatture_sdi_eventi`.
* **Ciò che punta a `vendite.fatture`** (FK): `fatture_indirizzi`, `fatture_rettifiche` (due colonne),
  `fatture_riepiloghi_iva`, `fatture_righe`, `fatture_scadenze`, `note_fatture`, `fatture_atti` (in cascata);
  `fatturazione_lotti_fatture`, `attivita_consumi`, `fatture_log`, `fatture_fondi_fattura` (`fattura_id` e
  `riferimento_fattura_id`), `fatture_fondi_fattura_source` (sorgente e figlia), `fatture_sdi`,
  `fatture_stampa_coda`; `pagamenti.vendite_movimenti`, `pagamenti.sistemazioni` (origine e destinazione),
  `pagamenti.vendite_contabili_righe`; `anagrafiche.soggetti_titoli_iva_movimenti`.
* **Ciò che punta a `vendite.fatture_righe`** (FK, nessuna con `ON DELETE` tranne `note_fatture`):
  `soggetti_titoli_iva_movimenti.fattura_riga_id`, `attivita_fatturabili` (`fattura_riga_id` e
  `fattura_riga_rettificata_id`), `commesse_attivita.fattura_riga_rettificata_id`,
  `fatture_righe.riga_rettificata_id` e `riga_capofila_id`, `resi_righe_accrediti.fattura_riga_rettificata_id`.
* **Il controllo di «riporta in lavorazione»** (`script.fn_check_lotto_riportabile_a_draft`) ha cinque motivi: lo
  stato non pre-fiscale, le fatture oltre il pre-fiscale, le fatture numerate, le righe rettificate
  (`fn_check_fatture_con_rettifiche`) e il plafond consumato (`fn_check_fatture_con_plafond_consumato`).

### 4.2 Da chiudere nel censimento

* i verbi DEFINER che scrivono `vendite.fatture`, `vendite.registri_fatturazione_progressivi` e il registro del
  plafond (D-9, D-10): ognuno spegne la GUC;
* i lettori di «inviata» (D-2), e la mail della fattura (D-2);
* ⚠️ superato il 2026-12-22 (il lotto torna in bozza come con «riporta in lavorazione», D-8): che cosa scrive, per
  ognuno dei tre assi del lotto, il ritorno a EMESSA;
* se il verbo chiama `fn_riporta_lotto_a_draft` o ne condivide il nucleo, e che cosa quel verbo oggi rifiuta su un
  lotto DEFINITIVA o INVIATA (D-6, D-8);
* la sede della traccia della liberazione, che sopravvive alla fattura (D-6);
* se, dopo la spezzatura delle righe, qualcuno ricalcola riepiloghi IVA e rate (S-2: nel servizio del consumo non
  c'è);
* il ricalcolo dei fondi per la fattura che riceve un riporto, quando la si rigenera (D-11);
* ⚠️ superato il 2026-12-22 (la colonna `rollback` non serve, D-6): il primo task da scrivere nella colonna
  `rollback` dello step DEFINITIVA;
* se qualcosa nel database rifiuta un titolo di plafond sopra il tetto mentre il lotto liberato è in bozza (S-3);
* le guide della testata ancora senza esito.

### 4.3 Esito del censimento (2026-12-23, catalogo di dbdev e backend in sola lettura)

Fatti di **struttura**: corpi delle funzioni, trigger, vincoli, registri. Tre punti toccano decisioni prese e
chiedevano una scelta di Tid: C-1, C-2 e C-3, decise il 2026-12-23.

**Punti che toccano decisioni prese**

* ✅ **C-1 — La fattura col PDF non si cancella** (tocca D-6 riscritta e S-4). Il PDF è un
  `documenti.documenti_generati` con sorgente FATTURA e `sorgente_id` = la fattura (lo scrive
  `stampa_coda_drainer_service`). Il registro delle sorgenti monta `documenti.documenti_generati` con azione
  `BLOCCA` (`script.fn_sorgente_guard_montaggi`): il trigger `trg_vendite_fatture_a10_sorgente_in_uscita_dlt`
  rifiuta la `DELETE` della fattura con `E_SORG_ORIGINE_REFERENZIATA`. Il PDF non si cancella
  (`trg_documenti_generati_a03_block_delete_dlt`) e non cambia sorgente
  (`trgfn_documenti_generati_protect_snapshot`). Lo step DEFINITIVA stampa: ogni fattura di un lotto che l'ha
  chiuso ha il suo PDF. Così «la fattura liberata si cancella e rinasce» si ferma al punto 4 di D-6. «Riporta in
  lavorazione» oggi non incontra il caso, perché prima di DEFINITIVA non si stampa. Le strade:
    * **la testata resta, si svuota e si riusa**: il verbo toglie numero, plafond, SDI, righe e satelliti, ma non
      cancella la riga di `vendite.fatture`. `vendite.fn_get_or_create_fattura_header` cerca già nel lotto una
      testata con la stessa chiave (cliente, tipo, natura, registro, serie, pagamento) prima di crearne una: la
      rigenerazione la ritrova e la riempie. Il PDF superato (S-4) resta legato alla sua fattura. Da regolare: la
      testata che la correzione non ritrova più (il cliente tolto dal lotto), che resta vuota col suo PDF;
    * **un'eccezione al `BLOCCA`** per il documento generato superato: la fattura si cancella e il PDF resta a
      puntare un id che non esiste più. Tocca [sorgente-polimorfa](../../guide/sorgente-polimorfa.md) e il guard
      dei padri esistenti;
    * **cancellare il PDF**: è la revoca che S-4 ha escluso.

  **Decisa (Tid, 2026-12-23): la testata resta, si svuota e si riusa.** ⚠️ Corregge D-6 riscritta: la fattura
  liberata **non si cancella**. Il verbo le toglie numero, plafond, tentativo SDI, righe e satelliti, e lascia la
  riga di `vendite.fatture` nel lotto; la rigenerazione la ritrova per chiave e la riempie. Il PDF superato resta
  legato alla sua fattura. La pulizia comune (`fn_cleanup_fatture_by_ids`) oggi cancella anche la testata: il
  nucleo condiviso va diviso in «svuota» e «cancella». Da fissare nel giro: la testata che la rigenerazione non
  ritrova più, che resta vuota col suo PDF.
* ✅ **C-2 — I fondi di una fattura DEFINITIVA non si resettano** (tocca D-6 e D-11). La pulizia chiama
  `vendite.fn_reset_fondi_fattura`, che chiede a `vendite.fn_check_fondo_cancellabile`: se la fattura che ha
  ricevuto il fondo è in uno stato `congela_fiscale` (DEFINITIVA e INVIATA lo sono) risponde `FIGLIA_CONGELATA`, il
  fondo resta e nel diario va un avviso. Poi la `DELETE` della fattura urta le FK dei fondi
  (`fatture_fondi_fattura`, `fatture_fondi_fattura_source`, senza `ON DELETE`). Il verbo deve portare la fattura
  fuori dallo stato congelato **prima** della pulizia, e D-8 dice «nessuna riga nuova per la fattura» nella
  matrice. Si lega a C-1: se la testata resta, il suo stato deve comunque tornare in bozza.
  **Decisa (Tid, 2026-12-23): la fattura liberata torna in bozza col suo lotto.** ⚠️ Corregge D-8 riscritta: nella
  matrice entrano anche per la **fattura** (`solo_fattura`) DEFINITIVA → DRAFT e INVIATA → DRAFT, con l'azione
  della procedura (S-8), usabili solo dal verbo. Il verbo porta la fattura in bozza **prima** della pulizia, così
  i fondi si resettano con la regola di oggi.
* ✅ **C-3 — La traccia della liberazione scade** (tocca D-6). Le sedi sul lotto esistono: `vendite.event_log`
  (entità LOTTO, sola aggiunta, la usa già `fn_riporta_lotto_a_draft` con `LOTTO_RIAPERTO`) e
  `vendite.fatturazione_lotti_log`. Tutte e due hanno la pulizia a 750 giorni (`dbops.fn_cleanup_at_regola`), come
  `vendite.fatture_log`. I numeri liberati di un registro fiscale sono un fatto da tenere più di due anni.
  **Decisa (Tid, 2026-12-23): una tabella sua, senza scadenza.** Sola aggiunta: registro, anno, serie, numeri
  liberati, lotto, fattura, quando, chi, perché, e i movimenti di plafond cancellati. Nome e colonne nel giro.

**Punti chiusi**

* **Verbi DEFINER e porte** (D-9, D-10). Le funzioni che scrivono direttamente `vendite.fatture`,
  `vendite.registri_fatturazione_progressivi` e `anagrafiche.soggetti_titoli_iva_movimenti` sono tutte INVOKER.
  `vendite.fn_riporta_lotto_a_draft` è DEFINER e in testa spegne le sue GUC
  (`zeroerp.maintenance_reset_lotto_draft`, `zeroerp.allow_contabile_riga_delete_override`): è la forma che il
  verbo nuovo ripete per le porte nuove. Il contatore ha già la sua GUC, `zeroerp.maintenance_progressivi`, letta
  da `trgfn_registri_fatturazione_progressivi_guard_non_arretra`. Il registro del plafond non ha porte: il suo
  trigger «solo aggiunte» (`script.trgfn_prevent_modification_generic`) rifiuta sempre, e la porta di D-10 è da
  costruire.
* **«Riporta in lavorazione» e il nucleo comune** (D-6, D-8). `fn_riporta_lotto_a_draft` chiede il permesso dalla
  riga della matrice (`vendite.fn_guard_passaggio_lotto`), poi `script.fn_check_lotto_riportabile_a_draft`, che su
  un lotto DEFINITIVA o INVIATA rifiuta per quattro motivi: stato non pre-fiscale, fatture oltre il pre-fiscale,
  fatture numerate, plafond consumato. Anche `fn_cleanup_fatture_by_ids` rifiuta da sé le rettifiche e il plafond
  consumato. Il verbo nuovo quindi **non può chiamare** `fn_riporta_lotto_a_draft`: ne condivide il nucleo, cioè la
  pulizia, l'annullo dei task-run, il cambio di stato, la riapertura e l'evento, dopo aver tolto numero e plafond.
  La rettifica **dentro** l'insieme liberato (la nota e la sua fattura liberate insieme) la pulizia la ammette già;
  quella da fuori blocca, ed è giusto.
* **Il plafond sopra il tetto** (S-3). Nessun trigger rifiuta un titolo sopra il tetto: l'accumulatore
  (`trgfn_soggetti_titoli_iva_movimenti_accumulatore`) gestisce già la `DELETE` e rifiuta solo la somma
  **negativa** (`E_TITOLO_IVA_UTILIZZATO_NEGATIVO`). Il consumo legge un residuo negativo come capienza zero
  (`fn_consuma_plafond_titolo_iva_righe`): finché il titolo è sopra, le fatture nuove non consumano. Conseguenza
  per il verbo: l'accumulatore gira riga per riga, quindi le restituzioni si cancellano **prima** dei consumi,
  altrimenti la somma passa da un valore negativo. `fn_annulla_movimento_titolo_iva` (il contro-movimento) esiste
  solo per la FORZATURA e non serve qui: un movimento che resta tiene la FK alla fattura.
* **I lettori di «inviata»** (D-2). Nel database nessuna vista legge `vendite.fatture_sdi`, e nessuna funzione ne
  legge lo stato: la scrive solo `fn_prepare_sdi_payload`. `fn_sync_lotto_fatture_stato` legge lo stato INVIATA del
  **documento**, non il tentativo. La regola di D-2 e S-6 nasce quindi in un posto solo, un predicato nuovo.
  `script.fn_check_invia_email_documento` ha due motivi (azienda non scelta, documento senza file): quello di D-2
  e quello del PDF superato (S-4) sono nuovi.
* **Il ricalcolo dopo la spezzatura** (S-2). Il consumo cambia `iva_id` e quantità delle righe con una `UPDATE`
  diretta (`aggiorna_capofila_plafond`). Dopo non ricalcola nessuno: `vendite.fatture_righe` non ha trigger di
  ricalcolo, e riepiloghi IVA, totali e rate si rifanno solo nello step EMESSA. `fn_assign_numero_fattura` non
  ricalcola: verifica che i totali tornino. È un fatto del consumo di oggi, non di questo brief: va al team
  BE/FE come domanda, perché il lotto rigenerato ci ripassa.
* **Le guide**. [sorgente-polimorfa](../../guide/sorgente-polimorfa.md): **coinvolta** da C-1 (la regola `BLOCCA`),
  contraddetta solo se Tid sceglie l'eccezione. [modello-documento-di-vendita](../../guide/modello-documento-di-vendita.md):
  **contraddetta** dove dice che una fattura numerata si storna con la nota di credito, come la guida
  fatturazione; si aggiorna nel giro. [gestione-dei-pagamenti](../../guide/gestione-dei-pagamenti.md): **coinvolta**
  da C-2 («non cade il fondo di una fattura già definitiva»). [automazione-db](../../guide/automazione-db.md):
  coerente, e dice che `vendite.event_log` è storia in sola aggiunta (C-3).
  [integrazione-ai](../../guide/integrazione-ai.md),
  [architettura-permessi-e-autorizzazioni](../../guide/architettura-permessi-e-autorizzazioni.md),
  [gestione-pratiche](../../guide/gestione-pratiche.md), [righe-del-documento](../../guide/righe-del-documento.md),
  [uso-di-obsoleto](../../guide/uso-di-obsoleto.md) e
  [pgtap-come-si-scrive-un-test](../../guide/pgtap-come-si-scrive-un-test.md): cercate per parola (numero fiscale,
  DEFINITIVA, riporta in lavorazione, plafond), nessun punto tocca la procedura. Coerenti in prima lettura.

**Non chiuso**

* il ricalcolo dei fondi per la fattura che riceve un riporto, quando la si rigenera (D-11): dipende da C-1 e C-2;
* se il guard dei satelliti congelati (`trgfn_fattura_satellite_guard_congelamento`) lascia cancellare le righe di
  una fattura DEFINITIVA dalla porta della pulizia: da leggere quando C-2 è decisa.

## 5. Il giro

* [x] D-1 … D-9 decise da Tid (2026-12-22, dopo l'analisi critica)
* [x] Verifica dell'analisi: D-6 e D-8 riscritte, D-12 e D-13 decise, D-4 corretta (Tid, 2026-12-22)
* [x] D-10 (cancellazione del consumo di plafond) e D-11 (il fondo blocca solo verso una fattura numerata) confermate da Tid (2026-12-22)
* [x] Le risposte fiscali decise da Tid (D-4): scartata con stesso numero e data, numero mai trasmesso riusabile, la data la cambia solo l'operatore dentro l'intervallo che il programma propone, fuori termine si avvisa (2026-12-23)
* [ ] Le stesse, confermate dal commercialista: non ferma il giro
* [ ] Le righe del ponte che violano l'unicità su `fattura_id`, sistemate con delle query (D-8)
* [x] S-1, S-2 e S-5 decise da Tid: il lotto liberato torna in bozza e si rigenera, «liberabile» si decide sul numero; D-6 e D-8 riscritte (2026-12-22)
* [x] S-4, S-6 e S-7 decise da Tid: il PDF resta e si marca superato, lo stato SDI «in invio», la strada A è il secondo giro (2026-12-23)
* [x] S-3 e S-8 decise da Tid: si cancellano tutti i movimenti di plafond e si avvisa, la procedura ha un permesso suo (2026-12-23)
* [x] Censimento (§4.2): esito nel §4.3, con tre punti per Tid, C-1, C-2 e C-3 (2026-12-23)
* [x] C-1, C-2 e C-3 decise da Tid: la testata resta e si riusa, la fattura torna in bozza col lotto, la traccia ha una tabella sua (2026-12-23)
* [x] D-12 riscritta: i legami della fattura a parte dalla lineage, mappa completa con «come si disfa» e coi pezzi (Tid, 2026-12-23)
* [x] La forma di D-12 confermata da Tid: vocabolario dei tipi come tabella di configurazione, funzione, presidio (2026-12-23)
* [x] Primo pezzo: i legami della fattura (D-12), col ritiro dei due controlli separati (chiuso il 2026-12-23;
  l'ultima voce, pagine, guida e richiesta, non è committata). Via di Tid il 2026-12-23,
  range dei changeSet da `20261223-31` (occupati `-31` … `-40`, gli scheletri avanzati si tolgono a giro chiuso):
  * [x] `20261223-31`, la tabella `vendite.tipi_legami_fattura`: famiglia, sede (tabella, colonna, tramite), passo
    che crea, chi disfa (FATTURA, PULIZIA, RECUPERO, NESSUNO), come si disfa. Scritta e provata sullo scratch
    (2026-12-23)
  * [x] `20261223-32`, il seed di catalogo, 40 tipi (`80_data/sql/vendite/tipi_legami_fattura.csv`). Provato sullo
    scratch col contenuto del CSV: ogni FK verso la fattura e verso i suoi satelliti (righe, rate, tentativo SDI,
    atto di fondo, atti) ha il suo tipo, e ogni sede è viva. Il caricatore di Liquibase non è provato: lo prova
    l'apply (2026-12-23)
  * [x] Tid ha riletto la mappa: «per il resto va bene» (2026-12-23).
    * [x] il tipo CONSUMO (Tid, 2026-12-23): **la parte dei consumi non è ancora sviluppata**, per questo nessun
      verbo scrive `vendite.attivita_consumi.fattura_id`. Il tipo resta nell'elenco (il vincolo esiste, e il
      presidio vuole un tipo per ogni vincolo), con `chi_disfa` NESSUNO: una riga che ci fosse ferma. La frase lo
      dice, e **si riscrive quando i consumi vengono costruiti**: chi li costruisce decide chi stacca il legame
  * [x] la porta della tabella per `zeroerp_app`, sola lettura, nelle tre sedi: forward `90_end/20261223-33`,
    voce in `v_tabelle_sola_lettura_app` del loop `20260205-41`, blocco in `scripts/sql/provision_zeroerp.sql`.
    Provata sullo scratch insieme alla tabella; il pgTAP di postura sta col presidio (2026-12-23)
  * [x] la funzione dei legami per un gruppo di fatture: `vendite.fn_fatture_legami(bigint[])`, `20261223-34`
    (2026-12-23). Un ramo per tipo, `BEGIN ATOMIC`, `SECURITY INVOKER`. Per ogni legame: tipo, famiglia, sede,
    record, satellite per cui passa, fattura dall'altra parte, se quella è nel gruppo, chi lo disfa e due
    risposte: `ferma_pulizia` (ferma «riporta in lavorazione» e gli altri verbi d'uscita ordinari) e
    `ferma_recupero` (ferma anche la procedura). Provata sullo scratch, non applicata.
    * ✅ **Un valore in più nella mappa** (confermato da Tid, 2026-12-23): `chi_disfa` = `CONTROPARTE`, per i tre legami che
      disfa la fattura dall'altra parte (`NOTA_CREDITO_RIGA`, `FONDO_ATTO_DATO`, `FONDO_RIFERIMENTO`): se quella
      fattura è nel gruppo non fermano, se è fuori fermano. Prima erano `NESSUNO` e la regola del gruppo stava
      solo nella frase. Il riporto resta `NESSUNO`: la pulizia non lo toglie nemmeno con le due fatture insieme.
    * ✅ **Lo stato c'è** (Tid, 2026-12-23: «metti lo stato»): `stato` è lo stato del record della sede, dove ne
      ha uno (codice interno o colonna di stato, come testo; per NUMERO e ARROTONDAMENTO lo stato fiscale della
      fattura); `controparte_stato` è lo stato fiscale della fattura dall'altra parte.
    * ✅ **Una riga della mappa corretta dal confronto col catalogo** (confermata da Tid, 2026-12-23):
      `CODA_STAMPA` da `RECUPERO` a `FATTURA`.
      La sua chiave esterna è in cascata, e la regola «ciò che ferma non va via in cascata» la smentiva. Era già
      la decisione del test vecchio (CASCADE_DB). Nella procedura la toglie comunque la procedura: lo dice la frase.
    * **È la regola del tipo, non il giudizio sul record**: `vendite.fn_check_fondo_cancellabile` resta dov'è.
    * L'atto di fondo si legge dalla fattura che lo **riceve**; per chi lo dà è `FONDO_ATTO_DATO`.
  * [x] il pgTAP `db/pgtap/vendite/test-tipi-legami-fattura-v1.sql`, 14 test (2026-12-23): ogni FK ha il suo
    tipo, ogni sede è viva, ogni tipo ha il suo ramo nella funzione (da `pg_depend` e dal codice), la porta, la
    forma della funzione, e il caso della nota di credito dentro e fuori dal gruppo. Sullo scratch, **da
    proprietario**: 13 verdi; il 6 (rifiuto delle scritture dell'app) è rosso per costruzione da proprietario.
    ✅ Applicato da Tid su dbdev (`-31 … -34`) e lanciato: verde, anche come applicazione (2026-12-23).
  * [x] **Doppione sistemato** (Tid, 2026-12-23): `db/pgtap/vendite/test-cleanup-fattura-copertura-figlie-v1.sql`
    teneva **a mano** due inventari delle figlie della fattura e delle righe (GESTITA, CASCADE_DB, BLOCCO_VOLUTO,
    SCOPERTA_NOTA), la stessa informazione di `chi_disfa`. Riscritto: legge il vocabolario, 8 test al posto di
    11. «Ogni figlia è classificata» sta ora nel test dei legami (1 e 2), che copre anche le figlie dei
    satelliti, prima debito dichiarato. Restano qui: PULIZIA = nominata nella pulizia (anche col nome del padre
    di una partizione); FATTURA = chiave in cascata; ciò che ferma non va in cascata né si azzera; CONSUMO ancora
    vuoto; i due guard; «nominata prima»; il muro. Sullo scratch, da proprietario (è il suo runner): 8 verdi.
    ✅ Verde su dbdev dopo l'apply (Tid, 2026-12-23).
  * [x] il controllo del lotto, il controllo della fattura singola e la pulizia leggono i legami; i due controlli
    vecchi si ritirano. Scritto e provato sullo scratch (2026-12-23), `20261223-35 … -40`.
    ✅ **Applicato da Tid su dbdev, verifica critica fatta, pgTAP verdi, doc rigenerata, committato** (2026-12-23):
    * `-35` `vendite.fn_fatture_legami`: il tipo esce dal ramo. Con `EXPLAIN` su dbdev il filtro per tipo non
      scendeva nell'unione e il piano leggeva tutti e quaranta i rami; ora legge solo quelli chiesti (sei);
    * `-36` nasce `script.fn_check_fatture_legami_fermano_pulizia(bigint[])`: i due motivi di prima, campo per
      campo e nello stesso ordine (`E_FATTURE_RIGHE_RETTIFICATE`, `E_FATTURE_PLAFOND_CONSUMATO`), letti dai legami.
      ⚠️ **Corretto dalla verifica** (2026-12-23): il filtro `ferma_pulizia` valeva solo per le rettifiche, e il
      plafond fermava per elenco di tipi scritto nella check. Ora sta nel `WHERE` e vale per tutti e due: chi
      ferma lo dice `chi_disfa` del vocabolario. Stesso esito di prima, perché `PLAFOND` e `PLAFOND_RIGA` sono
      `RECUPERO`. Il piano legge ancora i soli sei rami (provato sullo scratch con `EXPLAIN`);
    * `-37`, `-38`, `-39`: i chiamanti. ⚠️ **Sono tre, non due**: oltre a `script.fn_check_lotto_fatture_demolibili`
      e a `vendite.fn_cleanup_fatture_by_ids` c'è `script.fn_check_fattura_eliminabile_da_lotto` (censito su
      dbdev da `pg_depend`, corpi, viste e commenti). I corpi di partenza sono verificati uguali al vivo;
    * `-40` ritira `script.fn_check_fatture_con_rettifiche` e `script.fn_check_fatture_con_plafond_consumato`;
    * pgTAP portati alla sede nuova: `test-reset-fattura-plafond-consumato-v1`, `test-elimina-fattura-da-lotto-v1`,
      `test-riporta-lotto-a-draft-v1` (un commento), `script/test-rubinetto-primo-motivo-v1`, e il test 6 di
      `test-cleanup-fattura-copertura-figlie-v1`; le due descrizioni in `codici_errore.csv`;
    * **che cosa cambia per chi chiama**: niente nei codici, nelle frasi e nei motivi. Nella pulizia il guard è
      uno: nel contesto dell'errore `detail` dice «Legami che fermano la pulizia: pulizia rifiutata» e `motivi`
      porta tutti e due i motivi quando ci sono entrambi (prima uno per volta);
    * ✅ **Due test in più** (verifica, 2026-12-23): `test-tipi-legami-fattura-v1` passa da 14 a 16. Il 15 e il 16
      chiedono alla **check** la nota di credito fuori e dentro il gruppo: fuori dà `E_FATTURE_RIGHE_RETTIFICATE`
      con una riga, dentro dà `[]`. Prima la regola del gruppo era provata solo sulla funzione dei legami, e
      nessun test costruiva fattura e nota insieme davanti alla check. Provato: tolto `ferma_pulizia` dalla
      check, il 16 diventa rosso. ⚠️ Il test ora chiede anche `-36`: si lancia dopo l'apply di `-35 … -40`;
    * sullo scratch, da proprietario: i sei test passano, coi due rossi di perimetro attesi da proprietario (il
      6 dei legami e il 9 del plafond: rifiuti dell'applicazione). ⚠️ Alcuni casi di `test-elimina-fattura` e
      `test-riporta-lotto` pescano dai dati: sullo scratch possono essere saltati. Li lancia Tid su dbdev.
    * ✅ **Decisa da Tid, strada B** (2026-12-23): **un motivo solo, generico**, per tutti gli altri legami che
      fermano. Un codice d'errore nuovo; il motivo porta l'elenco dei legami e, per ognuno, la frase
      `come_si_disfa` del vocabolario. Un tipo nuovo ha il suo messaggio con la sola riga nel vocabolario. I due
      motivi che esistono (`E_FATTURE_RIGHE_RETTIFICATE`, `E_FATTURE_PLAFOND_CONSUMATO`) restano con le loro frasi.
      Scartate: A, lasciare l'errore grezzo; C, un codice per legame (un secondo posto da tenere allineato al
      vocabolario). **Si fa come primo passo della procedura**, che deve comunque dire perché una fattura non si
      recupera: sta nella voce «La procedura», qui sotto. La domanda di partenza era: gli altri legami che fermano (incasso, distinta, riporto,
      tentativo SDI, PDF, atto di fondo dato a un'altra fattura) non hanno un motivo loro. Oggi li fermano lo
      stato, il numero o i controlli del loro dominio; dove non arrivano resta l'errore grezzo di chiave
      esterna. Dare loro un motivo vuol dire un codice e una frase nuovi (ricaduta BE/FE).
  * [x] doc auto-generata, guida, richiesta al team BE/FE per il pannello (2026-12-23). ✅ Scritte le tre pagine
    `manual/` che mancavano (`vendite/manual/tipi_legami_fattura.md`, `vendite/manual/fn_fatture_legami.md`,
    `script/manual/fn_check_fatture_legami_fermano_pulizia.md`): entrano nelle schede alla prossima
    rigenerazione della doc. ✅ Esito delle guide (`scripts/guide_coinvolte.py` sui sei oggetti): una guida,
    `guide/fatturazione.md`, **indietro e aggiornata**: in «Chi può uscire da un lotto, e la porta del reset»
    non diceva che cosa ferma un'uscita; ora c'è il paragrafo sui legami, col rimando alla scheda del
    vocabolario, e tre voci nel «Vedi anche». La guida dedicata ai legami resta fra le guide da fare. ✅ La
    richiesta al team è il §7. ✅ La doc auto-generata è rigenerata
    da Tid dopo l'apply (2026-12-23): sono nate le pagine di `vendite.tipi_legami_fattura`,
    `vendite.fn_fatture_legami` e `script.fn_check_fatture_legami_fermano_pulizia`, sparite quelle delle due check
    ritirate. Restano le tre pagine `manual/`, l'esito delle guide e la richiesta al team. Dalla verifica
    (2026-12-23), ciò che il ritiro di `-40` lascia indietro e che questo passo chiude:
    * ✅ pagine `manual/` **ritirate** (Tid, 2026-12-23): `script/manual/fn_check_fatture_con_rettifiche.md` e
      `script/manual/fn_check_fatture_con_plafond_consumato.md`, cancellate dal working tree prima dell'apply di
      `-40`. Le pagine auto-generate delle due funzioni e le voci dell'indice di `script` spariscono con la
      rigenerazione della doc, dopo l'apply;
    * ✅ pagine `manual/` che nominavano le due check ritirate, **riscritte sulla check dei legami** (Tid,
      2026-12-23): `script/manual/fn_check_lotto_fatture_demolibili.md`,
      `script/manual/fn_check_fattura_eliminabile_da_lotto.md`, `anagrafiche/manual/soggetti_titoli_iva_movimenti.md`.
      ⚠️ I loro «Vedi anche» puntano alla pagina auto-generata di `script.fn_check_fatture_legami_fermano_pulizia`,
      che nasce con la rigenerazione della doc dopo l'apply;
    * pagine `manual/` **che mancano**: `vendite.tipi_legami_fattura`, `vendite.fn_fatture_legami`,
      `script.fn_check_fatture_legami_fermano_pulizia`;
    * **al team BE**: rigenerare `backend/apps/core/services/error_policies_generated.py`
      (`genera_error_policies`). Le due descrizioni cambiate in `codici_errore.csv` entrano nei commenti del file
      generato, e `apps/core/tests/test_error_policies_divergenza_db.py` confronta il file col catalogo: resta
      rosso in CI finché il BE non rigenera. Nessun codice, classe o frase cambia;
    * [brief-db-revisione-script](brief-db-revisione-script.md), tabella dei building block del giro delle
      check: nomina ancora le due check ritirate come sede dei motivi delegati. La sede è
      `script.fn_check_fatture_legami_fermano_pulizia`. Quel brief è di un'altra sessione: lo allinea chi lo tiene.
* [ ] La procedura, in passi:
  * [x] **Il motivo generico dei legami che fermano la pulizia** (strada B; proposta approvata da Tid il
    2026-12-23, range da `20261223-61`). Scritto e provato sullo scratch. ✅ **Applicato da Tid su dbdev con
    `-63` della verifica, pgTAP verdi, doc rigenerata, committato** (2026-12-23):
    * `20261223-61`: `script.fn_check_fatture_legami_fermano_pulizia` dà un terzo motivo,
      `E_FATTURE_LEGAMI_FERMANO` (`reason` `LEGAMI_FERMANO`, `reason_key`
      `vendite.lotti.azione_reason.legami_fermano`): `dettaglio` quante fatture, `valori` quante fatture e i
      tipi di legame, e in più `legami`, un elemento per tipo con `tipo`, `descrizione`, `quanti`, `fatture`,
      `come_si_disfa`. Il corpo di partenza è verificato uguale al vivo. Nello stesso changeSet il COMMENT di
      `script.fn_check_lotto_fatture_demolibili`, che elenca i motivi (ora cinque); il suo corpo e quello della
      pulizia non cambiano, accodano la risposta com'è;
    * **che cosa entra nell'elenco** (Tid, 2026-12-23): tutto ciò che il vocabolario dà per «ferma la pulizia»,
      tranne i sei tipi dei primi due motivi. Nessun altro elenco a mano: su una fattura numerata nomina anche
      NUMERO, PDF e SDI, e il primo motivo sollevato resta quello sul numero;
    * `20261223-62`: `script.fn_check_fattura_eliminabile_da_lotto` mette al motivo nuovo la `reason_key` al
      singolare, `vendite.lotti.azione_reason.fattura_legami_fermano`, come fa per il plafond;
    * catalogo: una riga in `config/codici_errore.csv` (CONFLITTO_STATO) e una in `config/messaggi_errore.csv`
      (id 1745, due segnaposto). Le carica il loro mirror all'apply: il caricatore non è provato da qui;
    * pgTAP `vendite/test-tipi-legami-fattura-v1.sql`, da 16 a 21 test: l'incasso ferma anche con la nota nel
      gruppo; `legami` col «come si disfa» del vocabolario; l'ordine dopo le rettifiche; la chiave al singolare
      sulla porta della fattura; il motivo sollevato con la sua frase;
    * prova sullo scratch, da proprietario, col catalogo errori simulato: il test dei legami 20 verdi su 21 (il
      6 è il rifiuto dell'applicazione, rosso per costruzione da proprietario); gli altri trentuno pgTAP che
      toccano i controlli e i verbi d'uscita dal lotto senza differenze prima e dopo. ⚠️ Sullo scratch non ci
      sono dati: i casi che pescano fatture vere possono essere saltati;
    * **da lanciare su dbdev dopo l'apply**: `vendite/test-tipi-legami-fattura-v1`,
      `script/test-check-lotto-motivi-valori-v1`, `vendite/test-available-actions-lotto-v1`,
      `vendite/test-elimina-fattura-da-lotto-v1`, `vendite/test-riporta-lotto-a-draft-v1`,
      `vendite/test-reset-fattura-plafond-consumato-v1`, `vendite/test-fatturazione-reset-lotto-draft`,
      `script/test-rubinetto-primo-motivo-v1`. ⚠️ Da guardare lì: un test che asserisce l'elenco **esatto** dei
      motivi di un lotto con fatture numerate, incassate o col PDF riceve ora un motivo in più;
    * ⚠️ la seconda lettura dei legami chiede trentaquattro rami invece di sei: il piano si guarda con `EXPLAIN`
      su dbdev dopo l'apply (la misura può solo smentire);
    * pagine `manual/` delle tre check e guida della fatturazione allineate; richiesta al team: K-4 e K-1 del §7;
    * il motivo sulla regola `ferma_recupero` nasce col verbo della procedura, riusando lo stesso pezzo.
  * [ ] Il resto, **da qui si riparte** (ordine dei passi in testata; prossimo numero `20261223-64`): domanda, verbo, porte (D-3, D-9, D-10), le due righe nuove del lotto nella matrice (D-8), la pulizia che svuota le fatture senza cancellarle e porta lotto e fatture in bozza (D-6, C-1, C-2), la tabella della traccia (C-3), guard su `fatture_sdi` (D-13), lo stato SDI «in invio» (S-6), l'evento «superato» del PDF col suo motivo di blocco della mail (S-4), l'avviso del PDF scaricato nella domanda (S-6), l'avviso del titolo sopra il tetto (S-3), l'azione di permesso della procedura (S-8)
* [ ] Richiesta al team BE/FE: la mail dopo lo SDI, la lista della procedura, il rifiuto dell'invio SDI su una fattura senza numero, il pannello dei legami, lo stato «in invio» scritto e confermato prima della chiamata allo SDI (S-6)
* [ ] Guide aggiornate: fatturazione, numerazione §6.7, cruscotti-fatturazione §7.2, iva-risolutore-di-riga (D-10), e l'esito delle guide aggiunte in testata; documenti-e-stampe e gestione-mail per il PDF superato (S-4)
* [ ] Secondo giro, la strada A (S-7): analisi, poi il verbo; al team BE/FE la rigenerazione delle righe sul posto

## 6. Seconda analisi critica (2026-12-22)

Fatta sul catalogo di dbdev, sulle guide di fatturazione e, in sola lettura, sul backend. Sono fatti di
**struttura** (corpi delle funzioni, vincoli, seed della pipeline, testo delle guide), non conteggi. Ogni punto
chiede una scelta di Tid. Decise il 2026-12-22: S-1, S-2 e S-5. Decise il 2026-12-23: S-4, S-6 e S-7. Aperte:
nessuna (S-3 e S-8 decise il 2026-12-23).

### 6.1 Punti che toccano decisioni prese

* ✅ **S-1 — Il lotto numerato a metà non è coperto** (tocca D-8 e la tabella del §1). **Decisa** (Tid,
  2026-12-22): «liberabile» si decide sul numero, vedi la riscrittura di D-8. `numera_fatture` numera una
  fattura per volta, ognuna nella sua transazione (`_run_per_fattura_task`), e lo stato delle fatture si allinea a
  DEFINITIVA solo **dopo** i task dello step. Se lo step si ferma a metà (una nota di credito col padre senza
  numero, il cancello delle date), il lotto resta EMESSA con alcune fatture **numerate e ancora in EMESSA**. «Il
  rollback riporta indietro il contatore» vale per la singola fattura, non per lo step. Per quel lotto le righe
  nuove della matrice (DEFINITIVA → EMESSA, INVIATA → EMESSA) non servono: non c'è un passaggio di stato da fare,
  c'è solo il numero da togliere. «Riporta in lavorazione» lo rifiuta già (fatture numerate). È il caso in cui
  l'errore si scopre prima.
* ✅ **S-2 — Lo step DEFINITIVA riscrive le righe della fattura** (tocca D-6 e D-10). **Decisa** (Tid,
  2026-12-22): la fattura liberata si cancella e rinasce, il lotto torna in bozza, vedi D-6 e D-8. Scartata la
  strada di ricucire le righe nel verbo: la spezzatura è scritta nel backend, e il suo inverso nel database
  sarebbe una seconda copia della stessa logica. `consuma_plafond_lotto` non
  scrive solo il registro: mentre la fattura è ancora EMESSA cambia l'IVA delle righe e **spezza** quelle coperte
  in parte (due righe sorelle, `riga_capofila_id`). Quindi «tornando a EMESSA i prodotti di EMESSA restano validi»
  non è vero per una fattura con un titolo a plafond: le righe sono quelle di dopo il consumo. Cancellare il solo
  movimento (D-10) lascia le righe spezzate su un consumo che non c'è più, e alla rinumerazione il consumo rigira
  su righe già spezzate, con una capienza che nel frattempo può essere cambiata. Da censire: se dopo la
  spezzatura qualcuno ricalcola riepiloghi IVA e rate (nel servizio del consumo non l'ho trovato).
* ✅ **S-3 — D-10 cancella solo i movimenti FATTURA, ma la procedura libera anche le note di credito** (D-5). Il
  registro ha tre tipi: FATTURA, NOTA_CREDITO, FORZATURA (`chk_stiva_movimenti_tipo`). La nota liberata ha
  movimenti NOTA_CREDITO, la restituzione, che restano. E cancellare una restituzione non è simmetrico al
  cancellare un consumo: toglie capienza al titolo, che un'altra fattura può avere già usato.
  **Decisa (Tid, 2026-12-23): si cancella tutto e si avvisa, senza bloccare.** La procedura cancella tutti i
  movimenti di plafond delle fatture liberate, FATTURA e NOTA_CREDITO, senza casi speciali (D-10 allargata). Se
  dopo le cancellazioni un titolo resta sopra il tetto, la domanda lo riporta come **avviso**. La ragione: la nota
  di credito non sparisce, il lotto torna in bozza e la rigenera, e rinascendo restituisce di nuovo; lo sforamento
  dura il tempo della correzione. Diventa vero solo se la correzione riduce o elimina la nota, ed è un fatto reale
  che l'avviso fa vedere. Da censire: se qualcosa nel database rifiuta un titolo sopra il tetto mentre il lotto è
  in bozza (§4.2).
* ✅ **S-4 — «Si ritira il PDF» contraddice la guida delle stampe** (tocca D-6). [documenti-e-stampe](../../guide/documenti-e-stampe.md):
  «Un documento generato non si cancella e non cambia», lo rifiuta il database per il record, gli eventi e il
  file. Il PDF col numero vecchio o resta, marcato come superato, o è una quarta revoca da dichiarare (dopo il
  contatore, il guard del numero e il registro del plafond).
  **Decisa (Tid, 2026-12-23): il PDF resta e si marca superato.** Nessuna revoca. Il verbo scrive sul documento
  generato un evento nuovo, «superato»: il vocabolario degli eventi (`chk_documenti_generati_eventi_evento_tipo`,
  oggi GENERATO, SCARICATO, ALLEGATO_AGGIUNTO, RISTAMPA_FEDELE, INVIATO_EMAIL) prende una voce, e aggiungere un
  evento non tocca l'immutabilità del documento. Un PDF superato non si spedisce per mail:
  `script.fn_check_invia_email_documento` dà il suo motivo di blocco, che la lista delle stampe mostra sulla
  riga. Da fissare nel giro: il nome dell'evento, e come il documento superato si ritrova quando la fattura a cui
  puntava è stata cancellata (D-6).
* ✅ **S-5 — La sede nella colonna `rollback` della pipeline** (tocca D-6). **Chiusa** dalla decisione su S-2
  (2026-12-22): la colonna non serve, il lavoro lo fa il verbo. La guida fatturazione dice che le uscite
  dell'operatore **non** passano dal rollback della pipeline, sono verbi; l'ultimo task di rollback è stato
  ritirato il 2026-11-24 perché nessun percorso lo eseguiva. In più i task di rollback li esegue il backend, uno
  per volta: non stanno nella transazione unica sotto il lock del contatore che il §2.2 chiede al verbo. E i task
  dello step sono configurazione per utility e tipo documento: il verbo deve sapere disfare ciò che lo step ha
  fatto **per quel lotto**.

### 6.2 Punti che mancano

* ✅ **S-6 — La gara con lo SDI non si chiude coi lock** (D-13). Spedire è un effetto esterno: il backend manda il
  file e **poi** scrive INVIATA. In mezzo il verbo trova `DA_INVIARE`, lo cancella e libera il numero di una
  fattura già partita; il guard su `fatture_sdi` rifiuta la scrittura dopo, ma il file è allo SDI. Serve uno stato
  «in invio» scritto e confermato **prima** della chiamata, che conta come inviata (D-2). Oggi nessuno, né DB né
  backend, scrive INVIATA, CONSEGNATA o SCARTATA: l'invio non è costruito. Due conseguenze: ogni fattura numerata è
  «non inviata», e con la regola della mail di D-2 nessuna fattura si può spedire per mail finché l'invio non c'è.
  **Decisa (Tid, 2026-12-23), in tre parti.**
    * **Lo stato «in invio».** `config.stati_sdi` prende uno stato nuovo. Il backend lo scrive e lo conferma
      (commit) **prima** di chiamare lo SDI. La regola di D-2 diventa: è **inviata** la fattura con un tentativo
      in qualunque stato diverso da `DA_INVIARE`. Se la chiamata finisce in un errore incerto il tentativo resta
      «in invio» e la fattura non si libera: si sbaglia dal lato sicuro. Entra nella richiesta al team BE/FE.
    * **La mail: D-2 resta com'è.** La mail della fattura parte solo dopo lo SDI. Conseguenza dichiarata: finché
      l'invio allo SDI non è costruito nessuna fattura si spedisce per mail; per provare la mail in sviluppo lo
      stato SDI si scrive a mano.
    * **Il PDF scaricato è un avviso, non un blocco.** Lo scarico lascia già l'evento SCARICATO sul documento
      generato: la domanda della procedura lo riporta come avviso sulla fattura, e non la ferma.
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
* ✅ **S-8 — Chi può lanciare la procedura.** Il brief non lo dice. Per la guida del modello (§6) l'azione sta sulla
  riga della matrice, e una riga senza azione chiede solo il permesso sul documento. Per la regola «chi può farlo
  può anche disfarlo» sarebbe `numera_fatture_lotti`; per una procedura eccezionale che abbassa un contatore
  fiscale può volere un'azione sua.
  **Decisa (Tid, 2026-12-23): un permesso suo.** Nasce un'azione di processo solo per la procedura, che il seed
  non dà a nessun profilo: la assegna Tid. La chiede il **verbo** (`script.fn_guard_azione`), non solo la riga
  della matrice: il lotto fermo a metà passa dalla riga EMESSA → DRAFT, che porta già `numera_fatture_lotti`, e da
  lì la procedura si aprirebbe a chiunque numera. La stessa azione sta sulle due righe nuove del lotto (D-8). Il
  nome si fissa nel giro.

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

Il lato DB è applicato su dbdev e committato. Il percorso è censito in lettura sul backend e sul frontend
(2026-12-23): l'elenco è chiuso. **Cambia per primo il DB, ed è già cambiato**: il backend emette oggi gli stessi
codici e le stesse frasi di prima.

| # | Che cosa | File | Quando |
| --- | --- | --- | --- |
| K-1 | Rigenerare il file generato degli errori (`genera_error_policies`). Le descrizioni di `E_FATTURE_RIGHE_RETTIFICATE` e `E_FATTURE_PLAFOND_CONSUMATO` nel catalogo nominano la check nuova, e il file le porta nei commenti: `test_error_policies_divergenza_db.py` resta rosso finché non si rigenera. Nessun codice, classe o frase cambia | `backend/apps/core/services/error_policies_generated.py` (righe 1124 e 1126) | **subito**: sblocca la CI |
| K-2 | Niente da cambiare, solo da sapere. Nell'errore della pulizia il contesto `detail` è ora «Legami che fermano la pulizia: pulizia rifiutata» per tutti e due i motivi, e `motivi` li porta entrambi quando ci sono entrambi (prima uno per volta). Censito: nessun file del backend o del frontend confronta quel testo | — | — |
| K-4 | Due chiavi nuove nei locales, italiano e inglese, per il motivo generico dei legami (`20261223-61`, `-62`): `vendite.lotti.azione_reason.legami_fermano` (porte del lotto: «il lotto contiene fatture con legami che ne impediscono la pulizia…») e `vendite.lotti.azione_reason.fattura_legami_fermano` (la fattura singola). Il motivo porta `legami`, un elemento per tipo con `descrizione`, `quanti`, `fatture`, `come_si_disfa`: chi vuole può mostrarlo nel tooltip o nel dettaglio dell'errore, senza un elenco suo. Poi K-1 di nuovo: il codice `E_FATTURE_LEGAMI_FERMANO` entra nel file generato e, se serve, in `error_messages_fallback.py` | `frontend/src/locales/it.json`, `en.json`; `backend/apps/core/services/error_policies_generated.py`, `error_messages_fallback.py` | **prima o insieme** all'apply di `-61`: dopo la rigenerazione della doc `scripts/check_i18n_keys.py` è rosso finché le chiavi mancano |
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

**Che cosa arriva dopo, e non è di questo passaggio**: il motivo generico per gli altri legami che fermano (strada
B, un codice nuovo) nasce col primo passo della procedura; la sua riga entra nella richiesta della procedura (§5),
insieme alla mail dopo lo SDI, alla lista della procedura, al rifiuto dell'invio SDI senza numero e allo stato «in
invio».
