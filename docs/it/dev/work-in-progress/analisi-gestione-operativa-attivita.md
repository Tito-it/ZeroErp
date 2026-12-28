# ZeroERP — Analisi Gestione Operativa Attivita

> Anello esterno al nucleo pratiche
> Documento di analisi — non implementativo
> 05-03-2026 (ultima revisione 2026-12-27)

---

## ⏭️ Chi riparte — aggiornato al 2026-12-27

**Riparte: nessuno, qui.** La richiesta all'amministratore (§10) prosegue nel suo brief,
[brief-db-richiesta-all-amministratore](brief-db-richiesta-all-amministratore.md); l'agenda dell'operatore e gli avvisi al login nel
[loro](brief-db-agenda-operatore-e-avvisi.md). Questa analisi resta aperta per il resto (§3.2 … §6). Le decisioni D-AO-1 … D-AO-7 sono prese.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ | la richiesta all'amministratore: modello e D-AO-1 … D-AO-3 decisi (Tid, 2026-12-27) | §10 | — |
| 1-bis | ✅ | la verifica critica dell'analisi (2026-12-27): §1 … §9 corretti, §10 completato | §10.9 | — |
| 1-ter | ✅ | l'analisi critica (2026-12-27): D-AO-7 decisa, le richieste convergono sulla pratica; due errori di fatto corretti | §10.10 | — |
| 1-quater | ✅ | D-AO-4 … D-AO-6 decise come proposte (Tid, 2026-12-27) | §10.9 | — |
| 2 | ✅ | il via al brief e ai due difetti della coda (Tid, 2026-12-27) | [brief](brief-db-richiesta-all-amministratore.md) | — |
| 3 | ✅ | le capacità del motore e la richiesta, DB e BE/FE (2026-12-27) | [brief](brief-db-richiesta-all-amministratore.md) §7.5, §7.7 | — |
| 4 | Tid | il collaudo a video, pratiche e richiesta insieme | [brief](brief-db-richiesta-all-amministratore.md) §7.7 | — |
| 4-bis | ✅ | l'agenda dell'operatore, con la consultazione del reparto per chi è autorizzato, e gli avvisi al login: DB (2026-12-27) e BE/FE (2026-12-28) | [brief](brief-db-agenda-operatore-e-avvisi.md) §8 | — |
| 5 | da definire | il resto dell'agenda: rinvii, assenze, gli altri compiti del responsabile, la vista della direzione | §2 … §6 | 4 |

**Decisioni aperte di Tid:** nessuna; Q-AG-1 … Q-AG-5 sono decise, nel brief dell'agenda.
**Da committare:** il rimando alla roadmap, qui sotto.

**Il posto nell'ordine degli sviluppi** (Tid, 2026-12-27): questo è il **passo 1** della
[roadmap](a-roadmap-2026.md), limitato alla richiesta all'amministratore, all'agenda dell'operatore e agli
avvisi al login (§2, §3.1, §10). Il resto dell'agenda (§3.2 … §6) è fuori dalla roadmap.

---

> ## ⚠️ Stato (rev. 2026-06-29)
>
> Documento **valido come visione, praticamente non realizzato**. Verifica
> effettuata contro il codice attuale:
>
> 1. **La coda lavoro NON sostituisce l'agenda — è complementare.** Ciò che è
>    stato costruito (commit `acec053c2`, pannello "Le mie attività" +
>    `fn_coda_lavoro_operatore`, vedi
>    [brief-design-coda-lavoro-mie-attivita.md](../work-done/2026/brief-design-coda-lavoro-mie-attivita.md))
>    è una **coda *pull-based* per assegnazione** (livelli
>    ASSEGNATO/REPARTO/LIBERO/COMPETENZA), **svincolata dalle date**: la
>    scadenza è solo un attributo mostrato, non l'asse organizzativo.
>    L'**agenda** di questo documento è invece la **vista temporale** (fasce
>    per scadenza, avvisi, posticipazioni) ed è **più ampia**: copre flussi di
>    pratica **+ appuntamenti + altre attività** non-pratica. Le due cose
>    coesistono, nessuna rimpiazza l'altra.
>
> 2. **Tutto il resto è da fare.** Non esiste codice per: agenda a fasce
>    temporali (operatore/responsabile/direzione), sistema avvisi,
>    posticipazione, piano ferie/assenze + riallocazione + carico.
>    ⚠️ Corretto il 2026-12-27: la sospensione del *singolo* flusso esiste
>    già (§5); manca la sua riattivazione automatica alla data prevista.
>    Nessuna entità `appuntamento`/`calendario` esiste nel codice.
>
> 3. **Punto di modello mancante.** §7.1 assume "agenda legge solo dal nucleo
>    pratiche", ma un **appuntamento non è un flusso**: l'agenda completa
>    richiede una **sorgente di attività non-pratica** (candidata: pattern C
>    `ext_appuntamento` di
>    [analisi-pratiche-domini-anello3.md §2.3-2.4](../work-done/2026/analisi-pratiche-domini-anello3.md))
>    e un'astrazione "voce d'agenda" che unifichi *flusso con scadenza* +
>    *appuntamento* + *altra attività* su un asse-data comune. Da progettare.
>
> 4. **I nomi di §1 … §7 sono quelli di marzo.** Si leggono così:
>    `flusso.operatore_id` → `flussi.risorsa_umana_id`,
>    `flusso.unita_org_id` → `flussi.unita_organizzativa_id`,
>    `data_prevista_fine` → `flussi.data_scadenza` (DATE, può mancare),
>    `flusso.stato` → `flussi.stato_id`; `data_prevista_inizio` non esiste.
>    Le tabelle sono al plurale. Le query di §8 sono riscritte il 2026-12-27.
>    Tracker autorevole prossimi passi pratiche:
>    [gestione-pratiche-come-procedere.md](gestione-pratiche-come-procedere.md).

---

## 1. Obiettivo

Fornire a ogni operatore, responsabile di reparto e direzione una visione chiara e aggiornata delle attivita in corso, in scadenza e in ritardo. Il sistema si appoggia sul nucleo pratiche: legge flussi, date, stati e operatori per costruire la vista operativa. ⚠️ «Senza modificarlo» vale per la sola lettura dell'agenda: la richiesta all'amministratore cambia la coda e la presa in carico (§10.5).

I dati di partenza esistono gia nel nucleo:
- `flusso.operatore_id` — chi deve fare
- `flusso.unita_org_id` — quale reparto
- `flusso.data_prevista_inizio / data_prevista_fine` — quando
- `flusso.stato` — a che punto siamo
- `pratica.priorita` — quanto e urgente
- `sospensione` — periodi di fermo
- `formula_tempo` — soglie warning/critico

---

## 2. Agenda Attivita

### 2.1 Concetto

> ⚠️ Superato il 2026-12-28 (Tid): l'agenda ha anche un calendario e, più avanti, gli eventi dell'operatore
> ([brief](brief-db-agenda-operatore-e-avvisi.md) §9).

Ogni operatore al login vede la propria agenda: un quadro delle attivita organizzate per urgenza temporale. Non e un calendario classico — e una vista operativa orientata all'azione.

### 2.2 Fasce temporali

Le attivita vengono raggruppate in quattro fasce basate sulla distanza dalla scadenza (`data_prevista_fine`):

| Fascia              | Colore    | Significato                                                         |
| ------------------- | --------- | ------------------------------------------------------------------- |
| **Scadenza oggi**   | Rosso     | Flussi con `data_prevista_fine = oggi`. Azione immediata richiesta  |
| **Entro 5 giorni**  | Arancione | Flussi in scadenza nei prossimi 5 giorni. Pianificazione urgente    |
| **Entro 10 giorni** | Giallo    | Flussi in scadenza nei prossimi 10 giorni. Pianificazione ordinaria |
| **Oltre 10 giorni** | Verde     | Flussi con scadenza oltre 10 giorni. Visibilita per pianificazione  |

Un flusso **senza scadenza** prende quella della sua pratica, come fa gia la coda di lavoro. Se manca anche quella, sta in una fascia sua, **Senza data**, e non fra i verdi: le due date possono mancare tutte e due.

I flussi **scaduti** (data_prevista_fine < oggi, stato non COMPLETATO) vengono evidenziati separatamente in testa all'agenda con segnalazione critica.

### 2.3 Livelli di vista

L'agenda si presenta a tre livelli con contenuti diversi:

**Operatore**: vede solo i propri flussi assegnati (filtro su `flusso.operatore_id`). Per ogni flusso vede la pratica di appartenenza, il tipo prestazione, la priorita, la scadenza e lo stato.

**Responsabile reparto**: vede tutti i flussi del proprio reparto (filtro su `flusso.unita_org_id`). Raggruppati per operatore. Vede anche i flussi non assegnati a nessun operatore specifico. Ha visibilita sulle assenze e puo riallocare.

**Direzione**: vista aggregata per reparto. Numeri totali per fascia temporale, percentuale di flussi in ritardo, KPI da formula_tempo. Non il dettaglio del singolo flusso ma l'andamento complessivo.

### 2.4 Informazioni per ogni attivita in agenda

Per ogni flusso nell'agenda:
- Numero e oggetto pratica
- Tipo prestazione
- Descrizione flusso
- Priorita pratica (BASSA / NORMALE / ALTA / URGENTE)
- Data prevista fine (la scadenza)
- Giorni rimanenti o giorni di ritardo
- Stato flusso (DA_ESEGUIRE / IN_CORSO / SOSPESO)
- Semaforo tempo da formula_tempo (se configurato per quel tipo prestazione)
- Eventuale nota di sospensione attiva
- Soggetto della pratica (cliente/fornitore)

---

## 3. Sistema di Avvisi

### 3.1 Avvisi al login

Quando l'operatore si connette, il sistema verifica le attivita in scadenza e presenta un riepilogo immediato. Non e un popup invasivo — e una sezione evidenziata nella dashboard che mostra:

- Numero di attivita scadute (non completate oltre la data prevista)
- Numero di attivita in scadenza oggi
- Numero di attivita in scadenza entro 5 giorni
- Eventuali attivita riallocate da colleghi assenti

### 3.2 Avvisi periodici in sessione

Durante la sessione di lavoro, a intervalli configurabili (proposta: ogni 30 minuti), il sistema verifica se ci sono cambiamenti:

- Nuovi flussi assegnati all'operatore (generati da azioni automatiche o assegnati dal responsabile)
- Flussi che sono passati da una fascia all'altra (es. da "entro 5 giorni" a "scadenza oggi")
- Flussi riallocati per assenza di colleghi
- Pratiche sospese che sono state riattivate

L'intervallo di verifica dovrebbe essere configurabile per non appesantire il sistema ne disturbare l'operatore.

### 3.3 Destinatari degli avvisi

| Evento                                      | Operatore               | Responsabile reparto          |
| ------------------------------------------- | ----------------------- | ----------------------------- |
| Flusso in scadenza oggi                     | Si                      | Si (aggregato per reparto)    |
| Flusso scaduto                              | Si                      | Si (con evidenza critica)     |
| Nuovo flusso assegnato                      | Si                      | No (a meno che non assegnato) |
| Riallocazione per assenza                   | Si (nuovo assegnatario) | Si (per approvazione)         |
| Flusso con semaforo critico (formula_tempo) | Si                      | Si                            |
| Sospensione in scadenza                     | Si                      | Si                            |

### 3.4 Fallback per responsabile assente

Se il responsabile reparto e assente (vedi sezione assenze), gli avvisi di livello responsabile vengono inoltrati al suo fallback designato. La catena di fallback e:

1. Responsabile reparto (destinatario primario)
2. Vice-responsabile o delegato (se configurato)
3. Responsabile del reparto padre nell'organigramma (se esiste gerarchia)
4. Direzione (ultimo livello)

La catena si interrompe al primo destinatario disponibile (non in assenza).

---

## 4. Gestione Posticipazione Attivita

### 4.1 Concetto

Un operatore puo posticipare un flusso assegnato, spostando la data prevista di fine. La posticipazione non e una modifica silenziosa — viene tracciata nel giornale di bordo con motivazione obbligatoria.

### 4.2 Regole

- La posticipazione aggiorna `flusso.data_prevista_fine`
- E obbligatoria una nota di motivazione (registrata come nota_flusso di tipo INTERNA)
- Il giornale registra l'azione con i valori vecchio/nuovo della data
- Il responsabile reparto riceve notifica della posticipazione
- Si possono definire limiti configurabili:
  - Numero massimo di posticipazioni per flusso
  - Giorni massimi di posticipazione totale
  - Posticipazioni oltre soglia richiedono approvazione del responsabile

### 4.3 Dati da tracciare per ogni posticipazione

- Data precedente
- Nuova data
- Motivazione (testo obbligatorio)
- Operatore che posticipa
- Timestamp
- Se richiesta approvazione: stato approvazione e chi ha approvato

---

## 5. Gestione Sospensione Temporanea Attivita

### 5.1 Concetto

Diversa dalla sospensione pratica (che ferma tutta la pratica), qui si parla di sospensione di un singolo flusso con data di riattivazione prevista. Il flusso resta in stato SOSPESO fino alla data indicata, poi torna visibile nell'agenda.

> ⚠️ **Che cosa c'è già (2026-12-27).** `pratiche.sospensioni` ha `flusso_id` e `data_riattivazione_prevista`, e il backend ha
> `sospendi_flusso` e `riattiva_flusso`. Mancano: la data obbligatoria, il job di riattivazione, l'avviso al responsabile. La
> riattivazione a mano oggi porta il flusso a `IN_CORSO`, non a `DA_ESEGUIRE` come scritto qui sotto: quale dei due vale si decide
> col brief.

### 5.2 Regole

- Il flusso passa a stato SOSPESO
- E obbligatoria una nota con lo scopo della sospensione
- E obbligatoria una data di riattivazione prevista
- Alla data di riattivazione il flusso torna DA_ESEGUIRE e riappare nell'agenda
- La riattivazione puo essere automatica (job schedulato) o manuale
- Il giornale traccia sia la sospensione che la riattivazione
- Il responsabile viene avvisato delle sospensioni nel proprio reparto

### 5.3 Interazione con le sospensioni pratica

Se la pratica intera viene sospesa (tabella `sospensione`), tutti i flussi attivi di quella pratica passano automaticamente a SOSPESO. Non serve sospenderli uno a uno. Alla riattivazione della pratica, i flussi tornano allo stato precedente.

La sospensione singola del flusso invece e indipendente: puoi sospendere un flusso specifico mentre la pratica resta attiva.

> ✅ **Corretto il 2026-12-27** con `20261227-18`, applicato: un flusso con una sospensione propria aperta resta `SOSPESO`
> ([brief](brief-db-richiesta-all-amministratore.md) §3). Com'era:
> `pratiche.trgfn_sospensioni_riattiva` riporta allo stato precedente **tutti** i flussi sospesi, anche quelli sospesi da soli, e la
> loro sospensione resta aperta. Il difetto è in [come procedere](gestione-pratiche-come-procedere.md) §3.

---

## 6. Piano Ferie/Assenze e Riallocazione

### 6.1 Concetto

Se il sistema conosce il piano ferie e assenze degli operatori, puo automaticamente segnalare (e proporre la riallocazione de) le attivita assegnate a operatori che saranno assenti.

### 6.2 Tabella proposta: assenze operatore

Non fa parte del nucleo pratiche — e una tabella di dominio risorse umane o organizzazione. Campi essenziali:

- Operatore
- Data inizio assenza
- Data fine assenza
- Tipo assenza (FERIE, MALATTIA, PERMESSO, FORMAZIONE, ALTRO)
- Sostituto designato (opzionale — l'operatore che copre)
- Approvata (flag — solo le assenze approvate attivano la riallocazione)

### 6.3 Logica di riallocazione

La riallocazione non e automatica — e una **proposta** che il responsabile approva.

Il processo:

1. Il sistema incrocia le assenze approvate con i flussi assegnati
2. Per ogni flusso con scadenza durante il periodo di assenza dell'operatore assegnatario, genera una **proposta di riallocazione**
3. Le proposte vengono presentate al responsabile reparto con:
   - Flusso interessato e sua scadenza
   - Operatore assente e periodo assenza
   - Sostituto designato (se configurato nel piano assenze)
   - Altri operatori del reparto disponibili con il loro carico di lavoro attuale
4. Il responsabile approva, modifica o rifiuta la riallocazione
5. Se approvata, il flusso viene riassegnato (`flusso.operatore_id` aggiornato)
6. Il giornale traccia la riallocazione con motivazione "assenza operatore"
7. Il nuovo assegnatario riceve notifica
8. Il vecchio assegnatario al rientro vede nel giornale cosa e stato riallocato

### 6.4 Avvisi al responsabile

Il responsabile riceve avviso quando:
- Un operatore ha ferie approvate con attivita in scadenza nel periodo (proposta riallocazione)
- Un'assenza improvvisa (es. malattia) viene inserita e ci sono attivita in corso
- La riallocazione proposta non e stata ancora gestita entro N giorni dall'inizio assenza

### 6.5 Carico di lavoro

Per proporre riallocazioni intelligenti, il sistema calcola il carico di lavoro per operatore:
- Numero di flussi attivi assegnati (DA_ESEGUIRE + IN_CORSO)
- Numero di flussi in scadenza entro 5 giorni
- Numero di flussi scaduti

Questo permette al responsabile di riallocare verso l'operatore meno carico, non semplicemente verso il sostituto designato che potrebbe essere gia sovraccarico.

---

## 7. Interazione con i componenti esistenti

### 7.1 Cosa si legge dal nucleo pratiche

| Tabella nucleo  | Dato utilizzato                                                             |
| --------------- | --------------------------------------------------------------------------- |
| `flusso`        | operatore_id, unita_org_id, stato, data_prevista_inizio, data_prevista_fine |
| `pratica`       | tipo_prestazione_id, priorita, stato, soggetto_id, oggetto                  |
| `sospensione`   | periodi sospensione per calcolo tempi netti                                 |
| `formula_tempo` | soglie warning/critico per semafori                                         |
| `giornale`      | registrazione posticipazioni, riallocazioni, sospensioni                    |
| `nota_flusso`   | motivazioni posticipazione e sospensione                                    |

### 7.2 Cosa potrebbe servire in piu (nuove tabelle, anello esterno)

| Tabella nuova            | Schema                    | Scopo                                                              |
| ------------------------ | ------------------------- | ------------------------------------------------------------------ |
| `assenze_operatore`      | risorse_umane             | Piano ferie/assenze con sostituto designato                        |
| `proposta_riallocazione` | pratiche o organizzazione | Proposte generate dal sistema, stato approvazione                  |
| `configurazione_avvisi`  | config                    | Intervalli notifica, soglie fasce temporali, limiti posticipazione |
| `avvisi_operatore`       | pratiche o core           | Coda avvisi per operatore con flag letto/non letto                 |

### 7.3 Cosa si appoggia alla linfa

| Componente linfa | Utilizzo                                                   |
| ---------------- | ---------------------------------------------------------- |
| `dbops` / `core` | Funzioni trasversali, permessi per livello di vista        |
| `config`         | Parametri configurabili (intervalli, soglie, limiti)       |
| Job pgAgent      | Job schedulato per riattivazione flussi sospesi a tempo    |
| Job pgAgent      | Job schedulato per generazione proposte riallocazione      |
| Job pgAgent      | Job schedulato per generazione avvisi scadenza giornalieri |

---

## 8. Query di riferimento

> Riscritte il 2026-12-27 sui nomi veri. Sono una traccia per il brief, che ne farà funzioni DB: il criterio di chi vede che cosa
> resta quello di `pratiche.fn_coda_lavoro_operatore`.

### 8.1 Agenda operatore per fascia

```sql
SELECT
    CASE
        WHEN s.scadenza IS NULL THEN 'SENZA_DATA'
        WHEN s.scadenza < CURRENT_DATE THEN 'SCADUTO'
        WHEN s.scadenza = CURRENT_DATE THEN 'OGGI'
        WHEN s.scadenza <= CURRENT_DATE + 5 THEN 'ENTRO_5GG'
        WHEN s.scadenza <= CURRENT_DATE + 10 THEN 'ENTRO_10GG'
        ELSE 'OLTRE_10GG'
    END AS fascia,
    f.id AS flusso_id,
    p.codice AS pratica_codice,
    p.descrizione AS pratica_descrizione,
    tp.descrizione AS tipo_prestazione,
    tf.descrizione AS flusso_descrizione,
    pp.descrizione AS priorita,
    s.scadenza,
    (s.scadenza - CURRENT_DATE) AS giorni_rimanenti,
    sf.codice_interno AS stato_flusso
FROM pratiche.flussi f
JOIN pratiche.pratiche p ON p.id = f.pratica_id
JOIN pratiche.tipi_prestazione tp ON tp.id = p.tipo_prestazione_id
JOIN pratiche.template_flussi tf ON tf.id = f.template_flusso_id
JOIN config.priorita_pratiche pp ON pp.id = p.priorita_id
JOIN config.stati_flussi_pratiche sf ON sf.id = f.stato_id
JOIN config.stati_pratiche sp ON sp.id = p.stato_id
CROSS JOIN LATERAL (SELECT COALESCE(f.data_scadenza, p.data_scadenza) AS scadenza) s
WHERE f.risorsa_umana_id = :risorsa_umana_id
  AND sf.codice_interno IN ('DA_ESEGUIRE', 'IN_CORSO')
  AND sp.codice_interno IN ('APERTA', 'SOSPESA')
ORDER BY s.scadenza NULLS LAST, pp.sequenza DESC, f.sequenza;
```

### 8.2 Flussi a rischio per assenza operatore

`assenze_operatore` è una tabella **proposta** (§7.2): né lei né lo schema `risorse_umane` esistono.

```sql
SELECT
    f.id AS flusso_id,
    s.scadenza,
    f.risorsa_umana_id,
    a.data_inizio AS assenza_da,
    a.data_fine AS assenza_a,
    a.tipo_assenza,
    a.sostituto_id
FROM pratiche.flussi f
JOIN pratiche.pratiche p ON p.id = f.pratica_id
JOIN config.stati_flussi_pratiche sf ON sf.id = f.stato_id
CROSS JOIN LATERAL (SELECT COALESCE(f.data_scadenza, p.data_scadenza) AS scadenza) s
JOIN risorse_umane.assenze_operatore a ON a.risorsa_umana_id = f.risorsa_umana_id
WHERE sf.codice_interno IN ('DA_ESEGUIRE', 'IN_CORSO')
  AND s.scadenza BETWEEN a.data_inizio AND a.data_fine
  AND a.approvata
  AND f.unita_organizzativa_id = :reparto_id
ORDER BY s.scadenza;
```

### 8.3 Carico di lavoro per reparto

```sql
SELECT
    f.risorsa_umana_id,
    COUNT(*) AS flussi_attivi,
    COUNT(*) FILTER (WHERE s.scadenza < CURRENT_DATE) AS flussi_scaduti,
    COUNT(*) FILTER (WHERE s.scadenza BETWEEN CURRENT_DATE AND CURRENT_DATE + 5) AS in_scadenza_5gg,
    COUNT(*) FILTER (WHERE s.scadenza IS NULL) AS senza_data
FROM pratiche.flussi f
JOIN pratiche.pratiche p ON p.id = f.pratica_id
JOIN config.stati_flussi_pratiche sf ON sf.id = f.stato_id
JOIN config.stati_pratiche sp ON sp.id = p.stato_id
CROSS JOIN LATERAL (SELECT COALESCE(f.data_scadenza, p.data_scadenza) AS scadenza) s
WHERE f.unita_organizzativa_id = :reparto_id
  AND sf.codice_interno IN ('DA_ESEGUIRE', 'IN_CORSO')
  AND sp.codice_interno = 'APERTA'
GROUP BY f.risorsa_umana_id
ORDER BY flussi_scaduti DESC, flussi_attivi DESC;
```

---

## 9. Considerazioni

**L'agenda non tocca il nucleo; la richiesta all'amministratore si'** (§10.5: la coda e la presa in carico). L'analisi di §2 … §6 si basa su dati che il nucleo pratiche gia produce. L'agenda e una vista, gli avvisi sono query, le posticipazioni aggiornano campi esistenti, le sospensioni usano meccanismi gia previsti. Le uniche tabelle nuove sono nell'anello esterno (assenze, proposte riallocazione, configurazione avvisi).

**Priorita di implementazione suggerita:**
1. Agenda attivita per operatore (query sui flussi esistenti — immediata)
2. Avvisi al login (stessa query, presentata diversamente)
3. Posticipazione con nota (update data + insert nota_flusso + giornale)
4. Sospensione temporanea flusso (update stato + job riattivazione)
5. Vista responsabile reparto (stessa query con filtro reparto)
6. Piano assenze e riallocazione (richiede tabelle nuove e logica piu complessa)

**L'infrastruttura dei job pgAgent c'e' gia; i job di questa analisi no** (riattivazione sospensioni, generazione avvisi, proposte riallocazione). Il pattern `fn_run_and_log` documentato nella guida tracciamento processi si applica direttamente.

## 10. La richiesta all'amministratore (Tid, 2026-12-27)

### 10.1 Da dove nasce

Un operatore fermato da una regola legge «rivolgiti a un amministratore» e deve farlo fuori dal software. Il caso di
partenza è il rifiuto che tocca un'altra azienda
([brief dei messaggi cross azienda](../work-done/2026/brief-db-be-fe-messaggi-cross-azienda.md);
[permessi](../../guide/architettura-permessi-e-autorizzazioni.md) §6.5). La richiesta deve partire da lì, arrivare
all'amministratore come lavoro da fare a una data, e tornare all'operatore con una risposta.

Non è una chat. La chat fra operatori è uno sviluppo utile ma separato, da fare dopo: una conversazione non ha una scadenza,
un responsabile né un esito.

### 10.2 Il modello

**La richiesta è una pratica interna**, di un tipo prestazione nuovo. Una pratica senza soggetto è già ammessa
(`pratiche.trgfn_pratiche_guard_contesto`: «pratica interna = tutti NULL»), e ha già stato, scadenza, assegnazione, note e
giornale. Il precedente è l'approvazione prezzo, dove una richiesta dell'operatore apre una pratica `APPROVAZIONE_PREZZO`. Prova
la pratica, non la coda: quel tipo non ha step, ha una coda sua e si chiude senza flussi.
La pratica è dell'azienda dell'operatore che chiede.

1. **Invio.** Accanto al rifiuto compare «Chiedi all'amministratore». La richiesta registra il richiedente, l'oggetto, la
   modifica voluta (in forma strutturata, non solo a parole) e una nota dell'operatore.
2. **Arrivo.** L'amministratore la trova in agenda, alla sua data, e da lì apre l'oggetto.
3. **Esecuzione.** Il dato che ferma la modifica può essere di un'altra azienda: l'amministratore lo corregge là, poi torna
   sull'azienda della richiesta per modificare e chiudere. Se salva la modifica partendo dalla richiesta, questa si chiude nella stessa transazione e la risposta parte
   da sola. Può anche rispondere a mano, o rifiutare con un motivo. Se fa la modifica per un'altra strada, la richiesta resta
   aperta e la chiude lui.
4. **Risposta.** L'operatore la vede in home e la segna come letta.

### 10.3 Le decisioni di Tid (2026-12-27)

| # | Domanda | Decisione |
| --- | --- | --- |
| D-AO-1 | Da dove si può chiedere | un pezzo comune, per tutti i rifiuti che rimandano a un amministratore; in seguito anche per i permessi mancanti |
| D-AO-2 | Chi la riceve | tutti i `SUPER_ADMIN`; il primo che la prende in carico la toglie agli altri |
| D-AO-3 | Che data prende | il giorno stesso; l'operatore può indicare una scadenza |

**Conseguenza di D-AO-3:** una richiesta senza scadenza indicata, se non è chiusa in giornata, dal giorno dopo è fra le scadute.

**Il primo giro (proposta della verifica).** D-AO-1 resta il traguardo. Si parte dal solo `E_MODIFICA_RISERVATA_AMMINISTRATORE`, con la
chiusura a mano ovunque e quella automatica solo dove esiste una check (§10.5). Per allargarsi serve sapere quali codici rimandano a un
amministratore: oggi `config.codici_errore` non lo dice. Non tutti vanno inclusi: chi ha l'accesso bloccato non può inviare, e un
parametro senza override si cambia con un rilascio.

### 10.4 ⛔ Riservatezza

Il rifiuto non dice all'operatore che c'entra un'altra azienda, e la richiesta non deve rivelarlo per un'altra via.

- Il motivo completo **non si scrive nella pratica** (descrizione, note, `meta`, giornale), che è dell'azienda di chi chiede.
  L'amministratore lo legge ricalcolato, quando apre la richiesta.
- La risposta automatica è generica: «Modifica eseguita».
- La pratica è dell'azienda: senza una regola in più, richiesta e risposta le legge chiunque vi abbia l'area `pratiche` (D-AO-6).
- Chi scrive una risposta a mano è avvisato che la leggerà l'operatore, e che non deve nominare altre aziende.

### 10.5 Che cosa manca oggi (letto nel codice il 2026-12-27)

| Pezzo | Oggi | Che cosa serve |
| --- | --- | --- |
| Coda (`pratiche.fn_coda_lavoro_operatore`) | una sola azienda per volta; un flusso senza operatore né reparto lo vede solo chi ha in carico la pratica | le richieste di tutte le aziende, per il `SUPER_ADMIN`. Con un'azienda scelta la RLS gli mostra solo quella: D-AO-5 |
| Presa in carico (`pratiche.fn_prendi_in_carico_flusso`) | un flusso senza reparto e senza competenze lo prende chiunque | per questo tipo, solo un `SUPER_ADMIN`, controllato dal DB; e come si rilascia se chi l'ha presa è assente |
| Step | coda e presa in carico lavorano sui **flussi**, e `crea_pratica` non ne crea | la definizione del tipo con il suo step, e il flusso che nasce con la richiesta |
| Richiedente | `pratiche.pratiche` ha solo `user_insert`, un testo; l'approvazione prezzo lo tiene in `meta` | una colonna vera: da lì dipende chi legge la risposta |
| Motivo ricalcolato | ⚠️ corretto il 2026-12-27 (§10.10): i lettori di `script.fn_motivo_fuori_perimetro` sono undici. Una `fn_check_*` ce l'hanno natura, identificativo fiscale, legame di distinta e l'emittente dei conti dell'istanza; gli altri sette rifiutano e basta (PSP, unità di misura, spegnimento del soggetto, tre guard dell'istanza, punto di prelievo occupato) | la modifica voluta strutturata; una check dove manca, o la chiusura a mano |
| Chiusura col salvataggio | nessun salvataggio sa di partire da una richiesta | ogni salvataggio coinvolto riceve la richiesta e la chiude nella sua transazione |
| Accesso | coda e presa in carico chiedono l'area `pratiche` | l'operatore invia e legge le **proprie** richieste anche senza quell'area |
| Avvisi | non esistono | la risposta con «letto / non letto»: è la `avvisi_operatore` di §7.2 |
| Oggetto della richiesta | `pratiche.pratiche_sorgenti` aggancia solo ciò che è in `config.sorgenti`: documenti e un evento. Soggetti, distinte, PSP, istanze e unità di misura **non ci sono**, e il guard `BLOCCA` impedirebbe di cancellare l'oggetto | una sede sua: D-AO-4 |
| Home | preferiti, sessioni, card KPI | il pannello di §10.6 |

Una seconda richiesta uguale, sullo stesso oggetto e dello stesso operatore, riporta a quella ancora aperta invece di
crearne un'altra. È una proposta, da confermare nel brief.

### 10.6 Un solo pannello in home

> ⚠️ Superato il 2026-12-28 (Tid): il pannello è a destra, in ogni pagina ([brief](brief-db-agenda-operatore-e-avvisi.md) §9).

L'agenda di §2 e le richieste stanno nella **stessa area**: un pannello verticale ordinato per data, con le fasce di §2.2 e
un'etichetta per tipo di voce: attività di pratica, richieste, risposte e, più avanti, appuntamenti.
È la «voce d'agenda» del punto 3 dello Stato in testa: più sorgenti, un solo asse delle date. «Le mie attività» resta nelle
pratiche, ed è una coda per assegnazione.

### 10.7 Il posto nel cantiere pratiche

Il cantiere è fermo. Fra profondità e ampiezza ([come procedere](gestione-pratiche-come-procedere.md) §5.4) Tid ha scelto
l'ampiezza il 2026-12-27: la richiesta all'amministratore è il secondo consumatore non-vendite. È un processo corto, e prova
il motore fuori dalle vendite.

### 10.8 Vicini e guide

**Brief vicini verificati (2026-12-27):** i messaggi cross azienda (archiviato il 2026-12-27: porta solo un rimando);
`gestione-pratiche-come-procedere` (il motore, §10.7); `work-done/2026/brief-be-pratiche-perimetro-emittente-lato-python` (chiuso il
2026-12-28: tocca il parametro emittente delle liste, lo stesso che D-AO-5 cambia; aggiunto il 2026-12-27);
`crm-ticketing-pratiche` (le richieste dei **clienti**, con uno schema
suo: non copre quelle interne); `work-done/2026/brief-design-coda-lavoro-mie-attivita` (la coda per assegnazione).

**Guide verificate (2026-12-27):** `gestione-pratiche`, **coerente** (un processo unitario è una pratica, e si estende per
configurazione); `architettura-permessi-e-autorizzazioni` §6.5, **coerente** se vale §10.4, ma §7.1 **contraddetta** dalla coda
di tutte le aziende (D-AO-5); `sorgente-polimorfa`, **contraddetta** se l'oggetto passa da `pratiche_sorgenti`, perché lì la sorgente
è un documento (D-AO-4). Lette solo nelle righe che citano
le pratiche, senza contrasti: `risorse-umane-e-accessi`, `audit-e-tracciabilita`, `uso-di-obsoleto`. **Da leggere col brief
DB:** `gestione-pratiche-configurazione`. `pratiche.fn_coda_lavoro_operatore` e `pratiche.fn_prendi_in_carico_flusso` non sono citate da nessuna guida.

### 10.9 Le decisioni D-AO-4 … D-AO-6 (Tid, 2026-12-27)

Decise come proposte, lette alla luce di D-AO-7 (§10.10). Le precisazioni sono sotto la tabella.

| # | Domanda | Decisione |
| --- | --- | --- |
| D-AO-4 | Dove stanno i dati della richiesta | una tabella 1:1 con la pratica: richiedente, tipo e chiave dell'oggetto, operazione, modifica voluta. `pratiche_sorgenti` e `config.sorgenti` restano ai documenti. Da decidere insieme: se una richiesta aperta impedisce di cancellare l'oggetto (proposta: no) |
| D-AO-5 | Come il `SUPER_ADMIN` vede le richieste di tutte le aziende | una lettura riservata a lui, qualunque azienda abbia scelto; aprire una richiesta porta sull'azienda di chi l'ha fatta. È la **seconda eccezione** a «con un'azienda scelta si lavora solo su quella» (guida permessi §7.1, ramo 2; la prima è D-MC-4, 2026-12-26). Presa in carico e chiusura restano dentro l'azienda aperta |
| D-AO-6 | Chi legge richiesta e risposta nell'azienda | solo chi ha chiesto e i `SUPER_ADMIN`, non tutta l'area `pratiche` |

- **D-AO-4.** Nella tabella 1:1 stanno l'oggetto e la modifica voluta. ⚠️ Il **richiedente** no: è una colonna di
  `pratiche.pratiche`, perché serve a tutte le richieste di D-AO-7. Una richiesta aperta **non** impedisce di cancellare l'oggetto.
- **D-AO-5.** Decisa la seconda eccezione a «con un'azienda scelta si lavora solo su quella». La guida dei permessi (§6.5, §7.1)
  si aggiorna nel giro che la costruisce, non prima: una guida descrive lo stato attuale.
- **D-AO-6.** La lettura ristretta **si sceglie per tipo di pratica**: vale per la richiesta all'amministratore; il rinvio resta
  leggibile al reparto. La applica il DB, e copre anche note e giornale. Quale lettura hanno approvazione prezzo e
  riallocazione si dice nel brief di ciascuna.

### 10.10 L'analisi critica e D-AO-7 (2026-12-27)

**D-AO-7 (Tid, 2026-12-27): le richieste «a chi può decidere» convergono tutte sulla pratica.** Sono quattro: l'approvazione
prezzo (esiste: senza step, con una coda sua, il richiedente in `meta`), la richiesta all'amministratore (§10), l'approvazione
del rinvio (§4.2) e la proposta di riallocazione (§6.3). Conferma §10.2 e ne allarga il perimetro: D-AO-1 parlava dei soli
rifiuti.

**Conseguenza: ciò che la richiesta chiede al motore si costruisce come capacità del motore, non come eccezione «per questo
tipo».** Le usano tutte e quattro.

| Capacità | Oggi | Decisione collegata |
| --- | --- | --- |
| Coda su più aziende | `fn_coda_lavoro_operatore` filtra una sola azienda: in «tutti gli emittenti» è vuota, anche se la RLS mostrerebbe tutto | D-AO-5. I casi sono due: «tutti gli emittenti» non è un'eccezione al modello; lo è solo l'amministratore con un'azienda scelta |
| Presa in carico per ruolo | per reparto o per competenza | regola derivata dal ruolo (Tid, 2026-12-27, nel brief). Scartato lo skill-lock di `competenze_flussi`, che esiste ma chiede un reparto e ripete l'elenco degli amministratori |
| Lettura per richiedente | le policy di `pratiche` e dei satelliti sono per azienda (dal brief BE del 2026-11-25, da rileggere sul catalogo) | D-AO-6, decisa: per tipo di pratica, applicata dal DB, anche su giornale e note |
| Accesso senza l'area `pratiche` | coda e presa in carico la chiedono | — |
| Oggetto che non è un documento | `pratiche_sorgenti` aggancia solo `config.sorgenti` | D-AO-4 |
| Richiedente | `user_insert`, un testo; l'approvazione prezzo lo tiene in `meta` | ⚠️ con D-AO-7 è la seconda occorrenza: una colonna di `pratiche.pratiche`, non della tabella 1:1 di D-AO-4. L'approvazione prezzo ci passa nello stesso giro |

**Da rivedere nel brief, proposte dell'analisi (non decise):**

- **La chiusura automatica esce dal primo giro.** Per chiudere col salvataggio serve un verbo, non una check: c'è solo per la
  distinta, natura e identificativo fiscale passano da un `UPDATE` diretto. Bastano tre esiti a mano: eseguita, sbloccata
  (l'operatore riprova: tolto il dato che ferma, il rifiuto sparisce anche per lui, guida permessi §6.5), rifiutata. Esegue
  l'amministratore solo nel caso D-MC-4. La «modifica voluta» si riduce ai parametri che servono a ricalcolare il motivo.
- **Il responsabile di reparto non è nel modello.** `config.unita_organizzative` ha il padre, non un responsabile, un vice o una
  direzione. Ci poggiano §2.3, §3.3, §3.4, §4.2 e §6.3: va aggiunto a §7.2 prima di costruire quelle parti.
- **Il tipo di assenza** (§6.2): `MALATTIA` è un dato sanitario. All'agenda basta «assente dal … al».
- **Due misure d'urgenza** (§2.2 e `formule_tempo`): va detto quale comanda quando non concordano.
- **Avvisi** (§3, §7.2): le scadenze si calcolano alla lettura, senza tabella né job; la tabella col «letto» serve solo agli
  eventi (risposta, riassegnazione).
- **Rinvio** (§4): quale data si scrive quando il flusso eredita la scadenza dalla pratica.
- **Minori:** tre criteri di «pratica viva» fra §8.1, §8.3 e la coda; §2.4 mostra i flussi sospesi, §8.1 li esclude.

Non verificato sui vincoli: che ogni `SUPER_ADMIN` abbia una risorsa umana, da cui dipende l'assegnazione del flusso.

---

> Questo documento e analisi. L'implementazione seguira lo sviluppo concentrico:
> prima il nucleo (gia fatto), poi questo anello, un passo alla volta.
>
> 🪵