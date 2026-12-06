{% include-markdown "it/dbzero/anagrafiche/manual/fn_id_fiscale_bloccato.md" %}
# ⚙️ Funzione `fn_id_fiscale_bloccato`

```sql
CREATE FUNCTION fn_id_fiscale_bloccato(p_soggetto_id uuid, p_valore text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_id_fiscale_bloccato(p_soggetto_id uuid, p_valore text)
 RETURNS boolean
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_utente anagrafiche.identita_digitali.auth_user_id%TYPE;
BEGIN
    -- Un campo vuoto si riempie, da chiunque.
    IF p_valore IS NULL THEN
        RETURN false;
    END IF;

    v_utente := script.fn_utente_di_sessione('anagrafiche.fn_id_fiscale_bloccato');

    -- Il SUPER_ADMIN corregge sempre.
    IF coalesce(script.fn_is_super_admin(v_utente), false) THEN
        RETURN false;
    END IF;

    -- Fuori dalla finestra: nessun soggetto (lo svuotamento, Q-FI-3).
    IF p_soggetto_id IS NULL THEN
        RETURN true;
    END IF;

    -- Dentro la finestra corregge solo chi ha il livello TUTTO sul soggetto.
    IF NOT anagrafiche.fn_ha_livello_correzione_id_fiscale(v_utente) THEN
        RETURN true;
    END IF;

    -- E solo se la finestra e' aperta per lui.
    RETURN jsonb_array_length(anagrafiche.fn_check_correzione_id_fiscale(p_soggetto_id)) > 0;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_id_fiscale_bloccato(p_soggetto_id uuid, p_valore text)
IS 'Vero se una parte dell''identificativo fiscale del soggetto (codice_fiscale, partita_iva, stato_id), col valore attuale passato, non si puo'' cambiare da chi agisce (utente di sessione). Un valore NULL si riempie: falso. Il SUPER_ADMIN corregge sempre: falso. Per gli altri il valore scritto e'' bloccato, salvo la finestra di correzione: chi ha il livello TUTTO sull''oggetto anagrafiche.soggetto (anagrafiche.fn_ha_livello_correzione_id_fiscale) lo cambia se anagrafiche.fn_check_correzione_id_fiscale non ha motivi (nessun documento fiscale, il soggetto e'' solo della sua azienda, nessun billing account legato a quello di un altro soggetto). Soggetto NULL vale fuori dalla finestra: e'' lo svuotamento, che resta del SUPER_ADMIN. Senza utente di sessione: bloccato. Le parti fanno la chiave d''unicita'' del soggetto (uq_soggetto_idstato_id_fiscale_univoco); lo stato arriva come testo. La leggono anagrafiche.trgfn_soggetti_guard_id_fiscale_immutabile (col valore OLD) e anagrafiche.fn_soggetto_id_fiscale_bloccato (sulla riga, per il form).';
```

</div>

---
{% include-markdown "signature-core.md" %}
