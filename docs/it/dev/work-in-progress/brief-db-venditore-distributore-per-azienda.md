# Brief DB — Venditore e distributore: una riga per azienda

> **Aperto il** 2026-12-21 · **Ultima revisione:** 2026-12-27 (Tid: il fornitore esce in un brief suo; questo si
> rinomina e tiene venditore e distributore)

## ⏭️ Chi riparte — aggiornato al 2026-12-27

**Riparte: Tid**, quando vuole aprire lo sviluppo. **Aperto, non iniziato.**

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | Il via allo sviluppo | — | — |
| 2 | sessione DB | L'analisi sul catalogo, con le guide; le domande del §4 diventano proposte | §3, §4 | 1 |
| 3 | Tid | Le decisioni del §4 e il range dei changeSet | §4 | 2 |
| 4 | sessione DB | Il giro: pgTAP rosso, changeSet, prova sullo scratch, doc e guide, richiesta al BE | — | 3 |
| 5 | Tid | Apply, `ci_apply`, pgTAP, doc auto-generata, commit | — | 4 |
| 6 | team BE/FE | La richiesta al BE | — | 5 |
| 7 | sessione DB | Archiviazione in `work-done/` | — | 6 |

**Decisioni aperte di Tid:** quelle del §4, dopo l'analisi. **Da committare:** la divisione del brief (2026-12-27).

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-21. **A chi:** Tid e team DB.
> **Origine:** il residuo di [brief-db-reseller](../work-done/2026/brief-db-reseller.md), chiuso il 2026-12-21. D-R-27 e
> D-R-28 (Tid, 2026-12-19) rimandano questi ruoli «al momento opportuno», in un brief nuovo (§7.5 di quel brief).
> ⚠️ **Fino al 2026-12-27 questo brief si chiamava `brief-db-fornitore-venditore-distributore-per-azienda`** e
> comprendeva il fornitore. Tid lo ha diviso: il fornitore, con D-R-27, D-R-21, D-R-23 e le vecchie Q-2 e Q-3, è in
> [brief-db-fornitore-per-azienda](../work-done/2026/brief-db-fornitore-per-azienda.md), chiuso il 2026-12-27.
> **Brief vicini verificati** (2026-12-21; riletti il 2026-12-27):
>
> * [brief-db-fornitore-per-azienda](../work-done/2026/brief-db-fornitore-per-azienda.md): il terzo ruolo di D-R-16. Stesso modello,
>   oggetti diversi; chi parte per secondo ricopia anche da lì.
> * [analisi-ruolo-agente](analisi-ruolo-agente.md): l'agente sull'ordine di vendita, cioè il ruolo venditore. È
>   complementare: lì si decide come si gestisce un agente, qui di quale azienda è. Se fondere i due lavori lo decide Tid (Q-1).
> * [sviluppare-privacy-gdpr](sviluppare-privacy-gdpr.md) P-14: conta sui ruoli per azienda, che oggi sono il cliente e il reseller.
>
> **Guide verificate** (`scripts/guide_coinvolte.py --oggetti`, 2026-12-21, quando il perimetro comprendeva il
> fornitore): otto guide e due note. ⚠️ Trovate, non lette, e il perimetro è cambiato: lo script si rilancia
> all'analisi (passo 2) su `anagrafiche.soggetti_ruoli`, `config.tipi_ruoli`, `vendite.ordini`, e lì si scrive l'esito
> di ciascuna.

## 1. Le decisioni già prese (Tid, 2026-12-19)

* **D-R-16** — venditore (`VE`) e distributore (`DI`) sono ruoli per azienda, come il reseller e il fornitore. Non
  lo sono vettore, PSP, istituto di credito e cliente (l'azienda del cliente è quella del billing account, D-R-13).
* **D-R-28 (c)** — venditore e distributore, che oggi non hanno una specializzazione, ne prendono una per azienda.

⛔ **Decisioni cadute, da non riprendere:** il collegamento generico ruolo–azienda, il flag su `config.tipi_ruoli` e la
policy su `soggetti_ruoli` (D-R-10, D-R-11, D-R-12, D-R-17, D-R-18, D-R-20, D-R-24) cadono con D-R-25. L'azienda sta
sulla riga della specializzazione, e `soggetti_ruoli` resta senza row security (§7.6 del brief del reseller).

## 2. Il modello da ricopiare: il reseller

Il giro 2 del reseller (§7.6 di quel brief, `20261219-01` … `-23`) ha già i pezzi: l'azienda sulla riga e l'unicità per
ruolo e azienda; il lucchetto dell'azienda; la policy `ef_whitelist` col guard di scrittura
(`script.trgfn_guard_emittente_scope`); lo storico in modo `SR`; la nascita per l'azienda di chi crea, senza ripiego;
`vw_soggetti_ruoli_stato` con lo stato del ruolo ricavato dalle sue righe; i guard del soggetto che vedono i ruoli di
tutte le aziende.

## 3. Che cosa si sa (catalogo dello scratch, 2026-12-19; da rileggere)

| Tipo | Specializzazione | Chi lo nomina |
| --- | --- | --- |
| `VE` | nessuna | `vendite.ordini.agente_soggetto_ruolo_id` (l'agente) e `vendite.vw_ordini_lista` |
| `DI` | nessuna | nessuno |

* `VE` e `DI` non hanno una madre: nascono da `script.fn_get_or_create_soggetto_ruolo`.
* **Un difetto di oggi:** nessun guard dice che l'agente dell'ordine è un ruolo `VE`: passa qualunque ruolo (§7.5 di quel
  brief, buco 6). Il guard sull'ordine controlla il tipo e l'azienda insieme. Il controllo sul solo **tipo** non
  dipende dalla specializzazione: si può chiudere prima, come correzione a sé, se Tid lo chiede.
* **Il venditore non si gestisce**: non c'è modo di creare, scegliere o validare un agente
  ([analisi-ruolo-agente](analisi-ruolo-agente.md) §0). Una riga per azienda senza quella gestione è una tabella che
  nessuno scrive: pesa su Q-1.
* **Il distributore non ha lettori.** La specializzazione è decisa (D-R-28); quando costruirla è la Q-5.

## 4. Le domande per l'analisi

I numeri restano quelli del brief d'origine. Q-2 e Q-3 riguardavano il fornitore e sono passate al suo brief (Q-F1,
Q-F2).

* **Q-1** — Il venditore si fa qui o insieme ad [analisi-ruolo-agente](analisi-ruolo-agente.md)?
* **Q-4** — Quali campi ha la specializzazione di venditore e distributore, oltre a codice, azienda, attivo e ritiro?
* **Q-5** (2026-12-27) — Il distributore si costruisce insieme al venditore, o quando nasce il primo oggetto che lo
  nomina?
