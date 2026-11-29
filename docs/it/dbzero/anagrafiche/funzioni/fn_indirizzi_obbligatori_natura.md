{% include-markdown "it/dbzero/anagrafiche/manual/fn_indirizzi_obbligatori_natura.md" %}
# ⚙️ Funzione `fn_indirizzi_obbligatori_natura`

```sql
CREATE FUNCTION fn_indirizzi_obbligatori_natura(p_tipo_soggetto_dettaglio_id bigint, p_oggi date)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_indirizzi_obbligatori_natura(p_tipo_soggetto_dettaglio_id bigint, p_oggi date)
 RETURNS TABLE(tipo_indirizzo_id integer, ripiego_tipo_indirizzo_id integer)
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 SELECT m.tipo_indirizzo_id,
         CASE
             WHEN ((m.fallback_tipo_indirizzo_id IS NOT NULL) AND (m.fallback_tipo_indirizzo_id <> m.tipo_indirizzo_id) AND anagrafiche.fn_tipo_indirizzo_ammesso_per_natura(fn_indirizzi_obbligatori_natura.p_tipo_soggetto_dettaglio_id, m.fallback_tipo_indirizzo_id, fn_indirizzi_obbligatori_natura.p_oggi)) THEN m.fallback_tipo_indirizzo_id
             ELSE NULL::integer
         END AS "case"
    FROM config.tipi_soggetto_dettaglio_tipi_indirizzo m
   WHERE ((m.tipo_soggetto_dettaglio_id = fn_indirizzi_obbligatori_natura.p_tipo_soggetto_dettaglio_id) AND m.obbligatorio AND anagrafiche.fn_tipo_indirizzo_ammesso_per_natura(fn_indirizzi_obbligatori_natura.p_tipo_soggetto_dettaglio_id, m.tipo_indirizzo_id, fn_indirizzi_obbligatori_natura.p_oggi))
   ORDER BY m.tipo_indirizzo_id;
END

COMMENT ON FUNCTION anagrafiche.fn_indirizzi_obbligatori_natura(p_tipo_soggetto_dettaglio_id bigint, p_oggi date)
IS 'Il requisito degli indirizzi obbligatori della natura, il giorno dato: una riga per ogni riga di config.tipi_soggetto_dettaglio_tipi_indirizzo della natura col flag obbligatorio il cui tipo la natura ammette quel giorno (anagrafiche.fn_tipo_indirizzo_ammesso_per_natura), col tipo richiesto (tipo_indirizzo_id) e il ripiego che lo sostituisce (ripiego_tipo_indirizzo_id). Il ripiego vale solo se e'' un tipo diverso che la natura ammette quel giorno; altrimenti e'' NULL e la riga chiede il solo tipo. Una riga spenta o scaduta non chiede niente, nemmeno il ripiego: la matrice e'' una sola (non e'' il comportamento del ruolo, che legge due matrici). Natura NULL: nessuna riga. Ordinata per tipo richiesto. Sede unica del requisito del layer SOGGETTO, gemella di anagrafiche.fn_indirizzi_obbligatori_ruolo: la leggono anagrafiche.fn_indirizzi_obbligatori_mancanti_soggetto e anagrafiche.fn_tipo_indirizzo_obbligatorio_per_natura. STABLE, SECURITY INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
