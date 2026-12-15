{% include-markdown "it/dbzero/pagamenti/manual/fn_get_saldi_rate_con_ipotesi.md" %}
# ⚙️ Funzione `fn_get_saldi_rate_con_ipotesi`

```sql
CREATE FUNCTION fn_get_saldi_rate_con_ipotesi(p_scadenza_ids bigint[], p_escludi_contabile_riga_id bigint, p_righe_ipotetiche jsonb)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.fn_get_saldi_rate_con_ipotesi(p_scadenza_ids bigint[], p_escludi_contabile_riga_id bigint, p_righe_ipotetiche jsonb)
 RETURNS TABLE(scadenza_id bigint, saldo numeric, in_lavorazione numeric, incassato numeric, has_movimenti boolean)
 LANGUAGE sql
 STABLE
AS $function$
-- Scopo: IL NUCLEO set-based dei saldi delle rate, con l'IMPUTAZIONE
--        derivata dei movimenti e delle righe senza rata, e con le righe
--        che chi chiede sta per scrivere.
-- Regole: array obbligatorio; si leggono TUTTE le rate dei documenti
--         coinvolti (il piano intero) e si restituiscono le chieste;
--         FIFO per data_scadenza fino a capienza, l'ultima assorbe;
--         il verso e' quello del documento; nessuna scrittura.
-- p_righe_ipotetiche: array di (fattura_id, scadenza_id o null, importo),
--         contate fra le righe in lavorazione come se fossero gia'
--         scritte; NULL = nessuna ipotesi.
WITH
-- 1) i documenti delle rate chieste
docs AS (
    SELECT DISTINCT s.fattura_id
      FROM vendite.fatture_scadenze s
     WHERE s.id = ANY (p_scadenza_ids)
),
-- 2) TUTTE le rate di quei documenti, in ordine di imputazione
rate AS (
    SELECT s.id, s.fattura_id, s.importo,
           row_number() OVER (PARTITION BY s.fattura_id
                              ORDER BY s.data_scadenza, s.numero_rata, s.id) AS rn,
           count(*)     OVER (PARTITION BY s.fattura_id)                    AS n_rate,
           sign(sum(s.importo) OVER (PARTITION BY s.fattura_id))             AS segno
      FROM vendite.fatture_scadenze s
     WHERE s.fattura_id IN (SELECT d.fattura_id FROM docs d)
),
-- 3) cio' che e' REGISTRATO: per rata (scadenza_id) e senza rata (NULL)
mov AS (
    SELECT m.fattura_id, m.scadenza_id,
           SUM(m.importo) AS movimenti,
           SUM(m.importo) FILTER (
               WHERE c.id IS NOT NULL
                 AND c.is_fondo_fattura IS FALSE
                 AND c.is_compensazione IS FALSE) AS incassato,
           count(*) AS n
      FROM pagamenti.vendite_movimenti m
      LEFT JOIN pagamenti.centri_riscossione c ON c.id = m.centro_riscossione_id
     WHERE m.attivo IS TRUE
       AND m.fattura_id IN (SELECT d.fattura_id FROM docs d)
       AND (p_escludi_contabile_riga_id IS NULL
            OR m.contabile_riga_id IS DISTINCT FROM p_escludi_contabile_riga_id)
     GROUP BY m.fattura_id, m.scadenza_id
),
-- 4) cio' che e' DICHIARATO: righe postabili sotto testata non finale. Lo stato
--    della distinta si legge fuori dalla row security: chi vede la riga dalla
--    sola fattura non vede la distinta, e lo spazio sembrerebbe libero;
--    piu' le righe IPOTETICHE: cio' che chi chiede sta per scrivere
lav AS (
    SELECT x.fattura_id, x.scadenza_id,
           SUM(x.importo) AS in_lavorazione
      FROM (
    SELECT cr.fattura_id, cr.scadenza_id, cr.importo
      FROM pagamenti.vendite_contabili_righe cr
      JOIN pagamenti.vendite_contabili_righe_stati st ON st.id = cr.stato_id
     CROSS JOIN LATERAL script.fn_get_contabile_stato_origine(cr.contabile_id) co
      JOIN pagamenti.vendite_contabili_stati cs       ON cs.id = co.stato_id
     WHERE cr.attivo IS TRUE
       AND st.is_postabile IS TRUE
       AND cs.is_final IS NOT TRUE
       AND cr.fattura_id IN (SELECT d.fattura_id FROM docs d)
       AND (p_escludi_contabile_riga_id IS NULL
            OR cr.id <> p_escludi_contabile_riga_id)
    UNION ALL
    SELECT h.fattura_id, h.scadenza_id, h.importo
      -- Tipi NUDI: l'elenco di colonne di una funzione non ammette %TYPE.
      FROM jsonb_to_recordset(p_righe_ipotetiche)
           AS h(fattura_id bigint, scadenza_id bigint, importo numeric)
     WHERE p_righe_ipotetiche IS NOT NULL
       AND h.fattura_id IN (SELECT d.fattura_id FROM docs d)
           ) x
     GROUP BY x.fattura_id, x.scadenza_id
),
-- 5) la base per rata: diretti, non-imputato del documento (in unita'
--    positive, col verso del documento), capienza del primo stadio
base AS (
    SELECT r.id, r.fattura_id, r.importo, r.rn, r.n_rate, r.segno,
           COALESCE(mr.movimenti, 0)                AS mov_diretti,
           COALESCE(mr.incassato, 0)                AS inc_diretti,
           (mr.n IS NOT NULL)                       AS ha_diretti,
           COALESCE(lr.in_lavorazione, 0)           AS lav_diretta,
           COALESCE(md.movimenti, 0)                AS u_mov_raw,
           COALESCE(md.incassato, 0)                AS u_inc_raw,
           r.segno * COALESCE(md.movimenti, 0)      AS u_mov,
           r.segno * COALESCE(ld.in_lavorazione, 0) AS u_lav,
           GREATEST(r.segno * (r.importo - COALESCE(mr.movimenti, 0)), 0) AS cap1
      FROM rate r
      LEFT JOIN mov mr ON mr.scadenza_id = r.id
      LEFT JOIN lav lr ON lr.scadenza_id = r.id
      LEFT JOIN mov md ON md.fattura_id = r.fattura_id AND md.scadenza_id IS NULL
      LEFT JOIN lav ld ON ld.fattura_id = r.fattura_id AND ld.scadenza_id IS NULL
),
-- 6) primo stadio: i movimenti senza rata, FIFO fino a capienza
st1 AS (
    SELECT b.*,
           COALESCE(sum(b.cap1) OVER (PARTITION BY b.fattura_id ORDER BY b.rn
                                      ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING), 0) AS cap1_prima
      FROM base b
),
st1b AS (
    SELECT s.*,
           CASE
               -- verso contrario al documento: tutto sulla prima, resta visibile
               WHEN s.u_mov < 0     THEN CASE WHEN s.rn = 1 THEN s.u_mov ELSE 0 END
               -- l'ultima assorbe l'eccedenza: Σ rate = documento
               WHEN s.rn = s.n_rate THEN GREATEST(s.u_mov - s.cap1_prima, 0)
               ELSE LEAST(GREATEST(s.u_mov - s.cap1_prima, 0), s.cap1)
           END AS take1
      FROM st1 s
),
-- 7) secondo stadio: le righe senza rata, sullo spazio che resta
st2 AS (
    SELECT s.*,
           s.segno * s.take1 AS imputato_mov,
           GREATEST(s.segno * (s.importo - s.mov_diretti - s.segno * s.take1 - s.lav_diretta), 0) AS cap2
      FROM st1b s
),
st2b AS (
    SELECT s.*,
           COALESCE(sum(s.cap2) OVER (PARTITION BY s.fattura_id ORDER BY s.rn
                                      ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING), 0) AS cap2_prima
      FROM st2 s
),
st2c AS (
    SELECT s.*,
           CASE
               WHEN s.u_lav < 0     THEN CASE WHEN s.rn = 1 THEN s.u_lav ELSE 0 END
               WHEN s.rn = s.n_rate THEN GREATEST(s.u_lav - s.cap2_prima, 0)
               ELSE LEAST(GREATEST(s.u_lav - s.cap2_prima, 0), s.cap2)
           END AS take2
      FROM st2b s
)
SELECT s.id                                                       AS scadenza_id,
       s.importo - s.mov_diretti - s.imputato_mov                 AS saldo,
       s.lav_diretta + s.segno * s.take2                          AS in_lavorazione,
       s.inc_diretti
         + CASE WHEN s.u_mov_raw <> 0
                THEN round(s.imputato_mov * s.u_inc_raw / s.u_mov_raw, 6)
                ELSE 0 END                                        AS incassato,
       (s.ha_diretti OR s.imputato_mov <> 0)                      AS has_movimenti
  FROM st2c s
 WHERE s.id = ANY (p_scadenza_ids);
$function$

COMMENT ON FUNCTION pagamenti.fn_get_saldi_rate_con_ipotesi(p_scadenza_ids bigint[], p_escludi_contabile_riga_id bigint, p_righe_ipotetiche jsonb)
IS 'IL NUCLEO dei saldi delle rate: la formula scritta una volta, in forma set-based, per N rate, con in piu'' le righe IPOTETICHE, cioe'' cio'' che chi chiede sta per scrivere. p_righe_ipotetiche e'' un array jsonb di oggetti con fattura_id, scadenza_id (o null) e importo: si contano fra le righe in lavorazione, dirette o imputate come le altre. NULL = nessuna ipotesi, ed e'' la chiamata di pagamenti.fn_get_saldi_rate, la porta per tutti gli altri lettori. Le ipotesi servono a chi deve sapere quanto spazio ci sara'' prima di scrivere, con la stessa risposta che il guard della rata dara'' dopo: pagamenti.fn_get_ripensamento_fuori_capienza. STABLE e LANGUAGE sql, INVOKER: non solleva, e somma le righe che chi legge vede. Lo stato della loro distinta viene da script.fn_get_contabile_stato_origine, fuori dalla row security: la riga vista dalla sola fattura conta come le altre.';
```

</div>

---
{% include-markdown "signature-core.md" %}
