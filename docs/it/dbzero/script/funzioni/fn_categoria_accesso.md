{% include-markdown "it/dbzero/script/manual/fn_categoria_accesso.md" %}
# ⚙️ Funzione `fn_categoria_accesso`

```sql
CREATE FUNCTION fn_categoria_accesso(p_auth_user_id integer)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_categoria_accesso(p_auth_user_id integer)
 RETURNS text
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 SELECT COALESCE(( SELECT k.categoria
            FROM script.fn_categorie_accesso() k(auth_user_id, categoria)
           WHERE (k.auth_user_id = fn_categoria_accesso.p_auth_user_id)), 'ALTRO'::text) AS "coalesce";
END

COMMENT ON FUNCTION script.fn_categoria_accesso(p_auth_user_id integer)
IS 'La categoria di una CREDENZIALE, cioe'' il tab dell''area Accessi in cui sta: SISTEMA (almeno una veste di sistema), OPERATORE (altrimenti, almeno una veste OPERATORE), ALTRO (tutte le altre, comprese le credenziali senza alcuna veste). La regola sta in script.fn_categorie_accesso, che la da'' per tutte le credenziali: questa risponde per una, e una credenziale che li'' manca e'' ALTRO. Chi filtra una lista legge quella, non questa a ogni riga. Contano tutte le vesti, anche spente: una persona disattivata resta nel suo tab. Un valore solo per credenziale rende la partizione dei tre tab vera per costruzione. SISTEMA prima di OPERATORE non sceglie fra due casi del modello: persona e macchina sulla stessa credenziale le rifiuta il guard trgfn_identita_digitali_guard_natura_credenziale; per una riga nata prima del guard vince la sola lettura del tab Di sistema, e la segnala dbops.vw_credenziali_da_sanare. INVOKER: le vesti sono sotto la row level security dello scope emittente, ma quelle che decidono la categoria (di sistema e OPERATORE) le vede chiunque; le vesti CLIENTE portano solo ad ALTRO, che e'' la risposta di partenza.';
```

</div>

---
{% include-markdown "signature-core.md" %}
