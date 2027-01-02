## 📘 Documentazione Concettuale – Funzione `vendite.fn_get_scope_fatture_lotto`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti_fatture](/dbzero/vendite/tabelle/fatturazione_lotti_fatture) — le fatture del lotto
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — i cinque elementi della chiave
>
> Approfondimento funzioni:
>
> * [vendite.fn_genera_fondi_fattura_lotto](/dbzero/vendite/funzioni/fn_genera_fondi_fattura_lotto) — ne prende le **chiavi distinte**
> * [vendite.fn_applica_fondi_lotto](/dbzero/vendite/funzioni/fn_applica_fondi_lotto) — ne prende le **fatture**
> * [vendite.fn_genera_fondi_fattura_source](/dbzero/vendite/funzioni/fn_genera_fondi_fattura_source) — filtra le fatture con la stessa chiave

---

### 🎯 Scopo Principale

Dice quali fatture ha un lotto, e con che chiave i giri le lavorano: una riga per fattura, ordinata per id, con conto,
utility, tipo di documento, emittente e valuta.

---

### ⭐ È la definizione unica dello scope del lotto

Serve a validare i campi, a generare i fondi e ad applicarli. Una regola di dominio con più lettori non sta fuori dal
database, e non si riscrive in ognuno.

---

### ⛔ La utility è quella della fattura, e non è un dettaglio

Non si ricava dal lotto né dal conto. Chi genera i fondi filtra sulla utility **della fattura**: passargliene un'altra
non darebbe un errore né una riga di log, ma nessun fondo. È la forma peggiore di difetto: il task risulta eseguito, il
lotto lavorato, e la fattura esce senza il fondo che le spettava.

Per la stessa ragione la colonna si legge nuda. Riempire un vuoto con la utility del conto renderebbe inutile il
controllo che dovrebbe accorgersene.

---

### ⚠️ Perché una funzione di lettura può sollevare

Due casi, e in entrambi restituire zero righe direbbe una cosa falsa:

* **il lotto non esiste**, o chi chiede non lo vede. «Vuoto» e «inesistente» sono risposte diverse: la prima è
  legittima, la seconda è un errore del chiamante;
* **lo scope è incompleto**. Basta una fattura senza utility o senza tipo di documento, e il giro si **ferma**. È
  deliberato: una fattura emessa senza il fondo che le spettava non se ne accorge nessuno, un task rosso sì. Il contesto
  dell'errore porta gli id delle fatture colpevoli.

Utility e tipo di documento sono i due elementi della chiave che sulla fattura possono mancare. Conto, emittente e
valuta sono obbligatori. Il controllo nomina anche la valuta, ma per quella non può scattare.

---

### ⚠️ Il perimetro è quello di chi chiama

La funzione legge sotto la row security di chi chiama: delle fatture del lotto restituisce la sola parte visibile. È
corretto, perché è quella che il chiamante può lavorare.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — lotto non indicato o non positivo.
* `E_LOTTO_NON_TROVATO` — il lotto non esiste o è fuori dal perimetro.
* `E_PIPELINE_SCOPE_INCOMPLETE` — almeno una fattura senza un elemento della chiave.

---

### Test

* `db/pgtap/vendite/test-fondi-fattura-lotto.sql` — lo scope dentro la generazione e l'applicazione dei fondi.

---

### Note di migrazione

* 2026-08-15 — prende il posto della lettura che viveva nel backend, e che ricavava la utility dal lotto o dal conto: una
  fattura senza utility passava a vuoto, oggi ferma il giro (brief-db-fondo-fattura-ricalcolo-e-governo §8.3).

---

{% include-markdown "signature-core.md" %}
