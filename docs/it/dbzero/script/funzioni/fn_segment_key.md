{% include-markdown "it/dbzero/script/manual/fn_segment_key.md" %}
# ⚙️ Funzione `fn_segment_key`

```sql
CREATE FUNCTION fn_segment_key(p_sorgente character varying, p_uid text, p_riga bigint, p_dal date, p_articolo uuid)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_segment_key(p_sorgente character varying, p_uid text, p_riga bigint DEFAULT NULL::bigint, p_dal date DEFAULT NULL::date, p_articolo uuid DEFAULT NULL::uuid)
 RETURNS character varying
 LANGUAGE sql
 STABLE
AS $function$
-- =========================================================
-- Scopo: costruire la chiave d'idempotenza del push di un
--   documento verso la commessa: <sorgente>:<uid>[:R:<riga>]
--   [:A:<articolo>][:D:<AAAA-MM-DD>]. Il SOLO costruttore
--   (regola del 2): nessun chiamante compone un pezzo a mano.
-- Parametri: p_sorgente il codice della sorgente (ORDINE_VENDITA,
--   DDT_VENDITA, PREVENTIVO, CONTRATTO, ATTIVITA_CONSUMI); p_uid
--   l'uid della testata; p_riga, p_dal e p_articolo facoltativi.
--   p_dal e' il giorno, non il mese: due pezzi di canone che
--   cominciano nello stesso mese devono avere chiavi diverse.
--   p_articolo e' in coda alla firma e in mezzo alla chiave: il
--   giorno resta l'ultimo pezzo, e chi cerca i pezzi di una quota
--   li trova per prefisso.
-- ⚠️ La chiave scrive ogni pezzo che riceve: chi ha la riga e non
--   vuole l'articolo nella chiave non lo passa.
-- ⚠️ STABLE e non IMMUTABLE: to_char lo e'. Nessun SET: il
--   planner la espande in linea.
-- ⚠️ I suffissi (#CMP:<componente> del kit, #RET:<...> della
--   rettifica, #STO[:<n>] dello storno) li aggiunge chi scrive quella riga, alla chiave
--   che riceve da qui.
-- =========================================================
SELECT p_sorgente || ':' || p_uid
       || COALESCE(':R:' || p_riga::text, '')
       || COALESCE(':A:' || p_articolo::text, '')
       || COALESCE(':D:' || to_char(p_dal, 'YYYY-MM-DD'), '');
$function$

COMMENT ON FUNCTION script.fn_segment_key(p_sorgente character varying, p_uid text, p_riga bigint, p_dal date, p_articolo uuid)
IS 'La chiave d''idempotenza del push verso la commessa: <sorgente>:<uid>[:R:<riga>][:A:<articolo>][:D:<AAAA-MM-DD>], col codice della sorgente come prefisso. p_dal e'' il giorno d''inizio di cio'' che la riga addebita (il pezzo di canone, l''addebito una tantum di un contratto): due pezzi che cominciano nello stesso mese hanno chiavi diverse. p_articolo e'' l''articolo di cio'' che si addebita quando nessuna riga del documento lo dice (la quota fissa del listino di un contratto); la chiave scrive ogni pezzo che riceve. E'' il solo costruttore della chiave: nessun chiamante ne compone un pezzo a mano; i suffissi (#CMP:<componente>, #RET:<...>, #STO[:<n>]) li aggiunge chi scrive la riga. LANGUAGE sql STABLE senza SET: si espande in linea.';
```

</div>

---
{% include-markdown "signature-core.md" %}
