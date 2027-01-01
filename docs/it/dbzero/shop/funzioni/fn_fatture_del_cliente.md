# ⚙️ Funzione `fn_fatture_del_cliente`

```sql
CREATE FUNCTION fn_fatture_del_cliente(p_chi text, p_fattura_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_fatture_del_cliente(p_chi text, p_fattura_id bigint DEFAULT NULL::bigint)
 RETURNS TABLE(fattura_id bigint, numero character varying, data date, natura character varying, natura_descrizione character varying, cliente_id bigint, utility_descrizione character varying, valuta_codice character varying, valuta_simbolo character varying, totale numeric, residuo numeric, scaduto numeric, scadenza date, stato_pagamento text, modalita_pagamento character varying, anno smallint, serie character varying, progressivo bigint)
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
#variable_conflict use_column
DECLARE
    v_identita  anagrafiche.identita_digitali.id%TYPE := script.fn_identita_di_sessione(p_chi);
    v_perimetro bigint[];
    v_ids       bigint[];
BEGIN
    -- Scopo: le fatture che la veste CLIENTE della sessione legge (tutte, o
    --   la sola p_fattura_id): dei conti del suo perimetro, e inviate. Coi
    --   saldi dalla base unica. Senza una veste CLIENTE: zero righe.
    IF v_identita IS NULL
       OR script.fn_ruolo_applicativo_di_sessione(p_chi) IS DISTINCT FROM 'CLIENTE'::config.ruolo_applicativo THEN
        RETURN;
    END IF;
    v_perimetro := script.fn_get_identita_ba_perimetro(v_identita);

    v_ids := ARRAY(
        SELECT f.id
          FROM vendite.fatture f
         WHERE script.fn_scope_ba_perimetro(v_perimetro, f.billing_account_id)
           AND script.fn_scope_fattura_letta_dal_cliente(f.id)
           AND (p_fattura_id IS NULL OR f.id = p_fattura_id));

    RETURN QUERY
    SELECT f.id,
           vendite.fn_numero_documento_fattura(f.numero, f.serie),
           f.data,
           n.codice_interno, n.descrizione,
           c.id, u.descrizione,
           v.codice, v.simbolo,
           round(COALESCE(f.totale_a_pagare, 0), 2),
           x.residuo,
           y.scaduto,
           r.scadenza,
           shop.fn_stato_pagamento(x.residuo, y.scaduto),
           mp.descrizione,
           f.anno, f.serie, f.numero
      FROM vendite.fatture f
      JOIN pagamenti.fn_get_saldi_fatture(v_ids) q ON q.fattura_id = f.id
      JOIN config.nature_doc_fiscale n ON n.id = f.natura_doc_id
      JOIN config.valute v             ON v.id = f.valuta_id
      LEFT JOIN config.utilities u          ON u.id  = f.utility_id
      LEFT JOIN config.modalita_pagamento mp ON mp.id = f.modalita_pagamento_id
      LEFT JOIN anagrafiche.clienti c  ON c.billing_account_id = f.billing_account_id
      -- La scadenza della fattura: la prossima rata con un importo da
      -- pagare; se non ce n'e', l'ultima. Senza rate: vuota.
      LEFT JOIN (SELECT t.fattura_id,
                        sum(t.scaduto) AS scaduto,
                        COALESCE(min(t.data_scadenza) FILTER (WHERE t.residuo > 0),
                                 max(t.data_scadenza)) AS scadenza
                   FROM shop.fn_fatture_rate(v_ids) t
                  GROUP BY t.fattura_id) r ON r.fattura_id = f.id
     CROSS JOIN LATERAL (SELECT round(q.saldo, 2) AS residuo) x
     -- Lo scaduto e' una parte di cio' che resta da pagare: non lo supera.
     CROSS JOIN LATERAL (SELECT round(LEAST(COALESCE(r.scaduto, 0), GREATEST(x.residuo, 0)), 2) AS scaduto) y
     WHERE f.id = ANY (v_ids);
END;
$function$

COMMENT ON FUNCTION shop.fn_fatture_del_cliente(p_chi text, p_fattura_id bigint)
IS 'Le fatture che la veste CLIENTE della sessione legge, tutte o la sola p_fattura_id: quelle dei conti del suo perimetro (script.fn_get_identita_ba_perimetro) che il cliente legge (script.fn_scope_fattura_letta_dal_cliente, la fattura inviata). Note di credito e di debito comprese. Una riga per fattura: fattura_id, numero (gia'' composto con la serie, vendite.fn_numero_documento_fattura), data, natura e natura_descrizione (FATTURA, NOTA_CREDITO, NOTA_DEBITO), cliente_id e utility_descrizione (la fornitura; vuoti se il conto non ha un cliente o la fattura non ha un''utility), valuta_codice e valuta_simbolo, totale (il totale da pagare, negativo per una nota di credito), residuo (dalla base unica dei saldi, pagamenti.fn_get_saldi_fatture; negativo: a credito), scaduto (la parte del residuo da pagare con la scadenza passata, da shop.fn_fatture_rate; mai piu'' del residuo), scadenza (la prossima rata con un importo da pagare, o l''ultima se non ce n''e''; vuota senza rate), stato_pagamento (shop.fn_stato_pagamento), modalita_pagamento (la descrizione del catalogo, vuota se la fattura non la porta), e anno, serie, progressivo per l''ordinamento. Importi a due decimali. Non rende l''importo «in lavorazione». Senza una veste CLIENTE: zero righe. p_chi e'' il nome di chi chiama, per i messaggi. INVOKER: gira dentro le funzioni SECURITY DEFINER dell''area clienti.';
```

</div>

---
{% include-markdown "signature-core.md" %}
