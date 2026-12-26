## 📘 Documentazione Concettuale – Funzione `vendite.fn_riporta_fatture_in_bozza`

> **Ultimo aggiornamento**: 25 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [vendite.fn_svuota_fatture_by_ids](/dbzero/vendite/funzioni/fn_svuota_fatture_by_ids) — il nucleo dello svuotamento
> * [vendite.fn_recupera_numeri_fatture](/dbzero/vendite/funzioni/fn_recupera_numeri_fatture) — il recupero dei numeri, che la chiama
> * [vendite.fn_cleanup_fatture_conservando](/dbzero/vendite/funzioni/fn_cleanup_fatture_conservando) — la pulizia che conserva qualche fattura, che la chiama
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — il recupero dei numeri e le vie d'uscita da un lotto

---

### 🎯 Scopo Principale

Riporta un gruppo di fatture a **bozze vuote**, tenendo la testata e il suo posto nel lotto:

1. scrive lo stato iniziale. Viene per primo, perché un fondo non si resetta su una fattura congelata;
2. svuota le fatture col nucleo comune, con la regola `RECUPERO`;
3. rimette la riga del legame col lotto com'era alla nascita della fattura.

Il gruppo si passa **intero**: una nota di credito e la sua fattura, svuotate a pezzi, si fermerebbero a vicenda.

---

### Chi la chiama

È **riservata al proprietario**: l'applicazione non la può eseguire. Non chiede permessi e non guarda il perimetro: ci
arriva solo chi è già passato da un verbo. Le fatture devono arrivare senza numero e senza tentativi SDI: lo pretende il
nucleo.

---

### Output

Tre contatori: righe cancellate, attività liberate, attività di commessa rimesse da emettere.

---

### Test

* `vendite/test-recupera-numeri-fatture-v1.sql` — il ritorno in bozza dentro il recupero.
* `vendite/test-annulla-lotto-dopo-recupero-v1.sql` — dentro le tre porte del reset.

---

{% include-markdown "signature-core.md" %}
