{% include-markdown "it/dbzero/script/manual/fn_ruolo_in_perimetro.md" %}
# ⚙️ Funzione `fn_ruolo_in_perimetro`

```sql
CREATE FUNCTION fn_ruolo_in_perimetro(p_soggetto_ruolo_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_ruolo_in_perimetro(p_soggetto_ruolo_id bigint)
 RETURNS boolean
 LANGUAGE sql
 STABLE COST 5000
AS $function$
    -- Scopo: il ruolo, e quindi i suoi contatti, indirizzi e conti, si vede
    --   da questa sessione? Un ruolo che non e' cliente: sempre. Il ruolo
    --   cliente: l'operatore, se una sua azienda e' nel perimetro; il cliente,
    --   se e' il ruolo della sua veste; nessun altro.
    SELECT NOT script.fn_e_ruolo_cliente(p_soggetto_ruolo_id)
        OR CASE script.fn_ruolo_applicativo_di_sessione('script.fn_ruolo_in_perimetro')
             WHEN 'OPERATORE' THEN
               script.fn_scope_ruolo_perimetro(
                   script.fn_get_emittenti_scope_sr_ids(
                       script.fn_utente_di_sessione('script.fn_ruolo_in_perimetro')),
                   script.fn_get_ruolo_emittenti_sr_ids(p_soggetto_ruolo_id))
             WHEN 'CLIENTE' THEN
               script.fn_scope_sr_perimetro(
                   script.fn_get_identita_sr_perimetro(
                       script.fn_identita_di_sessione('script.fn_ruolo_in_perimetro'),
                       ARRAY['CLIENTE'::config.ruolo_applicativo]),
                   p_soggetto_ruolo_id)
             ELSE false
           END
$function$

COMMENT ON FUNCTION script.fn_ruolo_in_perimetro(p_soggetto_ruolo_id bigint)
IS 'Chi e'' in sessione vede il soggetto-ruolo, e quindi i suoi contatti, indirizzi e conti? La regola delle policy di anagrafiche.contatti, indirizzi e soggetti_ruoli_conti_bancari, per una domanda su un ruolo solo: un ruolo che non e'' cliente si vede sempre; il ruolo cliente lo vede l''operatore se un suo billing account e'' di un''azienda del perimetro (anche prima che il cliente nasca), e la veste CLIENTE se e'' il suo; nessun''altra sessione. Un ruolo cliente senza conti lo vede solo chi non ha restrizioni. NULL o inesistente: true, non c''e'' niente da nascondere. Non va nelle policy: li'' il perimetro si calcola una volta per istruzione.';
```

</div>

---
{% include-markdown "signature-core.md" %}
