# API legami fattura — che cosa la trattiene (Django)

> **Ultimo aggiornamento**: 25 dicembre 2026

## Scopo

Dire **che cosa è attaccato a una fattura, chi lo disfa e se ferma** un'uscita dal lotto o il recupero del suo
numero. Sola lettura, per l'assistenza: alimenta la scheda «Legami» del `FatturaDrawer`.

⛔ Non è `/passaggi/` (da quale documento nasce) né `/giornale/` (che cosa le è successo).

## Contesto

Nasce con K-3 di
[brief-db-fattura-numerata-non-inviata-storia](../../../dev/work-done/2026/brief-db-fattura-numerata-non-inviata-storia.md) §7.

View: `ApiFatturaLegami` (`apps.vendite.api.fatture_views`) → service `get_fattura_legami`
(`apps.vendite.services.vendite_service`) → `VenditeRepository.list_fattura_legami`.

⚠️ Non passa da `build_legami_view`: quella fabbrica legge `vendite.fn_documento_legami` per la conferma
dell'annullo degli altri documenti, con un'altra forma.

## Input

- Metodo: `GET`
- Path: `/api/v1/vendite/fatture/<fattura_id>/legami/`
- Header: `Authorization: Bearer <access_token>`
- Nessun query param: la risposta è la mappa intera, senza pagine né filtri.

## Output

- `200`:

```json
{
  "data": {
    "fattura_id": 81407,
    "legami": 1,
    "fermano_pulizia": 1,
    "fermano_recupero": 0,
    "righe": [
      {
        "tipo": "PDF", "famiglia": "ATTO_DI_PASSO", "descrizione": "…",
        "tabella": "documenti.documenti_generati", "record_id": 7748, "tramite_id": null,
        "stato": "GENERATO",
        "controparte_fattura_id": null, "controparte_numero_documento": null,
        "controparte_stato": null, "nel_gruppo": false,
        "chi_disfa": "RECUPERO", "come_si_disfa": "…",
        "ferma_pulizia": true, "ferma_recupero": false
      }
    ]
  },
  "meta": { "request_id": "…" }
}
```

- `400`: `E_VENDITE_VALIDATION` — `fattura_id` non positivo
- `403`: area `vendite` BLOCCATA, oppure oggetto `vendite.fattura` bloccato
- `404`: `E_FATTURA_NON_TROVATA` — inesistente **oppure fuori scope emittente**

## Regole

- ⛔ **La regola è del DB.** `ferma_pulizia` e `ferma_recupero` arrivano da `vendite.fn_fatture_legami`, che le legge
  dal vocabolario `vendite.tipi_legami_fattura`. Backend e frontend non le ricavano da `chi_disfa` e non tengono un
  elenco dei tipi: un tipo nuovo compare da sé. I due contatori contano le risposte arrivate.
- **Il cancello è la testata.** La funzione legge sotto la RLS: su una fattura fuori perimetro risponderebbe «nessun
  legame». Il service legge prima la testata e si ferma col 404.
- **Un gruppo di una fattura.** `nel_gruppo` è sempre falso: ogni controparte risulta fuori.
- `controparte_numero_documento` è il solo campo aggiunto dal backend, dalla sede unica del formato
  (`vendite.fn_numero_documento_fattura`). È `null` se la controparte non è numerata o non si vede.
- Il frontend raggruppa per tipo e risposta, e mette prima ciò che ferma.

## Dipendenze DB

| Oggetto | Ruolo |
| --- | --- |
| `vendite.fn_fatture_legami` | un ramo per ogni tipo di legame, `SECURITY INVOKER` |
| `vendite.tipi_legami_fattura` | il vocabolario: descrizione, chi disfa, come |
| `vendite.fatture` | il cancello, e il numero della controparte |
