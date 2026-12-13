## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_soggetto_da_verificare_del_billing_account_visibile`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il conto da cui si parte, sotto row level security
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — il segno `da_verificare`
>
> Approfondimento viste:
>
> * [vendite.vw_dash_competenza_gruppi](/dbzero/vendite/views/vw_dash_competenza_gruppi) — il cruscotto dell'emissione che la chiama
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_soggetto_da_verificare_del_billing_account](/dbzero/anagrafiche/funzioni/fn_soggetto_da_verificare_del_billing_account) — la porta `SECURITY DEFINER` dei freni
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — «Il soggetto da verificare»
> * [Cruscotti fatturazione](/guide/cruscotti-fatturazione) — la riga da emettere ferma dal soggetto da verificare

---

### 🎯 Scopo Principale

`anagrafiche.fn_soggetto_da_verificare_del_billing_account_visibile` risponde il soggetto di un billing account se
porta il segno `da_verificare`, per quanto chi chiama vede: è il corpo della regola.

---

### Il corpo, coi diritti di chi chiama

Dal billing account al suo ruolo, dal ruolo al soggetto: se il soggetto porta il segno, risponde il suo id. La
funzione è `SECURITY INVOKER`: il billing account si legge sotto la row level security di chi chiama, e un conto
fuori dal suo perimetro risponde `NULL` come un conto verificato.

È fatta così per il cruscotto dell'emissione, `vendite.vw_dash_competenza_gruppi`, che la chiama sulle righe da
emettere: una funzione `SECURITY DEFINER` sul cammino della vista spezzerebbe la catena della row level security.
Le righe del cruscotto sono già del perimetro di chi guarda, e lì il nucleo vede quello che serve.

I freni dei documenti fiscali, che devono vedere anche fuori dal perimetro, la raggiungono dalla porta,
`anagrafiche.fn_soggetto_da_verificare_del_billing_account`, che la esegue da proprietario. La regola ha così un
corpo solo.

`NULL` vuol dire niente da dire: soggetto verificato, billing account assente o non visibile, id `NULL`. La
funzione non solleva.

---

### Codici errore

Nessuno: risponde un id o `NULL`.

---

### Test

* `db/pgtap/anagrafiche/test-soggetto-da-verificare-v1.sql` (3, 3-bis, 12-bis) — `STABLE` e `SECURITY INVOKER`;
  la porta la chiama; per l'operatore dell'altra azienda il nucleo tace sul conto che non vede.
* `db/pgtap/vendite/test-vw-dash-competenza-gruppi-soggetto-da-verificare-v1.sql` — il cruscotto annuncia il
  soggetto da verificare sulle righe da emettere, anche attraverso il conto padre, e chiama il nucleo, non la
  porta.

---

### Note di migrazione

* 2026-12-08 — nasce dalla regola della porta, per dare al cruscotto un corpo che resta nella row level security.

---

{% include-markdown "it/dbzero/anagrafiche/_soggetto-da-verificare.md" %}

---

{% include-markdown "signature-core.md" %}
