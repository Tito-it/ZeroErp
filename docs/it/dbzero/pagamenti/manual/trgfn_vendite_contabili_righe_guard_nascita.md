## 📘 Documentazione Concettuale – Trigger function `pagamenti.trgfn_vendite_contabili_righe_guard_nascita`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — dove è montato
> * [pagamenti.vendite_contabili_righe_stati](/dbzero/pagamenti/tabelle/vendite_contabili_righe_stati) — `nascita_ammessa` e `lavorata`
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_crea_riga_contabile](/dbzero/pagamenti/funzioni/fn_crea_riga_contabile) — il verbo, che sceglie lo stato di nascita
> * [pagamenti.fn_ripensa_righe](/dbzero/pagamenti/funzioni/fn_ripensa_righe) — le righe che nascono già lavorate
> * [pagamenti.trgfn_vendite_contabili_righe_guard_movimento](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_movimento) — gli stati con movimento
> * [pagamenti.trgfn_vendite_contabili_guard_nascita](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_nascita) — il guard gemello, sulla distinta
> * [dbops.fn_pgtap_crea_riga_contabile](/dbzero/dbops/funzioni/fn_pgtap_crea_riga_contabile) — come un test ottiene una riga sospesa o scartata
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — il percorso della riga

---

### 🎯 Scopo Principale

Una riga contabile nasce solo negli stati che il catalogo ammette (`nascita_ammessa`):
`DA_ABBINARE`, la riga senza fattura, e `ABBINATA`, la riga che sa già a quale fattura appartiene.
Agli altri stati si arriva con una transizione o con la registrazione.

È un `BEFORE INSERT`.

---

### Le righe di un ripensamento

Nascono anche in uno stato già **lavorato**, come `SOSPESA` o `SCARTATA`: la decisione è presa nel
momento in cui nascono. Si riconoscono da `ruolo_ripensamento`, che scrive solo
[fn_ripensa_righe](/dbzero/pagamenti/funzioni/fn_ripensa_righe).

Uno stato con movimento lo rifiuta il guard del movimento, per qualunque riga.

---

### Codici errore

* `E_RIGA_CONTABILE_NASCITA_NON_AMMESSA` — tecnico: nessun gesto dell'operatore sceglie lo stato di
  nascita.

---

### Test

* `db/pgtap/pagamenti/test-righe-contabili-verbi-v1.sql` — la nascita in uno stato non
  ammesso si rifiuta, anche al proprietario.
* `db/pgtap/pagamenti/test-ripensamento-righe-v1.sql` — le destinazioni che nascono sospese o
  scartate.

---

### Note di migrazione

* 2026-12-15 — nasce con la revisione pagamenti, giro 3.

---

{% include-markdown "signature-core.md" %}
