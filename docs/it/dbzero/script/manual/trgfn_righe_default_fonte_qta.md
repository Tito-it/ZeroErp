## 📘 Documentazione Concettuale – Trigger function `script.trgfn_righe_default_fonte_qta`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.erogazioni_fonti](/dbzero/config/tabelle/erogazioni_fonti) — il vocabolario delle combinazioni erogazione × fonte, con la fonte di default di ogni erogazione
> * [vendite.contratti_righe](/dbzero/vendite/tabelle/contratti_righe) — una delle due tabelle su cui è montata
> * [vendite.offerte_commerciali_eccezioni](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni) — l'altra
>
> Approfondimento funzioni:
>
> * [script.trgfn_righe_default_erogazione_da_articolo](/dbzero/script/funzioni/trgfn_righe_default_erogazione_da_articolo) — gira prima: la riga eredita dall'articolo erogazione e fonte
> * [script.trgfn_righe_guard_erogazione_perimetro](/dbzero/script/funzioni/trgfn_righe_guard_erogazione_perimetro) — gira dopo: rifiuta la combinazione che l'articolo non ammette
> * [script.trgfn_righe_guard_erogazione_obbligatoria](/dbzero/script/funzioni/trgfn_righe_guard_erogazione_obbligatoria) — rifiuta la riga che si fattura senza erogazione
>
> Guide:
>
> * [Gestione offerte commerciali](/guide/gestione-offerte-commerciali) — i parametri di fornitura dell'eccezione
> * [Gestione contratti](/guide/gestione-contratti) — la fonte della quantità sulla riga del contratto

---

### 🎯 Scopo Principale

Riempie la fonte della quantità di una riga di contratto o di offerta con la fonte di default della sua erogazione, letta dal vocabolario. È l'ultima rete dei default: non giudica e non rifiuta.

La fonte (`fonte_quantita_attesa`) dice da dove arriva la quantità che si fattura: dalla riga
(fissa) o da valle (letture, timesheet, inserimento manuale a ogni periodo).

---

### Prima l'articolo, poi il vocabolario

Sulle due tabelle la fonte la sceglie per prima
[`trgfn_righe_default_erogazione_da_articolo`](/dbzero/script/funzioni/trgfn_righe_default_erogazione_da_articolo),
che conosce le combinazioni ammesse dall'**articolo**. Questo trigger viene dopo (l'ordine lo
dà il nome, nella stessa fascia) e interviene solo su ciò che è rimasto:

* **la fonte è vuota**: prende la fonte di default dell'erogazione della riga, la riga di
  `config.erogazioni_fonti` marcata come default;
* **un aggiornamento cambia l'erogazione** e la fonte che la riga porta non forma con lei una
  combinazione del vocabolario: la fonte torna al default della nuova erogazione. Una
  combinazione che sta nel vocabolario non si tocca.

La matrice non è scritta nel corpo: è un dato, e la sede è una sola. Chi aggiunge
un'erogazione o una fonte cambia il vocabolario, non il trigger.

---

### ⚠️ Senza erogazione la fonte resta vuota

Se la riga non ha erogazione non c'è un default da prendere, e la fonte resta vuota. La riga
non passa comunque: su una riga che si fattura l'erogazione è obbligatoria, e la rifiuta
[`trgfn_righe_guard_erogazione_obbligatoria`](/dbzero/script/funzioni/trgfn_righe_guard_erogazione_obbligatoria).
Le colonne dell'erogazione e della fonte ammettono il vuoto perché l'esclusione non le porta;
l'obbligo sulle altre righe lo tengono i guard e, come rete, i vincoli di tabella.

---

### Non giudica: corregge solo ciò che nessuno ha scelto

Il trigger normalizza, non rifiuta. Una combinazione che l'articolo non ammette, scelta
dall'operatore o portata qui dal default del vocabolario, la rifiuta
[`trgfn_righe_guard_erogazione_perimetro`](/dbzero/script/funzioni/trgfn_righe_guard_erogazione_perimetro),
che gira dopo e dice quale campo correggere. Dietro di lui resta la chiave esterna della
coppia erogazione-fonte sul vocabolario.

Un aggiornamento che cambia **solo la fonte** verso una combinazione sbagliata non viene
corretto: chi sceglie una fonte riceve un errore, non una correzione silenziosa.

---

### Montaggio

Una funzione sola per le due tabelle gemelle, `BEFORE INSERT OR UPDATE OF tipo_erogazione,
fonte_quantita_attesa`, per riga, solo quando la riga non è un'esclusione. Le basta che la
riga abbia le due colonne: non nomina nessuna tabella.

---

### Test

* `db/pgtap/vendite/test-erogazioni-vocabolario-v1.sql` — ogni erogazione ha una sola fonte
  di default, e il trigger legge il vocabolario invece di ricopiare la matrice.
* `db/pgtap/vendite/test-contratti-righe-coerenza-fonte-erogazione.sql` — le combinazioni fuori
  vocabolario rifiutate, la fonte vuota riempita in inserimento (dall'articolo, quando lo
  ammette).
* `db/pgtap/vendite/offerte_commerciali/test_offerte_eccezioni_qta_from_operativa.sql` — il
  default della fonte sulle eccezioni di offerta.

---

### Note di migrazione

* 2026-10-07 — la matrice, scritta nel corpo e ripetuta in due vincoli di tabella, diventa il
  vocabolario `config.erogazioni_fonti`; i vincoli si ritirano e resta la chiave esterna.
* 2026-10-07 — senza erogazione la fonte resta vuota: prima diventava fissa.
* Generalizza `vendite.trgfn_contratti_righe_default_fonte_qta`, che non esiste più.

---

{% include-markdown "signature-core.md" %}
