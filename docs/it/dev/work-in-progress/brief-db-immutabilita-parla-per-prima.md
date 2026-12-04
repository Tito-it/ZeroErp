# Brief DB — L'immutabilità parla per prima: i guard d'immutabilità in `a05`

## ⏭️ Chi riparte — aggiornato al 2026-12-04

**Riparte: Tid**, col via all'analisi (§4). Il brief è **aperto, non iniziato**: nessuna analisi, nessuno sviluppo,
nessun range di changeSet. Nasce da Q-PI-6 (b) di
[brief-db-padre-inesistente-prima-della-fk](../work-done/2026/brief-db-padre-inesistente-prima-della-fk.md) (§5.9,
Tid 2026-12-03: «il cantiere generale si apre come brief nuovo»), archiviato il 2026-12-04.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | Il via all'analisi | §4 | — |
| 2 | sessione DB | L'analisi sul catalogo: chi sono i guard d'immutabilità, il template di LOCK_COLUMNS, i nomi storici; guide con esito | §4 | 1 |
| 3 | Tid | Le decisioni che l'analisi propone; il via al giro e il range | §4 | 2 |
| 4 | sessione DB | Il giro: changeSet, pgTAP, guide; prova sullo scratch | — | 3 |
| 5 | Tid | Apply, pgTAP, doc rigenerata, commit | — | 4 |
| 6 | team BE/FE | Il censimento dei lettori della frase che cambia, se ce ne sono | — | 5 |
| 7 | sessione DB | Archiviazione in `work-done/` | — | 5, 6 |

**Decisioni aperte di Tid:** il via all'analisi.
**Da committare:** questo brief, nato il 2026-12-04.

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-04. **A chi:** Tid e team DB.
>
> **Brief vicini verificati** (2026-12-04, ricerca su `a05`, `immutabil`, `lock_columns` in `work-in-progress/`):
> `analisi-simmetria-acquisti-vendite` nomina `trg_ordini_a10_lock_columns_upd` per ciò che blocca, non per la fase;
> `analisi-db-magazzino-carico-e-scarico`, `migliorie-generali-da-test-valutazione`, `brief-db-accessi-area-clienti`,
> `gestione-pratiche-come-procedere` nominano LOCK_COLUMNS per altri temi. Nessuno tratta l'ordine fra
> l'immutabilità e gli altri rifiuti.
>
> **Guide verificate** (`scripts/guide_coinvolte.py --oggetti dbops.fn_run_automations_lock_columns
> script.trgfn_lock_columns dbops.fn_lock_columns_divergenze maintenance.proc_automations_lock_columns_job`,
> 2026-12-04): `automazione-db` (§4.1 LOCK_COLUMNS), `generazione-cliente`, `gestione-degli-indirizzi`; nessuna nota
> di dominio. Esiti **da dare all'analisi**, sul censimento intero (lo script va rilanciato sui `protect_*` e sui
> guard scritti a mano che l'analisi trova). La norma che il brief applica è
> [linee-guida-trigger](../../linee-guida-trigger.md), §«La fase: l'ordine di esecuzione».
> Orfano: `maintenance.proc_automations_lock_columns_job`, il giro notturno del runner: dettaglio interno, la guida
> nomina il job.

## 1. Il problema, sul modello

Le linee guida dei trigger dicono: fra due guard che possono rifiutare la stessa riga parla quello col nome minore,
e **prima l'immutabilità**, poi la validità del valore nuovo; la precedenza si governa con la fase, `a05` prima di
`a10`. Se una cosa non si può cambiare, dire che il valore nuovo era sbagliato manda l'operatore a correggere la cosa
sbagliata.

I guard d'immutabilità invece stanno quasi tutti in `a10`, accanto ai guard di valore, e l'ordine fra loro lo decide
l'alfabeto della descrizione. Il lucchetto generato da LOCK_COLUMNS (`script.trgfn_lock_columns`) nasce in `a10`
dal template della regola. Due conseguenze:

* un `UPDATE` che cambia una colonna bloccata **e** sbaglia un altro valore può ricevere la frase del valore invece
  di quella del lucchetto;
* dal 2026-12-03 la chiave verso un padre che non esiste la dice la fase `a09` (automazione PADRI_ESISTENTI): un
  `UPDATE` che cambia una **FK immutabile** verso un id inesistente riceve `E_PADRE_INESISTENTE`, non il rifiuto
  d'immutabilità. La `a09` non ha creato il difetto di fase: lo ha reso visibile.

## 2. Che cosa è già stato fatto

* `20261203-06` (brief d'origine, §5.9): i due guard di `documenti` che proteggono una FK, rimontati in `a05`
  (`trg_documenti_generati_a05_protect_snapshot_upd`, `trg_documenti_generati_file_a05_protect_file_upd`). I loro
  pgTAP (`test-documenti-generati` 8, `test-documenti-generati-file` 9) asseriscono la frase dell'immutabilità.
* `config/test-user-emittenti-fiscali-immutable`: la fixture costruisce un secondo emittente vero, perché con `-1`
  la `a09` parlava prima del lucchetto `a10_lock_emittente_upd`. Quando il lucchetto passerà in `a05`, parlerà
  prima lui anche su una chiave che non esiste.

## 3. I fatti di partenza (datati)

* Catalogo di dbdev, 2026-12-03: il censimento **per nome** trova 160 trigger d'immutabilità in `a10`
  (`lock_columns`, `protect_*`, `…immutabil…`, compresi i nomi storici). Il nome è il punto di partenza, non il
  criterio: l'analisi li riconosce dalla funzione e dal ramo che rifiuta.
* Il gemello `trg_template_asset_a10_protect_file_upd` protegge solo colonne del file, nessuna FK.
* ⚠️ Vicino, stessa materia: su quattro tabelle i trigger scritti a mano portano un **prefisso accorciato**
  (`trg_oce_comp_…` su `vendite.offerte_commerciali_eccezioni_componenti`, `trg_emittenti_fiscali_ba_…`,
  `trg_resi_accrediti_…`, `trg_resi_riconsegne_…`), e lì i loro `a10` vengono prima della `a09` (linee guida
  trigger, «Il prefisso rompe la fase»). È debito dichiarato del brief d'origine, presidiato da un elenco chiuso
  che può solo calare (`dbops/test-padri-esistenti-v1`, test 9; guida `automazione-db` §4.10): si chiude
  rinominandoli quando un cantiere riapre quelle tabelle. Un giro che rinomina i guard d'immutabilità di quelle
  tabelle è quel cantiere.

## 4. Le domande per l'analisi (dopo il via)

1. Il perimetro: tutti i guard d'immutabilità, o solo quelli che possono incontrare un altro rifiuto sulla stessa
   riga (sul modello, quasi tutti: ogni tabella con un guard di valore o una FK nel perimetro della `a09`).
2. Il template di LOCK_COLUMNS: il nome del trigger generato passa in `a05`. È una famiglia generata: si cambia
   il template del registro e la convergenza rimonta i trigger (`RIGENERA`), non un DDL a mano (linee-guida-sql
   §11.5, `guardrail_ddl_su_trigger_automazione.py`). I lettori del nome (`dbops.vw_non_editable_fields`,
   `fn_lock_columns_divergenze`, i presidi dei nomi e delle fasi) si censiscono.
3. I guard scritti a mano (`protect_*`, nomi storici): rinominati in `a05`, coi COMMENT riscritti (DROP e CREATE
   li perdono).
4. I pgTAP che asseriscono la frase del valore dove l'immutabilità parlerebbe prima, e i presidi del numero e
   del nome dei trigger.
5. La ricaduta BE/FE: chi legge la frase o il codice del guard di valore su un `UPDATE` di una colonna bloccata.
