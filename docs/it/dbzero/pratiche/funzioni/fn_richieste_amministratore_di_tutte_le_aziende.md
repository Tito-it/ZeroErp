{% include-markdown "it/dbzero/pratiche/manual/fn_richieste_amministratore_di_tutte_le_aziende.md" %}
# ⚙️ Funzione `fn_richieste_amministratore_di_tutte_le_aziende`

```sql
CREATE FUNCTION fn_richieste_amministratore_di_tutte_le_aziende(p_anche_chiuse boolean)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pratiche.fn_richieste_amministratore_di_tutte_le_aziende(p_anche_chiuse boolean DEFAULT false)
 RETURNS SETOF pratiche.vw_richieste_amministratore
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
BEGIN
    -- Scopo: le richieste di ogni azienda, per il SUPER_ADMIN, qualunque
    --   azienda abbia scelto. Quelle che aspettano una risposta per scadenza,
    --   le sospese in coda; poi le concluse, se chieste, dalla piu' recente.
    -- Aspetta una risposta: lo stato della pratica ha ancora un'uscita attiva,
    --   come in pratiche.fn_coda_lavoro_operatore.
    PERFORM script.fn_guard_super_admin(
        script.fn_utente_di_sessione('pratiche.fn_richieste_amministratore_di_tutte_le_aziende'));

    RETURN QUERY
    SELECT v.*
      FROM pratiche.vw_richieste_amministratore v
     CROSS JOIN LATERAL (
           SELECT EXISTS (SELECT 1
                            FROM config.stati_pratiche sp
                            JOIN config.transizioni_stati_pratiche t ON t.stato_da_id = sp.id
                           WHERE sp.codice_interno = v.stato_pratica
                             AND t.attivo) AS in_attesa) a
     WHERE a.in_attesa OR p_anche_chiuse IS TRUE
     ORDER BY a.in_attesa DESC,
              v.aperta DESC,
              CASE WHEN a.in_attesa THEN v.data_scadenza END NULLS LAST,
              CASE WHEN a.in_attesa THEN v.inviata_il END,
              v.inviata_il DESC;
END;
$function$

COMMENT ON FUNCTION pratiche.fn_richieste_amministratore_di_tutte_le_aziende(p_anche_chiuse boolean)
IS 'Le righe di pratiche.vw_richieste_amministratore di ogni azienda, per il SUPER_ADMIN, anche quando ha scelto un''azienda di lavoro. Le aperte, dalla scadenza piu'' vicina, poi le sospese, che aspettano ancora una risposta; con p_anche_chiuse = true seguono le chiuse e le ritirate, dalla piu'' recente. Chi non e'' SUPER_ADMIN riceve E_PERMESSO_NEGATO. Solo lettura: presa in carico e chiusura si fanno dentro l''azienda della richiesta. SECURITY DEFINER: legge oltre la row level security, che con un''azienda scelta mostra solo quella.';
```

</div>

---
{% include-markdown "signature-core.md" %}
