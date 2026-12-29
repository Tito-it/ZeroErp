# API Matrice utility / tipi di listino (Django)

## Scopo
Leggere e configurare quali tipi di listino ammette ogni utility: la matrice
`config.listini_tipologie_utilities`. Un'utility senza tipi ammessi non può avere listini.

## Contesto
- App Django: `apps.config`; frontend: Amm. Software, Matrici, scheda «Utility/Tipi di listino».
- Tutti gli endpoint sono riservati al `SUPER_ADMIN` (`AdminAPIView`).
- ⛔ La tabella è in sola lettura per l'applicazione. La scrive il verbo
  [config.fn_imposta_tipo_listino_utility](/dbzero/config/manual/fn_imposta_tipo_listino_utility), che
  legge l'utente dalla sessione e chiede a sua volta il `SUPER_ADMIN`.
- Non è una lista configurabile: è una matrice limitata dal catalogo, consegnata intera.

## Input

| Metodo | Path | Descrizione |
|---|---|---|
| GET | `/api/v1/config/utilities-tipi-listino/` | Tutte le coppie utility / tipo di listino in uso |
| PUT | `/api/v1/config/utilities-tipi-listino/<utility_id>/<tipologia_id>/` | Ammette o spegne la coppia |

Corpo della PUT, con la sola chiave ammessa:

```json
{ "attivo": true }
```

`attivo` è un booleano JSON obbligatorio. La PUT crea la coppia se manca; ripeterla con lo stesso
stato non cambia niente.

## Output

La GET risponde `{"data": {"count": N, "results": [...]}}`, senza paginazione, per utility e poi
nell'ordine dei tipi. La PUT risponde la coppia riletta, nella stessa forma:

| Campo | Significato |
|---|---|
| `utility_id`, `utility_codice`, `utility_descrizione` | L'utility |
| `tipologia_id`, `tipologia_codice`, `tipologia_descrizione` | Il tipo di listino |
| `id` | La riga della matrice; `null` se la coppia non è mai stata scritta |
| `attivo` | `true` = ammessa. `false` anche per una coppia mai scritta |
| `nata_dal_seed` | La coppia l'ha proposta il programma. Resta `true` anche dopo una modifica |
| `listini_count` | Quanti listini usano la coppia, **fra quelli che chi chiama vede** |

⚠️ `listini_count` segue la RLS di `vendite.listini`: con un'azienda di lavoro scelta conta i soli
listini di quell'azienda.

## Regole
- Un tipo di listino ritirato non compare: il DB non lo lascia ritirare finché un'utility lo ammette.
- Spegnere una coppia in uso è ammesso. I listini e le righe che ci sono restano; un listino nuovo, e
  una riga nuova di offerta o di contratto con un articolo di quel tipo, sono rifiutati.
- Una coppia proposta dal programma e poi modificata non riceve più gli aggiornamenti del programma.

## Codici errore

| Codice | HTTP | Quando |
|---|---|---|
| `E_CONFIG_VALIDATION` | 400 | Corpo fuori contratto: `attivo` assente, non booleano, chiavi in più |
| `E_CONFIG_MATRICE_NOT_FOUND` | 404 | Utility o tipo di listino inesistenti |
| `E_CONFIG_MATRICE_DUPLICATA` | 409 | Due richieste insieme sulla stessa coppia mai scritta |
| `E_ATTIVO_PADRE_NON_ATTIVO` | 409 | Si ammette un tipo di listino ritirato |
| `E_ACCESSO_RISERVATO_ADMIN` | 403 | Chi chiama non è `SUPER_ADMIN` (dalla view) |
| `E_PERMESSO_NEGATO` | 403 | Lo stesso rifiuto, dal verbo del DB |

`E_LISTINO_TIPOLOGIA_UTILITY_IMMUTABILE`, `E_SEED_COLONNA_DEL_SOFTWARE` e
`E_SEED_RIGA_NON_CANCELLABILE` proteggono la tabella nel DB, ma da questi endpoint non si raggiungono:
la coppia sta nel percorso, e non c'è una cancellazione.

## Dipendenze DB
- `config.listini_tipologie_utilities`, `config.utilities`, `config.listini_tipologie`
- `config.vw_listini_tipologie_utilities_seed` (il segno del seed)
- `config.fn_imposta_tipo_listino_utility` (la scrittura)
- `vendite.listini` (il conteggio)
