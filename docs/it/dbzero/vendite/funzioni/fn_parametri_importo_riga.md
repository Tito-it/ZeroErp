{% include-markdown "it/dbzero/vendite/manual/fn_parametri_importo_riga.md" %}
# ⚙️ Funzione `fn_parametri_importo_riga`

```sql
CREATE FUNCTION fn_parametri_importo_riga(p_articolo_id uuid, p_emittente_soggetto_ruolo_id bigint, p_utility_id integer)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_parametri_importo_riga(p_articolo_id uuid, p_emittente_soggetto_ruolo_id bigint, p_utility_id integer)
 RETURNS TABLE(arrotondamento_importi_dec smallint, metodo_arrotondamento_importi character varying)
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 SELECT COALESCE(r.arrotondamento_importi_dec,
         CASE
             WHEN (fn_parametri_importo_riga.p_emittente_soggetto_ruolo_id IS NOT NULL) THEN ( SELECT u.arrotondamento_importi_dec
                FROM anagrafiche.fn_parametri_importo_utility(fn_parametri_importo_riga.p_emittente_soggetto_ruolo_id, fn_parametri_importo_riga.p_utility_id) u(arrotondamento_importi_dec, metodo_arrotondamento_importi, minimo_soglia_min, minimo_soglia_max, personalizzata))
             ELSE NULL::smallint
         END) AS "coalesce",
     COALESCE(r.metodo_arrotondamento_importi,
         CASE
             WHEN (fn_parametri_importo_riga.p_emittente_soggetto_ruolo_id IS NOT NULL) THEN ( SELECT u.metodo_arrotondamento_importi
                FROM anagrafiche.fn_parametri_importo_utility(fn_parametri_importo_riga.p_emittente_soggetto_ruolo_id, fn_parametri_importo_riga.p_utility_id) u(arrotondamento_importi_dec, metodo_arrotondamento_importi, minimo_soglia_min, minimo_soglia_max, personalizzata))
             ELSE NULL::character varying
         END) AS "coalesce"
    FROM (( SELECT 1 AS "?column?") base
      LEFT JOIN vendite.articolo_regole_fatturazione r ON ((r.articolo_id = fn_parametri_importo_riga.p_articolo_id)));
END

COMMENT ON FUNCTION vendite.fn_parametri_importo_riga(p_articolo_id uuid, p_emittente_soggetto_ruolo_id bigint, p_utility_id integer)
IS 'Decimali e metodo con cui si arrotonda l''importo di una riga di fattura: la regola dell''articolo (vendite.articolo_regole_fatturazione) se c''e'', altrimenti i parametri effettivi dell''emittente per l''utility della fattura (anagrafiche.fn_parametri_importo_utility). Con la regola l''emittente non si guarda. Sempre una riga; NULL senza regole dell''articolo e senza utility, o senza emittente: l''emittente NULL e'' «non lo so» (il billing account non e'' visibile a chi legge), e i lettori lo traducono in E_CONFIG_MANCANTE. Un ruolo che non e'' un emittente, senza regola, solleva E_PARAMETRO_INVALIDO dalla funzione dell''emittente. Sede unica: la leggono vendite.trgfn_fatture_righe_importo e il backend (gruppo delle attivita'' fatturabili), che non ricopiano un valore di riserva.';
```

</div>

---
{% include-markdown "signature-core.md" %}
