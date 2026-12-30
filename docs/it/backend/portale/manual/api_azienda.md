# API — L'azienda dell'area clienti

## Scopo

Dire alla barra in alto dell'area clienti **da quale azienda** si è entrati: il nome e il logo.

## Contesto

Due rotte di sola lettura su `PortaleAPIView`: JWT con una veste dell'area clienti. L'azienda è quella che concede
l'accesso alla veste della sessione (`script.fn_veste_della_sessione`): non si passa nella richiesta.

| Rotta | Rende |
| --- | --- |
| `GET /api/v1/portale/azienda/` | `{nome, immagine_sha256}`. `immagine_sha256` è l'impronta del logo, `null` se non c'è o se la veste non lo può vedere |
| `GET /api/v1/portale/azienda/logo/` | la miniatura PNG, con `ETag` e 304. Senza logo 404 `E_ANAG_NOT_FOUND` |

Il logo è l'immagine del soggetto dell'azienda (`anagrafiche.soggetti_immagini`): la carica un operatore, e qui si legge
soltanto. Chi la vede lo decide la row level security: oggi la veste `CLIENTE`. Il fornitore riceve il nome.

L'immagine del **proprio** soggetto è un'altra rotta, `GET /api/v1/anagrafiche/immagine-propria/`.
