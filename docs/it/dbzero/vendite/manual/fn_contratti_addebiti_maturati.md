## Documentazione Concettuale – Funzione `vendite.fn_contratti_addebiti_maturati(...)`

> **Ultimo aggiornamento**: 17 dicembre 2026

> **Vedi anche**
>
[vendite.fn_list_contratti_da_pushare](/dbzero/vendite/manual/fn_list_contratti_da_pushare) — il push: tiene le righe senza scarto
> [vendite.vw_dash_fatturazione_contratti](/dbzero/vendite/manual/vw_dash_fatturazione_contratti) — la dashboard: le conta tutte e due
> [vendite.fn_canone_periodi](/dbzero/vendite/funzioni/fn_canone_periodi) — i periodi del canone
> [vendite.fn_listino_periodicita_articolo](/dbzero/vendite/manual/fn_listino_periodicita_articolo) — la periodicità di una quota fissa, kit compresi
> [vendite.fn_contratto_kit_componenti](/dbzero/vendite/manual/fn_contratto_kit_componenti) — i componenti (e il prezzo) del kit non negoziato
> [Guida dei contratti §4-bis](/guide/gestione-contratti#4-bis-come-il-contratto-si-addebita-una-tantum-e-canoni) — la stessa regola, per chi non sviluppa

---
### 🎯 Scopo Principale

Gli **addebiti maturati** dei contratti ATTIVO e CESSATO a questo giro e non ancora in commessa,
**con gli scartati** e il motivo (`scarto`). È la **sede unica** della regola del push dei
contratti (dal 2026-10-31, `20261031-02`), letta da due posti:

* il push ([`fn_list_contratti_da_pushare`](/dbzero/vendite/manual/fn_list_contratti_da_pushare)),
  che tiene le righe con `scarto` NULL;
* la dashboard ([`vw_dash_fatturazione_contratti`](/dbzero/vendite/manual/vw_dash_fatturazione_contratti)),
  che conta le une e le altre: «c'è da mandare» e «c'è qualcosa che non può partire».

Il corpo era quello del lister: è diventato una funzione a sé perché la dashboard non ne
scrivesse una copia.

---

### Parametri

| Parametro | Default | Effetto |
| --- | --- | --- |
| `p_competenza_mese` | NULL | il giro di quel mese: la data del giro è la sua fine; NULL = oggi aziendale |
| `p_billing_account_id` | NULL | solo i contratti di quel billing account |
| `p_contratto_id` | NULL | un contratto solo; `<= 0` → `E_PUSH_SORGENTE_ID_INVALIDO` |

Gli stati letti sono quelli di emissione e di cessazione del vocabolario
([`script.fn_stato_emissione_id`](/dbzero/script/funzioni/fn_stato_emissione_id),
[`script.fn_stato_cessazione_id`](/dbzero/script/funzioni/fn_stato_cessazione_id); oggi `ATTIVO` e
`CESSATO`). Se il vocabolario non ne marca uno → `E_CONFIG_MANCANTE` (fino al 31-10-2026 `E_CODICE`).

---

### Chi si addebita (le fonti)

| Fonte | Ramo | Note |
| --- | --- | --- |
| riga ADESIONE o AGGIUNTA una tantum | 0 | contratti ATTIVO, una volta, competenza = `valido_dal` |
| riga ADESIONE o AGGIUNTA a canone | 1 | |
| riga OVERRIDE a canone **su una quota fissa** | 1 | prende il posto della quota; altrove l'OVERRIDE è solo il prezzo del cliente e non si addebita |
| quota fissa del listino | 1 | le quote di ogni versione, da [`fn_listino_quote_fisse`](/dbzero/vendite/funzioni/fn_listino_quote_fisse), ciascuna per i periodi in cui la versione vale: articolo di tipologia `e_quota_fissa`, **nessuna** riga del contratto sullo stesso articolo (un'eccezione la sostituisce, l'ESCLUSIONE la toglie). Quantità 1. La riga di listino, oppure il **kit**: un composito di quota fissa coi componenti attivi nella versione (il kit sul listino non ha una riga), nell'unità del kit. Periodicità dalla sede, [`fn_listino_periodicita_articolo`](/dbzero/vendite/manual/fn_listino_periodicita_articolo). Se l'erogazione di default non è CANONE, esce con lo scarto `QUOTA_FISSA_SENZA_CANONE` |

L'ESCLUSIONE non si addebita mai. ORARIO e CONSUMO non escono: aspettano le loro sorgenti.

---

### I periodi del canone

* I pezzi li calcola [`vendite.fn_canone_periodi`](/dbzero/vendite/funzioni/fn_canone_periodi): mese
  di partenza della testata, periodi dal giorno 1, il periodo incompleto in proporzione (i mesi
  interi a mesi, il mese a metà a giorni), spezzatura al 31/12.
* **Anticipato o normale:** `coalesce(generazione_canone della riga, della testata)`.
  `INIZIO_PERIODO` = il pezzo esce appena comincia; `FINE_PERIODO` = appena finisce, rispetto alla
  data del giro.
* **Che cosa manca:** il cammino dei periodi è di
  [`fn_contratto_canone_pezzi`](/dbzero/vendite/funzioni/fn_contratto_canone_pezzi). Parte dall'inizio
  del contratto e salta i giorni già coperti dai pezzi addebitati **di quella fonte** (righe
  positive, NORMALE, non annullate, senza `#STO`). Un buco fra due pezzi addebitati torna quindi a
  uscire, e un giro rifatto non rimanda niente.
* **Ogni periodo legge il listino al suo inizio:** la versione
  ([`fn_listino_versione_alla_data`](/dbzero/vendite/funzioni/fn_listino_versione_alla_data): la fissata
  a prezzi bloccati, altrimenti quella in vigore quel giorno), se la quota fissa c'è, e con quale
  periodicità. Il periodo cominciato finisce com'era; se la periodicità cambia, i periodi nuovi si
  contano dal giorno dopo.
* **Quantità:** a quantità fissa `round(quantità × frazione, 6)`; a durata i giorni del pezzo
  (`GIORNO`) o i mesi (`MESE`: frazione × mesi del periodo).
* **Prezzo:** della riga (OVERRIDE, AGGIUNTA: `prezzo_bloccato`), o del listino del contratto
  all'inizio del pezzo con la variazione globale (ADESIONE, quota fissa). Lo dà
  [`fn_resolve_prezzo_listino_v2_esito`](/dbzero/vendite/manual/fn_resolve_prezzo_listino_v2_esito) col
  **contratto esplicito**: lo sconto è quello di questo contratto, anche CESSATO o con un altro
  contratto sulla stessa utility; un articolo che il suo listino non ha esce con uno scarto suo (sotto), mai col prezzo di un altro listino.
* **Periodicità diversa dal listino:** sull'ADESIONE vale quella della riga, e il prezzo si converte
  ([`fn_prezzo_listino_a_periodicita`](/dbzero/vendite/manual/fn_prezzo_listino_a_periodicita)). `prezzo_base_snapshot` resta il prezzo del listino, e il
  `meta` nomina il suo periodo in `periodicita_listino`.
* **Il kit non negoziato** (quota fissa di un kit, ADESIONE su un kit, una tantum o canone): la
  somma prezzo × coefficiente dei componenti del listino alla data del pezzo (per la una tantum
  `valido_dal`), da [`fn_contratto_kit_componenti`](/dbzero/vendite/manual/fn_contratto_kit_componenti).
  Senza componenti, o con un componente senza prezzo, il pezzo esce `SENZA_PREZZO`. Il prezzo di
  ogni componente lo dice il resolver nel contesto del padre: oggi senza variazione globale
  (`LISTINO_BUNDLE`). La funzione non ricopia la regola: se cambia, cambia nel resolver.
* **Competenza:** `competenza_mese` = mese del giro; `competenza_dal/al` = il pezzo;
  `data_attivita` = il suo inizio.

---

### Gli storni

Un pezzo addebitato che va oltre `valido_al` si storna per la parte non goduta, al prezzo
addebitato, una riga per ogni riga addebitata (anche i componenti di un kit). La fine si può
spostare finché il contratto è ATTIVO, quindi lo storno è la **differenza**:

```text
round(addebitato × rapporto, 6) − addebitato − già stornato
```

Le righe si leggono dalle attività addebitate, e ciascuna si misura col **suo** pezzo: date, periodicità e
mese di partenza scritti nel suo `meta`, non quelli che il listino ha oggi. Così si storna anche una quota
uscita dal listino, o che ha cambiato periodicità.

Il rapporto è giorni (o frazione) con la fine di oggi su quelli addebitati. Il risultato è negativo
se la fine arretra, positivo se avanza o sparisce (si riaddebita). Ogni rettifica ha la sua
chiave: `<base>#STO` la prima, `#STO:2`, `#STO:3` … le successive, prima dell'eventuale `#CMP`.
Le rettifiche già scritte si riconoscono da `#STO` e da `meta.storno_di_attivita_id`. Quelle
annullate non contano nella somma ma contano nel numero, perché la chiave resta occupata nella
commessa.

---

### Gli scartati (`scarto`)

| `scarto` | Ramo | Quando | Colonne |
| --- | --- | --- | --- |
| `SENZA_PERIODICITA` | 3 | una fonte a canone senza periodicità: la quota fissa del listino (riga o kit). Sulla riga del contratto la periodicità è obbligatoria dal 2026-11-01 (`chk_contrighe_canone_periodicita`): il ramo resta per la quota del listino | una riga per fonte, senza pezzo: competenza, chiave e quantità NULL |
| `QUOTA_FISSA_SENZA_CANONE` | 3 | una quota fissa del listino la cui erogazione di default non è CANONE: non si addebita da sé. L'erogazione la dice il catalogo, che può cambiare dopo l'attivazione del listino | come sopra |
| `DURATA_SENZA_CALENDARIO` | 3 | una fonte a durata su un'unità senza `conta_dal_calendario` | come sopra |
| `LISTINO_MANCANTE` | 3 | il contratto segue un listino che il primo giorno del periodo non ha una versione in vigore. Esce per le quote fisse e per le ADESIONE; le righe col prezzo del contratto si addebitano lo stesso | una riga per tratto scoperto: `competenza_dal` il primo giorno, `competenza_al` l'ultimo, NULL se aperto |
| `LISTINO_MANCANTE` | 0 | la una tantum di un'ADESIONE, se il listino non ha una versione a `valido_dal` | la riga intera, prezzo NULL |
| `ARTICOLO_NON_A_LISTINO` | 0, 1 | la versione c'è ma non ha più l'articolo dell'ADESIONE. Una quota fissa tolta invece non esce, e non è uno scarto | il pezzo intero, prezzo NULL |
| `SENZA_PREZZO` | 0, 1 | l'articolo c'è, ma senza prezzo alla data | il pezzo intero, prezzo NULL |

Quale dei tre motivi sul prezzo lo dice
[`fn_contratto_prezzo_scarto`](/dbzero/vendite/funzioni/fn_contratto_prezzo_scarto). Un periodo col listino
mancante non si perde: quando una versione copre il suo primo giorno, esce.

Fra due righe di listino sullo stesso articolo vince quella con la periodicità.

Una quota fissa senza periodicità, o non più a canone, su un listino attivo nasce solo dal
catalogo: l'attivazione della versione la rifiuta
([`script.fn_check_versione_listino_attivabile`](/dbzero/script/manual/fn_check_versione_listino_attivabile),
motivo 3) e fuori dalla bozza la periodicità non si toglie
([`vendite.listini_righe`](/dbzero/vendite/manual/listini_righe)). Gli scarti restano perché il
catalogo può cambiare dopo.

---

### Che cosa non esce

* le righe già inviate: `script.fn_get_stato_push_segment(segment_key) <> 'LIBERA'` (vede anche i
  componenti `#CMP`);
* le quantità a zero.

Gli scartati del ramo 3 escono sempre.

---

### Sicurezza

`SECURITY INVOKER`: la vista della dashboard è `security_invoker` e la legge l'app. EXECUTE a
`zeroerp_app`, tolto a PUBLIC.

Brief: `brief-db-contratto-righe-periodiche-in-commessa` (§6.12, §6.13, §7.7 L14). Test:
`db/pgtap/vendite/test-push-contratto-canoni-v1.sql`,
`test-vw-dash-contratti-giudizio-v1.sql`, `test-listino-kit-e-periodicita-v1.sql`,
`test-canoni-sconto-e-periodicita-v1.sql`, `test-contratto-segue-listino-v1.sql`,
`test-contratto-prezzi-bloccati-v1.sql`.

{% include-markdown "signature-core.md" %}
