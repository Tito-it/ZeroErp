{% include-markdown "it/dbzero/magazzino/manual/fn_documento_interno_transizioni.md" %}
# ⚙️ Funzione `fn_documento_interno_transizioni`

```sql
CREATE FUNCTION fn_documento_interno_transizioni(p_stato_da text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION magazzino.fn_documento_interno_transizioni(p_stato_da text)
 RETURNS text[]
 LANGUAGE plpgsql
 IMMUTABLE
AS $function$
-- Scopo: la matrice degli stati dei documenti interni di magazzino
--   (inventari, rettifiche, trasferimenti: la stessa per le tre famiglie) —
--   quali destinazioni sono ammesse a partire da uno stato.
-- Lettori, e sono il motivo per cui esiste:
--   magazzino.trgfn_documento_interno_guard_transizione, che la fa
--   rispettare, e script.fn_available_actions_documento_interno, che ne
--   disegna i pulsanti; script.fn_magazzino_documenti_aperti la legge per
--   dire se un documento e' ancora aperto. Una regola, una sede: se
--   divergessero, l'operatore vedrebbe un bottone su un'azione che verra'
--   rifiutata (linee-guida-sql §12.1, «la terza via»).
-- Ritorna: le destinazioni ammesse; {} su uno stato terminale (POSTED,
--   CANCEL) e su uno stato che non esiste — chi chiama non deve
--   distinguere i due casi, perche' il cancello sui valori e' il CHECK
--   di tabella, non questa funzione.
-- Si annulla solo una bozza: da CONFIRM si riapre (DRAFT), poi si annulla.
-- ⚠️ POSTED e' nella matrice ed e' una transizione ammessa, ma NON e'
--   un'azione che si possa chiedere: la porta la apre solo l'operazione
--   (fn_posta_inventario / fn_posta_rettifica / fn_posta_trasferimento)
--   firmandosi con la GUC transazionale. Chi disegna i pulsanti lo esclude
--   e propone «registra» — vedi la capability.
BEGIN
    RETURN CASE p_stato_da
               WHEN 'DRAFT'   THEN ARRAY['CONFIRM', 'CANCEL']
               WHEN 'CONFIRM' THEN ARRAY['POSTED', 'DRAFT']
               ELSE '{}'::text[]     -- POSTED, CANCEL: terminali
           END;
END;
$function$

COMMENT ON FUNCTION magazzino.fn_documento_interno_transizioni(p_stato_da text)
IS 'La matrice degli stati dei documenti interni di magazzino, la stessa per le tre famiglie (inventari, rettifiche, trasferimenti): le destinazioni ammesse da uno stato. DRAFT -> {CONFIRM, CANCEL}; CONFIRM -> {POSTED, DRAFT} (riapri); POSTED e CANCEL -> {} (terminali). Si annulla solo una bozza: un confermato si riapre e poi si annulla. Uno stato sconosciuto torna {}: il cancello sui valori e'' il CHECK di tabella. IMMUTABLE: non legge niente, la matrice e'' una costante del modello. ⭐ Esiste per avere UNA sede: magazzino.trgfn_documento_interno_guard_transizione la fa rispettare, script.fn_available_actions_documento_interno disegna i pulsanti, script.fn_magazzino_documenti_aperti la legge per dire se un documento e'' ancora aperto (linee-guida-sql §12.2 punto 1). ⚠️ POSTED e'' ammesso ma non richiedibile: la porta la apre solo l''operazione con la GUC transazionale, quindi la capability lo esclude dalle azioni e propone «registra».';
```

</div>

---
{% include-markdown "signature-core.md" %}
