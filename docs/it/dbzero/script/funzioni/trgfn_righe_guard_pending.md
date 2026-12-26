{% include-markdown "it/dbzero/script/manual/trgfn_righe_guard_pending.md" %}
# ⚙️ Funzione `trgfn_righe_guard_pending`

```sql
CREATE FUNCTION trgfn_righe_guard_pending()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.trgfn_righe_guard_pending()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    -- =========================================================
    -- Scopo:
    --   BEFORE UPDATE su righe e componenti con approvazione del
    --   prezzo: finche' il prezzo e' in attesa (PENDING) la
    --   struttura non cambia, perche' l'approvatore decide sulla
    --   riga ESATTA che gli e' stata proposta.
    --
    --   Allowlist, non denylist: si confronta la riga intera meno
    --   le colonne ammesse. Una colonna nuova nasce bloccata, e la
    --   stessa funzione serve tabelle di forma diversa.
    --
    --   Ammesse in attesa: l'esito e la pratica, meta, riga_nr (la
    --   posizione, che cambiano lo spostamento di un'altra riga e
    --   la rinumerazione: l'approvatore giudica il prezzo, non il
    --   punto in cui la riga sta) e le colonne fuori dal confronto
    --   (script.fn_colonne_fuori_confronto: tecniche e generate).
    --   Una voce che la tabella non ha non toglie niente.
    --
    --   TG_ARGV[0]: la colonna FK del padre, per il contesto
    --     dell'errore.
    --   TG_ARGV[1] (opz.): RIGA (default) o COMPONENTE, cioe' il
    --     codice da sollevare.
    -- =========================================================
    -- text nudo: argomenti del montaggio, non valori di una colonna.
    v_col_fk_padre  text := TG_ARGV[0];
    v_soggetto      text := COALESCE(TG_ARGV[1], 'RIGA');
    v_codice        config.codici_errore.codice%TYPE;
    v_allow         CONSTANT text[] := ARRAY[
        'stato_approvazione_prezzo',
        'pratica_approvazione_prezzo_id',
        'meta',
        'riga_nr'
    ]::text[] || script.fn_colonne_fuori_confronto(TG_RELID);
    v_old_struct    jsonb;
    v_new_struct    jsonb;
    v_campi_mod     text[];
BEGIN
    v_codice := CASE v_soggetto
                    WHEN 'RIGA'       THEN 'E_RIGA_PREZZO_PENDENTE'
                    WHEN 'COMPONENTE' THEN 'E_COMPONENTE_PREZZO_PENDENTE'
                END;

    -- Un argomento fuori elenco e' un errore di MONTAGGIO.
    IF v_codice IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'script', TG_NAME::text, 'E_TRIGGER_ARGOMENTI_INVALIDI',
            jsonb_build_object('tabella', TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                               'tg_argv', TG_ARGV),
            NULL::uuid,
            TG_NAME::text);
    END IF;

    -- Attivo solo se il prezzo era gia' in attesa prima dell'UPDATE.
    IF OLD.stato_approvazione_prezzo IS DISTINCT FROM
       'PENDING'::config.stato_approvazione_prezzo THEN
        RETURN NEW;
    END IF;

    v_old_struct := to_jsonb(OLD) - v_allow;
    v_new_struct := to_jsonb(NEW) - v_allow;

    IF v_old_struct IS DISTINCT FROM v_new_struct THEN
        SELECT array_agg(k ORDER BY k)
          INTO v_campi_mod
          FROM jsonb_object_keys(v_old_struct) AS k
         WHERE (v_old_struct -> k) IS DISTINCT FROM (v_new_struct -> k);

        PERFORM script.fn_log_and_raise_error(
            'database',
            TG_NAME,
            v_codice,
            jsonb_build_object(
                CASE v_soggetto WHEN 'COMPONENTE' THEN 'componente_id'
                                ELSE 'riga_id' END, OLD.id,
                v_col_fk_padre,     v_new_struct ->> v_col_fk_padre,
                'campi_modificati', v_campi_mod,
                'hint', 'Attendi esito approvazione (APPROVED/REJECTED) '
                     || 'o rifiuta la richiesta prima di modificare.'
            ),
            NULL::uuid,
            OLD.id::text
        );
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION script.trgfn_righe_guard_pending()
IS 'Guard generico BEFORE UPDATE per righe e componenti con approvazione del prezzo (righe di preventivo e contratto, eccezioni d''offerta, componenti dei kit di preventivi, ordini, DDT, contratti ed eccezioni d''offerta). Quando stato_approvazione_prezzo era PENDING blocca le modifiche ai campi di struttura: l''approvatore decide sulla riga esatta proposta. Allowlist su to_jsonb: passano stato_approvazione_prezzo, pratica_approvazione_prezzo_id, meta, riga_nr (la posizione nel documento, che cambiano lo spostamento di un''altra riga e la rinumerazione dopo una cancellazione) e le colonne fuori dal confronto (script.fn_colonne_fuori_confronto: le tecniche e le generate della tabella); ogni altra colonna, anche una nuova, è bloccata, descrizione e provenienza del prezzo comprese. TG_ARGV[0] = nome della colonna FK del padre, per il contesto dell''errore. TG_ARGV[1] = RIGA (default) o COMPONENTE: solleva E_RIGA_PREZZO_PENDENTE o E_COMPONENTE_PREZZO_PENDENTE; un altro valore è un errore di montaggio (E_TRIGGER_ARGOMENTI_INVALIDI).';
```

</div>

---
{% include-markdown "signature-core.md" %}
