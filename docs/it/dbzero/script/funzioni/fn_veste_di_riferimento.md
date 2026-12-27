{% include-markdown "it/dbzero/script/manual/fn_veste_di_riferimento.md" %}
# ⚙️ Funzione `fn_veste_di_riferimento`

```sql
CREATE FUNCTION fn_veste_di_riferimento(p_auth_user_id integer, p_ruolo_applicativo config.ruolo_applicativo)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_veste_di_riferimento(p_auth_user_id integer, p_ruolo_applicativo config.ruolo_applicativo)
 RETURNS bigint
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 SELECT idg.id
    FROM anagrafiche.identita_digitali idg
   WHERE ((idg.auth_user_id = fn_veste_di_riferimento.p_auth_user_id) AND (idg.ruolo_applicativo = fn_veste_di_riferimento.p_ruolo_applicativo))
   ORDER BY idg.attivo DESC, idg.data_insert DESC, idg.id DESC
  LIMIT 1;
END

COMMENT ON FUNCTION script.fn_veste_di_riferimento(p_auth_user_id integer, p_ruolo_applicativo config.ruolo_applicativo)
IS 'Fra le vesti di un tipo che una credenziale porta, quella che si guarda: l''accesa (al piu'' una, l''indice unico vale sulle attive), altrimenti la spenta piu'' recente (data_insert, poi id). Ritorna l''id della veste, NULL se non ce n''e''. Un JOIN sul solo tipo prenderebbe anche le spente accanto all''accesa. La leggono script.fn_get_user_profile, script.fn_get_operatore_detail e il backend, per l''elenco degli operatori. BEGIN ATOMIC, STABLE, INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
