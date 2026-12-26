## 📘 Documentazione Concettuale – Funzione `script.fn_check_versione_listino_chiudibile`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) — la versione di cui si fissa la fine
>
> Approfondimento viste:
>
> * [vendite.vw_listini_versioni_azioni](/dbzero/vendite/views/vw_listini_versioni_azioni) — la lista, che spegne «Chiudi» col motivo
>
> Approfondimento funzioni:
>
> * [vendite.fn_programma_chiusura_versione_listino](/dbzero/vendite/funzioni/fn_programma_chiusura_versione_listino) — il verbo, che la chiama e solleva il primo motivo
> * [vendite.fn_listino_versione_ferma](/dbzero/vendite/funzioni/fn_listino_versione_ferma) — dice se la versione è finita e ha una successiva
> * [script.fn_check_riga_documento_su_contesto](/dbzero/script/funzioni/fn_check_riga_documento_su_contesto) — rifà la domanda dei guard di riga quando la versione si riapre
> * [script.fn_data_operativa](/dbzero/script/funzioni/fn_data_operativa) — il giorno di oggi dell'azienda
> * [vendite.trgfn_listini_versioni_guard_uom_periodo](/dbzero/vendite/funzioni/trgfn_listini_versioni_guard_uom_periodo) — giudica le unità di misura del periodo che si allarga
>
> Guide:
>
> * [Gestione dei listini](/guide/gestione-listini) — la fine di una versione e la sua riapertura
> * [Linee guida SQL](/linee-guida-sql) — §12.5, le azioni per riga: la madre chiama la check

---

### 🎯 Scopo Principale

Dice perché la fine di una versione di listino non si può portare a una certa data; se si può, risponde con un elenco
vuoto.

«Chiudere» vuol dire fissare la fine della validità di una versione attivata. Su una versione finita che è l'ultima del
listino, la stessa operazione la riapre: la fine si sposta o si toglie. La chiamano la lista delle versioni, che spegne
«Chiudi», e il verbo che fissa la fine, che rifiuta col primo motivo. Non solleva errori.

---

### I motivi, in ordine

| Ordine | Motivo | Quando | Codice |
| --- | --- | --- | --- |
| 1 | `VERSIONE_NON_ATTIVA` | la versione è in bozza: la fine si decide con le altre date | `E_LISTINO_VERSIONE_NON_CHIUDIBILE` |
| 2 | `VERSIONE_CHIUSA` | la versione è finita e il listino ne ha già una successiva: è storia | `E_LISTINO_VERSIONE_NON_CHIUDIBILE` |
| 3 | `FINE_NEL_PASSATO` | la fine proposta è prima di oggi: toglierebbe il prezzo ai documenti già datati dopo quella fine | `E_LISTINO_VERSIONE_FINE_NEL_PASSATO` |
| 4 | `RIGA_NON_AMMESSA` | la versione è finita, la si riapre, e una sua riga attiva oggi non sarebbe ammessa | `E_LISTINO_VERSIONE_RIAPERTURA_RIGA_NON_AMMESSA` |

La check risponde col primo motivo che trova: l'elenco ha al più un elemento. I primi due hanno lo stesso codice e due
reason_key diverse, perché la frase giusta è diversa.

---

### Le regole dietro i motivi

* **La bozza** si riconosce dallo stato iniziale del vocabolario delle versioni.
* **Oggi** è la data operativa dell'azienda, che dice anche se la versione è finita. Oggi è ammesso: la versione vale
  fino a sera.
* **Senza una data** il terzo motivo non c'è: la domanda è se il pulsante «Chiudi» si accende, oppure si sta togliendo
  la fine.
* **La riapertura ricontrolla le righe.** Mentre la versione era finita le sue righe non erano vive, e un articolo può
  essere cambiato: per ogni riga attiva si rifà la domanda che i guard di riga fanno nel contesto di una versione di
  listino, e il motivo nomina il primo articolo per codice, col motivo della riga nel dettaglio. Le unità di misura del
  periodo che si allarga le giudica il guard del periodo, non questa check.
* **Una fine prima dell'inizio** non è un motivo di qui: la rifiuta il controllo comune delle date.
* Una versione inesistente, o fuori dal perimetro di chi chiama, non produce motivi.

---

### ⚠️ Non sta nel guard della tabella

La regola non può stare in un guard sulla tabella delle versioni: attivare una versione chiude la precedente anche
nel passato, e la tabella non sa chi la sta scrivendo. Per questo la applica il verbo che fissa la fine, e la tabella
rifiuta una fine scritta da altre strade su una versione attiva.

---

### Codici errore

* `E_LISTINO_VERSIONE_NON_CHIUDIBILE`, `E_LISTINO_VERSIONE_FINE_NEL_PASSATO`,
  `E_LISTINO_VERSIONE_RIAPERTURA_RIGA_NON_AMMESSA` — non li solleva: sono i codici che porta nei motivi.

---

### Test

* `test-fn-chiudi-clona-versione-listino-v1.sql` — «Chiudi» acceso su una versione attiva e spento su una bozza col
  motivo; la fine nel passato; oggi ammesso; la fine che si toglie; la fine scritta senza il verbo è rifiutata.

---

### Note di migrazione

* 2026-10-29 — nasce col modello del documento di vendita, insieme alla chiusura programmata delle versioni.

---

{% include-markdown "signature-core.md" %}
