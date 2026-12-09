## 📘 Documentazione Concettuale – Funzione `vendite.fn_promo_vincoli_temporali`

> **Ultimo aggiornamento**: 8 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.promo_articoli](/dbzero/vendite/tabelle/promo_articoli) — la promo di cui dice la regola
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_promo_articoli_guard_campi_fermi](/dbzero/vendite/funzioni/trgfn_promo_articoli_guard_campi_fermi) — il guard dei campi fermi, che la legge
> * [vendite.trgfn_promo_articoli_guard_data_driven](/dbzero/vendite/funzioni/trgfn_promo_articoli_guard_data_driven) — il guard delle date nel passato, che la legge
> * [script.fn_capability_promo_articolo](/dbzero/script/funzioni/fn_capability_promo_articolo) — la capability del form, che la legge
> * [vendite.fn_resolve_prezzo_listino_v2](/dbzero/vendite/funzioni/fn_resolve_prezzo_listino_v2) — il resolver, che applica la promo per data
>
> Linee guida:
>
> * [Linee guida SQL](/linee-guida-sql) — §12.2, il predicato della capability è quello del guard

---

### 🎯 Scopo Principale

È **la regola del tempo** di una promo articolo, in una sede sola. Dalle date della promo contro il giorno rende
tre cose:

* lo **stato temporale**;
* le **colonne ferme**, quelle che in quello stato non cambiano più;
* le **date minime** di una data che si può ancora scrivere.

Una promo non ha una colonna di stato: lo stato lo dicono le date, e nessuno lo scrive. La regola prima era
scritta tre volte (nei due guard della promo e nella capability del form); ora la leggono tutti e tre, e il form
propone ciò che il guard accetta.

Il giorno lo passa chi chiama, ed è il giorno operativo (`script.fn_data_operativa`): la regola non legge
l'orologio, e per le stesse date e lo stesso giorno dice sempre la stessa cosa.

---

### Gli stati

| Stato | Quando | Che cosa vuol dire |
| --- | --- | --- |
| FUTURA | prima dell'inizio, o senza date (la promo che nasce) | programmata, non ancora applicata |
| INIZIATA | dall'inizio alla fine, entrambi compresi | in corso: il resolver la applica alle righe nuove |
| SCADUTA | dopo la fine | non più applicata, ma citata dallo snapshot dei prezzi delle righe che l'hanno usata |

La fine è l'ultimo giorno **incluso**: una promo che finisce oggi è ancora iniziata, e diventa scaduta domani.
Per chiudere prima una promo in corso si mette la fine a oggi.

---

### Le colonne ferme

| Stato | Colonne ferme | Ancora modificabili |
| --- | --- | --- |
| FUTURA | nessuna | tutte, con le date minime |
| INIZIATA | codice, articolo, unità di misura, tipo e valore della variazione, inizio, `attivo` | descrizione, fine, `meta` |
| SCADUTA | ogni colonna di dominio | nessuna |

L'ordine delle colonne è quello che il form riceve dalla capability.

---

### Le date minime

| Stato | Inizio | Fine |
| --- | --- | --- |
| FUTURA | dal giorno dopo | dal giorno stesso |
| INIZIATA | nessuna (l'inizio è fermo) | dal giorno stesso |
| SCADUTA | nessuna | nessuna |

Una promo che nasce è futura: le date minime di una promo nuova sono quelle della prima riga. Il guard delle date
le applica a ogni data che si scrive, perché un inizio cambiato arriva fino a lui solo su una promo futura, e una
fine cambiata solo su una promo non scaduta.

---

### Test

* `db/pgtap/vendite/test-promo-vincoli-temporali-v1.sql` — gli stati coi loro bordi, le colonne ferme e le date
  minime; le colonne ferme sono colonne della tabella; la capability rende la regola su una promo costruita in
  ogni stato; il guard rifiuta ogni colonna ferma; i tre lettori chiamano la regola.

---

### Note di migrazione

* 2026-12-08 — nasce: lo stato, le colonne ferme e le date minime escono dal corpo dei due guard della promo e
  della capability, che la leggono.

---

{% include-markdown "signature-core.md" %}
