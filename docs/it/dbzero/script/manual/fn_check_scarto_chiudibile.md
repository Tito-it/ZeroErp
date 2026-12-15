## 📘 Documentazione Concettuale – Funzione `script.fn_check_scarto_chiudibile`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — la riga e le colonne dell'esito dello scarto
> * [pagamenti.vendite_contabili_stati](/dbzero/pagamenti/tabelle/vendite_contabili_stati) — `is_registrata`, la distinta registrata
> * [pagamenti.vendite_contabili_righe_stati](/dbzero/pagamenti/tabelle/vendite_contabili_righe_stati) — come si riconosce una scartata dal catalogo
> * [config.azioni_riga](/dbzero/config/tabelle/azioni_riga) — il registro, voce `CHIUDI_SCARTO_RIGA_CONTABILE`
>
> Approfondimento viste:
>
> * [pagamenti.vw_vendite_contabili_righe_azioni](/dbzero/pagamenti/views/vw_vendite_contabili_righe_azioni) — il primo motivo, riga per riga
> * [pagamenti.vw_incassi_da_risolvere](/dbzero/pagamenti/views/vw_incassi_da_risolvere) — l'elenco ne porta il motivo
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_chiudi_scartata](/dbzero/pagamenti/funzioni/fn_chiudi_scartata) — il verbo che ne solleva il primo motivo
> * [pagamenti.trgfn_vendite_contabili_righe_guard_colonne_verbo](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_colonne_verbo) — il guard che la legge prima di lasciar scrivere l'esito
> * [script.fn_check_riga_ripensabile](/dbzero/script/funzioni/fn_check_riga_ripensabile) — l'altra azione sulla riga registrata
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — «La scartata si chiude, e il denaro da attribuire si risolve»
> * [Linee guida SQL](/linee-guida-sql) — le azioni per riga (§12.5)

---

### 🎯 Scopo Principale

Dice se lo **scarto** di una riga contabile si può chiudere, cioè dire com'è finito il denaro che
non era nostro (restituito o spiegato): `[]` se sì, altrimenti il motivo. È la regola scritta in
un posto solo: la leggono il verbo
[fn_chiudi_scartata](/dbzero/pagamenti/funzioni/fn_chiudi_scartata), che ne solleva il primo
motivo, il guard delle colonne, che lascia scrivere l'esito solo dove la check risponde `[]`, la
superficie [vw_vendite_contabili_righe_azioni](/dbzero/pagamenti/views/vw_vendite_contabili_righe_azioni)
e l'elenco [vw_incassi_da_risolvere](/dbzero/pagamenti/views/vw_incassi_da_risolvere).

---

### Che cosa si chiude

Lo scarto di una riga attiva, sotto una distinta registrata, **scartata** (dal catalogo: stato
lavorato, senza movimento e senza stato alla registrazione), senza esito e non ripensata.

---

### I motivi, nell'ordine in cui li nomina

L'ordine è il contratto: il verbo solleva il primo. Il codice è sempre
`E_RIGA_CONTABILE_SCARTO_NON_CHIUDIBILE`; i `valori` sono l'id della riga e la frase del motivo.

| `reason` | Quando | Frase |
| --- | --- | --- |
| `DISTINTA_NON_REGISTRATA` | la distinta non è registrata | la distinta non è registrata, e la riga si lavora lì |
| `NON_ATTIVA` | la riga è stata eliminata | la riga è stata eliminata |
| `NON_SCARTATA` | lo stato non è uno scarto | la riga non è scartata |
| `GIA_CHIUSA` | lo scarto ha già il suo esito | lo scarto è già stato chiuso |
| `RIPENSATA` | una riga nuova la nomina in `ripensa_riga_id` | la riga è stata ripensata |

Le `reason_key` sono `pagamenti.righe.chiudi_scarto_reason.<reason in minuscolo>`: un debito
verso il frontend, perché senza la voce nei locales il pulsante spento ha il tooltip vuoto.

---

### ⚠️ Una riga che non si legge

Una riga inesistente o invisibile risponde `[]`: decide il chiamante. Il verbo ha già preso la
riga sotto lucchetto e giudicato il perimetro, il guard parte dalla riga che si scrive, e le due
viste da righe che chi legge vede, con la distinta in `JOIN`.

Nel guard la check legge la riga **com'era**: in un trigger `BEFORE` la riga nuova non è ancora
scritta.

---

### Il pattern `fn_check_*`

`STABLE`, `SECURITY INVOKER`, nessuna scrittura. Ritorna `[]` se l'azione è ammessa, altrimenti
un array con un motivo `{codice, reason, reason_key, dettaglio, valori}`. Il `dettaglio` porta
`contabile_riga_id` e `stato_riga` (e `esito_scarto` per `GIA_CHIUSA`). Una chiamata con l'id
nullo è `E_SCRIPT_CHIAMATA_NON_VALIDA`.

---

### Test

* `db/pgtap/pagamenti/test-ripensamento-righe-v1.sql` — la chiusura, i rifiuti (di nuovo, su una
  riga che non è scartata) e la superficie che ne mostra il primo motivo, riga per riga.
* `db/pgtap/pagamenti/test-registrazione-presidi-v1.sql` — il guard delle colonne rifiuta
  l'esito su una riga che non è scartata.
* `db/pgtap/config/test-azioni-riga-registro-v1.sql` — la superficie dipende dalla check, il
  verbo la chiama.

---

### Note di migrazione

* 2026-12-14 — nasce con la revisione pagamenti, giro 2b (D-G2b-1 (a)): la regola usciva dalla
  `CASE` scritta a mano nel verbo, dal predicato del guard delle colonne e dal filtro dell'elenco.

---

{% include-markdown "signature-core.md" %}
