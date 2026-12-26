## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_fatture_sdi_guard_fattura_numerata`

> **Ultimo aggiornamento**: 24 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_sdi](/dbzero/vendite/tabelle/fatture_sdi) — dove è montato
> * [config.stati_sdi](/dbzero/config/tabelle/stati_sdi) — gli stati di un tentativo
>
> Approfondimento funzioni:
>
> * [vendite.fn_recupera_numeri_fatture](/dbzero/vendite/funzioni/fn_recupera_numeri_fatture) — la procedura che toglie il numero
> * [vendite.fn_fattura_partita_sdi](/dbzero/vendite/funzioni/fn_fattura_partita_sdi) — che cosa vuol dire «partita»
> * [vendite.trgfn_fatture_sdi_guard_partito_non_torna](/dbzero/vendite/funzioni/trgfn_fatture_sdi_guard_partito_non_torna) — l'altro guard dei tentativi
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione)

---

### 🎯 Scopo Principale

Un tentativo di invio allo SDI **parte solo da una fattura numerata**. Un tentativo che nasce, o passa, in uno stato
diverso da «da inviare» su una fattura senza numero è rifiutato.

---

### Perché

La procedura di recupero libera il numero di una fattura che non è mai partita, e lo fa bloccando fatture e
tentativi. Resta scoperto il verso opposto: un tentativo che parte **mentre** il numero viene tolto, o dopo. Sarebbe
un file in viaggio verso lo SDI con un numero che il registro ha già ridato.

---

### La regola

* Stato «da inviare»: passa sempre. Il file non è uscito.
* Ogni altro stato, compreso uno che non si riesce a leggere: la fattura deve avere il numero.

In modifica giudica solo quando cambia lo stato.

---

### ⭐ La gara col recupero

Quando un tentativo **nasce** già partito, il guard non si limita a leggere il numero: aspetta chi lo sta togliendo
e rilegge. Se il recupero chiude per primo, il tentativo è rifiutato.

Quando un tentativo esistente **cambia stato**, la gara la decide la riga del tentativo: se il recupero arriva
prima, il tentativo non c'è più e la modifica non trova niente da modificare. Per chi invia vuol dire: la fattura è
stata recuperata, il file non si spedisce.

⚠️ Questa gara chiede due sessioni e non si prova in un test: il test presidia la forma del guard.

---

### Diritti

Legge la fattura coi diritti del proprietario, come una chiave esterna: chi scrive il tentativo può non vederla. Ne
esce solo «ha il numero».

---

### Codici errore

* `E_SDI_TENTATIVO_FATTURA_SENZA_NUMERO` — conflitto di stato: si ricarica, e il file non si spedisce.

---

### Test

* `db/pgtap/vendite/test-fatture-sdi-guard-v1.sql`.

---

### Note di migrazione

* 2026-12-24 — nasce.

---

{% include-markdown "signature-core.md" %}
