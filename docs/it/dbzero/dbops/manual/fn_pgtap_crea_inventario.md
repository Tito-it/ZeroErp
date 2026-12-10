## 📘 Documentazione Concettuale – Funzione `dbops.fn_pgtap_crea_inventario`

> **Ultimo aggiornamento**: 10 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.inventari](/dbzero/magazzino/tabelle/inventari) — la riga che la fixture fa nascere
>
> Approfondimento funzioni:
>
> * [magazzino.fn_aggiungi_inventario](/dbzero/magazzino/funzioni/fn_aggiungi_inventario) — il verbo che scrive la riga
> * [dbops.fn_pgtap_apri_area_per_nascita](/dbzero/dbops/funzioni/fn_pgtap_apri_area_per_nascita) — il livello, per il tempo della chiamata
>
> Guide:
>
> * [pgTAP — come si scrive un test](/guide/pgtap-come-si-scrive-un-test) — dove si sceglie una fixture

---

### 🎯 Scopo Principale

Fixture pgTAP: **un inventario in bozza nel magazzino dato**, dal verbo dell'operatore.

---

### ⭐ Passa dal verbo, non dalla tabella

La fixture chiama il verbo, cioè la strada dell'applicazione: quando la tabella è chiusa all'applicazione, il test continua a funzionare. L'area la apre per il tempo della chiamata e la rimette com'era.

I campi facoltativi del verbo (data, descrizione, provenienza) si passano insieme.

---

### ⚠️ La data, se non la passi, è ieri

Un inventario si registra solo quando il suo giorno è finito, e la fixture nasce pronta per essere
registrata: senza `data` prende il giorno prima di oggi, mentre il verbo prenderebbe oggi. Un test
che registra due inventari dello **stesso articolo** passa le due date: a data uguale il secondo è
rifiutato (`E_MAG_REGISTRO_CHIUSO`). Lo stesso vale per un carico che il test scrive dopo: con una data
fino a ieri, su un articolo già contato, è rifiutato.

---

### Test

Non ha un test suo: la presidiano i file che la usano.

---

### Note di migrazione

* 2026-11-23 — nasce quando i pgTAP dei documenti interni smettono di scrivere le tabelle a mano, in vista della chiusura delle tabelle all'applicazione (`brief-db-magazzino-tutte-le-scritture-dal-verbo`).
* 2026-12-10 — senza `data` l'inventario è di ieri (`brief-db-revisione-magazzino`).

---

{% include-markdown "it/dbzero/dbops/_fixture-pgtap.md" %}

---

{% include-markdown "signature-core.md" %}
