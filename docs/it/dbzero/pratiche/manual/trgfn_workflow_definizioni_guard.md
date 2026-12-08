## 📘 Documentazione Concettuale – Trigger function `pratiche.trgfn_workflow_definizioni_guard`

> **Ultimo aggiornamento**: 8 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pratiche.workflow_definizioni](/dbzero/pratiche/tabelle/workflow_definizioni) — la tabella sorvegliata: le edizioni del workflow
>
> Approfondimento funzioni:
>
> * [pratiche.trgfn_workflow_definizioni_guard_intestazione_ferma](/dbzero/pratiche/funzioni/trgfn_workflow_definizioni_guard_intestazione_ferma) — la metà dell'intestazione ferma, che parla prima
> * [pratiche.fn_pubblica_definizione](/dbzero/pratiche/funzioni/fn_pubblica_definizione) — la strada che usa le due transizioni ammesse
> * [pratiche.trgfn_template_flussi_guard_immutabile](/dbzero/pratiche/funzioni/trgfn_template_flussi_guard_immutabile) — la struttura dell'edizione, cioè i template
> * [pratiche.trgfn_pratiche_guard_pin_immutabile](/dbzero/pratiche/funzioni/trgfn_pratiche_guard_pin_immutabile) — l'edizione fissata su una pratica
> * [pratiche.trgfn_flussi_guard_definizione](/dbzero/pratiche/funzioni/trgfn_flussi_guard_definizione) — i flussi restano nell'edizione della loro pratica

---

### 🎯 Scopo Principale

La trigger function `pratiche.trgfn_workflow_definizioni_guard` protegge il ciclo di vita di
un'edizione di workflow: ammette solo i due passaggi di stato previsti.

Che fuori dalla bozza l'intestazione non cambi lo dice l'altra metà,
[pratiche.trgfn_workflow_definizioni_guard_intestazione_ferma](/dbzero/pratiche/funzioni/trgfn_workflow_definizioni_guard_intestazione_ferma),
in fase a03: un'edizione non torna mai in bozza, quindi nessuno stato riapre l'intestazione, e la
regola parla prima della chiave inesistente (a09) e delle transizioni di questa funzione (a10).

---

### Le due regole

| Regola | Che cosa dice | Errore | Chi la dice |
| --- | --- | --- | --- |
| Intestazione | Fuori da `BOZZA`, non cambiano tipo di prestazione, emittente, versione, preset di origine e versione di origine | `E_DEFINIZIONE_PUBBLICATA_IMMUTABILE` | `trgfn_workflow_definizioni_guard_intestazione_ferma` (a03) |
| Transizioni | Lo stato cambia solo da `BOZZA` a `PUBBLICATA` e da `PUBBLICATA` a `RITIRATA` | `E_DEFINIZIONE_TRANSIZIONE_NON_AMMESSA` | questa funzione (a10) |

Se la stessa scrittura cambia l'intestazione di un'edizione pubblicata, porta una chiave
inesistente e chiede una transizione vietata, risponde l'intestazione ferma: parla per prima.

Ogni altro passaggio è vietato: da bozza a ritirata, da pubblicata a bozza, qualunque uscita da
ritirata. Una bozza da scartare si cancella, non si ritira.

---

### Le regole del montaggio

* Questa funzione scatta `BEFORE UPDATE OF stato`, riga per riga, su
  `pratiche.workflow_definizioni`, col trigger `trg_workflow_definizioni_a10_guard_upd`.
* L'intestazione ferma scatta `BEFORE UPDATE OF tipo_prestazione_id, emittente_fiscale_id,
  versione, preset_origine_id, versione_origine`, col trigger
  `trg_workflow_definizioni_a03_guard_intestazione_ferma_upd`.
* `descrizione` e `meta` restano fuori dall'evento: sono display, correggibili sempre, anche su
  un'edizione pubblicata. Un aggiornamento che tocca solo quelle non fa scattare nessuno dei due
  trigger.
* L'inserimento non è vincolato: bootstrap e backfill creano edizioni già `PUBBLICATA`. La matrice delle
  transizioni vale sugli aggiornamenti.
* Qui e nell'intestazione ferma si protegge l'edizione; la struttura dell'edizione, i template e i loro figli, la proteggono
  `pratiche.trgfn_template_flussi_guard_immutabile` e
  `pratiche.trgfn_template_flussi_figli_guard_immutabile`.

---

### Codici errore

* `E_DEFINIZIONE_TRANSIZIONE_NON_AMMESSA` — passaggio di stato fuori dai due ammessi. È l'unico
  codice di questa funzione.
* `E_DEFINIZIONE_PUBBLICATA_IMMUTABILE` — modifica dell'intestazione di un'edizione non in bozza;
  lo solleva l'intestazione ferma (a03).

---

### Test

* `pratiche/test-workflow-definizioni-fase1` — le transizioni ammesse e vietate, e l'intestazione
  immutabile fuori dalla bozza (test 5b); il test 5b-bis: intestazione cambiata, chiave
  inesistente e transizione vietata nella stessa scrittura, e risponde l'intestazione ferma.

---

### Note di migrazione

* 2026-12-08 — la funzione si divide in due: l'intestazione ferma passa a
  `pratiche.trgfn_workflow_definizioni_guard_intestazione_ferma` (a03), qui restano le
  transizioni, e `trg_workflow_definizioni_a10_guard_upd` scatta sul solo aggiornamento dello
  stato. Fuori dalla bozza l'intestazione parla prima della chiave inesistente e delle transizioni.
* 2026-07-03 — nasce come primo presidio delle edizioni versionate: protegge intestazione e
  transizioni, mentre l'immutabilità dei template arriva il giorno dopo con i guard sulla struttura.

---

{% include-markdown "signature-core.md" %}
