## 📘 Documentazione Concettuale – Funzione `vendite.fn_ddt_conferma_vendita`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt](/dbzero/vendite/tabelle/ddt) — la bolla, che porta il segno: quando e chi
>
> Approfondimento viste:
>
> * [vendite.vw_ddt_vendita_azioni](/dbzero/vendite/views/vw_ddt_vendita_azioni) — il pulsante, e perché è spento
>
> Approfondimento funzioni:
>
> * [vendite.fn_check_ddt_vendita_confermabile](/dbzero/vendite/funzioni/fn_check_ddt_vendita_confermabile) — quando si può confermare
> * [vendite.fn_ddt_vendita_confermata](/dbzero/vendite/funzioni/fn_ddt_vendita_confermata) — se la vendita della bolla è confermata
> * [vendite.fn_ordine_conferma_vendita](/dbzero/vendite/funzioni/fn_ordine_conferma_vendita) — il gemello dell'ordine
> * [script.fn_check_ddt_emittibile](/dbzero/script/funzioni/fn_check_ddt_emittibile) — il freno che questo verbo toglie
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — la bolla al cliente sospeso
> * [Negozio dell'area clienti](/guide/negozio-area-clienti) — da dove viene la regola

---

### 🎯 Scopo Principale

Un operatore conferma la vendita di una bolla senza ordine, e la bolla si può emettere anche se il cliente è sospeso. Sulla bolla restano scritti il momento e chi è stato.

Restituisce l'id della bolla.

---

### A che cosa serve

A un cliente sospeso la merce non parte finché qualcuno non dice che la vendita si fa lo stesso. Senza quel segno l'emissione si ferma (`E_DDT_VENDITA_DA_CONFERMARE`).

La conferma toglie **questo** freno e nessun altro. Non riattiva il cliente, non vale per le altre bolle, e non basta per un cliente ancora da verificare, che ha un freno suo.

Si può confermare anche se il cliente non è sospeso: non cambia niente oggi, e vale se lo diventa prima dell'emissione.

---

### ⭐ La bolla nata da un ordine si conferma sull'ordine

Se le righe della bolla evadono righe d'ordine, il segno che conta è quello dell'ordine, e di tutti gli ordini se sono più d'uno. Qui la conferma è rifiutata: scriverla sulla bolla non
sbloccherebbe niente.

---

### Quando si può

Solo in bozza, e una volta sola. Il freno agisce all'emissione: su una bolla già emessa, o annullata, non c'è niente da sbloccare.

Serve l'azione `emetti_ordine`, la stessa dell'ordine: confermare una vendita è la stessa decisione, che la bolla abbia un ordine o no. Il permesso non è fra i motivi che spengono il pulsante:
a chi non lo ha il verbo risponde di no.

---

### ⚠️ Che cosa oggi non copre

* **Il segno non ha una porta.** L'applicazione può scrivere le due colonne direttamente, senza il permesso, fuori dalla bozza o col nome di un altro. Permesso e regole valgono
  per chi passa da questo verbo. (DD-3)

---

### Codici errore

* `E_PERMESSO_NEGATO` — manca l'azione `emetti_ordine`.
* `E_DDT_NOT_FOUND` — la bolla non c'è, o è di un'azienda fuori dal perimetro.
* `E_DDT_VENDITA_SI_CONFERMA_SULL_ORDINE` — la bolla evade un ordine.
* `E_ORDINE_VENDITA_GIA_CONFERMATA` — la vendita è già confermata.
* `E_DDT_VENDITA_NON_IN_BOZZA` — la bolla è già emessa o annullata.

---

### Test

* `db/pgtap/shop/test-negozio-freno-bolla-v1.sql` — il freno, la conferma sull'ordine e sulla bolla, i rifiuti.

---

{% include-markdown "signature-core.md" %}
