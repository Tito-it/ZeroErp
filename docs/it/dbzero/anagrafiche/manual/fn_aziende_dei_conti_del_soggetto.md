## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_aziende_dei_conti_del_soggetto`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — i conti del soggetto, per ruolo
> * [anagrafiche.emittenti_fiscali_billing_account](/dbzero/anagrafiche/tabelle/emittenti_fiscali_billing_account) — l'azienda di ogni conto
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_check_verifica_soggetto](/dbzero/anagrafiche/funzioni/fn_check_verifica_soggetto) — un conto dell'azienda di chi verifica
> * [anagrafiche.fn_check_correzione_id_fiscale](/dbzero/anagrafiche/funzioni/fn_check_correzione_id_fiscale) — tutti i conti dell'azienda di chi corregge
> * [script.fn_scope_ef_whitelist_via_sr](/dbzero/script/funzioni/fn_scope_ef_whitelist_via_sr) — il controllo del perimetro che i lettori applicano
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — la verifica del soggetto e la finestra di correzione

---

### 🎯 Scopo Principale

`anagrafiche.fn_aziende_dei_conti_del_soggetto` elenca i billing account di un soggetto, di qualunque suo ruolo,
ciascuno con l'azienda del suo collegamento: è il percorso unico delle domande sul perimetro del soggetto.

È **riservata al proprietario**: l'applicazione non la esegue per nome, e ci arriva solo attraverso le due check sul perimetro del soggetto, la verifica e la correzione dell'identificativo fiscale.

---

### Il percorso, non la domanda

La funzione non dice se un'azienda è nel perimetro di qualcuno: dà le coppie billing account e azienda, e ogni
lettore ci applica il controllo del perimetro con la sua misura.

* `anagrafiche.fn_check_verifica_soggetto` chiede se **almeno un** conto è dell'azienda di chi verifica.
* `anagrafiche.fn_check_correzione_id_fiscale` chiede se **tutti** i conti lo sono.

Così il cammino dal soggetto ai suoi conti e alle loro aziende è scritto una volta.

---

### Il collegamento com'è scritto

L'azienda è quella della riga del billing account in `anagrafiche.emittenti_fiscali_billing_account`, senza i
livelli di riserva delle letture dell'azienda di un conto (l'azienda di chi agisce, la predefinita). Un billing
account senza collegamento risponde senza azienda, e i lettori lo contano come fuori dal perimetro. Un soggetto
senza conti, o `NULL`, non dà righe.

---

### Perché `SECURITY DEFINER`

I billing account sono sotto row level security: letti coi diritti di chi chiede, i conti delle altre aziende
sparirebbero, e la domanda «tutti i conti sono miei» risponderebbe sempre sì. La funzione li vede tutti e rende
solo gli id.

---

### Codici errore

Nessuno.

---

### Test

* `db/pgtap/anagrafiche/test-soggetti-finestra-id-fiscale-v1.sql` (1, 8-10, 20, 21) — `STABLE` e
  `SECURITY DEFINER`; letta dalla finestra, il conto dell'azienda di un altro chiude la finestra; letta dalla
  verifica, l'operatore dell'azienda non ha motivi e quello dell'altra sì.
* `db/pgtap/anagrafiche/test-funzioni-interne-riservate-v1.sql` — né l'applicazione né `PUBLIC` la eseguono.

---

### Note di migrazione

* 2026-12-05 — nasce per dare un percorso solo alla verifica del soggetto e alla finestra di correzione.
* 2026-12-14 — riservata al proprietario: l'applicazione non la esegue (`brief-db-revisione-anagrafiche-fix`).

---

{% include-markdown "it/dbzero/anagrafiche/_emittente-del-billing-account.md" %}

---

{% include-markdown "signature-core.md" %}
