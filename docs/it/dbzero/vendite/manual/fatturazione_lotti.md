## 📘 Documentazione Concettuale – Tabella `vendite.fatturazione_lotti`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti_fatture](/dbzero/vendite/tabelle/fatturazione_lotti_fatture) — le fatture del lotto
> * [vendite.fatturazione_lotti_gruppi](/dbzero/vendite/tabelle/fatturazione_lotti_gruppi) — quali documenti il lotto deve lavorare, se il giro è mirato
> * [vendite.fatturazione_lotti_esiti](/dbzero/vendite/tabelle/fatturazione_lotti_esiti) — com'è andato ogni documento
> * [vendite.fatturazione_lotti_task_runs](/dbzero/vendite/tabelle/fatturazione_lotti_task_runs) — le corse dei task
> * [config.stati_doc_fiscale](/dbzero/config/tabelle/stati_doc_fiscale) · [config.stati_doc_fiscale_transizioni](/dbzero/config/tabelle/stati_doc_fiscale_transizioni) — lo stato fiscale e i suoi passaggi
> * [config.stati_lotto_job](/dbzero/config/tabelle/stati_lotto_job) · [config.transizioni_stati_lotto_job](/dbzero/config/tabelle/transizioni_stati_lotto_job) — lo stato della corsa e i suoi passaggi
> * [vendite.tipi_doc_fiscale_registri](/dbzero/vendite/tabelle/tipi_doc_fiscale_registri) — il registro su cui il lotto numera
>
> Approfondimento viste:
>
> * [vendite.vw_lotti_fase](/dbzero/vendite/views/vw_lotti_fase) — in che fase è un lotto
> * [vendite.vw_lotti_segnalazioni_summary](/dbzero/vendite/views/vw_lotti_segnalazioni_summary) — se un lotto è fermo, e perché
>
> Approfondimento funzioni:
>
> * [vendite.fn_get_or_create_lotto](/dbzero/vendite/funzioni/fn_get_or_create_lotto) — come un giro trova o crea il suo lotto
> * [vendite.trgfn_fatturazione_lotti_guard_stato](/dbzero/vendite/funzioni/trgfn_fatturazione_lotti_guard_stato) — il guard dello stato fiscale
> * [vendite.trgfn_fatturazione_lotti_guard_stato_job](/dbzero/vendite/funzioni/trgfn_fatturazione_lotti_guard_stato_job) — il guard dei passaggi della corsa
> * [vendite.trgfn_fatturazione_lotti_guard_completato](/dbzero/vendite/funzioni/trgfn_fatturazione_lotti_guard_completato) — completato solo se guadagnato
> * [vendite.fn_imposta_data_documento_lotto](/dbzero/vendite/funzioni/fn_imposta_data_documento_lotto) — la data dichiarata
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — la pipeline a lotti, e gli stati in diagramma

---

### 🎯 Scopo Principale

`vendite.fatturazione_lotti` è il **lotto di fatturazione**: il contenitore che fissa i **parametri di calcolo** di un giro (mese di
competenza, utility, tipo di documento, emittente e, se serve, billing account e area geografica) e che porta le sue fatture dalla
bozza all'invio.

Un lotto raccoglie molte fatture; il mese è sempre il primo giorno. Il billing account è facoltativo, perché di norma un lotto raccoglie
le fatture di molti clienti.

---

### ⭐ Tre stati, tre domande

Non vanno letti come uno stato solo: un lotto può essere in errore come corsa e annullato come documento, e sono due fatti veri.

| Colonna | Domanda | Chi la fa rispettare |
| --- | --- | --- |
| `stato_doc_fiscale_id` | a che punto è il documento? | la porta «solo dal verbo» e il guard dello stato |
| `stato_lotto` | com'è andata l'ultima corsa? | la matrice della corsa e il guard di completato |
| `stato_operativo` | il lotto ha ancora lavoro da fare? | i verbi che lo chiudono e lo riaprono |

**Lo stato fiscale** è sempre valorizzato. Il lotto nasce nello stato iniziale del vocabolario, che mette il trigger della nascita; un altro
stato alla nascita è rifiutato. ⛔ Dopo, un `UPDATE` diretto non passa: lo stato si cambia solo dai verbi del lotto. Il guard controlla poi
che lo stato valga per un lotto, che il passaggio sia nella matrice, e che un lotto fermo non diventi definitivo. A fine transazione si
controlla anche che lotto e fatture stiano insieme.

**Lo stato della corsa** ha la sua matrice. In più, `COMPLETATO` si scrive solo su un lotto che se l'è guadagnato: non annullato e non
fermo (`E_LOTTO_COMPLETATO_NON_GUADAGNATO`). «Fermo» si legge dalla sede unica `vendite.vw_lotti_segnalazioni_summary`. ⚠️ Il controllo è
all'arrivo su completato: un errore scritto dopo non lo vede, e lo segnalano i presidi sui lotti.

**Lo stato operativo** è `APERTO` o `CHIUSO`. Il vincolo ammette anche `ERRORE`, ma nessuno lo scrive.

---

### Il marchio del giro

Il marchio (`lock_batch_id`) nasce col lotto, è unico e non cambia. Le attività bloccate per il lotto, e quelle prelevate dalle commesse
in un suo giro, lo portano scritto: è ciò che permette a un rilancio di riprendere i propri documenti.

⚠️ Non identifica una corsa: due passate dello stesso lotto hanno lo stesso marchio. La corsa la dice il filo scritto sui task
(`correlation_id`).

---

### `riaperto_il`: riaperto non vuol dire rotto

È l'istante in cui il lotto è stato riportato in bozza **di proposito**; vuoto vuol dire mai riaperto, o già ripartito. Senza, l'unico modo di
far rifare il primo passo sarebbe marcare il lotto in errore, cioè dire una cosa falsa che i cruscotti mostrerebbero in rosso.

⚠️ **Non è uno stato** e non ne sostituisce nessuno. Torna vuota quando la bozza rifatta ha di nuovo delle fatture: se restasse, il lotto
rifarebbe lo stesso passo all'infinito.

---

### `data_documento`: la data dichiarata

| Valore | Effetto |
| --- | --- |
| vuota | nessuno ha dichiarato niente: vince la politica della data del **registro** |
| valorizzata | vince lei, per **tutti** i documenti del lotto, qualunque sia il loro registro |

⚠️ **Il vuoto significa qualcosa, e per questo la colonna non ha un valore predefinito.** È il caso normale: un predefinito, anche «oggi»,
trasformerebbe il silenzio in una dichiarazione, e la politica del registro non la leggerebbe più nessuno.

⭐ È la colonna che rende vera la frase *«una data sola per l'intero atto»*: un lotto può contenere documenti di registri con politiche
diverse. La dichiara l'operatore quando lancia il giro o quando rende definitivo il lotto, ed è anche il modo di rimediare a un rifiuto
sulla sequenza delle date. Nei due casi la scrive una funzione sola, `vendite.fn_imposta_data_documento_lotto`, che porta la data sulle
fatture e rifà le rate.

⚠️ Scriverla non è una scrittura muta: fa scattare il controllo del perimetro, ed è voluto, perché chi non ha il lotto nel proprio
perimetro non ne cambia la data; e lo storico, perché la ridichiarazione di una data fiscale lasci traccia.

---

### Di chi è un lotto

L'emittente è obbligatorio, e l'utility del lotto, se c'è, dev'essere una di quelle che quell'azienda gestisce. L'operatore vede e scrive solo i
lotti della sua azienda: lo dicono la row security e, in scrittura, il guard del perimetro.

---

### ⚠️ Che cosa il database non blocca

Lo stato fiscale e quello della corsa hanno i loro guard. Le altre colonne no: mese, utility, tipo di lotto, tipo di documento, stato
operativo e `riaperto_il` si possono cambiare con una scrittura diretta, dentro il perimetro e i vincoli della tabella. Il lotto si tratta come
un riferimento **stabile** per disciplina di chi lo usa.

---

### La storia resta

La tabella è storicizzata in modo continuo: ogni modifica lascia la versione precedente.

---

### Test

* `db/pgtap/vendite/test-fattura-lotto-al-modello-v1.sql` — la porta sullo stato, i verbi, la matrice della corsa.
* `db/pgtap/vendite/test-annullamento-chiude-la-vita-v1.sql` — completato solo se guadagnato.
* `db/pgtap/vendite/test-lotto-fermo-non-diventa-definitivo-v1.sql` — il lotto fermo.
* `db/pgtap/rls/test-rls-lotti-satelliti.sql` — il perimetro del lotto e delle sue tabelle.

---

### Note di migrazione

* 2026-06-01 — l'emittente diventa obbligatorio, e la row security si accende.
* 2026-08-03 — `riaperto_il`.
* 2026-08-25 — `data_documento`.
* 2026-10-27 — lo stato fiscale si cambia solo dai verbi, e lo stato della corsa ha la sua matrice.

---

{% include-markdown "signature-core.md" %}
