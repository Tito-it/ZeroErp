# Brief DB — Lo spegnimento del soggetto e il contatto obbligatorio

## ⏭️ Chi riparte — aggiornato al 2026-12-01

**Riparte: Tid, con il via all'analisi.** Brief aperto e non iniziato: è il tema T6 della revisione di `anagrafiche`,
che il vaglio del 2026-11-23 aveva destinato a un brief suo (decisione di modello: «che cosa vuol dire spegnere un
soggetto»). Qui le segnalazioni (§1), il debito che i giri chiusi gli hanno lasciato (§2) e le domande che l'analisi
deve portare a Tid (§3).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | Il via all'analisi | — | — |
| 2 | sessione DB | L'analisi sul catalogo: le nove figlie, il guard del contatto, il puntatore, l'ultimo contatto; guide con esito; proposte | §3 | 1 |
| 3 | Tid | Le decisioni di modello | §3 | 2 |
| 4 | sessione DB | Il giro (o i giri) | — | 3 |
| 5 | team BE/FE | Il codice parlante sull'ultimo contatto cancellato, e il resto della ricaduta | §2 | 4 |

**Decisioni aperte di Tid:** il via; poi quelle del §3.
**Da committare:** niente: il brief, aperto il 2026-12-01, è in `391cce1a8`.

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-01. **A chi:** Tid, team DB, team BE/FE (§2).
> **Origine:** T6 di [brief-db-revisione-anagrafiche](brief-db-revisione-anagrafiche.md) §17 (S39, S45), più il debito
> del giro T7b ([brief-db-revisione-anagrafiche-storia](../work-done/2026/brief-db-revisione-anagrafiche-storia.md)
> §22.7). Aperto il 2026-12-01 (Tid: la revisione torna alla documentazione, i temi di modello ai loro brief).
> **Brief vicini verificati** (2026-12-01): [brief-db-accessi-area-clienti](brief-db-accessi-area-clienti.md) spegne la
> veste e la credenziale, non il soggetto: S39 lo tocca dove `risorse_umane` ha `attivo`, e l'analisi deve leggere il
> suo §5.4 («che cosa vuol dire `ATTIVO`»). [brief-db-reseller](brief-db-reseller.md) ha lo spegnimento del ruolo
> reseller (`trgfn_resellers_guard_attivo`): un ruolo, non il soggetto. Nel
> [registro dei residui](registro-residui-aperti.md) nessuna voce sullo spegnimento del soggetto o sui contatti.
> Nessun brief aperto copre il tema.
> **Guide trovate** (`scripts/guide_coinvolte.py --oggetti anagrafiche.soggetti anagrafiche.contatti
> anagrafiche.trgfn_soggetti_guard_soggetto_contatti`, 2026-12-01): [gestione-dei-contatti](../../guide/gestione-dei-contatti.md),
> [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md),
> [risorse-umane-e-accessi](../../guide/risorse-umane-e-accessi.md), `generazione-cliente`,
> `gestione-delle-istanze-utility`, `gestione-pratiche`, `messaggi-audit`, `pgtap-come-si-scrive-un-test`; le note di
> dominio `_contatto-predefinito` e `_sincronizzazione-accesso`. L'esito, guida per guida, lo scrive l'analisi: il
> brief nasce prima di analizzare. Le prime tre sono quelle che il tema può contraddire (il contatto obbligatorio
> come scelta descritta è una decisione da rivedere, non un buco).

## 0. Il piano da percorrere

Si spunta una voce quando è fatta, nello stesso turno, con la data.

* [x] Il brief aperto, con le segnalazioni e il debito ereditato (2026-12-01)
* [ ] Il via di Tid all'analisi
* [ ] L'analisi sul catalogo, la storia delle decisioni, le guide con esito, le proposte (§3)
* [ ] Le decisioni di Tid
* [ ] Il giro (o i giri): scritti, provati, applicati, committati
* [ ] La richiesta al team BE/FE (§2): fatta, verificata
* [ ] L'archiviazione in `work-done/`

## 1. Le segnalazioni (dalla revisione di `anagrafiche`, lette sui corpi il 2026-11-22)

| # | Che cosa |
| --- | --- |
| S39 | **Un soggetto non si spegne.** Al COMMIT deve avere un contatto (`trgfn_soggetti_guard_soggetto_contatti`), e delle nove figlie che bloccano la disattivazione solo `risorse_umane` e `soggetti_titoli_iva` hanno `attivo`: le altre bloccano finché esistono. Una società di capitali non può togliere i dati societari; un ruolo nominato da un documento non si cancella. Da leggere come un tema solo |
| S45 | **Il contatto obbligatorio.** Cancellare l'ultimo contatto passa (il guard scatta solo sulle scritture del soggetto), e dopo ogni modifica del soggetto è rifiutata qualunque cosa cambi. `soggetti.default_contatto_id` non si svuota mai; cancellare il contatto puntato è rifiutato al COMMIT dalla FK differita. Ogni scrittura del predefinito del contesto `soggetto` riscrive il soggetto e ne fa scattare tutti i trigger. Da leggere con S39 |

Sono letture del corpo del 2026-11-22: l'analisi le riverifica sul catalogo di oggi, perché i giri T5, T7a, T7b, T8 e
T12 hanno toccato soggetti, ruoli e contatti.

## 2. Il debito ereditato

Dal giro T7b (§22.7 dell'archivio, 2026-11-25; il confine con T6 accettato da Tid lo stesso giorno: T7b tiene la regola
del predefinito e la lettura, T6 il resto):

* **il contatto obbligatorio** (`trgfn_soggetti_guard_soggetto_contatti`, «almeno un contatto», S45 e la riga di S8 che
  lo nomina), **il puntatore** `soggetti.default_contatto_id` (che non si svuota mai e a ogni scrittura riscrive il
  soggetto) e **l'ultimo contatto cancellato**;
* **la richiesta del BE** (2026-11-26): la cancellazione dell'ultimo contatto del contesto del soggetto
  (`DELETE /soggetti/{id}/contatti/{contatto_id}/`) urta `fk_contatti_anagrafiche` e arriva al client come
  `400 E_DATABASE` senza frase né campo. Il BE non la traduce dal nome della FK (sarebbe una seconda sede della regola):
  aspetta il codice parlante di questo tema;
* **il debito residuo dei contatti**: la cancellazione di un'istanza lascia la sua unità senza nessuno che la nomini; due
  contatti nati insieme in un contesto vuoto, in due transazioni, urtano l'indice del predefinito (23505) invece di
  nascere predefiniti tutti e due, e il secondo va riprovato.

## 3. Le domande per l'analisi

L'analisi le porta a Tid con una proposta ciascuna, sul modello (regola zero):

1. Che cosa vuol dire **spegnere un soggetto**: un `attivo` sul soggetto, la somma dei suoi ruoli spenti, o niente
   (il soggetto resta e si spengono i ruoli). Per ognuna delle nove figlie che bloccano: si spegne, resta, o blocca.
2. **Il contatto obbligatorio**: dove vale (alla nascita, sempre, solo per certi ruoli) e chi lo presidia, in modo che
   l'ultimo contatto cancellato risponda con un codice parlante e non con la FK differita.
3. **`soggetti.default_contatto_id`**: serve ancora accanto al predefinito per contesto della nota
   `_contatto-predefinito`, o è una seconda sede della stessa regola.
4. Il debito residuo dei contatti (§2, terzo punto): qui o nella regola del predefinito.
