## 📘 Documentazione Concettuale – Funzione `vendite.fn_ordine_ha_residuo_evasione`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ordini_righe](/dbzero/vendite/tabelle/ordini_righe) — la quantità ordinata
> * [vendite.ordini_righe_fulfillment](/dbzero/vendite/tabelle/ordini_righe_fulfillment) — la quantità evasa
>
> Approfondimento funzioni:
>
> * [vendite.fn_ordine_proietta_stato_evasione](/dbzero/vendite/funzioni/fn_ordine_proietta_stato_evasione) — chi la interroga, per decidere lo stato
> * [vendite.fn_ordine_riga_qta_riconsegna](/dbzero/vendite/funzioni/fn_ordine_riga_qta_riconsegna) — ciò che un reso riapre
> * [script.fn_natura_e_merce](/dbzero/script/funzioni/fn_natura_e_merce) — che cosa è merce

---

### 🎯 Scopo Principale

Dice se un ordine ha ancora merce da evadere: vero se almeno una riga attiva di merce ha un residuo.

È la domanda che separa un ordine evaso in parte da uno evaso.

---

### Il residuo di una riga

```text
residuo = ordinato − evaso + riaperto dai resi
```

Tutto in unità base. L'evaso è la somma dei legami con le righe di bolla. Ciò che i resi riaprono lo calcola una funzione sola, la stessa che usa il controllo sui legami: quando si chiede «resta qualcosa?» e quando si chiede «posso evadere
ancora?» la formula è la stessa.

---

### La riga-onere non ha residuo

Un onere non si evade. La riga conta solo se è merce, secondo la natura **congelata** sulla riga. Così un trasporto non ancora passato in bolla non tiene l'ordine fuori da `EVASO`.

---

### ⭐ Un ciclo che si chiude

```text
ordinati 10, evasi 10                 → residuo 0  → EVASO
3 tornano, da rispedire               → residuo 3  → PARZIALMENTE_EVASO
3 rispediti: evasi 13                 → residuo 0  → EVASO
```

La rispedizione chiude ciò che il reso ha riaperto. Se invece si rinuncia a rispedire, la quota rinunciata non conta più, e l'ordine si chiude lo stesso.

---

### Codici errore

* `E_VALIDAZIONE` — ordine mancante o non positivo.

---

### Test

* `db/pgtap/vendite/test-resi-motore-v1.sql` — il residuo che si riapre col reso.
* `db/pgtap/vendite/test-ordine-onere-evasione-v1.sql` — l'onere non conta.
* `db/pgtap/vendite/test-ddt-righe-evase-dall-ordine-v1.sql` — il residuo dopo una correzione.

---

### Note di migrazione

* 2026-07-13 — il residuo tiene conto dei resi.
* 2026-11-03 — conta solo la merce (brief-db-addebito-trasporto-ordine).

---

{% include-markdown "signature-core.md" %}
