## 📘 Documentazione Concettuale – Funzione `script.fn_veste_di_sistema`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — il tipo della veste e il flag `tecnica`
>
> Approfondimento viste:
>
> * [dbops.vw_credenziali_da_sanare](/dbzero/dbops/views/vw_credenziali_da_sanare) — il presidio delle credenziali miste
>
> Approfondimento funzioni:
>
> * [script.fn_categorie_accesso](/dbzero/script/funzioni/fn_categorie_accesso) — il tab dell'area «Accessi» di ogni credenziale
> * [anagrafiche.trgfn_identita_digitali_guard_natura_credenziale](/dbzero/anagrafiche/funzioni/trgfn_identita_digitali_guard_natura_credenziale) — persona e macchina non stanno sulla stessa credenziale
>
> Guide:
>
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — persona o macchina

---

### 🎯 Scopo Principale

Dice se una veste è di una macchina: vero per una veste `API_CLIENT` (un sistema terzo) o col flag `tecnica`
(l'utente tecnico di un processo automatico). Tutto il resto è una persona: il complemento, non una seconda lista.

---

### ⭐ Una funzione per una riga, perché la leggono in tre

Tre copie della regola divergerebbero alla prima veste di sistema nuova. La leggono:

* `script.fn_categorie_accesso` — il tab dell'area «Accessi» in cui sta ogni credenziale;
* `anagrafiche.trgfn_identita_digitali_guard_natura_credenziale` — persona e macchina non stanno sulla stessa
  credenziale;
* `dbops.vw_credenziali_da_sanare` — il presidio.

---

### Lavora sui valori, non sulla riga

Prende il tipo e il flag, non l'id della veste, ed è `IMMUTABLE`: si usa dentro un trigger sui valori nuovi della
riga e dentro un aggregato, senza rileggere la tabella.

---

### Test

* `db/pgtap/anagrafiche/test-area-accessi-v1.sql` — la natura di ogni tipo di veste (caso 1).

---

### Note di migrazione

* 2026-10-02 — nasce come sede unica del predicato persona o macchina.

---

{% include-markdown "signature-core.md" %}
