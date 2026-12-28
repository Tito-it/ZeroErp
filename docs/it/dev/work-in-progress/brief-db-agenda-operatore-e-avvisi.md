# Brief DB — L'agenda dell'operatore e gli avvisi al login

> **Destinatari:** team DB (`dev/db-tid`) per §5; poi il BE/FE per §6.
>
> **Tipo:** brief di cantiere. Il modello sta nell'analisi
> [analisi-gestione-operativa-attivita](analisi-gestione-operativa-attivita.md) §2, §3.1 e §10.6: qui c'è il lavoro.
>
> **Aperto il** 2026-12-27, dalla sessione BE/FE · **Ultima revisione:** 2026-12-28

---

## ⏭️ Chi riparte — aggiornato al 2026-12-28

**Riparte: Tid**, col collaudo a video. Il giro BE/FE è scritto e provato, da committare (§8).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ | le domande Q-AG-1 … Q-AG-5, decise (Tid, 2026-12-27) | §4 | — |
| 1-bis | ✅ | la rilettura critica del team DB (2026-12-27) | §7 | — |
| 1-ter | ✅ | le domande Q-AG-6 … Q-AG-8, decise come proposte (Tid, 2026-12-27) | §7.1 | — |
| 1-quater | ✅ | il via al giro DB (Tid, 2026-12-27) | — | — |
| 2 | ✅ | la lettura dell'agenda, personale e del reparto, i conteggi, i pgTAP, la doc: scritti e provati (2026-12-27) | §7.4 | — |
| 2-bis | ✅ | `/verifica-db` in una sessione nuova (2026-12-27): tre difetti corretti, un building block in più | §7.6 | — |
| 3 | ✅ | apply, pgTAP e doc auto-generata (Tid, 2026-12-27) | §7.6 | — |
| 4 | ✅ | endpoint e pannello in home (2026-12-28) | §8 | — |
| 4-bis | ✅ | `/verifica` in una sessione nuova (2026-12-28): quattro difetti corretti | §8.4 | — |
| 5 | Tid | il commit, poi il collaudo a video | §8.3 | 4 |

**Decisioni aperte di Tid:** Q-AG-9, la coda del `SUPER_ADMIN` che ha scelto un'azienda (§8.4). Non ferma il collaudo.
**Da committare:** il giro BE/FE (§8).

**Brief vicini verificati (2026-12-27):**

- [analisi-gestione-operativa-attivita](analisi-gestione-operativa-attivita.md): l'analisi da cui nasce. È dichiarata «non
  implementativa», e resta aperta per ciò che qui è fuori (§1).
- [brief-db-richiesta-all-amministratore](brief-db-richiesta-all-amministratore.md): costruito, aspetta il solo collaudo. Il suo
  pannello in home è quello che qui diventa l'agenda.
- [gestione-pratiche-come-procedere](gestione-pratiche-come-procedere.md): il motore. Nessuna sovrapposizione.
- [brief-be-pratiche-perimetro-emittente-lato-python](../work-done/2026/brief-be-pratiche-perimetro-emittente-lato-python.md): tocca il parametro
  emittente delle liste. L'agenda non lo riceve dal client (§5): non dipende da quel lavoro.
- `work-done/2026/brief-design-coda-lavoro-mie-attivita`: la coda per assegnazione. Resta com'è (§2).

**Guide**, da `scripts/guide_coinvolte.py` su coda, flussi, pratiche e sospensioni. Esiti del team DB
(2026-12-27).

- `gestione-pratiche`: **guida indietro**, aggiornata: la sezione «L'agenda dell'operatore».
- `architettura-permessi-e-autorizzazioni` (§2.3, §3, §4.2, §7.1): **coerente**; aggiunta la riga dell'azione nuova in §2.3.
- `risorse-umane-e-accessi`, `audit-e-tracciabilita`, `uso-di-obsoleto`, `gestione-pratiche-configurazione`: lette nelle righe che
  citano le pratiche e i reparti, **coerenti**.

---

## 1. Che cosa si costruisce

Al login l'operatore trova in home ciò che ha da fare, ordinato per data, e in testa quante cose sono scadute, scadono oggi o entro
pochi giorni. È un pannello solo, con le richieste all'amministratore dentro (analisi §10.6). Chi è autorizzato può passare
dalla vista personale a quella di tutto il reparto.

**Fuori, per la [roadmap](a-roadmap-2026.md):** gli avvisi periodici in sessione, i rinvii, la sospensione con riattivazione, la
vista della direzione, le assenze e la riallocazione. Della vista del responsabile entra la sola consultazione del reparto (Q-AG-2);
avvisi, approvazioni e riassegnazioni a lui dedicati restano fuori. Quindi anche il conteggio «attività riallocate da colleghi
assenti» di §3.1. Gli appuntamenti non hanno ancora un'entità: la forma della voce (§3) li deve poter accogliere.

## 2. Che cosa esiste già

Letto sulla doc auto-generata e sul codice il 2026-12-27.

| Oggetto | Che cosa dà | Che cosa manca |
| --- | --- | --- |
| `pratiche.fn_coda_lavoro_operatore` | i flussi assegnati e quelli da prendere, con la scadenza del flusso o, se manca, della pratica | è ordinata per livello e priorità, non per data; niente fascia; una sola azienda per volta |
| `pratiche.vw_richieste_amministratore` | le richieste, con scadenza, `aperta` e `risposta_da_leggere` | non è unita al resto |
| `pratiche.fn_richieste_amministratore_di_tutte_le_aziende` | le stesse righe, per il `SUPER_ADMIN`, di ogni azienda | idem |
| `script.fn_data_operativa` | il giorno di oggi nel fuso dell'azienda | — |
| `RichiesteAmministratorePanel` (home) | le richieste, coi gesti | un pannello a parte, senza le attività |

**La coda non si estende.** Risponde a «che cosa mi tocca, e che cosa posso prendere», l'agenda a «che cosa scade quando». Sono due
domande diverse sulla stessa popolazione: ne condividono i criteri, non l'ordine.

## 3. Il modello proposto

> ⚠️ Completato da §7.1 (la pratica senza step; le richieste inviate fuori dai conteggi) e da §7.2.

**La voce d'agenda** è una riga con: tipo, chiave, data, fascia, giorni che mancano, titolo, stato, priorità, azienda, assegnatario, reparto. Tipi del primo
giro:

| Tipo | Per chi | Quali | Data |
| --- | --- | --- | --- |
| attività (del reparto: §4.1) | l'assegnatario | i flussi da eseguire o in corso assegnati a lui, su pratiche non terminali | scadenza del flusso, poi della pratica |
| richiesta da chiudere | `SUPER_ADMIN` | le richieste aperte di ogni azienda | scadenza della pratica |
| richiesta inviata | chi ha chiesto | le sue, ancora in attesa | scadenza della pratica |
| risposta da leggere | chi ha chiesto | `risposta_da_leggere` | Q-AG-3 |

⚠️ **Una cosa compare una volta sola.** La richiesta presa in carico da un `SUPER_ADMIN` è anche un flusso assegnato a lui: vale
come richiesta, non come attività. Senza questa regola i conteggi la contano due volte.

**Le fasce** (analisi §2.2): scadute, oggi, entro 5 giorni, entro 10, oltre, senza data. «Oggi» è `script.fn_data_operativa()`, non
`CURRENT_DATE` come nella query di §8.1 dell'analisi: quello segue il fuso della sessione.

**Gli avvisi al login sono i conteggi delle fasce**, letti insieme all'agenda. Nessuna tabella e nessun job: una scadenza si
calcola quando la si legge (analisi §10.10).

## 4. Le decisioni Q-AG-1 … Q-AG-5 (Tid, 2026-12-27)

Accettate come proposte, tranne Q-AG-2, che Tid ha allargato.

| # | Domanda | Decisione |
| --- | --- | --- |
| Q-AG-1 | Le soglie delle fasce (5 e 10 giorni) sono fisse o configurabili? | **Due parametri** in `config.parameters`, con override per azienda: quanto è «presto» dipende dal lavoro che si fa |
| Q-AG-2 | L'agenda mostra anche le attività del reparto? | **Sì, a chi è autorizzato**, anche solo per controllo: sceglie fra **Personale** e **Tutto il reparto**. Chi non lo è vede solo le proprie, col numero di quelle da prendere e il rimando a «Le mie attività» (§4.1) |
| Q-AG-3 | Dove sta una risposta da leggere, che non ha più una scadenza? | **In testa, fuori dalle fasce** e fuori dai conteggi delle scadenze: è un evento, non un lavoro a una data |
| Q-AG-4 | Le attività **sospese** compaiono? | **Non fra le fasce**: chi le ha non le può lavorare. Un conteggio a parte, «n sospese», perché oggi nessuno avvisa quando passa la data di riattivazione prevista |
| Q-AG-5 | Che cosa vede chi ha l'area `pratiche` bloccata? | **Le richieste sì, le attività no**, nemmeno quelle del reparto: aprirle porterebbe a un accesso negato |

### 4.1 La vista del reparto (Q-AG-2)

> ⚠️ Il reparto di un'attività che non lo dice è quello della pratica (Q-AG-7, §7.1).

Le decisioni di Tid sono la riga qui sopra e i sotto-reparti (2026-12-27). Le altre regole che seguono la traducono sul modello: sono **precisazioni della sessione BE/FE**, e
Tid le può cambiare prima del giro DB.

- **Chi è autorizzato** lo dice un'**azione di processo** nuova dell'area `pratiche`, per esempio `vedi_agenda_reparto`, accanto ad
  `assegna_pratica`. Non serve sapere chi è il responsabile, che nel modello non c'è (analisi §10.10).
  ⚠️ Un'azione data al profilo di un reparto vale per tutti i suoi operatori: per il solo responsabile serve un profilo
  dell'operatore o un override.
- **Quale reparto:** quello della risorsa umana di chi guarda (`anagrafiche.risorse_umane.unita_organizzativa_id`) **e tutti i suoi
  sotto-reparti**, a ogni livello (Tid, 2026-12-27), lungo `config.unita_organizzative.parent_id`. Mai il reparto padre né quelli
  accanto. Ogni riga dice anche il reparto. Chi non ha un reparto non ha la scelta.
- **Quali attività:** quelle instradate a uno di questi reparti (`flussi.unita_organizzativa_id`), anche non assegnate a nessuno, e
  quelle assegnate a una loro persona. Ogni riga dice a chi è assegnata, o che non lo è.
- **È una vista di controllo:** non dà diritti in più. Prendere in carico, assegnare e modificare restano alle regole di oggi.
- **Le richieste all'amministratore non ci entrano:** le leggono solo chi ha chiesto e i `SUPER_ADMIN` (D-AO-6). Nella vista del
  reparto non c'è nemmeno il loro numero.
- **Si parte sempre da Personale:** gli avvisi al login parlano del lavoro di chi entra. Con «Tutto il reparto» i conteggi seguono
  la scelta.

## 5. Richiesta al team DB

> ⚠️ Letta insieme a §7.2, che ne corregge i punti 1 … 5.

La forma è una proposta: nomi e divisione in oggetti li decide il team DB.

1. **La lettura dell'agenda** di chi è collegato: le voci di §3, già in ordine di data, con fascia e giorni che mancano.
   - L'utente si ricava dalla sessione, non da un parametro. La vista (personale o reparto) è un parametro, il reparto no: è
     quello di chi guarda, coi suoi sotto-reparti. La discesa nell'albero deve reggere un ciclo: il `CHECK` vieta solo il padre
     uguale a sé stesso; se un guard sui cicli più lunghi c'è già, basta quello. Senza l'azione di processo la vista del reparto è rifiutata **dal DB**, non solo nascosta a video.
   - L'azienda segue la RLS. Con «tutti gli emittenti» si vedono le voci di tutti, e la coda di oggi invece è vuota. Fanno
     eccezione le richieste da chiudere, che il `SUPER_ADMIN` vede sempre di ogni azienda (D-AO-5): si passa dalla funzione che
     esiste, non da una seconda via oltre la RLS.
   - L'operatore senza risorsa umana ha l'agenda senza attività, non un errore.
   - Paginata o con un tetto: i conteggi devono restare quelli dell'insieme intero.
2. **L'azione di processo** della vista del reparto, dal CSV, e i due parametri delle soglie (Q-AG-1).
3. **I conteggi per fascia**, più le sospese e, nella vista personale, quelle da prendere: dalla stessa regola dell'elenco: una sede sola per la fascia, o prima o poi il numero in testa e le righe
   sotto dicono due cose diverse.
4. **La pratica «viva».** La coda la definisce con «lo stato ha ancora un'uscita attiva»; l'analisi ne usa altre due (§8.1, §8.3).
   Vale quella della coda, e alla terza occorrenza va estratta (regola del 2: la seconda è già
   `fn_richieste_amministratore_di_tutte_le_aziende`).
5. **Gli indici.** La doc auto-generata di `pratiche.flussi` elenca la sola chiave primaria: da verificare se
   `risorsa_umana_id` e `unita_organizzativa_id` hanno bisogno di un indice, visto che la lettura parte a ogni ritorno in home.
6. **pgTAP**, sui casi costruiti: la data ereditata dalla pratica; nessuna data; il confine di ogni fascia (ieri, oggi, soglia, soglia
   più uno); la richiesta presa in carico contata una volta; il flusso di una pratica sospesa e di una terminale; l'operatore di
   un'altra azienda; il `SUPER_ADMIN` con e senza azienda scelta; i conteggi uguali alle righe. Sul reparto: il rifiuto senza l'azione; l'attività non assegnata, quella di un collega, quella di
   un sotto-reparto di secondo livello; fuori quelle del reparto padre e di un reparto accanto; un'attività instradata al reparto **e** assegnata a un suo operatore, contata una volta; nessuna richiesta
   riservata nella vista; chi non ha un reparto.
7. **La doc**: pagine `manual/` e la sezione nella guida `gestione-pratiche`.

**Garanzie ritirate:** nessuna. La coda, la vista delle richieste e le loro firme non cambiano.

## 6. Che cosa farà il BE/FE

Dopo l'apply. Nessun calcolo di date o fasce in Python o in JavaScript.

- [x] un endpoint in lettura, senza l'area `pratiche` per le richieste; per le attività vale Q-AG-5
- [x] il pannello in home: i conteggi in testa, le voci per fascia, un'etichetta per tipo. `RichiesteAmministratorePanel` ci entra
      coi suoi gesti e non resta accanto come secondo pannello
- [x] la scelta Personale / Tutto il reparto, visibile solo a chi ha l'azione, con assegnatario e reparto su ogni riga del reparto
- [x] il click su un'attività apre la pratica col passo evidenziato, col link che la coda usa già (`pratica_id`, `flusso_id`)
- [x] la rilettura a ogni ritorno in home; niente aggiornamento periodico, che è fuori dal perimetro
- [x] una lettura fallita si dice, e non diventa «niente da fare»
- [x] catalogo dei building block, pagina API, test

---

## 7. La rilettura critica del team DB (2026-12-27)

Letta sulla doc auto-generata, sul catalogo dello scratch e, in sola lettura, sul backend. Il modello regge: una lettura
sola, nessuna tabella, nessun job. Tre casi restavano fuori dall'agenda o ne falsavano i numeri: li ha decisi Tid (§7.1).

### 7.1 Le decisioni Q-AG-6 … Q-AG-8 (Tid, 2026-12-27)

Accettate come proposte.

| # | Che cosa risulta | Domanda | Decisione |
| --- | --- | --- | --- |
| Q-AG-6 | Una pratica nasce **senza step** (`pratiche.fn_crea_pratica`, `crea_pratica` nel backend), con responsabile e scadenza; gli step si aggiungono dal percorso. L'agenda di §3 legge solo gli step: una pratica in carico a qualcuno, scaduta e senza step aperti, non compare. Non la mostra nemmeno la coda | La pratica senza step aperti è una voce dell'agenda di chi l'ha in carico? | **Sì**, un tipo in più: «pratica da portare avanti», alla scadenza della pratica. Appena ha uno step aperto valgono gli step, così non si conta due volte |
| Q-AG-7 | Il reparto dello step (`flussi.unita_organizzativa_id`) può mancare, e uno step generato da un'altra pratica nasce sempre senza reparto né assegnatario (`fn_genera_pratica_da_flusso`). Con la regola di §4.1 quelle attività non compaiono al reparto, nemmeno se la pratica è del reparto | Di quale reparto è un'attività che non lo dice? | **Quello della pratica**: prima lo step, poi la pratica, come per la scadenza. Se manca anche quello, l'attività sta nella vista del reparto solo se è assegnata a una sua persona |
| Q-AG-8 | Una richiesta senza data scade il giorno stesso (D-AO-3). Dal giorno dopo chi ha chiesto legge «1 scaduta» su una cosa che non può fare lui: tocca all'amministratore | Le richieste inviate entrano nei conteggi delle scadenze di chi ha chiesto? | **No**: restano visibili, in un gruppo «in attesa di risposta», fuori dalle fasce e dai conteggi. Per il `SUPER_ADMIN` le richieste da chiudere contano |

### 7.2 Le correzioni a §3 … §5 (non chiedono una decisione)

| # | Classe | Il brief dice | Che cosa si fa |
| --- | --- | --- | --- |
| 1 | B | le sospese sono gli step sospesi (Q-AG-4) | conta anche lo stato della pratica: su una pratica `SOSPESA` si può aggiungere uno step, che nasce `DA_ESEGUIRE`. È sospesa la voce il cui step **o** la cui pratica è sospesa |
| 2 | B | richieste «aperte di ogni azienda» (§3) | la funzione che le legge rende anche le sospese. Vanno fra le sospese, non fra le fasce |
| 3 | B | una cosa compare una volta sola (§3) | manca un caso: il `SUPER_ADMIN` che ha inviato la richiesta la vedrebbe come inviata e come da chiudere. Vale «da chiudere» |
| 4 | A | nella vista del reparto nessuna richiesta all'amministratore (§4.1) | si escludono le pratiche **riservate** (`pratiche.riservata`), non il solo tipo richiesta: chi guarda può essere il richiedente o un `SUPER_ADMIN`, e la RLS gliele mostra |
| 5 | B | step da eseguire o in corso (§3) | anche `ERRORE`: la matrice lo fa ripartire (`ERRORE` → `IN_CORSO`), quindi è lavoro da fare. Senza, sparisce |
| 6 | B | soglie con override per azienda (Q-AG-1) | in «tutti gli emittenti» le righe sono di più aziende. Le soglie sono **una coppia per lettura**, dell'azienda di chi agisce, e il default se non ce n'è una (guida permessi §7.1): con soglie per riga il conteggio «entro 5 giorni» non avrebbe un significato solo. Va gestita la seconda soglia più bassa della prima |
| 7 | B | il numero di quelle da prendere (§5, punto 3) | la coda prende **una** azienda: si chiama una volta per azienda del perimetro, senza ricopiarne i criteri |
| 8 | B | l'azione accanto ad `assegna_pratica` (§4.1) | quelle azioni chiedono l'area a `TUTTO`. Questa è una consultazione: `livello_minimo_area` = `LETTURA` |
| 9 | C | il rifiuto del DB protegge la vista (§5, punto 1) | è vero per la funzione, non per i dati: chi ha l'area legge già gli step dei colleghi dalle liste. L'azione dà uno strumento, non una riservatezza, e il `COMMENT` lo dice |
| 10 | C | «pratica viva»: due occorrenze (§5, punto 4) | nel DB sono quattro (coda, richieste di tutte le aziende, invio, `trgfn_flussi_guard_pratica_terminale`), più una nel backend (`richieste_amministratore_repository.py`). Si estrae e si ritirano le quattro del DB nello stesso giro: cambia il corpo della coda, non firma né risultato. Quella del backend è una richiesta al BE/FE |
| 11 | C | i cicli dei reparti (§5, punto 1) | un guard non c'è. Basta la discesa che non ripassa da un reparto già visto; il guard non entra nel giro |
| 12 | C | gli indici (§5, punto 5) | confermato: `pratiche.flussi` ha solo la chiave primaria, e le sue FK sono `DA_DECIDERE`. Tre indici, da `fk_index_policy.csv`: `flussi.risorsa_umana_id`, `flussi.pratica_id`, `pratiche.risorsa_umana_id`. ⚠️ Non `unita_organizzativa_id`: il reparto si confronta dopo aver scelto fra step e pratica (Q-AG-7), e un indice su una sola colonna non servirebbe |

Il reparto di chi guarda ha già una sede, `script.fn_get_uo_id_for_user`. L'azione si controlla con `script.fn_guard_azione`: nessun codice
d'errore nuovo.

**pgTAP in più**, oltre a §5 punto 6: un caso per ogni riga 1 … 7 qui sopra, e uno per ciascuna delle tre decisioni di §7.1.

### 7.3 La forma proposta

Una funzione sola calcola le voci con la loro fascia, senza tetto. L'elenco e i conteggi leggono tutti e due da lì, quindi non possono
divergere; il tetto sta solo sull'elenco.

### 7.4 Che cosa è scritto e come è provato (2026-12-27)

| ChangeSet | Che cosa fa |
| --- | --- |
| `-62` | `pratiche.vw_stati_pratica_vivi`: quando una pratica è ancora viva, in una sede sola |
| `-63` | `script.fn_get_risorsa_umana_id_for_user`: la risorsa umana di chi agisce; era scritta dentro la chiusura della richiesta |
| `-64` | cinque funzioni leggono dalle due sedi comuni. Firme e risultati invariati |
| `-65` | `pratiche.vw_stati_flusso_aperti`: quando uno step è ancora aperto, in una sede sola; la legge anche `pratiche.fn_pratica_flussi_aperti` |
| `-66` | `pratiche.fn_agenda_contesto`, `fn_agenda_voci`, `fn_agenda_conteggi` |

Più tre CSV: l'azione `vedi_agenda_reparto` (49), i parametri `AGENDA_SCADENZA_PRESTO_GG` e `AGENDA_SCADENZA_PROSSIMA_GG` (78, 79),
i tre indici.

**Un difetto trovato provando, e corretto.** Con la row level security attiva la prima stesura impiegava 2,5 secondi per 28
pratiche, e pochi millisecondi da proprietario: `flussi` e `pratiche` erano rilette in join, e la policy si ricalcolava per ogni coppia
di righe. Ora ogni tabella si legge una volta. La coda di lavoro aveva lo stesso difetto (da 700 a 50 millisecondi), ed è curata nella
`-64` perché la home ora la chiama a ogni ritorno. Tempi presi sullo scratch, con policy forzate: dicono la forma, non la durata vera.

**Le prove** (scratch, transazione annullata):

- ⚠️ Conteggi prima della verifica: quelli finali sono in §7.6.
- `pratiche/test-agenda-operatore-v1`: 29 su 29. Con la row level security forzata su `pratiche` e `flussi` i casi 17 e 18 sono
  rossi e il file si ferma dopo il 24, perché la forzatura lega anche i verbi `SECURITY DEFINER`;
- cinque mutazioni del corpo, tutte prese dal test. La prima volta una passava (l'esclusione delle pratiche riservate): aggiunto il caso;
- la coda nuova e la vecchia rendono le stesse righe nello stesso ordine, sul mondo del test;
- 80 pgTAP vicini, nessun rosso nuovo; andata e ritorno identici al vivo; i guardrail statici verdi.

**Non provato** (⚠️ aggiornato in §7.6)**:** il test come applicazione (dopo l'apply), i caricatori dei tre CSV (simulati con `INSERT`), il database costruito da zero,
`pratiche/test-workflow-definizioni-fase0` (comincia fuori dalla transazione, e lo strumento lo rifiuta).

### 7.5 Consegna al BE/FE (dopo l'apply)

| Che cosa | Contratto |
| --- | --- |
| Le voci | `SELECT * FROM pratiche.fn_agenda_voci(vista) WITH ORDINALITY … ORDER BY ordinality LIMIT n`; vista `PERSONALE` o `REPARTO` |
| I conteggi | `SELECT * FROM pratiche.fn_agenda_conteggi(vista)`: una riga per fascia, anche a zero. `giorni` dà il numero dell'etichetta «entro N giorni» |

- **Tipi**: `ATTIVITA`, `PRATICA`, `RICHIESTA_DA_CHIUDERE`, `RICHIESTA_INVIATA`, `RISPOSTA_DA_LEGGERE`. **Fasce**: `RISPOSTA`, `SCADUTA`, `OGGI`, `PRESTO`,
  `PROSSIMA`, `OLTRE`, `SENZA_DATA`, `IN_ATTESA`, `SOSPESA`; solo nei conteggi, `DA_PRENDERE`. Servono le etichette it e en.
- **I gesti delle richieste** usano la colonna `richiesta`: ha le stesse chiavi di `pratiche.vw_richieste_amministratore`, che il pannello legge già.
- **L'endpoint non chiede l'area `pratiche`**: chi non può leggerle riceve le sole richieste, e la riga `DA_PRENDERE` non c'è.
- **La scelta «Tutto il reparto»** si mostra a chi ha l'azione `vedi_agenda_reparto` **e** un reparto. Senza l'azione il database risponde
  `E_PERMESSO_NEGATO`. Nessun profilo la riceve alla nascita: la dà Tid dal pannello dei permessi.
- **Una voce `PRATICA`** non ha un `flusso_id`: il click apre la pratica, senza un passo evidenziato.
- **Una copia da ritirare**: `richieste_amministratore_repository.py` riscrive la regola «pratica viva»; ora è `pratiche.vw_stati_pratica_vivi`.
  `get_risorsa_umana_id` può leggere `script.fn_get_risorsa_umana_id_for_user`.

### 7.6 La verifica in una sessione nuova (2026-12-27)

**Tre difetti di classe B, corretti nella `-66`.** Il `SUPER_ADMIN` leggeva numeri sbagliati sulle richieste:

| Caso | Prima | Ora |
| --- | --- | --- |
| step sospeso, pratica aperta | fra le scadenze | fra le sospese (§7.2 riga 1) |
| pratica della richiesta in carico, step annullato | due voci: richiesta e pratica | una, la richiesta |
| propria richiesta con lo step già completato, pratica ancora viva | due voci: da chiudere e risposta | una, da chiudere |

**Un building block in più** (ok di Tid, 2026-12-27): «step aperto» era alla seconda copia. Nasce `pratiche.vw_stati_flusso_aperti`
nella `-65`, e le due copie si ritirano; l'agenda è passata alla `-66`.

**Le prove finali** (scratch, transazione annullata): `pratiche/test-agenda-operatore-v1` 34 su 34, coi cinque casi nuovi 30-34.

⚠️ **L'indice `ix_flussi_pratica_id` serve davvero.** Senza, `pratiche.vw_richieste_amministratore` rilegge tutti i flussi sotto policy
per ogni pratica aperta da chi guarda: l'agenda di un operatore passa da 43 a 385 millisecondi (28 pratiche, policy forzate).
Arriva dal CSV `fk_index_policy`.

**Dopo l'apply (2026-12-27).** I cinque changeSet, i tre indici, l'azione 49 e i parametri 78 e 79 ci sono su dbdev e sullo scratch.
I test li ha lanciati Tid: verdi. Del «Non provato» di §7.4 resta il database costruito da zero, che lo prova la CI.

---

## 8. Il giro BE/FE (2026-12-28)

### 8.1 Che cosa è scritto

- **Backend:** `GET /api/v1/pratiche/agenda/` ([api_agenda](../../backend/pratiche/manual/api_agenda.md)). In una lettura sola: voci,
  conteggi, e `vista_reparto_disponibile` (l'azione **e** un reparto). `vista` si valida prima della query; il rifiuto del reparto
  resta del database.
- **Le due copie di §7.5, ritirate:** «pratica viva» ora si legge da `pratiche.vw_stati_pratica_vivi`; `get_risorsa_umana_id` chiama
  `script.fn_get_risorsa_umana_id_for_user`.
- **Frontend:** `AgendaPanel` in home. `RichiesteAmministratorePanel` è ritirato: la riga coi gesti è
  `RichiestaAmministratoreVoce`. Da che parte sta chi legge ora lo dice il **tipo della voce**, non l'essere `SUPER_ADMIN`: un
  amministratore può segnare letta la risposta a una sua richiesta, cosa che il pannello di prima non offriva.
- **Guide:** `gestione-pratiche` **aggiornata** (dove si vede, stato dei componenti); `architettura-permessi-e-autorizzazioni`
  **coerente**.

### 8.2 Scelte di questa sessione, che Tid può cambiare

- Tornando in home resta la vista scelta; si parte da Personale a ogni ingresso o ricarica della pagina.
- Una richiesta inviata e già oltre la data non porta più il segno «Scaduta» per chi ha chiesto (Q-AG-8): resta «Entro il …».
- Il `SUPER_ADMIN` legge il numero di quelle da prendere senza il rimando: «Le mie attività» mostra la coda solo a chi ha un
  emittente suo, e lui non ce l'ha nemmeno dopo averne scelto uno (Q-AG-9, §8.4).
- Si leggono fino a 200 voci, 25 alla volta. Oltre, il pannello dice quante non sono mostrate.
- `GET …/richieste-amministratore/` e `…/tutte-le-aziende/` restano nel backend, ma il frontend non li chiama più.

### 8.3 Da guardare al collaudo

- [ ] un operatore con attività scadute, di oggi, senza data e sospese: numeri in testa e sezioni
- [ ] il click su un'attività (passo evidenziato) e su una pratica senza passi
- [ ] il reparto: dare `vedi_agenda_reparto` dal pannello dei permessi a chi ha un reparto; assegnatario, «Non assegnata», sotto-reparti
- [ ] chi ha l'area `pratiche` bloccata: le sole richieste
- [ ] il `SUPER_ADMIN`: una richiesta di un'altra azienda (solo «Passa a …»), poi presa in carico e risposta
- [ ] il `SUPER_ADMIN` con «tutti gli emittenti»: l'azienda su ogni attività
- [ ] telefono e tema scuro

### 8.4 La verifica in una sessione nuova (2026-12-28)

Quattro difetti nel frontend, corretti, ognuno col suo test in `AgendaPanel.spec.js`:

| Classe | Caso | Prima | Ora |
| --- | --- | --- | --- |
| B | «tutti gli emittenti» | l'azienda della voce non compariva mai: il pannello guardava se il blocco `emittente_attivo` c'è, e c'è sempre | la dice `perimetroMultiEmittente` |
| B | `SUPER_ADMIN` con un'azienda scelta e attività da prendere | leggeva «scegli un emittente dalla barra in alto», già fatto e inutile | il solo numero |
| B | «Mostra altre» o il cambio di vista falliti | la finestra restava avanti: vicino al tetto il pulsante spariva, e le voci mancanti sembravano oltre il tetto | si torna alla finestra delle voci a video, e si può riprovare |
| B | richiesta col passo sospeso, pratica aperta | sotto «Sospese» ma col segno «In attesa» o «In carico» | «Sospesa» |

**Q-AG-9, aperta:** il `SUPER_ADMIN` che ha scelto un'azienda deve avere la sua coda in «Le mie attività»? Oggi il database gli conta
le attività da prendere, ma home e lista delle pratiche leggono solo l'emittente di permesso (`emittenteCorrente`), che lui non ha.
Se sì, cambia lo store delle pratiche, fuori da questo giro; se no, resta il numero senza rimando.
