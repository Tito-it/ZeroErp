{% include-markdown "it/dbzero/script/manual/fn_primo_registro_chiuso.md" %}
# ⚙️ Funzione `fn_primo_registro_chiuso`

```sql
CREATE FUNCTION fn_primo_registro_chiuso(p_magazzini bigint[], p_articoli uuid[], p_giorno date)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_primo_registro_chiuso(p_magazzini bigint[], p_articoli uuid[], p_giorno date)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: il primo motivo di script.fn_check_registro_chiuso fra gli
--   articoli di un documento, nell'ordine degli articoli e, per ogni
--   articolo, dei magazzini. NULL se il giorno e' aperto per tutti.
DECLARE
    v_articolo magazzino.inventari_righe.articolo_id%TYPE;
    v_magazzino magazzino.inventari.magazzino_id%TYPE;
    -- un elemento dell'array della primitiva: nessuna colonna dietro
    v_motivo   jsonb;
BEGIN
    FOREACH v_articolo IN ARRAY COALESCE(p_articoli, '{}') LOOP
        FOREACH v_magazzino IN ARRAY COALESCE(p_magazzini, '{}') LOOP
            v_motivo := script.fn_check_registro_chiuso(v_magazzino, v_articolo, p_giorno) -> 0;
            IF v_motivo IS NOT NULL THEN
                RETURN v_motivo;
            END IF;
        END LOOP;
    END LOOP;
    RETURN NULL;
END;
$function$

COMMENT ON FUNCTION script.fn_primo_registro_chiuso(p_magazzini bigint[], p_articoli uuid[], p_giorno date)
IS 'Building block: il primo motivo di script.fn_check_registro_chiuso (E_MAG_REGISTRO_CHIUSO, reason REGISTRO_CHIUSO) fra gli articoli di un documento, cioe'' il primo articolo il cui giorno p_giorno e'' gia'' contato da un inventario registrato. Gli articoli si guardano nell''ordine di p_articoli e, per ognuno, i magazzini nell''ordine di p_magazzini; si esce alla prima coppia chiusa, e la primitiva si chiama una volta per coppia. Torna il motivo com''e'', col suo dettaglio (magazzino_id, articolo_id, giorno, inventario_id, contato_al) e i suoi valori; NULL se il giorno e'' aperto per tutti o se un array e'' vuoto. Un argomento NULL dentro le coppie lo rifiuta la primitiva. La chiamano script.fn_check_ddt_merce e fn_check_reso_merce (un magazzino, gli articoli nell''ordine della prima riga) e fn_check_documento_interno_registrabile (uno o due magazzini, gli articoli nell''ordine delle righe). SECURITY INVOKER e STABLE, come la primitiva.';
```

</div>

---
{% include-markdown "signature-core.md" %}
