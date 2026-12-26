## 📘 Documentazione Concettuale – Vista `script.vw_override_operatore_area`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.user_override_aree](/dbzero/config/tabelle/user_override_aree) — le eccezioni su un'area intera
> * [config.user_override_azioni](/dbzero/config/tabelle/user_override_azioni) — le eccezioni su una singola azione
> * [config.user_override_oggetti](/dbzero/config/tabelle/user_override_oggetti) — le eccezioni su un singolo oggetto
>
> Approfondimento funzioni:
>
> * [script.fn_get_permessi_riepilogo_aree](/dbzero/script/funzioni/fn_get_permessi_riepilogo_aree) — il riepilogo per area, che ne conta le righe
>
> Guide:
>
> * [Architettura dei permessi e delle autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — override e catena

---

### 🎯 Scopo Principale

Mette in fila le eccezioni ai permessi (override) scritte per ogni operatore, una riga per eccezione, e a ognuna dà l'area in cui cade.

È il solo posto da cui si conta quante eccezioni ha un operatore: il totale nella lista operatori, il numero sulle chip del riepilogo e quello nel pannello dei permessi vengono tutti da qui.

---

### L'area di ogni eccezione

| Tipo | L'area è… |
| --- | --- |
| `AREA` | l'area dell'eccezione stessa |
| `AZIONE` | l'area a cui appartiene l'azione |
| `OGGETTO` | l'area a cui il catalogo degli override assegna l'oggetto |

La chiave di una riga è il tipo insieme all'id dell'eccezione: gli id delle tre tabelle sono indipendenti.

---

### Si contano le eccezioni scritte, non quelle che valgono oggi

Compaiono anche le eccezioni scadute o non ancora in vigore: il numero è quello delle righe che l'operatore ha nel pannello.

Non servono filtri su aree o azioni spente né su oggetti riservati, perché il database non lascia esistere quei casi: un'area o un'azione con un'eccezione non si può spegnere, e un oggetto con un'eccezione non può diventare riservato. Ogni eccezione scritta è una che il pannello mostra.

---

### Test

`db/pgtap/script/test-permessi-riepilogo-aree-v1.sql`: i tre tipi, l'area di ciascuno e le eccezioni fuori validità contate lo stesso.

---

### Note di migrazione

* 2026-10-06 — nasce per dare un conteggio unico alla lista operatori, al riepilogo e al pannello.

---

{% include-markdown "signature-core.md" %}
