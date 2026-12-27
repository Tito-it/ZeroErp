# Brief DB — L'agenda dell'operatore e gli avvisi al login

> **Destinatari:** team DB (`dev/db-tid`) per §5; poi il BE/FE per §6.
>
> **Tipo:** brief di cantiere. Il modello sta nell'analisi
> [analisi-gestione-operativa-attivita](analisi-gestione-operativa-attivita.md) §2, §3.1 e §10.6: qui c'è il lavoro.
>
> **Aperto il** 2026-12-27, dalla sessione BE/FE · **Ultima revisione:** 2026-12-27

---

## ⏭️ Chi riparte — aggiornato al 2026-12-27

**Riparte: il team DB**, col giro di §5. Le decisioni sono prese (§4); niente è costruito.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ | le domande Q-AG-1 … Q-AG-5, decise (Tid, 2026-12-27) | §4 | — |
| 2 | team DB | la lettura dell'agenda, personale e del reparto, i conteggi, i pgTAP, la doc | §5 | — |
| 3 | Tid | apply e doc auto-generata | — | 2 |
| 4 | team BE/FE | endpoint e pannello in home | §6 | 3 |
| 5 | Tid | il collaudo a video | — | 4 |

**Decisioni aperte di Tid:** nessuna.
**Da committare:** questo brief e i rimandi negli altri documenti.

**Brief vicini verificati (2026-12-27):**

- [analisi-gestione-operativa-attivita](analisi-gestione-operativa-attivita.md): l'analisi da cui nasce. È dichiarata «non
  implementativa», e resta aperta per ciò che qui è fuori (§1).
- [brief-db-richiesta-all-amministratore](brief-db-richiesta-all-amministratore.md): costruito, aspetta il solo collaudo. Il suo
  pannello in home è quello che qui diventa l'agenda.
- [gestione-pratiche-come-procedere](gestione-pratiche-come-procedere.md): il motore. Nessuna sovrapposizione.
- [brief-be-pratiche-perimetro-emittente-lato-python](brief-be-pratiche-perimetro-emittente-lato-python.md): tocca il parametro
  emittente delle liste. L'agenda non lo riceve dal client (§5): non dipende da quel lavoro.
- `work-done/2026/brief-design-coda-lavoro-mie-attivita`: la coda per assegnazione. Resta com'è (§2).

**Guide**, da `scripts/guide_coinvolte.py` su coda, flussi, pratiche e sospensioni. Esito provvisorio, dalle sezioni lette: lo
conferma il team DB all'inizio del suo giro.

- `gestione-pratiche`: **guida indietro**. Non descrive l'agenda: si aggiunge la sezione nel giro che la costruisce.
- `architettura-permessi-e-autorizzazioni`: **da leggere** per l'azione di processo nuova (§4.1).
- `risorse-umane-e-accessi`, `audit-e-tracciabilita`, `uso-di-obsoleto`, `gestione-pratiche-configurazione`: **da leggere**.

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

- [ ] un endpoint in lettura, senza l'area `pratiche` per le richieste; per le attività vale Q-AG-5
- [ ] il pannello in home: i conteggi in testa, le voci per fascia, un'etichetta per tipo. `RichiesteAmministratorePanel` ci entra
      coi suoi gesti e non resta accanto come secondo pannello
- [ ] la scelta Personale / Tutto il reparto, visibile solo a chi ha l'azione, con assegnatario e reparto su ogni riga del reparto
- [ ] il click su un'attività apre la pratica col passo evidenziato, col link che la coda usa già (`pratica_id`, `flusso_id`)
- [ ] la rilettura a ogni ritorno in home; niente aggiornamento periodico, che è fuori dal perimetro
- [ ] una lettura fallita si dice, e non diventa «niente da fare»
- [ ] catalogo dei building block, pagina API, test
