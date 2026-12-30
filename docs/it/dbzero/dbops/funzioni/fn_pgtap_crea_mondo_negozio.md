# ⚙️ Funzione `fn_pgtap_crea_mondo_negozio`

```sql
CREATE FUNCTION fn_pgtap_crea_mondo_negozio(p_etichetta text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.fn_pgtap_crea_mondo_negozio(p_etichetta text DEFAULT 'negozio'::text)
 RETURNS TABLE(emittente_fiscale_id bigint, emittente_codice character varying, emittente_soggetto_ruolo_id bigint, operatore_auth_user_id integer, cliente_id bigint, billing_account_id bigint, cliente_soggetto_ruolo_id bigint, cliente_soggetto_id uuid, utility_id integer, listino_id bigint, listino_versione_id bigint, articolo_s_id uuid, articolo_z_id uuid, articolo_f_id uuid, articolo_k_id uuid, articolo_t_id uuid, cliente_auth_user_id integer, cliente_identita_id bigint)
 LANGUAGE plpgsql
AS $function$
-- Scopo: dare a una fixture pgTAP un negozio dell'area clienti gia' aperto, da
--   un'azienda nuova fino alla veste del cliente:
--     - un'azienda col suo operatore (una persona), col livello di scrittura
--       sull'area shop, cioe' quello che i verbi del negozio chiedono, e
--       sulle vendite, per gli ordini e le bolle;
--     - un cliente in fornitura, con l'utility dell'azienda aperta al negozio;
--     - un listino attivo dell'utility, legato alla categoria del cliente con
--       uno sconto del 5 per cento;
--     - cinque articoli con l'IVA, tutti in vendita per l'azienda:
--       S a listino a 100; T a 100 come S (il gemello: stesso prezzo);
--       Z a listino a zero; F fuori dal listino;
--       K kit di due S, coi componenti a 15 l'uno;
--     - una veste CLIENTE accesa sul ruolo del cliente, col suo utente.
--   Lascia la sessione nel contesto dell'OPERATORE: il test passa alla veste
--   con le tre variabili di sessione (app.ruolo_applicativo,
--   app.current_user_id, app.current_identita_id).
-- Uso: CREATE TEMP TABLE t_mondo AS SELECT * FROM dbops.fn_pgtap_crea_mondo_negozio();
DECLARE
    v_ef      record;   -- dbops.fn_pgtap_crea_emittente_operatore
    v_cli     record;   -- dbops.fn_pgtap_crea_cliente
    v_lis     record;   -- dbops.fn_pgtap_crea_listino
    v_s       catalogo.articoli.id%TYPE;
    v_z       catalogo.articoli.id%TYPE;
    v_f       catalogo.articoli.id%TYPE;
    v_k       catalogo.articoli.id%TYPE;
    v_t       catalogo.articoli.id%TYPE;
    v_oggi    date := script.fn_data_operativa();
    v_sigla   text := upper(substring(md5(clock_timestamp()::text || random()::text) FROM 1 FOR 6));
    v_utente  anagrafiche.identita_digitali.auth_user_id%TYPE;
    v_veste   anagrafiche.identita_digitali.id%TYPE;
BEGIN
    SELECT * INTO v_ef FROM dbops.fn_pgtap_crea_emittente_operatore(p_persona => true);
    PERFORM script.fn_pgtap_set_contesto_operatore(v_ef.auth_user_id);
    PERFORM dbops.fn_pgtap_concedi_livello_area(v_ef.auth_user_id, 'vendite', 'TUTTO'::config.livello_accesso);
    PERFORM dbops.fn_pgtap_concedi_livello_area(v_ef.auth_user_id, 'shop', 'TUTTO'::config.livello_accesso);

    SELECT * INTO v_cli FROM dbops.fn_pgtap_crea_cliente(p_etichetta, NULL, v_ef.soggetto_ruolo_id);
    SELECT * INTO v_lis FROM dbops.fn_pgtap_crea_listino(v_cli.utility_id, p_etichetta, v_oggi, NULL, true);

    v_s := dbops.fn_pgtap_crea_articolo(('PGTAP_NEG_S_' || v_sigla)::varchar);
    v_z := dbops.fn_pgtap_crea_articolo(('PGTAP_NEG_Z_' || v_sigla)::varchar);
    v_f := dbops.fn_pgtap_crea_articolo(('PGTAP_NEG_F_' || v_sigla)::varchar);
    v_k := dbops.fn_pgtap_crea_articolo(('PGTAP_NEG_K_' || v_sigla)::varchar, p_is_composito => true);
    v_t := dbops.fn_pgtap_crea_articolo(('PGTAP_NEG_T_' || v_sigla)::varchar);

    UPDATE catalogo.articoli a
       SET iva_id = (SELECT i.id FROM config.iva i WHERE i.aliquota_iva > 0 ORDER BY i.id LIMIT 1)
     WHERE a.id IN (v_s, v_z, v_f, v_k, v_t);

    INSERT INTO catalogo.articoli_componenti
           (prodotto_id, componente_id, coeff_qta, obbligatorio, esposizione_in_fattura, valido_dal, attivo)
    VALUES (v_k, v_s, 2, true, 'NASCOSTO', v_oggi - 10, true);

    PERFORM dbops.fn_pgtap_listino_aggiungi_articoli(v_lis.listino_versione_id, ARRAY[v_s, v_t], 100);
    PERFORM dbops.fn_pgtap_listino_aggiungi_articoli(v_lis.listino_versione_id, ARRAY[v_z], 0);
    INSERT INTO vendite.listini_righe_componenti
           (listino_versione_id, articolo_componente_id, articolo_padre_id, articolo_figlio_id, prezzo, valido_dal)
    SELECT v_lis.listino_versione_id, ac.id, ac.prodotto_id, ac.componente_id, 15, v_oggi
      FROM catalogo.articoli_componenti ac
     WHERE ac.prodotto_id = v_k;
    PERFORM dbops.fn_pgtap_porta_a_stato('vendite.listini_versioni'::regclass, v_lis.listino_versione_id, 'ATTIVA');

    INSERT INTO anagrafiche.categorie_clienti_listini
           (categoria_cliente_id, utility_id, emittente_soggetto_ruolo_id, listino_id,
            tipo_variazione, valore_variazione, valido_dal)
    SELECT ba.categoria_cliente_id, v_cli.utility_id, v_ef.soggetto_ruolo_id, v_lis.listino_id,
           'PERCENTUALE', -5, v_oggi
      FROM anagrafiche.billing_account ba
     WHERE ba.id = v_cli.billing_account_id;

    UPDATE anagrafiche.emittenti_fiscali_utilities efu
       SET aperta_negozio = true
     WHERE efu.emittente_soggetto_ruolo_id = v_ef.soggetto_ruolo_id
       AND efu.utility_id = v_cli.utility_id;
    IF NOT FOUND THEN
        INSERT INTO anagrafiche.emittenti_fiscali_utilities (emittente_soggetto_ruolo_id, utility_id, aperta_negozio)
        VALUES (v_ef.soggetto_ruolo_id, v_cli.utility_id, true);
    END IF;

    PERFORM shop.fn_vendibile_scrivi(a.id, v_ef.soggetto_ruolo_id, true)
       FROM unnest(ARRAY[v_s, v_z, v_f, v_k, v_t]) AS a(id);

    SELECT u.auth_user_id, u.identita_id
      INTO v_utente, v_veste
      FROM dbops.fn_pgtap_crea_veste_cliente_con_utente(v_cli.soggetto_ruolo_id) u;

    RETURN QUERY
    SELECT v_ef.emittente_fiscale_id, v_ef.emittente_codice, v_ef.soggetto_ruolo_id, v_ef.auth_user_id,
           v_cli.cliente_id, v_cli.billing_account_id, v_cli.soggetto_ruolo_id, v_cli.soggetto_id,
           v_cli.utility_id, v_lis.listino_id, v_lis.listino_versione_id,
           v_s, v_z, v_f, v_k, v_t, v_utente, v_veste;
END;
$function$

COMMENT ON FUNCTION dbops.fn_pgtap_crea_mondo_negozio(p_etichetta text)
IS 'Fixture pgTAP: un negozio dell''area clienti gia'' aperto. Compone i builder che ci sono (dbops.fn_pgtap_crea_emittente_operatore con una persona, fn_pgtap_crea_cliente, fn_pgtap_crea_listino, fn_pgtap_crea_articolo, fn_pgtap_crea_veste_cliente_con_utente) e aggiunge quello che e'' del negozio: l''utility dell''azienda aperta al negozio, il listino legato alla categoria del cliente con uno sconto del 5 per cento, cinque articoli con l''IVA messi in vendita dal verbo shop.fn_vendibile_scrivi (S a 100, T a 100 come S, Z a zero, F fuori dal listino, K kit di due S coi componenti a 15), una veste CLIENTE accesa col suo utente. L''operatore riceve il livello TUTTO sull''area shop, quello che i verbi del negozio chiedono, e sull''area vendite, per gli ordini e le bolle. Rende gli id di tutto, e lascia la sessione nel contesto dell''operatore: alla veste il test passa con le variabili di sessione app.ruolo_applicativo, app.current_user_id e app.current_identita_id. Uso: CREATE TEMP TABLE t_mondo AS SELECT * FROM dbops.fn_pgtap_crea_mondo_negozio();';
```

</div>

---
{% include-markdown "signature-core.md" %}
