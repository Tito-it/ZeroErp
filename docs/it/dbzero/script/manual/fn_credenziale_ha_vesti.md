## 📘 Documentazione Concettuale – Funzione `script.fn_credenziale_ha_vesti`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — le vesti
>
> Approfondimento viste:
>
> * [anagrafiche.vw_accessi_altri](/dbzero/anagrafiche/views/vw_accessi_altri) — la colonna «nessun accesso»
> * [dbops.vw_credenziali_da_sanare](/dbzero/dbops/views/vw_credenziali_da_sanare) — il motivo `NESSUNA_VESTE`
>
> Approfondimento funzioni:
>
> * [script.fn_check_credenziale_eliminabile](/dbzero/script/funzioni/fn_check_credenziale_eliminabile) — il motivo `CON_VESTI`

---

### 🎯 Scopo Principale

Dice se una credenziale ha almeno una veste, contando anche quelle spente.

---

### Una regola, due decisioni

La stessa domanda decide due cose, e per questo sta in un posto solo:

* quali credenziali la scheda «Altri accessi» e il presidio delle credenziali da sanare mostrano come **senza nessun
  accesso**;
* quali credenziali **non si possono eliminare**.

Una credenziale con sole vesti spente ha vesti: è una persona disattivata. Una credenziale assente risponde `false`.

---

### ⚠️ Conta le vesti che chi chiama vede

Le vesti stanno sotto la sicurezza di riga dell'ambito aziende, e la funzione gira coi diritti di chi la chiama. Per il
SUPER_ADMIN, che le vede tutte, la risposta è esatta; la check dell'eliminazione gira coi diritti del proprietario e le
vede tutte anche lei.

---

### Test

* `test-elimina-credenziale-v1.sql` — il motivo `CON_VESTI`, anche con sole vesti spente.
* `test-rls-vesti-scope-emittente-v1.sql` — che cosa vede ogni sessione.

---

### Note di migrazione

* 2026-10-06 — nasce con l'eliminazione delle credenziali senza veste.

---

{% include-markdown "signature-core.md" %}
