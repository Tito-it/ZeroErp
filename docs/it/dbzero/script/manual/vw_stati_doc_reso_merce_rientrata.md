## 📘 Documentazione Concettuale – Vista `script.vw_stati_doc_reso_merce_rientrata`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.stati_doc_reso](/dbzero/config/tabelle/stati_doc_reso) — il vocabolario degli stati del reso, da cui la regola si legge
>
> Approfondimento viste:
>
> * [script.vw_stati_doc_ddt_merce_partita](/dbzero/script/views/vw_stati_doc_ddt_merce_partita) — la gemella della bolla, con la stessa regola
> * [vendite.vw_resi_righe_effettive](/dbzero/vendite/views/vw_resi_righe_effettive) — le righe di reso che contano
> * [vendite.vw_resi_da_riconsegnare](/dbzero/vendite/views/vw_resi_da_riconsegnare) — i resi da riconsegnare
> * [dbops.vw_resi_confermati_senza_carico](/dbzero/dbops/views/vw_resi_confermati_senza_carico) — il presidio dei resi senza carico di magazzino
>
> Guide:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — §7, l'emissione: per il reso è la conferma

---

### 🎯 Scopo Principale

Dice, per ogni stato del reso, se in quello stato la merce è rientrata: una riga per stato del vocabolario, con il sì/no `merce_rientrata`.

---

### La regola: dall'emissione in poi, se non annullato

La merce è rientrata quando il reso è arrivato allo stato di emissione o oltre, nell'ordine del vocabolario, e lo stato non è quello d'annullo. Per il reso l'emissione è la **conferma**: dalla conferma in poi la merce conta come rientrata.

La regola si legge dal vocabolario (la posizione `ordine` rispetto allo stato marcato `emissione`, e la colonna `is_abortito`), non da un codice: uno stato nuovo dopo la conferma entra da solo.

⛔ **Non risponde mai vuoto.** Uno stato senza posizione, o un vocabolario senza stato di emissione, dice «non rientrata».

---

### ⭐ Sede unica della regola

La leggono le viste delle righe di reso effettive e dei resi da riconsegnare, e il presidio dei resi confermati senza carico di magazzino. Chi filtra mette `merce_rientrata` nella condizione, chi distingue la proietta. È una vista perché si incorpora nella query di chi la legge senza chiamate per riga; gira coi diritti di chi legge.

È la gemella di `script.vw_stati_doc_ddt_merce_partita`: stessa regola, applicata al vocabolario del reso, con un nome che dice l'altra domanda.

---

### Test

`db/pgtap/dbops/test-presidi-magazzino-grana-v1.sql` — la risposta sugli stati del reso, uno stato nuovo dopo la conferma che entra da solo, e i lettori che leggono questa vista.

---

{% include-markdown "signature-core.md" %}
