# ⚙️ Funzione `fn_carrello_componi`

```sql
CREATE FUNCTION fn_carrello_componi(p_cliente_id bigint, p_chi text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_carrello_componi(p_cliente_id bigint, p_chi text)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_cli       record;
    v_k         record;
    v_c_e       boolean;
    v_oggi      date := script.fn_data_operativa();
    v_righe     jsonb := jsonb_build_array();
    v_stati     text[];
    v_riepilogo jsonb := jsonb_build_array();
    v_imponibile numeric := 0;
    v_iva        numeric := 0;
    v_consegna  jsonb;
    v_motivi    jsonb;
BEGIN
    -- Scopo: il carrello aperto del cliente nella forma che esce dalle
    --   letture e dai verbi. Senza carrello: la stessa forma, vuota.
    SELECT * INTO v_cli FROM shop.fn_cliente_di_sessione(p_cliente_id, p_chi);

    SELECT k.id, k.versione, k.consegna_indirizzo_id, k.consegna_indirizzo_soggetto_id
      INTO v_k
      FROM shop.carrelli k
     WHERE k.cliente_id = v_cli.cliente_id
       AND k.stato = 'APERTO';
    v_c_e := FOUND;

    IF v_c_e THEN
        WITH righe AS MATERIALIZED (
            SELECT *
              FROM shop.fn_carrello_righe_calcolate(
                       v_k.id, v_cli.billing_account_id, v_cli.utility_id,
                       v_cli.emittente_soggetto_ruolo_id, v_cli.emittente_fiscale_id,
                       v_cli.soggetto_id, v_oggi)
        ), riepilogo AS (
            -- Come il riepilogo dell'ordine: per aliquota, l'imponibile
            -- arrotondato sulla somma e l'imposta sull'imponibile.
            SELECT x.aliquota, x.imponibile,
                   round(x.imponibile * coalesce(x.aliquota, 0) / 100, 2) AS imposta
              FROM (SELECT r.iva_id, r.aliquota, round(sum(r.importo_pieno), 2) AS imponibile
                      FROM righe r
                     WHERE r.stato IN ('PRONTA', 'RISPOSTA')
                     GROUP BY r.iva_id, r.aliquota) x
        )
        SELECT coalesce((SELECT jsonb_agg(jsonb_build_object(
                                    'riga_id',              r.riga_id,
                                    'articolo_id',          r.articolo_id,
                                    'codice',               a.codice,
                                    'descrizione',          a.descrizione,
                                    'immagine_id',          (SELECT i.id
                                                               FROM catalogo.articoli_immagini i
                                                              WHERE i.articolo_id = a.id AND i.principale),
                                    'quantita',             r.quantita,
                                    'uom_id',               r.uom_id,
                                    'uom_codice',           um.codice,
                                    'passo',                (SELECT u.passo
                                                               FROM shop.fn_unita_vendita(r.articolo_id, v_oggi) u
                                                              WHERE u.uom_id = r.uom_id),
                                    'stato',                r.stato,
                                    'motivo_key',           r.motivo_key,
                                    'imponibile',           r.imponibile,
                                    'aliquota',             r.aliquota,
                                    'prezzo_con_iva',       r.prezzo_con_iva,
                                    'ordinabile',           r.ordinabile,
                                    'omaggio',              r.omaggio,
                                    'richiedibile',         r.richiedibile,
                                    'importo',              round(r.importo_pieno, 2),
                                    -- Come il riepilogo: l'imposta sull'importo arrotondato.
                                    'importo_con_iva',      round(r.importo_pieno, 2)
                                                            + round(round(r.importo_pieno, 2) * r.aliquota / 100, 2),
                                    'modificabile',         r.modificabile,
                                    'e_kit',                r.e_kit,
                                    'prezzo_chiesto_at',    r.prezzo_chiesto_at,
                                    'risposta_valida_fino', r.risposta_valida_fino,
                                    'rifiuto_motivo',       r.rifiuto_motivo)
                                ORDER BY r.riga_id)
                           FROM righe r
                           JOIN catalogo.articoli a      ON a.id  = r.articolo_id
                           JOIN catalogo.unita_misura um ON um.id = r.uom_id),
                        jsonb_build_array()),
               (SELECT array_agg(r.stato) FROM righe r),
               coalesce((SELECT jsonb_agg(jsonb_build_object(
                                    'aliquota',   q.aliquota,
                                    'imponibile', q.imponibile,
                                    'imposta',    q.imposta)
                                ORDER BY q.aliquota)
                           FROM riepilogo q),
                        jsonb_build_array()),
               coalesce((SELECT sum(q.imponibile) FROM riepilogo q), 0),
               coalesce((SELECT sum(q.imposta)    FROM riepilogo q), 0)
          INTO v_righe, v_stati, v_riepilogo, v_imponibile, v_iva;

        -- La consegna scelta, se e' ancora fra gli indirizzi ammessi.
        SELECT jsonb_build_object(
                   'origine',      c.origine,
                   'indirizzo_id', c.indirizzo_id,
                   'indirizzo',    c.indirizzo)
          INTO v_consegna
          FROM shop.fn_indirizzi_consegna_candidati(
                   v_cli.soggetto_ruolo_id, v_cli.soggetto_id, v_cli.istanza_utility_id) c
         WHERE (c.origine = 'RUOLO'    AND c.indirizzo_id = v_k.consegna_indirizzo_id)
            OR (c.origine = 'SOGGETTO' AND c.indirizzo_id = v_k.consegna_indirizzo_soggetto_id);
    END IF;

    SELECT coalesce(jsonb_agg(jsonb_build_object(
                        'codice',     m.codice,
                        'motivo_key', m.motivo_key,
                        'righe',      m.righe)
                    ORDER BY m.posizione),
                    jsonb_build_array())
      INTO v_motivi
      FROM shop.fn_check_carrello_confermabile(v_stati, v_consegna IS NOT NULL) m;

    RETURN jsonb_build_object(
        'carrello_id',    CASE WHEN v_c_e THEN v_k.id END,
        'versione',       CASE WHEN v_c_e THEN v_k.versione END,
        'consegna',       v_consegna,
        'righe',          v_righe,
        'riepilogo_iva',  v_riepilogo,
        'imponibile_tot', v_imponibile,
        'iva_tot',        v_iva,
        'totale_con_iva', v_imponibile + v_iva,
        'confermabile',   jsonb_array_length(v_motivi) = 0,
        'motivi',         v_motivi);
END;
$function$

COMMENT ON FUNCTION shop.fn_carrello_componi(p_cliente_id bigint, p_chi text)
IS 'Il carrello aperto di un cliente nella forma che esce da shop.fn_carrello e dai verbi del carrello, in jsonb. carrello_id e versione (vuoti se il carrello non c''e''); consegna (origine, indirizzo_id, indirizzo: vuota se non scelta o se l''indirizzo scelto non e'' piu'' fra quelli ammessi); righe (da shop.fn_carrello_righe_calcolate: riga_id, articolo_id, codice, descrizione, immagine_id, quantita, uom_id, uom_codice, passo della quantita'' (shop.fn_unita_vendita; vuoto se non ne ha uno), stato, motivo_key, i sette campi del prezzo, importo senza IVA a due decimali, importo_con_iva a due decimali (vuoto senza prezzo o senza aliquota; la somma delle righe puo'' differire di qualche centesimo da totale_con_iva, che arrotonda per aliquota), modificabile, e_kit, prezzo_chiesto_at, risposta_valida_fino, rifiuto_motivo); riepilogo_iva (aliquota, imponibile, imposta), imponibile_tot, iva_tot, totale_con_iva, sulle sole righe PRONTA e RISPOSTA e con gli arrotondamenti del riepilogo dell''ordine (per aliquota: l''imponibile arrotondato sulla somma, l''imposta sull''imponibile); confermabile; motivi (codice, motivo_key, righe: shop.fn_check_carrello_confermabile). Senza carrello rende la stessa forma, vuota. p_chi e'' il nome di chi chiama, per i messaggi. Parte da shop.fn_cliente_di_sessione: E_CLIENTE_NON_TROVATO, E_SHOP_NEGOZIO_CHIUSO. INVOKER: gira dentro le funzioni SECURITY DEFINER del negozio.';
```

</div>

---
{% include-markdown "signature-core.md" %}
