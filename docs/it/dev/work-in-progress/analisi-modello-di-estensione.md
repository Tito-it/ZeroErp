# Analisi del modello — L'estensione: come un modulo o un cliente aggiunge senza toccare il nucleo

> **Che cos'è:** l'analisi di un modello, senza codice. Dice che cosa esiste già, che cosa manca e quali
> decisioni servono.
> **Chi scrive:** sessione DB (`dev/db-tid`), su richiesta di Tid.
> **Aperta il** 2026-12-29 · **Ultima revisione:** 2026-12-29

## ⏭️ Chi riparte — aggiornato al 2026-12-29

**Riparte: Tid, col via. Tutto è deciso: le linee, la rilettura critica, Q-1 riscritta e le sei proposte. P-6 è decisa,
P-2 e P-3 sono tenute in un brief loro, P-1, P-4 e P-5 sono rimandate col ragionamento scritto. Nessuno sviluppo è iniziato.**

⭐ **2026-12-29, le decisioni di Tid.** D-ME-1, D-ME-2 e D-ME-3 sono prese come raccomandate. In più **D-ME-4**:
un modulo è la **versione di ZeroErp per un tipo di business**, e il tipo di business è l'**utility**. La prima
stesura leggeva «utility» come fornitura di gas, luce e acqua, e chiedeva se il gas fosse un modulo o nucleo:
domanda chiusa. Lo stesso giorno Tid accetta le proposte di Q-1 e Q-2, **da approfondire** prima di costruire, e
l'utility ha la sua guida: [tipo-di-business-utility](../../guide/tipo-di-business-utility.md).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ Tid | D-ME-1 … D-ME-4 (2026-12-29) | §4 | — |
| 1-bis | ✅ Tid | Q-R-2 … Q-R-5, come raccomandate (2026-12-29) | §9.1 | — |
| 1-ter | ✅ Tid | Q-R-1: B2, il modulo dichiara per quali business vale e si accende azienda per azienda (2026-12-29) | §9.1 | — |
| 1-quater | ✅ Tid | Q-1-a: B, un modulo si spegne, con la conferma chiesta più volte. Q-1-b: A, il modulo si controlla da sé (2026-12-29) | §9.5 | — |
| 1-quinquies | ✅ sessione DB | Q-1 riscritta (2026-12-29) | §4 | — |
| 2 | Tid e sessione DB | L'approfondimento di Q-2 (le varianti dell'articolo): la linea è accettata. È uno sviluppo a sé | §4 | quando riparte Tid |
| 2-bis | ✅ Tid | P-6: sì, ogni tabella di un modulo dichiara quali vesti la leggono; senza dichiarazione, solo l'operatore (2026-12-29) | §4-ter | — |
| 2-ter | ⏸️ Tid | P-1: non adesso. Il ragionamento e la forma con cui riaprirla sono scritti (2026-12-29) | §4-ter | una seconda caratteristica del business |
| 2-quater | ✅ Tid | P-2: sì, in [un brief suo](brief-db-be-fe-business-pronto.md) (2026-12-29) | §4-ter | — |
| 2-quinquies | ✅ Tid | P-3: sì, dopo P-2, nello stesso brief (2026-12-29) | §4-ter | — |
| 2-sexies | ⏸️ Tid | P-4: non adesso. Il ragionamento è scritto (2026-12-29) | §4-ter | due business veri configurati a mano |
| 2-septies | ⏸️ Tid | P-5: non adesso. Il ragionamento è scritto (2026-12-29) | §4-ter | P-2, P-3 e P-4 |
| 3 | sessione DB | La regola del contratto pubblico, scritta. L'elenco e il suo presidio nascono col primo modulo (Q-R-3) | §5, passi 1 e 2 | il via di Tid |
| 4 | sessione DB, poi BE/FE | Il posto dei moduli, col primo modulo vero | §5, passo 2 | L'approfondimento di Q-1 e la scelta del primo modulo |
| 5 | chi chiude | Le regole decise passano in una guida, questa pagina in `work-done/` | — | 2 … 4 |

**Decisioni aperte di Tid:** nessuna.
**Da committare:** questo documento, con la rilettura critica del §9, la sua riga in `.codex/PROJECT_CONTEXT.md` e il brief nuovo
`brief-db-be-fe-business-pronto.md`.

---

## 1. La domanda

Un cliente chiede tre cose sull'ordine di vendita: il campo «codice cantiere», obbligatorio per gli enti
pubblici, e un'approvazione sopra 10.000 €. Un altro vuole la fatturazione del gas.

**Chi le costruisce, dove le mette, e che cosa succede al prossimo aggiornamento di ZeroErp?**

Se finiscono nel nucleo, valgono per tutti. Se il cliente modifica la sua copia, il primo rilascio che
ricrea la stessa funzione cancella la modifica senza avvisare. Serve una terza strada: un posto dove
aggiungere, e un elenco di ciò che il nucleo promette di non rompere.

Quattro parole, usate sempre con questo significato:

- **nucleo**: ciò che ZeroErp rilascia a tutti;
- **utility**: il **tipo di business** (gas, energia, calzaturiero, mobilificio, ferramenta, negozio). È una riga di
  `config.utilities`, e «Base» è il commercio generico;
- **modulo**: la parte verticale di una o più utility, con tabelle e regole sue;
- **personalizzazione**: ciò che vale per una sola installazione.

## 2. Che cosa esiste già

⭐ **Il modello dei moduli in buona parte c'è.** È nato per i domini interni: chi sta a valle si iscrive, chi
sta a monte non lo nomina.

| Strato | Che cosa si estende | Come | Un modulo lo può usare oggi? |
| --- | --- | --- | --- |
| Configurazione | Parametri, mail, liste, preset | Cascata dei parametri; seed di primo impianto, coi campi divisi fra programma e installazione | ✅ |
| Tipo di business | Listini, contratti, registri, uso della fornitura, arrotondamenti, obbligo del contatore | La riga in `config.utilities`, e quali utility gestisce ogni azienda in `anagrafiche.emittenti_fiscali_utilities` | ✅ |
| Tipo di business | La pipeline di fatturazione | Una pipeline per utility, con ripiego su quella comune; ogni passo nomina la sua versione (`implementation_key`) | 🟡 La scelta è a dato, ma la classe della versione va scritta in `vendite` |
| Processi | Workflow delle pratiche | Edizione propria per azienda, versionata, coi parametri dell'handler | ✅ |
| Backend | Handler delle pratiche, coda lavori, dati delle stampe | Il dominio si registra da `AppConfig.ready()` | ✅ |
| Backend | Sorgenti delle commesse, passi della fatturazione | Dizionari scritti dentro `vendite` (`commesse_service.py`, `pipeline_step_executor.py`) | ❌ Vanno modificati nel nucleo |
| Frontend | Sezioni di un drawer, azioni di riga, badge | `contribuisci(PUNTI_ESTENSIONE.…)` dal proprio `iscrizioni.js`, caricato senza nominarlo | ✅ Dove il punto esiste. L'ordine non ne ha |
| DB | Audit, `tx_id`, guard di stato attivo, storico | Il framework delle automazioni, per schema in ambito e per registro | ✅ Con una riga nei CSV del nucleo |
| DB | Tipo di documento d'origine | Una riga in `config.sorgenti`; il lato «in uscita» si monta da solo | ✅ Con una riga nei CSV del nucleo |
| DB | Una regola in più su un verbo del nucleo | — | ❌ |
| DB | Una colonna in più su una tabella del nucleo | — | ❌ |

Nel frontend il verso delle dipendenze è una regola con un cancello in CI (Tid, 2026-09-26). Nel DB la stessa
regola è presidiata per un caso solo: il registro di magazzino non nomina i suoi consumatori
(`dbops.vw_magazzino_dipendenze_inverse`).

## 3. Che cosa manca

- **M-1. Il posto.** App Django, rotte e cartelle delle migrazioni sono elencate nel nucleo. Un modulo oggi
  nasce per forza dentro il repository di ZeroErp.
- **M-2. Il contratto.** Nessuna pagina dice quali verbi, viste e registri restano stabili. Un modulo può
  chiamare qualunque funzione, e nessuno sa che rinominarla lo rompe.
- **M-3. Le righe di un modulo nei registri del nucleo.** Un modulo deve aggiungere righe a `config.sorgenti`,
  all'ambito delle automazioni, ai codici d'errore, alle liste. La regola «una tabella, un CSV» (Tid,
  2026-09-18, linee guida SQL §11) lo obbliga a scrivere nel CSV del nucleo.
- **M-4. Il campo.** «Codice cantiere» passa oggi da migrazione, repository, contratto, form e traduzioni,
  tutti del nucleo.
- **M-5. La regola.** Non c'è un aggancio con cui un modulo ferma la conferma di un ordine.

⚠️ **Il limite da conoscere.** Le migrazioni girano come `zeroerp_owner`, che possiede tutto. Il DB quindi
**non può impedire** a un modulo di modificare un oggetto del nucleo: il contratto si presidia, non si impone.

⚠️ **Precisato il 2026-12-29 (Q-R-4, §9.1):** è una scelta, non un limite. Finché i moduli li scriviamo noi basta il
presidio; col primo modulo di terzi si studia un ruolo del database per modulo.

## 4. Le decisioni

### D-ME-4 — Il modulo segue l'utility ✅ Tid, 2026-12-29

La decisione non è nuova: completa quella scritta nella pagina di
[config.utilities](../../dbzero/config/manual/utilities.md): ogni riga è un tipo di business, con una parte comune e,
dove serve, un modulo verticale.

> **ZeroErp è uno. L'utility dice per quale business lavora, e ogni business prende la parte comune più la
> versione sua, dove ne serve una.**

Che cosa ne discende:

- **Non ogni utility ha un modulo.** Una ferramenta può essere una riga in `config.utilities` con listini,
  registri e workflow suoi: solo configurazione. Il modulo nasce quando serve un **comportamento** diverso.
- **Un'azienda può avere più utility**, e quindi più versioni insieme: gas e negozio, ognuno con la sua pipeline.
- **Il codice comune non chiede «sei gas?».** Chiede qual è la versione per quell'utility, e se non ce n'è una usa
  quella comune. È la forma che la pipeline di fatturazione ha già.
- **Gas, energia e acqua sono moduli**, e il §8.1 del
  [modello utilities](fatturazione-modello-utilities-gas-ee-idrico.md) va letto così: le versioni `gas_v1`,
  `energia_v1` e `idrico_v1` stanno nel modulo e si iscrivono, non dentro `vendite`.

| Business | Che cosa ha di suo | Basta la configurazione? |
| --- | --- | --- |
| Negozio, ferramenta | Listini, unità di misura, vendita al banco | In gran parte sì; la vendita al banco va progettata |
| Calzaturiero | Taglie, colori, stagioni | No: Q-2 |
| Mobilificio | Finiture, misure, montaggio, produzione su commessa | No: Q-2 per finiture e misure, un modulo per la produzione |
| Gas, energia, acqua | Letture, componenti tariffarie, accise | No: un modulo |

⚠️ La colonna «che cosa ha di suo» viene dalla conoscenza generale dei settori, non da un'analisi: la conferma chi
quel business lo conosce.

### Q-1 — Come un modulo si lega alle aziende e ai business ✅ Tid, 2026-12-29: riscritta dopo l'approfondimento

> Riscritta il 2026-12-29 con le decisioni Q-R-1 (B2), Q-R-2, Q-1-a e Q-1-b. Il ragionamento e le strade scartate sono
> nel §9.1 e nel §9.5. Nessun oggetto qui sotto esiste ancora.

**Che cosa dichiara un modulo**, in un registro del nucleo che riempie col suo CSV:

1. il suo **codice** e la sua descrizione;
2. **per chi vale**: per tutti, oppure per un elenco di business (utility);
3. il suo **schema**, che è anche la sua area funzionale nei permessi.

**Un modulo si accende azienda per azienda.** Lo accende il super admin, come oggi accende un business. Un modulo di
business si accende solo dove l'azienda tratta almeno uno dei suoi business. Trattare il business **non basta** ad
avere il modulo: senza, quell'azienda lavora con la parte comune.

**Le tre domande, e chi risponde.**

| La domanda | La risposta |
| --- | --- |
| Il modulo è acceso per questa azienda? | C'è la riga azienda-modulo |
| Questo operatore lo vede? | Il modulo è acceso **e** la sua area non è bloccata per l'operatore. Appena acceso non lo vede nessuno, finché un profilo non dà l'area: è il default prudente di ogni area |
| Vale per questo documento? | Il modulo è acceso per l'azienda del documento **e**, se vale per alcuni business, il business del documento è fra quelli |

- **Il menu** e le pagine del modulo guardano l'azienda e l'area. **Le sezioni dentro un documento e le regole**
  guardano il documento (Q-R-2).
- **«Per tutti» vuol dire che il modulo non guarda il business**: agisce anche su un documento senza business, come la
  bolla senza cliente. Un modulo di business quel documento lo salta.
- **Le risposte le dà il nucleo**, con due funzioni dell'elenco pubblico: «acceso per l'azienda?» e «vale per questo
  documento?». Backend e frontend le leggono, non le ricalcolano.

**Un modulo acceso si può spegnere** (Q-1-a). Lo spegne il super admin, e l'interfaccia chiede la **conferma più di una
volta** (Tid, 2026-12-29): quante volte e in che forma si decide costruendo, ed è una richiesta al team BE/FE. A modulo
spento le sue schermate e le sue regole si fermano per quell'azienda; i dati che ha scritto restano dove sono, e
tornano se lo si riaccende. È diverso dal business, che non si spegne: il nucleo non sa se un modulo ha già dati suoi,
quindi non può copiarne la regola.

**Il modulo si controlla da sé** (Q-1-b). Le righe che un modulo aggiunge ai registri comuni (i passi della
fatturazione, un tipo di pratica, una lista) valgono per tutta l'installazione, e il nucleo non le nasconde. Ogni pezzo
del modulo chiede per prima cosa «sono acceso qui?»:

- un **verbo** del modulo rifiuta;
- un **passo della fatturazione** del modulo lascia fare a quello comune. Serve per due aziende con lo stesso business
  e il modulo acceso su una sola: i passi si scelgono per business, non per azienda;
- una **riga di solo dato** (un tipo di pratica in un elenco) si vede anche dove il modulo è spento, ma non fa niente.
  È un difetto d'aspetto, accettato: il nucleo impara a nasconderla, registro per registro, solo dove pesa.

**Che cosa si riusa**, senza inventare niente: la forma con cui un business si accende su un'azienda
(`anagrafiche.emittenti_fiscali_utilities`), le aree funzionali coi loro livelli (`config.aree_funzionali`), la voce
di menu che chiede un'area, il contributo che decide da sé se mostrarsi.

**Le vesti del portale** (P-6, decisa il 2026-12-29, §4-ter): ogni tabella del modulo dichiara se la leggono anche il
cliente e il fornitore, ciascuno per le righe sue; senza dichiarazione la legge solo l'operatore.

**Rimandata:** P-1, il business fatto di
caratteristiche, è decisa «non adesso» (Tid, 2026-12-29). Il ragionamento, e la forma
con cui riaprirla, sono nel §4-ter.

> ⚠️ **La prima stesura, superata il 2026-12-29.** «Il modulo dichiara le utility che serve, più d'una se occorre, in
> un registro del nucleo. Un'azienda vede un modulo se gestisce una di quelle utility: menu, rotte e punti di estensione
> leggono la stessa risposta.» Superata in tre punti: il modulo può valere per tutti (Q-R-1), si accende azienda per
> azienda e non da sé (Q-R-1), e le risposte sono due, una per l'azienda e una per il documento (Q-R-2). Resta vero che
> un campo `modulo` sull'utility non basta, perché un'utility può volerne due.

### Q-2 — Le varianti dell'articolo (taglia, colore, finitura) ✅ Tid, 2026-12-29: nucleo, da approfondire

Calzaturiero e mobilificio le chiedono tutti e due, e qui l'utility **non aiuta**: `catalogo.articoli` non ha
un'utility, un articolo è di tutti. Le varianti toccano inoltre magazzino, listini e righe dei documenti.

**Proposta: nucleo.** Due business con lo stesso bisogno sono la regola del 2, e una variante fatta da un modulo
dovrebbe cambiare tabelle non sue, contro la regola di fondo. Il nucleo dà il meccanismo; quali assi esistono
(taglia e colore, oppure finitura e misura) è configurazione. È uno sviluppo a sé, da non aprire qui.

### La regola di fondo

> **Un'estensione può aggiungere o vietare. Non può spegnere un controllo del nucleo, né riscrivere un suo
> oggetto.**

È il principio 4 dello Sviluppo Concentrico (gli anelli esterni conoscono gli interni, mai il contrario),
portato fuori dal repository. Le tre decisioni qui sotto la danno per buona.

### D-ME-1 — Dove vive un modulo ✅ Tid, 2026-12-29: B come forma, A come partenza

| Strada | Pro | Contro |
| --- | --- | --- |
| A. Nel repository, come i domini di oggi | Nessun lavoro; una CI sola | Ogni cliente porta i moduli di tutti; un terzo non può averne uno suo |
| **B. In un pacchetto suo: schema, app Django, cartella frontend e changelog propri** | Il nucleo si aggiorna da solo; il modulo ha una vita sua | Va costruito il punto di aggancio nei tre strati |
| C. Una copia di ZeroErp per cliente | Libertà totale | È il problema da evitare |

**Raccomandazione: B come forma, A come partenza.** Il primo modulo nasce nel repository, ma già con la forma
di B: niente fuori dal suo schema, dalla sua app e dalla sua cartella. Spostarlo fuori diventa un trasloco, non
una riscrittura.

Tre conseguenze, accettate con la decisione:

1. **L'ordine del rilascio.** Oggi i changeSet seguono una linea del tempo sola. Un changelog a parte gira dopo
   il nucleo e prima della convergenza `ci_apply`, che deve montare i trigger anche sulle tabelle del modulo.
   Su un database da zero il modulo trova il nucleo **già finito**: una sua migrazione vecchia, che nomina una
   funzione poi ritirata, fallisce. Per questo D-ME-1 non sta in piedi senza D-ME-2.
2. **I CSV (M-3).** Serve un'eccezione alla regola del 2026-09-18: un modulo ha un CSV suo per le **sole righe
   sue**, riconoscibili dal prefisso del codice, mai con un `id` esplicito che possa scontrarsi. La ragione
   della regola resta: due CSV non scrivono mai la stessa riga. ⚠️ È una modifica alla decisione del 2026-09-18:
   la sezione delle linee guida si aggiorna col passo 2.
3. **Il perimetro.** Una tabella del modulo coi dati di un'azienda porta la sua policy RLS: il framework non la
   scrive. Il presidio del perimetro deve vedere anche gli schemi dei moduli.

I due dizionari chiusi del §2 diventano registri a cui il modulo si iscrive, come quello delle pratiche.

### D-ME-2 — Che cosa è pubblico ✅ Tid, 2026-12-29: B

| Strada | Pro | Contro |
| --- | --- | --- |
| A. Tutto è pubblico | Niente da scrivere | Ogni rinomina rompe qualcuno: il nucleo si congela |
| **B. Un elenco breve; tutto il resto è interno e può cambiare** | Il nucleo resta libero dove non ha promesso niente | L'elenco va tenuto, e un modulo può aver bisogno di altro |

**Raccomandazione: B.** Un oggetto entra nell'elenco **quando un consumatore reale lo chiede** (principio 7), non
perché potrebbe servire. I candidati, da confermare col primo modulo:

| Serve per | Candidato |
| --- | --- |
| Il permesso di un verbo | `script.fn_guard_azione`, `script.fn_guard_livello` |
| Dichiarare da dove nasce una riga | `script.fn_sorgente_provenienza`, `config.sorgenti` |
| Portare un lavoro in fattura | `vendite.fn_get_or_create_commessa`, `vendite.fn_upsert_commessa_attivita` |
| Chiedere l'IVA di una riga | `vendite.fn_resolve_iva_riga` (mai la variante `_it`) |
| Muovere merce | `magazzino.fn_scrivi_movimento` |
| Agganciarsi alle schermate e ai processi | `PUNTI_ESTENSIONE`, i `register_*` del backend |

Che cosa vuol dire «pubblico», in pratica:

- la firma e il significato non cambiano in un rilascio ordinario;
- per cambiarli nasce l'oggetto nuovo **accanto** al vecchio, che si ritira con una data annunciata;
- un controllo in CI confronta le firme dell'elenco con quelle vive e diventa rosso se una cambia;
- un secondo controllo, sul modello di quello del magazzino, trova un modulo che usa un oggetto fuori elenco.

### D-ME-3 — Come si aggiunge un campo ✅ Tid, 2026-12-29: il criterio ora, C più avanti

| Strada | Quando va bene | Limite |
| --- | --- | --- |
| A. Una colonna del nucleo | Il campo serve a tutti | Il nucleo cresce con le richieste di ciascuno |
| **B. Una tabella del modulo, uno a uno con la madre** | Il campo ha una **regola** | Serve un modulo, quindi uno sviluppatore |
| **C. Una colonna JSONB dedicata, con un registro dei campi** | Il campo si **registra e si mostra**, senza regole | Niente chiavi esterne; filtri, stampe e ordinamento vanno progettati |

**Raccomandazione: decidere il criterio ora e costruire C più avanti.** Il criterio è una domanda: *il campo
decide qualcosa?* Se decide un prezzo, un blocco o un permesso è B; se descrive soltanto è C; se serve a tutti è A.

- Con **B** la tabella riceve audit e storico dal framework e ha chiavi esterne vere.
- Con **C** il registro dichiara, per tabella e per azienda, codice, tipo, etichetta e obbligo, e il DB rifiuta
  un campo non dichiarato. Lo storico lo segue da solo, perché fotografa la riga intera.
- ⛔ **C non usa le colonne `meta` che esistono già**: le scrivono il programma e i suoi handler, e i campi del
  cliente si mescolerebbero ai suoi.

### Che cosa non si decide adesso: la regola in più su un verbo (M-5)

Il «punto di estensione a eventi» è già stato valutato e **scartato** per il magazzino: un registro di agganci
sincrono con un solo consumatore è un meccanismo prima del suo bisogno
([D-1, 2026-10-01](../work-done/2026/brief-db-magazzino-registro-anello-interno.md)). Quella ragione vale anche
qui, e questa analisi non la revoca.

Se il primo caso reale lo chiede, tre vincoli sono già chiari:

- la regola gira **nella stessa transazione** del verbo, altrimenti il documento risulta confermato e poi no;
- può solo **rifiutare**, con un codice d'errore suo;
- il punto si chiama per nome («prima della conferma dell'ordine»). Un trigger del modulo su una tabella del
  nucleo non è la strada: il suo ordine di esecuzione dipenderebbe dal nome.

L'approvazione sopra soglia si tenta prima con ciò che c'è: un parametro con soglia e una pratica.

## 4-bis. Trovato scrivendo la guida: un business nuovo si ferma ai listini

> ⚠️ **Superato il 2026-12-29:** i tipi di listino si configurano dalle Matrici, scheda «Utility/Tipi di listino»
> (brief qui sotto, §6-ter). Il testo resta come origine del lavoro.

Il pannello di configurazione lascia aggiungere un'utility, e la matrice dei ruoli ha la sua pagina. I **tipi di
listino ammessi** (`config.listini_tipologie_utilities`) invece non si scrivono da nessuna pagina, e senza righe
`vendite.trgfn_listini_guard_tipologia_utility` rifiuta ogni listino. Un'utility creata dall'interfaccia non può quindi
avere prezzi di listino (classe B: l'operatore è fermo). Il lavoro è DB e BE/FE, e sta in un brief suo:
[brief-db-be-fe-tipi-di-listino-per-utility](brief-db-be-fe-tipi-di-listino-per-utility.md).

## 4-ter. Proposte da valutare: approfondire l'utility come tipo di business

> Idee della sessione DB, chieste da Tid il 2026-12-29. Le prime cinque riguardano il tipo di business; P-6 riguarda
> chi entra nel modulo. ✅ **Tutte valutate da Tid il 2026-12-29:** P-6 decisa (entra nel passo 2 del §5), P-2 e P-3
> tenute in un brief loro, P-1, P-4 e P-5 rimandate, ognuna col suo ragionamento e con la condizione per riaprirla. Se altri
> prodotti le facciano già non è stato verificato.

### P-1 — Il business fatto di caratteristiche ⏸️ Tid, 2026-12-29: non adesso

> **Deciso (Tid, 2026-12-29): non adesso.** Il modulo continua a elencare i business per cui vale (Q-1, §4). Tid chiede
> di **lasciare traccia del ragionamento**, perché la domanda tornerà: è qui sotto, prima della proposta originale.

**Il ragionamento, per chi riapre la domanda.**

Tid ha portato tre caratteristiche che potremmo avere presto: la vendita al banco, le taglie e misure, le taglie, misure
e colori. Guardate una per una, **nessuna delle tre è una caratteristica del business**:

| Esempio | Di che cosa è caratteristica | Perché |
| --- | --- | --- |
| Taglie e misure; taglie, misure e colori | Dell'**articolo** | Una scarpa ha le taglie chiunque la venda, e `catalogo.articoli` non ha un'utility (Q-2). Non sono due caratteristiche: è una sola, «ha le varianti», e quali assi ha è configurazione |
| Vendita al banco | Dell'**azienda** o del punto vendita, probabilmente | Chi compra al banco spesso non ha un conto, e il business di un documento viene dal conto: quel documento un business non ce l'ha. ⚠️ È un ragionamento, non un'analisi: la vendita al banco non è progettata |
| Contatore | Del **business** | È la sola che esiste (`config.utilities.richiede_pdp`), ed è al posto giusto |

Che cosa ne segue:

- ⭐ **La regola da tenere: una caratteristica sta dove sta la cosa che descrive** (il business, l'articolo, l'azienda).
  La proposta com'era scritta, «il business è una combinazione di caratteristiche», metterebbe sul business cose
  dell'articolo e dell'azienda. Il programma chiederebbe «questo business ha le taglie?», mentre la domanda giusta è
  «questo articolo ha le taglie?».
- **Il meccanismo costerebbe poco**: un elenco di caratteristiche e una matrice business-caratteristica, nella forma
  delle Matrici che esistono già. Non è il costo a fermarla.
- **Perché non adesso:** delle caratteristiche del business oggi ne esiste una sola, e servirebbe a un modulo solo, le
  letture dei contatori.

**La forma giusta, se si riapre («B ristretta»).** Non sostituisce Q-1: aggiunge un **terzo modo** con cui un modulo
dice per chi vale.

1. per tutti;
2. per questi business;
3. per i business che hanno questa caratteristica.

Vale solo per le caratteristiche che sono davvero del business. Passare a questa forma più avanti costa poco: cambia la
dichiarazione dei moduli, non le loro tabelle.

**Quando riaprirla:** quando esiste una **seconda** caratteristica del business, oppure quando un business nuovo col
contatore obbliga a ritoccare la dichiarazione di un modulo.

**La proposta originale**, com'era prima della decisione:

Il programma non chiede quale business è, ma **che cosa sa fare**:

| | Contatore | Varianti | Vendita al banco | Produzione su commessa | Canone |
| --- | :---: | :---: | :---: | :---: | :---: |
| Gas | sì | | | | sì |
| Calzaturiero | | sì | sì | | |
| Mobilificio | | sì | | sì | |
| Ferramenta | | | sì | | |

La tabella è un esempio, non un censimento. Un business nuovo diventa una combinazione. La prima caratteristica esiste:
`config.utilities.richiede_pdp`.

- **Che cosa cambia:** la linea di Q-1. Il modulo «letture» servirebbe chi ha il contatore, e un business nuovo col contatore
  lo avrebbe senza toccare il modulo.
- **Il rischio:** inventare caratteristiche che nessuno usa, e combinazioni mai provate. Una caratteristica nasce solo
  quando un comportamento reale la legge.
- **Da chiarire:** le varianti stanno sull'articolo, che non ha un'utility (Q-2). La caratteristica direbbe solo se quel
  business le usa.

### P-2 — «Questo business è pronto?» ✅ Tid, 2026-12-29: sì, in un brief suo

> **Deciso (Tid, 2026-12-29):** si tiene. Non riguarda i moduli, quindi ha un brief suo, aperto e non iniziato:
> [brief-db-be-fe-business-pronto](brief-db-be-fe-business-pronto.md). Quando farlo lo decide Tid: non è nella roadmap
> del 2026-12-27. Il testo qui sotto resta come origine.

Una vista, e una pagina, che per ogni azienda e utility dice **che cosa manca** per arrivare alla prima fattura: ruoli
ammessi, tipi di listino, utility accesa, listino con un prezzo, registro, passi della fatturazione.

- **Il precedente:** `dbops.vw_articoli_a_magazzino_prontezza`, che chiede «il magazzino è pronto?» perché un magazzino vuoto
  non dà errori. Risponde con una riga sola; qui servirebbe il dettaglio di ciò che manca.
- **La prova che serve:** avrebbe mostrato da sola il difetto del §4-bis.
- **Il rischio:** ricopiare le regole. Deve chiamare le funzioni che già rispondono, non riscriverle.

### P-3 — Un business è supportato solo se lo dimostra ✅ Tid, 2026-12-29: sì, dopo P-2

> **Deciso (Tid, 2026-12-29):** si tiene, **dopo** P-2. È il secondo giro dello stesso brief,
> [brief-db-be-fe-business-pronto](brief-db-be-fe-business-pronto.md) §5-bis, perché usa lo stesso elenco di voci. Il
> testo qui sotto resta come origine.

Un test in CI che, per ogni business dichiarato supportato, si costruisce i dati e va dall'utility alla fattura.

- **Che cosa dà:** «supportiamo il calzaturiero» diventa un'affermazione che la CI può smentire.
- **Il limite:** prova il percorso del database. Il percorso a video resta un collaudo a mano.

### P-4 — Il business in un pacchetto ⏸️ Tid, 2026-12-29: non adesso

> **Deciso (Tid, 2026-12-29): non adesso**, con la scelta documentata qui sotto per chi la riapre.

**Il ragionamento.**

- **Il meccanismo c'è già**: è il seed di primo impianto, che distingue ciò che è del programma da ciò che l'azienda ha
  cambiato. Aspettare quindi non costa un rifacimento: quando si riapre, lo si allarga e lo si lega al business.
- **Manca il contenuto.** Per scrivere il pacchetto della ferramenta bisogna sapere com'è la configurazione giusta di
  una ferramenta, e nessuna è stata ancora configurata davvero. Scritto a intuito, un pacchetto sbagliato è peggio di
  una pagina vuota, perché sembra giusto.
- **Viene dopo P-2 e P-3**, che dicono che cosa serve a un business
  ([brief-db-be-fe-business-pronto](brief-db-be-fe-business-pronto.md)).

**Quando riaprirla:** quando almeno **due business veri** sono stati configurati a mano. Quelle due configurazioni
diventano i primi due pacchetti (principio 7: un'astrazione si valida con due consumatori reali).

**La proposta originale**, com'era prima della decisione:


Accendere un business porta la sua configurazione di partenza: tipi di listino, workflow, stampe, liste, parametri.

- **Che cosa avrebbe di suo:** il pacchetto continua a migliorare con gli aggiornamenti, e non tocca ciò che
  l'azienda ha cambiato. È il seed di primo impianto, che oggi vale per mail, liste e poche altre tabelle.
- **Il vicino:** la voce V3 di [gestione-pratiche-come-procedere](gestione-pratiche-come-procedere.md), il catalogo dei
  preset di workflow per settore. Sarebbe una parte del pacchetto, non un lavoro separato.

### P-5 — L'AI che prepara il business ⏸️ Tid, 2026-12-29: non adesso

> **Deciso (Tid, 2026-12-29): non adesso.** Resta una visione, come la sua vicina V7. La scelta è documentata qui sotto
> per chi la riapre.

**Il ragionamento.** È l'ultima della fila, perché ciò che le serve prima non c'è:

- **un modo per dire se la proposta è giusta**: la pagina «che cosa manca?» (P-2) e la prova che il business arriva
  alla fattura (P-3), tutte e due in [brief-db-be-fe-business-pronto](brief-db-be-fe-business-pronto.md). Senza, né
  l'assistente né la persona che conferma possono verificare ciò che viene proposto;
- **una scrittura sicura per ogni pezzo**: l'assistente scrive solo da funzioni che controllano il permesso, e oggi
  non ogni parte della configurazione ne ha una;
- **esempi veri**: nessun business è stato ancora configurato davvero. È lo stesso limite di P-4.

**Il rapporto con P-4.** Rispondono alla stessa domanda, «come parte un business nuovo?»: P-4 con un pacchetto uguale
per tutti, P-5 con una proposta su misura. P-5 viene meglio se P-4 esiste, perché l'assistente adatta il pacchetto
invece di inventare da zero.

**Quando riaprirla:** dopo P-2, P-3 e P-4, e insieme a V7, che è la stessa idea sul solo workflow.

**La proposta originale**, com'era prima della decisione:


Una persona descrive l'azienda; l'assistente propone la configurazione, il database la controlla, una persona conferma.

- **Il vicino:** la voce V7 di [gestione-pratiche-come-procedere](gestione-pratiche-come-procedere.md), l'assistente che genera
  un workflow da una descrizione, segnata «visione, non ora». P-5 la allarga dal workflow a tutto il business.
- **Che cosa c'è già:** l'anteprima in sola lettura e la conferma sulle scritture dell'assistente.
- **Che cosa chiede prima:** P-2 e P-3, senza cui nessuno sa dire se la proposta è giusta, e un verbo per ogni scrittura.

### P-6 — Il modulo dichiara chi lo vede ✅ Tid, 2026-12-29: sì

> **Deciso (Tid, 2026-12-29):** ogni tabella di un modulo coi dati di un'azienda dichiara quali vesti la leggono. Senza
> dichiarazione la legge **solo l'operatore**. Si dichiara chi legge, non si costruiscono pagine del portale. Entra nel
> passo 2 (§5), e non è più una proposta. Resta da scegliere costruendo la forma della dichiarazione (l'ultimo punto qui
> sotto).

In ZeroErp non entra solo l'operatore: entrano anche il cliente e il fornitore, ognuno con la sua **veste**
([architettura multi-face](../../guide/architettura-multi-face-auth.md)). Q-1 dice per quale business vale un modulo, ma
non **chi** lo vede. Nel mobilificio, per esempio, il cliente potrebbe seguire la consegna e il fornitore vedere gli ordini
che lo riguardano.

**Proposta:** per ogni tabella coi dati di un'azienda il modulo dichiara quali vesti la leggono e da dove si ricava il
perimetro. Chi non è dichiarato non vede.

| Veste | Il perimetro, già scritto nel nucleo |
| --- | --- |
| Operatore | Le aziende assegnate (`script.fn_scope_ef_perimetro`) |
| Cliente | I suoi conti con l'azienda della veste (`script.fn_scope_ba_perimetro`) |
| Fornitore | Il suo soggetto-ruolo (`script.fn_scope_sr_perimetro`) |

- **Che cosa aggiunge a D-ME-1:** la conseguenza 3 chiede già una policy RLS su ogni tabella del modulo, ma non dice per
  quali vesti. Le tre funzioni diventano candidate all'elenco pubblico di D-ME-2.
- **Il confine:** il modulo **sceglie** fra le vesti che esistono, non ne crea. Una veste nuova (l'agente) resta un lavoro
  del nucleo.
- **Perché prima del primo modulo:** una tabella che non arriva a un conto non si può mostrare al cliente senza cambiarla.
- **Il rischio:** progettare pagine che nessuno ha chiesto. Si dichiara il perimetro; le pagine per il cliente e il fornitore
  nascono quando servono, e le API di dominio del portale oggi non ci sono.
- **Da chiarire:** se la dichiarazione è un registro, o se bastano le policy e un presidio che le legge.

### L'ordine consigliato

1. **P-2 e P-3** (tenute, in un brief loro, P-3 dopo P-2), sulla ferramenta che lavora su «Base»: costano meno e mostrano dove il percorso si interrompe.
2. P-1 è rimandata e P-6 è decisa (2026-12-29).
3. **P-4**, rimandata (2026-12-29): quando i business veri configurati a mano sono almeno due.
4. **P-5**, rimandata (2026-12-29): per ultima, dopo le altre tre.

## 5. Il piano proposto

- [x] **Passo 0 — Le decisioni** D-ME-1 … D-ME-4 — 2026-12-29
- [ ] **Passo 1 — Il contratto** (D-ME-2): la pagina dell'elenco pubblico e il controllo delle firme.
  ⚠️ Ridotto il 2026-12-29 (Q-R-3, §9.1): ora si scrive solo la regola; l'elenco e il controllo delle firme nascono
  nel passo 2, col primo modulo.
- [ ] **Passo 2 — Il primo modulo** (D-ME-1, dopo Q-1): il posto nei tre strati, il legame con le aziende e coi business (Q-1), i due
  registri aperti in `vendite`, il CSV del modulo, la dichiarazione delle vesti che leggono ogni tabella (P-6). Si costruisce **insieme** a un modulo vero, non prima.
- [ ] **Passo 3 — I campi del cliente** (D-ME-3): quando li chiedono due casi reali.
- [ ] **Passo 4 — La regola su un verbo**: solo se un caso non si risolve con parametri e pratiche.

**Perché decidere prima di costruire.** Finché l'unico consumatore del nucleo è il nucleo stesso, una rinomina
costa un changeSet. Dal primo modulo esterno in poi costa un annuncio e un periodo di convivenza. Le decisioni
servono prima di quel momento; il meccanismo no.

## 6. La prova: i tre casi del §1

| Richiesta | Strada | Che cosa serve |
| --- | --- | --- |
| «Codice cantiere» da mostrare e basta | D-ME-3 C | Passo 3 |
| «Codice cantiere» obbligatorio per gli enti pubblici | D-ME-3 B, perché decide un blocco | Passo 2 e, per fermare la conferma, passo 4 |
| Approvazione sopra 10.000 € | Parametro con soglia e pratica | ⚠️ Corretto il 2026-12-29 (Q-R-5, §9.1): è lavoro del nucleo, sul disegno dell'approvazione del prezzo, quando un caso reale la chiede |
| Fatturazione del gas | Il modulo dell'utility GAS (D-ME-4, D-ME-1) | Passo 2 |

⚠️ Il secondo caso mostra il limite del piano: un campo obbligatorio **a condizione** arriva fino al passo 4. Se è
il primo caso reale, il passo 4 va anticipato.

## 7. Brief vicini e guide verificate

**Brief vicini verificati (2026-12-29):** nessuno copre il tema.

| Documento | Perché non basta |
| --- | --- |
| [fatturazione-modello-utilities](fatturazione-modello-utilities-gas-ee-idrico.md) | Modella il calcolo, non dove vive il modulo. D-ME-4 ne cambia il §8.1: gli handler stanno nel modulo |
| [integrazione-con-sistemi-esterni](integrazione-con-sistemi-esterni.md) | Parla di dati che entrano, non di codice che si aggiunge |
| [integrazione-server-mcp](integrazione-server-mcp.md) | È un consumatore delle API, non un modulo |
| [crm-ticketing-pratiche](crm-ticketing-pratiche.md) | Sarebbe un consumatore di questo modello |

**Guide verificate** (`scripts/guide_coinvolte.py` sugli oggetti del §2; lette quelle che descrivono un
meccanismo di estensione):

| Guida | Esito |
| --- | --- |
| automazione-db, sorgente-polimorfa, configurazione-iniziale-e-aggiornamenti, configurazione-e-gestione-parametri, gestione-pratiche-configurazione, analisi-tracciamento-processi-e-job, modello-documento-di-vendita | Coerente |
| gestione-pratiche | **Guida indietro**: descriveva il registro degli handler come una mappa scritta nel motore, mentre è il dominio a registrarsi. Corretta il 2026-12-29 |
| linee-guida-sql §11 («una tabella, un CSV») | **Contraddetta** dalla conseguenza 2 di D-ME-1, accettata da Tid il 2026-12-29. Si aggiorna col passo 2 |
| La pagina `config.utilities` (letta dopo la prima stesura) | Coerente nel modello, ed è la base di D-ME-4. Diceva già costruito il legame col modulo: riscritta il 2026-12-29, e il racconto è passato alla guida nuova [tipo-di-business-utility](../../guide/tipo-di-business-utility.md) |
| architettura-multi-face-auth (letta il 2026-12-29 per P-6) | Coerente: il modello delle vesti c'è, e questa analisi non ne parlava |
| sicurezza, architettura-permessi-e-autorizzazioni (lette con la precedente) | **Guide indietro** sul cliente del negozio e sulle permission di portale e negozio. Corrette il 2026-12-29 |
| architettura-permessi-e-autorizzazioni, §2.1 e §3 (rilette il 2026-12-29 per l'approfondimento di Q-1) | Coerente: uno schema è un'area, e un'area senza permesso è bloccata. Un modulo con uno schema suo ha quindi la sua area senza regole nuove |
| gestione-delle-istanze-utility, gestione-listini, emittenti-fiscali (le parti sull'utility) | Coerente: l'istanza vale per ogni business, listini e azienda distinguono per utility |

Le altre guide restituite dallo script nominano uno di quegli oggetti per un motivo diverso, e non sono state
rilette per questa analisi.

## 8. Che cosa questa analisi non copre

- La **licenza** di un modulo di terzi: il nucleo è AGPL con licenza commerciale, e che cosa ne segue per un
  modulo chiuso va chiesto a un legale.
- La **distribuzione**: installazione, versioni compatibili, aggiornamento di un modulo.
- La **sicurezza** di un modulo scritto da altri: gira coi diritti del proprietario (§3), quindi va letto prima
  di installarlo.

## 9. Rilettura critica (2026-12-29)

> Chiesta da Tid il 2026-12-29, dopo le decisioni. I fatti del §2 sono stati ricontrollati sulla doc auto-generata,
> sul backend e sul frontend (in lettura) e **reggono**. I punti qui sotto riguardano le decisioni e i loro argomenti.
> Il testo dei §3 … §6 resta com'è: i punti toccati portano una nota che rimanda a questa sezione.

### 9.1 Le domande per Tid

#### Q-R-1 — Per chi vale un modulo ✅ Tid, 2026-12-29: B2

**Il problema.** D-ME-4 dice che un modulo è la versione per un tipo di business. Due cose restano senza posto:

- la richiesta di **un solo cliente** (il «codice cantiere» del §1): non è un tipo di business, e il §6 la mette in
  «una tabella del modulo» senza dire di quale;
- un modulo che serve **a tutti i business**, come il CRM, che il §7 chiama «consumatore di questo modello».

| Strada | Che cosa vuol dire |
| --- | --- |
| A. Solo per business (com'è scritto oggi) | Il CRM e la richiesta del cliente non hanno un posto |
| **B. Il modulo dichiara per chi vale: per tutti, oppure per alcuni business** | Gas vale per GAS; il CRM e la personalizzazione di un cliente valgono per tutti |
| C. Il modulo dichiara la caratteristica che gli serve (P-1) | Il modulo «letture» vale per chi ha il contatore, qualunque business sia |

**Raccomandazione: B.** C chiede un elenco di caratteristiche che oggi ha una voce sola (`richiede_pdp`); con B un
business nuovo col contatore si aggiunge con una riga alla dichiarazione del modulo. P-1 resta una proposta, e si
riprende se quella riga diventa un fastidio.

**Approfondimento (2026-12-29, su domanda di Tid: «B taglia fuori il singolo cliente?»).** B risponde a una domanda
sola: *per quali business* vale il modulo. Il singolo cliente è un'altra domanda: *presso chi è acceso*. Sono due
livelli, e B da sola copre il primo:

| Livello | La domanda | Chi risponde |
| --- | --- | --- |
| Installazione | Il modulo c'è? | Chi installa: il modulo di un cliente si installa solo da lui |
| Azienda | È acceso per questa azienda? | **Manca in B.** Un'installazione può avere più aziende (il gruppo con due aziende) |
| Business | Su quali documenti agisce? | La dichiarazione del modulo: tutti, oppure alcuni business |

Senza il livello dell'azienda, il «codice cantiere obbligatorio» chiesto da un'azienda del gruppo fermerebbe anche gli
ordini dell'altra, che non l'ha chiesto.

| Strada | Che cosa vuol dire |
| --- | --- |
| B1. Solo la dichiarazione | Il modulo installato vale per tutte le aziende dell'installazione |
| **B2. La dichiarazione, più l'accensione per azienda** | Il modulo si accende azienda per azienda, come oggi si accende un business. Un modulo di business si può accendere solo dove quel business è trattato |

**Deciso: B2** (Tid, 2026-12-29), con una regola sola per tutti i moduli: è acceso dove l'azienda l'ha acceso. Il modello ammette
più aziende in un'installazione, quindi il caso va gestito. La forma esiste già: è quella con cui un business si
accende su un'azienda (`anagrafiche.emittenti_fiscali_utilities`). ⚠️ Corregge la linea di Q-1, dove l'azienda vedeva
il modulo **da sé** appena trattava quel business.

⚠️ Da sapere comunque: contatore, accise e istanze stanno **già nel nucleo**, e nessun controllo nomina un business.
Dire «il gas è un modulo» non dice quali di queste tabelle restano parte comune: va scritto col primo modulo.

#### Q-R-2 — Dove si guarda per sapere se il modulo vale ✅ Tid, 2026-12-29: due risposte

**Il problema.** Q-1 dice: «un'azienda vede un modulo se gestisce una di quelle utility». Ma il business sta sul
**documento**, che lo prende dal conto del cliente (`vendite.ordini.utility_id` è obbligatorio). Un'azienda che fa gas
e negozio vedrebbe la sezione del gas anche sugli ordini del negozio.

**Raccomandazione: due risposte, non una.**

- il **menu** e le pagine del modulo guardano l'**azienda**;
- le sezioni dentro un documento e le regole guardano il **business di quel documento**;
- un documento senza business (la bolla senza cliente) ha solo la parte comune.

#### Q-R-3 — Il passo 1 si costruisce adesso? ✅ Tid, 2026-12-29: B

**Il problema.** Il passo 1 costruisce l'elenco pubblico e il controllo delle firme «senza dipendere da nessun modulo».
D-ME-2 però dice che un oggetto entra nell'elenco solo quando un consumatore reale lo chiede: senza moduli l'elenco è
vuoto, oppure riempito a intuito. Uno dei candidati, `magazzino.fn_scrivi_movimento`, è dichiarato «predisposto, non
ancora contratto» dalla sua stessa decisione (D-1 del magazzino, 2026-10-01). E il §5 lo dice da sé: le decisioni
servono prima, il meccanismo no.

| Strada | Che cosa vuol dire |
| --- | --- |
| A. Costruire ora (com'è nel piano) | Firme bloccate da oggi, senza nessuno che ne tragga vantaggio |
| **B. Ora solo la regola scritta; l'elenco e il controllo nascono col primo modulo** | Il nucleo resta libero di cambiare finché nessuno dipende da lui |

**Raccomandazione: B.** Il passo 1 confluisce nel passo 2.

#### Q-R-4 — Il DB deve impedire, o basta controllare? ✅ Tid, 2026-12-29: A

**Il problema.** Il §3 dice che il DB «non può impedire» a un modulo di toccare il nucleo, perché le migrazioni girano
tutte col proprietario. È una scelta, non un limite: un modulo può essere installato con un **ruolo suo**, padrone del
solo suo schema e con i permessi sui soli oggetti dell'elenco pubblico. Allora il divieto lo applica il database.

| Strada | Protegge da | Costo |
| --- | --- | --- |
| A. Proprietario unico e controllo in CI (oggi) | Un modulo che sbaglia | Nessuno |
| B. Un ruolo per modulo | Anche un modulo scritto male da altri | Da studiare: ruoli, `ci_apply`, chiavi esterne. **Non verificato** |

**Raccomandazione: A finché i moduli li scriviamo noi nel repository** (è «A come partenza» di D-ME-1). B diventa
necessaria col primo modulo di terzi, e lo studio si fa al momento del trasloco fuori dal repository. Il §3 e il §8
vanno riscritti in questo senso.

#### Q-R-5 — L'approvazione sopra soglia è lavoro del nucleo? ✅ Tid, 2026-12-29: sì

**Il problema.** Il §4 e il §6 dicono che si tenta «con un parametro e una pratica», e che nessun verbo dell'ordine
aspetta una pratica. Un verbo che aspetta una pratica però **c'è già**: l'approvazione del prezzo (guida
gestione-listini). Per farla sono serviti uno stato sulla riga e un controllo che la tiene ferma, tutti e due del
nucleo. Parametro e pratica da soli non bastano.

**Raccomandazione:** l'approvazione di un documento è la **seconda** occorrenza dello stesso disegno, quindi è lavoro
del nucleo (regola del 2), da aprire quando un caso reale la chiede. Non è un'estensione, e non aspetta il passo 4.
Il terzo caso del §6 si corregge così.

### 9.2 Buchi che entrano nel passo 2

Non chiedono una decisione adesso: sono lavoro da fare quando nasce il primo modulo.

- **Il contratto elenca solo funzioni, ma un modulo soprattutto legge.** Una tabella del modulo ha una chiave esterna
  sulla tabella madre, e le sue viste e le sue regole di perimetro leggono tabelle del nucleo. Ognuno di questi legami
  può **fermare un aggiornamento del nucleo** che cambia quella tabella, e il rosso arriva solo dove il modulo è
  installato. Quindi: nell'elenco pubblico entrano anche tabelle e colonne, e la CI del nucleo gira con almeno un
  modulo montato. «Il nucleo si aggiorna da solo» (D-ME-1, strada B) vale solo a queste condizioni.
- **Il database costruito da zero.** «Ritirare con una data annunciata» (D-ME-2) non basta: una migrazione vecchia del
  modulo che usa l'oggetto ritirato fallisce per sempre su un database nuovo, e una migrazione già pubblicata non si
  corregge. Serve una delle due regole: ciò che un modulo usa mentre si installa non si ritira mai, oppure il modulo
  riparte da una fotografia nuova a ogni ritiro.
- **Il contratto non ha un numero di versione.** Senza, un modulo non può dire «mi serve il contratto dalla versione N»,
  e la «data annunciata» non si può controllare. Il §8 lascia fuori le versioni compatibili, ma D-ME-1 ne dipende.
- **I numeri delle righe di un modulo.** Dal 2026-12-29 i numeri sotto 100.000 sono riservati al programma
  ([brief-db-seed-per-id-e-righe-nate-dal-pannello](../work-done/2026/brief-db-seed-per-id-e-righe-nate-dal-pannello.md)). La conseguenza 2
  di D-ME-1 dice «mai con un `id` esplicito»: le righe del modulo nascerebbero sopra 100.000, fra quelle create
  dall'azienda, pur essendo righe di programma. Va deciso in quale fascia stanno.
- **I registri in cui un modulo scrive sono più di quelli di M-3.** Mancano almeno le azioni e i permessi (un verbo del
  modulo chiama `script.fn_guard_azione` con un'azione che deve esistere), l'ambito delle automazioni
  (`dbops.automation_scope`, anch'esso da CSV) e il registro dello storico. Menu, traduzioni e processi sono da
  verificare. Il censimento completo è il primo lavoro del passo 2.

### 9.3 Argomenti da riscrivere: la conclusione resta

- **Q-2, le varianti nel nucleo.** La «regola del 2» è invocata con due business che il §4 stesso dice presi dalla
  «conoscenza generale dei settori»: non sono consumatori reali. La ragione che regge da sola è l'altra: le varianti
  toccano magazzino, listini e righe dei documenti, e un modulo dovrebbe cambiare tabelle non sue.
- **La produzione «in un modulo»** (tabella di D-ME-4, riga del mobilificio). Anticipa una decisione che Tid ha
  rinviato a un'analisi sua
  ([analisi-db-commessa-e-produzione-predisposizione](analisi-db-commessa-e-produzione-predisposizione.md)): la riga va
  letta come esempio, non come scelta.
- **M-5, il richiamo a D-1 del magazzino.** Lì l'aggancio a eventi fu scartato anche perché c'era un'altra strada: la
  chiamata diretta verso l'interno. Qui quella strada non c'è, perché il nucleo non può nominare un modulo. Di D-1
  resta valida solo la metà «un meccanismo prima del suo bisogno».
- **M-5, «l'ordine dipenderebbe dal nome».** Non è un difetto: nel progetto l'ordine dei trigger si governa col nome
  apposta (linee guida dei trigger). Un trigger del modulo su una tabella del nucleo resta la strada sbagliata per altre
  ragioni: la regola sta nel verbo, e un trigger scatta anche sulle scritture interne del nucleo, che non lo conosce e
  non lo prova.
- **D-ME-3, il criterio e il registro.** Il registro di C dichiara l'«obbligo», che è un blocco, mentre il criterio manda
  a B ogni campo che «decide un blocco». La precisazione: obbligo **sempre** è C, obbligo **a condizione** è B. In più B
  ha lo stesso limite di C su liste e stampe (leggono viste del nucleo), e la tabella lo segna solo per C.

### 9.4 Le proposte P-2 … P-5 sono un altro tema

Riguardano il «business pronto», non l'estensione, e il loro «ordine consigliato» le mette davanti al piano del §5.
✅ Valutate il 2026-12-29: P-2 e P-3 hanno un brief loro, P-4 e P-5 sono rimandate (§4-ter). In questa analisi contano P-1 (Q-R-1) e P-6, decisa il 2026-12-29.

### 9.5 L'approfondimento di Q-1: come un modulo si lega alle aziende e ai business

> Aperto il 2026-12-29, dopo Q-R-1 (B2) e Q-R-2. ✅ **Chiuso lo stesso giorno:** Tid decide Q-1-a e Q-1-b, e Q-1 è
> riscritta nel §4, che è il testo da leggere. Qui restano il ragionamento e le strade scartate. Nessun oggetto qui
> sotto esiste ancora, e i nomi si scelgono costruendo.

**Che cosa esiste già, e si riusa.**

| Che cosa | Dove | A che cosa serve qui |
| --- | --- | --- |
| Il business acceso su un'azienda | `anagrafiche.emittenti_fiscali_utilities`: la riga c'è o non c'è, la scrive il super admin | È la forma dell'accensione di un modulo |
| L'area funzionale: uno schema, un'area | `config.aree_funzionali`, coi livelli nei profili; senza un permesso l'area è **bloccata** | Dice **quali operatori** dell'azienda vedono il modulo. Non va inventato niente |
| La voce di menu che chiede un'area | `requireArea` nel menu del frontend | Il menu del modulo si nasconde da sé a chi non ha l'area |
| Il contributo che decide da sé se mostrarsi | `visibile(riga)` nei punti di estensione | La sezione del gas guarda il business della riga |

**Che cosa dichiara un modulo**, in un registro del nucleo che riempie col suo CSV:

1. il suo **codice** e la sua descrizione;
2. **per chi vale**: per tutti, oppure per un elenco di business;
3. il suo **schema**, che è anche la sua area funzionale.

**Le tre domande, e chi risponde.**

| La domanda | La risposta |
| --- | --- |
| Il modulo è acceso per questa azienda? | C'è la riga azienda-modulo. La scrive il super admin, come per il business. Un modulo di business si accende solo dove l'azienda tratta almeno uno dei suoi business |
| Questo operatore lo vede? | Il modulo è acceso **e** l'area del modulo non è bloccata per lui. Appena acceso non lo vede nessuno, finché un profilo non dà l'area: è il default prudente che vale già per ogni area |
| Vale per questo documento? | Il modulo è acceso per l'azienda del documento **e**, se vale per alcuni business, il business del documento è fra quelli |

Due precisazioni:

- **«Per tutti» vuol dire che il modulo non guarda il business.** Agisce quindi anche su un documento senza business
  (la bolla senza cliente). Solo un modulo di business lo salta.
- **Le risposte le dà il nucleo, con due funzioni dell'elenco pubblico** («acceso per l'azienda?», «vale per questo
  documento?»). Il modulo le chiama nella prima riga dei suoi verbi, come oggi un verbo chiama il suo controllo dei
  permessi. Backend e frontend leggono la stessa risposta: non la ricalcolano.

**Il caso che B2 apre: due aziende con lo stesso business, il modulo acceso su una sola.** I passi della fatturazione
si scelgono per business (`vendite.fatturazione_pipeline` ha l'utility, non l'azienda). Se il modulo del gas porta i
suoi passi per GAS, li troverebbe anche l'azienda che il modulo non l'ha acceso. È la domanda Q-1-b.

#### Q-1-a — Un modulo acceso si può spegnere? ✅ Tid, 2026-12-29: B, con la conferma chiesta più volte

Un business acceso non si spegne (decisione del 2026-11-29): si cancella solo finché nessun documento lo usa. Per il
modulo la stessa regola non si può copiare, perché il nucleo non sa se il modulo ha già scritto dati suoi.

| Strada | Che cosa vuol dire |
| --- | --- |
| A. Non si spegne mai | Un modulo acceso per errore sull'azienda sbagliata resta: se porta una regola, ferma i suoi ordini |
| **B. Si spegne, dal super admin** | Schermate e regole del modulo si fermano per quell'azienda. I dati che ha scritto restano dove sono, e tornano se lo si riaccende |

**Raccomandazione: B.**

#### Q-1-b — A modulo spento, che cosa succede alle righe che il modulo ha messo nei registri comuni? ✅ Tid, 2026-12-29: A

Un modulo aggiunge righe a registri del nucleo: i passi della fatturazione, un tipo di pratica, una lista. Quelle righe
valgono per tutta l'installazione. Che cosa vede l'azienda che il modulo non l'ha acceso?

| Strada | Che cosa vuol dire | Costo |
| --- | --- | --- |
| **A. Il modulo si controlla da sé** | Ogni pezzo del modulo chiede per prima cosa «sono acceso qui?». Il passo di fatturazione del gas, se è spento, lascia fare a quello comune; un verbo rifiuta. Una riga di solo dato (un tipo di pratica in un elenco) si vede anche dove il modulo è spento, ma non fa niente | Basso: una funzione sola |
| B. Il nucleo nasconde | Ogni registro sa di quale modulo è una riga, e la nasconde dove il modulo è spento | Alto: va toccato ogni registro in cui un modulo può scrivere |

**Raccomandazione: A.** Nessun dato sbagliato può nascere, perché i verbi del modulo rifiutano. Resta un difetto
d'aspetto: una voce del modulo visibile dove non serve. B si fa, registro per registro, solo dove quel difetto pesa.

**Che cosa resta fuori da Q-1:** quali vesti del portale (cliente, fornitore) vedono il modulo è P-6, decisa lo stesso
giorno (§4-ter); il
super admin senza azienda vede il menu di ogni modulo installato, come oggi vede ogni area.

---

{% include-markdown "signature-core.md" %}
