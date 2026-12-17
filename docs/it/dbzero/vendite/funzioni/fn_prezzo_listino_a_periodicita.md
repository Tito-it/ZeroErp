{% include-markdown "it/dbzero/vendite/manual/fn_prezzo_listino_a_periodicita.md" %}
# ⚙️ Funzione `fn_prezzo_listino_a_periodicita`

```sql
CREATE FUNCTION fn_prezzo_listino_a_periodicita(p_prezzo numeric, p_listino_versione_id bigint, p_articolo_id uuid, p_periodicita_riga character varying, p_tipo_erogazione character varying, p_fonte_quantita_attesa character varying)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_prezzo_listino_a_periodicita(p_prezzo numeric, p_listino_versione_id bigint, p_articolo_id uuid, p_periodicita_riga character varying, p_tipo_erogazione character varying, p_fonte_quantita_attesa character varying)
 RETURNS numeric
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 SELECT COALESCE(( SELECT round(((fn_prezzo_listino_a_periodicita.p_prezzo * (riga.mesi)::numeric) / (voce.mesi)::numeric), 10) AS round
            FROM ((((config.periodicita riga
              JOIN config.periodicita voce ON (((voce.codice)::text = (vendite.fn_listino_periodicita_articolo(fn_prezzo_listino_a_periodicita.p_listino_versione_id, fn_prezzo_listino_a_periodicita.p_articolo_id))::text)))
              JOIN catalogo.articoli a ON ((a.id = fn_prezzo_listino_a_periodicita.p_articolo_id)))
              LEFT JOIN catalogo.unita_misura um ON ((um.id = a.uom_id)))
              LEFT JOIN catalogo.uom_tipi ut ON ((ut.id = um.tipo_uom_id)))
           WHERE (((riga.codice)::text = (fn_prezzo_listino_a_periodicita.p_periodicita_riga)::text) AND ((riga.codice)::text <> (voce.codice)::text) AND ((fn_prezzo_listino_a_periodicita.p_tipo_erogazione)::text = 'CANONE'::text) AND ((fn_prezzo_listino_a_periodicita.p_fonte_quantita_attesa)::text IS DISTINCT FROM 'DURATA'::text) AND (((ut.codice)::text IS DISTINCT FROM 'TEMPO'::text) OR (um.conta_dal_calendario IS NOT NULL)))), p_prezzo) AS "coalesce";
END

COMMENT ON FUNCTION vendite.fn_prezzo_listino_a_periodicita(p_prezzo numeric, p_listino_versione_id bigint, p_articolo_id uuid, p_periodicita_riga character varying, p_tipo_erogazione character varying, p_fonte_quantita_attesa character varying)
IS 'Il prezzo di una voce di listino portato alla periodicita'' della riga di contratto o di offerta che la prende (ADESIONE): prezzo x mesi della riga / mesi del listino (config.periodicita.mesi), a 10 decimali. La periodicita'' del listino la dice vendite.fn_listino_periodicita_articolo, il kit compreso. Rende il prezzo com''e'' se le due periodicita'' coincidono o una manca, se la riga non e'' a canone, se la quantita'' e'' a DURATA (il lister conta gia'' i mesi o i giorni) e se l''unita'' dell''articolo e'' di tempo ma non si conta dal calendario (le ore: la quantita'' della riga dice gia'' quante nel suo periodo). Sede unica: la leggono il resolver col contratto esplicito (vendite.fn_resolve_prezzo_listino_v2_esito), i componenti del kit (vendite.fn_contratto_kit_componenti) e l''anteprima delle righe (vendite.fn_documento_righe_preview). SECURITY INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
