## 📘 Documentazione Concettuale – Funzione `vendite.fn_ordine_conferma_vendita`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ordini](/dbzero/vendite/tabelle/ordini) — l'ordine, che porta il segno: quando e chi
>
> Approfondimento viste:
>
> * [vendite.vw_ordini_vendita_azioni](/dbzero/vendite/views/vw_ordini_vendita_azioni) — il pulsante, e perché è spento
>
> Approfondimento funzioni:
>
> * [vendite.fn_check_ordine_vendita_confermabile](/dbzero/vendite/funzioni/fn_check_ordine_vendita_confermabile) — quando si può confermare
> * [script.fn_check_ddt_emittibile](/dbzero/script/funzioni/fn_check_ddt_emittibile) — il freno che questo verbo toglie
> * [vendite.fn_ddt_conferma_vendita](/dbzero/vendite/funzioni/fn_ddt_conferma_vendita) — il gemello, per la bolla senza ordine
>
> Guide:
>
> * [Gestione ordini](/guide/gestione-ordini) — «Conferma la vendita» a un cliente sospeso
> * [Negozio dell'area clienti](/guide/negozio-area-clienti) — da dove viene la regola

---

### 🎯 Scopo Principale

Un operatore conferma la vendita di un ordine, e le bolle dell'ordine si possono emettere anche se il cliente è sospeso. Sull'ordine restano scritti il momento e chi è stato.

Restituisce l'id dell'ordine.

---

### A che cosa serve

Un ordine a un cliente sospeso nasce e si conferma come ogni altro. A fermarsi è la **bolla**: non si emette finché qualcuno non dice che la vendita si fa lo stesso (`E_DDT_VENDITA_DA_CONFERMARE`).

La conferma toglie **questo** freno e nessun altro. Non riattiva il cliente, non vale per gli altri ordini, e non basta per un cliente ancora da verificare, che ha un freno suo. Vale per tutte le bolle dell'ordine, presenti e future.

Se una bolla evade più ordini, il segno serve su tutti.

Si può confermare anche se il cliente non è sospeso: non cambia niente oggi, e vale se lo diventa prima dell'emissione.

---

### ⚠️ Non è la conferma dell'ordine

Confermare **l'ordine** è il passaggio da bozza a `CONFERMATO`, e lo fa il verbo di stato. Confermare **la vendita** è un segno a parte, che non cambia lo stato. I due gesti sono indipendenti, e chiedono la stessa azione.

---

### Quando si può

In ogni stato dell'ordine tranne l'annullato, e una volta sola. Su un ordine annullato non ci sono bolle da sbloccare.

Serve l'azione `emetti_ordine`, e si controlla per prima. Il permesso non è fra i motivi che spengono il pulsante: a chi non lo ha il verbo risponde di no.

La regola sta in [vendite.fn_check_ordine_vendita_confermabile](/dbzero/vendite/funzioni/fn_check_ordine_vendita_confermabile), la stessa del pulsante. Un ordine che non c'è e uno di un'altra azienda rispondono uguale.

---

### ⚠️ Che cosa oggi non copre

* **Il segno non ha una porta.** L'applicazione può scrivere le due colonne direttamente, senza il permesso, su un ordine annullato o col nome di un altro. Permesso e regole valgono per chi passa da questo verbo. (DD-3)

---

### Codici errore

* `E_PERMESSO_NEGATO` — manca l'azione `emetti_ordine`.
* `E_ORD_NOT_FOUND` — l'ordine non c'è, o è di un'azienda fuori dal perimetro.
* `E_ORDINE_VENDITA_GIA_CONFERMATA` — la vendita è già confermata.
* `E_ORDINE_VENDITA_ORDINE_ANNULLATO` — l'ordine è annullato.

---

### Test

* `db/pgtap/shop/test-negozio-freno-bolla-v1.sql` — il freno, la conferma sull'ordine e sulla bolla, i rifiuti.

---

{% include-markdown "signature-core.md" %}
