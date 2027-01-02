## 📘 Documentazione Concettuale – Vista `vendite.vw_dash_fatturazione_ddt`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt](/dbzero/vendite/tabelle/ddt) — la bolla
> * [vendite.ordini_righe_fulfillment](/dbzero/vendite/tabelle/ordini_righe_fulfillment) — da quale ordine viene una riga di bolla
> * [config.causali_trasporto](/dbzero/config/tabelle/causali_trasporto) — quali causali si fatturano
> * [config.motivi_fermo](/dbzero/config/tabelle/motivi_fermo) — la classe di ogni motivo
>
> Approfondimento viste:
>
> * [vendite.vw_dash_fatturazione_documenti](/dbzero/vendite/views/vw_dash_fatturazione_documenti) — l'unione delle aree, da cui si legge
> * [vendite.vw_dash_fatturazione_ordini](/dbzero/vendite/views/vw_dash_fatturazione_ordini) — l'ordine, che porta solo ciò che resta da spedire
> * [vendite.vw_partite_merce](/dbzero/vendite/views/vw_partite_merce) — quanti pezzi sono davvero da fatturare
>
> Approfondimento funzioni:
>
> * [script.fn_imponibile_riga](/dbzero/script/funzioni/fn_imponibile_riga) — la formula del valore
> * [vendite.fn_list_ddt_da_pushare](/dbzero/vendite/funzioni/fn_list_ddt_da_pushare) — le bolle da mandare in commessa, con lo stesso criterio
>
> Guide:
>
> * [Cruscotti fatturazione](/guide/cruscotti-fatturazione) — i motivi di bolle e resi
> * [Gestione DDT](/guide/gestione-ddt) — la bolla e la fatturazione

---

### 🎯 Scopo Principale

Le bolle nei cruscotti della fatturazione: quali portano un valore che deve ancora diventare fattura, e perché sono ferme.

---

### ⚠️ Solo le bolle che fattureranno davvero

| Bolla | C'è? | Perché |
| --- | --- | --- |
| di un ordine che fattura alla **spedizione** o alla **consegna** | sì | è lei che porta alla fattura |
| **senza ordine**, con una causale che si fattura | sì | fattura in proprio |
| di un ordine che fattura alla **conferma** | no | ha già fatturato l'ordine |
| con una **causale che non si fattura** | no | la merce viaggia, ma non c'è una vendita |

Senza la terza esclusione quelle bolle resterebbero segnalate per sempre, con un'azione che il sistema rifiuta, e la stessa merce si conterebbe due
volte: sull'ordine e sulla bolla.

È lo stesso criterio con cui si scelgono le bolle da mandare in commessa.

---

### «In viaggio» non è «in ritardo»

| Situazione | Motivo | Classe |
| --- | --- | --- |
| tutta in commessa, o annullata | nessuno | — |
| in bozza | `DOC_BOZZA` | fisiologico |
| non ancora allo stato che fattura | `IN_TRANSITO` | fisiologico |
| da quello stato in poi, non è andata in commessa | `PUSH_NON_ESEGUITO` | recuperabile |
| da quello stato in poi, ci è andata solo in parte | `PUSH_PARZIALE` | recuperabile |

Lo stato che fattura è quello scelto sull'ordine; per una bolla senza ordine è la **spedizione**. Merce in viaggio non è arretrato, e per questo una bolla non
compare nel backlog finché non arriva a quello stato.

---

### Il valore della bolla

La bolla non ha un totale in testata: il valore si somma riga per riga, con lo sconto della riga. Il prezzo è quello della riga di bolla e, se manca, quello della
riga d'ordine che evade: sono proprio le righe nate da un ordine a non averlo.

Una riga senza prezzo, o senza quantità, non dà nessun valore: non vale zero.

⚠️ Questa vista misura il **valore** fermo di un documento. Quanti pezzi siano davvero da fatturare lo dice la partita di merce.

La data di riferimento è quella della bolla: una data di spedizione effettiva non c'è, e quella di consegna è solo prevista.

---

### ⚠️ Che cosa oggi non copre

* **Lo sconto di riga non arriva in commessa.** Qui il valore è scontato, ma l'invio manda in commessa il prezzo **pieno**, e la fattura nasce da quello. Una riga da 100
  con il 10% di sconto vale 90 in questa vista e 100 fra le commesse. Nessun errore lo segnala (TR-1).

---

### Per ordinare per numero

Anno, serie e progressivo sono quelli della bolla. Il progressivo è il numero nudo del registro: il codice come testo non dà l'ordine quando le cifre
aumentano.

---

### Chi vede che cosa

Ogni operatore vede le bolle delle sue aziende.

---

### Test

* `db/pgtap/vendite/test-vw-dash-fatturazione-ddt-v1.sql` — quali bolle ci sono, i motivi, il valore.

---

### Note di migrazione

* 2026-07-18 — nasce come sesta area dei cruscotti.
* 2026-09-28 — la formula del valore passa nella sua sede unica.

---

{% include-markdown "signature-core.md" %}
