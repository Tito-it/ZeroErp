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
--         nel verso del documento: per data_scadenza fino a capienza,
--         l'ultima assorbe; nel verso contrario: dalla piu' vecchia fra
--         le rate oltre il dovuto, il resto sulla prima. Nessuna scrittura.
WITH
-- 1) i documenti delle rate chieste
docs AS (
    SELECT DISTINCT s.fattura_id
      FROM vendite.fatture_scadenze s
     WHERE s.id = ANY (p_scadenza_ids)
),
-- 2) TUTTE le rate di quei documenti, in ordine di imputazione. Il verso e'
--    quello del documento; un piano che somma a zero prende il positivo.
rate AS (
    SELECT s.id, s.fattura_id, s.importo,
           row_number() OVER (PARTITION BY s.fattura_id
                              ORDER BY s.data_scadenza, s.numero_rata, s.id) AS rn,
           count(*)     OVER (PARTITION BY s.fattura_id)                    AS n_rate,
           COALESCE(NULLIF(sign(sum(s.importo) OVER (PARTITION BY s.fattura_id)), 0), 1) AS segno
      FROM vendite.fatture_scadenze s
     WHERE s.fattura_id IN (SELECT d.fattura_id FROM docs d)
),
-- 3) registrato e dichiarato, per rata e senza rata: la stessa base del
--    nucleo del documento
importi AS MATERIALIZED (
    SELECT i.*
      FROM pagamenti.fn_get_importi_fatture(
               ARRAY(SELECT d.fattura_id FROM docs d),
               p_escludi_contabile_riga_id,
               p_righe_ipotetiche) i
),
-- 4) la base per rata: i diretti, e il non imputato del documento in unita'
--    positive (col verso del documento). spazio1: quanto manca alla rata
--    coi soli movimenti diretti; negativo = pagata oltre il dovuto
base AS (
    SELECT r.id, r.fattura_id, r.importo, r.rn, r.n_rate, r.segno,
           COALESCE(ir.movimenti, 0)                AS mov_diretti,
           COALESCE(ir.incassato, 0)                AS inc_diretti,
           COALESCE(ir.n_movimenti, 0)              AS n_diretti,
           COALESCE(ir.in_lavorazione, 0)           AS lav_diretta,
           COALESCE(iu.movimenti, 0)                AS u_mov_raw,
           COALESCE(iu.incassato, 0)                AS u_inc_raw,
           COALESCE(iu.n_movimenti, 0)              AS n_senza_rata,
           r.segno * COALESCE(iu.movimenti, 0)      AS u_mov,
           r.segno * COALESCE(iu.in_lavorazione, 0) AS u_lav,
           r.segno * (r.importo - COALESCE(ir.movimenti, 0)) AS spazio1
      FROM rate r
      LEFT JOIN importi ir ON ir.fattura_id = r.fattura_id AND ir.scadenza_id = r.id
      LEFT JOIN importi iu ON iu.fattura_id = r.fattura_id AND iu.scadenza_id IS NULL
),
-- 5) primo stadio: i movimenti senza rata
st1 AS (
    SELECT b.*,
           COALESCE(sum(GREATEST(b.spazio1, 0))  OVER prima, 0)  AS cap1_prima,
           COALESCE(sum(GREATEST(-b.spazio1, 0)) OVER prima, 0)  AS ecc1_prima,
           sum(GREATEST(-b.spazio1, 0)) OVER (PARTITION BY b.fattura_id) AS ecc1_tot
      FROM base b
    WINDOW prima AS (PARTITION BY b.fattura_id ORDER BY b.rn
                     ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING)
),
st1b AS (
    SELECT s.*,
           CASE
               -- verso contrario: prima l'eccesso delle rate oltre il dovuto,
               -- dalla piu' vecchia; il resto sulla prima, e resta visibile
               WHEN s.u_mov < 0 THEN
                   - LEAST(GREATEST(- s.u_mov - s.ecc1_prima, 0), GREATEST(- s.spazio1, 0))
                   - CASE WHEN s.rn = 1 THEN GREATEST(- s.u_mov - s.ecc1_tot, 0) ELSE 0 END
               -- l'ultima assorbe l'eccedenza: la somma delle rate e' il documento
               WHEN s.rn = s.n_rate THEN GREATEST(s.u_mov - s.cap1_prima, 0)
               ELSE LEAST(GREATEST(s.u_mov - s.cap1_prima, 0), GREATEST(s.spazio1, 0))
           END AS take1
      FROM st1 s
),
-- 6) secondo stadio: le righe senza rata, con la stessa regola, su cio' che
--    resta dopo i movimenti e le righe dirette
st2 AS (
    SELECT s.*,
           s.segno * s.take1                                      AS imputato_mov,
           s.spazio1 - s.take1 - s.segno * s.lav_diretta          AS spazio2,
           sum(s.take1) OVER (PARTITION BY s.fattura_id ORDER BY s.rn) * s.segno AS imputato_cum
      FROM st1b s
),
st2b AS (
    SELECT s.*,
           COALESCE(sum(GREATEST(s.spazio2, 0))  OVER prima, 0)  AS cap2_prima,
           COALESCE(sum(GREATEST(-s.spazio2, 0)) OVER prima, 0)  AS ecc2_prima,
           sum(GREATEST(-s.spazio2, 0)) OVER (PARTITION BY s.fattura_id) AS ecc2_tot
      FROM st2 s
    WINDOW prima AS (PARTITION BY s.fattura_id ORDER BY s.rn
                     ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING)
),
st2c AS (
    SELECT s.*,
           CASE
               WHEN s.u_lav < 0 THEN
                   - LEAST(GREATEST(- s.u_lav - s.ecc2_prima, 0), GREATEST(- s.spazio2, 0))
                   - CASE WHEN s.rn = 1 THEN GREATEST(- s.u_lav - s.ecc2_tot, 0) ELSE 0 END
               WHEN s.rn = s.n_rate THEN GREATEST(s.u_lav - s.cap2_prima, 0)
               ELSE LEAST(GREATEST(s.u_lav - s.cap2_prima, 0), GREATEST(s.spazio2, 0))
           END AS take2
      FROM st2b s
)
SELECT s.id                                                       AS scadenza_id,
       s.importo - s.mov_diretti - s.imputato_mov                 AS saldo,
       s.lav_diretta + s.segno * s.take2                          AS in_lavorazione,
       -- La cassa senza rata segue l'imputazione, in proporzione. Si arrotonda
       -- il CUMULATO: cosi' la somma delle rate e' l'incassato del documento.
       -- Movimenti che si annullano fra loro non imputano niente: la loro cassa
       -- resta sulla prima rata.
       s.inc_diretti
         + CASE WHEN s.u_mov_raw <> 0
                THEN round(s.imputato_cum * s.u_inc_raw / s.u_mov_raw, 6)
                   - round((s.imputato_cum - s.imputato_mov) * s.u_inc_raw / s.u_mov_raw, 6)
                WHEN s.rn = 1 THEN s.u_inc_raw
                ELSE 0 END                                        AS incassato,
       (s.n_diretti > 0
        OR s.imputato_mov <> 0
        OR (s.rn = 1 AND s.n_senza_rata > 0 AND s.u_mov_raw = 0)) AS has_movimenti
  FROM st2c s
 WHERE s.id = ANY (p_scadenza_ids);
$function$

COMMENT ON FUNCTION pagamenti.fn_get_saldi_rate_con_ipotesi(p_scadenza_ids bigint[], p_escludi_contabile_riga_id bigint, p_righe_ipotetiche jsonb)
IS 'IL NUCLEO dei saldi delle rate: la formula scritta una volta, in forma set-based, per N rate, con in piu'' le righe IPOTETICHE, cioe'' cio'' che chi chiede sta per scrivere. Gli importi registrati e dichiarati vengono da pagamenti.fn_get_importi_fatture, la stessa base di pagamenti.fn_get_saldi_fatture: la somma delle rate di un documento e'' il saldo del documento, su ogni colonna. Cio'' che e'' senza rata si imputa: nel verso del documento per data di scadenza fino a capienza, e l''ultima rata assorbe l''eccedenza; nel verso contrario (un rimborso, una compensazione) si toglie prima l''eccesso delle rate pagate oltre il dovuto, dalla piu'' vecchia, e il resto va sulla prima. La regola e'' la stessa per i movimenti e, dopo di loro, per le righe in lavorazione. p_righe_ipotetiche e'' un array jsonb di oggetti con fattura_id, scadenza_id (o null) e importo, contati fra le righe in lavorazione; NULL = nessuna ipotesi, ed e'' la chiamata di pagamenti.fn_get_saldi_rate, la porta per tutti gli altri lettori. Le ipotesi servono a chi deve sapere quanto spazio ci sara'' prima di scrivere, con la stessa risposta che il guard della rata dara'' dopo: pagamenti.fn_get_ripensamento_fuori_capienza. STABLE e LANGUAGE sql, INVOKER: non solleva, e somma le righe che chi legge vede.';
```

</div>

---
{% include-markdown "signature-core.md" %}
