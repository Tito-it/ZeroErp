## 📘 Documentazione Concettuale – Trigger function `shop.trgfn_ricevute_guard_ba_canale`

> **Ultimo aggiornamento**: 28 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [shop.ricevute](/dbzero/shop/tabelle/ricevute) — la tabella su cui è montato
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il conto di cui legge `canale_origine`
>
> Approfondimento funzioni:
>
> * [script.trgfn_canale_origine_immutable](/dbzero/script/funzioni/trgfn_canale_origine_immutable) — il canale di un conto non cambia
> * [anagrafiche.fn_crea_billing_account](/dbzero/anagrafiche/funzioni/fn_crea_billing_account) — dove il conto riceve il suo canale
>
> Guide:
>
> * [Architettura Multi-Face Auth](/guide/architettura-multi-face-auth) — §6.4, il canale di origine

---

### 🎯 Scopo Principale

Rifiuta una ricevuta legata a un conto che non è del canale `SHOP`.

---

### Quando giudica

All'inserimento, e quando una modifica nomina `billing_account_id`. Le altre modifiche non lo svegliano, e non serve: il
canale di un conto non cambia dopo la nascita, quindi un conto accettato resta valido.

---

### ⚠️ Un conto che non si vede vale come sbagliato

La funzione legge il conto coi permessi di chi scrive. Se la row level security glielo nasconde, il canale risulta
vuoto e la ricevuta è rifiutata con lo stesso errore, che al posto del canale dice `NULL`. Il dubbio chiude, ma il
messaggio non distingue «canale sbagliato» da «conto fuori dal perimetro».

Un conto che non esiste non arriva fin qui: lo ferma prima il trigger generico dei padri, con `E_PADRE_INESISTENTE`.

---

### ⚠️ Viene dal modello dei due canali

La regola nasce quando il negozio aveva conti separati da quelli del portale. Oggi l'area clienti è una sola, il canale
racconta da dove è nato un dato e non fa da confine, e chi si iscrive da sé ha un conto `PORTALE`: su quel conto il guard
ferma la ricevuta. Resta finché non è deciso a che cosa si lega la ricevuta.

---

### Codici errore

* `E_SHOP_RICEVUTA_BA_CANALE_INVALIDO` — con la ricevuta e il canale trovato.

---

### Test

* `db/pgtap/shop/test-ricevute-guard-conto-canale-v1.sql` — il montaggio; una ricevuta sul conto `ADMIN` è rifiutata, sul
  conto `SHOP` passa; un conto inesistente lo ferma prima il trigger dei padri.
* `db/pgtap/anagrafiche/test-soggetto-da-verificare-v1.sql` (10) — il guard viene prima di quello sul soggetto da
  verificare.

⚠️ Lo spostamento di una ricevuta già scritta su un altro conto non è provato: del caso si controlla solo il montaggio.

---

### Note di migrazione

* 2026-04-21 — porta nel database una regola che era affidata all'applicazione.

---

{% include-markdown "signature-core.md" %}
