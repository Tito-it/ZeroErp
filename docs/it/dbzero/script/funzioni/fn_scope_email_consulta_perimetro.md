{% include-markdown "it/dbzero/script/manual/fn_scope_email_consulta_perimetro.md" %}
# ⚙️ Funzione `fn_scope_email_consulta_perimetro`

```sql
CREATE FUNCTION fn_scope_email_consulta_perimetro(p_consulta_tutte boolean, p_perimetro bigint[], p_ambito character varying, p_emittente_fiscale_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_scope_email_consulta_perimetro(p_consulta_tutte boolean, p_perimetro bigint[], p_ambito character varying, p_emittente_fiscale_id bigint)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE
AS $function$
    -- Scopo: chi ha l'azione consulta_email_tutte LEGGE questa mail? Le
    --   mail di reparto e personali dell'azienda in cui lavora, di chiunque
    --   siano. Solo lettura: la usano le policy FOR SELECT. Le due risposte
    --   su chi guarda arrivano gia' calcolate:
    --     p_consulta_tutte  script.fn_scope_email_consulta_tutte(utente)
    --     p_perimetro       script.fn_get_emittenti_scope_pk_ids(utente)
    -- ⚠️ SISTEMA resta fuori: non ha un'azienda in cui guardarla.
    SELECT COALESCE(
        p_consulta_tutte
        AND p_ambito IN ('REPARTO', 'OPERATORE')
        AND script.fn_scope_email_azienda_scelta(p_perimetro, p_emittente_fiscale_id),
        false)
$function$

COMMENT ON FUNCTION script.fn_scope_email_consulta_perimetro(p_consulta_tutte boolean, p_perimetro bigint[], p_ambito character varying, p_emittente_fiscale_id bigint)
IS 'La lettura allargata della posta: chi ha l''azione consulta_email_tutte legge le mail di reparto e personali dei colleghi, dentro l''azienda in cui lavora (script.fn_scope_email_azienda_scelta). Solo lettura: la chiamano le policy FOR SELECT di config.email_outbox e config.email_log, che le passano le due risposte su chi guarda calcolate una volta per istruzione (l''azione, da script.fn_scope_email_consulta_tutte; il perimetro). Le mail di sistema restano fuori: non hanno un''azienda. Pura, non legge tabelle.';
```

</div>

---
{% include-markdown "signature-core.md" %}
