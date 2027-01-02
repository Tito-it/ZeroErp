## 📘 Documentazione Concettuale – Funzione `vendite.fn_annotazioni_fattura`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.regimi_fiscali](/dbzero/config/tabelle/regimi_fiscali) — il testo dell'annotazione
> * [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe) — le righe che la condizione guarda
>
> Approfondimento funzioni:
>
> * [vendite.fn_regime_fiscale_fattura](/dbzero/vendite/funzioni/fn_regime_fiscale_fattura) — il regime della fattura
> * [vendite.fn_esigibilita_iva_fattura](/dbzero/vendite/funzioni/fn_esigibilita_iva_fattura) — l'esigibilità delle righe, sullo stesso regime

---

### 🎯 Scopo Principale

Elenca le **annotazioni di legge che una fattura deve stampare**: una riga per voce, nell'ordine di stampa. Nessuna voce vuol dire nessuna
riga, mai una riga vuota.

La legge chi compone la stampa della fattura, e il modello la scrive sotto i totali.

---

### ⭐ Perché una lista decisa dal database

Un campo per ogni annotazione vorrebbe una forma nuova dei dati di stampa, e una versione nuova del modello, a ogni aggiunta. Con la lista, le
voci future (scissione dei pagamenti, inversione contabile, bollo virtuale) sono **righe nuove di questa funzione**, e chi stampa non cambia.

---

### Le voci

| Voce | Quando esce | Testo |
| --- | --- | --- |
| `ESIGIBILITA_DIFFERITA` | il regime **della fattura** è per cassa **e** almeno una riga ha l'esigibilità differita | l'annotazione del regime, da `config.regimi_fiscali` |

* **La condizione guarda le righe**, non solo il regime: una fattura per cassa verso un privato, o con sole righe senza imposta, è tutta
  immediata, e l'annotazione sarebbe falsa.
* **Il regime è quello della fattura**: quello congelato nell'intestazione, se c'è, altrimenti quello di oggi. È lo stesso con cui le righe
  sono state calcolate.
* **Il testo c'è sempre**: un vincolo impedisce un regime per cassa senza annotazione.

⚠️ La voce chiede che il regime sia per cassa, non solo che abbia un testo: un regime con una dicitura sua che non dipende dalle righe (il
forfettario) avrà una voce sua, con la sua condizione.

---

### Il perimetro

Una fattura inesistente, o fuori dal perimetro di chi legge, non dà righe. Contano solo le righe che chi legge vede.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — id della fattura mancante o non positivo: è rotto il chiamante.

---

### Test

* `db/pgtap/vendite/test-annotazioni-fattura-v1.sql` — la voce, la sua condizione sulle righe, il regime congelato.

---

### Note di migrazione

* 2026-10-02 — nasce; prima il modello di stampa non scriveva nessuna annotazione di legge
  (brief-db-esigibilita-iva-per-cassa-emittente).

---

{% include-markdown "signature-core.md" %}
