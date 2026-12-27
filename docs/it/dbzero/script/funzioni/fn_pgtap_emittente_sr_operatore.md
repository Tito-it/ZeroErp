{% include-markdown "it/dbzero/script/manual/fn_pgtap_emittente_sr_operatore.md" %}
# ⚙️ Funzione `fn_pgtap_emittente_sr_operatore`

```sql
CREATE FUNCTION fn_pgtap_emittente_sr_operatore()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_pgtap_emittente_sr_operatore()
 RETURNS bigint
 LANGUAGE sql
 STABLE
AS $function$
    -- Scopo: dare a una fixture pgTAP il soggetto_ruolo
    --   dell'emittente su cui l'operatore corrente puo'
    --   davvero scrivere, per le tabelle che usano la
    --   convenzione SR invece di emittente_fiscale_id.
    -- Uso, al posto di lasciare la colonna a NULL:
    --   emittente_soggetto_ruolo_id =
    --     script.fn_pgtap_emittente_sr_operatore()
    --
    -- Si appoggia alla compagna invece di riscriverne la
    -- scelta: la logica di «quale emittente» sta in un posto
    -- solo, qui c'e' solo la traduzione 1:1 verso il
    -- soggetto_ruolo, la stessa che fa in senso inverso
    -- script.fn_resolve_emittente_fiscale_id col modo
    -- soggetto_ruolo.
    SELECT ef.soggetto_ruolo_id
      FROM anagrafiche.emittenti_fiscali ef
     WHERE ef.id = script.fn_pgtap_emittente_operatore();
$function$

COMMENT ON FUNCTION script.fn_pgtap_emittente_sr_operatore()
IS 'Helper pgTAP: il soggetto_ruolo dell''emittente dell''operatore di contesto, per le tabelle che portano emittente_soggetto_ruolo_id (vendite.commesse, vendite.fatture). Compagna di script.fn_pgtap_emittente_operatore, che risponde con l''emittente_fiscale_id. Serve a scrivere cio'' che scriverebbe l''applicazione, non ad aggirare la RLS: una fixture che ha bisogno di un altro emittente cambia contesto operatore. STABLE, INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
