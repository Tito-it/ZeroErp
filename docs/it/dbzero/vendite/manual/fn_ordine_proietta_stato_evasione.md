## 📘 Documentazione Concettuale – Funzione `vendite.fn_ordine_proietta_stato_evasione`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ordini](/dbzero/vendite/tabelle/ordini) — l'ordine e il suo ciclo
> * [vendite.ordini_righe_fulfillment](/dbzero/vendite/tabelle/ordini_righe_fulfillment) — i legami con le bolle, da cui viene la risposta
> * [config.transizioni_stati_ordini](/dbzero/config/tabelle/transizioni_stati_ordini) — quali passaggi sono di processo
>
> Approfondimento funzioni:
>
> * [vendite.fn_ordine_ha_residuo_evasione](/dbzero/vendite/funzioni/fn_ordine_ha_residuo_evasione) — resta qualcosa da evadere?
> * [vendite.trgfn_ordini_guard_transizione](/dbzero/vendite/funzioni/trgfn_ordini_guard_transizione) — giudica il passaggio
> * [script.fn_doc_scrivi_stato](/dbzero/script/funzioni/fn_doc_scrivi_stato) — la scrittura dello stato, comune a tutti i documenti
> * [vendite.fn_cambia_stato_ordine](/dbzero/vendite/funzioni/fn_cambia_stato_ordine) — l'altro verbo, quello dell'operatore
>
> Guide:
>
> * [Gestione ordini](/guide/gestione-ordini) — che cosa vuol dire «evaso»
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — passaggi dell'operatore e passaggi di processo

---

### 🎯 Scopo Principale

Porta un ordine nello stato che la sua evasione dice: confermato, evaso in parte, evaso.

È il verbo di **processo** dell'ordine. L'operatore non sceglie questi stati: sono la conseguenza delle bolle e dei resi.

---

### Come decide

| Che cosa trova | Stato |
| --- | --- |
| nessuna riga di merce ha un legame con una bolla | lo stato di emissione (`CONFERMATO`) |
| almeno una riga di merce ha ancora un residuo | `PARZIALMENTE_EVASO` |
| nessun residuo | `EVASO` |

Se l'ordine è già nello stato giusto, o non c'è, non fa niente.

---

### ⭐ Conta che un legame ci sia, non che il residuo sia pieno

Un ordine evaso e poi reso per intero ha di nuovo tutto da spedire, ma **è stato evaso**: resta `PARZIALMENTE_EVASO`, e non torna confermato. Torna confermato solo quando i legami non ci sono più, cioè quando le bolle si annullano.

---

### L'onere non decide lo stato

Il trasporto copiato nella prima bolla ha un legame anche lui, ma non dice che la merce è partita. Contano solo le righe di merce, riconosciute dalla natura congelata sulla riga.

---

### Chi la chiama

I verbi che cambiano l'evasione, alla fine del loro lavoro: quello che genera una bolla dall'ordine, quelli che correggono o ritirano un legame, e quelli del reso (conferma, annullo, riconsegna, chiusura e riapertura della riconsegna). Nessun
trigger la chiama da sé.

Gira con i diritti del proprietario, perché solo lui passa dalla porta dello stato. ⚠️ **Il perimetro non lo controlla**: lo stato è un fatto che discende dalle bolle, non una scelta di chi chiama, e il perimetro di chi agisce lo controlla
chi la chiama.

---

### Quali stati nomina

Lo stato di emissione si legge dalla colonna del vocabolario che lo marca. `PARZIALMENTE_EVASO` ed `EVASO` sono invece le destinazioni di questo processo, e si nominano col codice, come nella matrice. Se il vocabolario non ne ha uno la
funzione si ferma (`E_CONFIG_MANCANTE`).

---

### ⚠️ Che cosa oggi non copre

* **Chiamata su un ordine in bozza, lo conferma.** Una bozza non ha legami, quindi la risposta è «stato di emissione», e la funzione lo scrive. Da bozza a confermato è però un passaggio **dell'operatore**, che chiede l'azione `emetti_ordine`:
  qui il permesso non si controlla, e la stampa della conferma non nasce. Restano le condizioni del guard di transizione (righe, aliquote, prezzi). I verbi che la chiamano lavorano su ordini già confermati, ma l'applicazione può chiamarla
  direttamente. (OR-1)

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — ordine mancante.
* `E_CONFIG_MANCANTE` — il vocabolario non ha lo stato di destinazione.

Un passaggio che la matrice non ammette lo rifiuta il guard di transizione: per esempio da un ordine annullato.

---

### Test

* `db/pgtap/vendite/test-ddt-righe-evase-dall-ordine-v1.sql` — lo stato dopo la correzione e il ritiro di un legame.
* `db/pgtap/vendite/test-ordine-onere-evasione-v1.sql` — l'onere non decide lo stato.
* `db/pgtap/vendite/test-ordine-al-modello-v1.sql` — la scrittura passa dalla porta.
* `db/pgtap/vendite/test-ordine-stati-dal-vocabolario-v1.sql` — lo stato di emissione letto dal vocabolario.

---

### Note di migrazione

* 2026-10-11 — la proiezione esce dai verbi che la ripetevano e diventa una funzione sola (brief-db-ddt-righe-evase-dall-ordine).
* 2026-10-25 — scrive attraverso la porta dello stato, coi diritti del proprietario (brief-modello-documento-vendita).
* 2026-11-03 — gli oneri non contano (brief-db-addebito-trasporto-ordine).

---

{% include-markdown "signature-core.md" %}
