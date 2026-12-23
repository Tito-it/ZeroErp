## 📘 Documentazione Concettuale – Funzione `vendite.fn_fattura_partita_sdi`

> **Ultimo aggiornamento**: 23 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_sdi](/dbzero/vendite/tabelle/fatture_sdi) — i tentativi di invio
>
> Approfondimento funzioni:
>
> * [script.fn_check_fatture_recuperabili](/dbzero/script/funzioni/fn_check_fatture_recuperabili) — la usa per il motivo «partita per lo SDI»
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione)

---

### 🎯 Scopo Principale

Dice se una fattura è partita verso il Sistema di Interscambio. È la sede unica di questa regola: chi deve sapere se
una fattura è ancora «solo nostra» lo chiede qui.

---

### La regola

Una fattura è partita se ha almeno un tentativo di invio che non è più «da inviare»: inviato, consegnato o scartato.
Anche lo scarto conta: il file è uscito, e il numero fuori è noto.

Un tentativo ancora da inviare non conta: è preparato, ma non è uscito niente.

⛔ Un tentativo di cui non si riesce a leggere lo stato conta come partito. Nel dubbio la fattura non si tocca.

---

### Codici errore

Nessuno: risponde vero o falso.

---

### Test

* `vendite/test-recupero-fatture-domanda-v1.sql` — il tentativo da inviare non ferma il recupero, quello inviato sì.

---

### Note di migrazione

* 2026-12-23 — nasce, con la domanda della procedura di recupero dei numeri.

---

{% include-markdown "signature-core.md" %}
