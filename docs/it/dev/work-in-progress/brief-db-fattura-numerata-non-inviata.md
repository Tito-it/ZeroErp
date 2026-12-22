# Brief DB — La fattura numerata e non ancora inviata

## ⏭️ Chi riparte — aggiornato al 2026-12-22, dopo l'analisi critica

**Riparte: la sessione DB**, col censimento del §4: le decisioni D-1 … D-9 sono prese (Tid, 2026-12-22, dopo
l'analisi critica). **Aperto, lo sviluppo non è iniziato.**

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | sessione DB | Censimento: la matrice degli stati della fattura e del lotto, i satelliti (D-6), i lettori di «inviata» e chi spedisce allo SDI (D-2, §2.2), la mail della fattura (D-2), i verbi DEFINER sulle due tabelle con la porta (D-9), le guide senza esito | §4 | — |
| 2 | Tid | La prassi dello scarto SDI e la data delle fatture rinumerate, col commercialista; se e dove scrivere la guida dello SDI | §3 | — |
| 3 | sessione DB | Il giro, dal piano a spunta, con la richiesta al team BE/FE (la mail della fattura dopo lo SDI, la lista della procedura) | §5 | 1 |

**Decisioni aperte di Tid:** nessuna del §3: D-1 … D-9 decise il 2026-12-22, dopo l'analisi critica (D-8 e D-9 sono
nate lì). Restano la conferma del commercialista e la guida dello SDI (passo 2). **Da committare.**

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

## 1. Il problema

La fattura riceve il numero entrando in DEFINITIVA, e va allo SDI nello step dopo, INVIATA. Un errore trovato in
mezzo oggi si ripara solo con la nota di credito e una fattura nuova, come se la fattura fosse già uscita. Il
contatore non aiuta: dal 2026-12-22 la tabella non lo lascia abbassare (guard di monotonia, DELETE_BLOCK,
LOCK_COLUMNS), e un numero tolto a mano in mezzo alla sequenza lascerebbe un buco o un doppio.

Quasi sempre l'errore sta nel **contenuto** (righe, IVA, rate, cliente) e non nel numero.

| Quando | Rimedio | Il contatore |
| --- | --- | --- |
| L'errore avviene **durante** la numerazione | rollback: il motore è transazionale | torna indietro da solo, senza buchi |
| La fattura è **numerata (DEFINITIVA)** e non ancora inviata | strada A (§2.1) o procedura di recupero (§2.2) | fermo con la A; scende con la procedura |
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
  * **La data delle fatture rinumerate**: nessuna regola speciale, la dà la numerazione normale. Allo SDI non sono
    mai arrivate (D-2); da confermare col commercialista, insieme allo scarto.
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
* ✅ **D-9 — Il numero della fattura si toglie da una porta sola** (Tid, 2026-12-22, decisione nuova dall'analisi
  critica).
  * **Revoca dichiarata**: `trgfn_fatture_guard_numero_fiscale` dice «Nessuna GUC di bypass». La regola si revoca
    il 2026-12-22 per la sola procedura di recupero.
  * **La porta**: «GUC transazionale + proprietario», la stessa di D-3. La accende il verbo di recupero e vale solo
    nella sua transazione. Un pass, due porte: il guard del numero fiscale e il guard di monotonia del contatore.
  * **Che cosa lascia fare**: solo `numero` → NULL. Restano vietati, anche col pass, la DELETE, il cambio a un
    altro numero e il cambio di registro, anno o serie. I due fratelli (`trgfn_fatture_guard_data_numerata`,
    `trgfn_fatture_numerata_non_annulabile`) si censiscono nel §4: si allineano alla stessa porta o non servono.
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

## 5. Il giro

* [x] D-1 … D-9 decise da Tid (2026-12-22, dopo l'analisi critica)
* [ ] La prassi dello scarto SDI e la data delle fatture rinumerate (D-4) confermate col commercialista
* [ ] Censimento (§4)
* [ ] Guide aggiornate: fatturazione, numerazione §6.7, cruscotti-fatturazione §7.2, e l'esito delle guide aggiunte in testata
