{% include-markdown "it/dbzero/script/manual/fn_validita_finita.md" %}
# ⚙️ Funzione `fn_validita_finita`

```sql
CREATE FUNCTION fn_validita_finita(p_valido_al date)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_validita_finita(p_valido_al date)
 RETURNS boolean
 LANGUAGE sql
 STABLE PARALLEL SAFE
BEGIN ATOMIC
 SELECT ((p_valido_al IS NOT NULL) AND (p_valido_al < script.fn_data_operativa()));
END

COMMENT ON FUNCTION script.fn_validita_finita(p_valido_al date)
IS 'Building block: la validita'' e'' FINITA, cioe'' la sua fine (valido_al) c''e'' ed e'' passata alla data operativa (script.fn_data_operativa). Il giorno della fine e'' ancora dentro: una validita'' che finisce oggi non e'' finita. Falso se la fine manca (validita'' aperta): mai NULL, quindi NOT script.fn_validita_finita(x) e'' il filtro «non ancora finita». Non dice se la validita'' e'' cominciata. Sede unica del predicato per le versioni di listino: la leggono lo stato visibile (vendite.fn_listino_versione_stato_visibile), vendite.fn_listino_versione_ferma e le check, i guard e i lettori del listino. SECURITY INVOKER, STABLE, BEGIN ATOMIC.';
```

</div>

---
{% include-markdown "signature-core.md" %}
