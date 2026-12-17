# ⚙️ Funzione `fn_contratto_prezzo_scarto`

```sql
CREATE FUNCTION fn_contratto_prezzo_scarto(p_listino_id bigint, p_listino_versione_id bigint, p_articolo_id uuid, p_data date)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_contratto_prezzo_scarto(p_listino_id bigint, p_listino_versione_id bigint, p_articolo_id uuid, p_data date)
 RETURNS text
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: il motivo di un addebito di contratto senza prezzo al giorno
--   p_data. Si chiama solo quando il prezzo manca.
DECLARE
    v_versione vendite.listini_versioni.id%TYPE;
BEGIN
    -- Negoziato puro: il prezzo doveva stare sulla riga.
    IF p_listino_id IS NULL THEN
        RETURN 'SENZA_PREZZO';
    END IF;

    v_versione := vendite.fn_listino_versione_alla_data(p_listino_id, p_listino_versione_id, p_data);
    IF v_versione IS NULL THEN
        RETURN 'LISTINO_MANCANTE';
    END IF;

    IF NOT EXISTS (SELECT 1
                     FROM vendite.listini_righe lr
                    WHERE lr.listino_versione_id = v_versione
                      AND lr.articolo_id = p_articolo_id
                      AND lr.attivo IS TRUE)
       AND NOT EXISTS (SELECT 1
                         FROM vendite.listini_righe_componenti lrc
                        WHERE lrc.listino_versione_id = v_versione
                          AND lrc.articolo_padre_id = p_articolo_id
                          AND lrc.attivo IS TRUE
                          AND lrc.validita @> p_data) THEN
        RETURN 'ARTICOLO_NON_A_LISTINO';
    END IF;

    RETURN 'SENZA_PREZZO';
END;
$function$

COMMENT ON FUNCTION vendite.fn_contratto_prezzo_scarto(p_listino_id bigint, p_listino_versione_id bigint, p_articolo_id uuid, p_data date)
IS 'Perche'' un addebito di contratto non ha il prezzo a un giorno, dai valori della testata (listino e versione fissata): LISTINO_MANCANTE, il listino non ha una versione in vigore quel giorno; ARTICOLO_NON_A_LISTINO, la versione c''e'' ma l''articolo no (ne'' una riga attiva ne'' componenti di kit validi); SENZA_PREZZO, l''articolo c''e'' ma il prezzo non si ricava (un componente del kit senza prezzo), o il contratto non ha un listino. Non dice se il prezzo c''e'': si chiama quando manca. Lettore: vendite.fn_contratti_addebiti_maturati_con_provenienza, una tantum e canoni. STABLE, SECURITY INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
