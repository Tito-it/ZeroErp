## 📘 Documentazione Concettuale – Vista `vendite.vw_preventivi_smistamento`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento viste:
>
> * [vendite.vw_preventivi_smistamento_righe](/dbzero/vendite/views/vw_preventivi_smistamento_righe) — riga per riga: da lì vengono i conti
>
> Approfondimento funzioni:
>
> * [vendite.fn_preventivo_proietta_stato_smistamento](/dbzero/vendite/funzioni/fn_preventivo_proietta_stato_smistamento) — chi decide davvero quando il preventivo è evaso
>
> Guide:
>
> * [Gestione preventivi](/guide/gestione-preventivi) — lo smistamento e il pannello

---

### 🎯 Scopo Principale

Conta, per ogni preventivo, a che punto è lo smistamento delle sue righe: quante sono merce e quante servizi, quante sono andate in un ordine
o in commessa, quante restano.

Serve al pannello dello smistamento, per l'avanzamento «quante smistate su quante».

---

### Che cosa si conta

* Solo le righe **attive**.
* Merce e servizi si distinguono dalla destinazione della riga. Una riga senza natura conta fra i servizi.
* Ogni riga ha un solo stato di smistamento, quello della vista delle righe.

---

### ⚠️ I conti del ramo commessa si contengono

Una riga fatturata conta anche fra le emesse, e una emessa anche fra quelle in commessa. Ogni numero risponde a «quante sono arrivate almeno
fin qui»: **non si sommano** fra loro.

Le righe andate in un ordine hanno un conto solo: la loro fatturazione segue l'ordine e la bolla.

---

### ⚠️ Che cosa oggi non copre

* **Zero righe residue non è la stessa domanda di «preventivo evaso».** Qui è residua ogni riga attiva che non è in un ordine né in commessa.
  Lo stato del preventivo si decide invece sulle righe che si possono ancora smistare, e fra i servizi quelle con quantità o prezzo negativo
  non ci sono. Con una riga così il preventivo diventa evaso e il pannello mostra ancora una riga residua, che non si chiuderà mai (PR-7).

---

### Test

* `db/pgtap/vendite/test-vw-preventivi-smistamento-v1.sql` — i contatori per ramo e il residuo.
* `db/pgtap/rls/test-rls-viste-security-invoker.sql` — il perimetro di chi legge.

---

### Note di migrazione

* 2026-06-12 — prende il posto di `vw_preventivi_stato_fatturazione`, con la distinzione fra merce e servizi.

---

{% include-markdown "signature-core.md" %}
