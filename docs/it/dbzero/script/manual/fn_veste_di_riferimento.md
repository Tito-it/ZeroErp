## 📘 Documentazione Concettuale – Funzione `script.fn_veste_di_riferimento`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — le vesti, con gli indici unici che valgono solo sulle accese
>
> Approfondimento funzioni:
>
> * [script.fn_get_user_profile](/dbzero/script/funzioni/fn_get_user_profile) — il profilo dell'utente, che la legge
> * [script.fn_get_operatore_detail](/dbzero/script/funzioni/fn_get_operatore_detail) — il dettaglio dell'operatore, che la legge
> * [script.fn_get_auth_user_id_for_risorsa_umana](/dbzero/script/funzioni/fn_get_auth_user_id_for_risorsa_umana) — la stessa domanda dal lato della risorsa umana
>
> Guide:
>
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — la veste operatore spenta resta operatore

---

### 🎯 Scopo Principale

Fra le vesti di un tipo che una credenziale porta, dice quella che si guarda: l'accesa, altrimenti la spenta più
recente. Restituisce l'id della veste, vuoto se la credenziale non ha vesti di quel tipo.

---

### L'accesa, altrimenti la spenta più recente

Gli indici unici delle vesti valgono solo sulle accese: una credenziale ha al più **una** veste accesa di un tipo,
e quante se ne vuole spente. La veste di riferimento è l'accesa; se nessuna lo è, la spenta più recente, per data
di inserimento e a parità per id.

---

### ⭐ Perché è un building block

Una veste operatore spenta resta `OPERATORE`: un collegamento nudo sul tipo prenderebbe la spenta accanto
all'accesa, e il profilo dell'utente rifiuterebbe il login. La regola stava dentro il dettaglio dell'operatore;
quando è servita anche al profilo dell'utente si è estratta qui, e la copia si è ritirata. La leggono
`script.fn_get_user_profile` e `script.fn_get_operatore_detail`.

---

### ⚠️ Che cosa oggi non copre

* La stessa domanda, posta dal lato della risorsa umana (quale credenziale porta la veste operatore di un ruolo),
  la risponde `script.fn_get_auth_user_id_for_risorsa_umana` senza passare di qui, e a parità di stato sceglie per
  id invece che per data di inserimento.

---

### Test

* `db/pgtap/anagrafiche/test-veste-operatore-spenta-v1.sql` — la veste accesa vince sulla spenta, e senza accesa
  si prende la spenta più recente (casi 9, 10).

---

### Note di migrazione

* 2026-10-02 — nasce estraendo la regola dal dettaglio dell'operatore, dove stava dal 2026-09-25, quando la veste
  operatore spenta smette di cambiare tipo.

---

{% include-markdown "signature-core.md" %}
