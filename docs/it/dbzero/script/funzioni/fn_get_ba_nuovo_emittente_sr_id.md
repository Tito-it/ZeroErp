{% include-markdown "it/dbzero/script/manual/fn_get_ba_nuovo_emittente_sr_id.md" %}
# ⚙️ Funzione `fn_get_ba_nuovo_emittente_sr_id`

```sql
CREATE FUNCTION fn_get_ba_nuovo_emittente_sr_id(p_chi text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_get_ba_nuovo_emittente_sr_id(p_chi text DEFAULT NULL::text)
 RETURNS bigint
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 SELECT COALESCE(( SELECT ef.soggetto_ruolo_id
            FROM anagrafiche.emittenti_fiscali ef
           WHERE (ef.id = ( SELECT
                         CASE
                             WHEN (s.auth_user_id IS NOT NULL) THEN script.fn_resolve_emittente_for_user(s.auth_user_id)
                             ELSE NULL::bigint
                         END AS "case"
                    FROM ( SELECT script.fn_utente_di_sessione(COALESCE(fn_get_ba_nuovo_emittente_sr_id.p_chi, 'script.fn_get_ba_nuovo_emittente_sr_id'::text)) AS auth_user_id) s))), ( SELECT d.emittente_soggetto_ruolo_id
            FROM anagrafiche.emittenti_fiscali_billing_account d
           WHERE d.is_default)) AS "coalesce";
END

COMMENT ON FUNCTION script.fn_get_ba_nuovo_emittente_sr_id(p_chi text)
IS 'L''azienda (soggetto_ruolo_id dell''emittente) a cui nasce legato un billing account: in sessione quella di chi agisce (script.fn_resolve_emittente_for_user), altrimenti, o se chi agisce non ha un''azienda, la predefinita (is_default, al massimo una). NULL se l''installazione non ha nessuna azienda: decide il chiamante. Un app.current_user_id che non e'' l''id di un utente lo rifiuta script.fn_utente_di_sessione, a nome di p_chi. Sede unica della regola: la leggono anagrafiche.trgfn_billing_account_link_ef (che scrive il collegamento), script.fn_get_ba_emittente_sr_id (per il billing account non ancora collegato), dbops.fn_pgtap_crea_cliente_ba (che sceglie l''utility fra quelle che l''azienda gestisce) e la check della decisione sulle domande d''iscrizione, anagrafiche.fn_check_decisione_iscrizione (la domanda dev''essere dell''azienda che ricevera'' il conto), che i due verbi dell''operatore chiamano. STABLE, SECURITY INVOKER: legge con gli occhi di chi chiama.';
```

</div>

---
{% include-markdown "signature-core.md" %}
