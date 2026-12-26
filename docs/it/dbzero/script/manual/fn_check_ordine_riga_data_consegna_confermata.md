## 📘 Documentazione Concettuale – Funzione `script.fn_check_ordine_riga_data_consegna_confermata`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ordini_righe](/dbzero/vendite/tabelle/ordini_righe) — la riga, con la sua `data_consegna_confermata`
>
> Approfondimento viste:
>
> * [vendite.vw_ordini_righe_dettaglio](/dbzero/vendite/views/vw_ordini_righe_dettaglio) — la colonna `data_consegna_confermata_blocco`
>
> Approfondimento funzioni:
>
> * [script.fn_check_ordine_data_consegna_confermata](/dbzero/script/funzioni/fn_check_ordine_data_consegna_confermata) — la check dell'ordine, di cui riporta i motivi
> * [vendite.trgfn_ordini_righe_guard_data_consegna_spedita](/dbzero/vendite/funzioni/trgfn_ordini_righe_guard_data_consegna_spedita) — il guard che ne solleva il primo motivo
> * [vendite.fn_ordine_riga_spedita](/dbzero/vendite/funzioni/fn_ordine_riga_spedita) — il predicato «la riga è già partita»
> * [script.fn_natura_e_merce](/dbzero/script/funzioni/fn_natura_e_merce) — merce o onere, sulla natura congelata
>
> Guide:
>
> * [Gestione degli ordini](/guide/gestione-ordini) — la promessa di consegna
> * [Linee guida SQL](/linee-guida-sql) — le check di riga (§12.5)

---

### 🎯 Scopo Principale

Dice se la data di consegna confermata di una riga d'ordine si può cambiare ora: nessun motivo se sì, altrimenti i
motivi, il primo dei quali è quello che il guard solleva.

---

### ⭐ La data di consegna si promette prima di spedire

La data di consegna confermata è la promessa fatta al cliente. Si scrive finché la merce non è partita: quando
una bolla uscita dalla bozza porta via anche solo una parte della riga, la promessa è già stata mantenuta o
mancata, e non si riscrive più.

La check parla per la riga, non per l'ordine: una regola che vale solo per alcune righe ferma quelle, e le altre
restano modificabili.

---

### I motivi, nell'ordine

| `reason` | Codice | Quando |
| --- | --- | --- |
| `RIGA_ONERE` | `E_RIGA_ONERE_DATA_CONSEGNA` | la riga è un onere (non merce, sulla natura congelata): la data non si scrive in nessuno stato. Stesso codice e stessi valori del guard che lo rifiuta sulla tabella, così la maschera dice ciò che il database rifiuta |
| i motivi della check dell'ordine | — | la data è ferma per il lock di colonna, per una regola che vale per questa riga, o per lo stato dell'ordine. Si riportano così come sono |
| `RIGA_SPEDITA` | `E_ORDINE_RIGA_DATA_CONSEGNA_SPEDITA` | la riga è già partita con una bolla, anche per una parte |

Le `reason_key` sono `vendite.ordini.data_consegna_confermata_reason.<reason in minuscolo>`. I valori sono
l'etichetta dell'ordine e il numero di riga (per l'onere anche il codice dell'articolo).

Se la riga o il suo ordine non si vedono, la risposta è vuota (NULL): decide chi chiama. Il predicato «già
partita» legge le bolle anche fuori dal perimetro di chi chiede, così il guard non si apre per chi non le vede.

---

### Chi la legge

* il guard `vendite.trgfn_ordini_righe_guard_data_consegna_spedita`, che solleva il primo motivo;
* la colonna `data_consegna_confermata_blocco` della vista di dettaglio delle righe d'ordine;
* l'aggiornamento in blocco delle date del backend, che salta le righe ferme per un motivo della riga (spedita o
  regola della riga), mentre il lock vivo e lo stato fermano il gesto intero.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — id della riga mancante o non positivo.

---

### Test

* `db/pgtap/vendite/test-data-consegna-confermata-riga-spedita-v1.sql` — la riga già partita.
* `db/pgtap/vendite/test-data-consegna-confermata-lock-vivo-v1.sql` — il lock di colonna e le regole della riga.
* `db/pgtap/vendite/test-ordine-onere-evasione-v1.sql` — la riga-onere.
* `db/pgtap/script/test-rubinetto-primo-motivo-v1.sql` — il guard solleva il primo motivo.

---

### Note di migrazione

* 2026-11-03 — arriva il motivo della riga-onere, in testa all'elenco.

---

{% include-markdown "signature-core.md" %}
