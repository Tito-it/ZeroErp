## 📘 Documentazione Concettuale – Funzione `dbops.fn_non_editable_fields`

> **Ultimo aggiornamento**: 6 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [dbops.lock_columns_conditional](/dbzero/dbops/tabelle/lock_columns_conditional) — le regole di blocco che dipendono dallo stato della riga
> * [dbops.automation_lock_columns](/dbzero/dbops/tabelle/automation_lock_columns) — le colonne bloccate sempre
>
> Approfondimento viste:
>
> * [dbops.vw_non_editable_fields](/dbzero/dbops/views/vw_non_editable_fields) — i blocchi incondizionati, letti dai trigger di lock vivi
>
> Approfondimento funzioni:
>
> * [dbops.fn_lucchetto_colonne](/dbzero/dbops/funzioni/fn_lucchetto_colonne) — la sede della regola: il lucchetto di colonna di una riga
> * [dbops.fn_lock_columns_divergenze](/dbzero/dbops/funzioni/fn_lock_columns_divergenze) — il confronto fra il lock vivo e il registro
> * [catalogo.fn_articolo_padre_di_distinta_da_oggi](/dbzero/catalogo/funzioni/fn_articolo_padre_di_distinta_da_oggi), [catalogo.fn_articolo_componente_di_distinta_in_vigore](/dbzero/catalogo/funzioni/fn_articolo_componente_di_distinta_in_vigore), [catalogo.fn_articolo_primo_padre_da_oggi](/dbzero/catalogo/funzioni/fn_articolo_primo_padre_da_oggi), [catalogo.fn_articolo_usato](/dbzero/catalogo/funzioni/fn_articolo_usato) — i predicati che le regole dell'articolo condividono coi guard
> * [catalogo.trgfn_articoli_guard_flags_struttura_bom_attiva](/dbzero/catalogo/funzioni/trgfn_articoli_guard_flags_struttura_bom_attiva) — un guard che rifiuta il salvataggio che la funzione annuncia
> * [anagrafiche.fn_id_fiscale_bloccato](/dbzero/anagrafiche/manual/fn_id_fiscale_bloccato) — la regola di CF e P.IVA di un soggetto, condivisa con il guard
> * [anagrafiche.trgfn_soggetti_guard_id_fiscale_immutabile](/dbzero/anagrafiche/manual/trgfn_soggetti_guard_id_fiscale_immutabile) — il guard che rifiuta il cambio di CF e P.IVA già scritti

---

### 🎯 Scopo Principale

Le colonne non modificabili di **una riga precisa**, per il form: il backend la usa nelle schede di
dettaglio per dire al frontend quali campi presentare in sola lettura.

È la firma per **schema e nome** di tabella che il backend chiama. La risposta la dà
[dbops.fn_lucchetto_colonne](/dbzero/dbops/funzioni/fn_lucchetto_colonne), la sede unica del
lucchetto di colonna di una riga: i blocchi incondizionati della tabella più le regole condizionali
che valgono per quella riga. Le regole, i casi limite e la riga assente si leggono lì: questa
funzione non ne aggiunge.

| Caso | Risposta |
| --- | --- |
| tabella o schema che non esistono | elenco vuoto |
| identificativo assente | le colonne delle regole condizionali accese contano come bloccate (il backend non la chiama così: senza riga legge la vista dei blocchi incondizionati) |

È stabile e gira coi privilegi di chi chiama, come il building block.

---

### Test

* `db/pgtap/dbops/test-fn-non-editable-fields-conditional.sql` — blocchi incondizionati e
  condizionali insieme, sulla stessa riga.
* `db/pgtap/dbops/test-non-editable-fields-dal-lock-vivo-v1.sql` — i blocchi incondizionati vengono
  dal trigger vivo, `codice_interno` compreso.
* `db/pgtap/catalogo/test-distinta-predicati-guard-e-form-v1.sql` — per i flag di struttura
  dell'articolo il form e il guard rispondono uguale.
* `db/pgtap/catalogo/test-articolo-usato-struttura-v1.sql`,
  `test-distinta-un-livello-e-onere-natura-v1.sql` e `db/pgtap/vendite/test-righe-articolo-ammesso-v1.sql`
  — le regole condizionali dell'articolo e delle righe, lette come le legge il backend.
* `db/pgtap/anagrafiche/test-soggetti-id-fiscale-immutabile-v1.sql` — per CF e P.IVA di un soggetto
  il form e il guard rispondono uguale: spenti per l'operatore se scritti, accesi per il SUPER_ADMIN,
  acceso un campo vuoto.

---

### Note di migrazione

* 2026-05-22 — nasce con il registro dei blocchi condizionali, per i flag di struttura dell'articolo
  bloccati quando l'articolo è padre di una distinta attiva.
* 2026-11-08 — i blocchi incondizionati vengono dai trigger vivi, `codice_interno` compreso, e le
  regole della distinta chiamano i predicati del guard (`20261109-61`, `-64`,
  brief-db-revisione-dbops D25 e D28).
* 2026-11-09 — le regole condizionali non riguardano più solo l'articolo: entrano `codice_fiscale` e
  `partita_iva` di `anagrafiche.soggetti` (`20261110-97`, `brief-db-revisione-dbops`, S-BE-3).
* 2026-12-06 — il corpo passa a `dbops.fn_lucchetto_colonne`, che lo legge anche per le capability
  dei documenti; resta la firma del backend, stabile. Cambia un caso solo, l'identificativo assente
  (`20261206-49`, `-50`, brief-db-immutabilita-parla-per-prima §10.12).

---

{% include-markdown "signature-core.md" %}
