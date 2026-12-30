# ⚙️ Funzione `fn_articolo`

```sql
CREATE FUNCTION fn_articolo(p_cliente_id bigint, p_articolo_id uuid)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_articolo(p_cliente_id bigint, p_articolo_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_cli   record;
    v_vista record;
    v_oggi  date := script.fn_data_operativa();
    v_out   jsonb;
BEGIN
    -- Scopo: la scheda di un articolo che il cliente vede.
    SELECT * INTO v_cli FROM shop.fn_cliente_di_sessione(p_cliente_id, 'shop.fn_articolo');

    SELECT * INTO v_vista
      FROM shop.fn_articoli_in_vista(
               v_cli.emittente_soggetto_ruolo_id, v_cli.utility_id, p_articolo_id);
    IF NOT FOUND OR p_articolo_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', 'shop.fn_articolo', 'E_SHOP_ARTICOLO_NON_TROVATO',
            jsonb_build_object('campo', 'articolo_id',
                               'cliente_id', p_cliente_id,
                               'articolo_id', p_articolo_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    SELECT jsonb_build_object(
               'articolo_id', a.id,
               'codice',      a.codice,
               'descrizione', a.descrizione,
               'testi',       coalesce((SELECT jsonb_agg(d.descrizione ORDER BY d.ordine, d.id)
                                          FROM vendite.articoli_descrizioni_aggiuntive d
                                         WHERE d.articolo_id = a.id AND d.attivo),
                                       jsonb_build_array()),
               'immagini',    coalesce((SELECT jsonb_agg(jsonb_build_object(
                                                   'immagine_id', i.id,
                                                   'ordine',      i.ordine,
                                                   'principale',  i.principale)
                                               ORDER BY i.ordine, i.id)
                                          FROM catalogo.articoli_immagini i
                                         WHERE i.articolo_id = a.id),
                                       jsonb_build_array()),
               'categorie',   coalesce((SELECT jsonb_agg(jsonb_build_object(
                                                   'categoria_id', c.id,
                                                   'codice',       c.codice,
                                                   'descrizione',  c.descrizione)
                                               ORDER BY c.ordine, c.descrizione, c.id)
                                          FROM shop.articoli_vendibili_categorie avc
                                          JOIN shop.categorie c ON c.id = avc.categoria_id AND c.attivo
                                         WHERE avc.articolo_vendibile_id = v_vista.articolo_vendibile_id),
                                       jsonb_build_array()),
               'unita',       coalesce((SELECT jsonb_agg(jsonb_build_object(
                                                   'uom_id',         u.uom_id,
                                                   'uom_codice',     u.uom_codice,
                                                   'fattore',        u.fattore,
                                                   'passo',          u.passo,
                                                   'decimali',       u.decimali,
                                                   'solo_interi',    u.solo_interi,
                                                   'predefinita',    u.predefinita,
                                                   'imponibile',     p.imponibile,
                                                   'aliquota',       p.aliquota,
                                                   'prezzo_con_iva', p.prezzo_con_iva,
                                                   'ordinabile',     p.ordinabile,
                                                   'omaggio',        p.omaggio,
                                                   'richiedibile',   p.richiedibile,
                                                   'motivo_key',     p.motivo_key)
                                               ORDER BY u.predefinita DESC, u.uom_codice, u.uom_id)
                                          FROM shop.fn_unita_vendita(a.id, v_oggi) u
                                         CROSS JOIN LATERAL shop.fn_prezzo(
                                                    a.id, u.uom_id,
                                                    v_cli.billing_account_id, v_cli.utility_id,
                                                    v_cli.emittente_soggetto_ruolo_id,
                                                    v_cli.emittente_fiscale_id,
                                                    v_cli.soggetto_id, v_vista.omaggio, v_oggi) p),
                                       jsonb_build_array()),
               'e_kit',       a.is_composito,
               'componenti',  CASE WHEN a.is_composito THEN
                                  coalesce((SELECT jsonb_agg(jsonb_build_object(
                                                       'codice',      ca.codice,
                                                       'descrizione', ca.descrizione,
                                                       'quantita',    d.coeff_qta,
                                                       'uom_codice',  cu.codice)
                                                   ORDER BY ca.codice, ca.id)
                                              FROM catalogo.fn_distinta_alla_data(a.id, v_oggi) d
                                              JOIN catalogo.articoli ca     ON ca.id = d.componente_id
                                              JOIN catalogo.unita_misura cu ON cu.id = ca.uom_id),
                                           jsonb_build_array())
                              ELSE jsonb_build_array() END)
      INTO v_out
      FROM catalogo.articoli a
     WHERE a.id = p_articolo_id;

    RETURN v_out;
END;
$function$

COMMENT ON FUNCTION shop.fn_articolo(p_cliente_id bigint, p_articolo_id uuid)
IS 'Lettura del negozio dell''area clienti: la scheda di un articolo che il cliente vede, in jsonb. articolo_id, codice, descrizione; testi (le descrizioni aggiuntive accese, in ordine); immagini (immagine_id, ordine, principale: il file lo serve il backend); categorie (accese); unita (per ogni unita'' di shop.fn_unita_vendita: uom_id, uom_codice, fattore, passo, decimali, solo_interi, predefinita, e i sette campi del prezzo di shop.fn_prezzo); e_kit; componenti (per un kit: codice, descrizione, quantita'' per un kit, unita'', dalla distinta alla data operativa; il cliente non li sceglie). Un articolo che non si vede (shop.fn_articoli_in_vista), o che non esiste: E_SHOP_ARTICOLO_NON_TROVATO, uguale nei due casi. Parte da shop.fn_cliente_di_sessione: E_CLIENTE_NON_TROVATO, E_SHOP_NEGOZIO_CHIUSO. SECURITY DEFINER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
