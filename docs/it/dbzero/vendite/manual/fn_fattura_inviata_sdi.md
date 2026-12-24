## 📘 Documentazione Concettuale – Funzione `vendite.fn_fattura_inviata_sdi`

> **Ultimo aggiornamento**: 24 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_sdi](/dbzero/vendite/tabelle/fatture_sdi) — i tentativi di invio
> * [config.stati_sdi](/dbzero/config/tabelle/stati_sdi) — gli stati di un tentativo
>
> Approfondimento funzioni:
>
> * [vendite.fn_fattura_partita_sdi](/dbzero/vendite/funzioni/fn_fattura_partita_sdi) — la domanda vicina, che sbaglia dal lato opposto
> * [script.fn_motivo_stampa_non_spedibile](/dbzero/script/funzioni/fn_motivo_stampa_non_spedibile) — ne fa il motivo che ferma la mail
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione)

---

### 🎯 Scopo Principale

Dice se una fattura è stata **inviata** al Sistema di Interscambio. È la sede unica di questa regola.

---

### La regola

Una fattura è inviata se il suo **ultimo** tentativo è nello stato «inviata» o «consegnata».

* Lo scarto non è un invio. Dopo uno scarto la fattura si corregge e si rimanda con un tentativo nuovo: finché quello
  non esce, la fattura non è inviata.
* «Da inviare» e «in invio» non lo sono ancora.

⛔ Uno stato che non si riesce a leggere, o uno stato aggiunto al vocabolario, **non** conta come inviato. Nel dubbio
la fattura non è inviata.

---

### ⭐ «Partita» e «inviata» non sono la stessa domanda

| Domanda | Risponde sì quando | A che cosa serve | Nel dubbio |
| --- | --- | --- | --- |
| partita | c'è un tentativo che non è più «da inviare» | a non liberare il numero | sì |
| inviata | l'ultimo tentativo è inviato o consegnato | a spedire il PDF al cliente | no |

Fra le due c'è la fattura partita e non ancora inviata (in invio, o scartata): il suo numero non si libera, e il suo
PDF non si spedisce.

---

### Codici errore

Nessuno: risponde vero o falso. Fattura assente o senza tentativi: falso.

---

### Test

* `db/pgtap/vendite/test-fatture-sdi-guard-v1.sql` — tutto il percorso di un tentativo, lo scarto e il tentativo
  nuovo.

---

### Note di migrazione

* 2026-12-24 — nasce col motivo che ferma la mail di una fattura non ancora inviata.

---

{% include-markdown "signature-core.md" %}
