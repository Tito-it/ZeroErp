# Roadmap — l'ordine dei prossimi sviluppi

> **Che cos'è:** una traccia generale. Dice **in che ordine** si affrontano tre sviluppi e perché, e rimanda ai
> loro documenti. Il modello, le decisioni e il lavoro restano là: qui non si ricopiano.
> **Chi scrive:** sessione DB (`dev/db-tid`), su decisione di Tid.
> **Aperto il** 2026-12-27 · **Ultima revisione:** 2026-12-27
> **Brief vicini verificati (2026-12-27):** nessun'altra roadmap in `work-in-progress/`. Lo stato di tutti i
> cantieri resta in `.codex/PROJECT_CONTEXT.md`; il cantiere principale (`acquisti` e `magazzino`) non è
> ordinato da questa pagina.
> **Guide verificate:** nessuna. Questa pagina non tocca oggetti: le guide si leggono all'apertura di ciascun
> passo, nel suo documento.

---

## ⏭️ Chi riparte — aggiornato al 2026-12-27

**Riparte: Tid, col collaudo a video (riga 2), e il team DB, con l'agenda (riga 3): la richiesta all'amministratore è scritta, DB e BE/FE.** Il collaudo a video delle pratiche non lo
blocca più: si fa alla fine, insieme a quello della richiesta (Tid, 2026-12-27).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ | Passo 1: la richiesta all'amministratore, DB e BE/FE (2026-12-27) | [brief](brief-db-richiesta-all-amministratore.md) §7.7 | — |
| 2 | Tid | Il collaudo a video, pratiche e richiesta insieme | [come procedere](gestione-pratiche-come-procedere.md) §2, [brief](brief-db-richiesta-all-amministratore.md) §7.7 | — |
| 3 | da definire | Passo 1: l'agenda dell'operatore e gli avvisi al login | [analisi](analisi-gestione-operativa-attivita.md) §2, §3.1, §10.6 | 2 |
| 4 | sessione DB, poi BE/FE | Passo 2: il negozio, in due giri | [brief](brief-negozio-area-clienti.md) | il via di Tid; per l'import, un file del gestionale di origine |
| 3 | team DB, poi BE/FE | Passo 1: l'agenda dell'operatore e gli avvisi al login. Il brief è scritto e deciso (2026-12-27), e non aspetta il collaudo. Comprende la vista del reparto e dei suoi sotto-reparti in sola consultazione, per chi è autorizzato | [brief](brief-db-agenda-operatore-e-avvisi.md) §5 | — |
| 4 | sessione DB, poi BE/FE | Passo 2: il negozio, fasi 1 … 3 | [analisi](analisi-negozio-area-clienti.md) §0 | il via di Tid; D-N7 e D-N8 prima dell'import |
| 5 | da definire | Passo 3: la privacy | [bozza](sviluppare-privacy-gdpr.md) | l'analisi sul DB reale (§8) e le decisioni D-1 … D-14 |

**Decisioni aperte di Tid:** nessuna su questa pagina. Quelle di ogni sviluppo stanno nel suo documento.
**Da committare:** questa pagina e i rimandi aggiunti nei tre documenti e in `.codex/PROJECT_CONTEXT.md`.

---

## 1. L'ordine deciso (Tid, 2026-12-27)

1. **La gestione operativa, solo il primo blocco**: la richiesta all'amministratore, poi l'agenda
   dell'operatore con gli avvisi al login.
2. **Il negozio dell'area clienti**, fino all'ordine: catalogo col prezzo del cliente, import, carrello.
3. **La privacy**, per ultima come costruzione.

## 2. Il confronto

I giorni sono **stime della sessione DB, fatte il 2026-12-27 leggendo i documenti e non il codice**: giorni
di lavoro DB + BE/FE, collaudo a video compreso. Servono a confrontare i tre sviluppi fra loro, non a
prendere impegni.

| Sviluppo | Giorni | Che cosa migliora nell'uso | Che cosa lo ferma |
| --- | --- | --- | --- |
| Gestione operativa, primo blocco | 10–14 | Ogni operatore, ogni giorno: chi è fermato da una regola chiede dal software, e al login vede che cosa scade | Il via di Tid |
| Gestione operativa, il resto (rinvii, sospensione con riattivazione, responsabile di reparto, assenze e riallocazione) | 13–20 | Serve dove un reparto ha più persone | Il responsabile di reparto non è nel modello |
| Negozio, fasi 1 … 3 | 19–29 | Un cliente ordina da sé: ma solo alla fine della fase 3 | Fase 1: il via. Import: D-N7 e D-N8 |
| Negozio, fasi 4 … 6 | 6–8 | Completa il percorso | Le fasi prima |
| Privacy, sei lotti | 40–55 | Per chi usa il software quasi niente: è conformità | Bozza: analisi sul DB reale da fare, quattordici decisioni aperte, alcune da validare con un consulente |

## 3. Perché quest'ordine

- **Il primo blocco della gestione operativa è pronto.** Le decisioni D-AO-1 … D-AO-7 sono prese e il brief
  è scritto. Chiude un caso in cui l'operatore deve uscire dal software, e fa ripartire il cantiere pratiche.
- **Fatto prima, serve al negozio.** Le capacità del motore che la richiesta costruisce (il richiedente come
  colonna, la lettura per richiedente) sono un appoggio per la richiesta del prezzo dal cliente (D-N3). E
  l'ordine del negozio nasce confermato senza operatore (D-N4): il pannello in home è il posto dove
  l'operatore lo può scoprire. ⚠️ Questo secondo punto è una deduzione della sessione DB, non una decisione:
  si verifica all'apertura della fase 3 del negozio.
- **Il negozio rende solo quando il cliente può ordinare.** Il primo lotto da solo è un catalogo in sola
  lettura con dati caricati a mano. La parte più incerta è l'import, che dipende da D-N8.
- **La privacy è la più lunga e la più rischiosa.** Il suo lotto 2 (anonimizzazione su storico, audit e
  righe temporali; cessazione per emittente) poggia sui ruoli per azienda, che per venditore e
  distributore non ci sono ancora ([brief](brief-db-venditore-distributore-per-azienda.md), non iniziato). Il fornitore è
  per azienda dal 2026-12-27 ([brief chiuso](../work-done/2026/brief-db-fornitore-per-azienda.md)).

## 4. I tre passi

### Passo 1 — La gestione operativa, primo blocco

- [ ] La richiesta all'amministratore: [brief-db-richiesta-all-amministratore](brief-db-richiesta-all-amministratore.md)
- [ ] Il collaudo a video, pratiche e richiesta insieme (Tid)
- [ ] L'agenda dell'operatore a fasce e gli avvisi al login, nello stesso pannello in home:
  [brief-db-agenda-operatore-e-avvisi](brief-db-agenda-operatore-e-avvisi.md)

**Ci si ferma qui.** Dell'agenda del reparto entra la sola consultazione (Tid, 2026-12-27). Rinvii, sospensione con
riattivazione, gli altri compiti del responsabile, la vista della direzione,
assenze e riallocazione (§3.2 … §6 dell'analisi) restano fuori da questa roadmap: prima va deciso come
entra nel modello il responsabile di reparto (§10.10 dell'analisi).

### Passo 2 — Il negozio dell'area clienti

Il piano a spunta è in [brief-negozio-area-clienti](brief-negozio-area-clienti.md); il modello nell'[analisi](analisi-negozio-area-clienti.md).

- [ ] Giro 1: tutta la vendita, dal catalogo all'ordine e alla richiesta del prezzo
- [ ] Giro 2: l'import e l'esportazione
- [ ] Guide e collaudo

Due eccezioni all'ordine, tutte e due di Tid:

- **se il pilota ha un cliente che aspetta**, il negozio passa davanti al passo 1;
- **il giro DB 1 può partire durante il collaudo delle pratiche**: non tocca gli stessi oggetti.

### Passo 3 — La privacy

Il documento è [sviluppare-privacy-gdpr](sviluppare-privacy-gdpr.md), una bozza.

- [ ] L'analisi in sola lettura sul DB reale (§8 della bozza) e le decisioni che ne escono (§5)
- [ ] Lotto 1: il catalogo dei dati personali, col test delle colonne non catalogate
- [ ] Lotti 2 … 6, nell'ordine del §6 della bozza

**I primi due punti si possono anticipare**, in qualunque momento: sono piccoli, e il catalogo è la sola
parte il cui lavoro cresce a ogni colonna nuova.

**Il vincolo sul negozio.** La privacy si costruisce dopo il negozio, ma i lotti che riguardano i clienti
(consensi, diritti dell'interessato) devono esserci **prima che il negozio apra a clienti privati veri**.
Le due analisi si toccano anche su `anagrafiche.soggetti`, che non ha RLS: è il problema S-4 del negozio e
la decisione D-13 della privacy.

## 5. Come si tiene questa pagina

- Si spunta un passo quando il suo documento lo dà per chiuso, con la data.
- Se l'ordine cambia, si riscrive il §1 con la data e chi l'ha deciso; il motivo va nel §3.
- Un quarto sviluppo entra qui solo se va messo in ordine rispetto a questi tre.
- Quando i tre passi sono chiusi, o la traccia non serve più, la pagina passa in `work-done/`.
