{% include-markdown "it/dbzero/anagrafiche/manual/fn_verifica_soggetto.md" %}
# ⚙️ Funzione `fn_verifica_soggetto`

```sql
CREATE FUNCTION fn_verifica_soggetto(p_soggetto_id uuid)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_verifica_soggetto(p_soggetto_id uuid)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_utente        anagrafiche.identita_digitali.auth_user_id%TYPE;
    v_da_verificare anagrafiche.soggetti.da_verificare%TYPE;
BEGIN
    v_utente := script.fn_utente_di_sessione('anagrafiche.fn_verifica_soggetto');

    IF p_soggetto_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_verifica_soggetto', 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('soggetto_id', p_soggetto_id),
            NULL::uuid,
            'anagrafiche.fn_verifica_soggetto',
            'soggetto mancante');
    END IF;

    SELECT s.da_verificare
      INTO v_da_verificare
      FROM anagrafiche.soggetti s
     WHERE s.id = p_soggetto_id
       FOR UPDATE;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_verifica_soggetto', 'E_SOGGETTO_NOT_FOUND',
            jsonb_build_object('soggetto_id', p_soggetto_id),
            NULL::uuid,
            p_soggetto_id::text);
    END IF;

    PERFORM script.fn_guard_livello(v_utente, 'anagrafiche', 'cliente', 'TUTTO');

    PERFORM script.fn_raise_primo_motivo_se_presente(
        'anagrafiche', 'anagrafiche.fn_verifica_soggetto',
        anagrafiche.fn_check_verifica_soggetto(p_soggetto_id),
        NULL,
        NULL::uuid,
        jsonb_build_object('soggetto_id', p_soggetto_id));

    IF v_da_verificare THEN
        UPDATE anagrafiche.soggetti s
           SET da_verificare = false
         WHERE s.id = p_soggetto_id;
    END IF;

    RETURN v_da_verificare;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_verifica_soggetto(p_soggetto_id uuid)
IS 'Verbo: l''operatore verifica un soggetto nato da un''iscrizione e ne spegne il segno da_verificare; da li'' il soggetto riceve fatture e ricevute. Ritorna se il soggetto era da verificare: su uno gia'' verificato non scrive niente. Permesso: livello TUTTO sul cliente (script.fn_guard_livello, E_PERMESSO_NEGATO) e un conto del soggetto con l''azienda dell''operatore (anagrafiche.fn_check_verifica_soggetto, E_SOGGETTO_VERIFICA_FUORI_AZIENDA). Soggetto assente: E_SOGGETTO_NOT_FOUND; id NULL: E_SCRIPT_CHIAMATA_NON_VALIDA. Chi l''ha verificato e quando lo dice lo storico dei soggetti. SECURITY DEFINER, search_path fissato: il segno lo scrive solo il proprietario della tabella (anagrafiche.trgfn_soggetti_guard_da_verificare).';
```

</div>

---
{% include-markdown "signature-core.md" %}
