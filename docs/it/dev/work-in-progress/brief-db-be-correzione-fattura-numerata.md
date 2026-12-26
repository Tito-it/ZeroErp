# Brief DB + BE — Correggere la fattura numerata tenendo numero e data (la «strada A»)

## ⏭️ Chi riparte — aggiornato al 2026-12-26, col lato BE/FE scritto

**Riparte: la sessione DB**, con le due richieste di classe A: la correzione può prendersi il fondo di una fattura successiva
(§7.12), e una stampa in corso all'apertura non resta segnata superata (§7.13).
⛔ Finché non è chiusa, l'azione `correggi_fattura_numerata` non va data a nessun profilo. Il lato BE/FE è scritto, provato
sul database vero e committato (2026-12-26); è da collaudare a video.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | ✅ l'analisi e V-1 … V-7 (2026-12-26) | §6.3, §7.6 | — |
| 2 | sessione DB | ✅ changeSet, pgTAP e guide scritti (2026-12-26) | §7.5, §7.7 | — |
| 3 | sessione DB, sessione nuova | ✅ la revisione con `/verifica-db` (2026-12-26) | §7.10 | — |
| 4 | Tid | ✅ il migrate, la doc rigenerata, i pgTAP verdi (2026-12-26) | §7.8 | — |
| 5 | team BE/FE | ✅ la rigenerazione di una fattura sola, le rotte, le azioni nel drawer, il censimento dei lettori, le chiavi i18n (2026-12-26) | §7.12 | — |
| 6 | sessione DB | dopo il giro delle 03:03, controllare che non siano nati utenti `pgtap_…` | §5 | la notte |
| 7 | sessione DB, poi BE/FE | il conto delle fatture uscite vuote in `vendite.fn_escludi_documento_da_giro` | §5 | — |
| 8 | Tid | il gesto «Recupera numeri» anche dalle righe dei lotti? | §4 | — |
| 9 | Tid | le risposte fiscali da far confermare al commercialista | §4 | — |
| 10 | sessione DB | **classe A**: un fondo di una fattura successiva non si applica a quella in correzione | §7.12 | — |
| 10b | sessione DB | **classe A**: una stampa in corso ferma l'apertura, e una iniziata prima della correzione non si salva | §7.13 | — |
| 10d | team BE/FE | l'ora d'inizio della stampa, la frase del motivo nuovo, il rifiuto nella coda | §7.13 | 10b |
| 10c | team BE/FE | ✅ la revisione con `/verifica` (2026-12-26) | §7.13 | — |
| 11 | Tid | il collaudo a video, poi l'azione a un profilo | §7.12 | 10, 10b, 10d |

**Decisioni aperte di Tid:** le righe 8 e 9; senza fretta le due guide del §4.
**Committato** su `dev/db-tid` il 2026-12-26, su richiesta di Tid: changeSet, pgTAP, guide e doc rigenerata.

> **Chi scrive:** sessione BE/FE (`dev/backend-tid`), 2026-12-25, alla chiusura del brief del recupero.
> **Brief vicini verificati:** quello del recupero, archiviato, da cui nasce;
> [brief-db-progressivo-numerico-sui-documenti](../work-done/2026/brief-db-progressivo-numerico-sui-documenti.md) lavora sul
> progressivo dei documenti e dichiara la fattura fuori dal suo perimetro.
> **Guide verificate** (2026-12-26, `scripts/guide_coinvolte.py`), quelle che descrivono il comportamento toccato:
> [gestione-commesse](../../guide/gestione-commesse.md), «Casi limite», e
> [fatturazione](../../guide/fatturazione.md), «Quando il documento si congela» e «Non si numera un documento
> incoerente», erano **contraddette**: dicevano che dopo la numerazione si corregge solo con una nota. Il cambio era
> deciso (D-1, Tid, 2026-12-22), e sono riscritte. **Indietro**, e aggiornate:
> [documenti-e-stampe](../../guide/documenti-e-stampe.md) (anche la correzione segna superata una stampa),
> [iva-risolutore-di-riga](../../guide/iva-risolutore-di-riga.md) (la seconda eccezione al registro del plafond),
> [modello-documento-di-vendita](../../guide/modello-documento-di-vendita.md) §7, la guida dei permessi, quella delle
> automazioni e quella dell'audit. **Coerenti**: [termini-di-pagamento](../../guide/termini-di-pagamento.md) (il piano non
> si rifà su una rata incassata, ed è V-3) e [righe-del-documento](../../guide/righe-del-documento.md) (le note di testata
> sono dell'operatore, quelle di riga della generazione), [numerazione-documenti-e-codici](../../guide/numerazione-documenti-e-codici.md)
> (il recupero resta la sola strada che libera un numero: la correzione lo tiene). Letta solo nell'indice:
> gestione-dei-pagamenti.

## 1. Il problema

> ⚠️ I casi sono tre, non due: §6.1, punto 1.

Una fattura numerata e non inviata oggi si ripara col **recupero dei numeri**, che libera la coda del contatore. In due
casi non basta, perché il numero va tenuto:

* la fattura sbagliata sta **sotto** una già inviata;
* la fattura è stata **scartata dallo SDI**: si rimanda corretta con lo stesso numero e la stessa data.

## 2. Che cosa è già deciso

* **D-1 (Tid, 2026-12-22): si corregge rigenerando dalle sorgenti.** La fattura è una proiezione delle attività
  fatturabili: si corregge la sorgente, e il sistema rigenera righe, riepiloghi IVA e scadenze **tenendo la testata**,
  con numero, data e registro.
* **S-7 (Tid, 2026-12-23), tre regole:**
  * la correzione che cambia la **testata** (cliente, registro, la fattura che diventa nota di credito) si rifiuta: lì
    servono nota di credito e fattura nuova;
  * il **plafond** della fattura si cancella e si riconsuma. Per la scartata la ragione va confermata dal commercialista;
  * la **rigenerazione delle righe** è del backend.

Il testo intero è nel brief del recupero, §3 e §6.2.

## 3. Che cosa va fissato nell'analisi

> ⚠️ Verificato il 2026-12-26: le correzioni sono nel §6.1, i punti che mancavano nel §6.2.

* **Lo stato** in cui avviene la rigenerazione: restando in DEFINITIVA o tornando a EMESSA.
* **La rigenerazione sul posto**: oggi passa dal reset del lotto, che cancella e ricrea le fatture, e una numerata non si
  cancella (`E_FATTURA_NUMERATA_NON_CANCELLABILE`). Va attraversato anche il congelamento dei satelliti
  (`trgfn_fattura_satellite_guard_congelamento`).
* **Le righe col movimento di plafond**: la FK non ha `ON DELETE`, e D-10 ammette la cancellazione solo per le fatture
  liberate.
* **Lo scarto SDI**: la correzione apre un tentativo nuovo in `vendite.fatture_sdi`. Le regole per chi invia sono K-18,
  nel brief del recupero, §13.2 D.
* **I campi che non vengono dalle sorgenti**, da censire: sono l'unica eccezione possibile alla rigenerazione.

## 4. Decisioni aperte di Tid

* **Il gesto dalle righe dei lotti?** Oggi «Recupera numeri» parte dal contatore, nel drawer del registro, e da Tool
  fatturazione, tab «Recuperi di numeri». Un ingresso dal lotto DEFINITIVA sarebbe una schermata in più.
* **Le risposte fiscali** (D-4, brief del recupero, §3): le quattro di prassi aspettano la conferma del commercialista,
  senza fermare il lavoro.
* **La guida dello SDI** (T-4) e **la guida dei legami della fattura**: senza fretta (brief del recupero, §5.1).

## 5. Residui del recupero dei numeri

* **Gli utenti `pgtap_…`** [DB]: dopo la pulizia del 2026-12-25 sono zero. Se ne nascono dopo il giro delle 03:03, li
  crea anche qualcos'altro oltre alla causa già tolta (brief del recupero, §13.7 B).
* **`vendite.fn_escludi_documento_da_giro`** [DB, poi BE/FE]: se la fattura tolta era recuperata e stampata, il
  consuntivo dice «0 bozze cancellate» senza dire che è uscita vuota (§13.11). Non bloccante.
* **Le testate sganciate si accumulano** [da decidere]: chi le vede e chi le chiude (§13.8). La lista delle fatture non
  ha un segno per la bozza uscita dal lotto: vorrebbe un campo in `vendite.vw_fatture_lista`.
* **Il messaggio di «togli la fattura»** nel drawer del lotto non ha uno spec [FE]. Il gesto è provato a video.
* **Non risultano provati a video** [Tid]: la lista dei recuperi, la scheda «Legami», l'avviso sulla bozza uscita dal
  lotto, il segno «Superata», il motivo che resta nella mail. Il bollino multi-emittente della lista dei recuperi si
  accende quando la si è vista su dati veri.
* **K-19, il ricalcolo dopo il plafond, non provato sul DB vero** [BE]: un kit, un lotto con fondi e arrotondamenti, una
  rata impegnata, un giro di pipeline intero.
* **La gara fra due sessioni** [DB]: un tentativo SDI «in invio» contro un recupero in corso è presidiata sulla forma e
  non eseguita. Gli altri presidi dichiarati e non provati sono nel §5.1 del brief del recupero.

## 6. Verifica delle segnalazioni (2026-12-26)

Fatta in sola lettura sul catalogo di dbdev, sui corpi delle funzioni e sul backend. Niente è stato eseguito in
scrittura: dove un comportamento è dedotto dal codice, lo si dice.

### 6.1 Le segnalazioni del brief

**Confermate**

* Una numerata non si cancella: lo rifiuta `trgfn_fatture_guard_numero_fiscale`, anche a porta aperta.
* Il congelamento dei satelliti va attraversato. Copre righe, rate, indirizzi, atti, note da stampare e intestazione;
  i riepiloghi IVA li ferma `fn_ricalcola_riepilogo_iva_fattura`, non un trigger.
* Le chiavi del plafond verso fattura e riga non hanno `ON DELETE`, e la cancellazione passa solo dalla porta del recupero.
* `fn_escludi_documento_da_giro` rende `fatture_cancellate` e niente sulle fatture uscite vuote. Il messaggio del
  frontend stampa quel numero.
* `vendite.vw_fatture_lista` non ha un campo per la bozza uscita dal lotto.
* Gli utenti `pgtap_…` sono zero alle 01:01 del 2026-12-26. Il giro delle 03:03 non era ancora passato: **resta da
  controllare**.

**Da correggere**

1. **«In due casi» (§1): i casi sono tre.** Il recupero libera lotti interi. Se nel lotto un'altra fattura è già
   partita, quella sbagliata non si recupera nemmeno quando sta sopra. D-8 lo diceva già.
2. **«Restando in DEFINITIVA o tornando a EMESSA» (§3): così com'è scritta, nessuna delle due va.**
   * In DEFINITIVA il backend non può scrivere le righe: la porta si apre solo per il proprietario della tabella, e il
     backend scrive come applicazione. Contraddice S-7, che dà la rigenerazione al backend.
   * Verso EMESSA non c'è un passaggio nella matrice. Ci sono DEFINITIVA → DRAFT e INVIATA → DRAFT, nati col recupero.
   * Manca lo stato **INVIATA**, che è quello di partenza della scartata.
3. **«Oggi passa dal reset che cancella e ricrea» (§3): non è più la sola strada.** Dal 2026-12-24
   `fn_svuota_fatture_by_ids` svuota tenendo la testata. Non è riusabile com'è: la regola `RECUPERO` pretende
   una fattura senza numero e senza tentativi SDI, e `fn_check_fatture_recuperabili` rifiuta ogni fattura partita,
   quindi anche la scartata. Serve una terza regola.
4. **Il tentativo nuovo dopo lo scarto (K-18): `fn_prepare_sdi_payload(…, true)` non va usata.** Lavora sul **lotto**:
   con `true` apre un tentativo per tutte le sue fatture, consegnate comprese. `fn_fattura_inviata_sdi` legge l'ultimo
   tentativo, quindi quelle risulterebbero non inviate, e potrebbero ripartire. Dedotto dal corpo, non eseguito; oggi la
   pipeline passa `false`. Serve un'apertura per fattura sola. Classe A.

### 6.2 Che cosa manca

1. **La sorgente non si corregge finché la fattura è piena.** La quantità di un'attività di commessa emessa è ferma
   (`E_COMMESSA_ATTIVITA_QUANTITA_IMMUTABILE`), l'attività fatturata rifiuta ogni modifica (`E_RIGA_GIA_FATTURATA`) e il
   backend rifiuta il prezzo di una riga fatturata. L'ordine obbligato è: svuotare, correggere, rigenerare. Fra il
   primo e il terzo passo lavora una persona, quindi la fattura resta **vuota e numerata** per un tempo non breve.
2. **In quell'intervallo un altro lotto può prendersi il lavoro.** Lo svuotamento rimette le attività di commessa a
   `NON_EMESSA`, e il giro successivo le raccoglie: finirebbero su un'altra fattura. Classe A.
3. **Fattura e lotto divergono.** A fine transazione `E_LOTTO_FATTURE_STATO_INCOERENTE` rifiuta una fattura in bozza
   dentro un lotto DEFINITIVA o INVIATA.
4. **I controlli della numerazione non girano.** `fn_numera_fattura_opz_emessa` esce subito se il numero c'è già. Le
   otto condizioni di coerenza vanno richiamate alla chiusura, o una fattura corretta male torna definitiva. Classe A.
5. **Il plafond può non bastare più.** Tolto il consumo, la capienza può essere già stata usata dalle fatture
   successive: la fattura corretta passerebbe in parte all'aliquota ordinaria.
6. **Il PDF vecchio va segnato superato** anche se il numero è lo stesso: porta il contenuto sbagliato. Oggi quell'evento
   lo scrive solo il recupero.

**Rigenerazione nel backend:** `generate_fatture_righe` lavora sul lotto intero. Serve la variante per una fattura, che
rifaccia anche fondi, IVA, rate e plafond, e che si fermi se la chiave porta a un'altra testata (S-7).

**Campi fuori dalle sorgenti**, primo elenco: le **note di testata** scritte a mano, che lo svuotamento cancella, e la
**data**, che è ferma col numero. Un termine o una modalità di pagamento cambiati alla sorgente entrano nella chiave della
testata: va deciso nella proposta se sono «testata» nel senso di S-7.

### 6.3 Le decisioni di Tid (2026-12-26)

* ✅ **V-1 — La correzione è in due momenti, «apri» e «chiudi».** «Apri» svuota la fattura e la porta in bozza col suo
  numero, e lascia una traccia con motivo e autore. «Chiudi» controlla la coerenza e la riporta avanti. Il controllo fra
  lotto e fattura ammette solo le fatture con una correzione aperta.
* ✅ **V-2 — Le attività liberate restano riservate alla fattura aperta**: nessun altro lotto le prende.
* ✅ **V-3 — Una fattura con un incasso o una distinta non si corregge**: prima si disfa l'incasso, come nel recupero.
* ✅ **V-4 — Il plafond che non basta non ferma mai la fattura.** La parte scoperta passa all'IVA ordinaria e il
  programma continua, come nella fatturazione normale. La segnalazione informa e basta: la lista c'è già
  (`anagrafiche.titoli_iva_sfondati`), ed è il cliente a dover comunicare gli aggiornamenti. Scartata la proposta di
  lasciar decidere l'operatore alla chiusura. Non è una domanda per il commercialista.

### 6.4 Fatti a lato

* Due testi del database sono indietro (classe C, quando si toccano quegli oggetti): `trgfn_fatture_guard_stato` dice
  che nessuna fattura torna indietro, ma la matrice ha tre ritorni in bozza; `fn_svuota_fatture_by_ids` dice
  `ON DELETE SET NULL` per la chiave fra attività e riga, che oggi non ha azione. L'ordine dei passi resta necessario.

## 7. Proposta del verbo (2026-12-26)

### 7.1 «Apri la correzione»

`vendite.fn_apri_correzione_fattura(fattura, motivo)`: SECURITY DEFINER, una transazione sola.

1. Permesso con un'azione sua, `correggi_fattura_numerata`, data a nessun profilo dal seed, come il recupero. Poi il
   perimetro e il lucchetto sulla fattura.
2. I rifiuti, da una `script.fn_check_fattura_correggibile` che il frontend legge per il pulsante:
   * la fattura non ha numero, o ha già una correzione aperta;
   * l'ultimo tentativo SDI è in invio, inviato o consegnato. Passano: nessun tentativo, da inviare, scartata;
   * la fattura è REGISTRATA;
   * c'è un legame che ferma: incasso, distinta, riporto, nota di credito, fondo dato a una fattura numerata. Decide il
     vocabolario `tipi_legami_fattura`, come per il recupero.
3. La traccia, col contenuto di prima copiato per intero: lo svuotamento lo cancella, e la fattura può essere già
   uscita verso lo SDI.
4. Il PDF si segna superato. Il tentativo SDI ancora da inviare si cancella, quello scartato resta.
5. I movimenti di plafond si cancellano, da una porta **sua**: quella del recupero lascia togliere anche il numero.
6. La fattura va in bozza dai passaggi DEFINITIVA → DRAFT e INVIATA → DRAFT, che esistono. `fn_svuota_fatture_by_ids`
   prende la regola `CORREZIONE`: come `RECUPERO`, ma pretende una correzione aperta invece del numero vuoto, e tiene le
   note di testata scritte a mano.

### 7.2 Mentre è aperta

* **La riserva** sta in una tabella figlia della traccia, un'attività di commessa per riga.
  `vw_commesse_attivita_emittibilita` le dà la classe `TRATTENUTA`, che esiste già. Oggi la danno solo i lotti
  pre-fiscali, e per documento intero: serve un ramo nuovo, per attività.
* **Il lotto**: `vw_lotti_fatture_incoerenti` esclude le fatture con una correzione aperta.
* **Le altre fatture del lotto vanno avanti**: `fn_sync_lotto_fatture_stato`, `fn_prepare_sdi_payload` e
  `fn_accoda_stampe_lotto` saltano quella aperta. Senza, la prima fermerebbe il lotto e la seconda preparerebbe
  l'invio di una fattura vuota.
* **Il recupero dei numeri** si ferma se nella coda c'è una correzione aperta.
* **Non c'è «annulla la correzione»**: il contenuto vecchio non si rimette. Chi ha aperto per sbaglio chiude senza
  cambiare niente, e la fattura si rigenera dalle sorgenti.

### 7.3 «Chiudi la correzione»

Una transazione sola, guidata dal backend: attività riservate, righe, indirizzi e intestazione, EMESSA, fondi, IVA,
rate, plafond, poi `vendite.fn_chiudi_correzione_fattura(fattura)`. Se un passo fallisce resta tutto aperto.

* Il plafond segue la strada di sempre: consuma ciò che c'è, il resto va all'ordinaria, totali e rate si rifanno (V-4).
  L'esito dice se è successo.
* Il verbo rifiuta se la testata uscirebbe diversa (cliente, registro, natura: S-7) e se il documento non è coerente. Le
  otto condizioni escono da `fn_assign_numero_fattura` in una check sola, letta da tutti e due.
* La fattura torna nello stato del suo lotto, DEFINITIVA o INVIATA, coi passaggi di oggi. La riserva cade.
* Se è INVIATA si apre un tentativo SDI nuovo **per quella fattura**: una funzione sua, non
  `fn_prepare_sdi_payload(…, true)` (§6.1, punto 4).

### 7.4 Che cosa si chiede al team BE/FE

* La rigenerazione per **una fattura**: oggi `generate_fatture_righe` e il consumo del plafond lavorano sul lotto.
* La stampa nuova dopo la chiusura, e le due rotte.
* La schermata: «Correggi» e «Chiudi correzione» sulla fattura, l'avviso «in correzione» su fattura e lotto, e
  nell'esito la nota sul plafond passato all'ordinaria.
* Il censimento dei lettori che contano su «se ha il numero, la fattura ha righe e totali»: con questo giro non è più
  sempre vero.

### 7.5 Il giro DB

* [x] La traccia, la riserva, l'azione di permesso, i codici di errore (scritto, 2026-12-26)
* [x] La check di coerenza estratta, e la check «correggibile» (scritto, 2026-12-26)
* [x] La porta del plafond, la regola `CORREZIONE`, il verbo «apri» (scritto, 2026-12-26)
* [x] I lettori del §7.2 (scritto, 2026-12-26)
* [x] Il tentativo SDI per fattura, il verbo «chiudi» (scritto, 2026-12-26)
* [x] Il pgTAP `vendite/test-correzione-fattura-v1`, 39 casi (2026-12-26). Il plafond insufficiente non c'è: la spezzatura è
  del backend
* [x] Le guide (2026-12-26): fatturazione, gestione-commesse, iva-risolutore-di-riga (la seconda eccezione al registro del plafond),
  modello-documento-di-vendita §7 («il solo caso in cui una fattura torna in bozza»)

### 7.6 Le decisioni di Tid (2026-12-26): tutte e tre come proposte

* ✅ **V-5 — Una riga che mancava può entrare nella correzione?** Proposta: sì, se viene dallo stesso documento di origine
  e la competenza non supera quella della fattura. Se no, la correzione potrebbe solo cambiare o togliere.
* ✅ **V-6 — Il lotto va avanti con una correzione aperta?** Proposta: sì, le altre fatture partono e questa segue dopo.
* ✅ **V-7 — Un termine o una modalità di pagamento cambiati si accettano?** Proposta: sì, le rate si rifanno. Non sono fra
  le tre cose che S-7 rifiuta.

### 7.7 Che cosa è scritto (2026-12-26)

| File | Che cosa |
| --- | --- |
| `00_schema/vendite/20261226-21` | `vendite.correzioni_fatture` e `vendite.correzioni_fatture_attivita` |
| `20_code/vendite/20261226-22`, `20_code/anagrafiche/20261226-23` | la porta della correzione, e il registro del plafond che la legge |
| `20_code/vendite/20261226-24`, `-25` | le otto condizioni in `vendite.fn_fattura_incoerenze`; la numerazione le legge da lì |
| `20_code/script/20261226-26`, `-27` | `script.fn_check_fattura_correggibile`; il recupero si ferma su una correzione aperta |
| `20_code/vendite/20261226-28` | la regola `CORREZIONE` di `vendite.fn_svuota_fatture_by_ids` |
| `20_code/vendite/20261226-29 … -33` | i lettori: incoerenze del lotto, emittibilità, allineamento, SDI, stampe |
| `20_code/vendite/20261226-34 … -36` | i tre verbi: apri, riprendi le attività, chiudi |
| `90_end/20261226-37 … -39` | la postura, e le due chiavi verso `django.auth_user` |
| `20_code/vendite/20261226-40` | `vendite.fn_close_giornaliero_lotto`, il lettore che mancava (§7.10) |
| `00_schema/vendite/20261226-41` | tre commenti che davano il recupero come sola strada (§7.10) |

Nei CSV: sei frasi di `vendite.tipi_legami_fattura` (§7.10), l'azione `correggi_fattura_numerata`, dodici codici con la loro frase, quattro decisioni sugli indici, un'eccezione
ATTIVO. Il loop `90_end/ci_apply/20260205-41` e `scripts/sql/provision_zeroerp.sql` hanno le due tabelle in sola lettura.

**Scelte fatte scrivendo, da guardare nella revisione**

* **Un verbo in più rispetto al §7.3**, `vendite.fn_correzione_riprendi_attivita`: è il primo passo della chiusura. Emette
  le attività riservate, prende quelle nuove (V-5), rifiuta una testata diversa (S-7). Il backend scrive le righe delle
  sole attività che questa funzione rende.
* **`vendite.fn_prepare_sdi_payload(…, true)`** è corretta, non solo sconsigliata: non apre più un tentativo sopra uno in
  invio, inviato o consegnato (§6.1, punto 4).
* **Le commesse visitate** sono quelle delle attività riservate: una riga nuova dello stesso documento finita in un'altra
  commessa non entra.
* **Una fattura numerata ancora EMESSA** non si corregge: il suo lotto è fermo a metà, e si rilancia o si recupera.
* **La copia di prima** (`contenuto_prima`) si legge ma non si rimette.

**Provato sullo scratch prima della revisione** (`scripts/prova_changeset.py`, transazione annullata, da proprietario, CSV e chiavi Django
simulati): l'estratto intero gira; il pgTAP nuovo è verde, 34 casi, anche dopo il giro delle automazioni sullo schema
`vendite`; sui sessantadue file di regressione due rossi nuovi, tutti e due spiegati e verdi al rilancio: il conto del
`test-rubinetto-primo-motivo-v1` (da 91 a 92) e il ponte Django, che nella prima corsa non era simulato. I rossi già presenti
senza l'estratto restano uguali.

**Non provato**: l'esecuzione come applicazione, che è del runner di Tid; il caricamento vero dei CSV; la gara fra due
sessioni; la nota di credito nata dal segno; il giro intero col backend, che non c'è ancora.

### 7.8 Per l'apply

> ✅ **Fatto da Tid il 2026-12-26**: migrazione applicata, pgTAP verdi, doc rigenerata, e le chiavi i18n nei locales (punto 4). Resta,
> quando la schermata c'è, l'azione da dare a un profilo (punto 5).

1. `make db-migrate`, poi `make db-ci-apply`: il secondo monta i trigger generati sulle due tabelle nuove.
2. La doc rigenerata. Nascono le pagine degli oggetti nuovi, a cui le guide puntano già.
3. I pgTAP come applicazione, a partire da `vendite/test-correzione-fattura-v1`.
4. ⚠️ `check_i18n_keys` diventa rosso con la doc rigenerata, finché le otto chiavi del §7.9 non sono nei locales: le due
   cose vanno nello stesso push, o le chiavi prima.
5. L'azione `correggi_fattura_numerata` va assegnata a un profilo: il seed non la dà a nessuno.

### 7.9 Il contratto per il team BE/FE

**La chiusura, in una transazione sola:**

1. `SELECT attivita_fatturabile_id FROM vendite.fn_correzione_riprendi_attivita(fattura)`: le attività da mettere in
   fattura. Va chiamata una volta;
2. le righe di quelle sole attività, **su quella fattura**. ⛔ Non `fn_get_or_create_fattura_header`: dopo la numerazione la
   serie della testata può non coincidere con quella della chiave, e nascerebbe una seconda testata;
3. indirizzi e intestazione, poi `vendite.fn_fattura_proietta_stato` a EMESSA;
4. fondi, ricalcolo e rate, per la fattura;
5. il consumo del plafond, per la fattura. Se non basta, la parte scoperta va all'ordinaria come sempre (V-4);
6. `vendite.fn_chiudi_correzione_fattura(fattura)`, che rende correzione, stato e tentativo SDI aperto;
7. dopo il commit, la stampa nuova.

**Il pulsante**: `script.fn_check_fattura_correggibile(fattura)` rende `[]` o i motivi, nella forma delle altre `fn_check_*`.
Le chiavi nuove, sotto `vendite.fatture.correzione_reason.`: `fattura_non_trovata`, `fattura_senza_numero`,
`correzione_gia_aperta`, `stato_non_ammesso`, `fattura_inviata_sdi`, `fondo_contabilizzato`, `legami_fermano`. E una sotto
`vendite.fatture.recupero_reason.`: `correzione_aperta`.

**Una stampa a richiesta** di una fattura con la correzione aperta va rifiutata dal backend: la coda la salta già, ma la
stampa singola non passa da `vendite.fn_accoda_stampe_lotto`, e produrrebbe un PDF vuoto col numero vero.

**La correzione aperta** si legge da `vendite.correzioni_fatture` con `chiusa_il IS NULL`: l'applicazione la legge, non la
scrive.

### 7.10 La revisione (2026-12-26, `/verifica-db`)

**Corretti nei file, prima dell'apply**

* **Una riga riservata poteva sparire.** Un'attività riservata riportata a «da approvare» non è più `TRATTENUTA`, e chi
  emette anche il non approvato la prendeva. `vendite.fn_correzione_riprendi_attivita` la saltava, e la correzione si
  chiudeva senza quella riga. Ora ferma con `E_CORREZIONE_ATTIVITA_NON_PRONTE`. Anche una seconda chiamata si ferma così.
* **Una riga nuova (V-5) poteva restare emessa e mai fatturata.** La chiusura controllava le sole attività riservate
  all'apertura. Ora le nuove entrano nella riserva quando si riprendono, e la chiusura le controlla tutte.
* **`vendite.fn_close_giornaliero_lotto`** (`-40`) portava avanti tutte le fatture del lotto, anche quella in correzione, e
  si sarebbe fermata. Nel backend ha solo il metodo di repository, che nessuno chiama.
* **La policy della traccia** leggeva la veste dalla GUC e non da `script.fn_ruolo_applicativo_di_sessione`, la sede unica
  dal 2026-12-24 (linee-guida-sql §10).
* **Il recupero non è più la sola strada** che toglie il plafond e segna superato un PDF: allineati tre `COMMENT`
  (`-41`), sei frasi di `vendite.tipi_legami_fattura`, la guida delle stampe e cinque pagine `manual/`.
* **Nel pgTAP** cinque casi nuovi (35-39): la chiusura del giornaliero, l'attività emessa altrove, la riga nuova senza
  riga di fattura, il perimetro della traccia, la porta del plafond con la GUC accesa dall'applicazione. Il 35, il 36 e il
  37 sono rossi se si toglie la loro correzione. Il 38 e il 39 sono rossi da proprietario e vogliono il runner.

**La prova della revisione** (scratch, transazione annullata, da proprietario, CSV simulati): l'estratto intero gira; il
pgTAP della correzione dà 37 verdi su 39, coi due rossi attesi (il 38 è verde forzando la RLS sulle due tabelle). Su 390
file di regressione un rosso nuovo, `test-padri-esistenti-v1` n. 8, verde col giro delle automazioni: vuole il `ci_apply`.

### 7.11 Garanzie ritirate

Due proprietà che chi legge poteva dare per scontate, e che durante una correzione non valgono.

**«Se ha il numero, la fattura ha righe, totali e rate, e non è in bozza».** Lettori lato database (2026-12-26):

| Lettore | Esito |
| --- | --- |
| `vendite.fn_prepare_sdi_payload`, `vendite.fn_accoda_stampe_lotto`, `script.fn_check_fatture_recuperabili` | adeguati (`-32`, `-33`, `-27`) |
| `vendite.fn_numera_fattura_opz_emessa` | non ne dipende: esce se il numero c'è. Le condizioni le rilegge la chiusura |
| `vendite.fn_get_next_progressivo`, `vendite.fn_get_pavimento_lotto`, `vendite.fn_imposta_data_documento_lotto` | non ne dipendono: leggono numero e data, che la correzione non cambia |
| `anagrafiche.fn_soggetto_ha_documento_fiscale` | non ne dipende: guarda il numero, non il contenuto |
| `script.fn_check_fattura_eliminabile_da_lotto`, `script.fn_check_lotto_fatture_demolibili` | non ne dipendono: il numero ferma da solo, anche in bozza |
| `pagamenti.vw_eccedenze_da_sistemare`, `pagamenti.vw_rate_fuori_capienza` | non ne dipendono: vogliono un incasso o una distinta, e quelli fermano l'apertura (V-3) |
| `vendite.vw_fondi_fattura_da_decidere` | non ne dipende: vuole una DEFINITIVA col totale calcolato |
| `vendite.vw_fatture_lista` | mostra la fattura in bozza, col numero e senza totali: è vero. Il segno «in correzione» è nel §7.4 |

**«Le fatture di un lotto hanno lo stato del lotto, e ciò che ha fatturato resta fatturato».**

| Lettore | Esito |
| --- | --- |
| `vendite.vw_lotti_fatture_incoerenti`, `vendite.fn_sync_lotto_fatture_stato`, `vendite.fn_close_giornaliero_lotto` | adeguati (`-29`, `-31`, `-40`) |
| `vendite.vw_commesse_attivita_emittibilita` e chi la legge | adeguata (`-30`): l'attività è `TRATTENUTA` dal lotto della fattura |
| `vendite.vw_dash_competenza_attivita` | non ne dipende: dà l'attività «da emettere, trattenuta dal lotto», che è vero |
| `vendite.vw_lotti_gruppi_serviti`, `vendite.fn_esito_gruppi_giro` | il documento torna «non servito» finché la correzione è aperta: è vero, e rientra alla chiusura |

**Richiesta al team BE/FE:** censire i lettori applicativi di `vendite.fatture.numero` che contano su «numerata vuol dire con
righe, totali e rate», e quelli dello stato del lotto che contano su «tutte le sue fatture hanno lo stesso stato». Punto di
partenza, non elenco chiuso: il filtro «solo documenti numerati» in `pagamenti/db/pagamenti_repository.py`.

### 7.12 Il lato BE/FE (2026-12-26)

| Che cosa | Dove |
| --- | --- |
| I due gesti: `POST /vendite/fatture/<id>/correzione/apri/` e `…/chiudi/` | `views_correzione_fattura.py`, `correzione_fattura_service.py`, `correzioni_fatture_repository.py` |
| Le righe di una fattura sola | `FattureRigheService.rigenera_righe_fattura`: stesso corpo del giro del lotto (`_scrivi_righe`) |
| Il plafond di una fattura sola, e quante righe non copre | `PlafondFatturaService.consuma_fattura` |
| Indirizzi, stato, fondi e stampa di una fattura sola | `VenditePipelineRepository` |
| «Si può correggere?» e la correzione aperta | la chiave `correzione` del dettaglio fattura |
| La stampa rifiutata mentre è aperta | `FatturaDocumentContextBuilder`: a richiesta, anteprima e coda |
| «Correggi», «Chiudi correzione», l'avviso | `FatturaDrawer`, `useCorrezioneFattura` |
| Il segno «In correzione» | la lista delle fatture e i documenti del lotto (`in_correzione`) |

**Differenze dal contratto del §7.9.** La stampa nuova entra in coda nella transazione della chiusura, non dopo: il worker
la vede solo a commit avvenuto. ⛔ Non si usa `vendite.fn_accoda_stampe_lotto`, che rimetterebbe in coda tutto il lotto.
I fondi si applicano solo se lo fa lo step EMESSA di quel lotto, coi suoi parametri.

**Censimento dei lettori applicativi (§7.11).** Nessuno da adeguare. Chi legge le rate dei documenti numerati
(`pagamenti_repository.py`) non trova rate; numero di documenti e totale del lotto contano la fattura vuota come zero; i
task della pipeline passano da funzioni già adeguate.

**Provato** sul database vero, in transazione annullata (`tests/db/test_correzione_fattura_db.py`): la fattura
rifatta uguale, la quantità corretta, il lotto INVIATA col tentativo nuovo, il plafond insufficiente, i rifiuti, una sola
riga di stampa. **Un kit**: rifatto uguale colonna per colonna, corretto in un solo pezzo, spezzato intero dal plafond.
**Una nota di credito** sul reso di quel kit: rifatta uguale, col suo legame; la fattura che rettifica non si corregge.
**Non provato**: a video; una correzione con un fondo ricevuto, che aspetta la riga 10.

**Richiesta alla sessione DB, classe A: la correzione prende il fondo di una fattura successiva.**
`vendite.fn_applica_fondi_fattura` confronta la chiave e la capienza, mai la data. Nel giro normale la figlia è sempre la
più recente; una fattura corretta no. Provato sul database vero: una fattura del 26/12 da 12,20 € aperta e chiusa senza
cambiare niente è tornata da 14,64 €, col fondo da 2,44 € di una fattura di minimo del 15/01, stesso registro. Serve la
condizione che la sorgente preceda la figlia, e va deciso l'ordine a parità di data. ⚠️ Anche
`vendite.fn_genera_fondi_fattura_source`, chiamata alla chiusura, crea il fondo della successiva: lasciarlo `DISPONIBILE`
è innocuo, lo prende il giro dopo.

### 7.13 La revisione del lato BE/FE (2026-12-26, `/verifica`)

**Corretti**, ognuno con un test che è rosso col codice di prima:

* **I fondi si saltavano in silenzio.** Senza la configurazione dello step EMESSA la chiusura non ne applicava nessuno e
  riusciva. Ora si ferma con `E_PIPELINE_NOT_FOUND`, come il giro del lotto.
* **Una stampa poteva uscire vuota.** Il controllo «è in correzione?» veniva prima delle letture: una correzione aperta nel
  mezzo dava un PDF senza righe col numero vero. Ora viene dopo.
* **Dopo un rifiuto di «Chiudi correzione» il drawer non rileggeva**: se l'aveva chiusa un altro, l'azione restava accesa.

Più tre `assert` diventati controlli col loro codice, il motivo letto dal building block, `correzione` nello schema OpenAPI
del dettaglio.

**Richiesta alla sessione DB, classe A: la stampa già in corso quando la correzione si apre** (forma decisa da Tid,
2026-12-26). Il difetto è letto dal codice, non riprodotto: `DocumentGenerationService.genera_documento` legge la fattura,
disegna il PDF e solo dopo scrive `documenti.documenti_generati`. `vendite.fn_apri_correzione_fattura` segna superate le
stampe che trova: una che si scrive un attimo dopo porta il contenuto vecchio e non è segnata, e a fattura inviata si può
spedire. Quattro punti:

1. **La check ferma l'apertura.** `script.fn_check_fattura_correggibile` rende un motivo nuovo se la fattura ha una riga
   `IN_CORSO` in `vendite.fatture_stampa_coda`: il worker la segna, a commit avvenuto, prima di leggere la fattura. Una riga
   `PENDING` non ferma: l'apertura la toglie già. ⚠️ Se il worker muore, la riga resta `IN_CORSO` finché un giro la recupera
   (di default dopo 30 minuti), e per quel tempo la correzione aspetta.
2. **Il salvataggio di una stampa di fattura si rifiuta** se una correzione è aperta (`E_CORREZIONE_GIA_APERTA`), col
   lucchetto sulla fattura preso prima di guardare: così si mette in fila con l'apertura. Copre la stampa a richiesta, che
   finché disegna non lascia traccia a DB, e quella della coda partita subito dopo la check.
3. **L'ora d'inizio della stampa.** Il salvataggio si rifiuta anche se una correzione si è aperta **dopo** l'inizio della
   stampa, pure se nel frattempo è già chiusa. L'ora la passa il backend, letta dall'orologio del database prima della
   prima lettura della fattura. Dove viaggia (colonna o parametro) lo decide la sessione DB.
   ⚠️ `vendite.correzioni_fatture.aperta_il` nasce con `now()`, cioè l'inizio della transazione: una stampa che comincia fra
   quell'ora e il commit dell'apertura legge ancora il contenuto vecchio, e il confronto fra le due ore la lascerebbe
   passare. Per chiudere anche questo, il backend può passare, oltre all'ora, l'ultima correzione della fattura che vedeva
   all'inizio: se al salvataggio ce n'è una più recente, si rifiuta. Da valutare nella sessione DB.
4. **La chiusura ripete la marcatura** `SUPERATO` sulle stampe non ancora superate, prima che nasca quella nuova. È la rete.

Il recupero dei numeri ha lo stesso intervallo: va detto se i punti 1 e 2 valgono anche per lui.

**Poi il team BE/FE**, quando il DB è pronto: passare l'ora d'inizio da `genera_documento`; la frase del motivo nuovo in
`it.json` e `en.json` sotto `vendite.fatture.correzione_reason.`; policy e ripiego se nasce un codice; che cosa fa la coda
quando il salvataggio è rifiutato (l'apertura ha già tolto la sua riga).

**Guide verificate** (`scripts/guide_coinvolte.py --oggetti`): fatturazione, documenti-e-stampe,
architettura-permessi-e-autorizzazioni, audit-e-tracciabilita, automazione-db, sorgente-polimorfa: coerenti.
