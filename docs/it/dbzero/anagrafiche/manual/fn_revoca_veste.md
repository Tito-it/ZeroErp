## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_revoca_veste`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — la veste e il segno della revoca
> * [config.token_monouso](/dbzero/config/tabelle/token_monouso) — gli inviti che la revoca spegne
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_guard_gestione_veste](/dbzero/anagrafiche/funzioni/fn_guard_gestione_veste) — il permesso sulla veste
> * [anagrafiche.trgfn_identita_digitali_guard_revoca](/dbzero/anagrafiche/funzioni/trgfn_identita_digitali_guard_revoca) — la quaterna revocata non si riaccende
> * [anagrafiche.trgfn_identita_digitali_guard_revoca_dal_verbo](/dbzero/anagrafiche/funzioni/trgfn_identita_digitali_guard_revoca_dal_verbo) — il segno solo dai verbi
> * [anagrafiche.fn_togli_revoca_veste](/dbzero/anagrafiche/funzioni/fn_togli_revoca_veste) — il nuovo invito toglie il segno
> * [anagrafiche.fn_sync_auth_user_is_active](/dbzero/anagrafiche/funzioni/fn_sync_auth_user_is_active) — la credenziale segue le vesti
>
> Guide:
>
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — la revoca
> * [Architettura multi-face auth](/guide/architettura-multi-face-auth) — la disattivazione di un referente

---

### 🎯 Scopo Principale

`anagrafiche.fn_revoca_veste` è il verbo con cui l'amministratore revoca una veste: la spegne, ci scrive quando e
chi, e spegne i suoi inviti pendenti. Rende se la veste era accesa prima della chiamata.

---

### Una revoca, una porta

La revoca chiude una porta sola: quella della veste. Se alla credenziale resta un'altra veste utilizzabile, per
esempio la veste dello stesso cliente su un'altra azienda, la credenziale resta accesa ed entra da lì; se era
l'ultima, la sincronizzazione dell'accesso la spegne.

Revocare due volte non cambia niente: la seconda risponde falso e lascia il segno di prima, con la sua ora e il suo
autore. Una veste mai accesa, con l'invito ancora pendente, si revoca come le altre: risponde falso, prende il segno
e il suo link smette di valere.

---

### Codici errore

* `E_PERMESSO_NEGATO`, `E_SCOPE_EMITTENTE` — dal guard del permesso, anche senza utente in sessione.
* `E_VESTE_NON_TROVATA` — la veste non c'è.
* `E_SCRIPT_CHIAMATA_NON_VALIDA` — l'id manca o non è positivo.
* `E_PROFILO_ULTIMO_SUPER_ADMIN` — dal guard della tabella, se è la veste dell'ultimo amministratore senza scadenza.

---

### Test

* `db/pgtap/anagrafiche/test-veste-revocata-v1.sql` — il permesso (senza permessi, senza utente, col livello sui
  clienti, la veste dell'operatore che chiede il SUPER_ADMIN), la revoca con il suo segno, lo stato `REVOCATA`, il
  link spento, la quaterna, la seconda revoca, la veste con l'invito pendente, gli argomenti.
* `db/pgtap/anagrafiche/test-veste-guard-per-azienda-v1.sql` (1, 2, 6, 8) — l'operatore di un'azienda non revoca la
  veste sull'altra, nemmeno il SUPER_ADMIN che lavora su un'altra azienda.
* `db/pgtap/rls/test-rls-vesti-scope-emittente-v1.sql` (14, 15) — la credenziale con un'altra veste accesa resta
  accesa; quella con la sola veste revocata si spegne.
* `db/pgtap/config/test-token-verbi-v1.sql` (24) — la revoca spegne l'invito pendente.

---

{% include-markdown "it/dbzero/anagrafiche/_veste-esterna.md" %}

---

{% include-markdown "signature-core.md" %}
