## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_contratti_normalize`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti](/dbzero/vendite/tabelle/contratti) — la tabella su cui è montato
>
> Approfondimento funzioni:
>
> * [script.fn_data_operativa](/dbzero/script/funzioni/fn_data_operativa) — il giorno operativo dell'azienda

---

### 🎯 Scopo Principale

Alla nascita di un contratto che ha un numero, mette la data di oggi se la data è vuota. Il giorno è quello operativo dell'azienda, e una data indicata non si tocca.

---

### ⚠️ Oggi serve solo a chi manda una data vuota

La colonna della data ha già lo stesso giorno come default, e non ammette un vuoto. Chi **non** indica la data non ha bisogno del trigger. Resta utile a un caso: chi la manda esplicitamente vuota, che senza il trigger riceverebbe un errore (OC-33).

È montato anche sulle modifiche, ma lì non fa niente.

---

### Test

Nessun test lo presidia.

---

{% include-markdown "signature-core.md" %}
