{% include-markdown "it/dbzero/shop/manual/fn_prezzo.md" %}
# ⚙️ Funzione `fn_prezzo`

```sql
CREATE FUNCTION fn_prezzo(p_articolo_id uuid, p_uom_id bigint, p_billing_account_id bigint, p_utility_id integer, p_emittente_soggetto_ruolo_id bigint, p_emittente_fiscale_id bigint, p_soggetto_id uuid, p_omaggio boolean, p_data date)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_prezzo(p_articolo_id uuid, p_uom_id bigint, p_billing_account_id bigint, p_utility_id integer, p_emittente_soggetto_ruolo_id bigint, p_emittente_fiscale_id bigint, p_soggetto_id uuid, p_omaggio boolean, p_data date)
 RETURNS TABLE(imponibile numeric, aliquota numeric, prezzo_con_iva numeric, ordinabile boolean, omaggio boolean, richiedibile boolean, motivo_key text, iva_id integer, iva_aliquota numeric, origine_prezzo character varying, listino_versione_id bigint, listino_riga_id bigint, resolver_context jsonb, e_kit boolean)
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
#variable_conflict use_column
DECLARE
    v_composito  catalogo.articoli.is_composito%TYPE;
    v_uom_base   catalogo.articoli.uom_id%TYPE;
    v_r          record;
    v_iva        record;
    v_n          integer;
    v_n_senza    integer;
    v_somma      numeric;
BEGIN
    -- Scopo: il prezzo di una unita' dell'articolo per un cliente, con
    --   l'IVA e con cio' che se ne puo' fare. Sempre una riga; non solleva
    --   per un prezzo che manca.
    SELECT a.is_composito, a.uom_id
      INTO v_composito, v_uom_base
      FROM catalogo.articoli a
     WHERE a.id = p_articolo_id;

    e_kit := coalesce(v_composito, false);

    IF v_composito IS NULL THEN
        -- L'articolo non c'e': nessun prezzo, e non si chiede.
        NULL;
    ELSIF NOT v_composito THEN
        -- ── Articolo semplice: il risolutore, dal nucleo che non solleva.
        SELECT * INTO v_r
          FROM vendite.fn_resolve_prezzo_listino_v2_esito(
                   p_articolo_id, p_uom_id, p_data,
                   p_billing_account_id, p_utility_id,
                   p_emittente_soggetto_ruolo_id);
        IF v_r.esito_codice IS NULL THEN
            imponibile          := round(v_r.prezzo_finale, 6);
            origine_prezzo      := v_r.origine;
            listino_versione_id := v_r.listino_versione_id;
            listino_riga_id     := v_r.listino_riga_id;
            resolver_context    := vendite.fn_prezzo_resolver_contesto(to_jsonb(v_r));
        END IF;
    ELSIF p_uom_id = v_uom_base THEN
        -- ── Kit: la somma dei componenti della distinta alla data, come
        --    nasce sull'ordine. Un componente senza prezzo: nessun prezzo.
        SELECT count(*),
               count(*) FILTER (WHERE r.esito_codice IS NOT NULL OR r.prezzo_finale IS NULL),
               sum(round(r.prezzo_finale, 6) * d.coeff_qta)
          INTO v_n, v_n_senza, v_somma
          FROM catalogo.fn_distinta_alla_data(p_articolo_id, p_data) d
          JOIN catalogo.articoli c ON c.id = d.componente_id
         CROSS JOIN LATERAL vendite.fn_resolve_prezzo_listino_v2_esito(
                                d.componente_id, c.uom_id, p_data,
                                p_billing_account_id, p_utility_id,
                                p_emittente_soggetto_ruolo_id,
                                NULL::integer, p_articolo_id) r;
        IF v_n > 0 AND v_n_senza = 0 THEN
            imponibile     := round(v_somma, 6);
            origine_prezzo := 'COMPONENTI';
        END IF;
    END IF;

    -- ── L'IVA della riga, come la risolve l'ordine.
    IF v_composito IS NOT NULL THEN
        SELECT i.iva_id, i.aliquota, i.origine
          INTO v_iva
          FROM vendite.fn_resolve_iva_riga(
                   p_articolo_id, p_data, NULL::numeric,
                   p_billing_account_id, p_utility_id,
                   p_soggetto_id, p_emittente_fiscale_id) i
         LIMIT 1;
        IF FOUND AND v_iva.iva_id IS NOT NULL AND v_iva.origine IS DISTINCT FROM 'ASSENTE' THEN
            iva_id       := v_iva.iva_id;
            aliquota     := v_iva.aliquota;
            iva_aliquota := v_iva.aliquota;
        END IF;
    END IF;

    -- ── Che cosa se ne puo' fare. Vale il primo che si verifica.
    omaggio := false;
    IF v_composito IS NULL THEN
        ordinabile := false; richiedibile := false; motivo_key := 'senza_prezzo';
    ELSIF iva_id IS NULL THEN
        -- Senza un'aliquota la riga d'ordine non si conferma, e una
        -- risposta dell'operatore non la darebbe: non si chiede.
        ordinabile := false; richiedibile := false; motivo_key := 'iva_assente';
    ELSIF imponibile IS NULL THEN
        -- Il prezzo di un kit e' la somma dei componenti: una risposta
        -- sul solo kit non avrebbe dove stare, e non si chiede.
        ordinabile := false; richiedibile := NOT v_composito; motivo_key := 'senza_prezzo';
    ELSIF imponibile = 0 AND NOT coalesce(p_omaggio, false) THEN
        ordinabile := false; richiedibile := false; motivo_key := 'zero_non_omaggio';
    ELSE
        ordinabile := true;  richiedibile := false; motivo_key := NULL;
        omaggio    := (imponibile = 0);
    END IF;

    IF imponibile IS NULL OR iva_id IS NULL THEN
        aliquota       := NULL;
        prezzo_con_iva := NULL;
    ELSE
        prezzo_con_iva := round(imponibile * (1 + aliquota / 100), 2);
    END IF;

    RETURN NEXT;
END;
$function$

COMMENT ON FUNCTION shop.fn_prezzo(p_articolo_id uuid, p_uom_id bigint, p_billing_account_id bigint, p_utility_id integer, p_emittente_soggetto_ruolo_id bigint, p_emittente_fiscale_id bigint, p_soggetto_id uuid, p_omaggio boolean, p_data date)
IS 'La porta del prezzo e dell''IVA del negozio: il prezzo di una unita'' di un articolo per un cliente a una data, uguale in catalogo, scheda, carrello e conferma. Sempre una riga, e non solleva per un prezzo che manca. imponibile: per un articolo semplice il risolutore dei prezzi (vendite.fn_resolve_prezzo_listino_v2_esito, il nucleo che non solleva e non scrive nel log); per un kit, nella sola unita'' base, la somma dei componenti della distinta alla data, ciascuno col prezzo del risolutore nel contesto del padre per il suo coefficiente, cioe'' la regola con cui il prezzo nasce sull''ordine (origine COMPONENTI); vuoto se un componente non ha prezzo. A sei decimali, come la riga d''ordine. aliquota e iva_id: vendite.fn_resolve_iva_riga con l''imponibile vuoto. iva_aliquota porta l''aliquota anche quando il prezzo manca (aliquota in quel caso e'' vuota): serve alla riga del carrello che ha il prezzo dalla risposta dell''operatore. prezzo_con_iva: a due decimali, per mostrarlo. Che cosa se ne puo'' fare, nell''ordine: senza aliquota non e'' ordinabile e non si chiede (motivo_key iva_assente); senza prezzo non e'' ordinabile e si chiede (senza_prezzo), tranne un kit, che non si chiede perche'' il suo prezzo e'' la somma dei componenti; a zero senza il segno omaggio (p_omaggio, dalla scelta di vendita) non e'' ordinabile e non si chiede (zero_non_omaggio); altrimenti e'' ordinabile, e a zero esce omaggio = vero. In piu'', per chi scrive la riga d''ordine: origine_prezzo, listino_versione_id, listino_riga_id, resolver_context, e_kit. Non guarda se l''articolo si vede: lo dice shop.fn_articoli_in_vista. INVOKER: gira dentro le funzioni SECURITY DEFINER del negozio, da proprietario, perche'' il cliente non legge listini ne'' titoli IVA.';
```

</div>

---
{% include-markdown "signature-core.md" %}
