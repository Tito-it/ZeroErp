## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_ha_livello_correzione_id_fiscale`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_resolve_livello_oggetto](/dbzero/script/funzioni/fn_resolve_livello_oggetto) — il livello di un utente su un oggetto
> * [anagrafiche.fn_id_fiscale_bloccato](/dbzero/anagrafiche/funzioni/fn_id_fiscale_bloccato) — la regola: dentro la finestra corregge solo chi ha il livello
> * [anagrafiche.trgfn_soggetti_guard_id_fiscale_immutabile](/dbzero/anagrafiche/funzioni/trgfn_soggetti_guard_id_fiscale_immutabile) — il guard: il motivo della finestra lo dice solo a chi ha il livello
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — «L'identificativo fiscale, una volta scritto, non si cambia»

---

### 🎯 Scopo Principale

`anagrafiche.fn_ha_livello_correzione_id_fiscale` dice se un utente ha il livello per correggere codice fiscale,
partita IVA e stato di un soggetto dentro la finestra di correzione: il livello `TUTTO` sull'oggetto
`anagrafiche.soggetto`.

---

### Una domanda, due lettori

La regola e il guard fanno la stessa domanda, e la fanno qui, perché non diventi due:

* `anagrafiche.fn_id_fiscale_bloccato` la usa per decidere: senza il livello un valore scritto è bloccato, anche
  a finestra aperta;
* `anagrafiche.trgfn_soggetti_guard_id_fiscale_immutabile` la usa per scegliere la frase: a chi ha il livello
  spiega perché la finestra è chiusa, a chi non ce l'ha dice soltanto che il valore non si cambia.

Il livello si legge da `script.fn_resolve_livello_oggetto`, coi permessi di chi agisce: la funzione è
`SECURITY INVOKER`. Un utente `NULL` (nessuno in sessione) non ha il livello. Il SUPER_ADMIN non passa di qui: la
regola lo lascia correggere prima di chiedere il livello.

---

### Codici errore

Nessuno: risponde vero o falso.

---

### Test

* `db/pgtap/anagrafiche/test-soggetti-finestra-id-fiscale-v1.sql` (1, 4, 16-bis, 16-ter) — `STABLE` e
  `SECURITY INVOKER`; senza il livello la correzione è rifiutata; a finestra chiusa chi non ha il livello, e chi
  non è in sessione, riceve `E_SOGGETTO_ID_FISCALE_IMMUTABILE` e non il motivo della finestra.

---

### Note di migrazione

* 2026-12-06 — nasce per dare alla regola e al guard la stessa domanda sul livello.

---

{% include-markdown "it/dbzero/anagrafiche/_identificativo-fiscale.md" %}

---

{% include-markdown "signature-core.md" %}
