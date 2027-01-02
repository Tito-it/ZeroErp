## 📘 Documentazione Concettuale – Funzione `vendite.fn_get_anno_registro`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.registri_fatturazione_progressivi](/dbzero/vendite/tabelle/registri_fatturazione_progressivi) — i contatori, che hanno un anno loro
>
> Approfondimento funzioni:
>
> * [vendite.fn_get_next_progressivo](/dbzero/vendite/funzioni/fn_get_next_progressivo) — sceglie l'anno del contatore
> * [vendite.fn_assegna_numero_documento](/dbzero/vendite/funzioni/fn_assegna_numero_documento) — scrive l'anno sul documento
>
> Guide:
>
> * [Numerazione dei documenti e codici automatici](/guide/numerazione-documenti-e-codici) — «L'anno viene dalla data del documento»

---

### 🎯 Scopo Principale

Dice l'anno di un documento numerato: l'anno solare della sua data.

Vale per ogni documento, con qualunque politica di azzeramento del registro. Senza data non c'è anno: la risposta è vuota.

---

### ⚠️ Due cose si chiamano «anno»

* L'anno del **documento** è questo, ed è quello che si scrive sul documento.
* L'anno del **contatore** lo sceglie il motore, leggendo la politica del registro. Con l'azzeramento annuale coincide con
  questo; con la numerazione continua vale zero, perché il contatore è uno solo.

Per questo la funzione non riceve il registro: la politica si legge dove serve, e qui non serve.

---

### ⭐ La data del documento, non il giorno in cui si scrive

Un documento datato 31 dicembre ed emesso a gennaio è dell'anno vecchio, e si numera lì. Ricavare l'anno dal giorno
corrente lo metterebbe nel sezionale sbagliato.

---

### Codici errore

Nessuno.

---

### Test

* `db/pgtap/vendite/test-documenti-numerazione-trasloco-v1.sql` — l'anno segue la data del documento, non quella
  dell'inserimento.

---

{% include-markdown "signature-core.md" %}
