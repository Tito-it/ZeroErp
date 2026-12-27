## 📘 Documentazione Concettuale – Funzione `script.fn_ruolo_in_perimetro`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.contatti](/dbzero/anagrafiche/tabelle/contatti), [anagrafiche.indirizzi](/dbzero/anagrafiche/tabelle/indirizzi), [anagrafiche.soggetti_ruoli_conti_bancari](/dbzero/anagrafiche/tabelle/soggetti_ruoli_conti_bancari) — i figli del ruolo, con la stessa regola nelle policy
>
> Approfondimento funzioni:
>
> * [script.fn_e_ruolo_cliente](/dbzero/script/funzioni/fn_e_ruolo_cliente) — se il ruolo è di tipo cliente, il solo che è di un'azienda
> * [script.fn_guard_ruolo_in_perimetro](/dbzero/script/funzioni/fn_guard_ruolo_in_perimetro) — il rifiuto, per chi dal ruolo ripiega sul soggetto
> * [script.fn_get_ruolo_emittenti_sr_ids](/dbzero/script/funzioni/fn_get_ruolo_emittenti_sr_ids) — le aziende con cui il ruolo ha un conto
> * [script.fn_scope_ruolo_perimetro](/dbzero/script/funzioni/fn_scope_ruolo_perimetro) — il confronto che usano le policy
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici)

---

### 🎯 Scopo Principale

Risponde a una domanda sola: **chi è in sessione vede questo soggetto-ruolo**, e quindi i suoi contatti, i suoi
indirizzi e i suoi conti?

---

### La regola

* Un ruolo che **non è cliente** si vede sempre: non è di un'azienda. Lo dice `script.fn_e_ruolo_cliente`.
* Il ruolo **cliente** lo vede l'operatore, se almeno un billing account del ruolo è di un'azienda del suo perimetro. Non
  serve che il cliente sia già nato: basta il conto, che c'è dalla fase del preventivo.
* La veste `CLIENTE` vede il ruolo a cui appartiene.
* Ogni altra sessione, compresa quella senza nessuno, non vede un ruolo cliente.

Un ruolo cliente senza conti lo vede solo chi non ha restrizioni. Un ruolo mancante o inesistente risponde «sì»: non c'è
niente da nascondere, e a rifiutarlo pensa il vincolo.

---

### ⚠️ Non va nelle policy

Le policy dei figli del ruolo dicono la stessa regola in un'altra forma: calcolano il perimetro una volta per istruzione
e per riga fanno solo il confronto. Chiamare questa funzione per riga lo ricalcolerebbe ogni volta. Che le due forme
diano la stessa risposta lo controlla un test, sessione per sessione.

---

### Test

* `db/pgtap/rls/test-rls-figli-del-ruolo-v1.sql` — la risposta della funzione accanto a quella delle policy.

---

{% include-markdown "signature-core.md" %}
