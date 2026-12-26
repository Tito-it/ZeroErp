## 📘 Documentazione Concettuale – Funzione `script.fn_motivo_fatture_legami_fermano`

> **Ultimo aggiornamento**: 25 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.tipi_legami_fattura](/dbzero/vendite/tabelle/tipi_legami_fattura) — il vocabolario: chi disfa ogni tipo di legame
>
> Approfondimento funzioni:
>
> * [vendite.fn_fatture_legami](/dbzero/vendite/funzioni/fn_fatture_legami) — i legami che questa funzione legge
> * [script.fn_check_fatture_legami_fermano_pulizia](/dbzero/script/funzioni/fn_check_fatture_legami_fermano_pulizia) — la chiama con la regola della pulizia
> * [script.fn_check_fatture_recuperabili](/dbzero/script/funzioni/fn_check_fatture_recuperabili) — la chiama con la regola del recupero
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione)

---

### 🎯 Scopo Principale

Compone il motivo «questa fattura ha legami che fermano» (`E_FATTURE_LEGAMI_FERMANO`). È la sede unica di quel
motivo: le due check che lo usano, quella della pulizia ordinaria e quella del recupero, lo chiedono qui e
ricevono la stessa forma.

---

### Due regole, un motivo

Chi chiama dice quale regola vale.

* **`PULIZIA`** — ferma ciò che un verbo d'uscita ordinario non toglie.
* **`RECUPERO`** — ferma ciò che nemmeno la procedura di recupero scioglie. È un elenco più corto: il numero, il
  PDF e il tentativo SDI da inviare qui non fermano.

Chi ferma, per ogni regola, lo dice il vocabolario dei legami. Un tipo di legame nuovo ha il suo posto nel motivo
con la sola riga nel vocabolario.

Chi chiama può escludere dei tipi, quando per quelli ha già un motivo più preciso, e passa la chiave di traduzione
con cui vuole che il motivo esca. Può anche passare le fatture del gruppo che non cancella: i loro legami non
fermano, ma restano nel gruppo.

---

### Che cosa restituisce

Niente, se nessun legame ferma. Altrimenti un motivo solo, con quante fatture sono fermate, l'elenco dei tipi di
legame nella frase, e in `legami` un elemento per tipo: quanti sono, su quante fatture, e come si disfa secondo il
vocabolario.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — regola diversa dalle due previste, o chiave di traduzione assente.
* `E_FATTURE_LEGAMI_FERMANO` non lo solleva: è il codice del motivo che compone.

---

### Test

* `vendite/test-tipi-legami-fattura-v1.sql` — il motivo con la regola della pulizia: forma, elenco dei legami,
  frase.
* `vendite/test-recupero-fatture-domanda-v1.sql` — il motivo con la regola del recupero, e il rifiuto di una regola
  sconosciuta.

---

### Note di migrazione

* 2026-12-23 — nasce quando il motivo serve a una seconda check: la composizione, prima scritta dentro la check
  della pulizia, viene qui, e quella la chiama.
* 2026-12-25 — il parametro delle fatture che chi chiama non cancella.

---

{% include-markdown "signature-core.md" %}
