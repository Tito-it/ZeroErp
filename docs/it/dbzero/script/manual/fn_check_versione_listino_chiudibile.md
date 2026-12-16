## 📘 Documentazione Concettuale – Funzione `script.fn_check_versione_listino_chiudibile(p_versione_id, p_valido_al)`

> **Ultimo aggiornamento**: 16 dicembre 2026

> 👀 **Vedi anche**
>
> [vendite.fn_programma_chiusura_versione_listino](/dbzero/vendite/funzioni/fn_programma_chiusura_versione_listino) ·
> [vendite.vw_listini_versioni_azioni](/dbzero/vendite/views/vw_listini_versioni_azioni) ·
> [vendite.fn_chiudi_versioni_listino_scadute](/dbzero/vendite/funzioni/fn_chiudi_versioni_listino_scadute) ·
> [linee guida SQL](/linee-guida-sql) §12.5

### 🎯 Scopo
(29-10-2026 — brief `brief-modello-documento-vendita` §16.14, C-2 e C-3)

**Perché la fine di una versione di listino non si porta a una data.** «Chiudere» vuol dire fissare la
fine della validità di una versione attivata. Su una versione finita che è l'ultima del listino, la stessa
operazione la **riapre**.
Restituisce l'elenco dei motivi (`codice`, `reason`, `reason_key`, `dettaglio`, `valori`); il primo
è quello che si solleva. Elenco vuoto = si chiude. Non solleva.

| # | Codice | Quando |
| --- | --- | --- |
| 1 | `E_LISTINO_VERSIONE_NON_CHIUDIBILE` (`VERSIONE_NON_ATTIVA`) | la versione è in bozza: la fine si decide con le altre date |
| 2 | `E_LISTINO_VERSIONE_NON_CHIUDIBILE` (`VERSIONE_CHIUSA`) | la versione è ferma: è finita, e il listino ne ha una successiva ([`vendite.fn_listino_versione_ferma`](/dbzero/vendite/funzioni/fn_listino_versione_ferma)) |
| 3 | `E_LISTINO_VERSIONE_FINE_NEL_PASSATO` | la fine proposta è prima di oggi: toglierebbe il prezzo ai documenti già datati dopo quella fine |
| 4 | `E_LISTINO_VERSIONE_RIAPERTURA_RIGA_NON_AMMESSA` | la versione è finita, la si riapre, e una sua riga attiva oggi non sarebbe ammessa |

### Regole

* «Oggi» è la data operativa dell'azienda (`script.fn_data_operativa`), che dice anche
  se la versione è finita. Oggi è ammesso: la versione vale fino a stasera.
* Senza data (`p_valido_al` vuoto) il motivo 3 non c'è: dice se il pulsante «Chiudi» si accende, ed è
  anche il caso di chi toglie la fine.
* **La riapertura ricontrolla le righe**: mentre la versione era finita le sue righe non erano vive
  ([`catalogo.fn_articolo_righe_vive_non_ammesse`](/dbzero/catalogo/manual/fn_articolo_righe_vive_non_ammesse)),
  e un articolo poteva cambiare. Un articolo ritirato non la ferma, come non ferma una versione in vigore.
  Le unità di misura le guarda
  [`vendite.trgfn_listini_versioni_guard_uom_periodo`](/dbzero/vendite/manual/trgfn_listini_versioni_guard_uom_periodo).
* I due motivi 1 e 2 hanno la stessa testa di codice e due chiavi di traduzione, perché la frase giusta è diversa.
* Una fine prima dell'inizio non è un motivo di qui: la rifiuta il controllo comune delle date.
* Non sta nel controllo della tabella: l'attivazione di una versione chiude la precedente anche
  nel passato (decisioni D3 e D2 dei listini), e la tabella non sa chi la sta scrivendo.
* Versione inesistente o fuori perimetro: nessun motivo.

---

{% include-markdown "signature-core.md" %}
