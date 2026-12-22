{% include-markdown "it/dbzero/script/manual/fn_validita_finita.md" %}
# ⚙️ Funzione `fn_validita_finita`

> ⚠️ **2 firme** con lo stesso nome: ognuna ha il suo blocco qui sotto, in ordine di argomenti.

## Firma `(p_valido_al date)`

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
 SELECT script.fn_validita_finita(p_valido_al, script.fn_data_operativa()) AS fn_validita_finita;
END

COMMENT ON FUNCTION script.fn_validita_finita(p_valido_al date)
IS 'Building block: la validita'' e'' FINITA, cioe'' la sua fine (valido_al) c''e'' ed e'' passata alla data operativa (script.fn_data_operativa). Il giorno della fine e'' ancora dentro: una validita'' che finisce oggi non e'' finita. Falso se la fine manca (validita'' aperta): mai NULL, quindi NOT script.fn_validita_finita(x) e'' il filtro «non ancora finita». Non dice se la validita'' e'' cominciata. Il predicato sta nel gemello script.fn_validita_finita(date, date), che questa chiama con la data operativa. Vale per ogni fine validita'' scritta come ultimo giorno valido: le versioni di listino (vendite.fn_listino_versione_stato_visibile, vendite.fn_listino_versione_ferma, le check, i guard e i lettori del listino) e i preventivi (script.fn_check_preventivo_accettabile, script.fn_check_preventivo_emettibile). In un filtro su molte righe la data operativa qui si calcola per riga: li'' si chiama il gemello con (SELECT script.fn_data_operativa()). SECURITY INVOKER, STABLE, BEGIN ATOMIC.';
```

</div>

## Firma `(p_valido_al date, p_alla date)`

```sql
CREATE FUNCTION fn_validita_finita(p_valido_al date, p_alla date)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_validita_finita(p_valido_al date, p_alla date)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE PARALLEL SAFE
BEGIN ATOMIC
 SELECT ((p_valido_al IS NOT NULL) AND (p_valido_al < p_alla));
END

COMMENT ON FUNCTION script.fn_validita_finita(p_valido_al date, p_alla date)
IS 'Building block: la validita'' e'' FINITA alla data p_alla, cioe'' la sua fine (p_valido_al) c''e'' ed e'' anteriore a p_alla. Il giorno della fine e'' ancora dentro: una validita'' che finisce il giorno p_alla non e'' finita. Falso se la fine manca (validita'' aperta). E'' la sede del predicato: script.fn_validita_finita(date) la chiama con la data operativa. Si chiama direttamente dove la data di riferimento va calcolata una volta per istruzione e non per riga, come nei verbi delle scadenze (vendite.fn_chiudi_preventivi_scaduti, vendite.fn_cessa_contratti_scaduti), che le passano (SELECT script.fn_data_operativa()). Con p_alla NULL risponde NULL: la data di riferimento e'' obbligatoria. SECURITY INVOKER, IMMUTABLE, BEGIN ATOMIC.';
```

</div>

---
{% include-markdown "signature-core.md" %}
