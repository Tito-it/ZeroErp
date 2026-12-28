## 📘 Documentazione Concettuale – Funzione `script.fn_denominazione_della_credenziale`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — le vesti della credenziale
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — il nominativo
>
> Approfondimento funzioni:
>
> * [script.fn_ragione_sociale_completa](/dbzero/script/funzioni/fn_ragione_sociale_completa) — come si compone il nominativo
> * [script.fn_veste_della_sessione](/dbzero/script/funzioni/fn_veste_della_sessione) — la gemella, che rende la veste
>
> Guide:
>
> * [Contratto GUC `app.*`](/guide/contratto-guc-app) — chi è in sessione, e che cosa si legge prima di saperlo

---

### 🎯 Scopo Principale

Dice il nome della persona o dell'azienda dietro una credenziale, per il saluto e le variabili delle email.

---

### Quale nome, se le vesti sono più d'una

Una credenziale può avere più vesti, e quindi più soggetti. Vince la veste `OPERATORE`; poi quelle accese su quelle
spente; a parità la più vecchia. Un operatore che è anche cliente si saluta col suo nome di persona. Senza vesti il
risultato è assente.

---

### ⭐ Risponde anche a chi non è ancora entrato

Gira coi diritti del proprietario, perché la chiedono sessioni che le vesti non le vedrebbero:

* chi ha dimenticato la password, che è anonimo;
* l'operatore che invita una persona già presente con una veste in un'altra azienda.

Per questo rende solo un testo, e non le vesti: chi la chiama sa come salutare, non dove lavora quella persona.

---

### Test

* `db/pgtap/script/test-fn-veste-della-sessione-v1.sql` — il nome con la sola veste di cliente, con due vesti e
  senza vesti.

---

{% include-markdown "signature-core.md" %}
