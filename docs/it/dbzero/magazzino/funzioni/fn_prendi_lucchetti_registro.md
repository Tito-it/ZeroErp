{% include-markdown "it/dbzero/magazzino/manual/fn_prendi_lucchetti_registro.md" %}
# ⚙️ Funzione `fn_prendi_lucchetti_registro`

```sql
CREATE FUNCTION fn_prendi_lucchetti_registro(p_magazzino_ids bigint[], p_articolo_ids uuid[], p_asset_ids bigint[], p_magazzino_esclusivo boolean)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION magazzino.fn_prendi_lucchetti_registro(p_magazzino_ids bigint[], p_articolo_ids uuid[], p_asset_ids bigint[] DEFAULT NULL::bigint[], p_magazzino_esclusivo boolean DEFAULT false)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: prendere, fino alla fine della transazione, i lucchetti che
--   serializzano chi scrive il registro sulle stesse coppie (magazzino,
--   articolo) e sugli stessi seriali. Una sede sola per chiave e ordine.
-- Parametri: magazzini e articoli in parallelo (l'elemento i dell'uno con
--   l'elemento i dell'altro); gli elementi NULL non chiedono niente, e
--   array vuoti o NULL sono «nessuna riga», non un errore. Con
--   p_magazzino_esclusivo gli articoli possono mancare: il magazzino intero.
-- ⚠️ bigint[] e uuid[] e non %TYPE[]: la sintassi non esiste.
-- ⚠️ Lettura e presa stanno in due tempi: le chiavi si calcolano ORDINATE,
--   poi si prendono una alla volta. In una SELECT sola il piano potrebbe
--   valutare la funzione di lucchetto prima dell'ordinamento.
DECLARE
    v_chiave integer;
BEGIN
    IF p_articolo_ids IS NOT NULL
       AND cardinality(p_articolo_ids) <> COALESCE(cardinality(p_magazzino_ids), 0) THEN
        PERFORM script.fn_log_and_raise_error('magazzino', 'magazzino.fn_prendi_lucchetti_registro',
            'E_MAG_CHIAMATA_NON_VALIDA',
            jsonb_build_object('detail', 'magazzini e articoli in numero diverso',
                               'magazzini', cardinality(p_magazzino_ids),
                               'articoli', cardinality(p_articolo_ids)),
            NULL::uuid, 'magazzino.fn_prendi_lucchetti_registro',
            'p_magazzino_ids / p_articolo_ids (in parallelo: stesso numero di elementi)');
    END IF;

    -- 1. I magazzini: condiviso per chi scrive, esclusivo per chi lo vuole fermo.
    FOR v_chiave IN
        SELECT DISTINCT hashtext(x.magazzino_id::text) AS chiave
          FROM unnest(p_magazzino_ids) AS x(magazzino_id)
         WHERE x.magazzino_id IS NOT NULL
         ORDER BY chiave
    LOOP
        IF COALESCE(p_magazzino_esclusivo, false) THEN
            PERFORM pg_advisory_xact_lock(hashtext('magazzino.registro.magazzino'), v_chiave);
        ELSE
            PERFORM pg_advisory_xact_lock_shared(hashtext('magazzino.registro.magazzino'), v_chiave);
        END IF;
    END LOOP;

    -- 2. Le coppie (magazzino, articolo).
    FOR v_chiave IN
        SELECT DISTINCT hashtext(x.magazzino_id::text || ':' || x.articolo_id::text) AS chiave
          FROM unnest(p_magazzino_ids, p_articolo_ids) AS x(magazzino_id, articolo_id)
         WHERE x.magazzino_id IS NOT NULL AND x.articolo_id IS NOT NULL
         ORDER BY chiave
    LOOP
        PERFORM pg_advisory_xact_lock(hashtext('magazzino.registro.coppia'), v_chiave);
    END LOOP;

    -- 3. I seriali: uno solo in tutti i magazzini, quindi la chiave e' il solo asset.
    FOR v_chiave IN
        SELECT DISTINCT hashtext(x.asset_id::text) AS chiave
          FROM unnest(p_asset_ids) AS x(asset_id)
         WHERE x.asset_id IS NOT NULL
         ORDER BY chiave
    LOOP
        PERFORM pg_advisory_xact_lock(hashtext('magazzino.registro.seriale'), v_chiave);
    END LOOP;
END;
$function$

COMMENT ON FUNCTION magazzino.fn_prendi_lucchetti_registro(p_magazzino_ids bigint[], p_articolo_ids uuid[], p_asset_ids bigint[], p_magazzino_esclusivo boolean)
IS 'Prende, fino alla fine della transazione, i lucchetti che serializzano chi scrive il registro di magazzino. In un ordine unico: i magazzini, poi le coppie (magazzino, articolo), poi i seriali; dentro ogni gruppo nell''ordine della chiave, senza doppioni. Due documenti con gli stessi articoli in ordine opposto si aspettano invece di bloccarsi a vicenda. Il magazzino si prende CONDIVISO, e chi scrive su articoli diversi non si aspetta; p_magazzino_esclusivo lo prende ESCLUSIVO e ferma ogni scrittura sul magazzino: serve a chi lo legge tutto, come il ricalcolo del valore. p_magazzino_ids e p_articolo_ids sono in parallelo, di pari numero (E_MAG_CHIAMATA_NON_VALIDA); un elemento NULL non chiede niente, e nessun elemento e'' ammesso. Un posting la chiama una volta con TUTTE le sue righe prima di scrivere la prima; la primitiva la richiama per la propria, e un lucchetto gia'' preso dalla stessa transazione non aspetta. SECURITY DEFINER, RISERVATA: la chiamano la primitiva, i posting, lo storno e il ricalcolo.';
```

</div>

---
{% include-markdown "signature-core.md" %}
