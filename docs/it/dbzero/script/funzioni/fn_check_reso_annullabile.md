{% include-markdown "it/dbzero/script/manual/fn_check_reso_annullabile.md" %}
# ⚙️ Funzione `fn_check_reso_annullabile`

```sql
CREATE FUNCTION fn_check_reso_annullabile(p_reso_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_check_reso_annullabile(p_reso_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: elencare i motivi che impediscono di ANNULLARE un reso.
--   Funzione PURA (fn_check_*): nessuna scrittura, nessun raise di dominio
--   salvo i due guard di chiamata (parametro, reso non letto).
-- Consumatori: vendite.fn_annulla_reso, che solleva il codice del primo
--   motivo, e script.fn_available_actions_reso, che spegne «Annulla» con
--   lo stesso primo motivo e mette l'array intero in `reasons`.
-- Ritorna: [] se annullabile; altrimenti array ORDINATO di
--   {codice, reason, reason_key, dettaglio, valori}.
-- Precedenza DICHIARATA: ri-spedito > accreditato > merce. E' l'ordine in
--   cui il verbo li incontrava; tutti e tre sono stati che cambiano (si
--   annulla l'accredito, si riporta la merce), quindi il pulsante resta a
--   video, grigio, col motivo.
DECLARE
    v_motivi      jsonb := '[]'::jsonb;
    v_trovato     boolean;
    v_sorgente_id config.sorgenti.id%TYPE;
    v_pos         record;
    v_primo       jsonb;
BEGIN
    IF p_reso_id IS NULL OR p_reso_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'script.fn_check_reso_annullabile',
            'E_VENDITE_CHIAMATA_NON_VALIDA',
            jsonb_build_object('detail', 'reso obbligatorio e maggiore di zero',
                               'p_reso_id', p_reso_id),
            NULL::uuid,
            'script.fn_check_reso_annullabile', 'p_reso_id (obbligatorio, maggiore di zero)');
    END IF;

    -- Il reso, sotto la RLS di chi chiama: «non trovato» vale anche
    -- «fuori perimetro», e le due risposte restano indistinguibili.
    SELECT true INTO v_trovato FROM vendite.resi r WHERE r.id = p_reso_id;
    IF NOT COALESCE(v_trovato, false) THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'script.fn_check_reso_annullabile', 'E_RESO_NOT_FOUND',
            jsonb_build_object('reso_id', p_reso_id),
            NULL::uuid, p_reso_id::text);
    END IF;

    -- MOTIVO 1 — ri-spedito: lo storno di una ri-spedizione emessa e'
    --   fuori perimetro.
    IF EXISTS (SELECT 1
                 FROM vendite.resi_righe_riconsegne rrr
                 JOIN vendite.resi_righe rr ON rr.id = rrr.resi_riga_id
                WHERE rr.reso_id = p_reso_id) THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_RESO_ANNULLO_CON_RICONSEGNE',
            'reason',     'RESO_RISPEDITO',
            'reason_key', 'vendite.reso.annulla_reason.rispedito',
            'dettaglio',  jsonb_build_object('reso_id', p_reso_id),
            'valori',     '[]'::jsonb);
    END IF;

    -- MOTIVO 2 — accreditato: si annulla prima l'accredito sulla riga. Si
    --   rifiuta, non si cascata: l'annullo dell'accredito chiede un motivo,
    --   e puo' essere ormai troppo tardi (E_ACCREDITO_ANNULLO_NON_AMMESSO).
    --   L'ESISTENZA della riga di ponte, non lo stato delle rettifiche.
    --   ⭐⚠️ VINCOLO RECIPROCO su tre posti (C-3): questo motivo,
    --   script.fn_check_rinuncia_reversibile e
    --   vendite.fn_annulla_accredito_riga_reso. Si auto-ripara solo
    --   perche' l'annullo dell'accredito CANCELLA le righe di ponte: se
    --   diventasse un soft-delete, questo ramo vieterebbe per sempre
    --   l'annullo di un reso ormai annullabile, in silenzio. I tre posti
    --   si cambiano insieme.
    IF EXISTS (SELECT 1
                 FROM vendite.resi_righe rr
                 JOIN vendite.resi_righe_accrediti a ON a.resi_riga_id = rr.id
                WHERE rr.reso_id = p_reso_id) THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_RESO_ANNULLO_CON_ACCREDITO',
            'reason',     'RESO_CON_ACCREDITI',
            'reason_key', 'vendite.reso.annulla_reason.con_accrediti',
            'dettaglio',  jsonb_build_object('reso_id', p_reso_id),
            'valori',     '[]'::jsonb);
    END IF;

    -- MOTIVO 3 — la merce che il reso ha caricato e' ancora li'? Lo storno
    --   esce dalle stesse posizioni dei carichi: si sommano per posizione i
    --   movimenti del reso (storni gia' fatti compresi), e la posizione deve
    --   avere adesso almeno quella merce. Il fisico, senza i blocchi: e'
    --   la domanda che la primitiva fa a uno storno. Una tipologia
    --   RESO_VENDITA assente non e' un motivo: la dice il verbo
    --   (E_CONFIG_MANCANTE).
    SELECT s.id INTO v_sorgente_id
      FROM config.sorgenti s
     WHERE s.codice_interno = 'RESO_VENDITA';
    IF v_sorgente_id IS NOT NULL THEN
        FOR v_pos IN
            SELECT m.magazzino_id, m.articolo_id, m.lotto_id, m.asset_id, m.ubicazione_id,
                   sum(m.qta) AS qta
              FROM magazzino.movimenti m
             WHERE m.sorgente_tipo_id = v_sorgente_id
               AND m.sorgente_id      = p_reso_id
             GROUP BY m.magazzino_id, m.articolo_id, m.lotto_id, m.asset_id, m.ubicazione_id
            HAVING sum(m.qta) > 0
             ORDER BY min(m.id)
        LOOP
            v_primo := script.fn_check_disponibilita_uscita(
                           p_magazzino_id   => v_pos.magazzino_id,
                           p_articolo_id    => v_pos.articolo_id,
                           p_qta_uscita     => v_pos.qta,
                           p_lotto_id       => v_pos.lotto_id,
                           p_asset_id       => v_pos.asset_id,
                           p_ubicazione_id  => v_pos.ubicazione_id,
                           p_ignora_blocchi => true) -> 0;
            IF v_primo IS NOT NULL THEN
                -- Il codice e' dell'annullo, i valori della disponibilita':
                -- «Articolo %s, magazzino %s: ci sono %s pezzi, l'annullo ne
                --  toglierebbe %s.». Il codice della primitiva resta in causa.
                v_motivi := v_motivi || script.fn_motivo_delegato(
                    v_primo,
                    jsonb_build_object('codice',     'E_RESO_ANNULLO_MERCE_USCITA',
                                       'reason',     'RESO_MERCE_USCITA',
                                       'reason_key', 'vendite.reso.annulla_reason.merce_uscita'),
                    jsonb_build_object('reso_id', p_reso_id,
                                       'magazzino_id', v_pos.magazzino_id,
                                       'articolo_id', v_pos.articolo_id,
                                       'causa', v_primo ->> 'codice'));
                EXIT;   -- la prima posizione basta: la frase parla di una
            END IF;
        END LOOP;
    END IF;

    RETURN v_motivi;
END;
$function$

COMMENT ON FUNCTION script.fn_check_reso_annullabile(p_reso_id bigint)
IS 'I motivi che impediscono di ANNULLARE un reso. Funzione PURA: torna [] se si puo'' annullare, altrimenti un array {codice, reason, reason_key, dettaglio, valori}, in quest''ordine: (1) una riga ha una ri-spedizione (E_RESO_ANNULLO_CON_RICONSEGNE, reason RESO_RISPEDITO); (2) una riga ha un accredito (E_RESO_ANNULLO_CON_ACCREDITO, reason RESO_CON_ACCREDITI); (3) la merce che il reso ha caricato non e'' piu'' tutta dove l''ha messa: i movimenti del reso sommati per posizione, contro il fisico che la posizione ha adesso, senza i blocchi, come per lo storno (E_RESO_ANNULLO_MERCE_USCITA, reason RESO_MERCE_USCITA, coi valori di script.fn_check_disponibilita_uscita; solo la prima posizione; nel dettaglio quello della primitiva, reso_id, magazzino_id, articolo_id, causa col codice della primitiva, riga_reason e riga_reason_key, da script.fn_motivo_delegato). Un reso senza carichi non ha motivi di merce, anche a magazzino ritirato. Chiavi i18n: vendite.reso.annulla_reason.{rispedito, con_accrediti, merce_uscita}. Lo stato e il permesso non sono qui: li dicono la matrice dei passaggi e il verbo. La leggono vendite.fn_annulla_reso, che solleva il primo motivo, e script.fn_available_actions_reso, che spegne «Annulla» col primo motivo e passa l''array in reasons. INVOKER e STABLE: un reso che non si legge solleva E_RESO_NOT_FOUND, mai [].';
```

</div>

---
{% include-markdown "signature-core.md" %}
