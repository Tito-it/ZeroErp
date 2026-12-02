{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_soggetti_titoli_iva_guard_ambito.md" %}
# ⚙️ Funzione `trgfn_soggetti_titoli_iva_guard_ambito`

```sql
CREATE FUNCTION trgfn_soggetti_titoli_iva_guard_ambito()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_soggetti_titoli_iva_guard_ambito()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: la stessa regola dell'ambito, applicata quando a cambiare
--   e' il TITOLO e non le sue righe. Due titoli diventano
--   sovrapposti anche allargando `valido_al`, riattivando un
--   titolo spento o cambiandone il tipo: in nessuno di quei casi
--   la tabella figlia viene toccata, quindi il guard sulle figlie
--   non scatta. Chiama la stessa fn_check.
DECLARE
    -- ⛔ NUDI, e non per fretta: `v_motivi` e' il valore di ritorno di una
    --   fn_check_* (nessuna colonna dietro). Non c'e' niente da ancorare.
    v_motivi jsonb;
BEGIN
    v_motivi := anagrafiche.fn_check_titolo_iva_ambito(NEW.id);

    -- ⭐ La coda sta in un posto solo (20260908-17): quale motivo si solleva,
    --   come si spacchettano i valori e come si compone il contesto li decide
    --   l'helper. Qui resta la TESTA — quale check chiamare, su cosa.
    -- ⭐ Nessun campo fisso (D-T10-7, brief-db-titoli-iva-restituzione-plafond):
    --   ogni motivo porta il suo nel dettaglio, e l'helper usa quello. Prima
    --   qui c'era 'valido_al' per ogni motivo, e il frontend accendeva la data
    --   anche su un elenco di voci di troppo.
    -- ⚠️ tx_id NULL: e' la transazione in corso a parlare (linee-guida-sql §5).
    PERFORM script.fn_raise_primo_motivo_se_presente(
        'anagrafiche', 'trgfn_soggetti_titoli_iva_guard_ambito',
        v_motivi,
        NULL,
        NULL::uuid);

    -- ⭐ Ora raggiungibile: l'helper tace se non c'e' nessun motivo.
    RETURN NULL;
END;
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_soggetti_titoli_iva_guard_ambito()
IS 'La stessa regola dell''ambito, applicata quando a cambiare e'' il TITOLO invece delle sue righe. ⭐ Non e'' un doppione del guard sulle figlie: due titoli diventano sovrapposti anche allargando valido_al, riattivando un titolo spento o cambiandone il tipo — e in nessuno di quei casi la tabella figlia viene toccata, quindi quel guard non scatta. Chiama la stessa anagrafiche.fn_check_titolo_iva_ambito: la regola e'' scritta in un posto solo. ⚠️ AFTER UPDATE, perche'' la fn_check legge la riga com''e'' DOPO la modifica. Il campo acceso e'' quello del motivo (ambito), non piu'' valido_al fisso.';
```

</div>

---
{% include-markdown "signature-core.md" %}
