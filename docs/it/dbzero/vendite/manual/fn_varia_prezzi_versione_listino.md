## 📘 Documentazione Concettuale – Funzione `vendite.fn_varia_prezzi_versione_listino`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_righe](/dbzero/vendite/tabelle/listini_righe) — i prezzi che cambiano
> * [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) — dove resta la traccia
> * [config.azioni_riga](/dbzero/config/tabelle/azioni_riga) — il registro delle azioni
>
> Approfondimento viste:
>
> * [vendite.vw_listini_versioni_azioni](/dbzero/vendite/views/vw_listini_versioni_azioni) — il pulsante, col motivo
>
> Approfondimento funzioni:
>
> * [script.fn_check_listino_riga_scrivibile](/dbzero/script/funzioni/fn_check_listino_riga_scrivibile) — la regola «solo in bozza»
> * [vendite.trgfn_listini_righe_guard_stato](/dbzero/vendite/funzioni/trgfn_listini_righe_guard_stato) — il guard delle righe
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — che cosa si cambia in ogni stato

---

### 🎯 Scopo Principale

È il verbo «Variazione %» di una versione di listino: aumenta o diminuisce in percentuale i prezzi delle righe accese, tutte o quelle degli articoli
scelti.

Può anche solo mostrare l'anteprima, senza scrivere niente. Si fa solo in bozza. I prezzi dei componenti dei kit non li tocca.

---

### ⭐ Il gesto lo giudica la versione, non le righe che prende

Un guard di riga scatta solo sulle righe che si scrivono. Una variazione che non ne prende nessuna, perché il filtro non trova articoli o la versione
non ha righe accese, non lo farebbe scattare. Il verbo chiede alla versione prima di toccare le righe, quindi la risposta non dipende da quante righe
ci sono.

---

### Il percorso

1. **I parametri**: versione, percentuale, decimali e la scelta fra anteprima e gesto sono obbligatori.
2. **La versione, nel perimetro**. Nel gesto vero si blocca: fra il controllo e la scrittura non si attiva. Non trovata o fuori perimetro:
   `E_VENDITE_LISTINO_VERSIONE_NOT_FOUND`.
3. **Ciò che vieta**, anche nell'anteprima: la versione è finita, o non è in bozza. L'anteprima di un gesto vietato è vietata, con lo stesso codice
   che spegne il pulsante.
4. **Gli intervalli**: la percentuale da −99 a 1000, i decimali da 0 a 10, estremi compresi. L'errore dice quale dei due correggere.
5. **Il prezzo nuovo** è il prezzo per (1 + percentuale / 100), arrotondato ai decimali scelti. Si calcola in un posto solo: l'anteprima lo
   restituisce, il gesto lo scrive.
6. **La traccia**: il gesto vero aggiunge a `meta.variazioni_percentuali[]` della versione una voce con la data, l'operatore, la percentuale, i
   decimali, le righe aggiornate e il filtro. Anche a righe zero: il gesto c'è stato.

Restituisce una riga per ogni prezzo preso, in ordine di codice articolo, col prezzo di prima e quello nuovo. Nel gesto vero il prezzo nuovo è quello
salvato, coi decimali della colonna.

---

### Il filtro: vuoto e assente non sono la stessa cosa

Senza filtro si prendono tutte le righe accese. Un elenco di articoli **vuoto** non ne prende nessuna: chi ha tolto l'ultimo articolo dalla selezione
non si ritrova variato tutto il listino.

---

### Nessuna porta, e i permessi

La traccia si scrive dopo il controllo, cioè solo in bozza, dove la versione si lascia cambiare tutta. Le righe passano dal loro guard, che in bozza le
lascia scrivere.

Gira coi permessi del proprietario e controlla il perimetro da sé. Il permesso d'area lo chiede il backend.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — manca un parametro.
* `E_VENDITE_LISTINO_VERSIONE_NOT_FOUND` — la versione non c'è, o è fuori perimetro.
* `E_RIGA_LISTINO_VERSIONE_CHIUSA`, `E_RIGA_LISTINO_VERSIONE_NON_IN_BOZZA` — la versione non è in bozza.
* `E_LISTINO_VARIAZIONE_FUORI_INTERVALLO` — percentuale o decimali fuori dai limiti.

---

### Test

* `db/pgtap/vendite/test-listino-variazione-percentuale-v1.sql` — la regola anche a righe zero, nell'anteprima e nel gesto; parametri, intervalli,
  prezzi, traccia e sicurezza.

---

{% include-markdown "signature-core.md" %}
