{% include-markdown "it/dbzero/script/manual/fn_codice_normalizzato.md" %}
# ⚙️ Funzione `fn_codice_normalizzato`

```sql
CREATE FUNCTION fn_codice_normalizzato(p_codice text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_codice_normalizzato(p_codice text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE PARALLEL SAFE STRICT
AS $function$
    -- La forma di un codice dell'operatore: senza spazi ai lati, in
    -- maiuscolo con la mappatura Unicode completa (ß -> SS).
    SELECT upper(btrim(p_codice) COLLATE pg_catalog.pg_unicode_fast);
$function$

COMMENT ON FUNCTION script.fn_codice_normalizzato(p_codice text)
IS 'La forma di un codice dell''operatore, in un posto solo: senza spazi ai lati e in maiuscolo, con la mappatura Unicode completa della collation pg_unicode_fast (SS per la ß tedesca, FI per la legatura fi), uguale su ogni macchina. La chiamano il trigger dell''automazione CODICE_MAIUSCOLO (script.trgfn_codice_maiuscolo), i guard di forma, le funzioni che cercano per codice e le ricerche esatte del backend: nessuno ricopia la formula. ⚠️ Il risultato puo'' essere piu'' lungo dell''ingresso: chi scrive lascia normalizzare al trigger, che lo rifiuta con E_CODICE_TROPPO_LUNGO_IN_MAIUSCOLO se supera la colonna; chi cerca la usa nella WHERE, non in una variabile ancorata a una colonna varchar(n), che darebbe 22001 invece di «non trovato». ⛔ Non ci si costruiscono indici: il risultato puo'' cambiare con le tabelle Unicode di una versione maggiore di PostgreSQL. Il valore e'' gia'' salvato normalizzato, e l''unicita'' sta sulla colonna. NULL resta NULL. IMMUTABLE, STRICT.';
```

</div>

---
{% include-markdown "signature-core.md" %}
