# Reset lotto fattura draft (Django)

## Scopo
Togliere una singola fattura da un lotto pre-fiscale (DRAFT o EMESSA), massivo o giornaliero.

## Contesto
Wrapper applicativo di `vendite.fn_elimina_fattura_da_lotto`, mantiene la logica critica in DB.

## Input
- `lotto_id`: id lotto (obbligatorio, > 0)
- `fattura_id`: id fattura (obbligatorio, > 0)

## Output
- Dict con: `updated_attivita`, `deleted_fatture`, `deleted_righe`, `riemesse_attivita`, `fatture_conservate`

## Regole
- Validazione `lotto_id` e `fattura_id`.
- Nessuna logica duplicata lato Python.

## Dipendenze DB
- `vendite.fn_elimina_fattura_da_lotto`
- `vendite.fn_fatture_da_conservare` (il conto di `fatture_conservate`, prima del verbo)

## Note di migrazione
- Wrapper Django introdotto per esporre l'azione in API senza duplicare la logica SQL.
