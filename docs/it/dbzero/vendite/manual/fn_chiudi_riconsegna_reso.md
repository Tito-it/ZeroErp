## 📘 Documentazione Concettuale – Funzione `vendite.fn_chiudi_riconsegna_reso`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.resi_righe_rinunce](/dbzero/vendite/tabelle/resi_righe_rinunce) — dove scrive
> * [vendite.resi_righe](/dbzero/vendite/tabelle/resi_righe) — la riga di reso
> * [config.stati_doc_reso](/dbzero/config/tabelle/stati_doc_reso) — quale stato è di emissione
>
> Approfondimento viste:
>
> * [vendite.vw_resi_da_riconsegnare](/dbzero/vendite/views/vw_resi_da_riconsegnare) — la coda da cui la riga esce
> * [vendite.vw_resi_da_accreditare](/dbzero/vendite/views/vw_resi_da_accreditare) — la coda in cui l'accredito diventa dovuto
>
> Approfondimento funzioni:
>
> * [vendite.fn_genera_ddt_riconsegna](/dbzero/vendite/funzioni/fn_genera_ddt_riconsegna) — l'altra uscita: la merce torna al cliente
> * [vendite.fn_riapri_riconsegna_reso](/dbzero/vendite/funzioni/fn_riapri_riconsegna_reso) — la riapertura
> * [vendite.fn_resi_riga_residuo_riconsegna](/dbzero/vendite/funzioni/fn_resi_riga_residuo_riconsegna) — quanto resta
> * [vendite.fn_ordine_riga_qta_riconsegna](/dbzero/vendite/funzioni/fn_ordine_riga_qta_riconsegna) — quanto il reso pesa sull'ordine
> * [vendite.fn_ordine_proietta_stato_evasione](/dbzero/vendite/funzioni/fn_ordine_proietta_stato_evasione) — lo stato dell'ordine
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — il reso e la riconsegna

---

### 🎯 Scopo Principale

Chiude la riconsegna di un reso: dichiara che la merce resa per essere rispedita, tutta o in parte, non tornerà al cliente.

Restituisce il numero di righe di reso chiuse. Non crea documenti: scrive una rinuncia per riga e ricalcola lo stato dell'ordine.

Chiudere e generare la riconsegna sono le **due uscite della stessa attività**: la merce torna al cliente, oppure no. Senza la chiusura, tre pezzi rispediti su dieci lascerebbero gli altri sette in coda per sempre.

---

### ⚠️ Cambia la natura della quota, non i numeri

| Che cosa succede | Perché |
| --- | --- |
| l'ordine non aspetta più quella merce | il suo residuo toglie le rinunce. Se non resta altro, passa a evaso |
| la riga esce dalla coda delle riconsegne | non resta niente da rispedire |
| l'accredito, se c'è, diventa `DOVUTA` | la merce non torna, quindi non è più una scelta |

L'**importo** dell'accredito resta quello di prima, e il conto della merce non si muove. Se cambiasse, vorrebbe dire che le rinunce sono state tolte nel posto sbagliato: vanno tolte dal residuo dell'ordine, mai dalla merce tornata, che alimenta anche il conto.

---

### Quanto si chiude

* Senza richiesta: **tutto** ciò che resta del reso.
* Con una richiesta per riga: la quantità chiesta, **ridotta** a ciò che resta se è di più. È la stessa regola della generazione. ⚠️ Una riga nominata senza quantità non si chiude; nella riapertura, invece, vuol dire «tutta».

Ciò che resta è al netto di quanto è già stato rispedito e di quanto è già stato chiuso: una riga finita si salta. La nota, facoltativa, va su tutte le rinunce della chiamata.

Il reso dev'essere confermato, cioè nello stato che il vocabolario marca come emissione: si chiude ciò che si potrebbe rispedire.

---

### La merce resta dov'è

La merce è già rientrata in magazzino con la conferma del reso. La chiusura non scrive nessun movimento: la quota a cui si rinuncia resta nel magazzino del reso.

---

### Si può tornare indietro

`vendite.fn_riapri_riconsegna_reso` toglie la rinuncia, e tutto torna com'era. Non più dopo che la riga è stata accreditata.

---

### Due chiamate insieme

Non serve un lucchetto suo: il controllo della tabella blocca la riga di reso, e lì una chiusura e una riconsegna contemporanee si mettono in fila.

---

### ⚠️ Che cosa oggi non copre

* **Il permesso non è nel database.** La generazione della riconsegna chiede il livello `TUTTO` sul reso; questa funzione non chiede niente, e chiunque possa collegarsi la può eseguire. Resta solo il perimetro delle tabelle. (RE-3)
* **La frase d'errore parla della rispedizione.** Su un reso non confermato chi chiude legge «ri-spedizione non ammessa»: il codice è quello della generazione. (RE-6)

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — reso mancante o non valido.
* `E_RESO_NOT_FOUND` — il reso non c'è, o non si vede.
* `E_RESO_NON_CONFERMATO` — il reso non è confermato.
* `E_RESO_NESSUNA_RICONSEGNA_PENDENTE` — non resta niente da chiudere.

---

### Test

* `db/pgtap/vendite/test-resi-rinunce-scenario-v1.sql` — la chiusura, la coda, l'etichetta che cambia a importo invariato, la riapertura.
* `db/pgtap/vendite/test-reso-stati-dal-vocabolario-v1.sql` — il rifiuto su un reso in bozza.

---

### Note di migrazione

* 2026-07-26 — nasce (brief-db-chiusura-riconsegna-reso-definitivo).
* 2026-11-14 — il reso confermato si riconosce dal vocabolario (brief-db-stati-documento-dal-vocabolario).

---

{% include-markdown "signature-core.md" %}
