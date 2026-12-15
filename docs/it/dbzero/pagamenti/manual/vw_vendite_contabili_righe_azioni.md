## 📘 Documentazione Concettuale – Vista `pagamenti.vw_vendite_contabili_righe_azioni`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — una riga della vista per ogni riga contabile
> * [config.azioni_riga](/dbzero/config/tabelle/azioni_riga) — il registro che la nomina superficie di `RIPENSA_RIGA_CONTABILE`, `CHIUDI_SCARTO_RIGA_CONTABILE` e delle azioni di lavorazione
>
> Approfondimento viste:
>
> * [pagamenti.vw_incassi_da_risolvere](/dbzero/pagamenti/views/vw_incassi_da_risolvere) — l'elenco degli incassi aperti, con i fatti della riga
>
> Approfondimento funzioni:
>
> * [script.fn_check_riga_ripensabile](/dbzero/script/funzioni/fn_check_riga_ripensabile) · [script.fn_check_scarto_chiudibile](/dbzero/script/funzioni/fn_check_scarto_chiudibile) · [script.fn_check_riga_contabile_lavorabile](/dbzero/script/funzioni/fn_check_riga_contabile_lavorabile) · [script.fn_check_riga_contabile_modificabile](/dbzero/script/funzioni/fn_check_riga_contabile_modificabile) — i motivi che la vista mostra
> * [pagamenti.fn_ripensa_righe](/dbzero/pagamenti/funzioni/fn_ripensa_righe) · [pagamenti.fn_chiudi_scartata](/dbzero/pagamenti/funzioni/fn_chiudi_scartata) · [pagamenti.fn_abbina_riga_contabile](/dbzero/pagamenti/funzioni/fn_abbina_riga_contabile) · [pagamenti.fn_cambia_stato_riga_contabile](/dbzero/pagamenti/funzioni/fn_cambia_stato_riga_contabile) · [pagamenti.fn_modifica_riga_contabile](/dbzero/pagamenti/funzioni/fn_modifica_riga_contabile) — i verbi che li sollevano
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — «La scartata si chiude, e il denaro da attribuire si risolve»

---

### 🎯 Scopo Principale

Dice, per ogni riga contabile, se «Ripensa», «Chiudi lo scarto» e i gesti che la lavorano (abbina,
cambia stato, correggi) sono spenti e perché. È la superficie delle azioni `RIPENSA_RIGA_CONTABILE`,
`CHIUDI_SCARTO_RIGA_CONTABILE`, `ABBINA_RIGA_CONTABILE`, `CAMBIA_STATO_RIGA_CONTABILE` e
`MODIFICA_RIGA_CONTABILE` nel registro `config.azioni_riga`.

---

### Quattro coppie di colonne

* `ripensamento_blocco_reason` e `ripensamento_blocco_reason_key`: il motivo per cui la riga non
  si ripensa, e la sua chiave di traduzione. Vuote, si può ripensare.
* `chiusura_scarto_blocco_reason` e `chiusura_scarto_blocco_reason_key`: lo stesso per la
  chiusura dello scarto.
* `lavorazione_blocco_reason` e `lavorazione_blocco_reason_key`: lo stesso per abbinare e
  cambiare stato, che fanno la stessa domanda. Quali passaggi di stato siano ammessi lo dice la
  matrice delle transizioni.
* `modifica_blocco_reason` e `modifica_blocco_reason_key`: lo stesso per correggere i fatti, che
  chiede di più. Sotto una distinta validata, o arrivata da un file, si decide ma non si corregge.

La vista porta solo le chiavi (`contabile_riga_id`, `contabile_id`): i fatti della riga stanno
nelle viste di dettaglio della distinta e nell'elenco degli incassi da risolvere.

⭐ Il motivo non si calcola qui: la vista chiama le stesse check che i verbi sollevano. Il
pulsante spento e l'errore del verbo dicono la stessa frase.

---

### ⚠️ Chi la vede

`security_invoker`: chi legge vede le righe del suo perimetro, e le check leggono coi suoi occhi.
La distinta sta in `JOIN`: la policy della riga la apre anche dall'emittente della fattura, quella
della distinta no. Chi vede la riga solo dalla fattura **non ha la riga** in questa vista, e non
ha gesti da proporre: le check gli avrebbero risposto vuoto, cioè «si propone», e il verbo
«distinta non trovata». Una riga assente vale «nessuna azione».

L'applicazione la legge soltanto; `PUBLIC` non ha niente.

---

### Test

* `db/pgtap/pagamenti/test-ripensamento-righe-v1.sql` — il primo motivo delle due check su una
  riga ripensata, una scartata chiusa, una riga di una distinta non registrata, uno storno e una
  scartata aperta, con la `reason_key`.
* `db/pgtap/pagamenti/test-righe-contabili-verbi-v1.sql` — il motivo della lavorazione e della correzione.
* `db/pgtap/config/test-azioni-riga-registro-v1.sql` — il registro: la vista, le colonne, le
  check e i verbi esistono, la vista dipende dalle check e i verbi le chiamano.
* `db/pgtap/pagamenti/test-porta-pagamenti-postura-v1.sql` — l'applicazione la legge soltanto,
  `PUBLIC` niente.

---

### Note di migrazione

* 2026-12-14 — nasce con la revisione pagamenti, giro 2b (D-G2b-1 (a)), con le due check.
* 2026-12-15 — revisione pagamenti, giro 3: arrivano le coppie della lavorazione e della correzione.

---

{% include-markdown "signature-core.md" %}
