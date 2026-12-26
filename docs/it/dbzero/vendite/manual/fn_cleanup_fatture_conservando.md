## 📘 Documentazione Concettuale – Funzione `vendite.fn_cleanup_fatture_conservando`

> **Ultimo aggiornamento**: 25 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [vendite.fn_annulla_lotto_da_draft](/dbzero/vendite/funzioni/fn_annulla_lotto_da_draft) · [vendite.fn_riporta_lotto_a_draft](/dbzero/vendite/funzioni/fn_riporta_lotto_a_draft) · [vendite.fn_elimina_fattura_da_lotto](/dbzero/vendite/funzioni/fn_elimina_fattura_da_lotto) — i tre verbi del reset
> * [vendite.fn_fatture_da_conservare](/dbzero/vendite/funzioni/fn_fatture_da_conservare) — dice quali fatture conservare
> * [vendite.fn_riporta_fatture_in_bozza](/dbzero/vendite/funzioni/fn_riporta_fatture_in_bozza) — lo svuotamento che tiene la testata
> * [vendite.fn_cleanup_fatture_by_ids](/dbzero/vendite/funzioni/fn_cleanup_fatture_by_ids) — la pulizia che cancella
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — il recupero dei numeri e le vie d'uscita da un lotto

---

### 🎯 Scopo Principale

È la pulizia di un gruppo di fatture in cui qualcuna si conserva. È il lavoro in comune delle tre porte del reset.

* Senza fatture da conservare è la pulizia di sempre.
* Se ce ne sono, prima svuota **tutto il gruppo** tenendo le testate, poi cancella le altre. Si svuota tutto insieme
  perché una nota di credito e la sua fattura possono stare una fra le conservate e una fra le altre.

Se la fattura conservata resta nel lotto o ne esce, lo decide il verbo che chiama.

---

### ⚠️ Il giro si libera una volta sola

Il marchio del giro libera anche le attività agganciate al lotto che non sono mai diventate riga. Dopo lo svuotamento la
pulizia non lo riceve più: il marchio di emissione resta scritto sull'attività libera, e un secondo passaggio la
conterebbe due volte.

---

### Chi la chiama

È **riservata al proprietario**: l'applicazione non la può eseguire. Non chiede permessi e non guarda il perimetro.

---

### Output

Fatture cancellate (le conservate non contano), righe cancellate, attività liberate, attività di commessa rimesse da
emettere.

---

### Test

* `vendite/test-annulla-lotto-dopo-recupero-v1.sql` — il gruppo misto, la nota di credito interna, l'attività contata una
  volta sola.

---

{% include-markdown "signature-core.md" %}
