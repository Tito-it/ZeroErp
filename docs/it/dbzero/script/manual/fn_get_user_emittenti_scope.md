## 📘 Documentazione Concettuale – Funzione `script.fn_get_user_emittenti_scope`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.user_emittenti_fiscali](/dbzero/config/tabelle/user_emittenti_fiscali) — la riga che dà a un operatore la sua azienda
>
> Approfondimento funzioni:
>
> * [script.fn_change_user_emittenti_scope](/dbzero/script/funzioni/fn_change_user_emittenti_scope) — il verbo che cambia l'assegnazione
> * [script.fn_applica_user_emittenti_scope](/dbzero/script/funzioni/fn_applica_user_emittenti_scope) — le regole dello spostamento
> * [script.fn_is_super_admin_account](/dbzero/script/funzioni/fn_is_super_admin_account) — se l'utente è SUPER_ADMIN
> * [script.fn_check_ultimo_super_admin_attivo](/dbzero/script/funzioni/fn_check_ultimo_super_admin_attivo) — il blocco dell'ultimo SUPER_ADMIN
>
> Guide:
>
> * [Gli emittenti fiscali](/guide/emittenti-fiscali) — Parte 2, il super admin assegna gli operatori
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — l'assegnazione dal drawer dell'operatore

---

### 🎯 Scopo Principale

Dice al drawer dell'operatore **com'è assegnato un utente** e **che cosa gli si può scegliere**. Ritorna sempre una
riga, anche per un utente senza assegnazione. Il drawer non deduce niente da sé: spegne le scelte e il Salva da
questa risposta.

---

### Che cosa risponde

| Colonna | Che cosa dice |
| --- | --- |
| `auth_user_id` | l'utente chiesto |
| `scope_mode` | `SINGLE` o `GLOBAL` (vedi sotto) |
| `emittente_id` | l'azienda della riga, vuota senza riga |
| `emittente_descrizione` | la ragione sociale del soggetto dell'azienda |
| `allowed_scope_modes` | le modalità che il drawer può offrire |
| `can_change_scope` | se l'assegnazione si può cambiare |
| `change_scope_reason` | perché no, in chiaro; vuota se si può |

Le colonne della modalità e del cambio non sono il riflesso di una colonna di tabella: sono la forma della risposta.

---

### ⭐ `scope_mode` e `allowed_scope_modes`

| Utente | Riga | `scope_mode` | `emittente_id` | `allowed_scope_modes` |
| --- | --- | --- | --- | --- |
| Operatore | sì | `SINGLE` | la sua azienda | `['SINGLE']` |
| Operatore | no | `SINGLE` | `NULL` (da scegliere) | `['SINGLE']` |
| SUPER_ADMIN | sì | `SINGLE` | la sua azienda | `['GLOBAL','SINGLE']` |
| SUPER_ADMIN | no | `GLOBAL` | `NULL` | `['GLOBAL','SINGLE']` |

⛔ **Un operatore non è mai «globale».** Senza la riga non vede niente (fail-closed), e il verbo rifiuta di togliergli
l'azienda (`E_OPERATORE_SCOPE_GLOBALE_SOLO_SUPER_ADMIN`). Per questo un operatore appena creato è `SINGLE` con
l'azienda da scegliere, e non `GLOBAL`: il drawer gli mostra «Un solo emittente» con l'elenco vuoto, e tiene spento il
Salva finché non si sceglie.

La domanda «è SUPER_ADMIN?» è [script.fn_is_super_admin_account](/dbzero/script/funzioni/fn_is_super_admin_account)
sull'utente chiesto, la stessa della primitiva: non dipende dalla veste di chi guarda.

La `UNIQUE (auth_user_id)` della tabella tiene al massimo una riga: un operatore su più aziende non esiste, e
`allowed_scope_modes` resta un elenco perché la firma non lo vincola.

---

### `can_change_scope`

È falso per l'ultimo SUPER_ADMIN attivo (`script.fn_check_ultimo_super_admin_attivo`): l'ultimo SUPER_ADMIN attivo
non si sposta. `change_scope_reason` lo dice in chiaro.

---

### Sola lettura, una riga sempre

È una lettura, coi diritti di chi la chiama. Parte dall'utente chiesto e aggancia la riga dell'assegnazione se c'è,
così la riga di risposta esiste anche senza assegnazione. Non filtra sulla veste `OPERATORE`: il drawer chiede solo
operatori, e un utente tecnico chiesto per diagnostica riceve comunque la sua riga.

---

### ⚠️ Che cosa oggi non copre

* **Un SUPER_ADMIN con un'azienda assegnata risulta `SINGLE`, ma vede tutte le aziende.** Il perimetro
  (`fn_get_emittenti_scope_pk_ids`) chiede il super admin prima di leggere la riga e gli dà tutte le aziende: la riga
  di un SUPER_ADMIN fa solo da azienda di lavoro. Il drawer mostra una restrizione che il database non applica.
* **Chiunque la può eseguire, per qualunque utente.** L'esecuzione è aperta a tutti i ruoli e la funzione non ha un
  guard; la tabella delle assegnazioni non ha row security. Una sessione dell'applicazione può quindi leggere a quale
  azienda è assegnato un altro operatore, mentre il verbo che cambia l'assegnazione chiede il SUPER_ADMIN.

---

### Test

* `db/pgtap/script/test-fn-get-user-emittenti-scope.sql` — la modalità, le scelte offerte e il blocco dell'ultimo
  SUPER_ADMIN.

---

{% include-markdown "signature-core.md" %}
