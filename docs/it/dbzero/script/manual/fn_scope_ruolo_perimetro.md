## 📘 Documentazione Concettuale – Funzione `script.fn_scope_ruolo_perimetro`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.contatti](/dbzero/anagrafiche/tabelle/contatti) — un figlio del ruolo, con questa regola nella policy
> * [anagrafiche.indirizzi](/dbzero/anagrafiche/tabelle/indirizzi) — un altro figlio del ruolo
> * [anagrafiche.soggetti_ruoli_conti_bancari](/dbzero/anagrafiche/tabelle/soggetti_ruoli_conti_bancari) — i conti bancari del ruolo
>
> Approfondimento funzioni:
>
> * [script.fn_get_emittenti_scope_sr_ids](/dbzero/script/funzioni/fn_get_emittenti_scope_sr_ids) — il perimetro dell'operatore
> * [script.fn_get_ruolo_emittenti_sr_ids](/dbzero/script/funzioni/fn_get_ruolo_emittenti_sr_ids) — le aziende del ruolo
> * [script.fn_ruolo_in_perimetro](/dbzero/script/funzioni/fn_ruolo_in_perimetro) — la stessa regola, per un ruolo solo
>
> Guide:
>
> * [Architettura Permessi e Autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — la row security e il perimetro
> * [Soggetti e Ruoli Anagrafici](/guide/soggetti-e-ruoli-anagrafici) — il soggetto e i suoi ruoli

---

### 🎯 Scopo Principale

Dice se almeno una delle aziende di un ruolo cliente sta nel perimetro dell'operatore. È il confronto che fanno le policy dei figli del ruolo.

---

### ⭐ Confronta, non cerca

Riceve due elenchi già pronti e non legge nessuna tabella. Il perimetro non dipende dalla riga, quindi la policy lo calcola
una volta per istruzione; per ogni riga resta solo il confronto. Una funzione che cercasse da sé il perimetro
lo ricalcolerebbe a ogni riga letta.

---

### Assente e vuoto non sono la stessa cosa

* Perimetro **assente**: nessuna restrizione. Si vede tutto, anche un ruolo senza conti.
* Perimetro **vuoto**: nessuna azienda. Non si vede niente.
* Ruolo **senza conti**: lo vede solo chi non ha restrizioni.

⚠️ I due elenchi devono parlare entrambi di soggetti-ruolo dell'emittente. Un elenco di emittenti fiscali avrebbe lo stesso tipo,
e il confronto risponderebbe senza dare errore.

---

### Test

* `db/pgtap/script/test-scope-ef-perimetro-una-volta-per-istruzione-v1.sql` — le policy calcolano il perimetro una volta
  per istruzione.
* `db/pgtap/script/test-policy-funzioni-cost-v1.sql` — il costo dichiarato delle funzioni nelle policy.

---

{% include-markdown "signature-core.md" %}
