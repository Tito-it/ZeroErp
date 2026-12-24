## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_fatture_sdi_guard_partito_non_torna`

> **Ultimo aggiornamento**: 24 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_sdi](/dbzero/vendite/tabelle/fatture_sdi) — dove è montato
>
> Approfondimento funzioni:
>
> * [vendite.fn_fattura_partita_sdi](/dbzero/vendite/funzioni/fn_fattura_partita_sdi) — che cosa vuol dire «partita»
> * [vendite.trgfn_fatture_sdi_guard_fattura_numerata](/dbzero/vendite/funzioni/trgfn_fatture_sdi_guard_fattura_numerata) — l'altro guard dei tentativi
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione)

---

### 🎯 Scopo Principale

Un tentativo di invio allo SDI **partito non torna indietro**: non si cancella, e non torna «da inviare».

---

### Perché

Che una fattura è partita si legge dai suoi tentativi, e una fattura non partita si può recuperare: il suo numero si
libera. Un tentativo partito che sparisce, o che torna «da inviare», farebbe sembrare mai uscita una fattura il cui
numero fuori è noto.

---

### La regola

* Il tentativo ancora «da inviare» si cancella e cambia stato liberamente.
* Il tentativo in ogni altro stato, compreso uno che non si riesce a leggere, non si cancella e non torna «da
  inviare».
* Fra gli stati partiti si passa: in invio, inviata, consegnata, scartata.

Dopo uno scarto la fattura si rimanda con un tentativo **nuovo**: quello scartato resta com'è.

⭐ Non c'è una porta. Il recupero e la pulizia cancellano solo tentativi ancora da inviare.

L'altra metà dell'identità di un tentativo, la fattura e il numero del tentativo, è ferma per un lucchetto di
colonna.

---

### Codici errore

* `E_SDI_TENTATIVO_PARTITO_NON_TORNA` — conflitto di stato.

---

### Test

* `db/pgtap/vendite/test-fatture-sdi-guard-v1.sql`.

---

### Note di migrazione

* 2026-12-24 — nasce.

---

{% include-markdown "signature-core.md" %}
