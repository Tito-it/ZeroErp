## 📘 Documentazione Concettuale – Funzione `script.fn_check_versione_listino_attivabile`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) — la versione da attivare
> * [vendite.listini_righe](/dbzero/vendite/tabelle/listini_righe) — i prezzi della versione
> * [vendite.listini_righe_componenti](/dbzero/vendite/tabelle/listini_righe_componenti) — i prezzi dei componenti dei kit
>
> Approfondimento viste:
>
> * [vendite.vw_listini_versioni_azioni](/dbzero/vendite/views/vw_listini_versioni_azioni) — la lista, che spegne «Attiva» col motivo
>
> Approfondimento funzioni:
>
> * [vendite.fn_attiva_versione_listino](/dbzero/vendite/funzioni/fn_attiva_versione_listino) — il verbo, che la chiama prima di chiudere le versioni precedenti
> * [vendite.trgfn_listini_versioni_guard_transizione_stato](/dbzero/vendite/funzioni/trgfn_listini_versioni_guard_transizione_stato) — il guard del passaggio ad attiva
> * [vendite.fn_articolo_quota_fissa_a_canone](/dbzero/vendite/funzioni/fn_articolo_quota_fissa_a_canone) — dice se un articolo è una quota fissa a canone
> * [vendite.fn_listino_periodicita_articolo](/dbzero/vendite/funzioni/fn_listino_periodicita_articolo) — la periodicità che la versione dà all'articolo
> * [vendite.fn_listino_versione_riga_uom_non_convertibile](/dbzero/vendite/funzioni/fn_listino_versione_riga_uom_non_convertibile) — il primo prezzo in un'unità che non si converte
>
> Guide:
>
> * [Gestione dei listini](/guide/gestione-listini) — stati e ciclo di vita delle versioni
> * [Linee guida SQL](/linee-guida-sql) — §12.5, le azioni per riga: la madre chiama la check

---

### 🎯 Scopo Principale

Dice perché una versione di listino non si può attivare; se si può, risponde con un elenco vuoto.

La stessa regola ha tre lettori: la lista delle versioni, che spegne «Attiva» e mostra il motivo; il verbo
dell'attivazione, che la chiama prima di chiudere le versioni precedenti; il guard del passaggio di stato. Non solleva
errori.

---

### I motivi, in ordine

| Ordine | Motivo | Quando |
| --- | --- | --- |
| 1 | `VERSIONE_SPENTA` | la versione è spenta |
| 2 | `VERSIONE_SENZA_RIGHE` | la versione non ha prezzi: nessuna riga attiva, e nessun prezzo di componente di un kit che valga nel periodo della versione |
| 3 | `QUOTA_FISSA_SENZA_PERIODICITA` | un articolo della versione, su una riga o come kit, è una quota fissa a canone e la versione non gli dà una periodicità |
| 4 | `UOM_NON_CONVERTIBILE` | un prezzo attivo è in un'unità che, in un giorno del periodo della versione, non si converte per l'articolo |

La check risponde col primo motivo che trova e si ferma: l'elenco ha al più un elemento.

---

### Le regole dietro i motivi

* **Il periodo del legame.** Il prezzo di un componente porta il periodo del suo legame di distinta, che può non toccare
  quello della versione: un prezzo così non vale in nessun giorno, e non conta né per il secondo motivo né per il terzo.
  Basta un giorno in comune.
* **La quota fissa a canone.** Si addebita da sé a ogni contratto del listino, e fuori dalla bozza la riga non si
  corregge più: senza periodicità ogni contratto del listino resterebbe con un canone che non può partire. La bozza
  resta libera di essere incompleta. Se gli articoli sono più d'uno, il motivo nomina il primo per codice, e accende il
  campo della periodicità.
* **L'unità che non si converte.** Un prezzo si scrive solo in un'unità che si converte per tutto il periodo, ma una
  bozza si può rompere sotto quando il catalogo chiude una mappatura o una conversione. Il catalogo lo impedisce solo
  per le versioni attive: la bozza la ferma qui. Il motivo nomina la versione, l'unità, l'articolo e il primo giorno
  scoperto, e accende il campo dell'unità.
* **Lo stato non è un motivo**: da quale stato si può attivare lo dice la matrice delle transizioni.
* Una versione inesistente, o fuori dal perimetro di chi chiama, non produce motivi.

Ogni motivo porta codice, reason_key, un dettaglio con la versione e il listino, e i valori della frase.

---

### Codici errore

* `E_LISTINO_VERSIONE_SPENTA`, `E_LISTINO_VERSIONE_SENZA_RIGHE`, `E_LISTINO_VERSIONE_QUOTA_FISSA_SENZA_PERIODICITA`,
  `E_LISTINO_UOM_NON_CONVERTIBILE` — non li solleva: sono i codici che porta nei motivi, nell'ordine.

---

### Test

* `test-listino-kit-e-periodicita-v1.sql` — la quota fissa senza periodicità, su una riga e su un kit, blocca
  l'attivazione; con la periodicità la versione si attiva.
* `test-listino-uom-periodo-v1.sql` — la bozza rotta dal catalogo non si attiva.
* `test-listino-prezzi-kit-periodo-del-legame-v1.sql` — il prezzo di un componente fuori dal periodo della versione non
  conta.
* `test-rubinetto-primo-motivo-v1.sql` — il guard solleva il primo motivo.

---

### Note di migrazione

* 2026-10-28 — nasce col modello del documento di vendita, con i primi due motivi.
* 2026-10-31 — terzo motivo: la quota fissa a canone senza periodicità.
* 2026-11-10 — quarto motivo: l'unità che non si converte nel periodo della versione.

---

{% include-markdown "signature-core.md" %}
