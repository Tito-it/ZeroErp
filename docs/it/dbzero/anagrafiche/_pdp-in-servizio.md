### 🔌 L'istanza, il suo PDP e il suo servizio

> **Ultimo aggiornamento**: 26 dicembre 2026

Cinque regole tengono insieme un'istanza, il punto di prelievo su cui sta e i servizi che riceve. Ognuna ha
una funzione che la giudica e i trigger che le passano le righe da giudicare.

| La regola | Chi la giudica | Il rifiuto |
| --- | --- | --- |
| su un PDP staccato o dismesso non nasce una fornitura | `anagrafiche.fn_guard_pdp_in_servizio` | `E_PDP_FUORI_SERVIZIO` |
| un'istanza con un cliente non cambia PDP e non lo perde | `anagrafiche.fn_guard_istanza_pdp_con_cliente` | `E_ISTANZA_PDP_CON_CLIENTE` |
| un'istanza fittizia ha billing account di un solo servizio | `anagrafiche.fn_guard_istanza_fittizia_una_utility` | `E_ISTANZA_FITTIZIA_PIU_UTILITY` |
| un'istanza ha un solo billing account per servizio | `anagrafiche.fn_guard_istanza_conto_gia_presente` | `E_ISTANZA_CONTO_GIA_PRESENTE` |
| un PDP ha un solo cliente alla volta | `anagrafiche.fn_guard_pdp_libero_nel_periodo` | `E_PDP_OCCUPATO` |

#### Su un PDP fuori servizio non nasce una fornitura

Lo stato del PDP (`config.stati_pdp`) dice se il punto è in esercizio (`ESE`), staccato (`DTEC`) o
dismesso (`DISM`). Gli ultimi due li decide la rete, e su un punto così non comincia niente di nuovo:

* un'**istanza** non nasce su quel PDP e non ci passa (`anagrafiche.trgfn_istanze_utilities_guard_pdp_in_servizio`,
  campo `pdp_id`);
* un **cliente** non nasce su quel PDP, non ci passa, e non si attiva né si riattiva: il passaggio ad
  attivo da uno stato che non è attivo né in richiesta di sospensione
  (`anagrafiche.trgfn_clienti_guard_pdp_in_servizio`). Il PDP del cliente è la copia di quello della sua
  istanza: alla nascita e al cambio il rifiuto parla del campo `istanza_utility_id`, che è ciò che chi scrive
  ha scelto; all'attivazione, del campo `stato_cliente_id`.

⭐ **La fornitura che c'è resta.** Il guard giudica ciò che comincia, non ciò che dura: un PDP che diventa
staccato non tocca le istanze e i clienti che ha, e un cliente attivo o sospeso continua il suo ciclo di
vita. Per la stessa ragione un cliente che nasce già chiuso o annullato passa: racconta una fornitura
passata, e non occupa il punto da oggi in poi.

Senza PDP il guard tace: l'istanza senza punto e il cliente manuale non hanno niente da giudicare.

#### Un'istanza con un cliente non cambia PDP

Il PDP del cliente è una copia di quello dell'istanza, e la catena delle istanze sul PDP si fa dai
clienti: un'istanza che porta via il suo cliente su un altro punto sposterebbe una fornitura da un luogo
fisico a un altro, e la storia di due PDP. Un'istanza che ha **almeno un cliente**, in qualunque stato, non
cambia PDP e non lo perde (`E_ISTANZA_PDP_CON_CLIENTE`, campo `pdp_id`): la fornitura su un altro punto è
un'istanza nuova.

Passano il **primo PDP** di un'istanza nata senza, e ogni cambio su un'istanza senza clienti. Quando
un'istanza con clienti riceve il suo primo PDP, la copia sui clienti si riallinea da sé, e la catena del
PDP li accoglie (la scrive `anagrafiche.trgfn_istanze_utilities_ricalcola_catena`).

Il guard gira coi privilegi del proprietario: un cliente di un'altra azienda, che chi scrive non vede,
tiene l'istanza sul suo PDP come uno visibile.

#### Un'istanza fittizia ha un solo servizio

La catena delle istanze fittizie si tiene per chiave soggetto, servizio e azienda, e un'istanza ha un
solo precedente: un'istanza fittizia con billing account di due servizi starebbe in due catene. Il
database rifiuta quindi il secondo servizio su un'istanza fittizia, e il secondo servizio nasce su
un'istanza nuova, come fa già la creazione manuale.

* Alla **nascita del billing account** (`anagrafiche.trgfn_billing_account_guard_fittizia_una_utility`): basta
  la nascita, perché istanza e servizio di un billing account non cambiano dopo (`E_BA_ISTANZA_IMMUTABILE`).
* Quando un'istanza vera **diventa fittizia** (`anagrafiche.trgfn_istanze_utilities_guard_fittizia_una_utility`):
  un'istanza vera può avere più servizi, e non entra fra le fittizie finché ne ha più d'uno.

Il controllo conta anche i billing account di un'altra azienda, che chi scrive non vede: per questo gira
coi privilegi del proprietario. Un'istanza vera, o che non esiste, non si giudica. Il rifiuto porta il
codice dell'istanza.

#### Un'istanza ha un solo billing account per servizio, un PDP un solo cliente alla volta

Le due regole le garantisce un vincolo (`uq_billing_instance_utility`, `ex_clienti_no_overlap_stesso_pdp`), che resta per due
scritture contemporanee. Prima del vincolo parla un guard, perché chi scrive sappia **quale** riga lo ferma: il billing account
da indicare, o il cliente che occupa il punto in quei giorni.

* Il billing account si controlla alla nascita, dopo che il soggetto è quello dell'istanza
  (`anagrafiche.trgfn_billing_account_guard_conto_gia_presente`, campo `istanza_utility_id`).
* Il punto si controlla quando il cliente nasce, cambia PDP o cambia periodo (`anagrafiche.trgfn_clienti_guard_pdp_libero`). Il
  campo è `istanza_utility_id`; se cambia solo il periodo, la data che lo cambia.

I guard girano coi privilegi del proprietario: la riga di un'altra azienda ferma come una visibile, ma chi non la vede legge
solo `E_MODIFICA_RISERVATA_AMMINISTRATORE`. Anche un secondo cliente sullo stesso billing account trova il punto occupato, se i
periodi si toccano. Dove il punto non c'è lo ferma `uq_clienti_billing_account`.

#### Quando scattano

I controlli scattano alla scrittura, non alla conferma: il rifiuto arriva all'istruzione che lo causa.
Sull'istanza, il controllo del PDP con cliente parla subito dopo la forma del codice e le colonne ferme,
quello del PDP fuori servizio per ultimo prima della scrittura; il controllo del servizio unico viene dopo la
scrittura, prima del ricalcolo della catena. Sul cliente, il controllo del PDP fuori servizio viene dopo la
copia del PDP dall'istanza, e quello del PDP occupato subito dopo.

#### I test

* `db/pgtap/anagrafiche/test-pdp-in-servizio-e-occupazione-v1.sql` — l'istanza e il cliente attivo che non
  nascono su un PDP dismesso, il cliente che nasce chiuso e passa, il sospeso che non si riattiva su un PDP
  staccato.
* `db/pgtap/anagrafiche/test-catena-istanze-v1.sql` — l'istanza con cliente che non cambia PDP, il primo PDP che
  passa e si copia sul cliente, la seconda utility rifiutata su un'istanza fittizia e l'istanza vera con due
  utility che non diventa fittizia.
* `backend/apps/anagrafiche/tests/db/test_istanza_fittizia_una_utility_db.py` — il rifiuto del secondo servizio
  arriva all'operatore come conflitto col suo codice, lungo il percorso della creazione del cliente.
* `db/pgtap/anagrafiche/test-cliente-chiusura-inclusiva-e-nascita-v1.sql` (6, 14-18) — il PDP occupato: alla nascita e al
  cambio di data, con la frase e il campo.
* `db/pgtap/rls/test-rls-rifiuti-altra-azienda-v1.sql` (16-28) — il billing account che c'è già e il PDP occupato, propri e di
  un'altra azienda.
