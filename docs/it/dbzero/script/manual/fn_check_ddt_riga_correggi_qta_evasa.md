## 📘 Documentazione Concettuale – Funzione `script.fn_check_ddt_riga_correggi_qta_evasa`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt_righe](/dbzero/vendite/tabelle/ddt_righe) — la riga della bolla
> * [vendite.ordini_righe_fulfillment](/dbzero/vendite/tabelle/ordini_righe_fulfillment) — il legame di evasione con la riga d'ordine
> * [vendite.resi_righe_riconsegne](/dbzero/vendite/tabelle/resi_righe_riconsegne) — il ponte della ri-consegna di un reso
>
> Approfondimento viste:
>
> * [vendite.vw_ddt_righe_dettaglio](/dbzero/vendite/views/vw_ddt_righe_dettaglio) — la colonna `correggi_qta_evasa_blocco`
>
> Approfondimento funzioni:
>
> * [vendite.fn_ddt_riga_correggi_qta_evasa](/dbzero/vendite/funzioni/fn_ddt_riga_correggi_qta_evasa) — il verbo, che ne solleva il primo motivo
> * [vendite.fn_ddt_riga_evasa](/dbzero/vendite/funzioni/fn_ddt_riga_evasa) — il predicato «riga evasa»
> * [script.fn_doc_riga_modificabile](/dbzero/script/funzioni/fn_doc_riga_modificabile) — il lock delle righe della bolla
> * [script.fn_natura_e_merce](/dbzero/script/funzioni/fn_natura_e_merce) — merce o onere, sulla natura congelata
>
> Guide:
>
> * [Gestione dei DDT](/guide/gestione-ddt) — la bolla dall'ordine e dal reso
> * [Linee guida SQL](/linee-guida-sql) — le check di riga (§12.5)

---

### 🎯 Scopo Principale

Dice se la quantità evasa di una riga di bolla si può correggere ora: nessun motivo se sì, altrimenti il primo
motivo, che è quello che il verbo solleva.

---

### Si corregge la quantità di una riga evasa, in bozza

Una riga di bolla nata da un ordine, o dalla ri-consegna di un reso, porta un legame che dice quanto di
quell'ordine evade. La correzione cambia insieme la quantità della riga e quella del legame. Per questo vale solo
su una riga che ha un legame, e uno solo: una quantità non sa dividersi fra più legami dello stesso tipo.

La ri-consegna di un reso si corregge come la riga da ordine.

---

### I motivi, nell'ordine

| `reason` | Codice | Quando |
| --- | --- | --- |
| `DDT_NON_IN_BOZZA` | `E_RIGA_DOC_NON_BOZZA` | il lock delle righe della bolla, nel suo stato, non lascia scrivere; la frase è quella del lock |
| `RIGA_ONERE` | `E_DDT_RIGA_ONERE_NON_CORREGGIBILE` | la riga è un onere: copiata dall'ordine passa intera, scritta a mano non è evasa |
| `RIGA_NON_EVASA` | `E_DDT_RIGA_NON_EVASA` | la riga è scritta a mano, senza legame |
| `DDT_SENZA_ORIGINE` | `E_DDT_RIGA_NON_EVASA` | la bolla non viene da un ordine né da un reso: il legame è stato scritto a mano su una bolla senza origine |
| `LEGAMI_MULTIPLI` | `E_DDT_RIGA_EVASA_LEGAMI_MULTIPLI` | più di un legame di evasione, o più di un ponte di ri-consegna, sulla stessa riga: una forma che nessun verbo produce |

Le `reason_key` sono `vendite.ddt.correggi_qta_evasa_reason.<reason in minuscolo>`. I valori sono il numero di
riga e l'etichetta della bolla (per lo stato, l'etichetta, lo stato e il verbo).

Se la riga non si vede, la risposta è vuota (NULL): decide chi chiama.

---

### Chi la legge

* il verbo `vendite.fn_ddt_riga_correggi_qta_evasa`, che solleva il primo motivo;
* la colonna `correggi_qta_evasa_blocco` della vista di dettaglio delle righe di bolla, che spegne il pulsante con
  la stessa frase.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — id della riga mancante o non positivo.

---

### Test

* `db/pgtap/vendite/test-ddt-righe-evase-dall-ordine-v1.sql` — i motivi, dal verbo e dalla vista.
* `db/pgtap/vendite/test-bolla-onere-partita-reso-v1.sql` — la riga-onere.
* `db/pgtap/vendite/test-ddt-stati-dal-vocabolario-v1.sql` — lo stato letto dal lock delle righe.
* `db/pgtap/script/test-rubinetto-primo-motivo-v1.sql` — il verbo solleva il primo motivo.

---

### Note di migrazione

* 2026-11-03 — arriva il motivo della riga-onere.
* 2026-11-14 — lo stato si giudica col lock delle righe, non col codice della bozza.

---

{% include-markdown "signature-core.md" %}
