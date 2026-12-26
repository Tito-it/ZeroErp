{% include-markdown "it/dbzero/script/manual/fn_livello_arriva_al_minimo.md" %}
# ⚙️ Funzione `fn_livello_arriva_al_minimo`

```sql
CREATE FUNCTION fn_livello_arriva_al_minimo(p_livello config.livello_accesso, p_livello_minimo config.livello_accesso)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_livello_arriva_al_minimo(p_livello config.livello_accesso, p_livello_minimo config.livello_accesso)
 RETURNS boolean
 LANGUAGE plpgsql
 IMMUTABLE
AS $function$
-- Scopo: dire se un livello di accesso (di un'area o di un oggetto) arriva al
--   minimo che un'azione di processo o un verbo dichiara.
-- ⛔ L'enum config.livello_accesso e' ordinato TUTTO < LETTURA < BLOCCATO:
--   «arriva al minimo» e' livello <= minimo.
-- ⭐ Minimo BLOCCATO = nessun tetto: ogni livello arriva, anche quello
--   chiuso. Non e' un ramo a parte, e' lo stesso confronto.
-- NULL da qualunque parte vale no (fail-closed), anche senza tetto.
BEGIN
    RETURN COALESCE(p_livello <= p_livello_minimo, false);
END;
$function$

COMMENT ON FUNCTION script.fn_livello_arriva_al_minimo(p_livello config.livello_accesso, p_livello_minimo config.livello_accesso)
IS 'Regola pura: true se un livello di accesso arriva al minimo richiesto. ⛔ L''enum livello_accesso e'' ordinato TUTTO < LETTURA < BLOCCATO: arriva se livello <= minimo. Un minimo BLOCCATO dichiara nessun tetto: ogni livello arriva, anche quello chiuso. NULL da qualunque parte -> false (fail-closed), anche senza tetto. Sede unica del confronto: la chiamano script.fn_get_permessi_effettivi_azioni per il tetto d''area di un''azione (il livello dell''area contro config.azioni_processo.livello_minimo_area; da li'' script.fn_check_azione_processo, script.fn_get_user_actions_map e il pannello permessi), i guard script.fn_guard_livello e script.fn_guard_livello_area (il livello dell''oggetto o dell''area contro il minimo del verbo), la fixture dbops.fn_pgtap_concedi_azione e il pannello permessi del backend. IMMUTABLE, INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
