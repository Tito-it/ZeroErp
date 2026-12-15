{% include-markdown "it/dbzero/pagamenti/manual/fn_get_eccedenze_fatture.md" %}
# ⚙️ Funzione `fn_get_eccedenze_fatture`

```sql
CREATE FUNCTION fn_get_eccedenze_fatture(p_fattura_ids bigint[])
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.fn_get_eccedenze_fatture(p_fattura_ids bigint[])
 RETURNS TABLE(fattura_id bigint, saldo numeric, eccedenza numeric, eccedenza_disponibile numeric, chi_e_in_credito text)
 LANGUAGE sql
 STABLE
AS $function$
-- Scopo: per N documenti, quanto e' entrato (o uscito) oltre il dovuto,
--        quanto di quello non ha ancora una decisione confermata, e chi
--        e' in credito.
WITH saldi AS MATERIALIZED (
    SELECT s.fattura_id,
           s.saldo,
           -- Il residuo non va nel verso del totale: lo ha attraversato, o il
           -- totale e' zero e qualunque residuo e' di troppo. Un totale che
           -- manca non e' un totale a zero: il documento non e' calcolato.
           CASE WHEN s.saldo <> 0 AND sign(s.saldo) <> sign(f.totale_a_pagare)
                THEN abs(s.saldo)
                ELSE 0
           END AS eccedenza
      FROM pagamenti.fn_get_saldi_fatture(p_fattura_ids) s
      JOIN vendite.fatture f ON f.id = s.fattura_id
),
righe AS MATERIALIZED (
    SELECT r.fattura_id, r.importo, r.fondo_source_id
      FROM pagamenti.fn_get_righe_in_lavorazione(p_fattura_ids) r
),
impegni AS (
    SELECT r.fattura_id, r.importo
      FROM righe r
    UNION ALL
    -- Il riporto confermato impegna la sorgente appena il fondo e' assegnato;
    -- quando il fondo ha la sua riga in lavorazione, lo dice la riga.
    SELECT fs.fattura_sorgente_id, fs.importo
      FROM vendite.fatture_fondi_fattura_source fs
     WHERE fs.fattura_sorgente_id = ANY (p_fattura_ids)
       AND fs.stato = 'ASSEGNATO'
       AND fs.attivo IS TRUE
       AND NOT EXISTS (SELECT 1 FROM righe r WHERE r.fondo_source_id = fs.id)
),
impegnato AS (
    SELECT i.fattura_id, sum(abs(i.importo)) AS importo
      FROM impegni i
      JOIN saldi s ON s.fattura_id = i.fattura_id
     WHERE sign(i.importo) = sign(s.saldo)
     GROUP BY i.fattura_id
)
SELECT s.fattura_id,
       s.saldo,
       s.eccedenza,
       GREATEST(s.eccedenza - COALESCE(i.importo, 0), 0) AS eccedenza_disponibile,
       CASE WHEN s.eccedenza = 0 THEN NULL
            WHEN s.saldo < 0     THEN 'CLIENTE'
            ELSE                      'AZIENDA'
       END::text                                         AS chi_e_in_credito
  FROM saldi s
  LEFT JOIN impegnato i ON i.fattura_id = s.fattura_id;
$function$

COMMENT ON FUNCTION pagamenti.fn_get_eccedenze_fatture(p_fattura_ids bigint[])
IS 'L''eccedenza di N documenti, la sede unica della regola. eccedenza = il residuo in valore assoluto quando non va nel verso del totale: ha cambiato segno, oppure il totale e'' zero e ogni residuo e'' di troppo; zero altrimenti, e zero se il totale manca. La regola non nomina ne'' fattura ne'' nota di credito, e vale per tutte e due. eccedenza_disponibile = l''eccedenza meno cio'' che e'' gia'' impegnato nello stesso verso del residuo, mai sotto zero: le righe in lavorazione (pagamenti.fn_get_righe_in_lavorazione) e i fondi fattura ASSEGNATO della sorgente che non hanno ancora una riga in lavorazione. Un importo dichiarato nel verso opposto non la aumenta. chi_e_in_credito lo dice il segno del residuo: negativo CLIENTE, positivo AZIENDA, NULL senza eccedenza. saldo viene da pagamenti.fn_get_saldi_fatture. La legge pagamenti.vw_eccedenze_da_sistemare. p_fattura_ids e'' obbligatorio: NULL da'' zero righe. STABLE, LANGUAGE sql, INVOKER: non solleva, e conta cio'' che chi legge vede.';
```

</div>

---
{% include-markdown "signature-core.md" %}
