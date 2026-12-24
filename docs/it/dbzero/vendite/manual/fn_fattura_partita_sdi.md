## 📘 Documentazione Concettuale – Funzione `vendite.fn_fattura_partita_sdi`

> **Ultimo aggiornamento**: 24 dicembre 2026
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
> * [vendite.fn_fattura_inviata_sdi](/dbzero/vendite/funzioni/fn_fattura_inviata_sdi) — la domanda vicina: «inviata»
> * [vendite.trgfn_fatture_sdi_guard_partito_non_torna](/dbzero/vendite/funzioni/trgfn_fatture_sdi_guard_partito_non_torna) — un tentativo partito non torna indietro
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

Una fattura è partita se ha almeno un tentativo di invio che non è più «da inviare»: in invio, inviato, consegnato o
scartato. Anche lo scarto conta: il file è uscito, e il numero fuori è noto. E conta «in invio», che si scrive prima
di chiamare lo SDI: se la chiamata resta senza risposta, la fattura risulta partita.

Un tentativo ancora da inviare non conta: è preparato, ma non è uscito niente.

⛔ Un tentativo di cui non si riesce a leggere lo stato conta come partito. Nel dubbio la fattura non si tocca.

⭐ La risposta non torna indietro: un tentativo partito non si cancella e non torna «da inviare».

---

### Codici errore

Nessuno: risponde vero o falso.

---

### Test

* `vendite/test-recupero-fatture-domanda-v1.sql` — il tentativo da inviare non ferma il recupero, quello inviato sì.
* `vendite/test-fatture-sdi-guard-v1.sql` — partita e inviata lungo il percorso di un tentativo.

---

### Note di migrazione

* 2026-12-23 — nasce, con la domanda della procedura di recupero dei numeri.
* 2026-12-24 — il corpo non cambia; entra nel vocabolario lo stato «in invio», che conta come partito.

---

{% include-markdown "signature-core.md" %}
