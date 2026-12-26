## 📘 Documentazione Concettuale – Trigger function `script.trgfn_righe_guard_erogazione_perimetro`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti_righe](/dbzero/vendite/tabelle/contratti_righe) — una delle due tabelle su cui è montato
> * [vendite.offerte_commerciali_eccezioni](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni) — l'altra
> * [config.erogazioni_fonti](/dbzero/config/tabelle/erogazioni_fonti) — il vocabolario, la rete della chiave esterna dietro il guard
>
> Approfondimento funzioni:
>
> * [script.fn_check_riga_erogazione](/dbzero/script/funzioni/fn_check_riga_erogazione) — la regola: i motivi e il loro campo
> * [script.fn_raise_primo_motivo_se_presente](/dbzero/script/funzioni/fn_raise_primo_motivo_se_presente) — solleva il primo motivo
> * [script.trgfn_righe_default_erogazione_da_articolo](/dbzero/script/funzioni/trgfn_righe_default_erogazione_da_articolo) — gira prima: l'eredità dall'articolo
> * [script.trgfn_righe_default_fonte_qta](/dbzero/script/funzioni/trgfn_righe_default_fonte_qta) — gira prima: la fonte di default del vocabolario
>
> Guide:
>
> * [Gestione offerte commerciali](/guide/gestione-offerte-commerciali) — i parametri di fornitura dell'eccezione

---

### 🎯 Scopo Principale

Rifiuta una riga di contratto o di offerta fuori dal perimetro dell'articolo: un articolo che l'utility del documento non prevede, o una coppia erogazione-fonte che l'articolo non ammette.

La regola non sta qui: il guard solleva il primo motivo di
[`fn_check_riga_erogazione`](/dbzero/script/funzioni/fn_check_riga_erogazione), col campo che
il motivo indica, così l'operatore sa se correggere l'articolo, l'erogazione o la fonte.

---

### Giudica la riga già completata

Il guard viene dopo i due default (l'eredità dall'articolo e la fonte del vocabolario): giudica
ciò che la riga porterà davvero, non ciò che l'operatore ha scritto. L'ordine lo dà il nome,
nella stessa fascia `_a10_`.

* In **inserimento** giudica ogni riga che non è un'esclusione.
* In **aggiornamento** giudica solo quando cambiano l'articolo, l'erogazione o la fonte: una
  riga già scritta non si rigiudica perché un altro dato è cambiato, nemmeno se nel frattempo è
  cambiato il perimetro dell'articolo.

Dietro il guard resta la chiave esterna della coppia erogazione-fonte sul vocabolario: il
guard parla prima e dice il campo.

---

### Montaggio

Una funzione sola per le due tabelle gemelle. Gli argomenti del trigger sono il documento, col
codice della sorgente (`CONTRATTO`, `OFFERTA_COMMERCIALE`), e la colonna della riga che punta
la testata.

---

### ⚠️ Che cosa oggi non copre

* **Il commento dell'oggetto** dà ancora `OFFERTA` come documento del montaggio, e corregge il
  nome solo in coda: i montaggi passano `OFFERTA_COMMERCIALE`, e la check rifiuta l'altro.

---

### Codici errore

* `E_RIGA_TIPOLOGIA_FUORI_UTILITY` — campo `articolo_id`.
* `E_RIGA_EROGAZIONE_FUORI_PERIMETRO` — campo `fonte_quantita_attesa` o `tipo_erogazione`.

Quando li solleva lo dice la pagina della check.

---

### Test

* `db/pgtap/vendite/test-righe-erogazione-da-articolo-v1.sql` — il perimetro e i suoi campi.
* `db/pgtap/vendite/test-contratti-righe-coerenza-fonte-erogazione.sql` — le combinazioni fuori
  vocabolario, rifiutate dal perimetro.
* `db/pgtap/vendite/test-righe-canone-periodicita-obbligatoria-v1.sql` — l'ordine: il perimetro
  parla prima dell'obbligo della periodicità.
* `db/pgtap/script/test-rubinetto-primo-motivo-v1.sql` — il guard nasce sul rubinetto del primo
  motivo.

---

### Note di migrazione

* 2026-10-07 — nasce col perimetro dell'articolo.
* 2026-10-19 — il documento si passa col codice della sorgente: l'offerta è
  `OFFERTA_COMMERCIALE` (prima `OFFERTA`).

---

{% include-markdown "signature-core.md" %}
