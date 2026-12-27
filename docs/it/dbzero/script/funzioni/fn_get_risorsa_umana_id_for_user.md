{% include-markdown "it/dbzero/script/manual/fn_get_risorsa_umana_id_for_user.md" %}
# ⚙️ Funzione `fn_get_risorsa_umana_id_for_user`

```sql
CREATE FUNCTION fn_get_risorsa_umana_id_for_user(p_auth_user_id integer)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_get_risorsa_umana_id_for_user(p_auth_user_id integer)
 RETURNS bigint
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 SELECT ru.id
    FROM (anagrafiche.identita_digitali idg
      JOIN anagrafiche.risorse_umane ru ON ((ru.soggetto_ruolo_id = idg.soggetto_ruolo_id)))
   WHERE ((idg.auth_user_id = fn_get_risorsa_umana_id_for_user.p_auth_user_id) AND (idg.ruolo_applicativo = 'OPERATORE'::config.ruolo_applicativo) AND idg.attivo AND ru.attivo)
   ORDER BY idg.id
  LIMIT 1;
END

COMMENT ON FUNCTION script.fn_get_risorsa_umana_id_for_user(p_auth_user_id integer)
IS 'La risorsa umana di una credenziale: quella della sua veste OPERATORE accesa, col rapporto acceso. NULL se non ce n''e'' una, o senza credenziale: decide chi legge. Non guarda le date della veste e del rapporto: se la veste sia utilizzabile oggi lo dice script.fn_veste_utilizzabile. Verso opposto: script.fn_get_auth_user_id_for_risorsa_umana. Il reparto: script.fn_get_uo_id_for_user. BEGIN ATOMIC, STABLE, INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
