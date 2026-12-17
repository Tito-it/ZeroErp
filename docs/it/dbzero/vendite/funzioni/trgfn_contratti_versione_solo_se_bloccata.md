# ⚙️ Funzione `trgfn_contratti_versione_solo_se_bloccata`

```sql
CREATE FUNCTION trgfn_contratti_versione_solo_se_bloccata()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.trgfn_contratti_versione_solo_se_bloccata()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: tenere vuota la versione di listino del contratto che segue il
--   listino, e toglierla quando il listino cambia. Forma del valore: non
--   solleva. Il vincolo della tabella dice la stessa cosa a chi non passa
--   di qui.
BEGIN
    IF NOT NEW.listino_versione_bloccata THEN
        NEW.listino_versione_id := NULL;
    ELSIF TG_OP = 'UPDATE'
          AND NEW.listino_id IS DISTINCT FROM OLD.listino_id
          AND NEW.listino_versione_id IS NOT DISTINCT FROM OLD.listino_versione_id THEN
        -- Prezzi bloccati su un listino nuovo: la versione si sceglie
        -- all'attivazione.
        NEW.listino_versione_id := NULL;
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION vendite.trgfn_contratti_versione_solo_se_bloccata()
IS 'Trigger BEFORE INSERT OR UPDATE su vendite.contratti, fase a01 (forma del valore: non solleva). Un contratto che non e'' a prezzi bloccati (listino_versione_bloccata falso) segue il listino e non porta una versione: listino_versione_id va a NULL. A prezzi bloccati la versione va a NULL se cambia il listino senza che la stessa scrittura ne porti una nuova: la fissa l''attivazione. Su questo si reggono i lettori che chiedono «la fissata, altrimenti quella in vigore alla data» (vendite.fn_listino_versione_alla_data, il resolver dei prezzi).';
```

</div>

---
{% include-markdown "signature-core.md" %}
