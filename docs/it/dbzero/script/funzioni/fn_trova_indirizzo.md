{% include-markdown "it/dbzero/script/manual/fn_trova_indirizzo.md" %}
# ⚙️ Funzione `fn_trova_indirizzo`

```sql
CREATE FUNCTION fn_trova_indirizzo(p_soggetto_ruolo_id bigint, p_istanza_utility_id bigint, p_tipi_codici character varying[])
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_trova_indirizzo(p_soggetto_ruolo_id bigint, p_istanza_utility_id bigint, p_tipi_codici character varying[])
 RETURNS TABLE(livello text, tipo_indirizzo_id integer, indirizzo_id bigint, indirizzo_soggetto_id bigint)
 LANGUAGE plpgsql
 STABLE ROWS 1
AS $function$
-- Il primo indirizzo che risponde a un elenco ordinato di tipi.
-- Prima il tipo, poi il livello: un tipo si cerca su istanza, ruolo generico
-- e soggetto prima di passare al tipo dopo. Un ripiego sostituisce un
-- indirizzo che non c'e', non uno scritto sul soggetto.
DECLARE
    v_sconosciuti text;   -- elenco per il messaggio: nessuna colonna dietro
BEGIN
    IF p_soggetto_ruolo_id IS NULL OR p_soggetto_ruolo_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'script', 'fn_trova_indirizzo', 'E_VALIDAZIONE',
            jsonb_build_object('p_soggetto_ruolo_id', p_soggetto_ruolo_id),
            NULL::uuid, 'p_soggetto_ruolo_id deve essere > 0');
    END IF;

    -- L'istanza e' facoltativa; zero o negativa e' un errore di chi chiama,
    -- non «nessuna istanza».
    IF p_istanza_utility_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'script', 'fn_trova_indirizzo', 'E_VALIDAZIONE',
            jsonb_build_object('p_istanza_utility_id', p_istanza_utility_id),
            NULL::uuid, 'p_istanza_utility_id se fornito deve essere > 0');
    END IF;

    IF COALESCE(cardinality(p_tipi_codici), 0) = 0
       OR EXISTS (SELECT 1 FROM unnest(p_tipi_codici) AS u(codice)
                   WHERE COALESCE(btrim(u.codice), '') = '') THEN
        PERFORM script.fn_log_and_raise_error(
            'script', 'fn_trova_indirizzo', 'E_VALIDAZIONE',
            jsonb_build_object('p_tipi_codici', p_tipi_codici),
            NULL::uuid, 'serve almeno un tipo di indirizzo, e nessuno vuoto');
    END IF;

    SELECT string_agg(u.codice, ', ' ORDER BY u.posizione)
      INTO v_sconosciuti
      FROM unnest(p_tipi_codici) WITH ORDINALITY AS u(codice, posizione)
     WHERE NOT EXISTS (SELECT 1 FROM config.tipi_indirizzi t
                        WHERE t.codice_interno = u.codice);

    IF v_sconosciuti IS NOT NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'script', 'fn_trova_indirizzo', 'E_CONFIG_MANCANTE',
            jsonb_build_object('codice_interno', v_sconosciuti),
            NULL::uuid, concat('tipo indirizzo non configurato: ', v_sconosciuti));
    END IF;

    -- Un ruolo nascosto non e' un ruolo senza indirizzi: niente ripiego.
    PERFORM script.fn_guard_ruolo_in_perimetro(p_soggetto_ruolo_id, 'script.fn_trova_indirizzo');

    -- I candidati di un tipo sono al massimo tre, uno per livello: lo
    -- garantiscono le due unique parziali di anagrafiche.indirizzi e quella
    -- di anagrafiche.indirizzi_soggetti. Il LIMIT 1 e' deterministico.
    RETURN QUERY
    SELECT x.livello, t.id, x.indirizzo_id, x.indirizzo_soggetto_id
      FROM unnest(p_tipi_codici) WITH ORDINALITY AS u(codice, posizione)
      JOIN config.tipi_indirizzi t ON t.codice_interno = u.codice
     CROSS JOIN LATERAL (
            SELECT CASE WHEN i.istanza_utility_id IS NULL THEN 'RUOLO' ELSE 'ISTANZA' END AS livello,
                   CASE WHEN i.istanza_utility_id IS NULL THEN 2 ELSE 1 END               AS ordine,
                   i.id                                                                   AS indirizzo_id,
                   NULL::bigint                                                           AS indirizzo_soggetto_id
              FROM anagrafiche.indirizzi i
             WHERE i.soggetto_ruolo_id = p_soggetto_ruolo_id
               AND i.tipo_indirizzo_id = t.id
               AND (i.istanza_utility_id = p_istanza_utility_id
                    OR i.istanza_utility_id IS NULL)
            UNION ALL
            SELECT 'SOGGETTO', 3, NULL::bigint, s.id
              FROM anagrafiche.soggetti_ruoli sr
              JOIN anagrafiche.indirizzi_soggetti s ON s.soggetto_id = sr.soggetto_id
             WHERE sr.id = p_soggetto_ruolo_id
               AND s.tipo_indirizzo_id = t.id
           ) AS x
     ORDER BY u.posizione, x.ordine
     LIMIT 1;
END;
$function$

COMMENT ON FUNCTION script.fn_trova_indirizzo(p_soggetto_ruolo_id bigint, p_istanza_utility_id bigint, p_tipi_codici character varying[])
IS 'Building block: quale indirizzo d''anagrafica risponde a un elenco ORDINATO di tipi (codice_interno) per un soggetto-ruolo. Prima il tipo, poi il livello: ogni tipo si cerca sull''istanza utility (se data), sul ruolo generico e sul soggetto, e solo se manca ovunque si passa al tipo dopo. Rende una riga, o nessuna se nessun tipo ha un indirizzo: se fosse obbligatorio lo sa chi chiama. livello dice ISTANZA, RUOLO o SOGGETTO; l''id sta in indirizzo_id (anagrafiche.indirizzi) per i primi due, in indirizzo_soggetto_id (anagrafiche.indirizzi_soggetti) per il terzo: due colonne perche'' sono id di due tabelle. Quali tipi provare lo dichiara chi chiama. Errori: ruolo o istanza non validi, elenco vuoto o con un codice vuoto E_VALIDAZIONE; codice sconosciuto E_CONFIG_MANCANTE. Un ruolo che chi chiama non vede: E_SOGGETTO_RUOLO_NON_TROVATO (script.fn_guard_ruolo_in_perimetro), mai il ripiego sul soggetto. Lettori: script.fn_resolve_indirizzo_documento, script.fn_get_search_detail. STABLE, SECURITY INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
