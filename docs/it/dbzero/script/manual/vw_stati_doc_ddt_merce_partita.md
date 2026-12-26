## 📘 Documentazione Concettuale – Vista `script.vw_stati_doc_ddt_merce_partita`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.stati_doc_ddt](/dbzero/config/tabelle/stati_doc_ddt) — il vocabolario degli stati della bolla, da cui la regola si legge
>
> Approfondimento viste:
>
> * [script.vw_stati_doc_reso_merce_rientrata](/dbzero/script/views/vw_stati_doc_reso_merce_rientrata) — la gemella del reso, con la stessa regola
> * [dbops.vw_ddt_emessi_senza_scarico](/dbzero/dbops/views/vw_ddt_emessi_senza_scarico) — un presidio che la legge
>
> Approfondimento funzioni:
>
> * [vendite.fn_partite_merce](/dbzero/vendite/funzioni/fn_partite_merce) — la merce partita per riga d'ordine
> * [vendite.fn_ordine_riga_spedita](/dbzero/vendite/funzioni/fn_ordine_riga_spedita) — la riga d'ordine già spedita
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — il ciclo di vita della bolla

---

### 🎯 Scopo Principale

Dice, per ogni stato della bolla, se in quello stato la merce è partita: una riga per stato del vocabolario, con il sì/no `merce_partita`.

---

### La regola: dall'emissione in poi, se non annullata

La merce è partita quando la bolla è arrivata allo stato di emissione o oltre, nell'ordine del vocabolario, e lo stato non è quello d'annullo. Una bolla tornata indietro con un reso resta «partita»: la merce era uscita.

La regola si legge dal vocabolario (la posizione `ordine` rispetto allo stato marcato `emissione`, e la colonna `is_abortito`), non da un elenco di codici: uno stato nuovo fra l'emissione e la consegna entra da solo.

⛔ **Non risponde mai vuoto.** Uno stato senza posizione, o un vocabolario senza stato di emissione, dice «non partita».

---

### ⭐ Sede unica della regola

La leggono le funzioni che chiedono se la merce di un ordine è partita o se una sua riga è già spedita, la lista dei documenti di magazzino aperti e il presidio delle bolle emesse senza scarico. Chi filtra mette `merce_partita` nella condizione, chi distingue la proietta. È una vista e non una funzione perché si incorpora nella query di chi la legge senza chiamate per riga; gira coi diritti di chi legge.

La gemella del reso, `script.vw_stati_doc_reso_merce_rientrata`, applica la stessa regola («dall'emissione in poi, se non annullato») al vocabolario del reso, con un nome che dice l'altra domanda: la merce è rientrata.

---

### Test

`db/pgtap/script/test-vw-stati-doc-ddt-merce-partita-v1.sql` — una riga per stato e mai vuoto, i casi che la regola distingue, lo stato senza posizione, e che i consumatori leggano questa vista invece di una copia della regola.

---

### Note di migrazione

* 2026-10-12 — la regola, scritta in quattro punti e in due forme diverse (anche come elenco di codici), si raccoglie in questa vista, e i quattro punti la leggono.

---

{% include-markdown "signature-core.md" %}
