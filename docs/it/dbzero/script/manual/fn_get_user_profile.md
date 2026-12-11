## Documentazione Concettuale -- Funzione `script.fn_get_user_profile`

> **Ultimo aggiornamento**: 11 dicembre 2026

> Vedi anche
>
> Funzioni correlate:
>
> [script.fn_get_soggetto_dati_by_ruolo](/dbzero/script/funzioni/fn_get_soggetto_dati_by_ruolo)
> [script.fn_get_user_permissions_map](/dbzero/script/funzioni/fn_get_user_permissions_map)
> [script.fn_get_user_actions_map](/dbzero/script/funzioni/fn_get_user_actions_map)
> [script.fn_get_user_object_permissions_map](/dbzero/script/funzioni/fn_get_user_object_permissions_map)
> [script.fn_is_super_admin](/dbzero/script/funzioni/fn_is_super_admin)
> [script.fn_current_identita_context](/dbzero/script/funzioni/fn_current_identita_context)
> [script.fn_veste_di_riferimento](/dbzero/script/funzioni/fn_veste_di_riferimento)
> [script.fn_veste_utilizzabile](/dbzero/script/funzioni/fn_veste_utilizzabile)
> [script.fn_resolve_emittente_for_user](/dbzero/script/funzioni/fn_resolve_emittente_for_user) — l'emittente di chi agisce, che il blocco `emittente` non è
>
> Approfondimento tabelle:
>
> [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali)
> [anagrafiche.risorse_umane](/dbzero/anagrafiche/tabelle/risorse_umane)
> [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali)
> [config.user_emittenti_fiscali](/dbzero/config/tabelle/user_emittenti_fiscali)
>
> Guide:
>
> [Architettura Multi-Face Auth](/guide/architettura-multi-face-auth) · [Contratto GUC `app.*`](/guide/contratto-guc-app)

La funzione **`script.fn_get_user_profile(p_auth_user_id)`** restituisce un
**JSONB** con il profilo dell'utente collegato, **nella veste della sua sessione**.

E' l'entrypoint DB del profilo utente esposto da `GET /api/v1/core/me/`.
Una chiamata sola porta:

- i dati della credenziale (`auth_user`)
- il tipo della veste (`ruolo_applicativo`)
- il soggetto della veste
- per l'operatore, la risorsa umana e l'emittente configurato
- i permessi: super admin, aree, azioni, oggetti
- il flag `deve_cambiare_password`

---
### Di quale veste è il profilo

Una credenziale porta più vesti: la stessa persona può essere operatore, e cliente di una
o più aziende. Il profilo è di **quella con cui è entrata**.

| Chi chiede | La veste del profilo |
|------------|----------------------|
| la sessione della credenziale stessa (`app.current_user_id` è `p_auth_user_id`, e c'è `app.current_identita_id`) | quella della sessione, di qualunque tipo |
| nessuna identità di sessione (psql, un processo, un test), o la sessione di un altro operatore | la veste `OPERATORE` [di riferimento](/dbzero/script/funzioni/fn_veste_di_riferimento): l'accesa, o la spenta più recente |
| una sessione di portale senza la sua identità, o che chiede la credenziale di un altro | nessuna: `E_ADMIN_VALIDAZIONE` |
| una sessione che porta una veste ma non ne dichiara il tipo in `app.ruolo_applicativo`, o ne dichiara un altro | nessuna: `E_ADMIN_VALIDAZIONE` |

⛔ Le ultime due righe non sono casi da coprire con un ripiego. Il ripiego sull'operatore
mostrerebbe a una sessione di portale il nome e i dati di un'altra veste. E il super admin e le
mappe dei permessi leggono il tipo, non la veste: con una veste di cliente senza il suo tipo, il
profilo direbbe `CLIENTE` coi poteri dell'operatore.

La veste della sessione non è un parametro: il backend l'ha già validata quando scrive le
GUC ([fn_veste_della_sessione](/dbzero/script/funzioni/fn_veste_della_sessione)), e da lì la
leggono anche i permessi del profilo.

---
### Scopo Principale

- **Profilo utente completo in una chiamata**
- **Payload JSONB stabile ed estendibile**
- **Riuso delle funzioni di dominio** per soggetto e mappe permessi
- **Riduzione query interne**: dalla revisione `20260410-16` la lettura di
  `auth_user + identita_digitali + risorse_umane + lookup qualifica/UO`
  viene eseguita in una sola `SELECT`

---
### Parametri di Input

| Nome | Tipo | Obbligatorio | Descrizione |
|------|------|:------------:|-------------|
| `p_auth_user_id` | `django.auth_user.id%TYPE` | Si | ID utente Django (`auth_user.id`), deve essere `> 0` |

### Guard di validazione

| Condizione | Codice errore | Effetto |
|------------|---------------|---------|
| `p_auth_user_id` NULL o `<= 0` | `E_ADMIN_VALIDAZIONE` | blocco immediato |
| `auth_user` inesistente | `E_ADMIN_VALIDAZIONE` | profilo non costruibile |
| nessuna veste per il profilo (tabella qui sopra), la veste in sessione è di un'altra credenziale, o il suo tipo non è quello della sessione | `E_ADMIN_VALIDAZIONE` | profilo non costruibile |
| veste `OPERATORE` senza `risorse_umane` | `E_ADMIN_VALIDAZIONE` | catena utente incompleta (viene **prima** del guard sotto: è un difetto di dati, non un accesso chiuso) |
| veste **non utilizzabile oggi** ([fn_veste_utilizzabile](/dbzero/script/funzioni/fn_veste_utilizzabile)): spenta o fuori dalle sue date, soggetto spento e, per l'operatore, rapporto spento o fuori dalle sue date | `E_UTENTE_DISABILITATO` | login bloccato; il segnaposto è lo username |

Spenta o fuori date è lo stesso esito, con un codice solo: chi non entra chiede
all'amministratore, che le date le vede nel dettaglio.

Tutti i guard usano `script.fn_log_and_raise_error`.

⭐ **La veste di operatore spenta non chiude quella di cliente.** Conta la sola veste della
sessione: chi non lavora più per l'azienda, ma ne resta cliente, entra dal portale.

---
### Struttura del JSONB

La funzione restituisce un JSONB con 10 chiavi, **le stesse per ogni veste**:

| Chiave | Operatore | Cliente, fornitore |
|--------|-----------|--------------------|
| `utente` | la credenziale | la credenziale |
| `ruolo_applicativo` | `OPERATORE` | `CLIENTE`, `FORNITORE_PORTALE` |
| `soggetto` | il soggetto del rapporto di lavoro | il soggetto per cui è entrato |
| `risorse_umane` | la risorsa umana | `null` |
| `emittente` | l'emittente configurato, o `null` | `null` |
| `is_super_admin` | secondo i profili | `false` |
| `permessi_area` | secondo i profili | `BLOCCATO` su ogni area |
| `azioni_abilitate` | secondo i profili | `false` per ogni azione |
| `permessi_oggetto` | secondo i profili | `BLOCCATO` su ogni oggetto |
| `deve_cambiare_password` | della credenziale | della credenziale |

### Esempio di output

```json
{
  "utente": {
    "auth_user_id": 1,
    "username": "mtitini",
    "first_name": "Michele",
    "last_name": "Titini",
    "email": "m@example.com"
  },
  "is_super_admin": true,
  "ruolo_applicativo": "OPERATORE",
  "risorse_umane": {
    "risorsa_umana_id": 5,
    "soggetto_ruolo_id": 12,
    "qualifica_id": 2,
    "qualifica_codice": "DEV",
    "unita_organizzativa_id": 3,
    "valido_dal": "2024-01-01",
    "valido_al": null,
    "attivo": true
  },
  "soggetto": { "...output di fn_get_soggetto_dati_by_ruolo..." },
  "emittente": { "...campi emittente + output soggetto emittente..." },
  "permessi_area": {
    "anagrafiche": "TUTTO",
    "vendite": "LETTURA"
  },
  "azioni_abilitate": {
    "genera_fatture_lotti": true
  },
  "permessi_oggetto": {
    "vendite.fattura": "LETTURA"
  },
  "deve_cambiare_password": false
}
```

---
### Dettaglio blocchi

#### `utente`

JSONB costruito da `django.auth_user`:

- `auth_user_id`
- `username`
- `first_name`
- `last_name`
- `email`

#### `is_super_admin`

Boolean prodotto da `script.fn_is_super_admin(p_auth_user_id)`, che legge il contesto
della sessione: fuori dalla veste `OPERATORE` è `false`, anche per chi da operatore è
super admin.

#### `ruolo_applicativo`

Il tipo della veste del profilo (`identita_digitali.ruolo_applicativo`), letto dalla stessa
riga da cui viene `soggetto`: i due non possono dire cose diverse.

#### `risorse_umane`

Solo per la veste `OPERATORE`; per le altre è `null`. JSONB costruito da
`anagrafiche.risorse_umane` con lookup su:

- `config.qualifiche`
- `config.unita_organizzative`

Include:

- `risorsa_umana_id`
- `soggetto_ruolo_id`
- `qualifica_id`
- `qualifica_codice`
- `qualifica_codice_interno`
- `qualifica_descrizione`
- `unita_organizzativa_id`
- `unita_organizzativa_codice`
- `unita_organizzativa_codice_interno`
- `unita_organizzativa_descrizione`
- `valido_dal`
- `valido_al`
- `attivo`

#### `soggetto`

E' l'output completo di `script.fn_get_soggetto_dati_by_ruolo(v_soggetto_ruolo_id)`
convertito in JSONB, sul `soggetto_ruolo_id` della veste.

#### `emittente`

Solo per la veste `OPERATORE`; per le altre è `null`. Se risolto, il blocco contiene:

- `emittente_fiscale_id`
- `emittente_fiscale_uid`
- `emittente_codice`
- `emittente_descrizione`
- `user_emittente_fiscale_id`
- `regime_fiscale_rf`
- `valuta_id`

piu' tutti i campi soggetto dell'emittente, ottenuti ancora tramite
`fn_get_soggetto_dati_by_ruolo`.

Il blocco è l'emittente **configurato** dell'utente: la sua riga di
`config.user_emittenti_fiscali`, al più una per utente, con l'emittente attivo.
Senza riga il valore è `null`: per il super admin, che è multi-emittente e non ha
la riga, e per l'operatore non ancora configurato, che non ha nessuna azienda su
cui scrivere.

⛔ Il gestore globale (la riga di `anagrafiche.emittenti_fiscali_billing_account`
senza billing account e predefinita) **non** entra nel blocco: non è l'azienda di
nessuno che agisca. Fino al 25 novembre 2026 era il ripiego di chi non aveva una
riga, e i form proponevano a un operatore non configurato di scrivere su
un'azienda non sua.

Il blocco descrive l'utente, non la sessione: non segue l'emittente scelto in
alto (`app.current_emittente_id`). L'emittente su cui chi agisce legge e scrive è
`script.fn_resolve_emittente_for_user`.

#### `permessi_area`

Mappa `{schema_db: livello}` prodotta da
`script.fn_get_user_permissions_map(p_auth_user_id)`. Fuori dalla veste `OPERATORE` ogni
area è `BLOCCATO`.

#### `azioni_abilitate`

Mappa `{permission_codename: boolean}` prodotta da
`script.fn_get_user_actions_map(p_auth_user_id)`. Fuori dalla veste `OPERATORE` ogni azione
è `false`.

#### `permessi_oggetto`

Mappa `{app_label.model_name: livello}` prodotta da
`script.fn_get_user_object_permissions_map(p_auth_user_id)`: il livello effettivo di ogni
oggetto del catalogo, col tetto dell'area. Fuori dalla veste `OPERATORE` ogni oggetto è
`BLOCCATO`.

#### `deve_cambiare_password`

Boolean della **credenziale**, non della veste: la password è una
([fn_get_deve_cambiare_password](/dbzero/script/funzioni/fn_get_deve_cambiare_password)).

---
### Flusso Logico Interno

1. Guard su `p_auth_user_id`
2. La veste del profilo, dal contesto della sessione o di riferimento
3. Una query sola: `auth_user`, la veste e, per l'operatore, risorsa umana, qualifica e
   unità organizzativa
4. Guard: credenziale, veste, tipo della veste uguale a quello della sessione, risorsa umana dell'operatore, veste utilizzabile oggi
5. I blocchi `risorse_umane` (operatore), `soggetto`, `emittente` (operatore)
6. La composizione finale, con le mappe dei permessi

### Test

`db/pgtap/script/test-fn-get-user-profile-guc-aware.sql`: la veste della sessione, il
ripiego, i rifiuti. `db/pgtap/script/test-fn-get-soggetto-dati-and-user-profile.sql`: i
blocchi del profilo dell'operatore.

---
### Esempi

```sql
-- Profilo completo
SELECT script.fn_get_user_profile(1);

-- Solo la mappa permessi area
SELECT script.fn_get_user_profile(1) -> 'permessi_area';

-- Solo la mappa dei livelli per oggetto
SELECT script.fn_get_user_profile(1) -> 'permessi_oggetto';

-- Solo il blocco emittente
SELECT script.fn_get_user_profile(1) -> 'emittente';
```
