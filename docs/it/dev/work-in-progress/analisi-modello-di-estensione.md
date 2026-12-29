# Analisi del modello — L'estensione: come un modulo o un cliente aggiunge senza toccare il nucleo

> **Che cos'è:** l'analisi di un modello, senza codice. Dice che cosa esiste già, che cosa manca e quali
> decisioni servono.
> **Chi scrive:** sessione DB (`dev/db-tid`), su richiesta di Tid.
> **Aperta il** 2026-12-29 · **Ultima revisione:** 2026-12-29

## ⏭️ Chi riparte — aggiornato al 2026-12-29

**Riparte: Tid, col via al passo 1 (§5). Le decisioni sono prese, nessuno sviluppo è iniziato.**

⭐ **2026-12-29, le decisioni di Tid.** D-ME-1, D-ME-2 e D-ME-3 sono prese come raccomandate. In più **D-ME-4**:
un modulo è la **versione di ZeroErp per un tipo di business**, e il tipo di business è l'**utility**. La prima
stesura leggeva «utility» come fornitura di gas, luce e acqua, e chiedeva se il gas fosse un modulo o nucleo:
domanda chiusa. Lo stesso giorno Tid accetta le proposte di Q-1 e Q-2, **da approfondire** prima di costruire, e
l'utility ha la sua guida: [tipo-di-business-utility](../../guide/tipo-di-business-utility.md).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ Tid | D-ME-1 … D-ME-4 (2026-12-29) | §4 | — |
| 2 | Tid e sessione DB | L'approfondimento di Q-1 (il legame modulo-utility) e di Q-2 (le varianti dell'articolo): le linee sono accettate | §4 | quando riparte Tid |
| 2-bis | Tid | Le sei proposte: quali tenere. P-1 e P-6 vanno decise **prima** del primo modulo: P-1 cambia Q-1, P-6 aggiunge una parte a ciò che il modulo dichiara | §4-ter | — |
| 3 | sessione DB | La pagina del contratto pubblico e il suo presidio | §5, passo 1 | il via di Tid |
| 4 | sessione DB, poi BE/FE | Il posto dei moduli, col primo modulo vero | §5, passo 2 | L'approfondimento di Q-1 e la scelta del primo modulo |
| 5 | chi chiude | Le regole decise passano in una guida, questa pagina in `work-done/` | — | 2 … 4 |

**Decisioni aperte di Tid:** nessuna sulle linee; da valutare le proposte P-1 … P-6 (§4-ter).
**Da committare:** niente.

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

### Q-1 — Come si lega un modulo alle utility ✅ Tid, 2026-12-29: la proposta, da approfondire

Oggi la riga in `config.utilities` esiste, ma **niente la lega a un modulo**.

**Proposta:** il modulo **dichiara** le utility che serve, più d'una se occorre (le letture dei contatori valgono
per gas, energia e acqua), in un registro del nucleo. Un'azienda vede un modulo se gestisce una di quelle
utility: menu, rotte e punti di estensione leggono la stessa risposta. Un campo `modulo` sull'utility non basta,
perché un'utility può volerne due.

⚠️ La proposta P-1 (§4-ter), se accettata, **cambia questa linea**: il modulo dichiarerebbe la caratteristica che serve, non
le utility.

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
> chi entra nel modulo. **Nessuna è decisa** e nessuna è nel piano del §5. Se altri
> prodotti le facciano già non è stato verificato.

### P-1 — Il business fatto di caratteristiche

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

### P-2 — «Questo business è pronto?»

Una vista, e una pagina, che per ogni azienda e utility dice **che cosa manca** per arrivare alla prima fattura: ruoli
ammessi, tipi di listino, utility accesa, listino con un prezzo, registro, passi della fatturazione.

- **Il precedente:** `dbops.vw_articoli_a_magazzino_prontezza`, che chiede «il magazzino è pronto?» perché un magazzino vuoto
  non dà errori. Risponde con una riga sola; qui servirebbe il dettaglio di ciò che manca.
- **La prova che serve:** avrebbe mostrato da sola il difetto del §4-bis.
- **Il rischio:** ricopiare le regole. Deve chiamare le funzioni che già rispondono, non riscriverle.

### P-3 — Un business è supportato solo se lo dimostra

Un test in CI che, per ogni business dichiarato supportato, si costruisce i dati e va dall'utility alla fattura.

- **Che cosa dà:** «supportiamo il calzaturiero» diventa un'affermazione che la CI può smentire.
- **Il limite:** prova il percorso del database. Il percorso a video resta un collaudo a mano.

### P-4 — Il business in un pacchetto

Accendere un business porta la sua configurazione di partenza: tipi di listino, workflow, stampe, liste, parametri.

- **Che cosa avrebbe di suo:** il pacchetto continua a migliorare con gli aggiornamenti, e non tocca ciò che
  l'azienda ha cambiato. È il seed di primo impianto, che oggi vale per mail, liste e poche altre tabelle.
- **Il vicino:** la voce V3 di [gestione-pratiche-come-procedere](gestione-pratiche-come-procedere.md), il catalogo dei
  preset di workflow per settore. Sarebbe una parte del pacchetto, non un lavoro separato.

### P-5 — L'AI che prepara il business

Una persona descrive l'azienda; l'assistente propone la configurazione, il database la controlla, una persona conferma.

- **Il vicino:** la voce V7 di [gestione-pratiche-come-procedere](gestione-pratiche-come-procedere.md), l'assistente che genera
  un workflow da una descrizione, segnata «visione, non ora». P-5 la allarga dal workflow a tutto il business.
- **Che cosa c'è già:** l'anteprima in sola lettura e la conferma sulle scritture dell'assistente.
- **Che cosa chiede prima:** P-2 e P-3, senza cui nessuno sa dire se la proposta è giusta, e un verbo per ogni scrittura.

### P-6 — Il modulo dichiara chi lo vede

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

1. **P-2 e P-3**, sulla ferramenta che lavora su «Base»: costano meno e mostrano dove il percorso si interrompe.
2. **P-1 e P-6**, da decidere prima del primo modulo: dopo, cambiarle costa.
3. **P-4**, quando i business provati sono almeno due.
4. **P-5**, per ultima.

## 5. Il piano proposto

- [x] **Passo 0 — Le decisioni** D-ME-1 … D-ME-4 — 2026-12-29
- [ ] **Passo 1 — Il contratto** (D-ME-2): la pagina dell'elenco pubblico e il controllo delle firme.
  Non dipende da nessun modulo.
- [ ] **Passo 2 — Il primo modulo** (D-ME-1, dopo Q-1): il posto nei tre strati, il legame con le utility, i due
  registri aperti in `vendite`, il CSV del modulo. Si costruisce **insieme** a un modulo vero, non prima.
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
| Approvazione sopra 10.000 € | Parametro con soglia e pratica | Da verificare se basta: oggi nessun verbo dell'ordine aspetta una pratica |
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
| gestione-delle-istanze-utility, gestione-listini, emittenti-fiscali (le parti sull'utility) | Coerente: l'istanza vale per ogni business, listini e azienda distinguono per utility |

Le altre guide restituite dallo script nominano uno di quegli oggetti per un motivo diverso, e non sono state
rilette per questa analisi.

## 8. Che cosa questa analisi non copre

- La **licenza** di un modulo di terzi: il nucleo è AGPL con licenza commerciale, e che cosa ne segue per un
  modulo chiuso va chiesto a un legale.
- La **distribuzione**: installazione, versioni compatibili, aggiornamento di un modulo.
- La **sicurezza** di un modulo scritto da altri: gira coi diritti del proprietario (§3), quindi va letto prima
  di installarlo.

---

{% include-markdown "signature-core.md" %}
