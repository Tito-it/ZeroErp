{% include-markdown "it/dbzero/anagrafiche/manual/fn_guard_ba_cambio_emittente.md" %}
# ⚙️ Funzione `fn_guard_ba_cambio_emittente`

```sql
CREATE FUNCTION fn_guard_ba_cambio_emittente(p_billing_account_id bigint, p_emittente_sr_prima bigint, p_emittente_sr_dopo bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_guard_ba_cambio_emittente(p_billing_account_id bigint, p_emittente_sr_prima bigint, p_emittente_sr_dopo bigint)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    -- ⛔ NUDI, e non per fretta: `v_motivi` e' il valore di ritorno di una
    --   fn_check_* (nessuna colonna dietro). Non c'e' niente da ancorare.
    v_motivi jsonb;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Fail-fast: un billing account che ha gia' congelato il
    --   proprio emittente da qualche parte non lo cambia piu'.
    --   E' la forma «b» decisa in D-1 — libero finche' non c'e'
    --   storia, vietato dopo.
    --
    -- ⭐ IL PREDICATO NON STA PIU' QUI (§12.5.2): sta in
    --   script.fn_check_ba_cambio_emittente, che e' la STESSA
    --   funzione da cui la lista dei mapping prende il motivo per
    --   spegnere il cestino di riga. Non «coincidono»: sono la
    --   stessa riga di codice, e non possono divergere.
    --
    -- ⚠️ Si solleva il PRIMO motivo dell'array: l'ordine e' il
    --   contratto fra il tooltip e l'errore.
    -- =========================================================
    v_motivi := script.fn_check_ba_cambio_emittente(
                    p_billing_account_id, p_emittente_sr_prima, p_emittente_sr_dopo);

    -- ⭐ La coda sta in un posto solo (20260908-17): quale motivo si solleva,
    --   come si spacchettano i valori e come si compone il contesto li decide
    --   l'helper. Qui resta la TESTA — quale check chiamare, su cosa.
    -- ⚠️ Il `context` porta il dettaglio della check piu' il `reason`: il
    --   frontend che riceve il 409 e quello che legge la riga leggono la
    --   stessa parola. ⭐ Non si compone piu' qui — `reason` lo PROMUOVE
    --   l'helper dal primo motivo.
    -- ⛔ Nessuna chiave `campo`: la classe e' CONFLITTO_STATO, «non c'e' un
    --   campo da correggere, e' la situazione che non lo consente».
    PERFORM script.fn_raise_primo_motivo_se_presente(
        'anagrafiche', 'fn_guard_ba_cambio_emittente',
        v_motivi);
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_guard_ba_cambio_emittente(p_billing_account_id bigint, p_emittente_sr_prima bigint, p_emittente_sr_dopo bigint)
IS 'Guard fail-fast: un billing account che ha documenti non cambia azienda. Solleva il codice del PRIMO motivo di script.fn_check_ba_cambio_emittente (E_BA_EMITTENTE_CON_STORIA), coi suoi valori. La regola sta solo nella check, la stessa da cui la lista dei collegamenti nel drawer dell''azienda prende il motivo per spegnere il cestino: pulsante e rifiuto non possono divergere, e l''ordine dei motivi e'' il contratto. Il motivo: un documento resta dell''azienda che lo ha emesso, e spostare il billing account lascerebbe quei documenti senza il loro cliente. Finche'' non ci sono documenti l''azienda si cambia, perche'' un billing account nasce sull''azienda di chi lo crea e puo'' nascere sbagliato; la check non da'' motivi se l''azienda non cambia davvero. SECURITY DEFINER, come la check, che conta i documenti sotto la RLS. Nessuna GUC di override. Non guarda i figli: li controlla anagrafiche.fn_guard_albero_ba_emittente.';
```

</div>

---
{% include-markdown "signature-core.md" %}
