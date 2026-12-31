# Brief DB — L'agenda dell'operatore e gli avvisi al login

> **Destinatari:** team DB (`dev/db-tid`) per §5; poi il BE/FE per §6.
>
> **Tipo:** brief di cantiere. Il modello sta nell'analisi
> [analisi-gestione-operativa-attivita](analisi-gestione-operativa-attivita.md) §2, §3.1 e §10.6: qui c'è il lavoro.
>
> **Aperto il** 2026-12-27, dalla sessione BE/FE · **Ultima revisione:** 2026-12-30

---

## ⏭️ Chi riparte — aggiornato al 2026-12-30

**Riparte: Tid**, con l'apply delle due righe di seed della colonna «In carico a» (§11.4), poi col
[collaudo a video](collaudo-in-app-agenda-operatore-e-calendario.md) di agenda, calendario ed eventi.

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
| 4-ter | ✅ | l'agenda laterale, in ogni pagina: BE/FE (2026-12-28) | §9 | — |
| 5 | Tid | il collaudo a video, sul copione da spuntare | [copione](collaudo-in-app-agenda-operatore-e-calendario.md) | 4-ter |
| 6 | ✅ | il calendario completo (giorno, settimana, mese) in una pagina sua: FE (2026-12-28) | §9.2-bis | — |
| 6-bis | ✅ | `/verifica` di agenda laterale e calendario (2026-12-28): quattro difetti corretti | §9.5 | — |
| 7 | ✅ | gli eventi dell'operatore: il modello, applicato (DB, 2026-12-28) | §10 | — |
| 8 | ✅ | leggere, creare e modificare un evento, dal pannello e dal calendario: BE/FE (2026-12-29) | §10.7 | — |
| 9 | ✅ | `/verifica` degli eventi in una sessione nuova (2026-12-29): un difetto corretto | §10.8 | — |
| 10 | ✅ | dal collaudo: chi ha in carico il passo, il responsabile dalla scheda, il dato «In carico a»: BE/FE (2026-12-29) | §11.1 | — |
| 11 | ✅ | la colonna «In carico a» a catalogo e nel preset: scritta e provata (DB, 2026-12-30) | §11.4 | — |
| 11-bis | Tid | l'apply dei due CSV | §11.4 | 11 |
| 12 | Tid | guardare la colonna nella lista pratiche | §11.3 | 11-bis |

**Decisioni aperte di Tid:** nessuna. Q-AG-9 è decisa e scritta (§9.6).
**Da committare:** i due CSV di §11.4, con questo brief e `PROJECT_CONTEXT.md`.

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
- ⚠️ Superata il 2026-12-28 (§9.6). Il `SUPER_ADMIN` legge il numero di quelle da prendere senza il rimando: «Le mie attività» mostra
  la coda solo a chi ha un emittente suo, e lui non ce l'ha nemmeno dopo averne scelto uno (Q-AG-9, §8.4).
- Si leggono fino a 200 voci, 25 alla volta. Oltre, il pannello dice quante non sono mostrate.
- `GET …/richieste-amministratore/` e `…/tutte-le-aziende/` restano nel backend, ma il frontend non li chiama più.

### 8.3 Da guardare al collaudo

> ➡️ Dal 2026-12-28 si spunta nel [copione](collaudo-in-app-agenda-operatore-e-calendario.md), che comprende §8.3, §9.3 e §9.6.

> ⚠️ Il pannello non è più in home: è a destra, in ogni pagina (§9). I casi da provare restano questi, più quelli di §9.3.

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

> ⚠️ Q-AG-9 è decisa il 2026-12-28: §9.6.

**Q-AG-9:** il `SUPER_ADMIN` che ha scelto un'azienda deve avere la sua coda in «Le mie attività»? Oggi il database gli conta
le attività da prendere, ma home e lista delle pratiche leggono solo l'emittente di permesso (`emittenteCorrente`), che lui non ha.
Se sì, cambia lo store delle pratiche, fuori da questo giro; se no, resta il numero senza rimando.

---

## 9. L'agenda laterale (Tid, 2026-12-28)

### 9.1 Le decisioni

Due decisioni di Tid cambiano ciò che era scritto:

| Prima | Ora |
| --- | --- |
| un pannello solo, in home (analisi §10.6) | l'agenda sta a **destra, in ogni pagina**, e si apre e si chiude. In home nasce aperta, altrove chiusa |
| «non è un calendario classico» (analisi §2.1); gli appuntamenti fuori dal perimetro (§1) | la settimana in testa, poi un calendario completo, e **eventi descrittivi** dell'operatore, visibili a lui solo o al suo reparto. In futuro il collegamento a un calendario esterno (Google) |

Le fasce restano: sono i numeri in testa, e il filtro dell'elenco.

### 9.2 Che cosa è scritto

- **Backend:** `GET /pratiche/agenda/` accetta `fascia`, e `dal` con `al`. Coi giorni restano fuori le risposte, le richieste in
  attesa e le sospese (Q-AG-3, Q-AG-4, Q-AG-8). I conteggi non seguono i filtri. Nessun cambiamento al database.
- **Frontend:** `AgendaLaterale` nel layout, `AgendaSettimana`, lo store `core/stores/agenda.js`. `AgendaPanel` esce dalla home.
- **In testa all'elenco** risposte da leggere e scadute, qualunque giorno si guardi; sotto, il giorno scelto. Il clic su un numero
  mostra solo quella fascia: è la strada per senza data, sospese, in attesa e «più avanti».
- **Chiusa**, una striscia coi numeri di scadute e oggi. Sotto i 1280 px, o con due schede affiancate, è un drawer che si apre
  dalla topbar.
- **Due ricordi per utente**, home e altre pagine, nel browser.
- ⚠️ **Si aggiorna da sola ogni 5 minuti**, oltre che al ritorno in home e quando cambia una pratica. §6 lo escludeva perché in home
  bastava la rilettura a ogni ritorno; un pannello sempre a video non ha un ritorno. Non è un avviso periodico: aggiorna i numeri.

**Guide verificate** (2026-12-28): `gestione-pratiche` **guida indietro**, aggiornata; `architettura-permessi-e-autorizzazioni` §6.5
**guida indietro** (diceva che la risposta arriva nella home), aggiornata.

### 9.2-bis Il calendario (2026-12-28)

- `AgendaView`, rotta `/agenda`, si apre dal pannello sul giorno che si guarda. Solo frontend: legge lo stesso endpoint, con `dal` e `al`.
- Giorno, settimana, mese; Personale o Tutto il reparto per chi può. È una pagina della home: non apre una scheda.
- **Niente griglia oraria**: una scadenza ha un giorno, non un'ora. Arriva con gli eventi.
- Le voci si aprono e non si trascinano: spostarle sarebbe un rinvio, che è fuori.
- Il mese mostra tre voci per giorno, le altre si aprono col giorno. Si leggono fino a 1.000 voci per periodo; oltre, dice quante mancano.
- Un periodo non letto dice l'errore e si riprova: non mostra una griglia vuota.
- Accanto al calendario il pannello nasce chiuso, con un ricordo suo.

### 9.3 Da guardare al collaudo

- [ ] dalla home a un'altra pagina: si ritira; aperta lì, resta aperta cambiando pagina
- [ ] una lista larga col pannello aperto, a 1280 px e oltre
- [ ] due schede affiancate, tablet e telefono: il pulsante in topbar e il drawer
- [ ] il calendario: i tre modi, il reparto, il telefono, il ritorno dopo aver aperto una pratica
- [ ] la settimana prima e dopo, un giorno passato, il clic su un numero e il ritorno

### 9.4 Che cosa manca

> ⚠️ Letto insieme a §10.1, che ne corregge tre punti; la forma proposta è in §10.3.

**Gli eventi (richiesta al team DB, forma da proporre).** Un evento non è uno step: ha una tabella sua, fuori da `pratiche.flussi`, e non
è l'`ext_appuntamento` della guida, che è l'estensione di uno step.

- titolo, note, inizio e fine; oppure giornata intera; il proprietario; visibilità **solo io** o **il mio reparto** (Tid, 2026-12-28),
  applicata dal database;
- adatto fin da subito a un calendario esterno: identificativo stabile, istanti col fuso, ricorrenza;
- entra nell'agenda come un tipo di voce in più, senza una fascia di scadenza: un evento passato non è «scaduto».
- **Deciso (Tid, 2026-12-28):** «il mio reparto» comprende i **sotto-reparti**, a ogni livello, come la vista di Q-AG-2. Lo modifica e
  lo elimina **solo chi l'ha creato**: gli altri lo leggono.
- **Deciso (Tid, 2026-12-28): un collegamento facoltativo a un cliente o a una pratica.** L'evento resta descrittivo; dal
  collegamento si apre la scheda. Il cliente è il `billing_account`, non il soggetto. Precisazioni della sessione BE/FE, da
  confermare nel giro DB:
  - uno dei due, non tutti e due: la pratica porta già il suo cliente;
  - il collegato è della stessa azienda dell'evento;
  - l'evento non impedisce di cancellare il collegato: perde il collegamento e resta;
  - il collegamento non dà diritti: chi legge un evento di reparto ma non può leggere quella pratica (riservata, o area bloccata) vede
    l'evento senza i dati del collegato. La lettura dice se il collegato c'è ma non è leggibile;
  - la lettura porta già codice e nome del collegato, per non cercarli a parte.

### 9.5 La verifica (2026-12-28)

Quattro difetti nel frontend, corretti, ognuno col suo test:

- **Un gesto su uno step non aggiornava l'agenda.** Avviare, completare, assegnare o creare uno step non annunciava che la pratica
  era cambiata: la voce appena completata restava a video fino a cinque minuti. Ora lo annuncia `PraticheDashboard`.
- **Pannello e calendario non si avvisavano.** Una richiesta lavorata da uno dei due restava com'era nell'altro. Ora il gesto
  annuncia la pratica cambiata, e rileggono tutti e due: `RichiestaAmministratoreVoce` non emette più `lavorata`, e
  `useRispostaRichiesta` non riceve più la funzione di rilettura.
- **Il giorno scelto si perdeva** se lo si sceglieva durante una lettura di sfondo e una lettura falliva.
- **Passata la settimana**, col pannello aperto, un giorno scelto prima restava fuori dai sette letti, e il pannello diceva «niente in
  scadenza» di un giorno che non aveva letto.

Un documento salvato dal suo dominio (un preventivo accettato dalle vendite) non annuncia la pratica che ne avanza: lì vale il giro dei
cinque minuti.

### 9.6 Q-AG-9: il `SUPER_ADMIN` lavora le pratiche dell'azienda scelta (Tid, 2026-12-28)

**Decisa: sì, per coda, lista e creazione.** Dentro l'azienda che ha scelto, il `SUPER_ADMIN` ha la sua coda in «Le mie attività»,
la lista delle pratiche e «Nuova pratica». Su «Tutti gli emittenti» resta com'era: il numero nell'agenda, senza rimando.

- Solo frontend: lo store delle pratiche, `PraticheHome` e `AgendaPanel` leggono `auth.emittenteScritturaId` (l'azienda dell'operatore,
  o quella scelta) e non più `emittenteCorrente` (la sola azienda di permesso). Database e backend non cambiano.
- Provato sul database con un `SUPER_ADMIN` costruito e due aziende: `test_pratiche_super_admin_db`. Frontend: `pratiche.spec.js`.
- [ ] al collaudo: da `SUPER_ADMIN`, dentro un'azienda e poi su «Tutti gli emittenti»

---

## 10. Gli eventi dell'operatore: l'analisi del team DB (2026-12-28)

Letta sulla doc auto-generata e, in sola lettura, sul repository dell'agenda. Che cosa è costruito: §10.4.

### 10.1 Le correzioni a §9.4

| # | §9.4 dice | Che cosa risulta | Che cosa si propone |
| --- | --- | --- | --- |
| 1 | l'evento entra nell'agenda come un tipo di voce in più | `pratiche.fn_agenda_voci` rende **tutte** le voci, senza periodo, e i conteggi le contano. Un evento che si ripete senza fine non ha un insieme intero da rendere | una lettura a parte, **per periodo**. Voci, conteggi e firme di oggi non cambiano; pannello e calendario uniscono le due letture |
| 2 | «il mio reparto» come la vista di Q-AG-2 | sono due versi opposti: quella vista dice quali reparti vede **chi guarda**, qui si dice a quali reparti si mostra **chi scrive** | Q-AG-10 |
| 3 | il collegato è della stessa azienda dell'evento | dell'azienda dell'evento non si dice niente. I reparti (`config.unita_organizzative`) non hanno un'azienda: un evento di reparto senza azienda lo leggerebbero gli operatori di tutte | Q-AG-11 |

### 10.2 Le decisioni Q-AG-10 … Q-AG-13 (Tid, 2026-12-28)

Accettate come proposte.

| # | Domanda | Decisione |
| --- | --- | --- |
| Q-AG-10 | Rossi è nel reparto Vendite e condivide un evento col «mio reparto». Chi lo legge? | **Vendite e i reparti sotto**, come dice §9.4 alla lettera. Il reparto sopra Vendite no. L'alternativa è il verso della vista del reparto: Vendite e chi sta **sopra** |
| Q-AG-11 | Di quale azienda è un evento? | **Quella di chi lo crea** (l'azienda dell'operatore, o quella scelta dal `SUPER_ADMIN`). Su «tutti gli emittenti» si crea solo un evento «solo io», senza collegamento. I propri eventi si vedono sempre, qualunque azienda sia scelta |
| Q-AG-12 | Il `SUPER_ADMIN` legge gli eventi «solo io» degli altri? | **No**: «solo io» vale per tutti, e lo applica il database. Anche quelli di reparto li legge solo se è fra i destinatari |
| Q-AG-13 | Fin dove arriva la ricorrenza nel primo giro? | Ogni N **giorni, settimane** (coi giorni scelti)**, mesi o anni**, senza fine o fino a una data. Si modifica o si elimina **la serie intera**; di una serie si può **saltare una data**. Spostare una sola data = saltarla e creare un evento singolo |

### 10.3 La forma proposta

- **`pratiche.eventi_agenda`**: un `uuid` stabile, da usare col calendario esterno; proprietario (l'utente della sessione, fermo dopo la nascita);
  titolo, note, visibilità; azienda e reparto; conto cliente **o** pratica, mai tutti e due.
- **Due forme di durata, in alternativa per `CHECK`**: con orario, due istanti (`timestamptz`) e il nome del fuso, perché una riunione
  che si ripete alle 9 resti alle 9 anche dopo il cambio dell'ora; a giornata intera, due date e nessun istante.
- **La ricorrenza in colonne**, non in un testo libero: la regola si controlla con `CHECK` e si traduce nel formato dei calendari
  (iCalendar) senza perdite. ⚠️ Le date saltate stanno sulla riga dell'evento, non in una tabella figlia (§10.4).
- **Il reparto si scrive sull'evento**: se Rossi cambia reparto, i vecchi eventi restano a chi li leggeva. ⚠️ Un evento non deve
  impedire di spegnere un reparto: la chiave va dichiarata fra le eccezioni dei blocchi automatici.
- **Tre verbi**: salva (crea o riscrive), salta una data, elimina (⚠️ crea e modifica sono uno solo, §10.4). L'applicazione ha la sola lettura della tabella.
- **La lettura per periodo**: una riga per occorrenza, in ordine, con un periodo massimo. Il collegato arriva con codice e nome; se chi
  legge non può vederlo, la riga dice solo che c'è.
- **Cancellare una pratica** collegata svuota il collegamento e lascia l'evento. Il conto cliente non si cancella mai, quindi lì il caso non esiste.
- **Niente area `pratiche`**: gli eventi li ha anche chi l'ha bloccata, come le richieste (Q-AG-5).
- **Niente storico**: una copia di note private sarebbe un secondo posto da proteggere, per un dato che non è un documento.
- **Dove si vede**: in «Personale» i propri eventi e quelli condivisi con chi guarda; in «Tutto il reparto» i soli condivisi.

**Fuori:** il collegamento a Google, gli inviti ad altre persone, i promemoria.

**Garanzie ritirate:** nessuna. **Guide:** `gestione-pratiche`, §«L'agenda dell'operatore», è **indietro** (non nomina gli eventi) e si
aggiorna nel giro; `architettura-permessi-e-autorizzazioni` si rilegge prima di scrivere le policy: una riga che nemmeno il
`SUPER_ADMIN` legge (Q-AG-12) lì va detta.

⚠️ **Numeri dei changeSet:** lo stesso giorno un'altra sessione DB lavora all'immagine del soggetto, nello
stesso albero: occupa già `20261227-68` … `-77`. Gli eventi partono da `20261228-01` (Tid). In
comune ci sono anche sei file non committati: i CSV di codici, messaggi, lucchetti ed eccezioni ATTIVO, il loop dei grant e il
provisioning. Si modificano per righe, rileggendoli subito prima.

### 10.4 Che cosa è scritto e come è provato (2026-12-28)

| ChangeSet | Che cosa fa |
| --- | --- |
| `-01`, `-03` | `pratiche.eventi_agenda`, e la sua policy di sola lettura |
| `-02` | `script.fn_get_uo_superiori_ids_for_user` e `script.fn_scope_evento_agenda`: chi legge un evento |
| `-04` | `pratiche.fn_evento_occorrenze`: la regola di ricorrenza, in una sede sola |
| `-05` | i verbi `pratiche.fn_salva_evento_agenda`, `fn_salta_data_evento_agenda`, `fn_elimina_evento_agenda` |
| `-06` | `pratiche.fn_agenda_eventi`: la lettura per periodo |
| `-07` … `-09` (`90_end`) | la chiave verso `django.auth_user`; la postura; i lucchetti di colonna |

Più dieci righe in cinque CSV (due codici d'errore coi messaggi, due lucchetti, due eccezioni ATTIVO, due FK senza indice) e la postura nelle
altre due sedi.

**Che cosa è cambiato rispetto a §10.3:**

- **crea e modifica sono un verbo solo**: i controlli sono gli stessi, e in due corpi divergerebbero;
- **le date saltate stanno sulla riga dell'evento**: una tabella figlia avrebbe voluto una policy sua per ripetere la stessa regola;
- **saltata l'ultima data, la serie si elimina**: resterebbe una riga che nessuno può più vedere né togliere. Per la stessa ragione una
  modifica che non lascia nessuna data è rifiutata;
- **chi ha perso l'accesso alla pratica corregge ancora il suo evento**: il collegamento si controlla solo quando cambia.

**Le prove** (scratch, da proprietario, transazione annullata; i CSV simulati con le righe generate dai file):

- `pratiche/test-eventi-agenda-v1`: 60 su 60 (63 dopo la verifica, §10.6), con le policy forzate dove si legge;
- quattordici mutazioni del corpo: dodici prese alla prima corsa. Una ha chiesto un caso in più (il 60, il collegato di un'altra azienda); l'altra
  non è raggiungibile, perché il vincolo tiene vuoto il reparto di un evento `PERSONALE`;
- 28 pgTAP vicini, nessun rosso nuovo; `script/test-policy-funzioni-cost-v1` adeguato con la misura della funzione di scope. Erano già
  rossi senza questo giro `dbops/test-dbops-sola-lettura-app-v1` (2) e `script/test-rubinetto-primo-motivo-v1` (1, il conteggio che aspetta
  l'apply dell'immagine del soggetto);
- con le automazioni montate, un reparto che ha degli eventi si spegne;
- ritorno di `-01` … `-06` e `-08`: nessun oggetto resta;
- con 3.000 eventi e le policy forzate, sei settimane si leggono in circa 50 millisecondi. Dice la forma, non la durata vera;
- i guardrail statici, verdi.

**Non provato** (⚠️ dopo l'apply resta il solo database costruito da zero, che lo prova la CI)**:** come applicazione (lo scratch non lascia prendere il ruolo `zeroerp_app`: lo dicono i pgTAP dopo l'apply), i caricatori dei
CSV, il database costruito da zero, la `-07` (non è SQL da estrarre; è la copia di `20261227-55`).

⚠️ **All'apply e al commit:** quattro CSV (codici, messaggi, lucchetti, eccezioni ATTIVO), il loop dei grant, il provisioning e `test-policy-funzioni-cost-v1` portano anche le righe
dell'immagine del soggetto, non ancora committate. I due giri si committano e si applicano insieme, o si separano per righe.

**Guide verificate:** `gestione-pratiche` **aggiornata** (sezione «Gli eventi»); `architettura-permessi-e-autorizzazioni` **aggiornata** (§7.1);
`risorse-umane-e-accessi` **coerente** nella parte sul cambio di reparto. Le altre trovate da `scripts/guide_coinvolte.py` nominano gli
oggetti letti dai verbi, che non cambiano: non sono state rilette per intero.

### 10.5 Consegna al BE/FE (dopo l'apply)

| Che cosa | Contratto |
| --- | --- |
| Leggi | `SELECT * FROM pratiche.fn_agenda_eventi(dal, al, vista) WITH ORDINALITY … ORDER BY ordinality`; al massimo 366 giorni; vista `PERSONALE` o `REPARTO` |
| Crea o modifica | `pratiche.fn_salva_evento_agenda(…)` → `uid`. I parametri si passano **per nome**; senza `p_evento_uid` crea |
| Salta una data | `pratiche.fn_salta_data_evento_agenda(uid, giorno)` → vero se la serie continua, falso se era l'ultima e l'evento non c'è più |
| Elimina | `pratiche.fn_elimina_evento_agenda(uid)`: tutta la serie |

- ⚠️ **La modifica riscrive tutto**: un campo non passato si svuota. Il form parte dalle colonne `serie_*`, non da `inizio` e `fine` della riga, che
  sono dell'occorrenza aperta: rimandarle sposterebbe l'inizio della serie.
- **Il collegato** torna in `collegato_id`: per il proprietario c'è sempre, anche con `collegato_leggibile` falso. Va rimandato
  com'è, in `p_billing_account_id` (tipo `CLIENTE`) o `p_pratica_id` (tipo `PRATICA`).
- **Chi può cambiare** lo dice `mio`. Le voci di oggi e i conteggi non cambiano; il calendario unisce le due letture.
- **Gli endpoint non chiedono l'area `pratiche`**, come il resto dell'agenda. La vista del reparto segue la regola che c'è già.
- **Le ore** si mandano come istanti col fuso. I giorni della settimana vanno da 1 (lunedì) a 7 (domenica).
- **Su «tutti gli emittenti»** si crea solo un evento «solo io» senza collegamento: gli altri rispondono `E_EMITTENTE_NON_RISOLTO`.
- **Durata di chi si ripete**: meno dell'intervallo con cui si ripete (§10.6). Il rifiuto arriva sul campo `fine` o `giorno_al`.
- **Codici nuovi**, da rigenerare in `error_policies_generated.py` e nel ripiego dei messaggi: `E_EVENTO_AGENDA_NOT_FOUND`,
  `E_EVENTO_AGENDA_SENZA_REPARTO` (campo `visibilita`). Gli altri rifiuti portano il campo da accendere.
- **Doc backend**: gli endpoint nuovi, accanto ad `api_agenda`.

### 10.6 La verifica in una sessione nuova (2026-12-28)

Corretto nei file `20261228-01` … `-06`, non ancora applicati:

| Classe | Che cosa | Correzione |
| --- | --- | --- |
| B | il vincolo sull'ordine delle date non fermava niente: `inizio < fine OR giorno_dal <= giorno_al` con una forma di durata sempre vuota dà `NULL`, e un `CHECK` nullo passa. Lo copriva solo il verbo | `coalesce(inizio < fine, giorno_dal <= giorno_al)`; caso 62 |
| C | l'azienda era `emittente_fiscale_id`: una tabella nuova usa `emittente_soggetto_ruolo_id` (linee guida SQL §2, Tid 2026-10-04) | colonna, chiave, policy, verbo, lettura e i due CSV. `fn_agenda_eventi` rende ancora `emittente_fiscale_id`: per il BE/FE non cambia niente |
| C | il caso 50 passava con qualunque errore; mancavano la lettura dei clienti e la sessione di un'altra veste | il 50 chiede il codice; casi 61 e 63 |
| C | cinque `COMMENT` che elencano chi legge la funzione non nominavano gli eventi | riscritti in `-02`, `-05`, `-06`, dal testo vivo |

**Prove:** 63 su 63, e più di sessanta test vicini, senza rossi nuovi. Restano i limiti di §10.4.

**Q-AG-14, decisa come proposta (Tid, 2026-12-28): un evento che si ripete dura meno del suo passo.** Senza limite, un evento condiviso
che si ripete ogni giorno, con l'anno di fine sbagliato (2207 per 2027), dopo decenni si sovrappone a sé stesso migliaia di volte: sei
settimane del 2100 rendevano 26.705 righe a tutto il reparto.

- `20261228-10`: il vincolo `chk_eventi_agenda_ricorrenza_durata`. `20261228-11`: il rifiuto del verbo, `E_PARAMETRO_INVALIDO` sul campo
  `fine` o `giorno_al`.
- Il passo si conta sul calendario dalla prima occorrenza, non in giorni fissi: «ogni tre mesi» ammette un evento lungo tutto il trimestre.
  `giorno_al` è compreso, quindi una giornata intera si ripete ogni giorno. Con un orario si confrontano le ore sull'orologio.
- Con SETTIMANA il passo è `ripeti_ogni` settimane, anche se i giorni scelti sono più d'uno: un evento di tre giorni che comincia il lunedì e il
  mercoledì si sovrappone a sé stesso, ma non cresce nel tempo.
- **Prove:** casi 64-66, col vincolo e il verbo sugli stessi quattordici casi; 66 su 66 sullo scratch, andata e ritorno. Applicati il 2026-12-28, coi
  pgTAP verdi (Tid).

**Il test dell'immagine del soggetto**, rosso dopo l'apply, era un difetto del test: una riga stampata cominciava per `ok` e `pg_prove` la
contava. Corretto, 33 su 33 su dbdev come applicazione.

### 10.7 Il giro BE/FE (2026-12-29)

**Che cosa è scritto**

- **Backend:** `agenda/eventi/` ([api_eventi_agenda](../../backend/pratiche/manual/api_eventi_agenda.md)): lettura per periodo, crea,
  riscrivi, elimina, salta una data. La modifica è un `PUT` e **rifiuta un corpo senza tutti i campi**: il verbo svuota ciò che non riceve.
- **Frontend:** `EventoAgendaDialog` (il form), `EventoAgendaVoce` (la voce coi suoi gesti), `PraticaLookup`, `useEventoAgenda`. «Nuovo
  evento» sta nel pannello e nel calendario. Un gesto annuncia l'evento cambiato, e rileggono tutti e due.
- **Voci, conteggi e numeri in testa non cambiano.** Un evento è un elemento a parte, col suo colore: niente fascia, niente «scaduto». Se
  dura più giorni sta in ognuno. Nella settimana lo dice un punto.
- I due codici d'errore erano già rigenerati, nel giro dell'immagine del soggetto: qui non sono stati toccati.

**Scelte di questa sessione, che Tid può cambiare**

- Il clic su un proprio evento nel calendario apre il form; su quello di un collega apre il giorno, dove si legge coi dettagli.
- Dal collegamento a un cliente si apre la scheda del suo **soggetto**: la lettura dà quello, non l'id della lista clienti.
- Spostando l'inizio la durata resta. Un evento nuovo dura un'ora: dalla prossima se è per oggi, altrimenti dalle 9.
- Nel mese il tetto di tre per giorno vale per eventi e voci insieme, con gli eventi davanti.
- Il calendario non ha ancora una griglia delle ore: l'orario è scritto sull'evento.

**Le prove:** endpoint col repository finto (9) e sul DB vero, in transazione annullata (6): serie saltata fino all'ultima data,
collegamento conservato senza la lettura, rifiuti col loro campo, evento di un altro. Frontend: form (9), voce (6), pannello, calendario e
colonna laterale. **Non provato:** niente è stato visto a video; il copione è in [§10-bis](collaudo-in-app-agenda-operatore-e-calendario.md).

**Guide verificate** (2026-12-29): `gestione-pratiche` **guida indietro** (non diceva dove si scrive un evento), aggiornata;
`architettura-permessi-e-autorizzazioni` §7.1 **coerente**.

### 10.8 La verifica degli eventi in una sessione nuova (2026-12-29)

**Un difetto corretto (B), nel form:** un evento a cavallo della notte, reso «Tutto il giorno» e poi spostato, perdeva un giorno: l'ora
rimasta sotto accorciava lo spostamento. A giornata intera ora contano i soli giorni (caso 10 di `EventoAgendaDialog.spec`, rosso prima).

Backend, verbi e guide degli eventi: letti a confronto, nessuna differenza dal contratto di §10.5.

---

## 11. Chi ha in carico la pratica, nella lista (Tid, 2026-12-29)

Dal collaudo: assegnato uno step, la colonna «Assegnata a» della lista pratiche resta vuota. Non è un errore del dato. Le assegnazioni sono due:
`pratiche.pratiche.risorsa_umana_id` è il responsabile della pratica, `pratiche.flussi.risorsa_umana_id` l'operatore dello step. La colonna
legge la prima, e nessuna schermata la scriveva.

**Decisione (Tid, 2026-12-29):** le due restano distinte. La lista prende una colonna in più, e il responsabile si sceglie dalla scheda.

### 11.1 Che cosa è scritto (BE/FE)

- **Lista pratiche:** ogni riga porta `in_carico_display` (gli operatori degli step aperti, in ordine di nome) e `passi_da_assegnare` (quanti step
  aperti non hanno un operatore). «Aperto» e «viva» si leggono da `pratiche.vw_stati_flusso_aperti` e `pratiche.vw_stati_pratica_vivi`.
  `in_carico_display` è già nella whitelist di ordinamento (`PRATICHE_ORDER_COLS`, `pratiche/db/pratiche_repository.py`).
- **Cella:** pronta sullo slot `cell-in_carico`. Aggiunge «Non assegnata» quando almeno uno step aperto non è di nessuno.
- **Scheda della pratica:** «Assegna», col dialog già usato per lo step. L'endpoint ora de-assegna con `null`, come quello dello step.
- **Percorso:** il passo «Adesso» dice operatore e reparto. La pratica appena creata diventa quella selezionata.
- **Rifiniture dal collaudo:** la lista pratiche ha la sua barra di scorrimento, anche col percorso aperto; gli eventi sono viola
  (`--app-evento-color`) e il punto della settimana sta fuori dal cerchio di oggi.
- Le chiavi i18n sono nei due locales, compresa `pratiche.col_in_carico`.

### 11.2 Richiesta al team DB

**Solo seed: nessuna tabella, vista o funzione cambia.** Fino ad allora la colonna non compare, e nient'altro ne dipende.

**1. `80_data/sql/ui/lista_colonna.csv`**, una riga nuova per la lista 17 (`pratiche.pratiche`); l'id lo sceglie il team DB:

| Campo | Valore |
| --- | --- |
| `codice` | `in_carico` ⛔ esatto: è il nome dello slot della cella |
| `etichetta` / `etichetta_estesa` | In carico a / Operatori degli step aperti della pratica |
| `campo_sorgente` | `in_carico_display` |
| `tipo_colonna`, `tipo_dato`, `formato` | `informazione`, `string`, `NULL` |
| `larghezza_default`, `ordine_default`, `allineamento` | 180, 55, `left` |
| `gruppo`, `gruppo_ordine` | Assegnazione, 4 (come `risorsa_umana`) |
| `filtrabile`, `ordinabile`, `esportabile` | `f`, `t`, `t` |
| `ricercabile_full`, `sensibile`, `attivo` | `f`, `f`, `t` |
| `etichetta_i18n_key` | `pratiche.col_in_carico` |
| `priorita` | 75 |
| `origine_campo`, `vuoto_ordinato_come_massimo` | come le altre colonne della lista 17 (`VISTA`), `f` |

**2. `80_data/sql/ui/lista_preset_colonna.csv`**, la colonna accesa nel preset di sistema 17, dopo «Assegnata a» (ordine 50) e prima di
«Scadenza» (60): `17,<id della colonna>,55,t,f`.

**Chi cambia per primo: il BE.** Con `ordinabile = t` e senza la whitelist, `test_liste_configurabili_seed` è rosso e la freccia risponde 400.
Al contrario la whitelist da sola non disturba. Il seed quindi si unisce dopo §11.1.

**Alla consegna si provano:** `apps.core.tests.test_liste_configurabili_seed` e, con `ZEROERP_TEST_DB_E2E=1`,
`apps.core.tests.db.test_lista_proiezione_campo_sorgente`. Il secondo controlla che `in_carico_display` arrivi davvero nella riga.

**Limite noto:** l'esportazione porta i soli nomi. «Non assegnata» è della cella, non del dato.

### 11.3 Da guardare al collaudo

- [ ] la lista mostra «In carico a» accanto ad «Assegnata a»; assegnando uno step si riempie senza F5
- [ ] scheda della pratica → «Cambia responsabile»: si riempie «Assegnata a», e la pratica senza step aperti entra nell'agenda di chi è scelto
- [ ] svuotando reparto e operatore nel dialog, la pratica torna senza responsabile

**Guide verificate** (2026-12-29): `gestione-pratiche` **guida indietro** (non distingueva il responsabile dall'operatore dello step), aggiornata;
`configurazione-liste` §10.1 **coerente**.

### 11.4 Che cosa è scritto lato DB (2026-12-30)

Solo i due CSV, nessun changeSet nuovo: li ricaricano i loader `runOnChange` che ci sono già.

- `lista_colonna.csv`: la riga **1354**, coi valori di §11.2. L'id è libero sullo scratch e su dbdev.
- `lista_preset_colonna.csv`: `17,1354,55,t,f`.

**Le prove** (scratch, transazione annullata, i due CSV interi riscritti con un upsert): la colonna è nel preset 17, visibile, fra «Assegnata a»
e «Scadenza»; dodici pgTAP delle liste danno lo stesso esito senza e con le righe. Tre avevano già dei rossi, uguali nelle due corse, che
non sono stati indagati: `test-ui-catalogo-liste-v1` (8), `test-lista-colonna-vuoto-ordinato-come-massimo-v1` (1),
`test-lista-competenza-gruppi-colonna-emittente-v1` (1).

**Non provato:** il caricatore vero dei CSV, e i due test Django di §11.2, perché sul server DB non c'è l'ambiente del backend. Il primo
(`test_liste_configurabili_seed`) non usa il database e gira in CI; il secondo si lancia dal server backend dopo l'apply. Che
`in_carico_display` stia in `PRATICHE_ORDER_COLS` è stato letto sul codice.

**Guide verificate** (2026-12-30): `configurazione-liste` **coerente**; `gestione-pratiche` **coerente** (nomina già «In carico a»).
