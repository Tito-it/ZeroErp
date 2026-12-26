{% include-markdown "it/dbzero/config/manual/fn_email_bozza_annulla.md" %}
# ⚙️ Funzione `fn_email_bozza_annulla`

```sql
CREATE FUNCTION fn_email_bozza_annulla(p_email_outbox_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.fn_email_bozza_annulla(p_email_outbox_id bigint)
 RETURNS text[]
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: il gesto «annulla la bozza». Ritorna i percorsi dei file da cancellare.
DECLARE
    v_chi      text := 'config.fn_email_bozza_annulla';  -- un nome: nessuna colonna
    v_utente   config.user_emittenti_fiscali.auth_user_id%TYPE;
    v_bozza    config.email_outbox%ROWTYPE;
    -- NUDI di proposito: %TYPE[] non e' valido; valori di email_allegato.file_path.
    v_tolti    text[];
    v_liberi   text[];
BEGIN
    -- 0) Il permesso.
    v_utente := script.fn_utente_di_sessione(v_chi);
    PERFORM script.fn_guard_azione(v_utente, 'invia_email');

    -- 1) La bozza, bloccata.
    v_bozza := config.fn_email_bozza_prendi(p_email_outbox_id, v_chi);

    -- 2) Gli allegati della bozza si tolgono PRIMA di annullarla: dopo, il
    --    guard degli allegati non lo ammette piu'. Le copie rimaste sulle
    --    righe del registro sono storia, e restano.
    WITH tolti AS (
        DELETE FROM config.email_allegato a
         WHERE a.email_outbox_id = v_bozza.id
           AND a.email_log_id IS NULL
        RETURNING a.file_path)
    SELECT array_agg(DISTINCT t.file_path) FILTER (WHERE t.file_path IS NOT NULL)
      INTO v_tolti
      FROM tolti t;

    -- 3) L'annullo.
    UPDATE config.email_outbox o
       SET stato = 'CANCELLED'
     WHERE o.id = v_bozza.id;

    -- 4) I file che nessuna riga cita piu': gli altri servono ancora alla
    --    storia di un invio.
    SELECT array_agg(p.percorso ORDER BY p.percorso)
      INTO v_liberi
      FROM unnest(v_tolti) AS p(percorso)
     WHERE NOT EXISTS (SELECT 1
                         FROM config.email_allegato x
                        WHERE x.file_path = p.percorso);

    RETURN COALESCE(v_liberi, ARRAY[]::text[]);
END
$function$

COMMENT ON FUNCTION config.fn_email_bozza_annulla(p_email_outbox_id bigint)
IS 'Verbo: annulla una bozza di mail. Toglie gli allegati della bozza e la porta a CANCELLED, nella stessa transazione; le copie degli allegati legate alle righe del registro (gli invii gia'' tentati) restano, sono storia. Ritorna i percorsi dei file caricati che nessuna riga cita piu'': chi chiama li cancella dallo storage dopo il commit; un file ancora citato da un invio non e'' nell''elenco. Una bozza senza destinatario si annulla. Solo in bozza: E_EMAIL_BOZZA_NOT_FOUND se non c''e'' o non si vede, E_EMAIL_NON_BOZZA se la mail e'' in invio, partita o gia'' annullata. Permesso: l''azione invia_email. INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
