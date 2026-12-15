## 📘 Documentazione Concettuale – Funzione `script.fn_check_riga_contabile_lavorabile`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — la riga di cui si chiede se si lavora
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — la distinta, con origine e stato
> * [pagamenti.vendite_contabili_stati](/dbzero/pagamenti/tabelle/vendite_contabili_stati) — `righe_lavorabili` e `is_registrata`
> * [config.azioni_riga](/dbzero/config/tabelle/azioni_riga) — il registro, voci `ABBINA_RIGA_CONTABILE`, `CAMBIA_STATO_RIGA_CONTABILE`
>
> Approfondimento viste:
>
> * [pagamenti.vw_vendite_contabili_righe_azioni](/dbzero/pagamenti/views/vw_vendite_contabili_righe_azioni) — il primo motivo, riga per riga
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_abbina_riga_contabile](/dbzero/pagamenti/funzioni/fn_abbina_riga_contabile) — ne solleva il primo motivo
> * [pagamenti.fn_cambia_stato_riga_contabile](/dbzero/pagamenti/funzioni/fn_cambia_stato_riga_contabile) — ne solleva il primo motivo
> * [script.fn_check_riga_contabile_modificabile](/dbzero/script/funzioni/fn_check_riga_contabile_modificabile) — parte da questa, e aggiunge quando i fatti sono fermi
> * [script.fn_check_riga_contabile_eliminabile](/dbzero/script/funzioni/fn_check_riga_contabile_eliminabile) — la check dell'eliminazione
> * [script.fn_check_riga_ripensabile](/dbzero/script/funzioni/fn_check_riga_ripensabile) — il gesto che resta dopo la registrazione
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — il percorso della riga
> * [Linee guida SQL](/linee-guida-sql) — le azioni per riga (§12.5)

---

### 🎯 Scopo Principale

Dice se un operatore può **lavorare** una riga contabile, cioè abbinarla, sospenderla, scartarla o
riprenderla: `[]` se sì, altrimenti il motivo. La chiamano i due verbi delle decisioni, che ne
sollevano il primo motivo, e la superficie
[vw_vendite_contabili_righe_azioni](/dbzero/pagamenti/views/vw_vendite_contabili_righe_azioni),
che spegne i pulsanti con la stessa frase.

Non dice **quale** decisione: il passaggio di stato lo giudica la matrice. Correggere i fatti chiede
di più, e lo dice
[fn_check_riga_contabile_modificabile](/dbzero/script/funzioni/fn_check_riga_contabile_modificabile).

---

### I motivi, nell'ordine in cui li nomina

| `reason` | Codice | Quando |
| --- | --- | --- |
| `DISTINTA_REGISTRATA` | `E_RIGA_CONTABILE_DISTINTA_REGISTRATA` | la riga ha avuto il suo esito, e si ripensa |
| `DISTINTA_ANNULLATA` | `E_RIGA_CONTABILE_DISTINTA_ANNULLATA` | le righe si leggono soltanto |
| `NON_ATTIVA` | `E_RIGA_CONTABILE_NON_TROVATA` | la riga è stata eliminata |
| `DISTINTA_GENERATA` | `E_RIGA_CONTABILE_DISTINTA_GENERATA` | la distinta l'ha prodotta il sistema |

Le `reason_key` sono `pagamenti.righe.lavora_reason.<reason in minuscolo>`.

---

### ⭐ Le righe prodotte dal sistema non si lavorano a mano

La riga di un fondo fattura, di un rimborso o di una compensazione dice ciò che dice il suo atto:
cambiarla a mano li farebbe divergere. Si registra com'è e, se serve, si ripensa dopo. Le righe di
una distinta compilata a mano e quelle arrivate da un file si lavorano.

La regola sta in questa check e non in un guard della tabella, perché a scrivere quelle righe è il
sistema stesso, coi suoi verbi.

---

### ⚠️ Una riga che non si legge

Una riga inesistente o invisibile risponde `[]`: decide il chiamante. I verbi hanno già preso la riga
e giudicato il perimetro; la superficie parte dalle righe che chi legge vede.

---

### Il pattern `fn_check_*`

`STABLE`, `SECURITY INVOKER`, nessuna scrittura. Il motivo è
`{codice, reason, reason_key, dettaglio, valori}`; il `dettaglio` porta `contabile_riga_id`,
`contabile_id` e `origine`. Una chiamata con l'id nullo è `E_SCRIPT_CHIAMATA_NON_VALIDA`.

---

### Test

* `db/pgtap/pagamenti/test-righe-contabili-verbi-v1.sql` — i motivi, dai verbi e dalla
  superficie.
* `db/pgtap/config/test-azioni-riga-registro-v1.sql` — la superficie dipende dalla check,
  i verbi la chiamano.

---

### Note di migrazione

* 2026-12-15 — nasce con la revisione pagamenti, giro 3.

---

{% include-markdown "signature-core.md" %}
