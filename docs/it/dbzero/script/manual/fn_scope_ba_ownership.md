## Documentazione Concettuale – Funzione `script.fn_scope_ba_ownership`

> **Ultimo aggiornamento**: 4 dicembre 2026
>
> **Vedi anche**
>
Architettura di riferimento:
>
[Architettura Multi-Face Auth](/guide/architettura-multi-face-auth)
> [Linee guida SQL — sezione 10 RLS](/linee-guida-sql#10-row-level-security-rls)
>
**Tabelle correlate:**
>
[anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account)
> [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali)
> [config.scope_policy](/dbzero/config/tabelle/scope_policy)

---
### 🎯 Scopo Principale

La funzione **`script.fn_scope_ba_ownership`** implementa la policy di scope
`BA_OWNERSHIP` del catalogo `config.scope_policy`: dice se una veste di cliente può
vedere uno specifico conto (`billing_account`).

Regola (dal 2026-12-04, `20261203-33`): il conto appartiene alla veste se e solo se
(1) la veste è `CLIENTE` e utilizzabile oggi, e (2) il conto è fra i **conti del suo
cliente con l'azienda della veste**. La veste del cliente è per azienda: lo stesso
cliente con un conto su A e uno su B ha una veste per ciascuna azienda, e da quella su
A il conto su B non si vede. Il filtro sulla veste fa parte del contratto della
funzione di scope, non è delegato alle policy (difesa in profondità).

---

### Parametri di input

| Parametro | Tipo | Descrizione |
|-----------|------|-------------|
| `p_identita_id` | `anagrafiche.identita_digitali.id%TYPE` | Identità corrente. |
| `p_billing_account_id` | `anagrafiche.billing_account.id%TYPE` | Conto da verificare. |

---

### Output

`BOOLEAN` — `true` se il conto appartiene alla veste, `false` altrimenti.

---

### Semantica (fail-closed)

| Caso | Risultato |
|------|-----------|
| Identità `NULL`, inesistente o non utilizzabile oggi | `false` |
| Identità in una veste diversa da `CLIENTE` (OPERATORE, FORNITORE_PORTALE, API_CLIENT) | `false` |
| Conto `NULL` o inesistente | `false` |
| Conto di un altro cliente, o dello stesso cliente con un'altra azienda | `false` |
| Veste `CLIENTE` utilizzabile oggi e conto del suo cliente con la sua azienda | `true` |

⭐ **Dal 07-10-2026**: la veste deve essere **utilizzabile oggi** secondo
[script.fn_veste_utilizzabile](/dbzero/script/funzioni/fn_veste_utilizzabile)
(accesa, nelle sue date, soggetto attivo), non solo accesa.

---

### Come è fatta

La regola `BA_OWNERSHIP` è scritta **una volta**, nei building block delle policy del
cliente, e questa funzione li compone per la domanda su **un** conto:

* [`fn_get_identita_ba_perimetro`](/dbzero/script/funzioni/fn_get_identita_ba_perimetro) —
  i conti della veste: quelli del suo cliente con la sua azienda, se la veste è
  `CLIENTE` e utilizzabile oggi;
* [`fn_scope_ba_perimetro`](/dbzero/script/funzioni/fn_scope_ba_perimetro) — il
  confronto, puro.

⭐ **Le policy non passano di qui**: chiamano i building block direttamente, con il
perimetro calcolato **una volta per istruzione** invece che a ogni riga
(linee-guida-sql §10.3). Il conto di una riga che non lo porta in colonna lo dà
[`fn_resolve_controparte_ba_id`](/dbzero/script/funzioni/fn_resolve_controparte_ba_id).
Questa funzione resta per chi chiede di un conto solo: è la funzione della regola nel
catalogo `config.scope_policy`.

Fino al 2026-12-04 la regola guardava il **soggetto** del cliente, per le vesti
`CLIENTE_PORTALE` e `SHOP_CUSTOMER`; dal giro della veste cliente per azienda le due
vesti sono una (`CLIENTE`) e il perimetro sono i conti.

---

### Perché non serve una policy `SELF_OWNERSHIP` separata

Portale e shop sono una porta sola, l'area clienti: lo scope dei dati è lo stesso
(«vedi solo i tuoi conti»), e il canale da cui è nato un dato non cambia chi lo vede.

---

{% include-markdown "signature-core.md" %}
