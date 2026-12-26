## 📘 Documentazione Concettuale – Funzione `script.fn_stato_per_colonna_id`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_doc_stato_modello](/dbzero/script/funzioni/fn_doc_stato_modello) — la mappa: da una testata al suo vocabolario degli stati
> * [script.fn_stato_emissione_id](/dbzero/script/funzioni/fn_stato_emissione_id) — porta: lo stato di emissione
> * [script.fn_stato_abortito_id](/dbzero/script/funzioni/fn_stato_abortito_id) — porta: lo stato d'annullo
> * [script.fn_stato_cessazione_id](/dbzero/script/funzioni/fn_stato_cessazione_id) — porta: lo stato di cessazione
> * [script.fn_stato_accettazione_id](/dbzero/script/funzioni/fn_stato_accettazione_id) — porta: lo stato di accettazione
> * [script.fn_stato_rifiuto_id](/dbzero/script/funzioni/fn_stato_rifiuto_id) — porta: lo stato di rifiuto
> * [script.fn_stato_scadenza_id](/dbzero/script/funzioni/fn_stato_scadenza_id) — porta: lo stato di scadenza
> * [script.fn_stato_iniziale_id](/dbzero/script/funzioni/fn_stato_iniziale_id) — lo stato in cui si nasce, letto per vocabolario
>
> Guide:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita#4-stati-e-passaggi-il-vocabolario-e-la-matrice) — gli stati con un significato, marcati nel vocabolario

---

### 🎯 Scopo Principale

La logica comune dei lettori degli stati con un significato: dato un documento e una colonna sì/no del suo vocabolario degli stati, restituisce l'id dello stato che quella colonna marca.

Il vocabolario degli stati marca con una colonna sì/no gli stati che il codice deve riconoscere: l'emissione, l'annullo, la cessazione, l'accettazione, il rifiuto, la scadenza. Leggerli è sempre la stessa operazione — trovare il vocabolario del documento, guardare se ha la colonna, prendere lo stato marcato — e quell'operazione sta qui, una volta.

---

### ⛔ Non si chiama dai consumatori: le porte sono i lettori col nome

Chi ha bisogno di uno di quegli stati chiama il lettore col nome (`fn_stato_emissione_id`, `fn_stato_abortito_id`, `fn_stato_cessazione_id`, `fn_stato_accettazione_id`, `fn_stato_rifiuto_id`, `fn_stato_scadenza_id`), che è una riga sopra questa funzione. È una scelta voluta, non una copia: la guida e i messaggi parlano di «stato di emissione», non di una colonna, e il nome della porta dice al lettore del codice quale significato si sta chiedendo. Questa funzione la chiamano solo le sei porte.

Il terzo argomento è il nome della porta che chiama: il messaggio di una chiamata non valida nomina la funzione che il chiamante ha usato, non questa.

---

### Le risposte

* **Vocabolario senza la colonna**: vuoto. È il caso voluto del documento che quello stato non lo ha.
* **Nessuno stato marcato**: vuoto. Che gli stati marcati siano al massimo uno lo garantisce l'indice unico parziale della colonna nel vocabolario.
* **Testata fuori dalla mappa**, o colonna che c'è ma non è sì/no: il chiamante è rotto, `E_SCRIPT_CHIAMATA_NON_VALIDA`.

Riceve la testata e non il vocabolario: chi chiede conosce il documento. Lo stato iniziale fa eccezione e ha un lettore suo per vocabolario, `script.fn_stato_iniziale_id`, perché serve anche a testate che la mappa non conosce.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — testata fuori dalla mappa del modello, o colonna non sì/no; il messaggio nomina la porta.

---

### Test

* `db/pgtap/script/test-doc-stati-dal-vocabolario-v1.sql` — le porte di emissione, annullo, cessazione e accettazione su ogni testata, la marca spostata che sposta la risposta, la colonna che non c'è (vuoto) e quella non sì/no (chiamata non valida).
* `db/pgtap/vendite/test-offerta-guard-dal-vocabolario-v1.sql` e `db/pgtap/vendite/test-preventivo-scadenza-v1.sql` — le porte del rifiuto e della scadenza.

---

### Note di migrazione

* 2026-10-31 — nasce come logica comune dei lettori con il nome (regola del 2): fino ad allora emissione e annullo ripetevano la stessa lettura. Rifiuto e scadenza si aggiungono dopo, come porte nuove sopra la stessa funzione.

---

{% include-markdown "signature-core.md" %}
