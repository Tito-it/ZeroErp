## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_attivita_fatturabili_guard_fatturato`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.attivita_fatturabili](/dbzero/vendite/tabelle/attivita_fatturabili) — la tabella che protegge
>
> Approfondimento funzioni:
>
> * [vendite.fn_porta_reset_lotto_aperta](/dbzero/vendite/funzioni/fn_porta_reset_lotto_aperta) — la porta del reset del lotto: la GUC e il proprietario
> * [vendite.fn_svuota_fatture_by_ids](/dbzero/vendite/funzioni/fn_svuota_fatture_by_ids) — la pulizia delle fatture, che apre la porta
> * [vendite.fn_libera_attivita_fatturabili](/dbzero/vendite/funzioni/fn_libera_attivita_fatturabili) — rimette in coda l'attività, e non apre la porta da sé
> * [vendite.trgfn_attivita_fatturabili_guard_quantita_immutabile](/dbzero/vendite/funzioni/trgfn_attivita_fatturabili_guard_quantita_immutabile) — la quantità, che segue la commessa

---

### 🎯 Scopo Principale

Blocca la modifica e la cancellazione di un'attività fatturabile che è già dentro una riga di fattura. La scrittura passa solo dalla
porta del reset del lotto.

---

### Una fattura non perde il suo lavoro

Finché l'attività è agganciata a una riga di fattura, ciò che dice è ciò che la fattura dice. Il guard ferma **ogni** modifica, anche
quella che non cambia niente, e la cancellazione: chi vuole rimetterla in coda deve prima svuotare la fattura.

Conta il legame che c'era **prima** della scrittura. Agganciare un'attività libera passa; cambiare riga di fattura a una già agganciata
no.

---

### La porta del reset del lotto

Il guard lascia passare la scrittura quando la **porta del reset del lotto** è aperta. La legge
[`vendite.fn_porta_reset_lotto_aperta`](/dbzero/vendite/funzioni/fn_porta_reset_lotto_aperta), che
risponde sì solo se la GUC `zeroerp.maintenance_reset_lotto_draft` è accesa **e** chi scrive è il
proprietario della tabella.

La aprono solo funzioni che girano coi diritti del proprietario: la pulizia di un lotto, la correzione o
l'eliminazione di una fattura. ⛔ Per l'applicazione la porta è sempre chiusa: accendere la GUC da sé e
scrivere diretta non apre niente.

---

### Codici errore

* `E_RIGA_GIA_FATTURATA` — si modifica o si cancella un'attività legata a una riga di fattura.

---

### Test

* `db/pgtap/vendite/test-porta-reset-lotto-e-fondo-v1.sql` — con la GUC accesa dall'applicazione
  la porta resta chiusa.

---

### Note di migrazione

* 2026-11-25 — la porta del reset si legge da `vendite.fn_porta_reset_lotto_aperta` e chiede anche
  il proprietario; prima bastava la GUC, che l'applicazione poteva accendere da sé
  (brief-db-porte-aperte-dalla-sola-guc, giro 1-7).

---

{% include-markdown "signature-core.md" %}
