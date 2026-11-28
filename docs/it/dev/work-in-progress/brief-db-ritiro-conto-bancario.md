# Brief DB — Il conto bancario chiuso si ritira

## ⏭️ Chi riparte — aggiornato al 2026-11-28

**Riparte: Tid**, con le decisioni di §3. Il brief è **aperto, non iniziato**: nessuno sviluppo, nessun range di
changeSet. Nasce da D-BV-0 **A** di [brief-db-block-attivo-e-validita](../work-done/2026/brief-db-block-attivo-e-validita.md)
(Tid, 2026-11-28): un conto che un legame, anche chiuso, nomina non si spegne, ed è il modello; quello che manca è il
ritiro.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | Le decisioni D-RC-1 … D-RC-4 | §3 | — |
| 2 | sessione DB | L'analisi sul catalogo: le figlie del conto, i lettori del conto «da proporre», le guide | §2 | 1, il via |
| 3 | sessione DB | Il giro: pgTAP rosso, changeSet, prova sullo scratch, guide | — | 2, range |
| 4 | Tid | Apply e pgTAP, commit | — | 3 |
| 5 | team BE/FE | La richiesta al BE (il gesto di ritiro, il picker, il codice del rifiuto) | — | 4 |
| 6 | sessione DB | Archiviazione in `work-done/` | — | 4, 5 |

**Decisioni aperte di Tid:** D-RC-1 … D-RC-4.
**Da committare:** questo brief, nato il 2026-11-28.

> **Brief vicini verificati:** [brief-db-revisione-anagrafiche](brief-db-revisione-anagrafiche.md) (T8a, i conti
> bancari, chiuso il 2026-11-27: non tratta il ritiro, e la revisione ha già in coda T12, T3, T10, T11; Tid ha scelto
> un brief a parte, 2026-11-28); [brief-incassi-riconciliazione-rate-promemoria](brief-incassi-riconciliazione-rate-promemoria.md)
> (legge i conti per gli incassi, non ne tocca il ciclo di vita; il ritiro che nomina è di `STORNATA`, un altro
> catalogo).
> **Guide verificate** (`scripts/guide_coinvolte.py` su `anagrafiche.conti_bancari`, `soggetti_conti_bancari`,
> `soggetti_ruoli_conti_bancari`, 2026-11-28): [gestione-conti-bancari](../../guide/gestione-conti-bancari.md)
> **indietro per costruzione** (dice «un conto chiuso non si ritira»: si riscrive col giro);
> [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md) da leggere al primo giro;
> [uso di obsoleto](../../guide/uso-di-obsoleto.md) è la ricetta che il giro applica (§«Dove è applicato» si aggiorna).

## 1. Il caso

Un conto che la banca ha chiuso è ancora nominato dai legami storici, dai pagamenti, dai mandati. Per il modello di
`attivo` non si spegne: spento vuol dire «non esiste più», e la storia lo nomina (guida «uso di obsoleto»). Ma
`anagrafiche.conti_bancari` non ha un ritiro (colonne lette sul catalogo il 2026-11-28: nessuna `obsoleto_dal`,
nessuna data di chiusura). Il risultato: il conto chiuso resta acceso e proponibile per un legame nuovo, e l'unico
gesto che l'operatore trova, lo spegnimento, è respinto (`E_ATTIVO_BLOCK_CHILDREN_EXIST`).

Il ritiro c'è già, generico, su dodici cataloghi: la colonna `obsoleto_dal`, il lookup che la rileva da solo
(`dbops.fn_get_lookup_codici`, `includi_obsoleti`), il guard sulle figlie
(`dbops.trgfn_child_requires_non_obsolete_parent`, `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA`). Con la colonna sul padre il
BLOCK dell'automazione ATTIVO risponde già `E_ATTIVO_BLOCK_SI_RITIRA`, col campo sulla data.

## 2. Da analizzare prima di proporre

* le figlie di `conti_bancari` (legami del soggetto e del ruolo, canali d'incasso, mandati, pagamenti): quali sono
  «uso nuovo», che il ritiro deve fermare, e quali storia, che deve lasciar passare;
* i lettori che **scelgono** un conto (`script.fn_get_conto_bancario_predefinito`, `vw_conti_bancari_per_ruolo`, il
  picker): un conto ritirato non si propone, e un predefinito ritirato non deve essere la risposta;
* un conto è un'**entità** (IBAN unico nel sistema), non una voce di catalogo: la ricetta vale, ma il lookup generico
  forse non è la sua porta;
* la riapertura: un conto ritirato per errore si riporta in uso togliendo la data, come gli altri cataloghi.

## 3. Le decisioni attese

* **D-RC-1** — la forma: `obsoleto_dal` sul conto, come i cataloghi (proposta), oppure una data di chiusura propria
  del conto bancario;
* **D-RC-2** — che cosa ferma il ritiro: un legame nuovo verso un conto ritirato (proposta); e un canale d'incasso o
  un mandato nuovi?
* **D-RC-3** — i legami **in corso** quando il conto si ritira: restano come sono (proposta: il ritiro non riscrive la
  storia, e il guard scatta solo sulle righe nuove), oppure si chiudono alla data;
* **D-RC-4** — chi ritira: il verbo e il permesso (una scrittura = un verbo, guida dei permessi §7.4-7.5).
