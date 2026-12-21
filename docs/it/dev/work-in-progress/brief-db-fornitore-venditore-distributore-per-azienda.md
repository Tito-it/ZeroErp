# Brief DB — Fornitore, venditore e distributore: una riga per azienda

## ⏭️ Chi riparte — aggiornato al 2026-12-21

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

**Decisioni aperte di Tid:** quelle del §4, dopo l'analisi. **Da committare:** niente.

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-21. **A chi:** Tid e team DB.
> **Origine:** il residuo di [brief-db-reseller](../work-done/2026/brief-db-reseller.md), chiuso il 2026-12-21. D-R-27 e
> D-R-28 (Tid, 2026-12-19) rimandano questi tre ruoli «al momento opportuno», in un brief nuovo (§7.5 di quel brief).
> **Brief vicini verificati** (2026-12-21):
>
> * [analisi-ruolo-agente](analisi-ruolo-agente.md): l'agente sull'ordine di vendita, cioè il ruolo venditore. È
>   complementare: lì si decide come si gestisce un agente, qui di quale azienda è. Se fondere i due lavori lo decide Tid (Q-1).
> * [brief-db-acquisti-allineamento-tabelle](brief-db-acquisti-allineamento-tabelle.md): i documenti d'acquisto, che
>   nominano il fornitore. Il guard sul documento è un requisito di quel cantiere (D-R-21).
> * [sviluppare-privacy-gdpr](sviluppare-privacy-gdpr.md) P-14: conta sui ruoli per azienda, che oggi sono il cliente e il reseller.
>
> **Guide verificate** (`scripts/guide_coinvolte.py --oggetti` su `anagrafiche.fornitori`, `anagrafiche.soggetti_ruoli`,
> `config.tipi_ruoli`, `vendite.ordini`, 2026-12-21): otto guide (`automazione-db`, `soggetti-e-ruoli-anagrafici`,
> `architettura-multi-face-auth`, `fatturazione`, `generazione-cliente`, `gestione-dei-contatti`, `gestione-ordini`,
> `risorse-umane-e-accessi`) e due note (`_guard-di-ruolo`, `_soggetto-acceso`). ⚠️ Trovate, non ancora lette: l'esito
> di ciascuna si scrive all'analisi (passo 2), rilanciando lo script.

## 1. Le decisioni già prese (Tid, 2026-12-19)

* **D-R-16** — fornitore (`FO`), venditore (`VE`) e distributore (`DI`) sono ruoli per azienda, come il reseller. Non
  lo sono vettore, PSP, istituto di credito e cliente (l'azienda del cliente è quella del billing account, D-R-13).
* **D-R-27 (a)** — anche il fornitore è una riga per azienda: codice, condizioni di pagamento, rating, stato e
  qualifica sono di quell'azienda.
* **D-R-28 (c)** — venditore e distributore, che oggi non hanno una specializzazione, ne prendono una per azienda.
* **D-R-21** — il guard «il fornitore è dell'azienda del documento» è un requisito del cantiere acquisti, che prima deve
  dare l'azienda ai suoi documenti. La veste `FORNITORE_PORTALE` resta com'è.
* **D-R-23** — quattro viste passano a `security_invoker`: `anagrafiche.vw_fornitori_dettaglio`,
  `vw_soggetti_ruoli_dettaglio`, `vw_conti_bancari_per_ruolo`, `vw_indirizzi_resolved_base`. ⚠️ Decisa quando la policy
  doveva stare su `soggetti_ruoli`: all'analisi si rilegge quali servono ancora.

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
| `FO` | `anagrafiche.fornitori`, senza row security | `acquisti.ordini.soggetto_ruolo_id`, `acquisti.ddt.mittente_soggetto_ruolo_id`; il conto del ruolo; la veste `FORNITORE_PORTALE`; `fn_check_fornitore_attivo`, `fn_guard_fornitore_attivo` |
| `VE` | nessuna | `vendite.ordini.agente_soggetto_ruolo_id` (l'agente) e `vendite.vw_ordini_lista` |
| `DI` | nessuna | nessuno |

* `VE` e `DI` non hanno una madre: nascono da `script.fn_get_or_create_soggetto_ruolo`.
* **Un difetto di oggi:** nessun guard dice che l'agente dell'ordine è un ruolo `VE`: passa qualunque ruolo (§7.5 di quel
  brief, buco 6). Il guard sull'ordine controlla il tipo e l'azienda insieme.
* **I guard del soggetto** censiti nel §7.5 di quel brief (buco 5) si rileggono: `fornitori`, una volta sotto policy, è
  letta anche da loro.

## 4. Le domande per l'analisi

* **Q-1** — Il venditore si fa qui o insieme ad [analisi-ruolo-agente](analisi-ruolo-agente.md)?
* **Q-2** — I documenti d'acquisto puntano al ruolo o alla riga del fornitore, come il billing account col reseller
  (`reseller_id`)? Si decide col cantiere acquisti.
* **Q-3** — I fornitori già nati: a quale azienda vanno?
* **Q-4** — Quali campi ha la specializzazione di venditore e distributore, oltre a codice, azienda, attivo e ritiro?
