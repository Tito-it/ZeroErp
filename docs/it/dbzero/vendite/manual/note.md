## 📘 Documentazione Concettuale – Tabella `vendite.note` (partizionata)

> 👀 **Vedi anche**
>
• [vendite.fatture](/dbzero/vendite/tabelle/fatture)   
> • [vendite.ordini](/dbzero/vendite/tabelle/ordini)   
> • [vendite.preventivi](/dbzero/vendite/tabelle/preventivi)   
> • [vendite.contratti](/dbzero/vendite/tabelle/contratti)    
> • [vendite.ddt](/dbzero/vendite/tabelle/ddt)    

---
### 🎯 Scopo Principale
`vendite.note` gestisce **note testuali** ancorabili sia alla **testata** del documento sia alla **riga**, con controllo di posizionamento e ordinamento di rendering. È una tabella **partizionata per `target_tipo`** per garantire prestazioni e manutenzione più semplici, con **FK forti** verso le rispettive testate/righe nelle singole partizioni.

---

### Il tipo della nota (`target_tipo`)

> Ultima revisione: 2026-12-08 (la partizione del reso).

`target_tipo` nomina la cosa a cui la nota è ancorata col **codice di `config.tipi_entita`**, che per un
documento è il `codice_interno` della sua sorgente. È `varchar(50)` e ha la **FK** `fk_vendite_note_target_tipo` verso
`config.tipi_entita(codice)`: non c'è più un CHECK con l'elenco. Ogni valore ha la sua partizione; un codice
senza partizione è rifiutato dal routing.

| Partizione | `target_tipo` | Fino al 2026-10-25 |
| --- | --- | --- |
| `vendite.note_preventivo` | `PREVENTIVO` | uguale |
| `vendite.note_contratto` | `CONTRATTO` | uguale |
| `vendite.note_fatture` | `FATTURA` | uguale |
| `vendite.note_ordini` | `ORDINE_VENDITA` | `ORDINE` |
| `vendite.note_ddt` | `DDT_VENDITA` | `DDT` |
| `vendite.note_attivita_fatturabili` | `ATTIVITA` | `ATTIVITAFT` |
| `vendite.note_offerte_commerciali` | `OFFERTA_COMMERCIALE` | `OFFERTA` |
| `vendite.note_resi` | `RESO_VENDITA` | non c'era (dal 2026-12-08) |

Un tipo nuovo di nota è una riga di `tipi_entita.csv` più la sua partizione.

---

### Struttura (padre)

* **Partizionamento**: `PARTITION BY LIST (target_tipo)`.
* **PK composita**: `(target_tipo, id)` → necessaria per le partizioni (l’`id` non è univoco globalmente).
* **Ancora** (ultima revisione: 2026-12-10): `anchor_tipo ∈ {DOCUMENTO, RIGA, KIT}`. `KIT` è la testa di un kit in fattura, che non ha una riga sua: la ammettono solo `note_fatture`, con la chiave del kit in `target_kit_key` (la `kit_key` di [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe)), e `note_attivita_fatturabili`, senza chiave. `target_kit_key` è vuota su ogni altra nota (`chk_note_kit_key`).
* **Posizione**: `posizione ∈ {HEADER, FOOTER, SEZIONE, BEFORE, AFTER}` (le ammissibilità effettive sono raffinate nelle partizioni).
* **Ordinamento**: `seq ≥ 0` (default 10) per controllare l’ordine di resa all’interno della stessa area di ancoraggio/posizione.
* **Contenuti**: `testo` (plain) e/o `testo_md` (Markdown); `stile` per resa (es. NORMALE, AVVISO…).
* **Localizzazione**: `lingua` (char(5), es. `it-IT`).
* **Stampa**: `in_stampa` (default `true`) dice se la nota esce nella stampa del documento; a video una nota si vede sempre. Il cliente legge solo le note con `in_stampa = true`: una nota interna resta all'operatore. Fino al 2026-12-08 i flag erano due, `visibile` e `solo_stampa`.
* **Meta**: JSONB estendibile.

Indici globali utili:

* `ix_note_render_order(target_tipo, target_id, anchor_tipo, posizione, seq)`
* `ix_vendite_note_by_riga(… WHERE target_riga_id IS NOT NULL)`

---

### Dove va la nota sulla carta

> Ultima revisione: 2026-12-10

Le note con `in_stampa = true` si stampano tutte, di testata, di riga e di kit. Le legge
[vendite.fn_note_da_stampare](/dbzero/vendite/funzioni/fn_note_da_stampare),
e per ogni posizione nell'ordine in cui vanno; il builder le passa al modello.

| `anchor_tipo` | `posizione` | Sulla carta |
| --- | --- | --- |
| `DOCUMENTO` | `HEADER` | in testa: dopo le parti, prima delle righe |
| `DOCUMENTO` | `SEZIONE` | nel corpo: dopo le righe, prima dei totali |
| `DOCUMENTO` | `FOOTER` | in fondo al documento |
| `RIGA` | `BEFORE` | sopra la riga |
| `RIGA` | `AFTER` | sotto la riga |
| `KIT` | `BEFORE`, `AFTER` | sopra e sotto la testa del kit; su ognuna, se la testa si ripete |

Dentro la stessa posizione l'ordine è `seq`. Esce `testo` se c'è, altrimenti
`testo_md`, trasformato in HTML. Lo stile diventa la classe CSS della nota. La
lingua non filtra.

---

### Partizioni e regole

Ogni partizione applica **FK** coerenti con il dominio e un **CHECK combinato** che allinea `anchor_tipo`/`posizione`/`target_riga_id`:

1. **`vendite.note_contratto`** – `FOR VALUES IN ('CONTRATTO')`

   * FK: `target_id → vendite.contratti(id)`, `target_riga_id → vendite.contratti_righe(id)`.
   * CHECK: se `anchor_tipo='DOCUMENTO'` → `target_riga_id IS NULL` e `posizione ∈ {HEADER, FOOTER, SEZIONE}`; se `anchor_tipo='RIGA'` → `target_riga_id IS NOT NULL` e `posizione ∈ {BEFORE, AFTER}`.
   * Trigger: `trg_note_contratto_ins_upd_contnote_validate()`.

2. **`vendite.note_ddt`** – `FOR VALUES IN ('DDT_VENDITA')`

   * FK: `target_id → vendite.ddt(id)`, `target_riga_id → vendite.ddt_righe(id)`.
   * CHECK analogo a `CONTRATTO`.
   * Indice dedicato `ix_ddt_note_render`.

3. **`vendite.note_fatture`** – `FOR VALUES IN ('FATTURA')`

   * FK: `target_id → vendite.fatture(id)`, `target_riga_id → vendite.fatture_righe(id)`.
   * CHECK analogo a `CONTRATTO`, più `anchor_tipo='KIT'` → `target_riga_id IS NULL`, `target_kit_key IS NOT NULL` e `posizione ∈ {BEFORE, AFTER}`.
   * Le note di riga e di kit le scrive solo la generazione ([vendite.trgfn_note_fatture_guard_riga_dalla_generazione](/dbzero/vendite/funzioni/trgfn_note_fatture_guard_riga_dalla_generazione)): `target_kit_key` non ha una FK, perché `kit_key` non è unica sulle righe, e che sia di quella fattura lo verifica il guard.
   * Indice dedicato `ix_fatture_note_render`.

4. **`vendite.note_ordini`** – `FOR VALUES IN ('ORDINE_VENDITA')`

   * FK: `target_id → vendite.ordini(id)`, `target_riga_id → vendite.ordini_righe(id)`.
   * CHECK analogo a `CONTRATTO`.
   * Indice dedicato `ix_ordini_note_render`.

5. **`vendite.note_preventivo`** – `FOR VALUES IN ('PREVENTIVO')`

   * FK: `target_id → vendite.preventivi(id)`, `target_riga_id → vendite.preventivi_righe(id)`.
   * CHECK analogo a `CONTRATTO`.
   * Trigger: `trg_note_preventivo_ins_upd_prevnote_validate()`.

6. **`vendite.note_resi`** – `FOR VALUES IN ('RESO_VENDITA')`

   * FK: `target_id → vendite.resi(id)`, `target_riga_id → vendite.resi_righe(id)`.
   * CHECK analogo a `CONTRATTO`.
   * Indice dedicato `ix_resi_note_render`.
   * Le legge e le scrive solo l'operatore, nel perimetro dell'emittente del reso: il cliente non legge le note del reso.

7. **`vendite.note_attivita_fatturabili`** – `FOR VALUES IN ('ATTIVITA')`

   * La tappa fra il documento e la fattura: le scrive l'emissione, la riga di fattura le riceve quando l'attività ci si lega.
   * CHECK: `anchor_tipo='RIGA'` con `target_riga_id`, oppure `anchor_tipo='KIT'` senza riga e senza chiave: sono le note della riga del kit di cui l'attività è un pezzo.

> **Perché partizionare?**
>
query/cleanup **target-specifiche** (es. rebuild di tutte le note fatture) sono più veloci;
> si possono impostare policy di **retention** e **permessi** differenti per dominio;
> manutenzione più semplice (vacuum, reindex, backup parziali).

---

### Esempi d’uso

* **Nota di piede FATTURA** (documento): `anchor_tipo='DOCUMENTO'`, `posizione='FOOTER'`, `target_riga_id=NULL`, `seq=10`.
* **Nota “prima della riga” ORDINE_VENDITA**: `anchor_tipo='RIGA'`, `posizione='BEFORE'`, `target_riga_id=<id_riga>`, `seq=5`.
* **Condizioni generali** su **HEADER PREVENTIVO** in `testo_md`.

---

### Migliorie / anomalie riscontrate


1. **Indici addizionali**
   Selezione frequente per **testata**: aggiungi indice dedicato `(target_tipo, target_id)` (senza altre colonne) per lookup rapidi.

2. **Policy di update**
   Se le note devono essere **immutabili** dopo emissione/numerazione (es. su FATTURA), valuta un trigger *fail‑fast* condizionato allo stato documento.

---

### Ruolo nel sistema

`vendite.note` fornisce un **layer di annotazioni** uniforme e riusabile per tutto il dominio vendite. Il partizionamento per `target_tipo` consente crescita ordinata, performance prevedibili e governance per dominio, mantenendo al contempo un’unica API di scrittura/lettura.
