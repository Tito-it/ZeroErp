## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_guard_pdp_libero_nel_periodo`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.clienti](/dbzero/anagrafiche/tabelle/clienti) — i clienti e il loro periodo
> * [anagrafiche.pdp](/dbzero/anagrafiche/tabelle/pdp) — il punto di prelievo
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_clienti_guard_pdp_libero](/dbzero/anagrafiche/funzioni/trgfn_clienti_guard_pdp_libero) — il trigger che la chiama
> * [anagrafiche.fn_check_pdp_occupato](/dbzero/anagrafiche/funzioni/fn_check_pdp_occupato) — la stessa misura, in un giorno solo
> * [script.fn_subentro_cliente](/dbzero/script/funzioni/fn_subentro_cliente) — chiude il cliente precedente, così il punto è libero
>
> Guide:
>
> * [Generazione del cliente](/guide/generazione-cliente) — il subentro su un punto di prelievo

---

### 🎯 Scopo Principale

Un punto di prelievo ha **un solo cliente alla volta**. Se un altro cliente lo occupa anche per un solo giorno del periodo,
dice quale: il punto e il codice del billing account.

La misura è il periodo, dall'attivazione alla chiusura compresa, la stessa del vincolo `ex_clienti_no_overlap_stesso_pdp`, che
resta per due scritture contemporanee. Senza punto o senza periodo non c'è niente da giudicare.

* **Se i clienti che lo occupano sono più d'uno**, parla di quello che chi agisce vede.
* **Non conta la sola riga che si scrive.** Un secondo cliente sullo stesso billing account occupa il punto come un altro: il
  vincolo unico del billing account (`uq_clienti_billing_account`) parla solo dove non c'è un punto.

---

### Su quale oggetto

L'istanza del cliente che si scrive arriva come ultimo parametro, facoltativo, e il rifiuto la porta come bersaglio. L'istanza
dell'altro cliente non si nomina mai. Dal bersaglio parte la richiesta all'amministratore, quando il motivo è riservato
([Gestione pratiche](/guide/gestione-pratiche)).

---

### Codici errore

* `E_PDP_OCCUPATO` — sul campo che chi chiama indica; valori il punto di prelievo e il billing account del cliente.
* `E_MODIFICA_RISERVATA_AMMINISTRATORE` — la stessa cosa, quando il cliente è di un'azienda che chi agisce non vede
  ([script.fn_motivo_fuori_perimetro](/dbzero/script/funzioni/fn_motivo_fuori_perimetro)).

---

### Test

* `db/pgtap/anagrafiche/test-cliente-chiusura-inclusiva-e-nascita-v1.sql` (6, 14-18) — la nascita, il cambio delle due date, la frase, lo stesso billing account.
* `db/pgtap/rls/test-rls-rifiuti-altra-azienda-v1.sql` (22-28) — il cliente di un'altra azienda, il punto che si libera, il caso misto.

---

{% include-markdown "it/dbzero/anagrafiche/_pdp-in-servizio.md" %}

---

{% include-markdown "signature-core.md" %}
