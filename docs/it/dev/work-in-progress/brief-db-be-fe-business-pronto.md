# Brief DB, poi BE/FE — «Questo business è pronto?», e la prova che un business arriva alla fattura

> **Aperto il** 2026-12-29 · **Ultima revisione:** 2027-01-02
> **Chi scrive:** sessione DB (`dev/db-tid`), su decisione di Tid. **A chi:** Tid, team DB, poi team BE/FE.
> **Origine:** la proposta P-2 di [analisi-modello-di-estensione](analisi-modello-di-estensione.md) §4-ter, che Tid
> tiene il 2026-12-29. Ha un brief suo perché non riguarda i moduli: serve anche a chi usa solo la parte comune.
> Lo stesso giorno Tid tiene anche P-3, la prova in CI, **dopo** la pagina: è il secondo giro di questo brief (§5-bis),
> perché usa lo stesso elenco di voci.
> **Stato:** aperto, **giro DB chiuso** il 2027-01-02: applicato, pgTAP verdi, doc rigenerata, committato (§9:
> changeSet `20261230-44` … `-56`, e il contratto per il BE/FE). Riletto
> criticamente lo stesso giorno (§7): l'elenco delle voci del §3 è corretto dal §7.2, e Tid decide Q-BP-3 … Q-BP-7
> (§4). Il censimento è fatto (§8): corregge due voci del §7.2, e le sue cinque domande sono decise (§8.5).
> Verificato con `/verifica-db` il 2027-01-02: quattro blocchi e quattro avvisi, non più cinque e uno (§9.5).

## ⏭️ Chi riparte — aggiornato al 2027-01-02

**Riparte: il team BE/FE**, dal §9.3, dopo il push di Tid. Per prime le otto frasi: senza, il controllo delle chiavi i18n è
rosso.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | ✅ Il via (2027-01-02) | — | — |
| 2a | sessione DB | ✅ Il censimento (2027-01-02) | §8 | 1 |
| 2b | Tid | ✅ Q-BP-1, Q-BP-2, Q-BP-8, Q-BP-9, Q-BP-10 e il seguito di Q-BP-7 (2027-01-02) | §8.5 | 2a |
| 2c | sessione DB | ✅ Scritto e provato sullo scratch: i check estratti dai guard, la lettura, la colonna «supportato», il pgTAP, la guida, il contratto (2027-01-02) | §9 | 2b |
| 2d | Tid | ✅ `/verifica-db` (§9.5), l'apply, i pgTAP, la doc auto-generata, il commit (2027-01-02) | §9.2 | 2c |
| 2e | Tid | Q-BP-11: se e come aprire la pagina oltre al super admin. Non ferma il giro BE/FE: la pagina nasce per il solo super admin | §9.4 | — |
| 3 | team BE/FE | **Un giro solo**: la pagina, l'avviso del drawer dell'emittente (R-BP-1), poi la prova P-3 in un test Django | §9.3, §7.6, §5-bis | 2d |
| 4 | chi chiude | Il brief in `work-done/` | — | 3 |

Il piano è a **un passaggio** dal DB al BE/FE (Tid, 2027-01-02, §7.7). Q-BP-3 … Q-BP-7 sono decise.

**Decisioni aperte di Tid:** Q-BP-11 (§9.4).
**Da committare:** niente. Resta il push.

---

## 1. Che cosa si vuole

Una pagina che per ogni azienda e ogni business risponde: **è pronto per la prima fattura? Se no, che cosa manca?**

| Azienda | Business | Pronto? | Che cosa manca | Da controllare |
| --- | --- | :---: | --- | --- |
| Energia Verde | Gas | sì | — | — |
| Energia Verde | Negozio | sì | — | Nessun listino con un prezzo |
| Mobili Rossi | Mobilificio | no | Il ruolo cliente non è ammesso | Tipi di listino |

La tabella è un esempio di come si presenta, non un dato. ⚠️ Corretta il 2027-01-02: la terza riga diceva «registro
di fatturazione», che a un'azienda accesa non può mancare (§7.1). Ha la colonna «Da controllare» dopo Q-BP-4.

## 2. Perché

Per far lavorare un business su un'azienda servono più cose, scritte in posti diversi del programma. Se ne manca una,
oggi lo si scopre quando il programma ferma l'operatore, e una alla volta.

Il caso che l'ha mostrato: un'utility creata dal pannello non poteva avere listini, perché i tipi di listino ammessi
non si scrivevano da nessuna pagina
([brief-db-be-fe-tipi-di-listino-per-utility](brief-db-be-fe-tipi-di-listino-per-utility.md), 2026-12-29). È stato
trovato scrivendo una guida, non da un controllo.

## 3. Da dove si parte

> ⚠️ **Superato il 2027-01-02 dal §7.2.** Delle sei voci qui sotto, la 5 e la 6 non possono mancare e la 4 non ferma
> la fattura. L'elenco resta come punto di partenza.

**Le voci da controllare** sono i passi della guida
[tipo-di-business-utility](../../guide/tipo-di-business-utility.md), §«Aggiungere un business»:

1. i ruoli ammessi per il business;
2. i tipi di listino ammessi;
3. il business acceso sull'azienda;
4. un listino con almeno un prezzo;
5. un registro di fatturazione;
6. i passi della fatturazione.

⚠️ L'elenco viene dalla guida e dalla proposta: **non è ancora un censimento**. Il primo lavoro (passo 2 del piano) è
trovare, per ogni voce, la funzione, il vincolo o il guard che oggi dice la regola, e vedere se ne mancano.

**Il precedente:** `dbops.vw_articoli_a_magazzino_prontezza` chiede «il magazzino è pronto?», perché un magazzino
vuoto non dà errori. Risponde con una riga sola, sì o no. Qui serve il dettaglio di ciò che manca, per azienda e per
business.

⛔ **Il vincolo: la pagina non ricopia le regole.** Chiede alle funzioni che già rispondono. Una regola scritta due
volte prima o poi dà due risposte: la pagina dice «pronto» e il programma ferma lo stesso (regola del 2).

⚠️ Il vincolo resta, ma chiede un lavoro che qui non era contato: §7.3.

## 4. Le domande per Tid

- **Q-BP-1 — Chi la vede.** Il super admin soltanto, che è chi accende un business, oppure anche l'amministratore
  dell'azienda, per i suoi business.
- **Q-BP-2 — «Pronto» fin dove.** Fino alla prima fattura, com'è proposto, oppure fino al primo documento (preventivo
  o ordine), che chiede meno cose.
- **Q-BP-3 — Solo pagina, o anche spia.** ✅ **Tid, 2027-01-02: solo la pagina.** Nessun presidio nasce con questo
  brief. I blocchi si fanno già sentire con il loro errore, e ciò che tace sta negli avvisi, che non decidono il
  «pronto» (Q-BP-4). Una spia si può aggiungere dopo senza rifare la pagina; se la si riapre, guarda solo i blocchi e
  deve dire che cosa fa col business appena acceso. Il testo della domanda: una pagina da aprire, oppure anche un avviso che suona da sé, come fa oggi il
  presidio del magazzino. ⚠️ Da pesare (§7.5): un presidio suona su ogni riga diversa dallo stato atteso, e un business
  appena acceso e non ancora configurato è uno stato normale, non un'anomalia.

Aggiunte dalla rilettura del 2027-01-02 (§7):

- **Q-BP-4 — Anche gli avvisi, o solo ciò che ferma.** ✅ **Tid, 2027-01-02: anche gli avvisi, tenuti separati.**
  - «Pronto» lo decidono solo i blocchi, cioè le mancanze su cui il programma solleva un errore sulla strada verso
    la fattura. Chi lavora senza listino è pronto.
  - Gli avvisi stanno in una colonna a parte, «Da controllare», e non cambiano il sì o no.
  - Si parte con due avvisi, tutti e due sui listini: mancano i tipi di listino ammessi; non c'è un listino con un
    prezzo. I tipi di listino fermano la creazione di un listino, non la fattura: per questo sono un avviso.
  - Un avviso nuovo entra solo se su quel punto il programma tace. Dove c'è già un errore è un blocco.
  - Ogni avviso nasce come funzione (§7.3).
  - ⚠️ Corretta il 2027-01-02 da Q-BP-8 e Q-BP-9 (§8.5): i tipi di listino sono un blocco, e un blocco può anche
    tacere.

  Il testo della domanda: la pagina dice solo ciò che blocca con un errore, oppure anche
  ciò che non blocca e non avvisa, come «nessun listino con un prezzo» (§7.2). Nel secondo caso «pronto» ha due
  gradi: può fatturare, ed è configurato come ci si aspetta.
- **Q-BP-5 — Quali righe mostra.** ✅ **Tid, 2027-01-02: solo i business accesi sull'azienda.** «Business acceso»
  esce dalle voci. Le mancanze che sono del business (ruoli, tipi di listino) compaiono quindi sulla riga di ogni
  azienda che lo ha acceso. Il testo della domanda: solo i business accesi sull'azienda, e allora «business acceso» non è una voce;
  oppure tutte le coppie azienda e business, anche quelle che l'azienda non tratterà mai. E le mancanze che sono del
  business e non dell'azienda (ruoli, tipi di listino): ripetute su ogni azienda, oppure in un elenco a parte.
- **Q-BP-6 — Dove gira la prova P-3.** ✅ **Tid, 2027-01-02: in un test Django**, che prova anche l'orchestrazione.
  La prova tocca al team BE; alla sessione DB resta la colonna di Q-BP-7. Il testo della domanda: in un pgTAP, che rifà a mano i passi che oggi guida Django, oppure in un test
  Django, che prova anche l'orchestrazione e tocca al team BE (§7.4).
- **Q-BP-7 — Dove si dichiara «supportato».** ✅ **Tid, 2027-01-02: in una colonna di `config.utilities`.** Nome,
  default e chi la scrive si fissano nel giro DB del secondo giro; la prova legge la colonna. Il testo della domanda: oggi nessuna colonna lo dice: l'elenco dei business supportati sta nel
  test, in una colonna di `config.utilities`, oppure vale per ogni utility del seed (§7.4).

## 5. Che cosa resta fuori

- Il business in un pacchetto (P-4 dell'analisi): rimandato da Tid il 2026-12-29, a quando due business veri sono stati
  configurati a mano. Viene dopo questo brief.
- L'assistente che prepara il business (P-5): rimandato da Tid il 2026-12-29. Chiede prima questa pagina, la prova del
  §5-bis e il pacchetto (P-4).
- I moduli: quando esisteranno, «il modulo è acceso» potrà essere una voce in più. Non si predispone adesso.

## 5-bis. Il secondo giro: la prova che un business arriva alla fattura (P-3)

> Tenuta da Tid il 2026-12-29, **dopo** la pagina. Non iniziata.

**Che cosa si vuole.** Per ogni business dichiarato supportato, un test che gira in CI e fa il percorso da solo: crea
il business, lo accende su un'azienda di prova, crea cliente, listino e prezzo, fa un ordine, arriva alla fattura. Se un
passo si ferma, il test è rosso. «Supportiamo la ferramenta» diventa un'affermazione che la CI può smentire.

**La differenza con la pagina.** La pagina guarda la **configurazione di un'azienda** («ti manca il listino»). La prova
guarda il **programma** («con la configurazione giusta, il business arriva alla fattura»).

**Perché dopo la pagina.** L'analisi del §3 produce l'elenco di ciò che serve a un business. La prova costruisce i suoi
dati da quello stesso elenco: fatta prima, l'elenco si scriverebbe due volte.

**Da dove si parte.** Da «Base», il commercio generico: è il percorso che tutti i business condividono. Il test si
fabbrica i suoi soggetti, non legge quelli che trova: sul database ricostruito da zero non ce ne sono (regola zero,
corollario sui test).

**Il limite.** Prova il percorso del database. Il percorso a video resta un collaudo a mano.

⚠️ **Da verificare per prima cosa:** quanto del percorso dall'ordine alla fattura è già coperto dai pgTAP che
esistono. Se lo è in buona parte, il giro costa meno, e la prova li compone invece di riscriverli.

## 6. Brief vicini e guide verificate

**Brief vicini verificati (2026-12-29),** cercando in `work-in-progress/` «prontezza», «è pronto», «primo avvio»:
nessuno copre il tema.

| Documento | Perché non basta |
| --- | --- |
| [analisi-modello-di-estensione](analisi-modello-di-estensione.md) | È l'origine (P-2), e parla dei moduli |
| [brief-db-be-fe-tipi-di-listino-per-utility](brief-db-be-fe-tipi-di-listino-per-utility.md) | Chiude **una** delle voci, non le guarda tutte |
| [collaudo-in-app-magazzino](collaudo-in-app-magazzino.md) | Nomina la prontezza del magazzino, il precedente del §3 |
| [brief-db-processi-accensione-per-ambiente](../work-done/2026/brief-db-processi-accensione-per-ambiente.md) §6.14 (archiviato; trovato il 2027-01-02 cercando per oggetti) | Decide come nasce il registro delle fatture (D-14a … D-14d): toglie una voce, non copre il tema |

**Guide verificate:**

| Guida | Esito |
| --- | --- |
| tipo-di-business-utility, §«Aggiungere un business» | ⚠️ Corretto il 2027-01-02: **il brief la contraddiceva**, non la guida. Il suo passo 5 è facoltativo («solo dove servono diversi»), e il §3 ne faceva tre voci obbligatorie. Sistemato nel §7.2. Quando la pagina esiste, la guida la nomina |
| emittenti-fiscali, §«Che cosa nasce insieme all'emittente» | **Guida indietro**: diceva che i registri delle fatture non nascono da soli. Aggiornata il 2027-01-02 (§7.6) |

Le altre guide vanno verificate con `scripts/guide_coinvolte.py` quando l'analisi del §3 ha l'elenco degli oggetti.

## 7. Rilettura critica (2027-01-02)

> Fatta dalla sessione DB su richiesta di Tid, leggendo la guida, la doc auto-generata, il seed e i pgTAP. Nessun
> changeSet. Ciò che è letto dalla struttura è un fatto del modello; ciò che resta da leggere è marcato.

### 7.1 Che cosa il §3 aveva sbagliato

| Voce del §3 | Che cosa dice il modello | Da dove si legge |
| --- | --- | --- |
| 5, il registro di fatturazione | A un'azienda accesa non può mancare: il registro standard delle fatture nasce con l'emittente, vale per tutte le utility ed è collegato a ogni coppia tipo documento e natura scoperta (2026-10-18, D-14a … D-14d) | `vendite.fn_provision_registri`, chiamata dal trigger su `anagrafiche.emittenti_fiscali`; pgTAP `vendite/test-registro-fattura-nasce-con-emittente-v1` |
| 6, i passi della fatturazione | Non possono mancare a un business: la ricerca ripiega sul livello comune, e il seed ha le righe comuni per ogni stato e per i due tipi di lotto | `vendite.fn_resolve_fatturazione_pipeline_step`; `80_data/sql/vendite/fatturazione_pipeline.csv` |
| 4, un listino con un prezzo | Non ferma la fattura: il contratto negoziato senza listino è ammesso. Senza listino manca il prezzo **proposto** | `script.fn_check_listino_documento` (listino NULL: nessun motivo) |

La guida lo diceva già: il suo passo 5 è «solo dove servono diversi».

### 7.2 Le voci, con la natura e con chi dice oggi la regola

> ⚠️ **Corretto il 2027-01-02 dal §8.** I ruoli ammessi fermano solo l'azienda, non il cliente; i tipi di listino
> fermano anche le righe di offerta e contratto; registri e passi possono mancare dopo la nascita. L'elenco buono è
> il §8.2.

Una voce ha una di tre nature, e la pagina le tratta in modo diverso:

- **ferma**: oggi il programma solleva un errore, una voce alla volta. La pagina dà l'elenco intero;
- **tace**: niente errore e niente avviso. È il parente vero del precedente del magazzino;
- **ha un ripiego**: non è una mancanza, e sulla pagina non compare.

| Voce | Di chi è | Natura | Chi dice oggi la regola | È una funzione che si può chiamare? |
| --- | --- | --- | --- | --- |
| I ruoli ammessi per il business | business | ferma (`E_UTILITY_RUOLO_NON_AMMESSO`) | `script.fn_guard_utility_tipo_ruolo`; l'elenco in `anagrafiche.fn_utilities_emittente` | Il guard solleva; la lettura c'è |
| I tipi di listino ammessi ⚠️ avviso, non blocco (Q-BP-4, 2027-01-02): ferma il listino, non la fattura | business | ferma (`E_LISTINO_TIPOLOGIA_UTILITY`) | `vendite.trgfn_listini_guard_tipologia_utility` | **No**: la matrice è letta nel corpo del trigger |
| Il business acceso sull'azienda ⚠️ non è più una voce (Q-BP-5, 2027-01-02): decide quali righe la pagina mostra | azienda e business | ferma (`E_UTILITY_NON_GESTITA`) | `anagrafiche.fn_utilities_emittente`, colonna `gestita` | Sì |
| Un listino con almeno un prezzo: avviso (Q-BP-4) | azienda e business | tace | Nessuno: sarebbe una regola nuova della pagina | — |
| Il registro delle fatture | azienda | ha un ripiego | `vendite.fn_coppie_fattura_scoperte` dice i buchi, per azienda | Sì, ma non è una voce del business |
| I passi della fatturazione | comune | ha un ripiego | `vendite.fn_resolve_fatturazione_pipeline_step` | Non serve |

⚠️ **Non è ancora il censimento** (fatto poi: §8). Mancano, da leggere al passo 2: che cosa ferma la nascita del conto del cliente,
del documento e della fattura oltre a queste voci (la valuta della catena conto, azienda, gestore; il regime
dell'azienda; i termini di pagamento; l'IVA della riga), e quali di queste dipendono dal business.

### 7.3 Il vincolo «non ricopia le regole» chiede un giro in più

Dove la regola vive nel corpo di un trigger, la pagina non ha niente da chiamare. Per rispettare il vincolo si estrae
prima un check puro, che il guard e la pagina leggono tutti e due: è la forma di `script.fn_check_listino_documento`,
letta dal guard e dalla tendina. Il passo «la vista, coi suoi pgTAP» diventa quindi: i check estratti, i guard
ricreati sopra di loro, la lettura, i pgTAP.

Per la voce che **tace** non c'è una regola da chiamare: la pagina è la prima a scriverla. Va bene (regola del 2: la
prima occorrenza sta dove serve), purché il brief lo dica e la voce nasca come funzione, pronta per un secondo lettore.

La forma, vista o funzione con l'azienda come parametro, dipende da Q-BP-1, cioè dal perimetro di chi legge. Il
precedente più vicino non è la vista del magazzino ma `vendite.fn_coppie_fattura_scoperte`: una funzione che dice che
cosa manca chiamando la stessa ricerca di chi emette.

### 7.4 Il secondo giro (§5-bis)

- **Chi guida la fatturazione è Django.** I passi del lotto li orchestra `run_lotto_pipeline`, in Python
  (`PROJECT_CONTEXT`, note operative). Un pgTAP che «arriva alla fattura da solo» li rifà a mano e non prova
  l'orchestrazione; un test Django la prova, e non è lavoro della sessione DB. È Q-BP-6, decisa il 2027-01-02: test
  Django.
- **«Dichiarato supportato» non ha una sede.** `config.utilities` non ha una colonna che lo dica. È Q-BP-7, decisa
  il 2027-01-02: nasce la colonna.
- **Il «da verificare» del §5-bis è in parte chiuso.** I builder ci sono: `dbops.fn_pgtap_crea_mondo_cliente`,
  `fn_pgtap_crea_emittente` (che accende già ogni utility ammessa), `fn_pgtap_crea_listino`, `fn_pgtap_crea_ordine`,
  `fn_pgtap_crea_lotto`, `fn_pgtap_crea_fattura`. Resta da leggere quali pgTAP coprono già il tratto dall'ordine alla
  fattura.
- **«Base» prova la parte comune.** Il caso che distingue è un'utility **creata nel test**, senza righe di seed: è
  quello che avrebbe mostrato il difetto dei tipi di listino. La prova li tiene tutti e due.

### 7.5 L'ordine del piano e la spia

- Q-BP-2, «pronto fin dove», si risponde bene solo sapendo che cosa ferma il preventivo, l'ordine e la fattura. Per
  questo il censimento viene **prima** delle domande: a Tid si chiede subito solo il via. ⚠️ L'ordine dei passi è
  quello del §7.7.
- Q-BP-3 (decisa il 2027-01-02: solo la pagina): un presidio conta le righe diverse dallo stato atteso. Un business acceso da poco è «non pronto» per un
  tempo normale, quindi la spia suonerebbe sempre. Se si vuole, va limitata a ciò che tace (Q-BP-4).

### 7.6 Trovato a margine

- ✅ **Guida `emittenti-fiscali`, §«Che cosa nasce insieme all'emittente»** (classe C): diceva che i registri delle
  fatture non nascono da soli. Aggiornata il 2027-01-02, anche nel «Vedi anche» e nelle buone pratiche.
- **R-BP-1, richiesta al team BE/FE** (classe B: l'operatore legge un messaggio falso). Il drawer dell'emittente mostra
  ancora l'avviso `amministrazione.emittenti_fiscali.avviso_registri`: «senza registri la prima fattura si ferma».
  Dal 2026-10-18 non è più vero. File: `frontend/src/amministrazione/components/EmittenteFiscaleDrawer.vue` (riga 330 e
  il commento sopra), `frontend/src/locales/it.json` e `en.json`. Da censire gli altri punti che ripetono la frase.
  Non dipende da questo brief: si può fare quando il BE/FE passa da lì.

### 7.7 Il piano a un passaggio (Tid, 2027-01-02)

> Tid: l'ordine si ottimizza per lo sviluppo, con pochi passaggi fra DB e BE; non c'è produzione.

Il lavoro passa di mano **una volta**: un giro DB, poi un giro BE/FE. Il «secondo giro» del §5-bis non è più un giro
a parte: la sua metà DB entra nel giro DB, la prova entra in coda al giro BE/FE. La decisione del 2026-12-29, «P-3
dopo la pagina», resta: dentro il giro BE/FE la prova si scrive dopo la pagina.

**Il giro DB**, nell'ordine:

1. il censimento, a partire dal §7.2: che cosa ferma il conto del cliente, il documento e la fattura, e che cosa
   dipende dal business;
2. in chat, Q-BP-1 (chi vede) e Q-BP-2 (fin dove): è una fermata della sessione, non un passaggio di mano;
3. i check puri estratti dai guard, coi guard ricreati sopra di loro (§7.3);
4. la lettura per azienda e business acceso: i blocchi, che decidono «pronto», e gli avvisi, a parte (Q-BP-4);
5. la colonna «supportato» su `config.utilities` (Q-BP-7), scrivibile dal pannello di configurazione;
6. i pgTAP, e la guida `tipo-di-business-utility` che nomina la pagina e la colonna.

**Ciò che il giro DB consegna, perché il BE/FE non debba tornare a chiedere:** la firma della lettura e le sue
colonne; l'elenco chiuso dei codici di blocco e di avviso, ognuno col suo messaggio; chi la può chiamare; il nome
della colonna e come si scrive; la richiesta R-BP-1 coi suoi file.

**Il giro BE/FE**, nell'ordine: la pagina; R-BP-1; la prova P-3 in un test Django, per ogni business con la colonna
accesa e per un'utility creata nel test (§7.4).

**Che cosa si accetta.** La colonna «supportato» nasce prima che qualcuno la legga, e resta senza lettore finché il
BE non scrive la prova. Se la prova trova che al database manca un pezzo, quello è un ritorno al DB: non si può
escludere, si riduce col contratto qui sopra.

## 8. Il giro DB: il censimento (2027-01-02)

> Tid dà il via il 2027-01-02. Questo è il passo 1 del §7.7. Nessun changeSet ancora.
>
> **Come è stato fatto.** Dal catalogo di dbdev (`pg_proc`, `pg_trigger`, `pg_constraint`), non dagli YAML: i corpi
> delle funzioni di `anagrafiche`, `config`, `vendite`, `script`, `pagamenti`, `magazzino` che sollevano un codice di
> configurazione mancante, e di quelle che nominano l'utility. **Il limite:** la ricerca parte dai codici d'errore e
> dalla parola «utility». Una regola scritta con un altro codice e senza nominare l'utility può essere sfuggita.

### 8.1 Due voci del §7.2 sono diverse da come erano scritte

**I ruoli ammessi.** Il §7.2 diceva «ferma, con `E_UTILITY_RUOLO_NON_AMMESSO`». È vero solo per il ruolo dell'azienda:

| Ruolo | Che cosa fa oggi il database | Da dove si legge |
| --- | --- | --- |
| L'azienda che emette (`EF`) | Ferma l'accensione del business sull'azienda. A business acceso non può più mancare: la riga della matrice non si spegne finché un'azienda lo gestisce (`E_UTILITY_EF_GESTITA`) | Il guard montato su `anagrafiche.emittenti_fiscali_utilities`; `config.trgfn_utilities_tipi_ruolo_guard_uscita_ef` |
| Il cliente (`CL`) | **Tace.** Nessun guard sulla nascita del conto: nel registro `dbops.automazione_guard_utility_tipo_ruolo` la riga di `anagrafiche.clienti` è spenta, e `anagrafiche.fn_crea_billing_account` non lo chiede. Il business sparisce dalla tendina, senza un messaggio | `anagrafiche.fn_utilities_emittente(azienda, 'CL')`, che la tendina legge |

Sulla pagina l'azienda che emette non è una voce: su un business acceso è sempre a posto. Il cliente è una voce, e la
funzione da chiamare c'è già.

**I tipi di listino ammessi.** Il §4 (Q-BP-4) li fa avviso perché «fermano la creazione di un listino, non la
fattura». Il modello dice di più:

- `catalogo.articoli.listino_tipologia_id` è obbligatorio: ogni articolo ha un tipo;
- su **offerta e contratto** un articolo entra in una riga solo se il suo tipo è ammesso per il business
  (`script.fn_check_riga_erogazione`, motivo `E_RIGA_TIPOLOGIA_FUORI_UTILITY`). Senza tipi ammessi non entra
  nessun articolo;
- su **preventivo, ordine e bolla** il tipo non si guarda (`script.fn_check_articolo_riga_su_contesto`).

Quindi un business senza tipi ammessi arriva alla fattura dall'ordine, ma non da un contratto. La guida lo dice già
(«gli articoli di quel tipo non entrano più in offerte e contratti nuovi»); il §4 non lo aveva contato. È la domanda
Q-BP-8.

La matrice è già letta in due posti, il guard dei listini e la check delle righe: l'estrazione del §7.3 ritira un
duplicato che c'è oggi, non ne previene uno futuro.

### 8.2 Che cosa può mancare a un'azienda con un business acceso

> ⚠️ **Corretto dal §9.5** (2027-01-02): la voce 5 non ferma il lotto, e le voci 3 e 4 fermano la prima fattura solo in
> parte. Il preventivo non si numera sui registri: non sta nella voce 4.

| # | Che cosa | Di chi è | Oggi | Chi risponde |
| --- | --- | --- | --- | --- |
| 1 | Il ruolo cliente non è ammesso per il business | business | tace: il business non si può scegliere creando il conto | `anagrafiche.fn_utilities_emittente(azienda, 'CL')`: c'è |
| 2 | Nessun tipo di listino ammesso | business | ferma il listino e le righe di offerta e contratto | Nessuna funzione: la regola è nel corpo di un trigger e di una check. Da estrarre |
| 3 | Un registro delle fatture manca per una coppia tipo documento e natura | azienda | ferma l'emissione (`E_CONFIG_MANCANTE`, da `vendite.fn_get_registro_id`) | `vendite.fn_coppie_fattura_scoperte(azienda)`: c'è, ma guarda solo il registro comune a tutte le utility |
| 4 | Il registro di un'altra famiglia (preventivo, ordine, bolla, commessa) manca | azienda | ferma la nascita del documento (`E_CONFIG_MANCANTE`, da `vendite.fn_get_registro_documento`) | `vendite.fn_lookup_registro_documento`: c'è |
| 5 | Un passo della fatturazione **scritto per il business** nomina un processo senza la sua regola di ripresa | business | ferma il lotto (`E_CONFIG_MANCANTE`, da `vendite.fn_get_pipeline_task_policy`) | Nessuna funzione: da estrarre |
| 6 | Nessun listino con un prezzo | azienda e business | tace | Nessuno: regola nuova della pagina (§7.3) |

Sulle voci 3, 4 e 5, che il §7.1 dava per impossibili:

- i registri nascono con l'azienda, e le coppie nuove si coprono da sole (trigger su `config.tipi_doc_fiscale` e
  `config.nature_doc_fiscale`). Ma dopo la nascita si possono perdere, in due modi diversi. Il registro di
  un'**altra famiglia** si può spegnere finché non ha documenti, e `vendite.fn_lookup_registro_documento` guarda solo
  quelli accesi. Il registro delle **fatture** non si spegne finché ha dei collegamenti (il trigger lo rifiuta), e
  `vendite.fn_lookup_registro_id` guarda i collegamenti: la coppia manca quando si toglie il **collegamento**;
- i passi comuni hanno il ripiego. Una riga di `vendite.fatturazione_pipeline` con l'utility valorizzata vince sul
  comune, e niente lega i processi che nomina alle righe di `vendite.fatturazione_pipeline_task_policy`.

### 8.3 Che cosa non è una voce, e perché

| Che cosa | Perché resta fuori |
| --- | --- |
| La valuta | `anagrafiche.emittenti_fiscali.valuta_id` è obbligatoria: la catena conto, azienda, gestore si ferma sempre all'azienda |
| Stati, nature del documento, sorgenti, causali, tipi di fondo | Sono seed di catalogo dell'installazione, uguali per ogni azienda e business. Se mancano è rotta l'installazione |
| Arrotondamenti e fattura minima | Hanno il ripiego sull'utility (`anagrafiche.fn_parametri_importo_utility`) |
| Il paese dell'azienda (`E_IVA_PAESE_NON_IMPLEMENTATO`) | È un limite del programma, non una configurazione che manca |
| Indirizzi del cliente, termini di pagamento, contatore, tipo e classe del contratto | Sono dati del cliente o del documento: li dice il documento quando nasce |
| I parametri dell'iscrizione (`iscrizione_categoria_cliente`, `iscrizione_fatturazione_ordini`) | Fermano l'iscrizione da sé, non la fattura. Riguardano solo un business aperto all'iscrizione: fuori da questo brief |
| `E_UTILITY_NON_GESTITA` | Sono le FK verso `anagrafiche.emittenti_fiscali_utilities`: su un business acceso sono soddisfatte (Q-BP-5) |

### 8.4 Le guide, dopo il censimento

`scripts/guide_coinvolte.py` sugli oggetti del §7.2 (2027-01-02): cinque guide.

| Guida | Esito |
| --- | --- |
| tipo-di-business-utility | ✅ Era indietro su un punto: al passo 2 diceva «se manca, nessuno può trattarlo», senza distinguere l'azienda (fermata) dal cliente (il business sparisce dalla tendina). Aggiornata il 2027-01-02, con la lettura e la colonna «supportato» |
| emittenti-fiscali | Coerente, dopo la correzione del §7.6. Riletta il 2027-01-02 con la voce 3 scritta. Il suo «un'azienda con qualcosa di collegato non si spegne, si ritira» ha corretto la lettura: le aziende ritirate non compaiono |
| generazione-cliente, gestione-delle-istanze-utility | Coerenti: parlano di `richiede_pdp`, che non cambia. «Supportato» non tocca la nascita del cliente |
| gestione-magazzino | Nomina il precedente. Coerente: non si tocca |

`script.fn_check_listino_documento` non è citata da nessuna guida: è un dettaglio interno, non un concetto.

### 8.5 Le domande per Tid, col censimento in mano

Tutte decise da Tid il 2027-01-02, in chat.

- **Q-BP-1 — Chi la vede.** ✅ Il super admin, per tutte le aziende, e l'amministratore dell'azienda, per le sue e in
  sola lettura.
- **Q-BP-2 — «Pronto» fin dove.** ✅ Fino alla prima fattura. Dal censimento: fra «primo documento» e «prima
  fattura» la differenza sono le voci 3 e 5 del §8.2; le altre fermano già il primo documento.
- **Q-BP-8 — I tipi di listino.** ✅ **Blocco.** Corregge Q-BP-4 su questo punto: fermano ogni riga di offerta e di
  contratto (§8.1), che è una strada verso la fattura. Fra gli avvisi resta solo «nessun listino con un prezzo».
- **Q-BP-9 — Il ruolo cliente che manca.** ✅ **Blocco.** L'operatore non può creare il conto. Precisa Q-BP-4: è un
  blocco ciò che impedisce di arrivare alla fattura, con un errore oppure senza.
- **Q-BP-10 — I registri spenti e i passi senza regola** (voci 3, 4, 5). ✅ Entrano tutti e tre, come blocchi.
  ⚠️ Corretta da Tid il 2027-01-02 (§9.5): la voce 5 è un avviso, le voci 3 e 4 si dividono.
- **Q-BP-7, seguito — Chi nasce «supportato».** ✅ Solo `BASE`. La colonna nasce spenta; gli altri business si
  accendono quando la prova P-3 li copre.

**Quindi:** ~~cinque blocchi (voci 1 … 5 del §8.2) e un avviso (voce 6)~~ quattro blocchi e quattro avvisi (§9.5).

## 9. Il giro DB: che cosa c'è, e il contratto per il BE/FE (2027-01-02)

### 9.1 I changeSet

| Numero | Che cosa |
| --- | --- |
| `20261230-44` | La colonna `config.utilities.supportato`, `boolean`, obbligatoria, spenta alla nascita |
| `20261230-45` | `config.fn_tipologia_listino_ammessa(utility, tipo)`: la sede unica della matrice dei tipi di listino |
| `20261230-46`, `-47` | Il guard dei listini e la check delle righe ricreati sopra di lei: le due copie sono ritirate. Nel `-46` entra anche la richiesta DB-8 del brief [tipi di listino](brief-db-be-fe-tipi-di-listino-per-utility.md) §6-ter (via di Tid): un listino si salva anche rimandando la stessa coppia, col tipo spento |
| `20261230-48` | `vendite.fn_lookup_pipeline_task_policy`: cerca la regola di ripresa, non solleva |
| `20261230-49`, `-50` | Le due funzioni che sollevano, ricreate sopra il lookup |
| `20261230-51` | `vendite.fn_pipeline_processi_senza_policy(utility)` |
| `20261230-52` | `vendite.fn_coppie_fattura_scoperte` prende anche l'utility, in coda e facoltativa: senza, risponde come prima |
| `20261230-53` | `vendite.fn_famiglie_senza_registro(azienda, utility)` |
| `20261230-54` | `vendite.fn_business_ha_listino_con_prezzo(azienda, utility)` |
| `20261230-55` | **`anagrafiche.fn_business_pronto(azienda)`**, la lettura |
| `20261230-56` | `supportato` acceso su `BASE` |

Due scelte fatte scrivendo:

- **`supportato` si accende con un aggiornamento una tantum, non ricaricando il CSV.** `config.utilities` si modifica
  dal pannello: un mirror che si rilancia a ogni ritocco del file riscriverebbe le scelte dell'installazione. Il CSV
  porta la colonna per il database ricostruito da zero.
- **Le aziende ritirate non compaiono.** Lo ha trovato il pgTAP: un'azienda con dei business non si può spegnere, si
  ritira, e su una ritirata non nasce più niente. La prima stesura la dava pronta.

### 9.2 Che cosa è provato, e che cosa no

Sullo scratch, come proprietario e in transazione annullata:

- il lotto si esegue per intero; `anagrafiche/test-business-pronto-v1` passa, 29 su 29;
- gli otto pgTAP che toccano le funzioni ricreate danno lo stesso esito con e senza il lotto (dopo le correzioni del §9.5
  rilanciati i sei più vicini, stesso esito). I due rossi di
  `config/test-tipi-listino-utility-v1` (3 e 16) ci sono anche senza: la sua testata li dà per rossi da proprietario. I suoi casi nuovi, 31 … 33, provano la
  DB-8: il 31 è rosso senza il lotto e verde con.

✅ **Dopo l'apply** (Tid, 2027-01-02): i pgTAP sono verdi, e la doc auto-generata è rigenerata.

**Non ancora provato:** il caricamento del CSV con la colonna nuova su un database da zero, che prova la CI.

### 9.3 Il contratto per il BE/FE

**La lettura.** `anagrafiche.fn_business_pronto(p_emittente_soggetto_ruolo_id bigint DEFAULT NULL)`: senza parametro dà
tutte le aziende di chi chiama. Una riga per azienda in uso e business che gestisce, già in ordine di codice:

| Colonna | Tipo | Che cos'è |
| --- | --- | --- |
| `emittente_soggetto_ruolo_id`, `emittente_codice` | bigint, testo | L'azienda |
| `utility_id`, `utility_codice`, `utility_descrizione` | intero, testo, testo | Il business |
| `supportato` | boolean | La colonna di `config.utilities` |
| `pronto` | boolean | Nessun blocco. Gli avvisi non lo cambiano |
| `blocchi`, `avvisi` | jsonb | Elenchi di `{reason, reason_key, dettaglio}`, `[]` se vuoti |

Il perimetro lo applica la funzione, dall'utente di sessione: tutte le aziende per il super admin, le sue per
l'operatore, nessuna riga senza utente. Il BE non lo rifà. Un'azienda fuori perimetro dà zero righe, non un errore.

**I codici, elenco chiuso.** Le `reason_key` sono nuove: la frase la scrive il FE in `it.json` e `en.json`. Il testo
qui è una proposta.

| `reason` | `reason_key` | `dettaglio` | Frase proposta |
| --- | --- | --- | --- |
| `RUOLO_CLIENTE_NON_AMMESSO` | `anagrafiche.business_pronto.blocco_reason.ruolo_cliente_non_ammesso` | `{ruolo}` | Il ruolo cliente non è ammesso per questo business: creando un conto non si può scegliere. Si ammette dalla matrice Utilities/Ruoli. |
| `NESSUN_TIPO_LISTINO` | `anagrafiche.business_pronto.blocco_reason.nessun_tipo_listino` | `{}` | Nessun tipo di listino è ammesso: non si può creare un listino, né mettere un articolo in un'offerta o in un contratto. Si ammette dalla matrice Utility/Tipi di listino. |
| `REGISTRO_FATTURE_MANCANTE` | `anagrafiche.business_pronto.blocco_reason.registro_fatture_mancante` | `{coppie: [{tipo_doc_fiscale_id, tipo_documento, natura_doc_id, natura}]}` | La fattura non ha un registro che la numeri per questi tipi di documento. Si collega dai registri di numerazione dell'azienda. |
| `REGISTRO_DOCUMENTO_MANCANTE` | `anagrafiche.business_pronto.blocco_reason.registro_documento_mancante` | `{famiglie: [{famiglia_documento, descrizione}]}` | Questi documenti, che portano alla fattura, non hanno un registro acceso. Si accende dai registri di numerazione dell'azienda. |
| `NESSUN_LISTINO_CON_PREZZO` (avviso) | `anagrafiche.business_pronto.controllo_avviso.nessun_listino_con_prezzo` | `{}` | Nessun listino in vigore ha un articolo: il programma non ha un prezzo da proporre. |
| `REGISTRO_NOTE_MANCANTE` (avviso) | `anagrafiche.business_pronto.controllo_avviso.registro_note_mancante` | `{coppie: [{tipo_doc_fiscale_id, tipo_documento, natura_doc_id, natura}]}` | Queste note non hanno un registro che le numeri. Si collegano dai registri di numerazione dell'azienda. |
| `REGISTRO_SUCCESSIVO_MANCANTE` (avviso) | `anagrafiche.business_pronto.controllo_avviso.registro_successivo_mancante` | `{famiglie: [{famiglia_documento, descrizione}]}` | Questi documenti, che vengono dopo la fattura, non hanno un registro acceso. |
| `PASSO_FATTURAZIONE_SENZA_REGOLA` (avviso) | `anagrafiche.business_pronto.controllo_avviso.passo_fatturazione_senza_regola` | `{processi: [{pipeline_id, task_code}]}` | Questi processi di fatturazione non hanno la regola di ripresa: la loro corsa non resta registrata, e a un rilancio il programma non sa se saltarli o riprenderli. |

**La colonna «supportato».** Si scrive dal pannello di configurazione, che la trova da sé. Al FE serve solo
l'etichetta, `config_panel.campi.supportato`, accanto a `config_panel.campi.richiede_pdp`. La prova P-3 legge
`config.utilities WHERE supportato`.

**Da fare, nell'ordine:**

- [ ] l'endpoint di sola lettura e la pagina, con le otto frasi in `it.json` e `en.json`;
- [ ] l'etichetta `config_panel.campi.supportato`;
- [ ] R-BP-1, l'avviso del drawer dell'emittente (§7.6);
- [ ] la prova P-3 (§5-bis, §7.4): ogni business con `supportato` acceso, e un'utility creata nel test.

⚠️ `vendite.fn_resolve_lotto_task_execution_mode`, che il BE chiama da `backend/apps/vendite/db/pipeline_repository.py`,
è ricreata con la stessa firma e le stesse colonne: il BE non cambia niente.

⚠️ **Le otto `reason_key` e la doc auto-generata.** `scripts/check_i18n_keys.py` legge le chiavi dalla doc: appena è
rigenerata con questa funzione diventa rosso, finché le frasi non sono in `it.json` e `en.json`. È la prima cosa da fare
nel giro BE/FE.

### 9.4 La domanda per Tid

- **Q-BP-11 — Con quale permesso l'amministratore dell'azienda apre la pagina.** Q-BP-1 dice «super admin e
  amministratore dell'azienda», ma nel modello dei permessi il secondo non esiste: c'è il super admin, e ci sono gli
  operatori coi loro livelli per area. **Proposta:** il livello `TUTTO` sull'area `config`. È chi configura, e non
  nasce un profilo nuovo. Finché non è decisa la pagina può nascere per il solo super admin: il perimetro è già nella
  funzione, e aprirla dopo cambia solo il cancello del BE.

### 9.5 La verifica del giro DB (2027-01-02)

**Due decisioni di Tid**, in chat, che correggono Q-BP-10:

| Che cosa | Perché | Ora |
| --- | --- | --- |
| Un processo senza regola di ripresa | Non ferma il lotto. L'esecutore (`pipeline_step_executor.py`, `_run_task`) chiede il modo di esecuzione solo se la regola c'è; senza, esegue il processo e non ne registra la corsa. La guida `fatturazione` lo diceva già, e qui non era stata letta | Avviso |
| I registri delle note, del reso e della distinta di incasso | Vengono dopo la prima fattura, e «pronto» arriva fin lì (Q-BP-2) | Avvisi |

Le famiglie che vengono dopo la fattura sono un elenco chiuso nella lettura: una famiglia nuova è un blocco finché
qualcuno non dice il contrario.

**Corretto nello stesso giro:** il `COMMENT` e i tipi ancorati di `-49` e `-50`; `IF EXISTS` nel `-52`; il lookup del `-48` nel
presidio `vendite/test-srf-una-riga-rows-v1`; il caso 8 del pgTAP, che passava a vuoto; i casi nuovi 27 e 28; sette pagine
`manual/`: `config/utilities`, `config/listini_tipologie_utilities`, `script/fn_check_riga_erogazione` e, in `vendite`,
`fn_coppie_fattura_scoperte`, `trgfn_listini_guard_tipologia_utility`, `fn_get_pipeline_task_policy`,
`fn_resolve_lotto_task_execution_mode`. `vendite/manual/listini` l'ha riscritta
la sessione della revisione di `vendite`.

**Guide verificate in più:** `fatturazione` (coerente: era il brief a contraddirla) e `numerazione-documenti-e-codici`
(coerente: il preventivo non sta sui registri).

---

{% include-markdown "signature-core.md" %}
