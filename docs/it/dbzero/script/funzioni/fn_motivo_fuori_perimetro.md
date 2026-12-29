{% include-markdown "it/dbzero/script/manual/fn_motivo_fuori_perimetro.md" %}
# ⚙️ Funzione `fn_motivo_fuori_perimetro`

```sql
CREATE FUNCTION fn_motivo_fuori_perimetro(p_motivo jsonb)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_motivo_fuori_perimetro(p_motivo jsonb)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
    -- Scopo: chi legge per intero un motivo che nasce da dati fuori dal
    --   perimetro di chi agisce? Il SUPER_ADMIN, anche se ha scelto un'azienda
    --   di lavoro, e chi non ha una veste (un processo). Gli altri leggono un
    --   motivo generico: del dettaglio resta il solo campo da accendere.
    SELECT CASE
        WHEN p_motivo IS NULL THEN NULL
        WHEN script.fn_ruolo_applicativo_di_sessione('script.fn_motivo_fuori_perimetro') IS NULL
          OR coalesce(script.fn_is_super_admin(
                          script.fn_utente_di_sessione('script.fn_motivo_fuori_perimetro')), false)
        THEN p_motivo
        ELSE jsonb_build_object(
            'codice',     'E_MODIFICA_RISERVATA_AMMINISTRATORE',
            'reason',     'RISERVATA_AMMINISTRATORE',
            'reason_key', 'common.azione_reason.riservata_amministratore',
            'dettaglio',  jsonb_strip_nulls(jsonb_build_object('campo', p_motivo #> '{dettaglio,campo}')),
            'valori',     '[]'::jsonb)
    END
$function$

COMMENT ON FUNCTION script.fn_motivo_fuori_perimetro(p_motivo jsonb)
IS 'Il motivo di rifiuto che nasce da dati di un''azienda che chi agisce non vede, come lo può leggere chi agisce. Riceve il motivo completo di una fn_check_* ({codice, reason, reason_key, dettaglio, valori}) e lo rende com''è al SUPER_ADMIN, anche quando ha scelto un''azienda di lavoro, e a una sessione senza veste (un processo). A tutti gli altri rende un motivo generico: codice E_MODIFICA_RISERVATA_AMMINISTRATORE, reason_key common.azione_reason.riservata_amministratore, nessun valore, e del dettaglio il solo campo. Il motivo generico non dice che c''entra un''altra azienda, né quanti dati fermano la modifica o di che tipo. Due motivi generici sullo stesso campo sono uguali: chi compone l''elenco ne tiene uno. Decide chi chiama se il dato è fuori dal perimetro. NULL: NULL. La leggono le check e i guard che giudicano un dato comune alle aziende: anagrafiche.fn_check_cambio_natura_soggetto, anagrafiche.fn_check_correzione_id_fiscale, anagrafiche.trgfn_soggetti_guard_ruoli_accesi, anagrafiche.trgfn_psp_guard_enti_incasso_attivi, anagrafiche.fn_guard_istanza_ba_emittente, anagrafiche.fn_guard_istanza_pdp_con_cliente, anagrafiche.fn_guard_istanza_fittizia_una_utility, anagrafiche.fn_guard_istanza_conto_gia_presente, anagrafiche.fn_guard_pdp_libero_nel_periodo, script.fn_check_legame_distinta_chiudibile, catalogo.trgfn_uom_guard_listini_attivi, anagrafiche.fn_check_immagine_soggetto_modificabile.';
```

</div>

---
{% include-markdown "signature-core.md" %}
