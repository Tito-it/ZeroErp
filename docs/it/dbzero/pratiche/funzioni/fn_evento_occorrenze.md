{% include-markdown "it/dbzero/pratiche/manual/fn_evento_occorrenze.md" %}
# ⚙️ Funzione `fn_evento_occorrenze`

```sql
CREATE FUNCTION fn_evento_occorrenze(p_primo_giorno date, p_ripeti_unita text, p_ripeti_ogni integer, p_ripeti_giorni integer[], p_ripeti_fino_al date, p_dal date, p_al date)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pratiche.fn_evento_occorrenze(p_primo_giorno date, p_ripeti_unita text, p_ripeti_ogni integer, p_ripeti_giorni integer[], p_ripeti_fino_al date, p_dal date, p_al date)
 RETURNS TABLE(giorno date)
 LANGUAGE plpgsql
 IMMUTABLE ROWS 10
AS $function$
DECLARE
    v_dal  date := greatest(p_dal, p_primo_giorno);      -- il periodo utile: nessuna colonna
    v_al   date := least(p_al, p_ripeti_fino_al);        -- idem
    v_base date;                                         -- lunedi' o primo del mese di partenza
    v_mesi integer;                                      -- il passo in mesi
    v_da_mese integer;                                   -- mesi fra la partenza e il periodo
    v_a_mese  integer;
BEGIN
    -- Scopo: i giorni in cui comincia un'occorrenza, fra p_dal e p_al compresi.
    IF p_ripeti_unita IS NULL THEN
        IF p_primo_giorno BETWEEN p_dal AND p_al THEN
            RETURN QUERY SELECT p_primo_giorno;
        END IF;
        RETURN;
    END IF;
    IF v_al < v_dal THEN
        RETURN;
    END IF;

    IF p_ripeti_unita = 'GIORNO' THEN
        RETURN QUERY
        SELECT p_primo_giorno + k * p_ripeti_ogni
          FROM generate_series((v_dal - p_primo_giorno + p_ripeti_ogni - 1) / p_ripeti_ogni,
                               (v_al - p_primo_giorno) / p_ripeti_ogni) k;

    ELSIF p_ripeti_unita = 'SETTIMANA' THEN
        -- Le settimane si contano dal lunedi' di quella di partenza.
        v_base := p_primo_giorno - (extract(isodow FROM p_primo_giorno)::integer - 1);
        RETURN QUERY
        SELECT o.g
          FROM generate_series((v_dal - v_base) / (7 * p_ripeti_ogni),
                               (v_al - v_base) / (7 * p_ripeti_ogni)) k
         CROSS JOIN LATERAL (SELECT DISTINCT v_base + k * 7 * p_ripeti_ogni + d - 1 AS g
                               FROM unnest(p_ripeti_giorni) d) o
         WHERE o.g BETWEEN v_dal AND v_al
         ORDER BY o.g;

    ELSE
        v_mesi := p_ripeti_ogni * CASE p_ripeti_unita WHEN 'ANNO' THEN 12 ELSE 1 END;
        v_base := script.fn_mese_di(p_primo_giorno);
        v_da_mese := (extract(year FROM v_dal)::integer - extract(year FROM v_base)::integer) * 12
                     + extract(month FROM v_dal)::integer - extract(month FROM v_base)::integer;
        v_a_mese  := (extract(year FROM v_al)::integer - extract(year FROM v_base)::integer) * 12
                     + extract(month FROM v_al)::integer - extract(month FROM v_base)::integer;
        RETURN QUERY
        SELECT m.primo + (p_primo_giorno - v_base)
          FROM generate_series(v_da_mese / v_mesi, v_a_mese / v_mesi) k
         CROSS JOIN LATERAL (SELECT script.fn_mesi_dopo(v_base, k * v_mesi) AS primo) m
         WHERE m.primo + (p_primo_giorno - v_base) BETWEEN v_dal AND v_al
           -- Il mese che non ha quel giorno si salta.
           AND extract(month FROM m.primo + (p_primo_giorno - v_base)) = extract(month FROM m.primo)
         ORDER BY 1;
    END IF;
END;
$function$

COMMENT ON FUNCTION pratiche.fn_evento_occorrenze(p_primo_giorno date, p_ripeti_unita text, p_ripeti_ogni integer, p_ripeti_giorni integer[], p_ripeti_fino_al date, p_dal date, p_al date)
IS 'I giorni in cui comincia un evento dell''agenda, dentro un periodo (p_dal, p_al compresi), in ordine. Senza ripetizione: il primo giorno, se ci cade. GIORNO, SETTIMANA, MESE, ANNO: ogni p_ripeti_ogni unita'' dal primo giorno, fino a p_ripeti_fino_al compreso, o senza fine. SETTIMANA: nei giorni p_ripeti_giorni (1 lunedi'' ... 7 domenica) delle settimane contate dal lunedi'' di quella di partenza, mai prima del primo giorno. MESE e ANNO: nello stesso giorno del mese; un mese che non ce l''ha (il 31, il 29 febbraio) si salta, come in iCalendar. Non toglie le date saltate: lo fa chi la chiama. Percorre solo il periodo chiesto. Pura: IMMUTABLE, non legge tabelle. La regola ha questa sola sede.';
```

</div>

---
{% include-markdown "signature-core.md" %}
