{% include-markdown "it/dbzero/config/manual/fn_email_destinatari_proposti.md" %}
# ⚙️ Funzione `fn_email_destinatari_proposti`

```sql
CREATE FUNCTION fn_email_destinatari_proposti(p_documento_generato_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.fn_email_destinatari_proposti(p_documento_generato_id bigint)
 RETURNS TABLE(parte text, soggetto_ruolo_id bigint, contatto_id bigint, nominativo character varying, email character varying, predefinito boolean)
 LANGUAGE plpgsql
 ROWS 5
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: a chi si propone di scrivere la mail di un documento stampato.
-- ⚠️ VOLATILE perche' lo e' la cascata dei contatti che legge: non scrive niente.
DECLARE
    v_chi   text := 'config.fn_email_destinatari_proposti';  -- un nome: nessuna colonna
    v_tipo  documenti.documenti_generati.sorgente_tipo_id%TYPE;
    v_id    documenti.documenti_generati.sorgente_id%TYPE;
    v_uid   documenti.documenti_generati.sorgente_uid%TYPE;
    v_uo    config.unita_organizzative.id%TYPE;
BEGIN
    SELECT d.sorgente_tipo_id, d.sorgente_id, d.sorgente_uid
      INTO v_tipo, v_id, v_uid
      FROM documenti.documenti_generati d
     WHERE d.id = p_documento_generato_id;

    IF NOT FOUND THEN
        RETURN;   -- il documento non c'e' o non si vede: nessuna proposta
    END IF;

    v_uo := script.fn_get_uo_id_for_user(script.fn_utente_di_sessione(v_chi));

    RETURN QUERY
    WITH parti AS (
        -- La controparte, col suo conto quando il documento lo ha: l'istanza
        -- dei contatti sta sul conto.
        SELECT 'CONTROPARTE'::text AS parte, 0 AS ordine,
               c.soggetto_ruolo_id, c.billing_account_id
          FROM script.fn_get_sorgente_controparte_sr_id(v_tipo, v_id, v_uid) c
         WHERE c.soggetto_ruolo_id IS NOT NULL
        UNION ALL
        -- Le altre parti che il catalogo dichiara per quel tipo di documento.
        SELECT a.colonna::text, 1,
               a.soggetto_ruolo_id, NULL::bigint
          FROM script.fn_get_sorgente_altre_parti(v_tipo, v_id, v_uid) a
         WHERE a.soggetto_ruolo_id IS NOT NULL
    ),
    risolte AS MATERIALIZED (
        SELECT p.parte, p.ordine, p.soggetto_ruolo_id, sr.soggetto_id, ba.istanza_utility_id
          FROM parti p
          JOIN anagrafiche.soggetti_ruoli sr ON sr.id = p.soggetto_ruolo_id
          LEFT JOIN anagrafiche.billing_account ba ON ba.id = p.billing_account_id
         -- La parte che chi chiama non vede non si propone. MATERIALIZED: si
         --   scarta prima di chiederne i contatti, che altrimenti rifiutano.
         WHERE script.fn_ruolo_in_perimetro(p.soggetto_ruolo_id)
    )
    SELECT r.parte,
           r.soggetto_ruolo_id,
           k.id,
           k.nominativo,
           k.email,
           COALESCE(k.id = pd.id, false)
      FROM risolte r
     CROSS JOIN LATERAL script.fn_get_contatti(
                    r.soggetto_id, r.soggetto_ruolo_id, r.istanza_utility_id, NULL, v_uo) k
      LEFT JOIN LATERAL (
                    SELECT x.id
                      FROM script.fn_get_contatto_default(
                               r.soggetto_id, r.soggetto_ruolo_id, r.istanza_utility_id, NULL, v_uo) x
                ) pd ON true
     WHERE NULLIF(btrim(k.email), '') IS NOT NULL
     ORDER BY r.ordine, r.parte, COALESCE(k.id = pd.id, false) DESC, k.id;
END
$function$

COMMENT ON FUNCTION config.fn_email_destinatari_proposti(p_documento_generato_id bigint)
IS 'Lettura: a chi si propone di scrivere la mail di un documento stampato. Una riga per contatto con un indirizzo di posta ordinaria: parte (CONTROPARTE, oppure il nome della colonna che config.sorgenti dichiara fra le altre parti del documento, come il vettore di una bolla), soggetto_ruolo_id della parte, contatto_id, nominativo, email, predefinito. La controparte e il suo conto vengono da script.fn_get_sorgente_controparte_sr_id, le altre parti da script.fn_get_sorgente_altre_parti: nessun elenco di documenti scritto qui. I contatti sono quelli di script.fn_get_contatti per la parte (il migliore per ogni tipo di contatto), con l''istanza del conto per la controparte e il reparto di chi chiama; predefinito e'' vero sul contatto di script.fn_get_contatto_default. La PEC non si propone. Prima la controparte, col predefinito in testa. Il documento che non esiste o che chi chiama non vede: nessuna riga; un documento senza controparte ne'' altre parti: nessuna riga. La parte che e'' il ruolo cliente di un''azienda fuori dal perimetro non si propone (script.fn_ruolo_in_perimetro). INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
