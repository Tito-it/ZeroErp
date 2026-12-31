# ⚙️ Funzione `fn_articolo_contenuti_blocca`

```sql
CREATE FUNCTION fn_articolo_contenuti_blocca(p_articolo_id uuid, p_chi text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION catalogo.fn_articolo_contenuti_blocca(p_articolo_id uuid, p_chi text)
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
BEGIN
    -- Scopo: chi chiama scrive l'articolo, e l'articolo c'e'. Lo blocca: due
    --   gesti sulle immagini o sui testi dello stesso articolo vanno in fila.
    PERFORM script.fn_guard_livello(
                script.fn_utente_di_sessione(p_chi), 'catalogo', 'articolo',
                'TUTTO'::config.livello_accesso);

    PERFORM 1 FROM catalogo.articoli a WHERE a.id = p_articolo_id FOR NO KEY UPDATE;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'catalogo', p_chi, 'E_ARTICOLO_NOT_FOUND',
            jsonb_build_object('campo', 'articolo_id', 'articolo_id', p_articolo_id),
            NULL::uuid,
            COALESCE(p_articolo_id::text, '(vuoto)'));
    END IF;
END
$function$

COMMENT ON FUNCTION catalogo.fn_articolo_contenuti_blocca(p_articolo_id uuid, p_chi text)
IS 'Primo passo dei verbi che scrivono le immagini e i testi di un articolo: chiede il livello di scrittura sull''articolo (script.fn_guard_livello su catalogo/articolo, TUTTO; altrimenti E_PERMESSO_NEGATO) e blocca la riga dell''articolo, cosi'' due gesti sullo stesso articolo vanno in fila e l''ordine e la principale restano coerenti. L''articolo che non c''e'': E_ARTICOLO_NOT_FOUND. Interna.';
```

</div>

---
{% include-markdown "signature-core.md" %}
