{% include-markdown "it/dbzero/script/manual/fn_resolve_indirizzo_documento.md" %}
# ⚙️ Funzione `fn_resolve_indirizzo_documento`

```sql
CREATE FUNCTION fn_resolve_indirizzo_documento(p_soggetto_ruolo_id bigint, p_istanza_utility_id bigint, p_tipo_codice character varying)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_resolve_indirizzo_documento(p_soggetto_ruolo_id bigint, p_istanza_utility_id bigint, p_tipo_codice character varying)
 RETURNS TABLE(snapshot jsonb, origine_indirizzo_id bigint, origine_soggetto_ruolo_id bigint)
 LANGUAGE plpgsql
 STABLE ROWS 1
AS $function$
-- L'indirizzo di UN tipo, pronto per un documento: lo snapshot e da dove
-- viene. Dove cercare lo dice script.fn_trova_indirizzo, che controlla anche
-- i parametri; come si scrive lo dicono le due funzioni di snapshot.
DECLARE
    v_trovato record;
BEGIN
    SELECT t.livello, t.tipo_indirizzo_id, t.indirizzo_id
      INTO v_trovato
      FROM script.fn_trova_indirizzo(
               p_soggetto_ruolo_id, p_istanza_utility_id, ARRAY[p_tipo_codice]) AS t;

    -- Nessun livello ha risposto: zero righe. Se quel tipo sia obbligatorio
    -- lo sa chi chiama.
    IF NOT FOUND THEN
        RETURN;
    END IF;

    IF v_trovato.livello = 'SOGGETTO' THEN
        -- origine_indirizzo_id NULL con il ruolo valorizzato: la coppia che
        -- dice «viene dall'anagrafica del soggetto» e la distingue da un
        -- indirizzo digitato a mano.
        RETURN QUERY
        SELECT s.snapshot, NULL::bigint, p_soggetto_ruolo_id
          FROM anagrafiche.soggetti_ruoli sr
         CROSS JOIN LATERAL script.fn_snapshot_indirizzo_soggetto(
                        sr.soggetto_id, v_trovato.tipo_indirizzo_id) AS s
         WHERE sr.id = p_soggetto_ruolo_id
           AND s.snapshot IS NOT NULL;
        RETURN;
    END IF;

    RETURN QUERY
    SELECT s.snapshot, v_trovato.indirizzo_id, s.origine_soggetto_ruolo_id
      FROM script.fn_snapshot_indirizzo(v_trovato.indirizzo_id) AS s;
END;
$function$

COMMENT ON FUNCTION script.fn_resolve_indirizzo_documento(p_soggetto_ruolo_id bigint, p_istanza_utility_id bigint, p_tipo_codice character varying)
IS 'Risolve l''indirizzo di UN tipo per un documento: lo snapshot e la sua origine. Dove cercare lo dice script.fn_trova_indirizzo (istanza utility, ruolo generico, soggetto). Indirizzo del ruolo: origine_indirizzo_id e origine_soggetto_ruolo_id valorizzati. Indirizzo del soggetto: origine_indirizzo_id NULL e origine_soggetto_ruolo_id valorizzato, la coppia che lo distingue da un indirizzo digitato a mano. Lo snapshot lo compongono script.fn_snapshot_indirizzo e script.fn_snapshot_indirizzo_soggetto. Non prova altri tipi: il ripiego di uno slot lo applica script.fn_resolve_indirizzo_slot. Nessun indirizzo = zero righe, non errore: l''obbligo lo conosce chi chiama. Errori: parametri non validi E_VALIDAZIONE, tipo sconosciuto E_CONFIG_MANCANTE. STABLE, SECURITY INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
