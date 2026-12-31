# ⚙️ Funzione `fn_consegna_abituale_scegli`

```sql
CREATE FUNCTION fn_consegna_abituale_scegli(p_cliente_id bigint, p_origine text, p_indirizzo_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_consegna_abituale_scegli(p_cliente_id bigint, p_origine text, p_indirizzo_id bigint)
 RETURNS TABLE(cliente_id bigint, utility_id integer, utility_descrizione character varying, fornitura_indirizzo text, consegna_origine text, consegna_indirizzo_id bigint, consegna_indirizzo text, consegna_scelta boolean, consegna_modificabile boolean, fatturazione_indirizzo text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
#variable_conflict use_column
DECLARE
    c_chi CONSTANT text := 'shop.fn_consegna_abituale_scegli';
    v_cli record;
BEGIN
    -- Scopo: il cliente sceglie dove farsi consegnare di solito, fra gli
    --   indirizzi ammessi per lui.
    SELECT * INTO v_cli FROM shop.fn_cliente_di_sessione(p_cliente_id, c_chi);

    IF NOT EXISTS (SELECT 1
                     FROM shop.fn_indirizzi_consegna_candidati(
                              v_cli.soggetto_ruolo_id, v_cli.soggetto_id,
                              v_cli.istanza_utility_id) c
                    WHERE c.origine = p_origine
                      AND c.indirizzo_id = p_indirizzo_id) THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', c_chi, 'E_SHOP_INDIRIZZO_NON_AMMESSO',
            jsonb_build_object('campo', 'indirizzo_id',
                               'cliente_id', p_cliente_id,
                               'origine', p_origine,
                               'indirizzo_id', p_indirizzo_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    INSERT INTO shop.consegne_abituali (cliente_id, indirizzo_id, indirizzo_soggetto_id)
    VALUES (v_cli.cliente_id,
            CASE WHEN p_origine = 'RUOLO'    THEN p_indirizzo_id END,
            CASE WHEN p_origine = 'SOGGETTO' THEN p_indirizzo_id END)
    ON CONFLICT ON CONSTRAINT uq_consegne_abituali_cliente DO UPDATE
       SET indirizzo_id          = EXCLUDED.indirizzo_id,
           indirizzo_soggetto_id = EXCLUDED.indirizzo_soggetto_id;

    RETURN QUERY
    SELECT f.cliente_id, f.utility_id, f.utility_descrizione, f.fornitura_indirizzo,
           f.consegna_origine, f.consegna_indirizzo_id, f.consegna_indirizzo,
           f.consegna_scelta, f.consegna_modificabile, f.fatturazione_indirizzo
      FROM shop.fn_forniture_del_cliente(c_chi, v_cli.cliente_id) f;
END;
$function$

COMMENT ON FUNCTION shop.fn_consegna_abituale_scegli(p_cliente_id bigint, p_origine text, p_indirizzo_id bigint)
IS 'Verbo dell''area clienti: il cliente sceglie la consegna abituale di una sua fornitura. La chiave e'' la coppia p_origine (RUOLO o SOGGETTO) e p_indirizzo_id, come la rende shop.fn_indirizzi_consegna. Scrive un riferimento all''indirizzo (shop.consegne_abituali), non un indirizzo: l''anagrafica non cambia, e gli ordini scritti da un operatore continuano a risolvere la consegna da li''. Vale dal prossimo carrello: quello gia'' aperto tiene la sua consegna. Rende la fornitura riletta, nella forma di shop.fn_forniture. Errori: E_CLIENTE_NON_TROVATO; E_SHOP_NEGOZIO_CHIUSO (la consegna abituale vale per i soli ordini del negozio, e a negozio chiuso non si cambia); E_SHOP_INDIRIZZO_NON_AMMESSO (non e'' fra gli indirizzi di shop.fn_indirizzi_consegna_candidati: di un altro, inesistente, o chiave vuota). SECURITY DEFINER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
