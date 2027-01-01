{% include-markdown "it/dbzero/script/manual/fn_contatto_predefinito_con_email.md" %}
# ⚙️ Funzione `fn_contatto_predefinito_con_email`

```sql
CREATE FUNCTION fn_contatto_predefinito_con_email(p_soggetto_id uuid, p_soggetto_ruolo_id bigint, p_istanza_utility_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_contatto_predefinito_con_email(p_soggetto_id uuid, p_soggetto_ruolo_id bigint, p_istanza_utility_id bigint)
 RETURNS TABLE(contatto_id bigint, email character varying)
 LANGUAGE plpgsql
 STABLE ROWS 1
AS $function$
#variable_conflict use_column
BEGIN
    -- Scopo: fra i contatti predefiniti di istanza, ruolo e soggetto, il
    --   primo che ha un'email. Zero o una riga.
    IF p_soggetto_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'script.fn_contatto_predefinito_con_email',
            'E_CONTATTI_SOGGETTO_OBBLIGATORIO',
            jsonb_build_object('parametro',          'p_soggetto_id',
                               'soggetto_ruolo_id',  p_soggetto_ruolo_id,
                               'istanza_utility_id', p_istanza_utility_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    -- Un ruolo o un'istanza non chiesti (NULL) lasciano i soli contatti
    -- del livello sopra: il confronto con NULL non e' vero.
    RETURN QUERY
    SELECT c.id, c.email
      FROM anagrafiche.contatti c
     WHERE c.soggetto_id = p_soggetto_id
       AND c.is_default
       AND NULLIF(btrim(c.email), '') IS NOT NULL
       AND (c.soggetto_ruolo_id IS NULL OR c.soggetto_ruolo_id = p_soggetto_ruolo_id)
       AND (c.istanza_utility_id IS NULL OR c.istanza_utility_id = p_istanza_utility_id)
     ORDER BY CASE WHEN c.istanza_utility_id IS NOT NULL THEN 1
                   WHEN c.soggetto_ruolo_id  IS NOT NULL THEN 2
                   ELSE 3 END,
              c.id
     LIMIT 1;
END
$function$

COMMENT ON FUNCTION script.fn_contatto_predefinito_con_email(p_soggetto_id uuid, p_soggetto_ruolo_id bigint, p_istanza_utility_id bigint)
IS 'Fra i contatti predefiniti di un soggetto, il primo che ha un''email: prima quello dell''istanza chiesta, poi quello del ruolo chiesto, poi quello del soggetto. Rende contatto_id ed email; nessuna riga se nessun predefinito ha un''email. Un contatto non predefinito non si sceglie. Senza ruolo o senza istanza (NULL) contano i soli livelli sopra. E'' la lettura per le mail che partono da sole, dove nessuno vedrebbe un campo vuoto: script.fn_get_contatto_default rende invece il predefinito piu'' specifico anche senza email, per chi lo mostra a un operatore. La leggono shop.fn_invio_lavoro (il destinatario delle mail dell''area clienti), config.fn_email_bozza_da_documento (il destinatario della bozza che quel processo prepara) e anagrafiche.fn_email_azienda (l''indirizzo dell''azienda). Il soggetto e'' obbligatorio: NULL e'' E_CONTATTI_SOGGETTO_OBBLIGATORIO. INVOKER: legge i contatti che chi chiama vede.';
```

</div>

---
{% include-markdown "signature-core.md" %}
