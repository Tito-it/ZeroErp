{% include-markdown "it/dbzero/script/manual/fn_scope_email_ambito_perimetro.md" %}
# ⚙️ Funzione `fn_scope_email_ambito_perimetro`

```sql
CREATE FUNCTION fn_scope_email_ambito_perimetro(p_super_admin boolean, p_uo_id integer, p_processo boolean, p_perimetro bigint[], p_auth_user_id integer, p_ambito character varying, p_emittente_fiscale_id bigint, p_unita_organizzativa_id integer, p_creato_da_user_id integer)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_scope_email_ambito_perimetro(p_super_admin boolean, p_uo_id integer, p_processo boolean, p_perimetro bigint[], p_auth_user_id integer, p_ambito character varying, p_emittente_fiscale_id bigint, p_unita_organizzativa_id integer, p_creato_da_user_id integer)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE
AS $function$
    -- Scopo: chi guarda puo' leggere e scrivere una mail con questo ambito,
    --   questa azienda, questo reparto e questo autore? Le quattro risposte
    --   su chi guarda arrivano gia' calcolate dalla policy:
    --     p_super_admin  script.fn_is_super_admin(utente)
    --     p_uo_id        script.fn_get_uo_id_for_user(utente)
    --     p_processo     script.fn_scope_identita_processo(utente, codice),
    --                    false se nessun processo e' ammesso (l'outbox)
    --     p_perimetro    script.fn_get_emittenti_scope_pk_ids(utente)
    -- ⭐ Le persone guardano la posta d'azienda dentro UN'azienda, quella in
    --   cui lavorano (script.fn_scope_email_azienda_scelta): un perimetro
    --   senza limiti o di piu' aziende non mostra niente, nemmeno al super
    --   admin. Il processo d'invio non sceglie: gli basta che l'azienda sia
    --   nel suo perimetro.
    -- ⚠️ Utente senza reparto: p_uo_id NULL, il confronto non e' vero, la
    --   riga non si vede. Fail-closed, voluto.
    -- ⚠️ L'azienda resta in AND anche per l'autore e per il processo.
    -- ⭐ AZIENDA e' la mail che l'azienda manda da sola: non ha reparto ne'
    --   autore da confrontare, la vede chi lavora dentro quell'azienda.
    SELECT COALESCE(
        CASE p_ambito
            WHEN 'SISTEMA' THEN
                p_super_admin OR p_processo
            WHEN 'REPARTO' THEN
                (COALESCE(p_processo, false)
                 AND script.fn_scope_ef_perimetro(p_perimetro, p_emittente_fiscale_id))
                OR (COALESCE(p_super_admin
                             OR p_unita_organizzativa_id = p_uo_id, false)
                    AND script.fn_scope_email_azienda_scelta(p_perimetro, p_emittente_fiscale_id))
            WHEN 'OPERATORE' THEN
                (COALESCE(p_processo, false)
                 AND script.fn_scope_ef_perimetro(p_perimetro, p_emittente_fiscale_id))
                OR (COALESCE(p_super_admin
                             OR p_creato_da_user_id = p_auth_user_id, false)
                    AND script.fn_scope_email_azienda_scelta(p_perimetro, p_emittente_fiscale_id))
            WHEN 'AZIENDA' THEN
                (COALESCE(p_processo, false)
                 AND script.fn_scope_ef_perimetro(p_perimetro, p_emittente_fiscale_id))
                OR script.fn_scope_email_azienda_scelta(p_perimetro, p_emittente_fiscale_id)
            ELSE false
        END,
        false)
$function$

COMMENT ON FUNCTION script.fn_scope_email_ambito_perimetro(p_super_admin boolean, p_uo_id integer, p_processo boolean, p_perimetro bigint[], p_auth_user_id integer, p_ambito character varying, p_emittente_fiscale_id bigint, p_unita_organizzativa_id integer, p_creato_da_user_id integer)
IS 'La regola dell''ambito della posta, per leggere e per scrivere, con le quattro risposte su chi guarda gia'' calcolate dalla policy una volta per istruzione: super admin (script.fn_is_super_admin), reparto (script.fn_get_uo_id_for_user), identita'' del processo (script.fn_scope_identita_processo; false dove nessun processo e'' ammesso) e perimetro delle aziende (script.fn_get_emittenti_scope_pk_ids). SISTEMA: super admin o processo. REPARTO: super admin o stesso reparto, dentro l''azienda scelta; oppure il processo, con l''azienda nel suo perimetro. OPERATORE: super admin o autore, dentro l''azienda scelta; oppure il processo. AZIENDA, la mail che l''azienda manda da sola: chiunque lavori dentro l''azienda scelta, senza reparto ne'' autore da confrontare; oppure il processo. Altro ambito: false. «Dentro l''azienda scelta» e'' script.fn_scope_email_azienda_scelta: il perimetro di chi guarda e'' di una sola azienda ed e'' quella della mail; chi ha un perimetro senza limiti e non ha scelto un''azienda, super admin compreso, non vede posta d''azienda. La lettura allargata di chi ha l''azione consulta_email_tutte non e'' qui: e'' script.fn_scope_email_consulta_perimetro, sulle sole policy di lettura. Pura, non legge tabelle.';
```

</div>

---
{% include-markdown "signature-core.md" %}
