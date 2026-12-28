## 📘 Documentazione Concettuale – Funzione `script.fn_pgtap_registro_fattura`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — i registri di fatturazione
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_fatture_guard_registro_emittente](/dbzero/vendite/funzioni/trgfn_fatture_guard_registro_emittente) — il guard che pretende la coerenza
> * [vendite.fn_get_registro_id](/dbzero/vendite/funzioni/fn_get_registro_id) — il registro vero, per chi prova quello
> * [dbops.fn_pgtap_crea_fattura](/dbzero/dbops/funzioni/fn_pgtap_crea_fattura) — la fixture della fattura, che la usa
>
> Guide:
>
> * [Come si scrive un test pgTAP](/guide/pgtap-come-si-scrive-un-test) — come si costruisce una fixture

---

### 🎯 Scopo Principale

Dà a un test un registro di fatturazione dell'azienda giusta, e lo crea se quell'azienda non ne ha uno adatto. Serve solo ai pgTAP.

---

### ⭐ Un registro qualunque non va bene

Una fattura e il suo registro devono essere della stessa azienda, e un guard lo controlla. Un test che prendesse il primo
registro che trova passerebbe o fallirebbe secondo i dati della macchina. Senza un'azienda indicata si usa quella
dell'operatore del test, la stessa che le fixture mettono sulla fattura.

---

### ⚠️ Salta il registro standard

Quello che nasce con l'azienda ha il limite vero sui giorni di emissione, mentre le fixture datano i documenti nel
passato: cadrebbero su una regola che non stanno provando. Il registro creato qui ha un limite larghissimo.

Per questo non va usata per provare il limite di emissione, né per provare una fattura col registro di un'altra azienda:
quei casi il test se li costruisce.

Senza un'azienda, né indicata né dell'operatore, si ferma con un messaggio.

---

{% include-markdown "signature-core.md" %}
