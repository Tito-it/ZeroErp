## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_preventivi_normalize`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi](/dbzero/vendite/tabelle/preventivi) — la tabella su cui è montato
>
> Approfondimento funzioni:
>
> * [script.fn_data_operativa](/dbzero/script/funzioni/fn_data_operativa) — la data di oggi
> * [vendite.trgfn_preventivi_gen_codice](/dbzero/vendite/funzioni/trgfn_preventivi_gen_codice) — il numero, che arriva prima

---

### 🎯 Scopo Principale

Dà la data di oggi a un preventivo che nasce con la data dichiarata vuota.

Una data indicata non si tocca.

---

### Quando serve davvero

La colonna della data ha già un valore predefinito, la data operativa: chi non la nomina la riceve da lì. Il trigger copre solo chi la
nomina e la lascia vuota.

Chiede anche che il numero ci sia, ma a quel punto c'è sempre: glielo ha appena dato il trigger che genera il codice, che scatta prima.

Sulle modifiche è montato ma non fa niente.

---

{% include-markdown "signature-core.md" %}
