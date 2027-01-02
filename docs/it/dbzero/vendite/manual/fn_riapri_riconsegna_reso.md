## 📘 Documentazione Concettuale – Funzione `vendite.fn_riapri_riconsegna_reso`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.resi_righe_rinunce](/dbzero/vendite/tabelle/resi_righe_rinunce) — le rinunce, che cancella o riduce
> * [config.stati_doc_reso](/dbzero/config/tabelle/stati_doc_reso) — quale stato è di emissione
>
> Approfondimento funzioni:
>
> * [vendite.fn_chiudi_riconsegna_reso](/dbzero/vendite/funzioni/fn_chiudi_riconsegna_reso) — la chiusura, che questa annulla
> * [script.fn_check_rinuncia_reversibile](/dbzero/script/funzioni/fn_check_rinuncia_reversibile) — quando la rinuncia si può riaprire
> * [vendite.fn_annulla_accredito_riga_reso](/dbzero/vendite/funzioni/fn_annulla_accredito_riga_reso) — la strada da prendere prima, se la riga è accreditata
> * [vendite.fn_ordine_proietta_stato_evasione](/dbzero/vendite/funzioni/fn_ordine_proietta_stato_evasione) — lo stato dell'ordine
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — il reso e la riconsegna

---

### 🎯 Scopo Principale

Riapre una riconsegna chiusa: toglie la rinuncia, e la merce torna da rispedire al cliente.

L'ordine torna ad aspettarla e l'accredito torna facoltativo. Chiudere e poi riaprire riporta al punto di partenza. Restituisce il numero di **righe di reso** riaperte, non di rinunce cancellate.

Esiste perché una chiusura sbagliata su un reso confermato deve avere rimedio: le rinunce non si modificano in nessun altro modo.

---

### Cancella, non disattiva

Una rinuncia è un evento, e riaprire vuol dire togliere l'evento. È il motivo per cui le rinunce stanno in una tabella e non in un totale sulla riga di reso: con un totale servirebbe un conto all'indietro. Ciò che si cancella resta nello storico (`storico.resi_righe_rinunce`).

---

### Quanto si riapre

* Senza richiesta: **tutte** le rinunce del reso.
* Con una richiesta per riga: fino alla quantità chiesta, e mai oltre ciò a cui si era rinunciato. Una riga nominata senza quantità si riapre tutta.

Si parte dalla rinuncia **più recente**: si corregge l'ultimo errore, non il primo evento. Se l'ultima rinuncia è più grande della quantità chiesta **si riduce**, così resta traccia della parte ancora definitiva.

---

### ⛔ Una riga accreditata non si riapre

Se la riga ha un accredito la riapertura è rifiutata (`E_RESO_RINUNCIA_ACCREDITO_ESEGUITO`): per quella quota è già stata chiesta una nota di credito, e rimetterla in gioco farebbe dire due cose diverse ai due conti.

Il divieto scatta **all'accredito**, non all'emissione della nota: nel mezzo la quota è già impegnata.

Per riaprire si annulla prima l'accredito. Il divieto cade da sé, perché quell'annullo cancella l'accredito: i due controlli si cambiano insieme.

La regola sta in `script.fn_check_rinuncia_reversibile`; qui si solleva il suo primo motivo.

---

### Solo su un reso emesso

Il reso dev'essere nello stato che il vocabolario marca come emissione, cioè confermato: la stessa porta di chi chiude e di chi genera la riconsegna.

---

### ⚠️ Che cosa oggi non copre

* **Il permesso non è nel database.** La generazione della riconsegna chiede il livello `TUTTO` sul reso; questa funzione non chiede niente, e chiunque possa collegarsi la può eseguire. Resta solo il perimetro delle tabelle. (RE-3)
* **La frase d'errore parla d'altro.** Quando non c'è niente da riaprire l'operatore legge che manca una riconsegna da rispedire, mentre manca una rinuncia: il codice è quello della generazione. Su un reso non confermato legge «ri-spedizione non ammessa». (RE-6)

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — reso mancante o non valido.
* `E_RESO_NOT_FOUND` — il reso non c'è, o non si vede.
* `E_RESO_NON_CONFERMATO` — il reso non è confermato.
* `E_RESO_RINUNCIA_ACCREDITO_ESEGUITO` — la riga è già accreditata.
* `E_RESO_NESSUNA_RICONSEGNA_PENDENTE` — nessuna rinuncia da riaprire.

---

### Test

* `db/pgtap/vendite/test-resi-rinunce-scenario-v1.sql` — chiudi e riapri tornano al punto di partenza, a importo invariato.
* `db/pgtap/vendite/test-rinuncia-gate-accredito-v1.sql` — il divieto sulla riga accreditata, e che cade dopo l'annullo dell'accredito.
* `db/pgtap/vendite/test-reso-stati-dal-vocabolario-v1.sql` — il rifiuto su un reso in bozza.

---

### Note di migrazione

* 2026-07-26 — nasce con la chiusura della riconsegna (brief-db-chiusura-riconsegna-reso-definitivo).
* 2026-08-19 — arriva il divieto sulla riga accreditata, con la nota di credito dei resi.

---

{% include-markdown "signature-core.md" %}
