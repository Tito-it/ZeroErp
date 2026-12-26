## 📘 Documentazione Concettuale – Funzione `script.fn_ruolo_visibile_a_chi_agisce`

> **Ultimo aggiornamento**: 26 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_ruolo_in_perimetro](/dbzero/script/funzioni/fn_ruolo_in_perimetro) — chi è in sessione vede il ruolo?
> * [anagrafiche.fn_indirizzi_obbligatori_mancanti_soggetto_e_ruoli](/dbzero/anagrafiche/funzioni/fn_indirizzi_obbligatori_mancanti_soggetto_e_ruoli) — la lista del form del cambio di natura
> * [anagrafiche.trgfn_soggetti_guard_obbligatori_ruoli](/dbzero/anagrafiche/funzioni/trgfn_soggetti_guard_obbligatori_ruoli) — il controllo al COMMIT
> * [anagrafiche.fn_indirizzi_ruoli_non_ammessi_conta](/dbzero/anagrafiche/funzioni/fn_indirizzi_ruoli_non_ammessi_conta) — gli indirizzi che una natura vieta
>
> Guide:
>
> * [Architettura permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) §6.5 — una modifica che tocca un'altra azienda

---

### 🎯 Scopo Principale

Una regola che giudica i ruoli di un soggetto deve guardare anche questo? `script.fn_ruolo_visibile_a_chi_agisce`
risponde sì se chi agisce vede il ruolo, oppure se non agisce nessuno.

---

### In che cosa è diversa da `fn_ruolo_in_perimetro`

Le due rispondono allo stesso modo per ogni sessione con una veste. Senza una veste, cioè in un processo o in una
manutenzione, `script.fn_ruolo_in_perimetro` risponde «no» sui ruoli cliente: è una domanda di lettura, e chi non è
nessuno non legge. Una regola di validità invece non deve sparire perché a scrivere è un processo: qui la risposta è «sì».

⚠️ Non è un permesso: non si usa per decidere che cosa mostrare. Per quello ci sono le policy e
`script.fn_ruolo_in_perimetro`.

---

### Test

* `db/pgtap/rls/test-rls-cambio-natura-altra-azienda-v1.sql`, caso 16 — la risposta alle due aziende e a nessuno; i casi
  1-6 provano la regola che la usa.

---

{% include-markdown "signature-core.md" %}
