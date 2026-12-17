## 📘 Documentazione Concettuale – Trigger Function `vendite.trgfn_contratti_freeze_listino_versione()`

> **Ultimo aggiornamento**: 17 dicembre 2026

> 👀 **Vedi anche**
>
> Tabelle correlate:
>
> [vendite.contratti](/dbzero/vendite/tabelle/contratti) — tabella guardata
> [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) — versioni del listino
> [vendite.contratti_righe](/dbzero/vendite/tabelle/contratti_righe) — righe eccezioni (verifica AGGIUNTA)
>
> Funzioni correlate:
>
> [script.fn_log_and_raise_error](/dbzero/script/funzioni/fn_log_and_raise_error)
> [vendite.trgfn_contratti_guard_transizione_stato](/dbzero/vendite/funzioni/trgfn_contratti_guard_transizione_stato) — guard complementare (scatta dopo)
>
> Trigger correlati:
>
> [vendite.trgfn_doc_testata_lock_fuori_bozza](/dbzero/vendite/funzioni/trgfn_doc_testata_lock_fuori_bozza) — il lock di testata: fuori bozza la versione congelata non si cambia

La trigger function **`vendite.trgfn_contratti_freeze_listino_versione()`** fa tre cose quando un contratto si attiva (DRAFT→ATTIVO):

1. **Guard negoziato puro**: senza listino, il contratto deve avere almeno una riga AGGIUNTA con prezzo.
2. **Il listino ha i prezzi**: con un listino, deve esserci una versione in vigore dal primo giorno del contratto, o da oggi se è già cominciato.
3. **Prezzi bloccati**: solo se `listino_versione_bloccata`, scrive quella versione in `listino_versione_id`.

---

### 🎯 Scopo Principale

Un contratto segue il suo listino, e la versione di ogni prezzo si sceglie all'inizio del periodo addebitato. Sulla testata non serve. Fa eccezione il contratto a **prezzi bloccati**, che per tutta la durata legge una versione sola: qui la si fissa. Vedi la [guida dei contratti §4.2](/guide/gestione-contratti#42-il-contratto-segue-il-listino-salvo-i-prezzi-bloccati).

---

### Logica

Attiva solo sul passaggio dallo stato iniziale allo stato di emissione, che il vocabolario marca (`iniziale` della partenza, `emissione` della destinazione, in `config.stati_doc_contratti`; oggi DRAFT→ATTIVO). Su qualsiasi altro passaggio ritorna senza effetti.

| Scenario | Condizione | Comportamento |
| --- | --- | --- |
| **Negoziato puro** | `listino_id IS NULL` | Verifica presenza almeno una riga AGGIUNTA con `prezzo_unitario IS NOT NULL` e `attivo = TRUE`. Se assente: raise `E_CONTRATTO_NEGOZIATO_PURO_SENZA_RIGHE`. |
| **Segue il listino** | `listino_versione_bloccata` falso | Controlla che ci sia una versione; `listino_versione_id` resta NULL. |
| **Prezzi bloccati, senza versione** | `listino_versione_bloccata` vero, `listino_versione_id IS NULL` | Scrive la versione in vigore alla più tarda fra oggi e `valido_dal`. |
| **Prezzi bloccati, versione già scritta** | dall'offerta firmata | La tiene, anche se è finita. |

Il controllo è [`script.fn_check_listino_congelabile`](/dbzero/script/funzioni/fn_check_listino_congelabile), lo stesso che spegne «Attiva»; la versione la sceglie [`vendite.fn_listino_versione_operativa`](/dbzero/vendite/funzioni/fn_listino_versione_operativa).

---

### Applicazione

Trigger creato dalla migration `20260515-13`:

* **`trg_contratti_a10_freeze_listino_versione_upd`** su `vendite.contratti`
* Timing: **BEFORE UPDATE OF `stato_doc_contratto_id`**
* Fase: **_a10_**
* Scope: **FOR EACH ROW**

Ordine lessicografico: `freeze` < `guard_transizione_stato` → questo trigger scatta **prima** del guard di transizione stato. Se raise, il guard non esegue.

---

### Codici errore sollevati

* **`E_CONTRATTO_NEGOZIATO_PURO_SENZA_RIGHE`** (id 451) — HTTP `422`.
* **`E_CONTRATTO_ATTIVAZIONE_SENZA_VERSIONE_LISTINO`** (id 1201) — HTTP `409`: il listino non ha una versione in vigore alla data.

---

### Relazione con altri trigger

| Trigger | Ordine | Cosa fa |
| --- | --- | --- |
| `a01_versione_solo_se_bloccata` | prima (`a01`) | Toglie la versione a un contratto che non ha i prezzi bloccati |
| **Questo trigger** (`freeze_listino_versione`) | 1° (lex.) | Guard negoziato puro, listino coi prezzi, versione a prezzi bloccati |
| `guard_transizione_stato` | 2° (lex.) | Valida matrice transizioni + check componenti PENDING |
| `a05_lock_fuori_bozza` (BB di testata) | prima (`a05`) | Fuori bozza blocca listino, prezzi bloccati, versione e variazioni (dal 2026-10-10; ha ritirato `lock_post_attivazione`) |

<!-- rev-2026-09-28-liste-righe -->
### 🔄 rev 2026-09-28 — brief-db-liste-righe-documento

La versione del listino in vigore non è più scelta qui: la dice [vendite.fn_listino_versione_in_vigore](/dbzero/vendite/funzioni/fn_listino_versione_in_vigore) (`20260928-38`). Per ogni data la versione in vigore è **al più una**, per costruzione (nessuna sovrapposizione fra le versioni attivate), quindi «la prima» e «tutte le valide» sono la stessa cosa. Stesso esito, provato sui dati di dev.

---

{% include-markdown "signature-core.md" %}

---
