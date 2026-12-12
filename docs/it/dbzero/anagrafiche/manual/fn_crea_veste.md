## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_crea_veste`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — la veste che scrive
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_invita_veste](/dbzero/anagrafiche/funzioni/fn_invita_veste) — il verbo dell'invito, la strada dell'applicazione
> * [anagrafiche.fn_applica_conferma_iscrizione](/dbzero/anagrafiche/funzioni/fn_applica_conferma_iscrizione) — la conferma di una domanda d'iscrizione, l'altra chiamante
> * [anagrafiche.trgfn_identita_digitali_guard_coerenza](/dbzero/anagrafiche/funzioni/trgfn_identita_digitali_guard_coerenza) — tipo, ruolo e azienda coerenti
> * [anagrafiche.trgfn_identita_digitali_guard_conto_azienda](/dbzero/anagrafiche/funzioni/trgfn_identita_digitali_guard_conto_azienda) — il conto del cliente con l'azienda
> * [anagrafiche.trgfn_identita_digitali_guard_revoca](/dbzero/anagrafiche/funzioni/trgfn_identita_digitali_guard_revoca) — la quaterna revocata
> * [anagrafiche.fn_crea_operatore](/dbzero/anagrafiche/funzioni/fn_crea_operatore) — la madre della veste dell'operatore
>
> Guide:
>
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — le vesti e la loro nascita
> * [Architettura multi-face auth](/guide/architettura-multi-face-auth) — le porte e le loro vesti

---

### 🎯 Scopo Principale

`anagrafiche.fn_crea_veste` è la madre della veste esterna: scrive la veste `CLIENTE` o `FORNITORE_PORTALE` di
una credenziale su un ruolo d'impresa, spenta o accesa secondo chi chiama, e ne rende l'id.

---

### Controlla gli argomenti, non il permesso

La funzione pretende ogni argomento obbligatorio e un tipo esterno: la veste dell'operatore ha le sue madri.
Lo stato acceso o spento non ha un valore di default, perché lo decide chi chiama: l'invito la vuole spenta, la
conferma di chi ha provato la sua email la vuole accesa.

Il permesso non lo chiede: per questo è riservata al proprietario e l'applicazione non la esegue. Gira coi diritti
di chi la chiama, cioè dentro un verbo che il permesso lo ha già chiesto, o lo ha sostituito col token. La riga la
scrive il building block di scrittura delle righe (`script.fn_scrivi_riga_da_jsonb`), e nessun'altra funzione
scrive a mano una veste esterna.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — un argomento obbligatorio vuoto, o un tipo che non è esterno.
* Più quelli dei guard della tabella: `E_VESTE_AZIENDA_INCOERENTE`, `E_VESTE_REVOCATA`,
  `E_VESTE_AZIENDA_SENZA_CONTO` al COMMIT, e gli indici unici.

---

### Test

* `db/pgtap/anagrafiche/test-fn-crea-veste-e-invito-v1.sql` — la postura (riservata, non dell'applicazione), la
  veste del cliente spenta con l'azienda del suo conto, quella del fornitore accesa senza azienda, il rifiuto
  dell'operatore e dello stato mancante, i guard di coerenza attraversati, e che nessun'altra funzione scriva a
  mano una veste esterna.

---

### Note di migrazione

* 2026-12-03 — prende il posto di `anagrafiche.fn_crea_veste_portale`, con la veste del cliente per azienda.

---

{% include-markdown "it/dbzero/anagrafiche/_veste-esterna.md" %}

---

{% include-markdown "signature-core.md" %}
