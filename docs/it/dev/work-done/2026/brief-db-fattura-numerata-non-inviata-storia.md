# Brief DB — La fattura numerata e non ancora inviata: archivio dei giri chiusi

> **Ultima revisione: 2026-12-25.** Archivio dei giri chiusi del brief «La fattura numerata e non ancora inviata»,
> aperto il 2026-12-22. Il documento vivo, con chi riparte, il piano a spunta, le richieste ancora aperte alla
> sessione DB, il secondo giro (la strada A) e ciò che resta dichiarato, è
> [brief-db-fattura-numerata-non-inviata.md](../../work-in-progress/brief-db-fattura-numerata-non-inviata.md).
> Spostato dal documento vivo il 2026-12-24 (Tid), prima del passo 5, **senza riscrivere il contenuto**: i numeri
> dentro sono fatti datati, e una riga marcata «superato» resta com'era. Il 2026-12-25 (Tid) si è aggiunto, con la
> stessa regola, il passo 5: la richiesta al team BE/FE e il suo esito (§13).
>
> **Che cosa c'è qui**, con la **numerazione del documento vivo**, perché le testate dei changeSet, i pgTAP e le
> pagine `manual/` citano i paragrafi:
>
> * in testa, il racconto di «Chi riparte» giro per giro e le guide verificate com'erano in testata;
> * la regola e la forma della procedura di recupero (§2.2);
> * le decisioni D-2 … D-13, con le riscritture (§3);
> * il censimento, con C-1 … C-3 (§4);
> * il piano a spunta com'era al 2026-12-24, col dettaglio del primo pezzo, i legami della fattura, e del motivo
>   generico (§5);
> * la seconda analisi critica, S-1 … S-6 e S-8 (§6);
> * la richiesta al team BE/FE del primo pezzo, K-1 … K-4 (§7);
> * la domanda, con P-1 … P-5 e la sua verifica (§8), la richiesta K-5 … K-7 e l'esito del giro BE/FE (§9);
> * il passo 2, il permesso, la traccia e il vincolo del ponte, con Q-1 … Q-4, V-P2-1 e K-8 (§10);
> * il passo 3, il verbo, con R-1 … R-5, la verifica, l'esito dell'apply (§11.1 … §11.6) e la risalita dei motivi
>   con D-RC-1 (§11.7);
> * il passo 4, lo SDI e la mail, con T-1 … T-4, la verifica e l'esito dell'apply (§12);
> * il passo 5, la richiesta al team BE/FE e l'esito di K-3, K-9 … K-17, K-19 e K-20, il contratto del gesto, la
>   lista dei recuperi fatti con D-P5-1 (§13.1 … §13.6), il ricalcolo dopo il plafond (§13.9).
>
> **Che cosa non c'è**, perché serve ancora ed è rimasto nel documento vivo: il problema (§1), la strada A (§2.1),
> D-1 e le risposte fiscali di D-4 (§3), S-7 e i fatti a lato (§6), K-18, la domanda 5 e l'indice chiesto (§13.2),
> le richieste alla sessione DB (§13.7, §13.8, §13.9). Dove un pezzo manca, una
> riga «↪ Resta nel documento vivo» lo dice sul posto. Il documento vivo ha anche il §5.1, nato con lo spostamento:
> ciò che i giri chiusi lasciano dichiarato.
>
> I rimandi dentro i pezzi («§5», «§9», «in testata») sono al documento com'era: il paragrafo si cerca prima qui,
> poi nel documento vivo. I link relativi sono ricalcolati sulla cartella nuova.

## La testata di «Chi riparte» com'era al 2026-12-25

**Riparte: la sessione DB**, con le richieste dei §13.7 e §13.8; in parallelo il team BE/FE, col resto del §13.2
(riga 4-bis). Il lato DB del passo 5 è chiuso: `20261224-46` e i quattro
CSV della lista dei recuperi sono **applicati** da Tid il 2026-12-25, pgTAP verdi dal runner, doc rigenerata,
committato su richiesta di Tid (§13.6, «Esito dell'apply»). I passi 1 … 4 sono applicati e committati; il racconto
dei giri chiusi è nell'archivio
[brief-db-fattura-numerata-non-inviata-storia](brief-db-fattura-numerata-non-inviata-storia.md),
con la stessa numerazione dei paragrafi.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | ✅ `/verifica-db` in una sessione nuova, fatta il 2026-12-24 | §13.6 «Esito della verifica critica» | — |
| 2 | Tid | ✅ apply di `20261224-46` coi quattro CSV `ui/lista_*`, pgTAP dal runner, doc auto-generata rigenerata, il 2026-12-25 | §13.6 «Esito dell'apply» | — |
| 3 | team BE/FE | ✅ blocco A, fatto il 2026-12-25: il file generato degli errori coi sei ripieghi, le quattro chiavi nei locales e le quindici chiavi delle colonne della lista (K-20). `check_i18n_keys` è verde | §13.2 A, «Esito» | — |
| 4 | team BE/FE | ✅ K-12, K-13 e K-14, fatti il 2026-12-25: la domanda, il gesto, la schermata dalla riga del contatore | §13.2 B, «Esito di K-12, K-13, K-14» | — |
| 4-bis | team BE/FE | ✅ La lista dei recuperi (K-20), fatta e committata il 2026-12-25 (§13.6, «Esito di K-20»). ✅ Il pannello dei legami (K-3), i lettori che il recupero cambia (K-15 … K-17) e il ricalcolo dopo il consumo del plafond (K-19) sono fatti e committati il 2026-12-25 | §13.2, «Esito di K-3, K-15 … K-17, K-19» | — |
| 4-ter | sessione DB | **il registro recuperabile**: un predicato in lettura, che il drawer legge per mostrare il pulsante solo dove il recupero esiste | §13.7 A | — |
| 4-quater | team BE/FE | leggere il predicato nel dettaglio del registro e accendere il pulsante da lì | §13.7 A | 4-ter |
| 4-quinquies | sessione DB | gli utenti `pgtap_…` super admin rimasti su dbdev: trovare chi li lascia, poi la pulizia con l'ok di Tid | §13.7 B | — |
| 4-septies | sessione DB | **l'annullo del lotto dopo un recupero**: la fattura col PDF superato esce dal lotto (deciso da Tid, 2026-12-25) | §13.8 | — |
| 4-sexies | Tid | la domanda 5 aperta da K-12 … K-14 | §13.2 B, «Domande aperte» | — |
| 5 | sessione DB | **un controllo nella numerazione: il riepilogo IVA contro le righe**. Il ricalcolo che mancava dopo il consumo del plafond (K-19) è ✅ risolto nel backend il 2026-12-25; la numerazione però non si accorgerebbe di un altro caso simile | §13.9 | — |
| 5-bis | sessione DB | un indice su `vendite.recuperi_numeri_fatture (fattura_id)` | §13.2, «Verifica critica» | — |
| 6 | Tid | il via al secondo giro, la strada A (S-7) | §2.1, §6 | 4 |

**Decisioni aperte di Tid:** nessuna. Senza fretta: la guida dello SDI (T-4) e la guida dei legami della fattura
(§5.1).
**Da committare:** niente. K-3, K-15 … K-17 (§13.2 C, «Esito»), il rimedio di K-19 (§13.9) e K-20 (§13.6, «Esito di K-20») sono committati il 2026-12-25 su `dev/backend-tid`. Il blocco A e K-12, K-13, K-14 sono committati il 2026-12-25 su `dev/backend-tid`, su
richiesta di Tid dopo la verifica critica, con le pagine API allineate (§13.2 B, «Esito»). La pulizia del brief, l'archivio, il passo 5 (§13) e la lista dei recuperi (§13.6) sono
in un commit solo, del 2026-12-25.

⚠️ Superato dal documento vivo (2026-12-25), resta come storia del giro.

## La testata di «Chi riparte» com'era al 2026-12-24

**Riparte: la sessione DB**, col passo 5, quando Tid dà il via. **Il passo 4 è applicato** (Tid, 2026-12-24):
changeSet `20261224-03 … -12` su dbdev e sullo scratch coi mirror dei quattro CSV e il giro delle automazioni
(il lucchetto di colonna su `vendite.fatture_sdi` è montato), verifica critica fatta, pgTAP verdi dal runner, doc
rigenerata, **committato** su richiesta di Tid. Il dettaglio è nel §12.7, con l'esito nel §12.7 «Esito dell'apply».
I numeri `-13` e `-14`, tenuti di riserva, non sono serviti.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | il via al passo 5 | §5 | — |
| 2 | sessione DB | passo 5: la richiesta al team BE/FE (lista della procedura, chiamata del verbo: K-9d; ciò che nasce dal passo 4) | §5, §12.6, §12.7 «Che cosa va al team BE/FE» | 1 |
| 3 | team BE/FE | K-9a, K-9b, con K-5 … K-8 ancora aperte. ⚠️ Da ora nessuna stampa di fattura si spedisce per mail finché l'invio SDI non scrive `INVIATA` | §11.6, §9, §12.7 | — |

**Decisioni aperte di Tid:** nessuna (resta da decidere, senza fretta, la guida dello SDI: T-4).
**Da committare:** niente.

⚠️ Superato dal blocco qui sopra (2026-12-24), resta come storia del giro:

### A passo 4 verificato (`/verifica-db`)

**Riparte: Tid**, con l'apply: la verifica critica è fatta (§12.7 «Esito della verifica critica»). **Il passo 4 è scritto e provato sullo scratch, non applicato e
non committato**: changeSet `20261224-03 … -12` (i numeri `-13` e `-14` restano liberi, di riserva per questo
passo), quattro CSV, due pgTAP nuovi e tre adeguati, cinque pagine `manual/` nuove e sei aggiornate, tre guide. Il
dettaglio, con le scelte fatte scrivendo e ciò che la prova sullo scratch **non** ha potuto vedere, è nel §12.7; i
comandi nell'ordine nel §12.7 «Per l'apply».

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | ~~`/verifica-db` in una sessione nuova~~ fatta il 2026-12-24: un pgTAP in più, nessun difetto nei changeSet | §12.7 «Esito della verifica critica» | — |
| 2 | Tid | apply di `-03 … -12` coi mirror dei quattro CSV, poi `db-ci-apply` (il lucchetto di colonna su `vendite.fatture_sdi` lo monta il giro delle automazioni) | §12.7 «Per l'apply» | 1 |
| 3 | Tid | i pgTAP dal runner, come applicazione: i due nuovi, poi i tre adeguati | §12.7 «Per l'apply» | 2 |
| 4 | Tid | doc auto-generata rigenerata; B-7 per le sole righe del giro | — | 3 |
| 5 | team BE/FE | K-9a, K-9b, con K-5 … K-8 ancora aperte | §11.6, §9 | — |
| 6 | sessione DB | passo 5: la richiesta al team BE/FE (lista della procedura, chiamata del verbo, ciò che nasce dal passo 4: §12.6 e §12.7 «Che cosa va al team BE/FE») | §5 | 2 |

**Decisioni aperte di Tid:** nessuna. **Da committare:** tutto il passo 4 (dopo la verifica e l'apply).

⚠️ Superato dal blocco qui sopra (2026-12-24), resta come storia del giro:

### Dopo la proposta del passo 4

**Riparte: Tid**, con le risposte a T-1 … T-4 (§12.4), l'ok alla proposta e il range dei changeSet (il primo
libero oggi è `20261224-03`). Il via al passo 4 è dato (Tid, 2026-12-24): la sessione DB ha riletto sul catalogo gli
oggetti del passo e ha presentato in chat la proposta, scritta nel §12. **Nessun changeSet è scritto.**

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | T-1 (il motivo «non ancora inviata allo SDI» sulla mail), T-2 (il tentativo partito non torna indietro), T-3 (le tre strade della stampa superata), T-4 (il nome `IN_INVIO`); il range | §12.4 | — |
| 2 | sessione DB | scrive il passo 4 e lo prova sullo scratch | §12.3 | 1 |
| 3 | Tid | `/verifica-db` in una sessione nuova, apply, pgTAP dal runner, doc rigenerata | — | 2 |
| 4 | team BE/FE | K-9a, K-9b, con K-5 … K-8 ancora aperte | §11.6, §9 | — |
| 5 | sessione DB | passo 5: la richiesta al team BE/FE (lista della procedura, chiamata del verbo, ciò che nasce dal passo 4) | §5, §12.6 | 3 |

**Decisioni aperte di Tid:** T-1 … T-4. **Da committare:** questo aggiornamento del brief.

⚠️ Superato dal blocco qui sopra (2026-12-24), resta come storia del giro:

### A giro del presidio chiuso (la risalita dei motivi)

**Riparte: Tid**, col via al passo 4. Il passo 3 è applicato e committato (§11.6). Il presidio rosso che ne era
uscito (`dbops/test-punti-canale-campo-v1`, test 2) è **chiuso**: `20261224-01` e `-02` (con D-RC-1) applicati da
Tid su dbdev e sullo scratch, pgTAP verdi, doc rigenerata, **committato** (2026-12-24). Il dettaglio è nel §11.7.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | il via al passo 4 | §5 | — |
| 2 | sessione DB | passo 4, con proposta in chat: guard su `fatture_sdi` (D-13), stato SDI «in invio» (S-6), il motivo che ferma la mail del PDF superato (S-4), guide documenti-e-stampe e gestione-mail | §5 | 1 |
| 3 | team BE/FE | K-9a, K-9b (dopo l'apply: ora), con K-5 … K-8 ancora aperte | §11.6, §9 | — |
| 4 | sessione DB | passo 5: la richiesta al team BE/FE (lista della procedura, chiamata del verbo: K-9d) | §5 | 2 |

**Decisioni aperte di Tid:** nessuna.
**Da committare:** niente.

⚠️ Superato dal blocco qui sopra (2026-12-24), resta come storia del giro:

### Dopo l'apply del passo 3

**Riparte: Tid**, col via al passo 4. **Il passo 3 è applicato** (Tid, 2026-12-24): changeSet
`20261223-87 … -99` su dbdev coi mirror dei quattro CSV, verifica critica fatta, pgTAP verdi dal runner come
applicazione (compresi i casi 8, 9 e 10 del file nuovo: le porte sono chiuse all'app), doc rigenerata,
**committato**. Il dettaglio è nel §11.6, con l'esito nel §11.6 «Esito dell'apply».

⚠️ Superato dal blocco qui sopra (2026-12-24), resta come storia del giro:

### Dopo la verifica critica del passo 3

**Riparte: Tid**, con l'apply. **Il passo 3 è scritto, verificato (`/verifica-db`, 2026-12-24) e provato sullo
scratch, non applicato e non committato**: changeSet `20261223-87 … -99`, quattro CSV, un pgTAP nuovo e cinque
adeguati, due sedi dei grant, guide e pagine `manual/`. Il dettaglio, con le scelte fatte scrivendo e ciò che la
prova sullo scratch **non** ha potuto vedere, è nel §11.6; l'esito della verifica, con una correzione al verbo e i
comandi nell'ordine, è nel §11.6 «Verifica critica».

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | apply di `-87 … -99` coi mirror dei quattro CSV | §11.6 «Verifica critica», comandi | — |
| 2 | Tid | i pgTAP dal runner, come applicazione: prima di tutto i casi 8, 9 e 10 del file nuovo | §11.6 «Verifica critica» | 1 |
| 3 | Tid | doc auto-generata rigenerata | — | 2 |
| 4 | sessione DB | baseline B-7 per le righe del giro, se la misura le legge | `scripts/codici-errore-baseline.sh` | 3 |
| 5 | team BE/FE | K-9, con K-5 … K-8 ancora aperte | §11.6, §9 | 3 |
| 6 | sessione DB | passo 4, con proposta in chat | §5 | via di Tid |

**Decisioni aperte di Tid:** nessuna che fermi l'apply. Due scelte fatte scrivendo restano da guardare (§11.6: la
forma del pezzo 4, e R-1 che guarda il lotto). **Da committare:** tutto il passo 3.

Per l'apply servono i mirror di quattro CSV (`stati_doc_fiscale_transizioni`, `codici_errore`,
`messaggi_errore`, `eventi_dominio`) e, dopo, la doc rigenerata. Al team BE/FE va K-9 (§11.6). Poi il passo 4.

⚠️ Superato dal blocco qui sopra (2026-12-24), resta come storia del giro:

### Dopo l'apply del passo 2

**Riparte: Tid**, col range dei changeSet per il verbo. **Il passo 2 è applicato** (Tid, 2026-12-23):
`20261223-72 … -75` su dbdev coi mirror dei cinque CSV, verifica critica fatta, pgTAP verdi, doc rigenerata,
committato. Esistono il permesso `recupera_numeri_fatture`, la traccia (`vendite.recuperi_numeri`,
`vendite.recuperi_numeri_fatture`) e il vincolo «una fattura in un lotto solo». La baseline B-7 non cambia: la
misura non legge `E_RECUPERO_TRACCIA_IMMUTABILE` (lo solleva un trigger generico, dal suo argomento).

**Da dove si riparte: la sessione DB, dal passo 3, il verbo**, con proposta in chat prima degli YAML (note nel
§8.4, «Note per il verbo»). Il verbo porta con sé: la riga dell'azione nella guida dei permessi §2.3, il commento
«ammette 1:N» nel guard di coerenza del lotto (§10.1, debito dichiarato), le guide contraddette in testata
(numerazione §6.7, cruscotti §7.2, iva-risolutore-di-riga).

**Proposta del verbo (§11) accolta da Tid il 2026-12-23, R-1 … R-5 come da proposta, range `20261223-87 … -99`: la sessione DB scrive.**

**V-P2-1 decisa (Tid, 2026-12-23): l'unicità di coppia del ponte resta.** **Range del verbo: da `20261223-87`**
(Tid, 2026-12-23). ~~**Aperto fuori dal DB**: K-5, K-6, K-7 e K-8, al team BE/FE.~~ **Fatte dal team BE/FE il
2026-12-23, non committate** (K-1, K-4, K-5, K-6, K-7, K-8: §9 «Esito del giro BE/FE»). Resta K-3, il pannello dei
legami, che arriva col giro della procedura.

⚠️ Superato dal blocco qui sopra (2026-12-23), resta come storia del giro:

### Dopo la scrittura del passo 2

**Riparte: Tid.** Q-1, Q-2 e Q-3 accolte come da proposta (Tid, 2026-12-23), sui numeri `20261223-72 … -75` dei
segnaposto. **Il passo 2 è scritto e provato sullo scratch, non applicato e non committato**: il permesso della
procedura, la traccia dei recuperi, il vincolo «una fattura in un lotto solo». Il dettaglio è nel §10.1. La domanda
(`-64 … -71`) è applicata e **committata** (2026-12-23).

Che cosa fa Tid, in ordine:

1. ~~`/verifica-db` in una sessione nuova~~: fatta il 2026-12-23 (§10.1 «Verifica critica»). Una decisione
   facoltativa per Tid: V-P2-1;
2. apply di `-72 … -75` coi mirror dei cinque CSV toccati (§10.1);
3. i pgTAP elencati nel §10.1, dal runner su dbdev;
4. rigenerazione della doc auto-generata;
5. al team BE/FE: K-8 del §9, insieme a K-5, K-6 e K-7 ancora aperte.

**Da dove riparte poi la sessione DB**: la baseline B-7 se la misura legge il codice nuovo, poi il passo 3, il
**verbo**, con proposta in chat prima degli YAML. Il range per il verbo lo dà Tid.

⚠️ Superato dal blocco qui sopra (2026-12-23), resta come storia del giro:

### Dopo l'apply della domanda

**Riparte: Tid**, con l'ok alla proposta del passo 2 (§10) e il range dei changeSet. **La domanda è applicata**
(Tid, 2026-12-23): `20261223-64 … -71` su dbdev col mirror dei CSV, verifica critica fatta, pgTAP verdi, doc
rigenerata. **Non committata.** P-3 non esiste (tolto dalla verifica), **P-4 accolta come da proposta**, **P-5
decisa: una fattura non sta in più lotti** (è D-8: manca il vincolo, entra col passo 2). Dettaglio nel §8.5.

Fatto dalla sessione DB dopo l'apply (2026-12-23): la baseline B-7, una riga
(`E_RECUPERO_CONTATORE_NON_TROVATO`, la sola del giro che la misura legge); presentata in chat la proposta del
passo 2, scritta nel §10. **Nessun changeSet del passo 2 è scritto**: si aspetta l'ok.

I segnaposto `20261223-72 … -75` restano: servono al passo 2. L'altra sessione ha `-76 … -81`: se quattro numeri
non bastano il range lo dà Tid.

**Aperto fuori dal DB**: K-5, K-6 e K-7 del §9 (chiavi nei locales e file generato degli errori), al team BE/FE.
⚠️ `scripts/codici-errore-baseline.sh` su dbdev è rosso per `E_SORG_CONF` (famiglia `ENUM` in più) e segnala due
codici del listino rientrati: non sono di questo giro, e la baseline non è stata toccata per loro.

⚠️ Superato dal blocco qui sopra (2026-12-23), resta come storia del giro:

**Riparte: Tid.** P-1 e P-2 sono accolte (Tid, 2026-12-23, col range da `20261223-64`). La **domanda** della
procedura di recupero è **scritta, verificata e provata sullo scratch, non applicata e non committata**: otto
changeSet `20261223-64 … -71`, nove codici d'errore nei due CSV, un pgTAP nuovo di 38 casi, sette pagine `manual/`,
la guida della fatturazione. Il dettaglio è nel §8.4 (in fondo, «Esito della verifica critica»), la richiesta al
team BE/FE nel §9.

Che cosa fa Tid, in ordine:

1. ✅ `/verifica-db` in una sessione nuova (fatta il 2026-12-23: cinque correzioni, §8.4);
2. apply di `-64 … -71` col mirror dei CSV degli errori;
3. i pgTAP elencati nel §8.4, dal runner su dbdev;
4. rigenerazione della doc auto-generata. ⚠️ Dopo, `scripts/check_i18n_keys.py` torna rosso finché il team BE/FE non
   aggiunge le chiavi di K-5 (§9);
5. le due risposte del §8.5 (P-4, P-5), che servono al verbo e non fermano l'apply. La verifica ha aggiunto
   una riga a P-4: l'esito `WARN` della mail.

Il range `20261223-72 … -75` resta occupato dai segnaposto per le correzioni della verifica: si liberano a giro
chiuso. **Da dove riparte poi la sessione DB**: la baseline B-7 per i codici nuovi (si misura su un database che ha
le funzioni), poi il passo 2 della procedura, la tabella della traccia e l'azione di permesso, con proposta in chat
prima degli YAML.

⚠️ Superato dal blocco qui sopra (2026-12-23), resta come storia del giro:

**Ripartiva: Tid**, con le risposte a P-1 e P-2, l'ok alla forma della domanda e il range dei changeSet (§8). La
sessione DB ha ripreso il brief, ha riletto sul catalogo gli oggetti che la procedura attraversa e ha presentato in
chat la proposta del primo passo, la **domanda** «che cosa si può recuperare». **Nessun changeSet è scritto**: si
aspetta l'ok. Dalla rilettura è uscito un fatto di struttura che D-8 non copriva: **un lotto numera su più
registri e più serie**, e «lotti interi» vuol dire allora liberare il lotto in tutti i suoi registri (P-1).

**Decisioni aperte di Tid:** P-1 e P-2 del §8. **Da committare:** questo aggiornamento del brief.

⚠️ Superato dal blocco qui sopra (2026-12-23), resta come storia del giro:

**Il motivo generico dei legami è applicato** (Tid, 2026-12-23): `20261223-61`, `-62` e `-63` su dbdev, verifica
critica fatta, pgTAP verdi, doc rigenerata, committato. Con questo sono chiusi il primo pezzo (i legami della
fattura) e il primo passo della procedura (il motivo generico).

**Da dove si riparte: la sessione DB, dal resto della procedura di recupero** (§5, voce «La procedura», «Il
resto»). Il prossimo numero libero è `20261223-64` (si rilancia `scripts/prossimo_changeset.py`: l'altra sessione
ha `-41 … -60`). Il primo atto è la **proposta in chat**, in parole semplici, e **nessun changeSet prima dell'ok di
Tid** (Tid, 2026-12-23: «prima di iniziare con gli yaml avvisami»). L'ordine proposto dei passi:

1. la **domanda** «che cosa si può recuperare»: quali fatture numerate e non inviate sono liberabili, a lotti
   interi e sopra il seme (D-3, D-9), con gli avvisi (PDF scaricato, titolo sopra il tetto) e col motivo dei legami
   sulla regola `ferma_recupero`, riusando il pezzo di `-61`;
2. la **tabella della traccia** (C-3) e l'**azione di permesso** della procedura (S-8);
3. il **verbo**: le porte (D-3, D-9, D-10), le due righe del lotto nella matrice (D-8), la pulizia che svuota le
   fatture senza cancellarle e riporta lotto e fatture in bozza (D-6, C-1, C-2), contatore e data indietro;
4. ciò che sta intorno: guard su `fatture_sdi` (D-13), stato SDI «in invio» (S-6), evento «superato» del PDF (S-4);
5. guide e richiesta al team BE/FE della procedura.

**Aperto fuori dal DB**: ⚠️ `scripts/check_i18n_keys.py` è **rosso** dopo la rigenerazione della doc (verificato il
2026-12-23): mancano nei locales le due chiavi di K-4 (§7), `vendite.lotti.azione_reason.legami_fermano` e
`vendite.lotti.azione_reason.fattura_legami_fermano`. Le aggiunge il team BE/FE, insieme a K-1. Resta anche la
bonifica del ponte lotto–fattura (D-8) e la conferma del commercialista. Il resto del blocco è quello di prima.

⚠️ Superato dal blocco qui sopra (applicato il 2026-12-23), resta come storia del giro:

**Il motivo generico dei legami è scritto e provato sullo scratch, non applicato** (2026-12-23, ok di Tid alla
proposta): `20261223-61` e `-62`, le due righe nei CSV degli errori (`E_FATTURE_LEGAMI_FERMANO`, frase id 1745),
cinque casi in più nel pgTAP dei legami, pagine e guida allineate; dettaglio nel §5, voce «La procedura».
**Tocca a Tid**: applicare `-61`, `-62` e `-63` (col mirror dei due CSV), lanciare i pgTAP elencati nel §5, rigenerare
la doc. ⚠️ Dopo la rigenerazione `check_i18n_keys` chiede due chiavi nei locales del frontend: K-4 del §7, da
fare prima o insieme. Poi la sessione DB prosegue con la procedura (prossimo numero libero `20261223-64`).

**Verifica critica di `-61` e `-62` fatta** (2026-12-23, `/verifica-db`, sessione di revisione): corpo di partenza
uguale al vivo di dbdev, attributi di `pg_proc` invariati, riprovati sullo scratch col catalogo errori simulato dal
CSV (test dei legami 20 su 21, il 6 rosso da proprietario per costruzione; `test-elimina-fattura-da-lotto`,
`test-riporta-lotto-a-draft`, `test-cleanup-fattura-copertura-figlie`, `test-rubinetto-primo-motivo` senza
differenze). Due correzioni: il COMMENT di `vendite.fn_cleanup_fatture_by_ids` nominava i due soli motivi di prima,
ora lo dice `20261223-63` col terzo, insieme ai commenti dentro il corpo, che ne nominavano due anche loro (il
corpo è quello vivo, cambiano solo righe di commento; attributi e ACL invariati, provato sullo scratch); la pagina `vendite/manual/fn_cleanup_fatture_by_ids.md` parlava ancora di «due
controlli» e di «due check». Censito: nessun pgTAP asserisce l'elenco **esatto** dei motivi di una fattura numerata
o incassata (i quattro che li leggono cercano un motivo o contano «almeno uno»). Le chiavi esterne dei tipi che il
motivo nomina sono tutte NO ACTION: la pulizia si fermava già lì, sul 23503. Il PDF non ha una chiave esterna
(sorgente polimorfa), ma `documenti.documenti_generati` monta il guard della sorgente con `BLOCCA`: la cancellazione
della fattura si fermava già su `E_SORG_ORIGINE_REFERENZIATA`. Il motivo nuovo non ferma quindi niente che prima
passasse: dà un nome, e la strada per disfare, a rifiuti che c'erano.

**Il ritiro dei due controlli è applicato** (Tid, 2026-12-23): `20261223-35 … -40` su dbdev, pgTAP verdi, doc
auto-generata rigenerata, committato. **Decisa la strada B** (Tid, 2026-12-23, §5): gli altri legami che fermano
hanno **un motivo solo, generico**, con l'elenco dei legami e la frase «come si disfa» del vocabolario; si fa
come primo passo della procedura. **Il primo pezzo è chiuso** (2026-12-23): scritte le tre pagine `manual/`,
aggiornata la guida della fatturazione, scritta la richiesta al team BE/FE (§7); queste ultime **non sono
committate**. **Range nuovo dato da Tid (2026-12-23): da `20261223-61`.** **Riparte: Tid**, con l'ok alla proposta
del primo passo della procedura, il motivo generico dei legami: la sessione DB la presenta in chat e **non scrive
changeSet prima del suo ok** (Tid, 2026-12-23: «prima di iniziare con gli yaml avvisami»). Al team BE va subito K-1 del §7: la CI del
backend resta rossa finché non rigenera il file degli errori. Il resto del blocco è quello di prima.

**Verifica critica fatta** (2026-12-23, sessione di revisione): `-35 … -40` riprovati sullo scratch, verdi coi soli
rossi di perimetro da proprietario. Due correzioni, nel §5: la check dei legami legge `ferma_pulizia` per tutti e
due i motivi, e il test dei legami ha due casi in più (16 test). Trovate due ricadute da mettere nel passo della
documentazione: cinque pagine `manual/` e il file generato degli errori del BE (§5).

**Riparte: Tid**, con la forma di D-12 riscritta (2026-12-23): i legami della fattura stanno a parte dalla lineage
generale, sono la mappa completa con «come si disfa» e coi pezzi, per assistenza e procedura. La forma è
confermata (vocabolario dei tipi come tabella di configurazione, funzione, presidio). Il primo pezzo è partito (via di Tid, 2026-12-23, range da
`20261223-31`): la tabella dei tipi (`-31`), il suo seed (`-32`), la porta di sola lettura (`-33`), la funzione
`vendite.fn_fatture_legami` (`-34`) e il pgTAP sono **applicati su dbdev e verdi** (Tid, 2026-12-23). Tid ha riletto la
mappa dei 40 tipi (va bene; i consumi non sono ancora sviluppati, e il tipo CONSUMO lo dice). ⚠️ Superato dal blocco in cima (applicato il 2026-12-23): ~~**Tocca a Tid**: applicare `20261223-35 … -40`~~ (il ritiro dei due controlli vecchi: i loro due motivi li dà ora
`script.fn_check_fatture_legami_fermano_pulizia`, che legge i legami) e lanciare i sei pgTAP del §5. `-31 … -34`
sono applicati e verdi; `CONTROPARTE` e `CODA_STAMPA` a `FATTURA` sono confermati (Tid, 2026-12-23). Poi: doc
auto-generata, guida, richiesta al team BE/FE; e resta da decidere se dare un motivo agli altri legami che
fermano (§5). Le risposte fiscali sono decise (D-4,
2026-12-23): la data la cambia solo l'operatore, il programma controlla e propone l'intervallo, e fuori termine avvisa. Il censimento è fatto (2026-12-23, §4.3)
e C-1, C-2 e C-3 sono decise: la fattura liberata **non si cancella**, la testata resta, torna in bozza col lotto
e si riusa; la traccia ha una tabella sua. ⚠️ D-6 e D-8 riscritte si leggono con le correzioni del §4.3. S-3, S-4, S-6, S-7 e S-8 sono decise
(Tid, 2026-12-23), il testo sta nel §6. S-1, S-2 e S-5
sono decise (Tid, 2026-12-22): il lotto liberato torna in **bozza** e si rigenera, e «liberabile» si decide sul
numero, non sullo stato. D-6 e D-8 sono riscritte nel §3. Il resto del blocco è quello di prima.

**Riparte: la sessione DB**, col censimento del §4.2: la verifica dell'analisi (2026-12-22) ha riaperto D-6 e D-8, e
ne è nata la serie D-10 … D-13, tutta decisa da Tid (D-10 e D-11 confermate il 2026-12-22).
**Aperto, lo sviluppo non è iniziato.**

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | ✅ Confermate D-10 (il movimento del plafond si cancella) e D-11 (il fondo blocca solo verso una fattura già numerata), 2026-12-22 | §3 | — |
| 2 | sessione DB | Censimento: i punti aperti che il §4 elenca, partendo dai fatti già accertati dalla verifica (§4.1); le guide senza esito | §4 | — |
| 3 | Tid | La prassi dello scarto SDI, la data delle fatture rinumerate e il termine di trasmissione (D-4), col commercialista; se e dove scrivere la guida dello SDI | §3 | — |
| 4 | sessione DB | Primo pezzo: i legami della fattura (D-12), prima della procedura | §5 | 2 |
| 5 | sessione DB | Il giro della procedura, dal piano a spunta, con la richiesta al team BE/FE (la mail della fattura dopo lo SDI, la lista della procedura, il rifiuto dell'invio SDI su una fattura senza numero) | §5 | 4 |

**Decisioni aperte di Tid:** nessuna del §3, del §4.3 o del §6. D-1 … D-9 decise il 2026-12-22 dopo l'analisi critica; D-6 e D-8
riscritte, D-10 … D-13 decise il 2026-12-22 dopo la verifica. Restano la conferma del commercialista, la guida dello
SDI e se scrivere la guida della lineage (passo 3 e testata). **Da committare.**

## Le guide verificate, com'erano in testata

> **Guide verificate** (`scripts/guide_coinvolte.py --oggetti` su `vendite.fatture`, `vendite.fn_assign_numero_fattura`,
> `vendite.trgfn_fatture_guard_numero_fiscale`, `vendite.registri_fatturazione_progressivi`,
> `vendite.fatturazione_lotti`, 2026-12-22):
>
> * [fatturazione](../../../guide/fatturazione.md): **lo sviluppo la contraddice**, ed è un cambio di modello. Il
>   «Gate fiscale» dice che DEFINITIVA è irreversibile, e «Perché prima del progressivo» che dopo la numerazione si
>   ripara solo con la nota di variazione. Tid ha chiesto la procedura di recupero il 2026-12-22: la guida si
>   aggiorna nel giro che la costruisce;
> * [numerazione-documenti-e-codici](../../../guide/numerazione-documenti-e-codici.md) §6.7: **lo sviluppo la
>   contraddice** nello stesso punto. «Un contatore va solo avanti» avrà un'eccezione, la coda liberata (§2.2);
> * [cruscotti-fatturazione](../../../guide/cruscotti-fatturazione.md) §7.2, fuori dall'elenco dello strumento: dice che
>   il numero «non si riusa e non si buca». Stessa contraddizione;
> * [integrazione-ai](../../../guide/integrazione-ai.md), [architettura-multi-face-auth](../../../guide/architettura-multi-face-auth.md),
>   [architettura-permessi-e-autorizzazioni](../../../guide/architettura-permessi-e-autorizzazioni.md),
>   [gestione-dei-pagamenti](../../../guide/gestione-dei-pagamenti.md),
>   [pgtap-come-si-scrive-un-test](../../../guide/pgtap-come-si-scrive-un-test.md): da confrontare al primo giro. Le
>   prime quattro nominano le fatture o i lotti; i pagamenti contano per i satelliti (§3, D-6);
> * note di dominio: nessuna. `vendite.trgfn_fatture_guard_numero_fiscale` non è citato da nessuna guida.
>
> ⚠️ **Aggiunte dall'analisi critica** (2026-12-22, `guide_coinvolte.py --oggetti` anche su `vendite.fatture_sdi`,
> `vendite.fatture_stampa_coda`, `vendite.fatturazione_lotti_fatture`, `config.stati_doc_fiscale_transizioni` e i
> guard della fattura): [modello-documento-di-vendita](../../../guide/modello-documento-di-vendita.md),
> [documenti-e-stampe](../../../guide/documenti-e-stampe.md), [automazione-db](../../../guide/automazione-db.md),
> [sorgente-polimorfa](../../../guide/sorgente-polimorfa.md): da confrontare nel censimento (§4), come le cinque sopra,
> che restano senza esito. Nessuna guida cita `vendite.fatture_sdi`, `trgfn_fatture_guard_data_numerata`,
> `trgfn_fatture_numerata_non_annulabile` e `trgfn_lotto_fatture_guard_stato_coerente`. Per `fatture_sdi`, che è un
> concetto del dominio, manca una guida dello SDI: decide Tid se e dove scriverla.
> A lato, da verificare nel censimento: la matrice ammette per la **fattura** EMESSA → INVIATA (riga 7,
> `solo_fattura`), mentre la guida fatturazione dice «`1→2→8→3`».
>
> ⚠️ **Aggiunte dalla verifica dell'analisi** (2026-12-22, `guide_coinvolte.py --oggetti` su
> `anagrafiche.soggetti_titoli_iva_movimenti`, `pagamenti.vendite_contabili`, `pagamenti.vendite_contabili_righe`,
> `pagamenti.sistemazioni`, `vendite.fatture_fondi_fattura`, `vendite.fatture_fondi_fattura_source`,
> `vendite.fn_documento_lineage_archi`, `vendite.fatture_righe`, `vendite.fatturazione_pipeline`,
> `vendite.fatturazione_lotti_fatture`, `script.fn_check_lotto_riportabile_a_draft`):
>
> * [iva-risolutore-di-riga](../../../guide/iva-risolutore-di-riga.md): **lo sviluppo la contraddice**: è la revoca di
>   D-10, confermata da Tid il 2026-12-22. La guida dice che il registro del plafond è «solo aggiunte» e che il consumo è un atto contabile;
> * [gestione-dei-pagamenti](../../../guide/gestione-dei-pagamenti.md): da confrontare nel censimento, per le distinte
>   GENERATA e i fondi (D-11). La guida dice che le righe di una generata le scrive solo il sistema: il ritiro dalla
>   procedura è il sistema, quindi in prima lettura è coerente;
> * [gestione-pratiche](../../../guide/gestione-pratiche.md), [numerazione-documenti-e-codici](../../../guide/numerazione-documenti-e-codici.md)
>   (per le distinte), [righe-del-documento](../../../guide/righe-del-documento.md), [uso-di-obsoleto](../../../guide/uso-di-obsoleto.md):
>   da confrontare nel censimento;
> * [sorgente-polimorfa](../../../guide/sorgente-polimorfa.md) §8, «Per chi costruisce grafi tra documenti»: la regola
>   che i legami della fattura (D-12) devono seguire;
> * nomi che nessuna guida cita: `vendite.fn_documento_lineage_archi` e `script.fn_check_lotto_riportabile_a_draft`.
>   La lineage è un concetto del dominio senza una guida sua: decide Tid se scriverla, insieme ai legami di D-12.

## 2. Le due strade

> ↪ **Resta nel [documento vivo](../../work-in-progress/brief-db-fattura-numerata-non-inviata.md), §2.1**: la strada A, che è il secondo giro.

### 2.2 La procedura di recupero — liberare la coda

La regola di Tid (2026-12-22):

> Una procedura eccezionale toglie il numero alle fatture, che tornano senza numero. Parte **in ordine dalla più
> grande emessa** e scende, e **solo sulle fatture non inviate**. Esempio: numerate 1 … 200, la 180 è stata inviata
> allo SDI. Si possono liberare solo le fatture 181 … 200.

Detto come regola: si libera solo una **coda** della sequenza, sopra il numero più alto già inviato, senza buchi. Il
contatore scende all'ultimo numero che resta.

**La forma** (Tid, 2026-12-22): «una procedura che indica il primo numero liberabile, e poi va in sequenza fino alla
fine». Due pezzi, sul modello `fn_check_*` più verbo che il progetto usa già:

1. **la domanda**: per ogni secchio dice il **primo numero liberabile** e l'ultimo emesso (200). Non scrive niente.
   La lista la usa per mostrare la scelta e il motivo del limite: «la 180 è stata inviata».
   ⚠️ Corretta il 2026-12-22 dopo l'analisi critica, per le decisioni D-2, D-6, D-7 e D-8: il primo liberabile non
   è «il più alto inviato più uno». È il primo numero sopra **ogni** fattura che blocca, alzato al **primo numero
   di un lotto intero** (D-8). Bloccano: un tentativo SDI partito (D-2), un incasso o una nota di credito che la
   cita (D-6), il seme di un secchio vicino (D-7). La domanda restituisce i motivi alla maniera di `fn_check_*`, uno
   per fattura che blocca, col suo codice;
2. **il verbo**: riceve il secchio e il numero da cui partire, `N`, con `N` almeno uguale al primo liberabile. Libera
   **tutte** le fatture da `N` all'ultima, in una sola transazione e sotto il lock del contatore
   (`vendite.fn_blocca_sequenza_progressivo`). Rifiuta un `N` sotto il primo liberabile e un `N` oltre l'ultima.
   Rifiuta anche se, fra la domanda e il verbo, una fattura della coda è stata inviata: la condizione si ricontrolla
   sotto il lock.
   ⚠️ Aggiunto il 2026-12-22: la gara è con **chi spedisce allo SDI**, non con chi numera. Il lock del contatore la
   chiude solo se anche l'invio prende lo stesso lock, o un `FOR UPDATE` sulle fatture e sui loro tentativi
   `fatture_sdi`. Va verificato nel censimento (§4).
   ⚠️ Verificato il 2026-12-22, e la gara è peggio: nessuna funzione DB porta un tentativo a INVIATA, CONSEGNATA o
   SCARTATA (l'unica che scrive `fatture_sdi` è `vendite.fn_prepare_sdi_payload`, che apre il `DA_INVIARE`), e
   `zeroerp_app` ha INSERT, UPDATE e DELETE diretti su `fatture_sdi` e `fatture_sdi_eventi`. Non c'è un lock da
   condividere. **La soluzione (Tid concorda, 2026-12-22)**, in tre pezzi:
   * il verbo prende `FOR UPDATE`, non `FOR NO KEY UPDATE`, sulle fatture della coda: blocca anche l'INSERT di un
     tentativo nuovo, che attraverso `fk_fatture_sdi_fattura` chiede un `FOR KEY SHARE` sulla fattura;
   * il verbo prende `FOR UPDATE` sui tentativi già esistenti, e solo dopo ricontrolla la condizione;
   * un guard su `vendite.fatture_sdi` rifiuta un tentativo INVIATA, CONSEGNATA o SCARTATA su una fattura senza
     numero. La metà BE (gestire quel rifiuto) va al team BE/FE come richiesta.

Non si sceglie una fattura qualunque della coda: si sceglie **da dove** partire, e il resto viene da sé. La coda
liberata non lascia buchi, e il contatore scende a `N − 1`.

## 3. Le decisioni per Tid

* ↪ **D-1** (la strada A corregge rigenerando dalle sorgenti): resta nel [documento vivo](../../work-in-progress/brief-db-fattura-numerata-non-inviata.md), §3.
* ✅ **D-2 — «Inviata» vuol dire: un tentativo SDI partito** (Tid, 2026-12-22, dopo l'analisi critica).
  * ⚠️ Superata la prima formulazione («INVIATA e ogni stato dopo»): lo step INVIATA **non spedisce**, il suo task
    `prepare_sdi_payload_lotto` apre il tentativo in `vendite.fatture_sdi` con stato `DA_INVIARE`. L'invio vero sta
    in `fatture_sdi`.
  * **La regola**: una fattura è inviata se ha in `vendite.fatture_sdi` un tentativo in stato INVIATA, CONSEGNATA o
    SCARTATA. `DA_INVIARE` non conta. La SCARTATA conta, perché il suo numero è usato e si rimanda con lo stesso
    numero (D-1).
  * **Conseguenza**: liberare una fattura con un tentativo `DA_INVIARE` deve ritirare quel tentativo, che porta
    nel tracciato il numero vecchio (§4).
  * ⚠️ **Conseguenza trovata dalla verifica** (2026-12-22): con questa regola è liberabile anche una fattura già
    nello stato fiscale INVIATA, il cui tentativo è ancora `DA_INVIARE`. D-8 parlava solo del ritorno da DEFINITIVA.
    Tid ha scelto di coprirla: D-8 ammette anche INVIATA → EMESSA (strada B, 2026-12-22; ⚠️ dal 2026-12-22 la
    destinazione è la bozza, vedi la riscrittura di D-8). Il tentativo
    `DA_INVIARE` si cancella con i suoi eventi (`fatture_sdi_eventi`), e torna vuoto anche il secondo stato SDI,
    quello del ponte (`fatturazione_lotti_fatture.stato_sdi_id`, scritto da `fn_prepare_sdi_payload`).
  * ✅ **La copia per mail** (Tid, 2026-12-22, con le precisazioni): la mail della fattura parte **solo
    dopo** l'invio allo SDI, così ogni fattura spedita per mail è già inviata e la procedura non ha un motivo in più.
    Precisazioni, accolte: (a) «dopo» = ultimo tentativo INVIATA o CONSEGNATA, non SCARTATA (si aspetta il nuovo
    invio) e non solo CONSEGNATA (la mancata consegna è proprio il caso in cui la copia serve); (b) il PDF scaricato
    e mandato a mano fuori dal sistema non si può fermare: rischio residuo dichiarato, responsabilità di chi lo fa;
    (c) il controllo sta nel verbo DB della mail, con un motivo; la metà BE/FE (pulsante spento col motivo) va al
    team BE/FE come richiesta.
* ✅ **D-3 — La discesa del contatore passa dalla porta del guard di monotonia, con lo stesso pass di D-9** (Tid,
  2026-12-22, dopo l'analisi critica). Porta «GUC transazionale + proprietario», aperta solo dentro il verbo di
  recupero. Scartata la regola sui dati nel guard («non sotto il numero più alto ancora assegnato nel secchio»),
  che leggeva i documenti con la RLS.
* ✅ **D-4 — `ultima_data` scende con lui** (Tid, 2026-12-22), alla data più alta fra le fatture che restano numerate
  nel secchio: altrimenti il cancello delle date tiene fermo un pavimento che non c'è più. La ammette il guard di
  monotonia con lo stesso pass (D-3), nella stessa transazione e sotto lo stesso lock.
  * ⚠️ Superata dalla verifica (2026-12-22): **La data delle fatture rinumerate**: nessuna regola speciale, la dà la
    numerazione normale. Allo SDI non sono mai arrivate (D-2); da confermare col commercialista, insieme allo scarto.
  * **Il fatto**: la numerazione non dà la data. `vendite.fn_assign_numero_fattura` legge `f.data` e non la scrive;
    la data nasce con la testata (`fn_get_or_create_fattura_header` → `fn_calcola_data_documento`, dalla
    `data_documento` del lotto) o la cambia `fn_imposta_data_documento_lotto`.
  * ✅ **La regola** (Tid, 2026-12-22, strada A): la fattura rinumerata **tiene la data vecchia**. Fa eccezione un
    altro lotto numerato nel frattempo nello stesso secchio: ha una data più recente, e il cancello delle date
    rifiuterebbe le liberate, che prenderebbero numeri più alti con una data più vecchia. In quel caso prendono una
    **data nuova**. Scartata la strada B: il secchio non numera altri lotti finché ce n'è uno liberato.
  * Per il commercialista, oltre allo scarto: una fattura che parte allo SDI molto dopo la sua data può superare il
    termine di trasmissione.
  * ↪ **Le risposte fiscali** (Tid, 2026-12-23): restano nel [documento vivo](../../work-in-progress/brief-db-fattura-numerata-non-inviata.md), §3.
* ✅ **D-5 — La procedura è solo delle fatture, note di credito comprese** (Tid, 2026-12-22).
  * Il contatore è condiviso: lo stesso motore (`vendite.fn_assegna_numero_documento` → `fn_get_next_progressivo`)
    numera fatture, DDT, ordini, resi, commesse e documenti contabili. DDT, ordini e resi non vanno allo SDI, e il
    loro «uscito» è un altro: per loro il contatore resta «solo avanti», senza eccezioni.
  * La nota di credito è una fattura (stessa tabella, `natura_doc_id` diversa, registro suo) e va allo SDI: la
    procedura la copre senza lavoro in più.
  * **Il pass di D-3 porta il secchio** (registro, anno, serie) che il verbo fa scendere: la porta del guard di
    monotonia si apre solo per quel secchio, e solo su un registro di fatture.
* ✅ **D-6 — La fattura che torna senza numero: che cosa si ritira e che cosa blocca** (Tid, 2026-12-22, dopo
  l'analisi critica). Passa dal guard del numero fiscale (`trgfn_fatture_guard_numero_fiscale`, e i due fratelli
  `trgfn_fatture_guard_data_numerata`, `trgfn_fatture_numerata_non_annulabile`) e dalla matrice degli stati
  (DEFINITIVA → EMESSA, oggi non ammessa). Il lotto che la contiene è la proposta successiva (D-8).
  * **Si ritirano e si rifanno, nella stessa transazione**: il PDF e la coda di stampa (`vendite.fatture_stampa_coda`),
    il tentativo SDI `DA_INVIARE` (D-2), le scadenze e i riepiloghi IVA (rigenerati, D-1).
  * **Bloccano, con un motivo della domanda**: gli **incassi** registrati sulla fattura, e la **nota di credito**
    che la cita (c'è già `E_FATTURA_RETTIFICATA_SENZA_NUMERO`).
  * Gli incassi bloccano anche se non dovrebbero esserci (Tid): una fattura in un qualunque stato SDI è già esclusa.
    Il blocco resta perché il modello li ammette su una fattura non inviata: è un presidio.
  * Le mail già spedite non chiedono lavoro: con D-2 la mail parte solo dopo lo SDI.
  * L'elenco esatto lo chiude il censimento (§4), con tutto ciò che nel database punta alla fattura.
  * ⚠️ **Riaperta e riscritta dalla verifica** (2026-12-22). I due elenchi sopra non bastano. La parte «si
    ritirano» confondeva i prodotti di EMESSA con quelli di DEFINITIVA, e «bloccano» elencava due legami su dieci.
    La regola nuova, sotto, la sostituisce. Le righe sopra restano per la storia.
  * ✅ **Si ritira ciò che ha prodotto lo step da cui si torna** (Tid, 2026-12-22). Tornare a EMESSA vuol dire
    disfare i quattro task dello step DEFINITIVA (pipeline 4 e 6): `consuma_plafond_lotto` (D-10), `numera_fatture`
    (il numero, D-9), `popola_fatture_rettifiche` (il ponte `vendite.fatture_rettifiche` della nota liberata),
    `stampa_documenti_lotto` (PDF e `vendite.fatture_stampa_coda`). Da INVIATA (D-2) si disfa anche
    `prepare_sdi_payload_lotto`. Scadenze, riepiloghi IVA e fondi sono prodotti di EMESSA: tornando a EMESSA
    restano validi, e si rifanno solo se la fattura si rigenera.
    * **La sede** (proposta, da fissare nel giro): la colonna `rollback` di `vendite.fatturazione_pipeline`, che
      esiste per ogni step ed è oggi vuota ovunque, con `auto_step_rollback`. È la lista dei task che disfano uno
      step, che il modello ha già.
  * ✅ **Bloccano** (Tid, 2026-12-22):
    * gli **incassi** registrati sulla fattura (invariato);
    * la **nota di credito** che la cita. Il legame vero è per riga, `fatture_righe.riga_rettificata_id`, ed è
      quello che legge l'arco N della lineage: `vendite.fatture_rettifiche` nasce solo dopo la numerazione;
    * il **reso con accredito** su una riga della fattura (`resi_righe_accrediti`, `attivita_fatturabili` e
      `commesse_attivita` per `fattura_riga_rettificata_id`): l'accredito nasce **prima** della nota. La domanda
      esiste già: `script.fn_check_fatture_con_rettifiche`;
    * la **contabilità**: una riga contabile POSTATA o una distinta CHIUSA (D-11).
  * ✅ **Non bloccano** (Tid, 2026-12-22): le compensazioni, i rimborsi, i riporti (`pagamenti.sistemazioni`) e i
    fondi. Le condizioni sono in D-11.
  * Il vincolo tecnico che regge la lista: `fk_fatture_righe_riga_rettificata` non ha `ON DELETE`. Una riga citata
    da un reso o da una nota non si cancella, e rigenerare la fattura vuol dire cancellarne le righe.
  * ⚠️ **Riscritta il 2026-12-22, dopo la seconda analisi critica** (S-2 e S-5 del §6; Tid). Sono superate la
    regola «si ritira ciò che ha prodotto lo step da cui si torna», la frase «scadenze, riepiloghi IVA e fondi
    restano validi» e la sede nella colonna `rollback`. Restano le liste «bloccano» e «non bloccano». Le righe
    superate restano per la storia.
  * **Perché**: `consuma_plafond_lotto` non scrive solo il registro. Mentre la fattura è ancora EMESSA cambia l'IVA
    delle righe e divide in due quelle coperte in parte (`riga_capofila_id`). Tolto il movimento, le righe restano
    divise, e un consumo rilanciato su di loro non dà il risultato di una fattura nata pulita: la parte ordinaria
    è esclusa dal giro e resta con l'IVA anche se il plafond è tornato capiente, la parte col titolo può essere
    divisa di nuovo. La fattura liberata non si può quindi tenere com'è.
  * ✅ **La regola** (Tid, 2026-12-22): **la fattura liberata si cancella e rinasce dalle sorgenti**. È la regola
    che la fattura ha già: non torna indietro di stato, si cancella e si rifà. Il verbo, nella stessa transazione
    e sotto il lock del contatore:
    1. toglie il numero dalle fatture della coda (D-9) e fa scendere contatore e data (D-3, D-4);
    2. cancella i movimenti di plafond di quelle fatture (D-10);
    3. cancella il tentativo SDI `DA_INVIARE` coi suoi eventi (D-2): `fk_fatture_sdi_fattura` non ha `ON DELETE`;
    4. fa la pulizia che «riporta in lavorazione» fa già (`vendite.fn_cleanup_fatture_by_ids`, con la sua porta):
       cancella le fatture coi loro satelliti, libera le attività fatturabili e ripristina i fondi col criterio di
       sempre (`vendite.fn_check_fondo_cancellabile`);
    5. porta il lotto in bozza (D-8).
  * **Che cosa sparisce con la fattura**: righe, riepiloghi IVA, scadenze, note, il ponte delle rettifiche, la coda
    di stampa (`ON DELETE CASCADE`) e il diario della fattura (`vendite.fatture_log`). Al giro successivo la
    fattura rinasce con un altro id, e i task di EMESSA e DEFINITIVA rigirano su righe intere.
  * **Le liste «bloccano» e «non bloccano» non cambiano**, e hanno una ragione in più: la riga citata da una nota di
    credito, da un reso o da un movimento non si cancella. I blocchi li dà la domanda, **prima**: la pulizia non
    deve trovare niente che la fermi a metà.
  * **Non serve più la colonna `rollback`** della pipeline: niente task di ritiro, il lavoro lo fa il verbo. La
    guida fatturazione resta vera («le uscite dell'operatore sono verbi»).
  * **Da fissare nel giro**:
    * la sede della **traccia** (i numeri liberati, i movimenti di plafond cancellati): non può essere
      `vendite.fatture_log`, che sparisce con la fattura. Serve una sede che le sopravvive, sul lotto;
    * se il verbo **chiama** `fn_riporta_lotto_a_draft` o ne condivide il nucleo. Una seconda copia della pulizia
      no (regola del 2);
    * il **PDF** già generato, che il database non lascia cancellare: resta, marcato come superato (S-4,
      decisa il 2026-12-23).
* ✅ **D-9 — Il numero della fattura si toglie da una porta sola** (Tid, 2026-12-22, decisione nuova dall'analisi
  critica).
  * **Revoca dichiarata**: `trgfn_fatture_guard_numero_fiscale` dice «Nessuna GUC di bypass». La regola si revoca
    il 2026-12-22 per la sola procedura di recupero.
  * **La porta**: «GUC transazionale + proprietario», la stessa di D-3. La accende il verbo di recupero e vale solo
    nella sua transazione. Un pass, due porte: il guard del numero fiscale e il guard di monotonia del contatore.
  * **Che cosa lascia fare**: solo `numero` → NULL. Restano vietati, anche col pass, la DELETE, il cambio a un
    altro numero e il cambio di registro, anno o serie. I due fratelli (`trgfn_fatture_guard_data_numerata`,
    `trgfn_fatture_numerata_non_annulabile`) si censiscono nel §4: si allineano alla stessa porta o non servono.
    ⚠️ Risolto dalla verifica (2026-12-22): **non servono**. Il guard della data scatta su `OLD.numero IS NOT NULL`
    e una data che cambia; quello dell'annullamento su `COALESCE(NEW.numero, OLD.numero)` e una destinazione
    ANNULLATA. L'UPDATE che toglie il numero passa da tutti e due, a una condizione: non tocca la data e non porta ad
    ANNULLATA nella stessa istruzione. Il pgTAP lo fissa.
  * **La forma della porta esiste già**: `vendite.fn_porta_reset_lotto_aperta(regclass)` («GUC + proprietario»,
    INVOKER, la GUC accesa solo dentro una primitiva chiusa). Anche lo spegnimento in apertura dei verbi esiste:
    `vendite.fn_riporta_lotto_a_draft` fa `set_config(…, '', true)` sulle sue due GUC. La porta nuova segue quella
    forma.
  * ⚠️ **Il tranello noto delle porte «GUC + proprietario»**: dentro un altro verbo SECURITY DEFINER scrive il
    proprietario, e la GUC l'app può accenderla da sé prima della chiamata. Ogni altro verbo DEFINER che scrive
    `vendite.fatture` o `vendite.registri_fatturazione_progressivi` deve spegnere la GUC, e serve il pgTAP del
    controesempio (GUC accesa dall'app davanti al verbo).
* ✅ **D-8 — Si liberano solo lotti interi** (Tid, 2026-12-22, decisione nuova dall'analisi critica).
  * **Il vincolo**: le fatture seguono lo stato del loro lotto (`trgfn_lotto_fatture_guard_stato_coerente`,
    `E_LOTTO_FATTURE_STATO_INCOERENTE`, DEFERRED). La coda si definisce sul secchio, il lotto no: più lotti numerano
    nello stesso secchio, e una coda che parte a metà di un lotto lo spezzerebbe. Per il lotto, inoltre,
    DEFINITIVA → EMESSA non esiste, e in DEFINITIVA è `CHIUSO` (`chiude_lotto`).
  * **La regola**: il primo numero liberabile è il primo numero di un lotto di cui nessuna fattura blocca (D-2,
    D-6). Il lotto torna intero da DEFINITIVA a EMESSA e si riapre; da lì valgono i verbi di oggi (riporta in
    lavorazione, rigenera, rinumera). La domanda dice il motivo («si parte dalla 186: il lotto della 185 contiene la
    180, inviata»).
  * **Scartata**: far uscire dal lotto la sola fattura liberata (più lavoro, su corse dei task e pipeline).
  * Una fattura sbagliata in un lotto che non si libera resta correggibile con la strada A (D-1).
  * ⚠️ **Completata dalla verifica** (2026-12-22). «Da lì valgono i verbi di oggi» era vero a metà:
    `script.fn_check_lotto_riportabile_a_draft`, il controllo di «riporta in lavorazione», rifiuta anche per le
    **righe già rettificate** (motivo 4) e per il **plafond consumato** (motivo 5). Tutti e due nascono prima del
    numero. Il motivo 4 è un blocco della domanda (D-6), e quindi su un lotto liberato non c'è. Il motivo 5 lo toglie
    il ritiro del consumo (D-10). Con D-6 e D-10, il lotto liberato si può riportare in lavorazione.
  * ✅ **Da dove si torna** (Tid, 2026-12-22): da DEFINITIVA **e da INVIATA** (D-2, strada B). Nella matrice
    `config.stati_doc_fiscale_transizioni` entrano quattro righe: DEFINITIVA → EMESSA e INVIATA → EMESSA, ciascuna
    per il lotto (`solo_lotto`) e per la fattura (`solo_fattura`).
  * **Che cosa vuol dire «si riapre»**, da fissare nel giro: il lotto ha tre assi più una data.
    `stato_doc_fiscale_id` è l'asse fiscale, quello della matrice. `stato_lotto` è il job, col suo vocabolario e
    le sue transizioni (`config.transizioni_stati_lotto_job`). `stato_operativo` vale APERTO, CHIUSO o ERRORE.
    `riaperto_il` la scrive oggi solo `fn_riporta_lotto_a_draft`. Il ponte ha i suoi `stato_doc_fiscale_id`,
    `stato_sdi_id` e `stato_esecuzione`.
  * ✅ **Una fattura sta in un lotto solo** (Tid, 2026-12-22, strada A). Lo schema del ponte la ammette in più
    lotti: l'unicità è su (`lotto_id`, `fattura_id`), e il guard di coerenza lo scrive («ammette 1:N, anche se oggi
    è 1:1»). Entra un vincolo di unicità su `fatturazione_lotti_fatture.fattura_id`, e il commento del guard si
    corregge. Il database non è in produzione: le righe che oggi lo violassero si sistemano con delle query, senza
    un changeSet di bonifica (Tid, 2026-12-22). Scartata la strada B, che liberava insieme tutti i lotti collegati.
  * ⚠️ **Riscritta il 2026-12-22, dopo la seconda analisi critica** (S-1 e S-2 del §6; Tid). Sono superati «il
    lotto torna da DEFINITIVA a EMESSA», le quattro righe della matrice e il paragrafo «che cosa vuol dire si
    riapre». Restano i lotti interi, la lettura dei motivi 4 e 5 e l'unicità su `fattura_id`. Le righe superate
    restano per la storia.
  * ✅ **«Liberabile» si decide sul numero, non sullo stato** (Tid, 2026-12-22). Un lotto entra nella procedura
    perché **ha fatture numerate**. I casi sono tre, e il verbo li tratta allo stesso modo:
    * il lotto **fermo a metà della numerazione**: `numera_fatture` numera una fattura per volta, ognuna nella sua
      transazione, e lo stato passa a DEFINITIVA solo dopo i task dello step. Se lo step si ferma, il lotto è
      ancora EMESSA e alcune fatture hanno già il numero;
    * il lotto **DEFINITIVA**;
    * il lotto **INVIATA** con i tentativi SDI ancora `DA_INVIARE` (D-2).
  * Per il lotto fermo a metà resta la strada di oggi: corretta la causa, si rilancia lo step, che riprende dalla
    fattura a cui si era fermato. La procedura serve quando l'errore sta in una fattura già numerata.
  * ✅ **Il lotto liberato torna in bozza** (Tid, 2026-12-22), non a EMESSA: le sue fatture si cancellano e
    rinascono (D-6). Il lotto resta lo stesso e resta aperto, come dopo «riporta in lavorazione»: bozza,
    `stato_operativo` APERTO, `riaperto_il` scritto, le corse dei task chiuse ad ANNULLATO, così il giro nuovo non
    le salta. Il lotto fermo a metà passa da EMESSA a bozza, col passaggio che c'è già.
  * **La matrice** `config.stati_doc_fiscale_transizioni`: nessuna riga nuova per la **fattura**. Per il **lotto**
    (`solo_lotto`) entrano DEFINITIVA → DRAFT e INVIATA → DRAFT; EMESSA → DRAFT c'è già (riga 2). L'azione di
    permesso è un'azione sua, chiesta dal verbo (S-8, decisa il 2026-12-23).
  * **I lotti interi restano**: il primo numero liberabile è il primo numero di un lotto di cui nessuna fattura
    blocca. Di quel lotto si liberano tutte le fatture numerate; quelle rimaste senza numero (lo step fermo a
    metà, una fattura in errore) seguono il lotto in bozza con la stessa pulizia.
  * **La data** (D-4) non cambia: viene dal lotto (`data_documento`), quindi le fatture rinate tengono quella
    vecchia. La data nuova, quando serve, si dà sul lotto in bozza con `fn_imposta_data_documento_lotto`.
  * **Costo dichiarato**: si rigenera tutto il lotto, non la sola fattura sbagliata, con le regole di oggi. Le
    fatture non sono mai uscite (D-2), quindi nessuno ha in mano il contenuto vecchio.
* ✅ **D-10 — Il consumo di plafond della fattura liberata si cancella** (Tid, 2026-12-22, dopo la verifica;
  confermata da Tid il 2026-12-22). ⚠️ Allargata il 2026-12-23 (S-3): si cancellano **tutti** i movimenti della
  fattura liberata, consumi e restituzioni, senza bloccare; il titolo che resta sopra il tetto è un avviso.
  * **Il fatto**: `consuma_plafond_lotto` gira nello step DEFINITIVA e scrive un movimento FATTURA per riga in
    `anagrafiche.soggetti_titoli_iva_movimenti`. Quel registro è «solo aggiunte»: il trigger
    `trg_soggetti_titoli_iva_movimenti_a03_append_only_upd_dlt` (`script.trgfn_prevent_modification_generic`)
    rifiuta UPDATE e DELETE a chiunque, proprietario compreso, e per costruzione non ha porte. In più
    `script.fn_check_annullo_movimento_titolo_iva` (motivo 1) annulla solo le forzature: il movimento di un
    documento «si corregge dal documento, con una nota di credito».
  * **Le due strade confrontate**: tutte e due chiedono una porta sul registro.
    * **Movimento opposto** (`annulla_movimento_id`, la forma che esiste per le forzature). Servirebbero tre
      cambi: l'unicità `uq_stiva_movimenti_documento`, che rifiuta un secondo movimento sulla stessa (titolo, tipo,
      fattura, riga); l'idempotenza di `fn_consuma_plafond_titolo_iva_righe`, che trovando il movimento vecchio non
      riconsumerebbe; il distacco dalla riga (`fattura_riga_id`), senza il quale la fattura non si rigenera più.
      Il distacco è un UPDATE, che il registro rifiuta.
    * **Cancellazione** («annullo della riga»). Unicità, idempotenza, FK sulla riga e accumulatore (che gestisce
      già la DELETE) funzionano come sono.
  * ✅ **La scelta** (Tid, 2026-12-22, confermata sulla proposta della verifica, come la strada più semplice): la
    **cancellazione**. Si cancellano solo i movimenti
    FATTURA delle fatture liberate, e solo dentro la procedura, con lo stesso pass di D-3 e D-9. Il trigger generico
    si sostituisce, su questa tabella, con un guard proprio che ha quella porta. La traccia va nel log della fattura
    (`vendite.fatture_log`; ⚠️ superato il 2026-12-22: la fattura liberata si cancella col suo diario, la sede
    della traccia è da fissare, vedi la riscrittura di D-6). La ragione sul modello: la fattura non è mai arrivata allo SDI (D-2), quindi il suo
    consumo, come il suo numero, non è mai diventato un fatto fiscale. Alla rinumerazione `consuma_plafond_lotto`
    rigira e riconsuma.
  * **Revoca dichiarata**: il registro «solo aggiunte», per la sola procedura di recupero. Vedi la guida
    [iva-risolutore-di-riga](../../../guide/iva-risolutore-di-riga.md) in testata. Il tranello delle porte di D-9 vale
    anche qui: ogni verbo DEFINER che scrive il registro spegne la GUC.
* ✅ **D-11 — Contabili e fondi: che cosa blocca** (Tid, 2026-12-22, dopo la verifica; la regola dei fondi
  confermata da Tid il 2026-12-22).
  * **La contabile**: la distinzione «interna» esiste già. `pagamenti.vendite_contabili.origine` vale MANUALE,
    AUTOMATICA o **GENERATA**, cioè prodotta dal sistema per fondi, rimborsi, compensazioni e ripensamenti.
    «Contabilizzata» ha due segni nel modello: la riga POSTATA (che porta il fondo a ESEGUITO, stato terminale, con
    `pagamenti.trgfn_vendite_contabili_righe_marca_fondo_eseguito`), oppure la distinta CHIUSA (`is_registrata`).
  * ✅ **La regola** (Tid, 2026-12-22): una contabile **contabilizzata blocca**. Una GENERATA non contabilizzata si
    ritira con la fattura, con lo stesso mezzo del reset di oggi (`fn_riporta_lotto_a_draft` ha già la porta
    `zeroerp.allow_contabile_riga_delete_override`; `vendite.fn_applica_cancellazione_fondo_fattura` cancella prima
    le righe, poi il fondo).
  * **Compensazioni, rimborsi, riporti** (`pagamenti.sistemazioni`) non bloccano (Tid). Nascono dall'eccedenza di
    un documento, cioè da un incasso o da una restituzione oltre il dovuto (`pagamenti.vw_eccedenze_da_sistemare`):
    dal lato della fattura d'origine la bloccano già gli incassi, e la distinta di un rimborso o di una
    compensazione, se contabilizzata. Resta da verificare nel censimento la fattura che **riceve** un riporto (un
    fondo MANUALE): rigenerandola, il ricalcolo dei fondi deve rimetterlo.
  * **I fondi** (`vendite.fatture_fondi_fattura_source`, da fattura sorgente a figlia: l'addebito sotto soglia, il
    canone RAI):
    * la liberata **riceve** un fondo: nessun problema, il fondo è un prodotto di EMESSA e resta valido;
    * la liberata **dà** un fondo a una fattura F: se la correzione cambia l'importo, anche il fondo su F va
      rifatto. Se F non è numerata, si ricalcola. Se F è numerata è congelata, e porterebbe un importo che non è
      più vero. Nello stesso secchio non capita: F viene dopo, quindi o sta nella coda e si libera con lei, o è
      inviata e la liberata sta sotto di lei. Il caso vero è F in un altro registro;
    * ✅ **la regola** (Tid, confermata il 2026-12-22): il fondo blocca solo quando la fattura che lo riceve è già
      numerata. Il fondo ESEGUITO blocca comunque, perché è contabilizzato.
* ✅ **D-12 — I legami della fattura stanno in un punto solo, calcolato come la lineage** (Tid, 2026-12-22, dopo la
  verifica). ⚠️ Riscritta il 2026-12-23 (Tid), in coda: niente archi nuovi nella lineage generale, i legami
  della fattura sono cosa della fatturazione e stanno a parte. Dei «due pezzi» qui sotto il primo è superato.
  * **Il bisogno** (Tid): ogni legame fra la fattura e qualcos'altro deve essere descritto e facile da trovare. I
    legami sono la nota di credito, il reso, il fondo, il riporto, il plafond, la contabile e l'incasso. Oggi ogni
    controllo li cerca da sé: `fn_check_fatture_con_rettifiche`, `fn_check_fatture_con_plafond_consumato`, e la
    procedura sarebbe la terza. È la regola del 2.
  * ✅ **Nessuna tabella nuova** (Tid, 2026-12-22). La lineage non è una tabella: `vendite.fn_documento_lineage_archi`
    calcola gli archi dai legami che esistono (FK e colonne `sorgente_*`), e la vista ne è la proiezione. I legami
    della fattura esistono già come FK. Una tabella che li ricopiasse sarebbe una seconda copia da tenere allineata,
    e prima o poi direbbe una cosa diversa dalla prima. Scartata anche una tabella polimorfica nuova, che oggi non
    esiste.
  * **I due pezzi**:
    * **archi nuovi nella lineage**, per i legami fra documenti: il fondo (da sorgente a figlia,
      `fatture_fondi_fattura_source`) e il riporto (da origine a destinazione, `pagamenti.sistemazioni`). Ci sono già
      l'arco N (fattura → fattura che la rettifica, per riga) e l'arco S (reso → fattura);
    * **una funzione «i legami della fattura»**, calcolata: una riga per legame, con il tipo, la controparte, lo
      stato e se blocca la liberazione, col motivo. Prende gli archi della lineage e aggiunge ciò che non è un
      documento: plafond, contabile, incasso.
  * **La leggono**: la domanda della procedura, il «riporta in lavorazione» (che ritira i suoi due controlli separati
    nello stesso giro) e il pannello della fattura (richiesta al team BE/FE). Le regole di blocco di D-6 e D-11
    stanno così in un posto solo.
  * **Ordine**: è il primo pezzo, prima della procedura (passo 4 della testata). La regola da seguire è
    [sorgente-polimorfa](../../../guide/sorgente-polimorfa.md) §8.
  * ⚠️ **Riscritta il 2026-12-23** (Tid). Tre scelte prese, e la forma confermata lo stesso giorno.
    * ✅ **La lineage generale non si tocca.** Risponde a «da quale documento nasce questo» e serve a tutti i
      documenti. I legami della fattura rispondono a «che cosa c'è attaccato a questa fattura, dove sta e come si
      disfa»: sono cosa della fatturazione e stanno a parte. Niente archi nuovi per fondo e riporto.
    * ✅ **È la mappa completa**: ogni voce dice anche **come si disfa**; dentro ci sono anche i **pezzi** della
      fattura; la leggono l'**assistenza** e la **procedura**.
    * **Le tre famiglie** (dal catalogo di dbdev, 2026-12-23: le FK verso `vendite.fatture` e verso i suoi
      satelliti, più i legami per sorgente; nessuna tabella ha un `fattura_id` senza FK):
      * **pezzi della fattura**, che nascono e muoiono con lei: righe, riepiloghi IVA, rate (`fatture_scadenze`),
        indirizzi, note, atti (`fatture_atti`), rettifiche di testata (`fatture_rettifiche`), diario
        (`fatture_log`), quota di arrotondamento (`fatture_arrotondamenti_scope`);
      * **atti dei passi**, ciò che la pipeline le ha fatto: i fondi applicati (EMESSA); il consumo o la
        restituzione di plafond, il numero col contatore, la coda di stampa e il PDF (DEFINITIVA); il tentativo SDI
        coi suoi eventi (INVIATA);
      * **legami con altro**, che esiste anche senza di lei: il lotto (il ponte), le attività fatturabili e i
        consumi (`attivita_consumi`), la commessa, la nota di credito che la rettifica (per riga), l'accredito di
        un reso, l'attività di commessa rettificata, il fondo verso un'altra fattura (sorgente e figlia), il riporto
        (`pagamenti.sistemazioni`), l'incasso (`pagamenti.vendite_movimenti`, anche per rata), la riga di distinta
        (`pagamenti.vendite_contabili_righe`, anche per rata e per fondo).
    * ✅ **La forma** (Tid, 2026-12-23; l'elenco dei tipi è una tabella di configurazione, e non contraddice
      «nessuna tabella nuova», che vieta la copia dei legami):
      * un **vocabolario dei tipi di legame**, una riga per tipo: famiglia, tabella dove sta, passo che lo crea,
        come si disfa, se di regola ferma. Non è una copia dei legami, che restano dove sono: è la descrizione dei
        tipi, letta dalla funzione, dal pannello e dalla guida. «Come si disfa» sta lì, in un posto solo;
      * una **funzione** che, dato un gruppo di fatture, restituisce una riga per legame trovato: tipo,
        controparte, stato, se si può disfare e perché no. Lavora su un gruppo perché «ferma» dipende da chi si
        libera insieme (la nota di credito dentro o fuori dalla coda);
      * un **presidio**: ogni FK verso `vendite.fatture` e verso i suoi satelliti deve avere il suo tipo nel
        vocabolario. Una tabella nuova attaccata alla fattura non si dimentica.
    * La leggono la domanda della procedura, il controllo del lotto e la pulizia (che ritirano
      `fn_check_fatture_con_rettifiche` e `fn_check_fatture_con_plafond_consumato`, chiamati in due punti) e il
      pannello della fattura (richiesta al team BE/FE).
* ✅ **D-13 — La gara con l'invio allo SDI** (Tid concorda, 2026-12-22): la soluzione in tre pezzi del §2.2.
* ✅ **D-7 — Il seme è un pavimento della coda** (Tid, 2026-12-22, dopo l'analisi critica). Dopo un cambio di
  `reset_policy` due secchi dello stesso registro e della stessa serie danno numeri alla stessa sequenza fiscale
  (lo stesso anno solare del documento, che è nella chiave `uq_fatture_numero`). I pericoli sono due:
  * **scendere sotto il seme** nel secchio nuovo: 201 … 210 nati dal seme 200. Liberati tutti, il contatore
    tornerebbe a 0 e ridarebbe l'1, già usato;
  * **liberare nel secchio vecchio** quando il nuovo è già andato avanti: liberare 181 … 200 mentre il nuovo è a 210
    lascia un buco nella sequenza (180, poi 201).
  * **La regola, una sola per i due casi**: il primo liberabile è **maggiore** di
    `vendite.fn_seme_secchio_progressivo(registro, anno, serie)` del secchio, cioè del più alto `last_numero` dei
    secchi che possono scontrarsi con lui. Il contatore non scende mai sotto quel valore. È un motivo della domanda
    («il registro ha cambiato modo di numerare: sotto la 201 non si libera»). Si riusa la funzione esistente, sotto
    il lock di `fn_blocca_sequenza_progressivo` che prende già il verbo.

La **sequenza è il secchio** (`registro`, `anno` del secchio, `serie`): «la più grande» e «l'ultima inviata» si
cercano lì dentro.

## 4. Censimento

Da fare: le decisioni sono prese (2026-12-22). Che cosa deve trovare è nel passo 1 della testata, e ogni decisione
del §3 dice il suo pezzo («da censire», «§4»).

⚠️ Aggiornato il 2026-12-22, dopo la verifica: il censimento parte dai fatti del §4.1 e chiude i punti del §4.2.

### 4.1 Fatti già accertati dalla verifica (2026-12-22, catalogo di dbdev)

Sono **struttura**, non conteggi: FK, vincoli, corpi delle funzioni, seed della pipeline e della matrice.

* **Confermati**: la matrice non ha DEFINITIVA → EMESSA; la riga 7 (EMESSA → INVIATA, `solo_fattura`) esiste. Il
  guard del numero dice «Nessuna GUC di bypass». Esistono `E_FATTURA_NUMERATA_NON_CANCELLABILE`,
  `E_FATTURA_NUMERO_NON_MODIFICABILE`, `E_FATTURA_RETTIFICATA_SENZA_NUMERO` e `E_LOTTO_FATTURE_STATO_INCOERENTE`.
  `uq_fatture_numero` è su (`registro_id`, `anno`, `COALESCE(serie, '')`, `numero`). Esistono
  `fn_blocca_sequenza_progressivo(bigint, varchar)` e `fn_seme_secchio_progressivo(bigint, smallint, varchar)`.
  In DEFINITIVA il lotto è `chiude_lotto`, e lo stato DEFINITIVA è `congela_fiscale`.
* **Le fatture nascono solo dentro un lotto**, note di credito comprese: l'unica funzione applicativa che inserisce
  in `vendite.fatture` è `vendite.fn_get_or_create_fattura_header(p_lotto_id, p_attivita_id)`.
* **I task per step** (`vendite.fatturazione_pipeline`, MASSIVO e GIORNALIERO uguali): DRAFT prende le attività,
  genera le righe e fa lo snapshot degli indirizzi; EMESSA genera e applica i fondi, ricalcola l'IVA e genera le
  scadenze; DEFINITIVA consuma il plafond, numera, popola le rettifiche e stampa; INVIATA prepara il payload SDI.
  La colonna `rollback` è vuota su tutte le righe.
* **Gli stati SDI** (`config.stati_sdi`): `DA_INVIARE`, INVIATA, CONSEGNATA, SCARTATA (codice interno). L'unica
  funzione DB che scrive `fatture_sdi` è `vendite.fn_prepare_sdi_payload`, e `zeroerp_app` ha DML diretto su
  `fatture_sdi` e `fatture_sdi_eventi`.
* **Ciò che punta a `vendite.fatture`** (FK): `fatture_indirizzi`, `fatture_rettifiche` (due colonne),
  `fatture_riepiloghi_iva`, `fatture_righe`, `fatture_scadenze`, `note_fatture`, `fatture_atti` (in cascata);
  `fatturazione_lotti_fatture`, `attivita_consumi`, `fatture_log`, `fatture_fondi_fattura` (`fattura_id` e
  `riferimento_fattura_id`), `fatture_fondi_fattura_source` (sorgente e figlia), `fatture_sdi`,
  `fatture_stampa_coda`; `pagamenti.vendite_movimenti`, `pagamenti.sistemazioni` (origine e destinazione),
  `pagamenti.vendite_contabili_righe`; `anagrafiche.soggetti_titoli_iva_movimenti`.
* **Ciò che punta a `vendite.fatture_righe`** (FK, nessuna con `ON DELETE` tranne `note_fatture`):
  `soggetti_titoli_iva_movimenti.fattura_riga_id`, `attivita_fatturabili` (`fattura_riga_id` e
  `fattura_riga_rettificata_id`), `commesse_attivita.fattura_riga_rettificata_id`,
  `fatture_righe.riga_rettificata_id` e `riga_capofila_id`, `resi_righe_accrediti.fattura_riga_rettificata_id`.
* **Il controllo di «riporta in lavorazione»** (`script.fn_check_lotto_riportabile_a_draft`) ha cinque motivi: lo
  stato non pre-fiscale, le fatture oltre il pre-fiscale, le fatture numerate, le righe rettificate
  (`fn_check_fatture_con_rettifiche`) e il plafond consumato (`fn_check_fatture_con_plafond_consumato`).

### 4.2 Da chiudere nel censimento

* i verbi DEFINER che scrivono `vendite.fatture`, `vendite.registri_fatturazione_progressivi` e il registro del
  plafond (D-9, D-10): ognuno spegne la GUC;
* i lettori di «inviata» (D-2), e la mail della fattura (D-2);
* ⚠️ superato il 2026-12-22 (il lotto torna in bozza come con «riporta in lavorazione», D-8): che cosa scrive, per
  ognuno dei tre assi del lotto, il ritorno a EMESSA;
* se il verbo chiama `fn_riporta_lotto_a_draft` o ne condivide il nucleo, e che cosa quel verbo oggi rifiuta su un
  lotto DEFINITIVA o INVIATA (D-6, D-8);
* la sede della traccia della liberazione, che sopravvive alla fattura (D-6);
* se, dopo la spezzatura delle righe, qualcuno ricalcola riepiloghi IVA e rate (S-2: nel servizio del consumo non
  c'è);
* il ricalcolo dei fondi per la fattura che riceve un riporto, quando la si rigenera (D-11);
* ⚠️ superato il 2026-12-22 (la colonna `rollback` non serve, D-6): il primo task da scrivere nella colonna
  `rollback` dello step DEFINITIVA;
* se qualcosa nel database rifiuta un titolo di plafond sopra il tetto mentre il lotto liberato è in bozza (S-3);
* le guide della testata ancora senza esito.

### 4.3 Esito del censimento (2026-12-23, catalogo di dbdev e backend in sola lettura)

Fatti di **struttura**: corpi delle funzioni, trigger, vincoli, registri. Tre punti toccano decisioni prese e
chiedevano una scelta di Tid: C-1, C-2 e C-3, decise il 2026-12-23.

**Punti che toccano decisioni prese**

* ✅ **C-1 — La fattura col PDF non si cancella** (tocca D-6 riscritta e S-4). Il PDF è un
  `documenti.documenti_generati` con sorgente FATTURA e `sorgente_id` = la fattura (lo scrive
  `stampa_coda_drainer_service`). Il registro delle sorgenti monta `documenti.documenti_generati` con azione
  `BLOCCA` (`script.fn_sorgente_guard_montaggi`): il trigger `trg_vendite_fatture_a10_sorgente_in_uscita_dlt`
  rifiuta la `DELETE` della fattura con `E_SORG_ORIGINE_REFERENZIATA`. Il PDF non si cancella
  (`trg_documenti_generati_a03_block_delete_dlt`) e non cambia sorgente
  (`trgfn_documenti_generati_protect_snapshot`). Lo step DEFINITIVA stampa: ogni fattura di un lotto che l'ha
  chiuso ha il suo PDF. Così «la fattura liberata si cancella e rinasce» si ferma al punto 4 di D-6. «Riporta in
  lavorazione» oggi non incontra il caso, perché prima di DEFINITIVA non si stampa. Le strade:
    * **la testata resta, si svuota e si riusa**: il verbo toglie numero, plafond, SDI, righe e satelliti, ma non
      cancella la riga di `vendite.fatture`. `vendite.fn_get_or_create_fattura_header` cerca già nel lotto una
      testata con la stessa chiave (cliente, tipo, natura, registro, serie, pagamento) prima di crearne una: la
      rigenerazione la ritrova e la riempie. Il PDF superato (S-4) resta legato alla sua fattura. Da regolare: la
      testata che la correzione non ritrova più (il cliente tolto dal lotto), che resta vuota col suo PDF;
    * **un'eccezione al `BLOCCA`** per il documento generato superato: la fattura si cancella e il PDF resta a
      puntare un id che non esiste più. Tocca [sorgente-polimorfa](../../../guide/sorgente-polimorfa.md) e il guard
      dei padri esistenti;
    * **cancellare il PDF**: è la revoca che S-4 ha escluso.

  **Decisa (Tid, 2026-12-23): la testata resta, si svuota e si riusa.** ⚠️ Corregge D-6 riscritta: la fattura
  liberata **non si cancella**. Il verbo le toglie numero, plafond, tentativo SDI, righe e satelliti, e lascia la
  riga di `vendite.fatture` nel lotto; la rigenerazione la ritrova per chiave e la riempie. Il PDF superato resta
  legato alla sua fattura. La pulizia comune (`fn_cleanup_fatture_by_ids`) oggi cancella anche la testata: il
  nucleo condiviso va diviso in «svuota» e «cancella». Da fissare nel giro: la testata che la rigenerazione non
  ritrova più, che resta vuota col suo PDF.
* ✅ **C-2 — I fondi di una fattura DEFINITIVA non si resettano** (tocca D-6 e D-11). La pulizia chiama
  `vendite.fn_reset_fondi_fattura`, che chiede a `vendite.fn_check_fondo_cancellabile`: se la fattura che ha
  ricevuto il fondo è in uno stato `congela_fiscale` (DEFINITIVA e INVIATA lo sono) risponde `FIGLIA_CONGELATA`, il
  fondo resta e nel diario va un avviso. Poi la `DELETE` della fattura urta le FK dei fondi
  (`fatture_fondi_fattura`, `fatture_fondi_fattura_source`, senza `ON DELETE`). Il verbo deve portare la fattura
  fuori dallo stato congelato **prima** della pulizia, e D-8 dice «nessuna riga nuova per la fattura» nella
  matrice. Si lega a C-1: se la testata resta, il suo stato deve comunque tornare in bozza.
  **Decisa (Tid, 2026-12-23): la fattura liberata torna in bozza col suo lotto.** ⚠️ Corregge D-8 riscritta: nella
  matrice entrano anche per la **fattura** (`solo_fattura`) DEFINITIVA → DRAFT e INVIATA → DRAFT, con l'azione
  della procedura (S-8), usabili solo dal verbo. Il verbo porta la fattura in bozza **prima** della pulizia, così
  i fondi si resettano con la regola di oggi.
* ✅ **C-3 — La traccia della liberazione scade** (tocca D-6). Le sedi sul lotto esistono: `vendite.event_log`
  (entità LOTTO, sola aggiunta, la usa già `fn_riporta_lotto_a_draft` con `LOTTO_RIAPERTO`) e
  `vendite.fatturazione_lotti_log`. Tutte e due hanno la pulizia a 750 giorni (`dbops.fn_cleanup_at_regola`), come
  `vendite.fatture_log`. I numeri liberati di un registro fiscale sono un fatto da tenere più di due anni.
  **Decisa (Tid, 2026-12-23): una tabella sua, senza scadenza.** Sola aggiunta: registro, anno, serie, numeri
  liberati, lotto, fattura, quando, chi, perché, e i movimenti di plafond cancellati. Nome e colonne nel giro.

**Punti chiusi**

* **Verbi DEFINER e porte** (D-9, D-10). Le funzioni che scrivono direttamente `vendite.fatture`,
  `vendite.registri_fatturazione_progressivi` e `anagrafiche.soggetti_titoli_iva_movimenti` sono tutte INVOKER.
  `vendite.fn_riporta_lotto_a_draft` è DEFINER e in testa spegne le sue GUC
  (`zeroerp.maintenance_reset_lotto_draft`, `zeroerp.allow_contabile_riga_delete_override`): è la forma che il
  verbo nuovo ripete per le porte nuove. Il contatore ha già la sua GUC, `zeroerp.maintenance_progressivi`, letta
  da `trgfn_registri_fatturazione_progressivi_guard_non_arretra`. Il registro del plafond non ha porte: il suo
  trigger «solo aggiunte» (`script.trgfn_prevent_modification_generic`) rifiuta sempre, e la porta di D-10 è da
  costruire.
* **«Riporta in lavorazione» e il nucleo comune** (D-6, D-8). `fn_riporta_lotto_a_draft` chiede il permesso dalla
  riga della matrice (`vendite.fn_guard_passaggio_lotto`), poi `script.fn_check_lotto_riportabile_a_draft`, che su
  un lotto DEFINITIVA o INVIATA rifiuta per quattro motivi: stato non pre-fiscale, fatture oltre il pre-fiscale,
  fatture numerate, plafond consumato. Anche `fn_cleanup_fatture_by_ids` rifiuta da sé le rettifiche e il plafond
  consumato. Il verbo nuovo quindi **non può chiamare** `fn_riporta_lotto_a_draft`: ne condivide il nucleo, cioè la
  pulizia, l'annullo dei task-run, il cambio di stato, la riapertura e l'evento, dopo aver tolto numero e plafond.
  La rettifica **dentro** l'insieme liberato (la nota e la sua fattura liberate insieme) la pulizia la ammette già;
  quella da fuori blocca, ed è giusto.
* **Il plafond sopra il tetto** (S-3). Nessun trigger rifiuta un titolo sopra il tetto: l'accumulatore
  (`trgfn_soggetti_titoli_iva_movimenti_accumulatore`) gestisce già la `DELETE` e rifiuta solo la somma
  **negativa** (`E_TITOLO_IVA_UTILIZZATO_NEGATIVO`). Il consumo legge un residuo negativo come capienza zero
  (`fn_consuma_plafond_titolo_iva_righe`): finché il titolo è sopra, le fatture nuove non consumano. Conseguenza
  per il verbo: l'accumulatore gira riga per riga, quindi le restituzioni si cancellano **prima** dei consumi,
  altrimenti la somma passa da un valore negativo. `fn_annulla_movimento_titolo_iva` (il contro-movimento) esiste
  solo per la FORZATURA e non serve qui: un movimento che resta tiene la FK alla fattura.
* **I lettori di «inviata»** (D-2). Nel database nessuna vista legge `vendite.fatture_sdi`, e nessuna funzione ne
  legge lo stato: la scrive solo `fn_prepare_sdi_payload`. `fn_sync_lotto_fatture_stato` legge lo stato INVIATA del
  **documento**, non il tentativo. La regola di D-2 e S-6 nasce quindi in un posto solo, un predicato nuovo.
  `script.fn_check_invia_email_documento` ha due motivi (azienda non scelta, documento senza file): quello di D-2
  e quello del PDF superato (S-4) sono nuovi.
* **Il ricalcolo dopo la spezzatura** (S-2). Il consumo cambia `iva_id` e quantità delle righe con una `UPDATE`
  diretta (`aggiorna_capofila_plafond`). Dopo non ricalcola nessuno: `vendite.fatture_righe` non ha trigger di
  ricalcolo, e riepiloghi IVA, totali e rate si rifanno solo nello step EMESSA. `fn_assign_numero_fattura` non
  ricalcola: verifica che i totali tornino. È un fatto del consumo di oggi, non di questo brief: va al team
  BE/FE come domanda, perché il lotto rigenerato ci ripassa.
* **Le guide**. [sorgente-polimorfa](../../../guide/sorgente-polimorfa.md): **coinvolta** da C-1 (la regola `BLOCCA`),
  contraddetta solo se Tid sceglie l'eccezione. [modello-documento-di-vendita](../../../guide/modello-documento-di-vendita.md):
  **contraddetta** dove dice che una fattura numerata si storna con la nota di credito, come la guida
  fatturazione; si aggiorna nel giro. [gestione-dei-pagamenti](../../../guide/gestione-dei-pagamenti.md): **coinvolta**
  da C-2 («non cade il fondo di una fattura già definitiva»). [automazione-db](../../../guide/automazione-db.md):
  coerente, e dice che `vendite.event_log` è storia in sola aggiunta (C-3).
  [integrazione-ai](../../../guide/integrazione-ai.md),
  [architettura-permessi-e-autorizzazioni](../../../guide/architettura-permessi-e-autorizzazioni.md),
  [gestione-pratiche](../../../guide/gestione-pratiche.md), [righe-del-documento](../../../guide/righe-del-documento.md),
  [uso-di-obsoleto](../../../guide/uso-di-obsoleto.md) e
  [pgtap-come-si-scrive-un-test](../../../guide/pgtap-come-si-scrive-un-test.md): cercate per parola (numero fiscale,
  DEFINITIVA, riporta in lavorazione, plafond), nessun punto tocca la procedura. Coerenti in prima lettura.

**Non chiuso**

* il ricalcolo dei fondi per la fattura che riceve un riporto, quando la si rigenera (D-11): dipende da C-1 e C-2;
* se il guard dei satelliti congelati (`trgfn_fattura_satellite_guard_congelamento`) lascia cancellare le righe di
  una fattura DEFINITIVA dalla porta della pulizia: da leggere quando C-2 è decisa.

## 5. Il giro

* [x] D-1 … D-9 decise da Tid (2026-12-22, dopo l'analisi critica)
* [x] Verifica dell'analisi: D-6 e D-8 riscritte, D-12 e D-13 decise, D-4 corretta (Tid, 2026-12-22)
* [x] D-10 (cancellazione del consumo di plafond) e D-11 (il fondo blocca solo verso una fattura numerata) confermate da Tid (2026-12-22)
* [x] Le risposte fiscali decise da Tid (D-4): scartata con stesso numero e data, numero mai trasmesso riusabile, la data la cambia solo l'operatore dentro l'intervallo che il programma propone, fuori termine si avvisa (2026-12-23)
* [ ] Le stesse, confermate dal commercialista: non ferma il giro
* [ ] Le righe del ponte che violano l'unicità su `fattura_id`, sistemate con delle query (D-8). Su dbdev, il
  2026-12-23, non ce n'è nessuna. Il vincolo entra col passo 2 (§10)
* [x] S-1, S-2 e S-5 decise da Tid: il lotto liberato torna in bozza e si rigenera, «liberabile» si decide sul numero; D-6 e D-8 riscritte (2026-12-22)
* [x] S-4, S-6 e S-7 decise da Tid: il PDF resta e si marca superato, lo stato SDI «in invio», la strada A è il secondo giro (2026-12-23)
* [x] S-3 e S-8 decise da Tid: si cancellano tutti i movimenti di plafond e si avvisa, la procedura ha un permesso suo (2026-12-23)
* [x] Censimento (§4.2): esito nel §4.3, con tre punti per Tid, C-1, C-2 e C-3 (2026-12-23)
* [x] C-1, C-2 e C-3 decise da Tid: la testata resta e si riusa, la fattura torna in bozza col lotto, la traccia ha una tabella sua (2026-12-23)
* [x] D-12 riscritta: i legami della fattura a parte dalla lineage, mappa completa con «come si disfa» e coi pezzi (Tid, 2026-12-23)
* [x] La forma di D-12 confermata da Tid: vocabolario dei tipi come tabella di configurazione, funzione, presidio (2026-12-23)
* [x] Primo pezzo: i legami della fattura (D-12), col ritiro dei due controlli separati (chiuso il 2026-12-23;
  l'ultima voce, pagine, guida e richiesta, non è committata). Via di Tid il 2026-12-23,
  range dei changeSet da `20261223-31` (occupati `-31` … `-40`, gli scheletri avanzati si tolgono a giro chiuso):
  * [x] `20261223-31`, la tabella `vendite.tipi_legami_fattura`: famiglia, sede (tabella, colonna, tramite), passo
    che crea, chi disfa (FATTURA, PULIZIA, RECUPERO, NESSUNO), come si disfa. Scritta e provata sullo scratch
    (2026-12-23)
  * [x] `20261223-32`, il seed di catalogo, 40 tipi (`80_data/sql/vendite/tipi_legami_fattura.csv`). Provato sullo
    scratch col contenuto del CSV: ogni FK verso la fattura e verso i suoi satelliti (righe, rate, tentativo SDI,
    atto di fondo, atti) ha il suo tipo, e ogni sede è viva. Il caricatore di Liquibase non è provato: lo prova
    l'apply (2026-12-23)
  * [x] Tid ha riletto la mappa: «per il resto va bene» (2026-12-23).
    * [x] il tipo CONSUMO (Tid, 2026-12-23): **la parte dei consumi non è ancora sviluppata**, per questo nessun
      verbo scrive `vendite.attivita_consumi.fattura_id`. Il tipo resta nell'elenco (il vincolo esiste, e il
      presidio vuole un tipo per ogni vincolo), con `chi_disfa` NESSUNO: una riga che ci fosse ferma. La frase lo
      dice, e **si riscrive quando i consumi vengono costruiti**: chi li costruisce decide chi stacca il legame
  * [x] la porta della tabella per `zeroerp_app`, sola lettura, nelle tre sedi: forward `90_end/20261223-33`,
    voce in `v_tabelle_sola_lettura_app` del loop `20260205-41`, blocco in `scripts/sql/provision_zeroerp.sql`.
    Provata sullo scratch insieme alla tabella; il pgTAP di postura sta col presidio (2026-12-23)
  * [x] la funzione dei legami per un gruppo di fatture: `vendite.fn_fatture_legami(bigint[])`, `20261223-34`
    (2026-12-23). Un ramo per tipo, `BEGIN ATOMIC`, `SECURITY INVOKER`. Per ogni legame: tipo, famiglia, sede,
    record, satellite per cui passa, fattura dall'altra parte, se quella è nel gruppo, chi lo disfa e due
    risposte: `ferma_pulizia` (ferma «riporta in lavorazione» e gli altri verbi d'uscita ordinari) e
    `ferma_recupero` (ferma anche la procedura). Provata sullo scratch, non applicata.
    * ✅ **Un valore in più nella mappa** (confermato da Tid, 2026-12-23): `chi_disfa` = `CONTROPARTE`, per i tre legami che
      disfa la fattura dall'altra parte (`NOTA_CREDITO_RIGA`, `FONDO_ATTO_DATO`, `FONDO_RIFERIMENTO`): se quella
      fattura è nel gruppo non fermano, se è fuori fermano. Prima erano `NESSUNO` e la regola del gruppo stava
      solo nella frase. Il riporto resta `NESSUNO`: la pulizia non lo toglie nemmeno con le due fatture insieme.
    * ✅ **Lo stato c'è** (Tid, 2026-12-23: «metti lo stato»): `stato` è lo stato del record della sede, dove ne
      ha uno (codice interno o colonna di stato, come testo; per NUMERO e ARROTONDAMENTO lo stato fiscale della
      fattura); `controparte_stato` è lo stato fiscale della fattura dall'altra parte.
    * ✅ **Una riga della mappa corretta dal confronto col catalogo** (confermata da Tid, 2026-12-23):
      `CODA_STAMPA` da `RECUPERO` a `FATTURA`.
      La sua chiave esterna è in cascata, e la regola «ciò che ferma non va via in cascata» la smentiva. Era già
      la decisione del test vecchio (CASCADE_DB). Nella procedura la toglie comunque la procedura: lo dice la frase.
    * **È la regola del tipo, non il giudizio sul record**: `vendite.fn_check_fondo_cancellabile` resta dov'è.
    * L'atto di fondo si legge dalla fattura che lo **riceve**; per chi lo dà è `FONDO_ATTO_DATO`.
  * [x] il pgTAP `db/pgtap/vendite/test-tipi-legami-fattura-v1.sql`, 14 test (2026-12-23): ogni FK ha il suo
    tipo, ogni sede è viva, ogni tipo ha il suo ramo nella funzione (da `pg_depend` e dal codice), la porta, la
    forma della funzione, e il caso della nota di credito dentro e fuori dal gruppo. Sullo scratch, **da
    proprietario**: 13 verdi; il 6 (rifiuto delle scritture dell'app) è rosso per costruzione da proprietario.
    ✅ Applicato da Tid su dbdev (`-31 … -34`) e lanciato: verde, anche come applicazione (2026-12-23).
  * [x] **Doppione sistemato** (Tid, 2026-12-23): `db/pgtap/vendite/test-cleanup-fattura-copertura-figlie-v1.sql`
    teneva **a mano** due inventari delle figlie della fattura e delle righe (GESTITA, CASCADE_DB, BLOCCO_VOLUTO,
    SCOPERTA_NOTA), la stessa informazione di `chi_disfa`. Riscritto: legge il vocabolario, 8 test al posto di
    11. «Ogni figlia è classificata» sta ora nel test dei legami (1 e 2), che copre anche le figlie dei
    satelliti, prima debito dichiarato. Restano qui: PULIZIA = nominata nella pulizia (anche col nome del padre
    di una partizione); FATTURA = chiave in cascata; ciò che ferma non va in cascata né si azzera; CONSUMO ancora
    vuoto; i due guard; «nominata prima»; il muro. Sullo scratch, da proprietario (è il suo runner): 8 verdi.
    ✅ Verde su dbdev dopo l'apply (Tid, 2026-12-23).
  * [x] il controllo del lotto, il controllo della fattura singola e la pulizia leggono i legami; i due controlli
    vecchi si ritirano. Scritto e provato sullo scratch (2026-12-23), `20261223-35 … -40`.
    ✅ **Applicato da Tid su dbdev, verifica critica fatta, pgTAP verdi, doc rigenerata, committato** (2026-12-23):
    * `-35` `vendite.fn_fatture_legami`: il tipo esce dal ramo. Con `EXPLAIN` su dbdev il filtro per tipo non
      scendeva nell'unione e il piano leggeva tutti e quaranta i rami; ora legge solo quelli chiesti (sei);
    * `-36` nasce `script.fn_check_fatture_legami_fermano_pulizia(bigint[])`: i due motivi di prima, campo per
      campo e nello stesso ordine (`E_FATTURE_RIGHE_RETTIFICATE`, `E_FATTURE_PLAFOND_CONSUMATO`), letti dai legami.
      ⚠️ **Corretto dalla verifica** (2026-12-23): il filtro `ferma_pulizia` valeva solo per le rettifiche, e il
      plafond fermava per elenco di tipi scritto nella check. Ora sta nel `WHERE` e vale per tutti e due: chi
      ferma lo dice `chi_disfa` del vocabolario. Stesso esito di prima, perché `PLAFOND` e `PLAFOND_RIGA` sono
      `RECUPERO`. Il piano legge ancora i soli sei rami (provato sullo scratch con `EXPLAIN`);
    * `-37`, `-38`, `-39`: i chiamanti. ⚠️ **Sono tre, non due**: oltre a `script.fn_check_lotto_fatture_demolibili`
      e a `vendite.fn_cleanup_fatture_by_ids` c'è `script.fn_check_fattura_eliminabile_da_lotto` (censito su
      dbdev da `pg_depend`, corpi, viste e commenti). I corpi di partenza sono verificati uguali al vivo;
    * `-40` ritira `script.fn_check_fatture_con_rettifiche` e `script.fn_check_fatture_con_plafond_consumato`;
    * pgTAP portati alla sede nuova: `test-reset-fattura-plafond-consumato-v1`, `test-elimina-fattura-da-lotto-v1`,
      `test-riporta-lotto-a-draft-v1` (un commento), `script/test-rubinetto-primo-motivo-v1`, e il test 6 di
      `test-cleanup-fattura-copertura-figlie-v1`; le due descrizioni in `codici_errore.csv`;
    * **che cosa cambia per chi chiama**: niente nei codici, nelle frasi e nei motivi. Nella pulizia il guard è
      uno: nel contesto dell'errore `detail` dice «Legami che fermano la pulizia: pulizia rifiutata» e `motivi`
      porta tutti e due i motivi quando ci sono entrambi (prima uno per volta);
    * ✅ **Due test in più** (verifica, 2026-12-23): `test-tipi-legami-fattura-v1` passa da 14 a 16. Il 15 e il 16
      chiedono alla **check** la nota di credito fuori e dentro il gruppo: fuori dà `E_FATTURE_RIGHE_RETTIFICATE`
      con una riga, dentro dà `[]`. Prima la regola del gruppo era provata solo sulla funzione dei legami, e
      nessun test costruiva fattura e nota insieme davanti alla check. Provato: tolto `ferma_pulizia` dalla
      check, il 16 diventa rosso. ⚠️ Il test ora chiede anche `-36`: si lancia dopo l'apply di `-35 … -40`;
    * sullo scratch, da proprietario: i sei test passano, coi due rossi di perimetro attesi da proprietario (il
      6 dei legami e il 9 del plafond: rifiuti dell'applicazione). ⚠️ Alcuni casi di `test-elimina-fattura` e
      `test-riporta-lotto` pescano dai dati: sullo scratch possono essere saltati. Li lancia Tid su dbdev.
    * ✅ **Decisa da Tid, strada B** (2026-12-23): **un motivo solo, generico**, per tutti gli altri legami che
      fermano. Un codice d'errore nuovo; il motivo porta l'elenco dei legami e, per ognuno, la frase
      `come_si_disfa` del vocabolario. Un tipo nuovo ha il suo messaggio con la sola riga nel vocabolario. I due
      motivi che esistono (`E_FATTURE_RIGHE_RETTIFICATE`, `E_FATTURE_PLAFOND_CONSUMATO`) restano con le loro frasi.
      Scartate: A, lasciare l'errore grezzo; C, un codice per legame (un secondo posto da tenere allineato al
      vocabolario). **Si fa come primo passo della procedura**, che deve comunque dire perché una fattura non si
      recupera: sta nella voce «La procedura», qui sotto. La domanda di partenza era: gli altri legami che fermano (incasso, distinta, riporto,
      tentativo SDI, PDF, atto di fondo dato a un'altra fattura) non hanno un motivo loro. Oggi li fermano lo
      stato, il numero o i controlli del loro dominio; dove non arrivano resta l'errore grezzo di chiave
      esterna. Dare loro un motivo vuol dire un codice e una frase nuovi (ricaduta BE/FE).
  * [x] doc auto-generata, guida, richiesta al team BE/FE per il pannello (2026-12-23). ✅ Scritte le tre pagine
    `manual/` che mancavano (`vendite/manual/tipi_legami_fattura.md`, `vendite/manual/fn_fatture_legami.md`,
    `script/manual/fn_check_fatture_legami_fermano_pulizia.md`): entrano nelle schede alla prossima
    rigenerazione della doc. ✅ Esito delle guide (`scripts/guide_coinvolte.py` sui sei oggetti): una guida,
    `guide/fatturazione.md`, **indietro e aggiornata**: in «Chi può uscire da un lotto, e la porta del reset»
    non diceva che cosa ferma un'uscita; ora c'è il paragrafo sui legami, col rimando alla scheda del
    vocabolario, e tre voci nel «Vedi anche». La guida dedicata ai legami resta fra le guide da fare. ✅ La
    richiesta al team è il §7. ✅ La doc auto-generata è rigenerata
    da Tid dopo l'apply (2026-12-23): sono nate le pagine di `vendite.tipi_legami_fattura`,
    `vendite.fn_fatture_legami` e `script.fn_check_fatture_legami_fermano_pulizia`, sparite quelle delle due check
    ritirate. Restano le tre pagine `manual/`, l'esito delle guide e la richiesta al team. Dalla verifica
    (2026-12-23), ciò che il ritiro di `-40` lascia indietro e che questo passo chiude:
    * ✅ pagine `manual/` **ritirate** (Tid, 2026-12-23): `script/manual/fn_check_fatture_con_rettifiche.md` e
      `script/manual/fn_check_fatture_con_plafond_consumato.md`, cancellate dal working tree prima dell'apply di
      `-40`. Le pagine auto-generate delle due funzioni e le voci dell'indice di `script` spariscono con la
      rigenerazione della doc, dopo l'apply;
    * ✅ pagine `manual/` che nominavano le due check ritirate, **riscritte sulla check dei legami** (Tid,
      2026-12-23): `script/manual/fn_check_lotto_fatture_demolibili.md`,
      `script/manual/fn_check_fattura_eliminabile_da_lotto.md`, `anagrafiche/manual/soggetti_titoli_iva_movimenti.md`.
      ⚠️ I loro «Vedi anche» puntano alla pagina auto-generata di `script.fn_check_fatture_legami_fermano_pulizia`,
      che nasce con la rigenerazione della doc dopo l'apply;
    * pagine `manual/` **che mancano**: `vendite.tipi_legami_fattura`, `vendite.fn_fatture_legami`,
      `script.fn_check_fatture_legami_fermano_pulizia`;
    * **al team BE**: rigenerare `backend/apps/core/services/error_policies_generated.py`
      (`genera_error_policies`). Le due descrizioni cambiate in `codici_errore.csv` entrano nei commenti del file
      generato, e `apps/core/tests/test_error_policies_divergenza_db.py` confronta il file col catalogo: resta
      rosso in CI finché il BE non rigenera. Nessun codice, classe o frase cambia;
    * [brief-db-revisione-script](../../work-in-progress/brief-db-revisione-script.md), tabella dei building block del giro delle
      check: nomina ancora le due check ritirate come sede dei motivi delegati. La sede è
      `script.fn_check_fatture_legami_fermano_pulizia`. Quel brief è di un'altra sessione: lo allinea chi lo tiene.
* [ ] La procedura, in passi:
  * [x] **Il motivo generico dei legami che fermano la pulizia** (strada B; proposta approvata da Tid il
    2026-12-23, range da `20261223-61`). Scritto e provato sullo scratch. ✅ **Applicato da Tid su dbdev con
    `-63` della verifica, pgTAP verdi, doc rigenerata, committato** (2026-12-23):
    * `20261223-61`: `script.fn_check_fatture_legami_fermano_pulizia` dà un terzo motivo,
      `E_FATTURE_LEGAMI_FERMANO` (`reason` `LEGAMI_FERMANO`, `reason_key`
      `vendite.lotti.azione_reason.legami_fermano`): `dettaglio` quante fatture, `valori` quante fatture e i
      tipi di legame, e in più `legami`, un elemento per tipo con `tipo`, `descrizione`, `quanti`, `fatture`,
      `come_si_disfa`. Il corpo di partenza è verificato uguale al vivo. Nello stesso changeSet il COMMENT di
      `script.fn_check_lotto_fatture_demolibili`, che elenca i motivi (ora cinque); il suo corpo e quello della
      pulizia non cambiano, accodano la risposta com'è;
    * **che cosa entra nell'elenco** (Tid, 2026-12-23): tutto ciò che il vocabolario dà per «ferma la pulizia»,
      tranne i sei tipi dei primi due motivi. Nessun altro elenco a mano: su una fattura numerata nomina anche
      NUMERO, PDF e SDI, e il primo motivo sollevato resta quello sul numero;
    * `20261223-62`: `script.fn_check_fattura_eliminabile_da_lotto` mette al motivo nuovo la `reason_key` al
      singolare, `vendite.lotti.azione_reason.fattura_legami_fermano`, come fa per il plafond;
    * catalogo: una riga in `config/codici_errore.csv` (CONFLITTO_STATO) e una in `config/messaggi_errore.csv`
      (id 1745, due segnaposto). Le carica il loro mirror all'apply: il caricatore non è provato da qui;
    * pgTAP `vendite/test-tipi-legami-fattura-v1.sql`, da 16 a 21 test: l'incasso ferma anche con la nota nel
      gruppo; `legami` col «come si disfa» del vocabolario; l'ordine dopo le rettifiche; la chiave al singolare
      sulla porta della fattura; il motivo sollevato con la sua frase;
    * prova sullo scratch, da proprietario, col catalogo errori simulato: il test dei legami 20 verdi su 21 (il
      6 è il rifiuto dell'applicazione, rosso per costruzione da proprietario); gli altri trentuno pgTAP che
      toccano i controlli e i verbi d'uscita dal lotto senza differenze prima e dopo. ⚠️ Sullo scratch non ci
      sono dati: i casi che pescano fatture vere possono essere saltati;
    * **da lanciare su dbdev dopo l'apply**: `vendite/test-tipi-legami-fattura-v1`,
      `script/test-check-lotto-motivi-valori-v1`, `vendite/test-available-actions-lotto-v1`,
      `vendite/test-elimina-fattura-da-lotto-v1`, `vendite/test-riporta-lotto-a-draft-v1`,
      `vendite/test-reset-fattura-plafond-consumato-v1`, `vendite/test-fatturazione-reset-lotto-draft`,
      `script/test-rubinetto-primo-motivo-v1`. ⚠️ Da guardare lì: un test che asserisce l'elenco **esatto** dei
      motivi di un lotto con fatture numerate, incassate o col PDF riceve ora un motivo in più;
    * ⚠️ la seconda lettura dei legami chiede trentaquattro rami invece di sei: il piano si guarda con `EXPLAIN`
      su dbdev dopo l'apply (la misura può solo smentire);
    * pagine `manual/` delle tre check e guida della fatturazione allineate; richiesta al team: K-4 e K-1 del §7;
    * il motivo sulla regola `ferma_recupero` nasce col verbo della procedura, riusando lo stesso pezzo.
  * [x] **La domanda «che cosa si può recuperare»** (2026-12-23; P-1 e P-2 accolte da Tid, range da
    `20261223-64`). Scritta e provata sullo scratch. ✅ **Applicata da Tid su dbdev, verifica critica fatta, pgTAP
    verdi, doc rigenerata** (2026-12-23); baseline B-7 allineata per la riga del giro. Dettaglio nel §8.4: predicato SDI
    (D-2, S-6), motivi del gruppo sulla regola `ferma_recupero`, avviso del PDF uscito (S-6) e del titolo sopra il
    tetto (S-3), seme (D-7), lotti interi su tutti i loro contatori (D-8, P-1), punti di partenza.
  * [x] **Il permesso, la traccia, il vincolo del ponte** (2026-12-23; Q-1, Q-2, Q-3 accolte da Tid, numeri
    `20261223-72 … -75`). Scritti e provati sullo scratch. ✅ **Applicati da Tid su dbdev, verifica critica fatta,
    pgTAP verdi, doc rigenerata, committato** (2026-12-23). Dettaglio nel §10.1: l'azione
    `recupera_numeri_fatture` (S-8), `vendite.recuperi_numeri` e `vendite.recuperi_numeri_fatture` (C-3), l'unicità
    su `fatturazione_lotti_fatture.fattura_id` (D-8, P-5).
  * [x] **Il verbo** (2026-12-24; R-1 … R-5 accolte da Tid il 2026-12-23, numeri `20261223-87 … -99`). Scritto e
    provato sullo scratch. ✅ **Applicato da Tid su dbdev, verifica critica fatta, pgTAP verdi dal runner, doc
    rigenerata, committato** (2026-12-24). Dettaglio nel §11.6: la porta e i tre guard (D-3,
    D-9, D-10), l'evento `SUPERATO` (S-4, R-3), i due nuclei e i verbi che li chiamano (D-6, C-1, C-2, R-4), il
    verbo con l'elenco atteso (R-2), la testata vuota che esce dal lotto (R-1), le cinque righe della matrice
    (D-8, R-5).
  * [x] Il resto (passo 4), **applicato da Tid e committato il 2026-12-24** (§12.7 «Esito dell'apply»): guard su
    `fatture_sdi` (D-13, T-2), lo stato SDI «in invio» (S-6, T-4), il motivo che ferma la mail del PDF superato
    (S-4) e quello della fattura non ancora inviata (T-1), sulle tre strade (T-3). ⚠️ La riga qui sotto è quella di prima del passo 3, e resta come storia: verbo, porte (D-3, D-9, D-10), le due righe nuove del lotto nella matrice (D-8), la pulizia che svuota le fatture senza cancellarle e porta lotto e fatture in bozza (D-6, C-1, C-2), la tabella della traccia (C-3), guard su `fatture_sdi` (D-13), lo stato SDI «in invio» (S-6), l'evento «superato» del PDF col suo motivo di blocco della mail (S-4), l'avviso del PDF scaricato nella domanda (S-6), l'avviso del titolo sopra il tetto (S-3), l'azione di permesso della procedura (S-8)
* [ ] Richiesta al team BE/FE: la mail dopo lo SDI, la lista della procedura, il rifiuto dell'invio SDI su una fattura senza numero, il pannello dei legami, lo stato «in invio» scritto e confermato prima della chiamata allo SDI (S-6)
* [x] Guide aggiornate col verbo (2026-12-24): fatturazione, numerazione §6.7, cruscotti-fatturazione §7.2, iva-risolutore-di-riga (D-10), permessi §2.3, documenti-e-stampe (l'evento `SUPERATO`), modello-documento-di-vendita. Esiti nel §11.6
* [x] Guide del passo 4 (2026-12-24): documenti-e-stampe §6.1, gestione-mail «Quando un documento non si può spedire», fatturazione «I tentativi di invio allo SDI: partita, inviata». Esiti nel §12.7
* [ ] Secondo giro, la strada A (S-7): analisi, poi il verbo; al team BE/FE la rigenerazione delle righe sul posto

## 6. Seconda analisi critica (2026-12-22)

Fatta sul catalogo di dbdev, sulle guide di fatturazione e, in sola lettura, sul backend. Sono fatti di
**struttura** (corpi delle funzioni, vincoli, seed della pipeline, testo delle guide), non conteggi. Ogni punto
chiede una scelta di Tid. Decise il 2026-12-22: S-1, S-2 e S-5. Decise il 2026-12-23: S-4, S-6 e S-7. Aperte:
nessuna (S-3 e S-8 decise il 2026-12-23).

### 6.1 Punti che toccano decisioni prese

* ✅ **S-1 — Il lotto numerato a metà non è coperto** (tocca D-8 e la tabella del §1). **Decisa** (Tid,
  2026-12-22): «liberabile» si decide sul numero, vedi la riscrittura di D-8. `numera_fatture` numera una
  fattura per volta, ognuna nella sua transazione (`_run_per_fattura_task`), e lo stato delle fatture si allinea a
  DEFINITIVA solo **dopo** i task dello step. Se lo step si ferma a metà (una nota di credito col padre senza
  numero, il cancello delle date), il lotto resta EMESSA con alcune fatture **numerate e ancora in EMESSA**. «Il
  rollback riporta indietro il contatore» vale per la singola fattura, non per lo step. Per quel lotto le righe
  nuove della matrice (DEFINITIVA → EMESSA, INVIATA → EMESSA) non servono: non c'è un passaggio di stato da fare,
  c'è solo il numero da togliere. «Riporta in lavorazione» lo rifiuta già (fatture numerate). È il caso in cui
  l'errore si scopre prima.
* ✅ **S-2 — Lo step DEFINITIVA riscrive le righe della fattura** (tocca D-6 e D-10). **Decisa** (Tid,
  2026-12-22): la fattura liberata si cancella e rinasce, il lotto torna in bozza, vedi D-6 e D-8. Scartata la
  strada di ricucire le righe nel verbo: la spezzatura è scritta nel backend, e il suo inverso nel database
  sarebbe una seconda copia della stessa logica. `consuma_plafond_lotto` non
  scrive solo il registro: mentre la fattura è ancora EMESSA cambia l'IVA delle righe e **spezza** quelle coperte
  in parte (due righe sorelle, `riga_capofila_id`). Quindi «tornando a EMESSA i prodotti di EMESSA restano validi»
  non è vero per una fattura con un titolo a plafond: le righe sono quelle di dopo il consumo. Cancellare il solo
  movimento (D-10) lascia le righe spezzate su un consumo che non c'è più, e alla rinumerazione il consumo rigira
  su righe già spezzate, con una capienza che nel frattempo può essere cambiata. Da censire: se dopo la
  spezzatura qualcuno ricalcola riepiloghi IVA e rate (nel servizio del consumo non l'ho trovato).
* ✅ **S-3 — D-10 cancella solo i movimenti FATTURA, ma la procedura libera anche le note di credito** (D-5). Il
  registro ha tre tipi: FATTURA, NOTA_CREDITO, FORZATURA (`chk_stiva_movimenti_tipo`). La nota liberata ha
  movimenti NOTA_CREDITO, la restituzione, che restano. E cancellare una restituzione non è simmetrico al
  cancellare un consumo: toglie capienza al titolo, che un'altra fattura può avere già usato.
  **Decisa (Tid, 2026-12-23): si cancella tutto e si avvisa, senza bloccare.** La procedura cancella tutti i
  movimenti di plafond delle fatture liberate, FATTURA e NOTA_CREDITO, senza casi speciali (D-10 allargata). Se
  dopo le cancellazioni un titolo resta sopra il tetto, la domanda lo riporta come **avviso**. La ragione: la nota
  di credito non sparisce, il lotto torna in bozza e la rigenera, e rinascendo restituisce di nuovo; lo sforamento
  dura il tempo della correzione. Diventa vero solo se la correzione riduce o elimina la nota, ed è un fatto reale
  che l'avviso fa vedere. Da censire: se qualcosa nel database rifiuta un titolo sopra il tetto mentre il lotto è
  in bozza (§4.2).
* ✅ **S-4 — «Si ritira il PDF» contraddice la guida delle stampe** (tocca D-6). [documenti-e-stampe](../../../guide/documenti-e-stampe.md):
  «Un documento generato non si cancella e non cambia», lo rifiuta il database per il record, gli eventi e il
  file. Il PDF col numero vecchio o resta, marcato come superato, o è una quarta revoca da dichiarare (dopo il
  contatore, il guard del numero e il registro del plafond).
  **Decisa (Tid, 2026-12-23): il PDF resta e si marca superato.** Nessuna revoca. Il verbo scrive sul documento
  generato un evento nuovo, «superato»: il vocabolario degli eventi (`chk_documenti_generati_eventi_evento_tipo`,
  oggi GENERATO, SCARICATO, ALLEGATO_AGGIUNTO, RISTAMPA_FEDELE, INVIATO_EMAIL) prende una voce, e aggiungere un
  evento non tocca l'immutabilità del documento. Un PDF superato non si spedisce per mail:
  `script.fn_check_invia_email_documento` dà il suo motivo di blocco, che la lista delle stampe mostra sulla
  riga. Da fissare nel giro: il nome dell'evento, e come il documento superato si ritrova quando la fattura a cui
  puntava è stata cancellata (D-6).
* ✅ **S-5 — La sede nella colonna `rollback` della pipeline** (tocca D-6). **Chiusa** dalla decisione su S-2
  (2026-12-22): la colonna non serve, il lavoro lo fa il verbo. La guida fatturazione dice che le uscite
  dell'operatore **non** passano dal rollback della pipeline, sono verbi; l'ultimo task di rollback è stato
  ritirato il 2026-11-24 perché nessun percorso lo eseguiva. In più i task di rollback li esegue il backend, uno
  per volta: non stanno nella transazione unica sotto il lock del contatore che il §2.2 chiede al verbo. E i task
  dello step sono configurazione per utility e tipo documento: il verbo deve sapere disfare ciò che lo step ha
  fatto **per quel lotto**.

### 6.2 Punti che mancano

* ✅ **S-6 — La gara con lo SDI non si chiude coi lock** (D-13). Spedire è un effetto esterno: il backend manda il
  file e **poi** scrive INVIATA. In mezzo il verbo trova `DA_INVIARE`, lo cancella e libera il numero di una
  fattura già partita; il guard su `fatture_sdi` rifiuta la scrittura dopo, ma il file è allo SDI. Serve uno stato
  «in invio» scritto e confermato **prima** della chiamata, che conta come inviata (D-2). Oggi nessuno, né DB né
  backend, scrive INVIATA, CONSEGNATA o SCARTATA: l'invio non è costruito. Due conseguenze: ogni fattura numerata è
  «non inviata», e con la regola della mail di D-2 nessuna fattura si può spedire per mail finché l'invio non c'è.
  **Decisa (Tid, 2026-12-23), in tre parti.**
    * **Lo stato «in invio».** `config.stati_sdi` prende uno stato nuovo. Il backend lo scrive e lo conferma
      (commit) **prima** di chiamare lo SDI. La regola di D-2 diventa: è **inviata** la fattura con un tentativo
      in qualunque stato diverso da `DA_INVIARE`. Se la chiamata finisce in un errore incerto il tentativo resta
      «in invio» e la fattura non si libera: si sbaglia dal lato sicuro. Entra nella richiesta al team BE/FE.
    * **La mail: D-2 resta com'è.** La mail della fattura parte solo dopo lo SDI. Conseguenza dichiarata: finché
      l'invio allo SDI non è costruito nessuna fattura si spedisce per mail; per provare la mail in sviluppo lo
      stato SDI si scrive a mano.
    * **Il PDF scaricato è un avviso, non un blocco.** Lo scarico lascia già l'evento SCARICATO sul documento
      generato: la domanda della procedura lo riporta come avviso sulla fattura, e non la ferma.
* ↪ **S-7** (la strada A è il secondo giro): resta nel [documento vivo](../../work-in-progress/brief-db-fattura-numerata-non-inviata.md), §6.2.
* ✅ **S-8 — Chi può lanciare la procedura.** Il brief non lo dice. Per la guida del modello (§6) l'azione sta sulla
  riga della matrice, e una riga senza azione chiede solo il permesso sul documento. Per la regola «chi può farlo
  può anche disfarlo» sarebbe `numera_fatture_lotti`; per una procedura eccezionale che abbassa un contatore
  fiscale può volere un'azione sua.
  **Decisa (Tid, 2026-12-23): un permesso suo.** Nasce un'azione di processo solo per la procedura, che il seed
  non dà a nessun profilo: la assegna Tid. La chiede il **verbo** (`script.fn_guard_azione`), non solo la riga
  della matrice: il lotto fermo a metà passa dalla riga EMESSA → DRAFT, che porta già `numera_fatture_lotti`, e da
  lì la procedura si aprirebbe a chiunque numera. La stessa azione sta sulle due righe nuove del lotto (D-8). Il
  nome si fissa nel giro.

### 6.3 Fatti a lato

> ↪ **Resta nel [documento vivo](../../work-in-progress/brief-db-fattura-numerata-non-inviata.md), §6.3**: i fatti a lato, per intero.

## 7. Richiesta al team BE/FE — primo pezzo, i legami della fattura (2026-12-23)

Il lato DB è applicato su dbdev e committato. Il percorso è censito in lettura sul backend e sul frontend
(2026-12-23): l'elenco è chiuso. **Cambia per primo il DB, ed è già cambiato**: il backend emette oggi gli stessi
codici e le stesse frasi di prima.

| # | Che cosa | File | Quando |
| --- | --- | --- | --- |
| K-1 | Rigenerare il file generato degli errori (`genera_error_policies`). Le descrizioni di `E_FATTURE_RIGHE_RETTIFICATE` e `E_FATTURE_PLAFOND_CONSUMATO` nel catalogo nominano la check nuova, e il file le porta nei commenti: `test_error_policies_divergenza_db.py` resta rosso finché non si rigenera. Nessun codice, classe o frase cambia | `backend/apps/core/services/error_policies_generated.py` (righe 1124 e 1126) | **subito**: sblocca la CI |
| K-2 | Niente da cambiare, solo da sapere. Nell'errore della pulizia il contesto `detail` è ora «Legami che fermano la pulizia: pulizia rifiutata» per tutti e due i motivi, e `motivi` li porta entrambi quando ci sono entrambi (prima uno per volta). Censito: nessun file del backend o del frontend confronta quel testo | — | — |
| K-4 | Due chiavi nuove nei locales, italiano e inglese, per il motivo generico dei legami (`20261223-61`, `-62`): `vendite.lotti.azione_reason.legami_fermano` (porte del lotto: «il lotto contiene fatture con legami che ne impediscono la pulizia…») e `vendite.lotti.azione_reason.fattura_legami_fermano` (la fattura singola). Il motivo porta `legami`, un elemento per tipo con `descrizione`, `quanti`, `fatture`, `come_si_disfa`: chi vuole può mostrarlo nel tooltip o nel dettaglio dell'errore, senza un elenco suo. Poi K-1 di nuovo: il codice `E_FATTURE_LEGAMI_FERMANO` entra nel file generato e, se serve, in `error_messages_fallback.py` | `frontend/src/locales/it.json`, `en.json`; `backend/apps/core/services/error_policies_generated.py`, `error_messages_fallback.py` | **prima o insieme** all'apply di `-61`: dopo la rigenerazione della doc `scripts/check_i18n_keys.py` è rosso finché le chiavi mancano |
| K-3 | Il pannello dei legami della fattura, per l'assistenza: una lettura di `vendite.fn_fatture_legami` con un gruppo di una fattura. Il modello esiste già per bolla e contratto (`legami_views`, «i legami per la conferma dell'annullo») | `backend/apps/vendite/api/legami_views.py`, le rotte della fattura, la scheda della fattura nel frontend | col giro della procedura: non blocca niente |

**Il contratto di K-3.** `vendite.fn_fatture_legami(<elenco di id fattura>)`, eseguibile dall'applicazione, legge
sotto la RLS di chi chiama. Una riga per legame, già ordinata da `ordine`:

* `tipo`, `famiglia`, `descrizione`: che cos'è. La descrizione è in italiano e viene dal vocabolario: se serve la
  traduzione, la chiave si costruisce dal `tipo` e la decide il team;
* `tabella`, `record_id`, `tramite_id`: dove sta, e per quale riga, rata o tentativo passa;
* `stato`: lo stato del record, dove ne ha uno;
* `controparte_fattura_id`, `controparte_stato`, `nel_gruppo`: la fattura dall'altra parte, quando c'è. Con una
  fattura sola `nel_gruppo` è sempre falso;
* `chi_disfa`, `come_si_disfa`: la regola e la frase per chi deve disfarlo;
* `ferma_pulizia`, `ferma_recupero`: le due risposte. Il pannello **le mostra**, non le ricalcola da `chi_disfa`.

⛔ Il pannello non tiene un suo elenco dei tipi né una sua regola di «ferma»: il vocabolario
`vendite.tipi_legami_fattura` è l'unico posto, e un tipo nuovo arriva al pannello da sé.

**Che cosa arriva dopo, e non è di questo passaggio**: il motivo generico per gli altri legami che fermano (strada
B, un codice nuovo) nasce col primo passo della procedura; la sua riga entra nella richiesta della procedura (§5),
insieme alla mail dopo lo SDI, alla lista della procedura, al rifiuto dell'invio SDI senza numero e allo stato «in
invio».

## 8. Proposta del resto della procedura — primo passo, la domanda (2026-12-23)

Presentata in chat a Tid il 2026-12-23, alla ripresa del brief. **Niente è scritto**: i changeSet partono col suo
ok e col range. I fatti qui sotto sono di **struttura** (corpi delle funzioni e vincoli, dalla doc auto-generata
rigenerata dopo `20261223-63`).

### 8.1 Che cosa esiste già, e che cosa la domanda riusa

| Oggetto | Che cosa dà | La domanda |
| --- | --- | --- |
| `vendite.fn_fatture_legami` | per un gruppo di fatture, ogni legame con `ferma_recupero` (ferma chi non ha nessuno che lo disfa, o la controparte fuori dal gruppo) | la legge così com'è: nessun secondo elenco di tipi |
| `script.fn_check_fatture_legami_fermano_pulizia` | il motivo generico coi legami e «come si disfa», sulla regola `ferma_pulizia` | il pezzo che compone `legami` si condivide, sulla regola `ferma_recupero` (regola del 2) |
| `vendite.fn_seme_secchio_progressivo` | il pavimento del secchio (D-7) | la chiama |
| `vendite.fn_blocca_sequenza_progressivo` | il lock della sequenza (registro, serie) | la domanda non lo prende; lo prende il verbo, che richiede la domanda sotto il lock |
| `vendite.fn_get_next_progressivo` | calcola l'anno del secchio dalla politica del registro, **scritto dentro il motore** | ⚠️ **corretto scrivendo (§8.4)**: non si estrae. La politica di oggi non dice in quale contatore sta una fattura già numerata; il motore resta com'è |
| predicato «inviata allo SDI» | **non esiste**: nessuna funzione legge lo stato di `vendite.fatture_sdi` (§4.3) | nasce qui, in un posto solo, con la regola di S-6 (un tentativo in uno stato diverso da `DA_INVIARE`) |

### 8.2 I punti per Tid

* **P-1 — Un lotto numera su più registri e più serie.** `vendite.fn_get_or_create_fattura_header` mette registro
  e serie nella chiave della testata: lo stesso lotto può avere fatture su un registro e note di credito su un
  altro. D-8 ragionava su «più lotti nello stesso secchio», non su «un lotto in più secchi». Se il lotto si libera
  intero, si libera in **tutti** i suoi secchi, e lì i suoi numeri devono essere in coda: se sopra ce ne sono di un
  altro lotto, anche quello entra, con tutti i suoi secchi, e così via.
  * **Proposta**: la domanda calcola l'insieme completo dei lotti che un punto di partenza trascina, e lo mostra
    prima della conferma; se una sola fattura trascinata blocca, quel punto di partenza non è disponibile, col
    motivo. Il verbo abbassa tutti i contatori coinvolti nella stessa transazione, prendendo i lock delle sequenze
    in ordine fisso.
  * **Scartata**: liberare il lotto in un secchio solo. Resterebbe in bozza con fatture numerate, contro D-8 e
    contro il guard di coerenza fra lotto e fatture.
* **P-2 — La mappa dei legami è più severa di D-6 e D-11 in due punti.** Il vocabolario (riletto da Tid il
  2026-12-23, dopo D-6 e D-11 del 2026-12-22) dà `NESSUNO` al riporto e `CONTROPARTE` all'atto di fondo dato:
  * il **riporto** (`pagamenti.sistemazioni`) ferma il recupero, in partenza e in arrivo. D-6 diceva «non blocca»;
  * il **fondo dato** a una fattura fuori dalla coda ferma sempre. D-11 diceva «solo se quella è numerata».
  * **Proposta**: vale la mappa, che è la decisione più recente e sbaglia dal lato sicuro: prima si annulla la
    sistemazione o si disfa il fondo, poi si recupera. Chiude anche il punto «non chiuso» del §4.3 (il riporto
    sulla fattura che si rigenera). Niente eccezioni scritte nella domanda.

### 8.3 La forma proposta della domanda

Non scrive niente. Tre pezzi nuovi e due estratti:

* **«questa fattura è partita per lo SDI?»**: il predicato di D-2 e S-6, in un posto solo;
* **«che cosa ferma il recupero di queste fatture?»**: una `fn_check_*` sul gruppo. Motivi: una fattura partita per
  lo SDI; una fattura REGISTRATA (§6.3); i legami che fermano il recupero, col «come si disfa» del vocabolario; un
  fondo già eseguito (D-11). Avvisi, che non fermano: il PDF già scaricato (S-6), il titolo di plafond che
  resterebbe sopra il tetto (S-3);
* **«da dove si può partire in questo secchio?»**: i punti di partenza dall'alto, uno per lotto, ciascuno con i
  lotti che trascina (P-1), i contatori che scenderebbero e a quanto, i motivi e gli avvisi; si ferma al primo
  che blocca, e lo dice. Tiene conto del seme (D-7);
* estratti: la composizione di `legami` (dalla check della pulizia). ⚠️ L'anno del secchio dal motore, proposto
  qui, **non si estrae** (§8.4).

La leggono la lista della procedura (richiesta al team BE/FE, col passo 5) e il verbo, che la richiede sotto il
lock prima di toccare qualunque cosa.

### 8.4 Che cosa è scritto (2026-12-23)

P-1 e P-2 accolte da Tid il 2026-12-23. Niente è applicato né committato.

| ChangeSet | Oggetto | Che cosa fa |
| --- | --- | --- |
| `20_code/vendite/20261223-64` | `vendite.fn_fattura_partita_sdi` | il predicato: un tentativo in uno stato diverso da `DA_INVIARE`, o con uno stato che non si legge (fail-closed) |
| `20_code/script/20261223-65` | `script.fn_motivo_fatture_legami_fermano` | la sede del motivo generico dei legami: regola `PULIZIA` o `RECUPERO`, tipi esclusi, chiave di traduzione |
| `20_code/script/20261223-66` | `script.fn_check_fatture_legami_fermano_pulizia` | la composizione del terzo motivo esce nella sede di `-65` (regola del 2: la copia si ritira nello stesso giro). Corpo generato dal vivo di dbdev; motivi, ordine e frasi invariati |
| `20_code/script/20261223-67` | `script.fn_check_fatture_recuperabili` | i cinque motivi del gruppo |
| `20_code/script/20261223-68` | `script.fn_check_fatture_recupero_avvisi` | i due avvisi |
| `20_code/vendite/20261223-69` | `vendite.fn_recupero_fatture_contatore` | il contatore, la sua fascia, i rifiuti sul contatore |
| `20_code/vendite/20261223-70` | `vendite.fn_recupero_fatture_insieme` | l'insieme completo di un punto di partenza (P-1) |
| `20_code/vendite/20261223-71` | `vendite.fn_recupero_fatture_punti_di_partenza` | i punti da proporre |

Tutte `STABLE`, `SECURITY INVOKER`: leggono sotto la RLS di chi chiama, non scrivono e non prendono lock.

**Catalogo errori**: nove codici e nove frasi (id `1746 … 1754`) nei due CSV; aggiornata la nota di
`E_FATTURE_LEGAMI_FERMANO`, che ora nomina la sede e il recupero. Li carica il mirror all'apply: il caricatore non è
provato da qui.

**Scelte fatte scrivendo, da confermare con la verifica:**

* **Il contatore di una fattura numerata si trova dal numero, non dalla politica del registro.** La politica può
  cambiare dopo la numerazione (D-7). Il contatore è quello, d'anno o continuo, nella cui fascia (sopra il seme, fino
  all'ultimo consegnato) il numero cade; le fasce di due contatori non si sovrappongono. Per questo l'estrazione
  dell'anno del secchio dal motore **non serve** e non è stata fatta;
* **dopo un cambio di politica il contatore di prima non libera più niente**: il seme del contatore d'anno diventa
  l'ultimo numero del continuo, e la sua fascia è vuota. Una fattura numerata prima del cambio, trascinata da un
  lotto, ferma (`E_RECUPERO_FATTURA_SOTTO_IL_SEME`);
* **«sequenza non intera» copre due casi con una risposta sola**, di proposito: un numero consegnato senza fattura,
  e una fattura che chi chiede non vede. È il fail-closed della RLS;
* **il numero di partenza può scendere**: chiesto un numero a metà lotto, la risposta parte dal primo numero del
  lotto e lo dice (`numero_da`);
* **la data del contatore dopo il recupero** (`ultima_data_nuova`) è la data più alta fra le fatture che restano
  numerate lì; nessuna, torna vuota. Letta sotto la RLS di chi chiede: il verbo la ricalcola da proprietario;
* **«fuori dal ciclo del lotto»** è lo stato con `applica_lotto` non vero in `config.stati_doc_fiscale`, non il nome
  `REGISTRATA` scritto nella funzione. `ANNULLATA` non è uno stato della fattura (`applica_fattura` falso): è del solo lotto;
* **l'avviso del PDF** conta lo scaricato e anche la mail spedita con esito buono (vedi P-4).

**pgTAP**: `vendite/test-recupero-fatture-domanda-v1.sql`, nuovo, 37 casi (38 dopo la verifica, §8.6), runner dell'applicazione. Il mondo si
costruisce: due aziende, i contatori mossi dal motore, cinque lotti e dieci fatture su due contatori dello stesso
registro.
Aggiornata l'intestazione di `vendite/test-tipi-legami-fattura-v1.sql`.

**Prova sullo scratch** (2026-12-23, da proprietario, catalogo errori simulato dal CSV):

* gli otto changeSet passano per intero e il catalogo torna identico;
* il pgTAP nuovo: **36 verdi su 37**. Il rosso è il 30, il caso RLS: il proprietario non subisce la row security,
  quindi è rosso per costruzione. Con `FORCE ROW LEVEL SECURITY` su `vendite.fatture` nella transazione di prova:
  **37 su 37**;
* altri 66 pgTAP che toccano legami, verbi d'uscita dal lotto, contatori e catalogo errori: nessuna differenza prima
  e dopo. ⚠️ Lo scratch non ha dati: i casi che pescano righe vere possono essere saltati;
* guardrail verdi: forme dei changeSet, COMMENT al presente, letterali, runOnChange, preambolo e testo di catalogo
  del pgTAP.

**Non costruiti, debito dichiarato**: il motivo `E_RECUPERO_FONDO_CONTABILIZZATO` (serve un atto di fondo passato
in contabilità) e l'avviso `PLAFOND_SOPRA_IL_TETTO` (serve un titolo IVA coi movimenti). Non hanno una fixture: i
due rami sono scritti e non provati su un caso.

**Da lanciare su dbdev dopo l'apply**: `vendite/test-recupero-fatture-domanda-v1`,
`vendite/test-tipi-legami-fattura-v1`, `script/test-check-lotto-motivi-valori-v1`,
`vendite/test-available-actions-lotto-v1`, `vendite/test-elimina-fattura-da-lotto-v1`,
`vendite/test-riporta-lotto-a-draft-v1`, `vendite/test-reset-fattura-plafond-consumato-v1`,
`vendite/test-cleanup-fattura-copertura-figlie-v1`, `script/test-rubinetto-primo-motivo-v1`.

**Dopo l'apply, lato DB**: la baseline B-7 (`db/baseline-codici-errore-famiglie.tsv`) per i nove codici, a mano e
per le sole righe di questo giro, misurata su un database che ha le funzioni.

**Documentazione**: sette pagine `manual/` nuove (le sette funzioni), aggiornata
`script/manual/fn_check_fatture_legami_fermano_pulizia.md`; nella guida della fatturazione la sezione «Recuperare i
numeri di fatture non inviate: la domanda», che dice che il gesto non c'è ancora. ⚠️ I «Vedi anche» puntano alle
pagine auto-generate, che nascono con la rigenerazione dopo l'apply.

**Note per il verbo (passo 3)**:

* la matrice `config.stati_doc_fiscale_transizioni` non ha la riga di fattura EMESSA → DRAFT. Con C-1 la testata
  resta: servirà insieme a DEFINITIVA → DRAFT e INVIATA → DRAFT, per il lotto numerato a metà;
* il verbo richiama `vendite.fn_recupero_fatture_insieme` sotto `vendite.fn_blocca_sequenza_progressivo` per
  **ogni** contatore dell'insieme, in ordine fisso, e ricalcola la data da proprietario;
* la porta del guard «non arretra» è oggi del solo migratore: il verbo ne vuole una sua.

### 8.5 Punti nuovi per Tid

Non fermano l'apply della domanda. Servono prima del verbo. **Decisi tutti e due da Tid il 2026-12-23.**

* ✅ **P-4 — L'avviso del PDF conta anche la mail.** S-6 parlava del PDF scaricato. La check avvisa anche quando il
  documento è stato spedito per posta con esito buono: è uscito allo stesso modo.
  * **Proposta**: tenerlo. Se Tid vuole la mail come **motivo** e non come avviso (il cliente ha in mano il numero),
    è una riga da spostare da una check all'altra.
  * **Decisa (Tid, 2026-12-23): come da proposta.** Resta un avviso, e conta anche la mail simulata (`WARN`, §8.6).
* ✅ **P-5 — Una fattura in più lotti.** Il ponte ha l'unicità su (lotto, fattura), non sulla fattura: per struttura
  una fattura può stare in due lotti. La domanda regge il caso (entrano tutti i suoi lotti), ma il verbo dovrà
  riportarli in bozza entrambi.
  * **Domanda**: è un caso del modello, o manca un vincolo? Se manca, è un giro a sé, con la bonifica del ponte
    già aperta in D-8.
  * **Decisa (Tid, 2026-12-23): una fattura non può stare in più lotti.** Era già D-8 («entra un vincolo di
    unicità su `fatturazione_lotti_fatture.fattura_id`»): il vincolo manca, e si scrive col passo 2 (§10). Il caso
    38 del pgTAP della domanda, che costruisce una fattura in due lotti, diventa allora il rifiuto del vincolo.

### 8.6 Esito della verifica critica (2026-12-23, `/verifica-db`, sessione di revisione)

Niente era applicato, né su dbdev né sullo scratch (`databasechangelog` fermo a `20261223-63`). Riletti gli otto
changeSet sul catalogo: il corpo di `-66` è quello vivo con la sola composizione del motivo generico spostata nella
sede (confronto riga per riga, attributi di `pg_proc` invariati); l'anno del contatore è quello che scrive il motore,
il seme è il massimo **di oggi** dei contatori che collidono, e le fasce di due contatori non si sovrappongono.

**Corretto:**

| Dove | Difetto | Correzione |
| --- | --- | --- |
| `-67`, quarto motivo | contava le **fatture** (`count(DISTINCT fattura_id)`), mentre la frase 1748 dice «%s fondo/i» e la nota del codice «quanti atti» | conta gli **atti** di fondo; COMMENT allineato. ⚠️ Il ramo resta senza caso costruito (debito già dichiarato) |
| `config/codici_errore.csv` e `messaggi_errore.csv`, `E_RECUPERO_FATTURA_FUORI_DAL_LOTTO` | nota e spiegazione nominavano la fattura **annullata**: non esiste. `ANNULLATA` ha `applica_fattura` falso (seed `config/stati_doc_fiscale.csv`), è uno stato del solo lotto, e `vendite.trgfn_fatture_guard_stato` rifiuta ogni stato d'arrivo che non si applica alla fattura. ⚠️ Il punto P-3 del §8.5 partiva dalla stessa premessa sbagliata (letto `applica_lotto`, non `applica_fattura`): **tolto, Tid 2026-12-23** | tolta l'annullata dalla frase; la nota dice che è uno stato del lotto |
| intestazioni di `-67` e `-68` | nominavano `-69` come chiamante e sede dell'insieme: è `-70` | corrette (righe di commento fuori dal changeSet) |
| `vendite/test-recupero-fatture-domanda-v1.sql` | il caso di **P-5** (una fattura in due lotti) era dichiarato retto dalla domanda e non costruito; l'intestazione dava il test RLS per 29 | caso 38: F9 in L5 e in L6, entrano i due lotti e la F11 di L6; intestazione corretta. Piano a 38 |
| `docs/it/linee-guida-trigger.md` (giro di Q-S-18, stesso working tree) | vedi `brief-db-revisione-script` §5.2 | — |

**Prova rifatta sullo scratch** (da proprietario, catalogo errori simulato dai CSV **dopo** le correzioni): gli otto
changeSet passano per intero, catalogo identico prima e dopo; il pgTAP nuovo 37 su 38, rosso il 30 per costruzione;
con `FORCE ROW LEVEL SECURITY` su `vendite.fatture` **38 su 38**; `test-tipi-legami-fattura-v1` senza differenze
(20 su 21, il 6 rosso da proprietario). Gli altri pgTAP del §8.4 non sono stati rilanciati dalla verifica.

**Guide verificate** (`scripts/guide_coinvolte.py` sugli otto changeSet, 2026-12-23):

* [fatturazione](../../../guide/fatturazione.md): **guida indietro**, aggiornata nel giro (sezione «Recuperare i numeri
  di fatture non inviate: la domanda»). Dice solo «registrata» per il terzo motivo: coerente col codice;
* [numerazione-documenti-e-codici](../../../guide/numerazione-documenti-e-codici.md) §6.7 e
  [iva-risolutore-di-riga](../../../guide/iva-risolutore-di-riga.md): la contraddizione è quella già dichiarata in
  testata, e la porta il **verbo**. La domanda legge soltanto: per questo giro sono **coerenti**;
* [gestione-dei-pagamenti](../../../guide/gestione-dei-pagamenti.md): **coerente**. La domanda legge il criterio
  `vendite.fn_check_fondo_cancellabile` senza cambiarlo;
* [documenti-e-stampe](../../../guide/documenti-e-stampe.md): **coerente**, con un punto per Tid. La guida dice che
  l'evento `INVIATO_EMAIL` ha tre esiti: riuscito, **con avviso (mail solo simulata, in sviluppo)**, fallito. L'avviso
  `PDF_USCITO` conta ogni esito diverso da `KO`, quindi anche la mail simulata, che non è uscita. Sbaglia dal lato
  dell'avviso in più, e non ferma: va deciso con P-4;
* le altre che lo strumento trova citano solo oggetti generici (`config.sorgenti`, `script.fn_log_and_raise_error`,
  `vendite.fatture`, `vendite.fatturazione_lotti`): niente da confrontare;
* nomi senza guida: `vendite.fatture_sdi` e `config.stati_sdi` (la guida dello SDI che manca, già in testata),
  `vendite.fn_blocca_sequenza_progressivo` (dettaglio interno del motore).

**Per Tid, oltre a P-4 e P-5:**

* **P-4, una riga in più**: la mail **simulata** (`WARN`) conta come uscita nell'avviso. Proposta: lasciarla, finché
  è un avviso; se la mail diventa un motivo, il `WARN` va escluso;
* nel §8.4 il conteggio «nove codici» comprende sette motivi e due rifiuti: resta com'è.

## 9. Richiesta al team BE/FE — la domanda di recupero (2026-12-23)

Il lato DB è scritto e non applicato. **Cambia per primo il DB**; il backend oggi non chiama nessuna delle funzioni
nuove, quindi niente si rompe all'apply. Le righe qui sotto sono ciò che l'apply e la rigenerazione della doc
accendono. La lista della procedura e i suoi endpoint restano nella richiesta del passo 5.

| # | Che cosa | File | Quando |
| --- | --- | --- | --- |
| K-5 | Nove chiavi `reason_key` nuove, italiano e inglese, sotto `vendite.fatture.recupero_reason`: `fattura_non_trovata`, `fattura_partita_sdi`, `fattura_fuori_dal_lotto`, `fondo_contabilizzato`, `legami_fermano`, `numero_fuori_fascia`, `fattura_sotto_il_seme`, `sequenza_non_intera`, `fattura_senza_lotto`. I valori che riempiono la frase stanno in `valori`, nell'ordine dei segnaposto della frase italiana in `config/messaggi_errore.csv` (id `1746 … 1754`, e `1745` per i legami) | `frontend/src/locales/it.json`, `en.json` | **prima o insieme** alla rigenerazione della doc: dopo, `scripts/check_i18n_keys.py` è rosso finché mancano |
| K-6 | Due chiavi `avviso_key` nuove sotto `vendite.fatture.recupero_avviso`: `pdf_uscito`, `plafond_sopra_il_tetto`. ⚠️ `scripts/check_i18n_keys.py` presidia `label_key`, `reason_key` e `nessuna_azione_key`, **non** `avviso_key`: queste due non le vede. Lo stesso vale per `recupero_reason.legami_fermano` di K-5, che la check passa come argomento e non come proprietà. Da decidere col team se il guard impara la proprietà nuova o se gli avvisi escono con un nome che già conosce | `frontend/src/locales/it.json`, `en.json`; eventualmente `scripts/check_i18n_keys.py` | con K-5 |
| K-7 | Rigenerare il file generato degli errori (`genera_error_policies`): entrano i nove codici `E_RECUPERO_*` e cambia la descrizione di `E_FATTURE_LEGAMI_FERMANO`. `test_error_policies_divergenza_db.py` resta rosso finché non si rigenera | `backend/apps/core/services/error_policies_generated.py`; se serve `error_messages_fallback.py` | **subito dopo l'apply**: sblocca la CI |

**Classi dei codici nuovi**: `E_RECUPERO_CONTATORE_NON_TROVATO` è `NON_TROVATO`, `E_RECUPERO_REGISTRO_NON_DI_FATTURE`
è `DATO_ERRATO`, gli altri sette `CONFLITTO_STATO`. Solo i primi due si sollevano dalla domanda; gli altri sono
motivi dentro la risposta, e li solleverà il verbo.

**Il contratto, per chi leggerà la domanda col passo 5.** Due funzioni, eseguibili dall'applicazione, sotto la RLS
di chi chiama:

* `vendite.fn_recupero_fatture_punti_di_partenza(registro_id, anno, serie)`: i punti da proporre su un contatore,
  dall'ultimo numero all'indietro. `anno` è quello del contatore: `0` per un registro a numerazione continua;
* `vendite.fn_recupero_fatture_insieme(registro_id, anno, serie, numero_da)`: l'insieme di un punto.

Ogni riga: `numero_da`, `liberabile`, `lotti_ids`, `fatture_ids`, `contatori` (per contatore: `progressivo_id`,
`registro_id`, `registro_codice`, `anno`, `serie`, `last_numero`, `last_numero_nuovo`, `ultima_data`,
`ultima_data_nuova`), `motivi` (forma delle `fn_check_*`), `avvisi` (`avviso`, `avviso_key`, `dettaglio`, `valori`,
più `fatture` o `titoli`).

⛔ La lista non ricalcola niente: non decide da sé quali numeri sono liberabili, non filtra i lotti, non tiene un
elenco suo dei motivi. Mostra i punti che riceve, e si ferma dove si ferma la risposta.

### Esito del giro BE/FE (2026-12-23, sessione `dev/backend-tid`)

Non committato. `scripts/check_i18n_keys.py` e `genera_error_policies --check` sono verdi, come
`test_error_policies_divergenza_db` e `test_error_policies_classi` sul DB vero.

| # | Esito |
| --- | --- |
| K-1, K-7, K-8 | ✅ `error_policies_generated.py` rigenerato: entrano `E_FATTURE_LEGAMI_FERMANO` e i dieci `E_RECUPERO_*`, nessuna classe cambia. Ognuno ha il suo ripiego senza segnaposto in `error_messages_fallback.py`. La fixture che scrive il ponte (`test_lotto_soggetto_da_verificare_db`) resta verde col vincolo nuovo |
| K-2 | Letto: niente da cambiare |
| K-4 | ✅ `vendite.lotti.azione_reason.legami_fermano` e `fattura_legami_fermano`, in italiano e in inglese. Senza segnaposto: il lotto mostra il motivo senza passare valori |
| K-5 | ✅ Le nove chiavi sotto `vendite.fatture.recupero_reason`, in italiano e in inglese, coi segnaposto posizionali `{0}`, `{1}`, `{2}` nell'ordine di `valori` |
| K-6 | ✅ Le due chiavi sotto `vendite.fatture.recupero_avviso`. **Il guard ha imparato**: `scripts/check_i18n_keys.py` riconosce la proprietà `avviso_key` e, in più, ogni letterale negli spazi di nomi `…_reason.` e `…_avviso.`, anche passato come argomento (è il caso di `legami_fermano`). Provato in rosso togliendo due chiavi. Alla nascita il secondo modo vede dodici chiavi che prima il guard non guardava, tutte presenti. Aggiornate le due righe che descrivono il presidio: linee guida SQL (§ delle `reason_key`) e frontend-standards §Multilingua |
| K-3 | Non fatto: arriva col giro della procedura, come scritto |

⚠️ Chi leggerà la domanda col passo 5 passa a `t()` i `valori`, non il `dettaglio`: in queste risposte `dettaglio` è
un numero, e i segnaposto delle chiavi nuove sono posizionali.

## 10. Proposta del passo 2 — il permesso, la traccia, il vincolo del ponte (2026-12-23)

Presentata in chat il 2026-12-23. ✅ **Accolta da Tid il 2026-12-23**: Q-1, Q-2 e Q-3 come da proposta, sui numeri
dei segnaposto `-72 … -75` (Q-4: quattro numeri sono bastati). Che cosa è scritto: §10.1.

**Guide confrontate** (`scripts/guide_coinvolte.py --oggetti` su `config.azioni_processo`,
`config.profili_accesso_azioni`, `script.fn_guard_azione`, `vendite.fatturazione_lotti_fatture`,
`vendite.event_log`, 2026-12-23): [architettura-permessi-e-autorizzazioni](../../../guide/architettura-permessi-e-autorizzazioni.md)
§2.3, §4.2 e §7.4: **coerente** (un'azione nuova nasce nel CSV insieme al codice che la applica; la chiede il verbo
con `script.fn_guard_azione`); la tabella degli esempi di §2.3 prende una riga quando nasce il verbo.
[fatturazione](../../../guide/fatturazione.md): **guida indietro** per il vincolo del ponte, si aggiorna nel giro.
[audit-e-tracciabilita](../../../guide/audit-e-tracciabilita.md) §7: **guida indietro**, la traccia senza scadenza va
nominata accanto alle tabelle che scadono. Le altre citano solo oggetti generici.

**Che cosa esiste già e si riusa:**

* il catalogo delle azioni è il solo CSV `config/azioni_processo.csv` (ultimo id 46, su dbdev e sullo scratch);
  nessun seed assegna azioni ai profili: «non la dà a nessun profilo» è il comportamento di una riga nuova;
* la sola aggiunta è `script.trgfn_prevent_modification_generic`, col codice d'errore della tabella (come il
  registro del plafond);
* la policy per emittente dei lotti (`rls_fatturazione_lotti_ef_whitelist`) è la forma per la testata della traccia;
* l'unicità di coppia del ponte (`uq_fatturazione_lotti_fatture_lotto_fattura`) la nominano due funzioni
  (`vendite.fn_accoda_stampe_lotto`, `vendite.fn_prepare_sdi_payload`) e il backend negli `ON CONFLICT`: **resta**.
  ⚠️ Smentito dalla verifica del 2026-12-23 (§10.1): nessun `ON CONFLICT` la nomina. Resta per il suo indice.

**La proposta:**

1. **L'azione** (S-8): una riga nel CSV, area vendite, pericolosa, livello minimo `TUTTO`, codename proposto
   `recupera_numeri_fatture`. La chiederà il verbo; in questo passo nasce solo la riga.
2. **La traccia** (C-3), due tabelle in `vendite`, sola aggiunta, senza regola di pulizia, in sola lettura per
   l'applicazione (le scrive il verbo):
   * `recuperi_numeri`, un atto: emittente, punto di partenza chiesto (registro, anno, serie, numero), motivo
     scritto dall'operatore (obbligatorio), chi e quando, e tre fotografie in jsonb: i contatori prima e dopo
     (la forma `contatori` della domanda), gli avvisi accettati, i movimenti di plafond cancellati;
   * `recuperi_numeri_fatture`, una riga per fattura liberata: atto, fattura, lotto, registro, anno, serie, numero
     e data che aveva, cliente.
3. **Il vincolo del ponte** (D-8, P-5): unicità su `fattura_id`, accanto a quella di coppia; commento del guard di
   coerenza allineato; il caso 38 del pgTAP della domanda diventa il rifiuto.

**Punti per Tid:**

* **Q-1 — La traccia non ha chiavi esterne verso fattura e lotto.** Il lotto liberato torna in bozza e si rigenera,
  e la rigenerazione può cancellare la fattura. Una chiave esterna fermerebbe la rigenerazione, oppure toglierebbe
  la riga a una tabella che è sola aggiunta. **Proposta**: gli id restano come fatto, con accanto i valori copiati
  (numero, data, cliente); chiave esterna solo verso registro ed emittente. **Scartata**: la chiave esterna con un
  tipo nuovo nel vocabolario dei legami, che fermerebbe ogni cancellazione di una fattura già recuperata.
* **Q-2 — Le fotografie in jsonb.** Contatori, avvisi e movimenti di plafond sono lo stato di un momento, e i
  movimenti dopo l'atto non esistono più. **Proposta**: jsonb sulla testata. **Alternativa**: tabelle figlie per
  contatori e movimenti, se li si vuole interrogare per colonna.
* **Q-3 — Il nome dell'azione**: `recupera_numeri_fatture`.
* **Q-4 — Il range**: restano `-72 … -75`; il passo ne chiede sei o sette (azione nel CSV a parte: due tabelle, due
  trigger di sola aggiunta, policy, porta in `90_end`, vincolo). Serve un range oltre `-81`.

### 10.1 Che cosa è scritto (2026-12-23)

Niente è applicato né committato.

| ChangeSet | Oggetto | Che cosa fa |
| --- | --- | --- |
| `00_schema/vendite/20261223-72` | `vendite.recuperi_numeri`, `vendite.recuperi_numeri_fatture` | la traccia: le due tabelle, la sola aggiunta, la row security con le due policy di sola lettura, i commenti |
| `00_schema/vendite/20261223-73` | `uq_fatturazione_lotti_fatture_fattura` | una fattura in un lotto solo. Si ferma (`HALT`) se trova doppioni, con la query nell'intestazione |
| `90_end/20261223-74` | la porta | a `zeroerp_app` la sola lettura delle due tabelle; stessa voce nel loop `20260205-41` e nel provisioning |
| `90_end/20261223-75` | `fk_recuperi_numeri_auth_user` | la chiave verso `django.auth_user`, ponte django con `CONTINUE` |

**Seed, cinque CSV** (li caricano i loro mirror all'apply; il caricatore non è provato da qui):

* `config/azioni_processo.csv`: l'azione `recupera_numeri_fatture`, id 47, area vendite, pericolosa, livello minimo
  `TUTTO`. Nessun seed assegna azioni ai profili: la dà Tid a chi vuole;
* `config/codici_errore.csv` e `messaggi_errore.csv`: `E_RECUPERO_TRACCIA_IMMUTABILE` (id 1755, un segnaposto);
* `dbops/automazione_attivo_eccezioni.csv`: tre righe. Le chiavi della traccia verso azienda e registro non si
  legano sull'attivo: è storia, come `vendite.event_log`;
* `dbops/fk_index_policy.csv`: quattro decisioni `SENZA_INDICE`, col perché.

**Scelte fatte scrivendo, da confermare con la verifica:**

* **le due tabelle in un changeSet solo**: la riga della fattura non esiste senza l'atto e la sua policy lo nomina;
* **trigger e policy stanno in `00_schema` con le tabelle**, come le altre tabelle nuove: le funzioni che nominano
  esistono già;
* **la policy della riga è «via padre»** (si vede la fattura liberata se si vede il suo atto), come
  `rls_identita_scope_bindings_via_veste`; l'atto ha la policy per azienda dei lotti. Tutte e due `FOR SELECT`:
  l'applicazione non scrive, e il verbo scrive da proprietario;
* **la sola aggiunta è il building block generico** (`script.trgfn_prevent_modification_generic`), senza porte:
  rifiuta anche il proprietario e anche la riga vecchia;
* **il conto del cliente ha la chiave esterna**, fattura e lotto no (Q-1): un conto non si cancella;
* **nella riga della fattura gli anni sono due**: `anno` è quello che la fattura portava, `contatore_anno` quello
  del contatore (`0` se continuo);
* **l'unicità di coppia del ponte resta**, per il suo indice che comincia da `lotto_id` (le fatture di un lotto,
  il controllo della chiave verso il lotto). ⚠️ Corretto dalla verifica del 2026-12-23: la proposta diceva che la
  nominano gli `ON CONFLICT` di due funzioni e del backend, e non è vero. Quello di `vendite.fn_accoda_stampe_lotto`
  è su `vendite.fatture_stampa_coda`, quello di `vendite.fn_prepare_sdi_payload` su `vendite.fatture_sdi`, e né il
  backend né i pgTAP ne hanno uno sul ponte. Come regola è implicata dall'unicità nuova;
* **il caso 37 del pgTAP della domanda** contava i codici `E_RECUPERO_*` per prefisso: ora li nomina, perché la
  procedura ne aggiunge altri.

**pgTAP**: `vendite/test-recuperi-numeri-traccia-v1.sql`, nuovo, 16 casi, **runner proprietario** (la traccia la
scrive solo il proprietario; il perimetro si esercita col `FORCE` dentro la transazione). Nel test della domanda il
caso 38 è ora il rifiuto del vincolo, e il 37 è ancorato ai nove nomi.

**Prova sullo scratch** (2026-12-23, da proprietario, seed simulato dai CSV):

* i changeSet `-72`, `-73` e `-74` passano per intero e il catalogo torna identico. `-75` è un
  `addForeignKeyConstraint`, che lo strumento non estrae: provato con la stessa istruzione in una simulazione;
* il pgTAP nuovo: **16 su 16**; il test della domanda 37 su 38, rosso il 30 per costruzione da proprietario;
* 80 pgTAP in regressione (i trentuno che toccano il ponte, quelli che leggono le azioni e la row security, i
  presidi trasversali): nessun rosso nuovo. ⚠️ Lo scratch non ha dati;
* guardrail verdi sui quattro changeSet e sui due pgTAP.

**Da lanciare su dbdev dopo l'apply**: `vendite/test-recuperi-numeri-traccia-v1`,
`vendite/test-recupero-fatture-domanda-v1`, `config/test-fk-auth-user-ponte-django-v1`,
`dbops/test-postura-proprietario-rls-v1`, `dbops/test-fk-nome-dice-cosa-porta-v1`,
`dbops/test-automazione-attivo-eccezioni-v1`, `dbops/test-fk-index-policy-decisione-v1`,
`dbops/test-immutabilita-parla-per-prima-v1`, `dbops/test-storico-scope-policy-v1`, e la suite di `vendite` per i
test che scrivono il ponte.

**Documentazione**: due pagine `manual/` nuove (`vendite/manual/recuperi_numeri.md`,
`recuperi_numeri_fatture.md`); nella guida della fatturazione il vincolo, il permesso e la traccia, dentro la
sezione del recupero; in [audit-e-tracciabilita](../../../guide/audit-e-tracciabilita.md) il registro che non scade;
in [automazione-db](../../../guide/automazione-db.md) §4.2 la riga delle eccezioni. La riga dell'azione nella tabella
di esempio di [architettura-permessi-e-autorizzazioni](../../../guide/architettura-permessi-e-autorizzazioni.md) §2.3
entra col verbo.

**Debito dichiarato**: il commento dentro il corpo di `vendite.trgfn_lotto_fatture_guard_stato_coerente` dice ancora
«ammette 1:N»: si corregge quando il verbo tocca quel guard, non ha un changeSet suo.

**Verifica critica (2026-12-23, `/verifica-db` in una sessione nuova).** Niente applicato (`databasechangelog` di
dbdev e dello scratch fermi a `20261223-76`).

* Riprovati sullo scratch `-72`, `-73`, `-74`, con `-75` e i cinque CSV simulati (rigenerati dai CSV di oggi,
  `fk_index_policy` compreso): il pgTAP della traccia 16 su 16, quello della domanda 37 su 38 (il 30 è rosso da
  proprietario); verdi i presidi di postura, chiavi esterne, eccezioni ATTIVO, immutabilità, perimetro scoperto,
  costo e forma delle policy, catalogo degli errori, storico.
* **Corretto: il motivo per cui resta l'unicità di coppia.** Intestazione e `COMMENT` di `-73` e questo brief
  dicevano che la nominano gli `ON CONFLICT` di due funzioni e del backend. Non è vero (dettaglio nelle «Scelte
  fatte scrivendo», sopra). Ora dicono perché resta davvero: l'indice che comincia da `lotto_id`.
* Controllato e a posto: gli id dei seed (`messaggi_errore` 1755 e `azioni_processo` 47 sono il massimo più uno su
  dbdev), l'area 2 è `vendite`, `anagrafiche.billing_account` non ha `attivo` e quindi la chiave del conto non
  chiede un'eccezione, lo storico è a registro e la traccia non ci entra, nessun'altra funzione scrive il ponte
  oltre a `vendite.fn_get_or_create_fattura_header`, che mette la fattura nel suo lotto.
* ✅ **V-P2-1 — decisa (Tid, 2026-12-23): l'unicità di coppia resta.** L'unicità di coppia `uq_fatturazione_lotti_fatture_lotto_fattura` come regola è
  ormai implicata da quella nuova. Si può lasciare (proposta: serve da indice per lotto e non costa niente in più)
  oppure sostituire con un indice semplice su `lotto_id`, in un changeSet suo.
* `pre-commit` sui file del perimetro: verde, tranne `check-i18n-keys`, rosso per le chiavi già chieste in K-4 e
  K-5.

**Al team BE/FE (K-8, da aggiungere alle richieste del §9):**

| # | Che cosa | File | Quando |
| --- | --- | --- | --- |
| K-8 | Rigenerare il file generato degli errori: entra `E_RECUPERO_TRACCIA_IMMUTABILE`. ⚠️ Il ponte lotto–fattura ha un vincolo nuovo: un `INSERT` che mette una fattura in un secondo lotto riceve `23505` su `uq_fatturazione_lotti_fatture_fattura`. Censito in sola lettura: nel backend lo scrive direttamente solo una fixture (`apps/vendite/tests/db/test_lotto_soggetto_da_verificare_db.py`), che mette una fattura in un lotto. L'azione nuova `recupera_numeri_fatture` non ha ancora un endpoint: arriva col passo 5 | `backend/apps/core/services/error_policies_generated.py` | dopo l'apply |

## 11. Proposta del passo 3 — il verbo (2026-12-23)

Presentata in chat a Tid il 2026-12-23. **Niente è scritto**: gli YAML partono col suo ok. I fatti sono di
**struttura** (corpi delle funzioni, trigger, matrice e vincoli letti su dbdev il 2026-12-23).

### 11.1 Che cosa esiste già, e che cosa il verbo riusa

* **La domanda** (`vendite.fn_recupero_fatture_insieme`) dà insieme, contatori, motivi e avvisi: il verbo la
  richiama, non ne riscrive le regole.
* **La forma del verbo**: `vendite.fn_riporta_lotto_a_draft` (DEFINER, utente di sessione, GUC spente in testa,
  perimetro con `script.fn_scope_ef_via`, lucchetti dopo i guard).
* **La scrittura dello stato**: `script.fn_doc_scrivi_stato`, dalla porta «solo dal verbo»; la matrice la giudicano i
  guard di transizione del lotto e della fattura.
* **La forma della porta**: `vendite.fn_porta_reset_lotto_aperta` (GUC interruttore + proprietario).
* **La pulizia** (`vendite.fn_cleanup_fatture_by_ids`) e il suo ordine (ripristino prima della cancellazione); il
  reset dei fondi; la liberazione delle attività.
* **La traccia**: `vendite.recuperi_numeri`, `vendite.recuperi_numeri_fatture` (passo 2).

### 11.2 Fatti trovati, che decidono la forma

* `vendite.fn_fattura_proietta_stato` (eseguibile dall'applicazione) scrive ogni riga **di processo** della matrice
  e rifiuta le manuali. Le righe nuove della fattura verso la bozza devono quindi essere **manuali**: così le
  scrive solo un verbo DEFINER con `fn_doc_scrivi_stato`, cioè il recupero.
* `script.fn_available_actions_lotto` mostra un pulsante per ogni riga manuale del lotto che ha `action_key` nel
  `meta`. Le due righe nuove del lotto nascono **senza** `action_key`: nessun pulsante.
* `vendite.fn_check_fondo_cancellabile` dà `FIGLIA_CONGELATA` senza porte: conferma C-2, la fattura va in bozza
  **prima** della pulizia.
* La pulizia, tenendo la testata, deve cancellare **a mano** ciò che oggi va via in cascata con la fattura (rate,
  indirizzi, atti, elenco delle rettifiche, coda di stampa), e azzerare `arrotondamento_attuale`: lo storno dal
  saldo è già fatto, e una seconda pulizia lo rifarebbe.
* `vendite.fn_assign_numero_fattura` rifiuta una fattura senza righe (`E_FATTURA_SENZA_RIGHE`): la testata che la
  rigenerazione non ritrova **ferma la numerazione del lotto**. È il punto R-1.
* `anno` della fattura lo scrive la numerazione: tolto il numero resta, e la rinumerazione lo riscrive.
* Il verbo legge da proprietario, senza RLS: l'insieme lo vede intero, e il perimetro lo controlla lui su ogni
  lotto e ogni fattura (fuori perimetro: la stessa risposta della domanda, «sequenza non intera»).

### 11.3 I pezzi (range chiesto: `20261223-87 … -99`)

⚠️ La tabella è quella della proposta. Che cosa è diventato ogni pezzo, col numero del suo changeSet, è nel §11.6.

| # | Oggetto | Che cosa fa |
| --- | --- | --- |
| 1 | `vendite.fn_porta_recupero_numeri_aperta(regclass)` | la porta: GUC `zeroerp.recupero_numeri_fatture` accesa **e** chi scrive è il proprietario. Un pass, tre guard |
| 2 | `vendite.trgfn_fatture_guard_numero_fiscale` | con la porta lascia passare **solo** `numero` → NULL, a registro, anno e serie fermi. Restano vietati la DELETE e ogni altro cambio (D-9) |
| 3 | `vendite.trgfn_registri_fatturazione_progressivi_guard_non_arretra` | con la porta il contatore scende, ma solo su un registro di fatture e mai sotto il seme (D-3, D-5, D-7) |
| 4 | guard proprio sul registro del plafond, al posto del generico | con la porta lascia la sola DELETE dei movimenti di un documento (non le forzature); UPDATE sempre rifiutato (D-10) |
| 5 | vocabolario eventi del documento generato | entra `SUPERATO` (S-4); il motivo che ferma la mail resta al passo 4 |
| 6 | matrice `config.stati_doc_fiscale_transizioni` (CSV) | lotto: DEFINITIVA → DRAFT, INVIATA → DRAFT; fattura: EMESSA → DRAFT, DEFINITIVA → DRAFT, INVIATA → DRAFT. Tutte manuali, azione `recupera_numeri_fatture`, senza pulsante |
| 7 | `vendite.fn_svuota_fatture_by_ids` + `fn_cleanup_fatture_by_ids` che lo chiama | il nucleo comune: storno, fondi, attività, note, riepiloghi, righe, diario, satelliti. La pulizia di oggi = nucleo + ponte + testata. Il guard dei legami resta **dentro** il nucleo, con la regola (`PULIZIA` o `RECUPERO`) come argomento |
| 8 | `vendite.fn_lotto_riapri_in_bozza` + `fn_riporta_lotto_a_draft` che lo chiama | il nucleo del lotto: corse dei task ad ANNULLATO, stato, `stato_operativo` APERTO, `riaperto_il`, evento nel giornale |
| 9 | `vendite.fn_recupera_numeri_fatture` | il verbo |
| 10 | catalogo errori, GRANT, pgTAP, pagine `manual/`, guide | — |

### 11.4 Il verbo, passo per passo

`vendite.fn_recupera_numeri_fatture(registro, anno del contatore, serie, numero_da, motivo, fatture attese)`,
`SECURITY DEFINER`, una transazione.

1. Utente di sessione; spegne le GUC delle porte; parametri; permesso `recupera_numeri_fatture`.
2. Prima lettura della domanda, per sapere quali contatori bloccare.
3. Lucchetto `fn_blocca_sequenza_progressivo` su **ogni** contatore, in ordine fisso; `FOR UPDATE` su lotti,
   fatture e tentativi SDI, in ordine di id (D-13).
4. Seconda lettura della domanda, sotto i lucchetti: è quella che vale. Rifiuta se non è liberabile (primo motivo),
   se qualcosa è fuori perimetro, o se l'insieme non è quello atteso (R-2).
5. Scrive la **traccia**, a dati ancora intatti: testata, fatture, contatori, avvisi, movimenti di plafond.
6. Segna `SUPERATO` i PDF; toglie le richieste di stampa in coda.
7. Cancella i tentativi SDI `DA_INVIARE` coi loro eventi, e svuota lo stato SDI del ponte.
8. Cancella i movimenti di plafond: le restituzioni prima dei consumi.
9. Toglie il numero; fa scendere contatore e ultima data (la data più alta fra le fatture che restano numerate,
   letta da proprietario).
10. Porta le fatture in bozza, poi le svuota col nucleo (regola `RECUPERO`): le testate restano nel lotto.
11. Riapre i lotti in bozza col nucleo del lotto; evento `LOTTO_NUMERI_RECUPERATI`.
12. Restituisce l'id del recupero, i lotti, le fatture e i contatori prima e dopo.

### 11.5 I punti per Tid

✅ **Decisi tutti e cinque da Tid il 2026-12-23: come da proposta.** Range accolto: `20261223-87 … -99`.

* **R-1 — La testata che la rigenerazione non ritrova.** Resta vuota nel lotto e ferma la numerazione
  (`E_FATTURA_SENZA_RIGHE`). Non si può cancellare (ha il PDF superato).
  * **Proposta**: si **sgancia dal lotto**. Resta una fattura in bozza, vuota, fuori da ogni lotto, col suo PDF
    superato; il lotto prosegue. Lo fa il database quando il lotto esce dalla bozza, per le sole testate senza
    righe. In un changeSet suo, nello stesso giro.
  * Alternativa: lo fa l'operatore, con «elimina fattura dal lotto» che su una testata col PDF sgancia invece di
    cancellare.
* **R-2 — Il verbo riceve l'elenco delle fatture che l'operatore ha visto.** Fra la domanda e la conferma un altro
  lotto può numerare, e la coda si allunga: senza l'elenco il verbo libererebbe fatture mai mostrate.
  * **Proposta**: elenco obbligatorio; se sotto i lucchetti l'insieme è diverso, rifiuto con un codice suo
    («l'insieme è cambiato, ricontrolla»).
* **R-3 — L'evento `SUPERATO` entra col verbo**, non al passo 4: un verbo che libera il numero e lascia il PDF
  spedibile è a metà. Al passo 4 resta il motivo che ferma la mail.
* **R-4 — Due corpi vivi cambiano**: `fn_cleanup_fatture_by_ids` e `fn_riporta_lotto_a_draft` passano a chiamare i
  due nuclei (regola del 2: niente seconda copia nel verbo). ⚠️ `fn_riporta_lotto_a_draft` l'ha appena toccata
  l'altra sessione (`fn_scope_ef_via`): parto dal corpo vivo al momento della scrittura.
* **R-5 — Residuo dichiarato sulle due righe del lotto**: chi ha il permesso del recupero può chiamare il verbo
  generico `fn_cambia_stato_lotto` su un lotto DEFINITIVA. Lo ferma il controllo di coerenza a fine transazione
  (le fatture non sono in bozza). Passa solo un lotto senza fatture, dove non c'è niente da disfare.

### 11.6 Che cosa è scritto (2026-12-24)

**Stato: applicato da Tid su dbdev il 2026-12-24 e committato** (esito in fondo, «Esito dell'apply»). Ciò che
segue è il racconto della scrittura e della prova sullo scratch (`zeroerp_ruoli`), in `ROLLBACK`.

#### I changeSet

| # | File | Che cosa fa |
| --- | --- | --- |
| `-87` | `20_code/vendite/…create-fn-porta-recupero-numeri-aperta` | la porta: GUC `zeroerp.recupero_numeri_fatture` accesa **e** proprietario della tabella |
| `-88` | `20_code/vendite/…update-trgfn-fatture-guard-numero-fiscale-porta-recupero` | a porta aperta passa il solo `numero` → NULL |
| `-89` | `20_code/vendite/…update-trgfn-progressivi-guard-non-arretra-porta-recupero` | a porta aperta il contatore scende, solo su un registro di fatture e mai sotto il seme |
| `-90` | `20_code/anagrafiche/…update-trigger-soggetti-titoli-iva-movimenti-append-only-porta-recupero` | il registro del plafond: due trigger sul building block, quello della DELETE con la porta nel `WHEN` |
| `-91` | `00_schema/documenti/…alter-documenti-generati-eventi-chk-evento-superato` | l'evento `SUPERATO` nel CHECK |
| `-92` | `20_code/vendite/…create-fn-svuota-fatture-by-ids` | il nucleo che svuota le fatture, regola `PULIZIA` o `RECUPERO` |
| `-93` | `20_code/vendite/…update-fn-cleanup-fatture-by-ids-chiama-il-nucleo` | la pulizia = nucleo + ponte + testata |
| `-94` | `20_code/vendite/…create-fn-lotto-riapri-in-bozza` | il nucleo che riapre il lotto |
| `-95` | `20_code/vendite/…update-fn-riporta-lotto-a-draft-chiama-il-nucleo` | «riporta in lavorazione» chiama il nucleo |
| `-96` | `20_code/vendite/…create-fn-recupera-numeri-fatture` | **il verbo** |
| `-97` | `20_code/vendite/…update-fn-lotto-proietta-stato-step-sgancia-testate-vuote` | R-1 |
| `-98` | `90_end/…revoke-nuclei-del-recupero-numeri` | i due nuclei riservati al proprietario (con le voci nel loop `20260205-41` e in `provision_zeroerp.sql`) |
| `-99` | `20_code/vendite/…update-trgfn-lotto-fatture-guard-stato-coerente-un-lotto-solo` | il ramo della fattura legge il suo solo lotto (debito del §10.1) |

**CSV** (mirror all'apply): `stati_doc_fiscale_transizioni` (id 12–16), `codici_errore` e `messaggi_errore`
(`E_RECUPERO_INSIEME_CAMBIATO`, `E_RECUPERO_MOTIVO_OBBLIGATORIO`, id 1756–1757), `eventi_dominio`
(`LOTTO_NUMERI_RECUPERATI`, `LOTTO_TESTATE_SGANCIATE`).

#### Scelte fatte scrivendo, da guardare nella verifica

* ⚠️ **Il pezzo 4 ha una forma diversa dalla proposta.** La proposta diceva «guard proprio sul registro del
  plafond, al posto del generico». Scrivendolo è emerso che la copia dedicata del «rifiuta sempre» su questa
  tabella era già stata ritirata a favore del building block, e un pgTAP lo presidia
  (`documenti/test-documenti-stampa-e-storia-v1`, 14 e 15). Il building block resta la sola sede del rifiuto: il
  trigger si divide in due, e quello della DELETE ha la porta nel `WHEN`. Il comportamento è quello deciso (D-10):
  UPDATE sempre rifiutato, DELETE solo per il movimento di un documento e solo a porta aperta. **Se Tid preferisce
  il guard proprio, cambia solo `-90`.**
* **R-1 guarda il lotto, non la singola testata.** Esce dal lotto ogni fattura senza righe di un lotto che ha una
  traccia di recupero (`recuperi_numeri_fatture.lotto_id`). Con «solo le testate presenti nella traccia» restava
  fuori la fattura del lotto che non era numerata: il recupero svuota anche lei, e vuota fermerebbe la numerazione
  allo stesso modo.
* **Le righe nuove della matrice sono manuali e senza pulsante.** Manuali perché il verbo di processo della
  fattura (`fn_fattura_proietta_stato`, eseguibile dall'app) scrive le righe di processo e rifiuta le manuali;
  senza `action_key` perché `fn_available_actions_lotto` mostra un pulsante solo dove c'è.
* **Il nucleo del lotto scrive lo stato con `script.fn_doc_scrivi_stato`**, non con `fn_cambia_stato_lotto`: in
  «riporta in lavorazione» sparisce la seconda richiesta dello stesso permesso (lo chiede il verbo, una volta,
  prima della pulizia). Il lotto fermo a metà (EMESSA) torna in bozza dal recupero sulla riga che esiste già, che
  porta `numera_fatture_lotti`: il recupero chiede la sua azione nel verbo, non quella della riga.
* **Nel log dell'errore dei legami il nome della funzione è `fn_svuota_fatture_by_ids`** (prima
  `fn_cleanup_fatture_by_ids`): il guard sta nel nucleo.
* **I codici evento hanno un catalogo** (`config.eventi_dominio`): i due nuovi sono dichiarati lì. Nella proposta
  non c'erano.
* **Il verbo conta sui controlli differiti.** A metà della transazione lotto e fatture non sono
  coerenti (prima le fatture in bozza, poi il lotto): il controllo di coerenza, differito, li trova allineati alla
  fine. È così per ogni passo del giro. Il pgTAP, che tiene i vincoli immediati, chiama il verbo in un'unità di
  lavoro differita.
* **Difetti miei trovati dalla prova e corretti**: `-95` era composto dal corpo di *rollback* di `-83` (le due
  funzioni di perimetro ritirate da `-85`): rifatto sul corpo vivo. Nel verbo un cast con `%TYPE`, che in
  un'espressione non esiste.

#### Che cosa è provato, e che cosa no

* `scripts/prova_changeset.py` sui tredici changeSet insieme, coi CSV simulati: estratto eseguito per intero,
  catalogo identico prima e dopo.
* `db/pgtap/vendite/test-recupera-numeri-fatture-v1.sql` (28 asserzioni): **25 verdi**. Coperti: i cinque rifiuti
  del verbo, il recupero su un lotto DEFINITIVA, la traccia, il PDF superato, il tentativo SDI cancellato, il
  plafond cancellato e copiato, il giornale, le porte spente all'uscita, R-1, il numero che si ridà, un lotto fermo
  a metà insieme a uno definitivo, una fattura con riga, lucchetto e aggancio che libera la sua attività.
* ⛔ **I test 8, 9 e 10 sono rossi nella prova, e lì non possono essere verdi.** Dicono che con la GUC accesa
  dall'applicazione il numero non si toglie, il contatore non scende e il movimento di plafond non si cancella.
  La prova gira da proprietario, e dal proprietario la porta si apre: è il disegno. **Sono da leggere nella corsa
  di Tid col runner, come applicazione.** Se lì fossero rossi, la porta è aperta all'app: è il controesempio di
  D-9, e si ferma tutto.
* Non provate, e dichiarate nel file: le due regole che i guard tengono anche a porta aperta (la numerata non si
  cancella, il contatore non scende sotto il seme). La porta la apre solo il proprietario, e il verbo non fa mai
  nessuna delle due scritture.
* Regressione su 62 pgTAP vicini: cinque raccontavano il contratto di prima e sono adeguati
  (`test-fattura-lotto-al-modello-v1`, `test-porta-reset-lotto-e-fondo-v1`,
  `test-cleanup-fattura-copertura-figlie-v1`, `anagrafiche/test-stiva-movimenti-annullo-v1`,
  `script/test-rubinetto-primo-motivo-v1`); gli altri sono uguali con e senza l'estratto.
* `plpgsql_check` sulle funzioni nuove: pulito. `pre-commit` sui file del giro: verde, tranne `check-i18n-keys`,
  rosso per le chiavi già chieste (K-4, K-5) e per le due di K-9.

#### Le guide

| Guida | Esito |
| --- | --- |
| fatturazione | indietro → aggiornata: il recupero ha il gesto, la testata che esce dal lotto, le porte, i due nuclei |
| numerazione-documenti-e-codici §6.7 | **contraddetta** («un contatore va solo avanti»): revoca dichiarata, decisa da Tid (D-3). Scritta come unica eccezione |
| iva-risolutore-di-riga | **contraddetta** (registro «solo aggiunte»): revoca dichiarata, decisa da Tid (D-10). Scritta come unica eccezione |
| architettura-permessi §2.3 | indietro → aggiunta la riga dell'azione |
| cruscotti-fatturazione §7.2 | indietro → la numerazione ha una via di ritorno, straordinaria |
| documenti-e-stampe | indietro → l'evento `SUPERATO` |
| modello-documento-di-vendita | indietro → aggiornata: il ritorno in bozza del lotto ha una sede sola, e la fattura ha tre passaggi manuali suoi, del solo recupero |
| gestione-dei-pagamenti, audit, automazione-db, multi-face-auth, integrazione-ai, pgtap | coerenti |
| Messaggi-di-Errore-e-Generazione-Log, sorgente-polimorfa, righe-del-documento, gestione-commesse | coerenti (aggiunte dalla verifica: lo script le trova sui file del giro, per `vendite.event_log`, la coda di stampa e le attività; nessuna descrive ciò che il giro cambia) |

#### Verifica critica (2026-12-24, `/verifica-db` in una sessione nuova)

Letti i tredici changeSet, il pgTAP nuovo, i cinque adeguati, i CSV, le due sedi dei grant, guide e pagine. I sei
corpi riscritti (`-88`, `-89`, `-93`, `-95`, `-97`, `-99`) sono stati confrontati col corpo vivo su dbdev
(`pg_get_functiondef`): le sole differenze sono quelle dichiarate, e le proprietà fuori dal corpo coincidono.
`-87 … -99` non risultano nel `databasechangelog` di dbdev né dello scratch.

**Corretto**

* **`-96`, il PDF superato due volte.** Il verbo scriveva `SUPERATO` su ogni stampa delle fatture dell'insieme. Una
  fattura che passa da un secondo recupero porta ancora la stampa del primo, già superata: prendeva un secondo
  evento, col numero che la fattura ha **adesso**, e il `detail` diceva «il numero che portava» di un numero che
  quella stampa non ha mai portato. Ora l'evento si scrive solo sulle stampe che non lo hanno. pgTAP: il caso 24
  (che è proprio un secondo recupero di FB1) asserisce `superato=1`; provato rosso sul corpo di prima, verde su
  quello corretto. Allineati `COMMENT`, pagina `manual/` del verbo e guida della fatturazione.
* **`documenti/manual/documenti_generati_eventi.md`** elencava il vocabolario degli eventi senza `SUPERATO`:
  aggiunto, con la nota di migrazione.
* **Guida della fatturazione**, passo 5 del gesto: diceva che lo svuotamento toglie «indirizzi e intestazione».
  L'intestazione (`emittente_snapshot`, `cliente_snapshot`) resta e la riscrive la rigenerazione
  (`vendite.fn_snapshot_intestazione_fattura` sovrascrive); si azzerano atti e importi. Corretto.
* **Questa tabella delle guide**: aggiunte quattro guide che lo script trova e che non avevano un esito.

**Censimenti fatti, senza difetti**

* I satelliti in cascata dalla testata (`pg_constraint` su `vendite.fatture`): rate, indirizzi, atti, elenco delle
  rettifiche nei due versi, coda di stampa, riepiloghi, righe, note. Il nucleo con la regola `RECUPERO` li cancella
  tutti; `critical` lo riallinea il trigger sul diario.
* I lettori della matrice (`prosrc` e viste): i due guard di transizione, `script.fn_doc_stato_modello` e
  `config.fn_get_stati_doc_fiscale`. Lo stato della fattura lo scrivono solo `vendite.fn_fattura_proietta_stato`
  (che rifiuta le righe manuali) e il verbo nuovo.
* Il movimento di plafond di un documento non si annulla (`script.fn_check_annullo_movimento_titolo_iva`:
  `NON_FORZATURA`), quindi la chiave `annulla_movimento_id` non può fermare la cancellazione del recupero.
* La testata uscita dal lotto non viene ripresa da un altro lotto: `vendite.fn_get_or_create_fattura_header` cerca
  solo fra le fatture del lotto.
* Il ramo «lotto senza traccia: la testata vuota resta» di `-97` è coperto dal caso 1 del pgTAP: FB2 e FC1 lasciano
  la bozza senza righe e senza traccia, e restano nel loro lotto.

**Prova**

* I tredici changeSet nell'ordine del migrate (`-87 … -97`, `-99`, i CSV simulati, `-98`): estratto eseguito per
  intero, catalogo identico prima e dopo. La precondizione di `-98` sullo scratch dà 0 perché i nuclei non
  esistono ancora: vale sul database che li ha appena creati.
* pgTAP nuovo: 25 su 28, rossi i soli 8, 9 e 10 (dal proprietario la porta si apre).
* Regressione su 57 pgTAP vicini, uno per volta: tutti uguali con e senza l'estratto, tranne i cinque adeguati, che
  migliorano.
* `pre-commit` sui file del giro: verde, tranne `check-i18n-keys` (K-4, K-5, K-9b).

**Non verificato, e perché**

* **I casi che dicono qualcosa solo come applicazione**, rossi sullo scratch prima e dopo: un rosso che c'era già
  nasconde una regressione sullo stesso caso. Si leggono nella corsa col runner:
  `test-recupera-numeri-fatture-v1` 8, 9, 10; `test-registri-progressivi-non-arretrano-v1` 12, 13, 18, 19, 20 (è il
  pgTAP del guard riscritto da `-89`); `test-porta-reset-lotto-e-fondo-v1` 3, 7, 8;
  `test-reset-fattura-plafond-consumato-v1` 9; `test-recupero-fatture-domanda-v1` 30.
* **Il ramo «lotti o fatture dell'insieme fuori perimetro»** del verbo (`E_RECUPERO_SEQUENZA_NON_INTERA`): il pgTAP
  prova il registro fuori perimetro (caso 7), non una fattura di un'altra azienda dentro un registro visibile, che
  i guard di registro ed emittente non lasciano costruire. È un presidio, non un caso provato.
* **Il rifiuto del nucleo con la regola `RECUPERO` su fatture non pronte**: il nucleo è riservato, e dal runner non
  si chiama. Lo raggiunge solo un verbo rotto.
* I mirror veri dei CSV (la prova li simula) e le voci nuove del loop dei grant e del provisioning.

**Da lanciare, nell'ordine**

1. Migrazione: `make db-migrate`, coi mirror dei quattro CSV. Atteso: tredici changeSet eseguiti, nessun
   `MARK_RAN`.
2. `make db-ci-apply`: il loop dei grant toglie `PUBLIC` dal verbo e tiene riservati i due nuclei.
3. `scripts/testpgtap.sh db/pgtap/vendite/test-recupera-numeri-fatture-v1.sql`. Atteso: 28 su 28. ⛔ Se 8, 9 o 10
   sono rossi, la porta è aperta all'applicazione: ci si ferma.
4. Gli altri, attesi tutti verdi: `vendite/test-registri-progressivi-non-arretrano-v1`,
   `vendite/test-porta-reset-lotto-e-fondo-v1`, `vendite/test-reset-fattura-plafond-consumato-v1`,
   `vendite/test-recupero-fatture-domanda-v1`, `vendite/test-fattura-lotto-al-modello-v1`,
   `vendite/test-cleanup-fattura-copertura-figlie-v1`, `vendite/test-riporta-lotto-a-draft-v1`,
   `vendite/test-fatture-guard-numero-fiscale-v1`, `anagrafiche/test-stiva-movimenti-annullo-v1`,
   `script/test-rubinetto-primo-motivo-v1`, `documenti/test-documenti-generati-eventi`,
   `documenti/test-documenti-stampa-e-storia-v1`, `dbops/test-definer-senza-public-v1`.
5. Doc auto-generata rigenerata; poi `scripts/codici-errore-baseline.sh` (B-7), da cui la sessione DB prende le
   sole righe del giro.

#### Esito dell'apply (2026-12-24)

* **Applicato da Tid su dbdev**: i tredici changeSet `20261223-87 … -99` risultano `EXECUTED` nel
  `databasechangelog` (letto dalla sessione DB in sola lettura), coi mirror dei quattro CSV e il loop dei grant
  rieseguito dopo `-98`.
* **pgTAP verdi dal runner, come applicazione** (riferito da Tid). Chiude ciò che la prova sullo scratch non poteva
  vedere: i casi 8, 9 e 10 di `test-recupera-numeri-fatture-v1` — con la GUC accesa dall'applicazione il numero non
  si toglie, il contatore non scende, il movimento di plafond non si cancella — e gli altri casi «solo come
  applicazione» elencati sopra.
* **Doc auto-generata rigenerata** dalla sessione DB prima del commit (`scripts/gen_db_docs.py`, da dbdev):
  nell'albero non risultava. Tredici file, tutti del giro: le quattro pagine nuove (`fn_recupera_numeri_fatture`,
  `fn_porta_recupero_numeri_aperta`, `fn_svuota_fatture_by_ids`, `fn_lotto_riapri_in_bozza`), sei funzioni
  riscritte, la tabella `soggetti_titoli_iva_movimenti` coi due trigger, i due indici di `vendite`.
* **Baseline B-7** (`db/baseline-codici-errore-famiglie.tsv`), le sole righe del giro, coi valori misurati su dbdev
  in sola lettura: `E_RECUPERO_CONTATORE_NON_TROVATO` 1 → 2 punti (lo solleva anche il verbo), nuova
  `E_RECUPERO_MOTIVO_OBBLIGATORIO` (`PARAMETRO`, 1 punto). Nessun codice del giro acquista una famiglia.
  `E_RECUPERO_INSIEME_CAMBIATO` non compare nella misura. `E_VENDITE_CHIAMATA_NON_VALIDA` (74 → 89 punti, stesse
  famiglie) porta anche il contributo di altri cantieri e resta com'era, come le altre righe della fotografia che
  non sono di questo giro.
* **Restano dichiarati come non provati** i due presidi a porta aperta (la numerata non si cancella, il contatore
  non scende sotto il seme) e i due rami del §«Non verificato» che nessun chiamante lecito raggiunge.
* **Aperto fuori dal DB**: K-9a e K-9b al team BE/FE, da ora; `check-i18n-keys` resta rosso finché le chiavi non
  entrano nei locales.

#### Al team BE/FE (K-9, da aggiungere alle richieste del §9)

| # | Che cosa | File | Quando |
| --- | --- | --- | --- |
| K-9a | Rigenerare il file generato degli errori: entrano `E_RECUPERO_INSIEME_CAMBIATO` e `E_RECUPERO_MOTIVO_OBBLIGATORIO` | `backend/apps/core/services/error_policies_generated.py` | dopo l'apply |
| K-9b | Due chiavi nei locales, italiano e inglese, per le etichette dei due eventi: `config.eventi_dominio.lotto_numeri_recuperati`, `config.eventi_dominio.lotto_testate_sganciate` | `frontend/src/locales/it.json`, `en.json` | dopo l'apply |
| K-9c | Da sapere: nell'elenco degli eventi di una stampa compare `SUPERATO`; nel giornale del lotto compaiono `LOTTO_NUMERI_RECUPERATI` e `LOTTO_TESTATE_SGANCIATE`. Una fattura può essere una bozza vuota fuori da ogni lotto | — | — |
| K-9d | La chiamata del verbo arriva col passo 5, con la lista della procedura. Il contratto: `vendite.fn_recupera_numeri_fatture(registro, anno, serie, numero di partenza, motivo, fatture attese)`, dove «fatture attese» sono gli id restituiti dalla domanda che l'operatore ha confermato. `E_RECUPERO_INSIEME_CAMBIATO` vuol dire «rileggi l'elenco e conferma di nuovo» | — | passo 5 |

### 11.7 Il presidio rosso dopo l'apply: la risalita dei motivi dal contratto (2026-12-24)

**Stato: chiuso. `20261224-01` e `20261224-02` (D-RC-1, in fondo) applicati da Tid su dbdev e sullo scratch il
2026-12-24, pgTAP verdi dal runner (riferito da Tid), doc auto-generata rigenerata dalla sessione DB, committato su
richiesta di Tid.** Ciò che segue è il racconto della scrittura e della prova sullo scratch, in `ROLLBACK`.

#### Il fatto

Dopo l'apply del passo 3, `dbops/test-punti-canale-campo-v1` è rosso al test 2 («nessun ramo cieco») su
`vendite.fn_recupera_numeri_fatture`. Nel giro del passo 3 era stato allineato il rubinetto
(`script/test-rubinetto-primo-motivo-v1`, da 89 a 90) e questo pgTAP non era stato lanciato.

* Il verbo solleva il primo motivo con l'helper, ma i motivi li prende da `vendite.fn_recupero_fatture_insieme`.
* La risalita `dbops.vw_funzioni_check_codici` legava un punto ai codici solo attraverso i nomi `fn_check_*` scritti
  nel suo corpo. La domanda non si chiama così: restituisce i motivi in una colonna d'uscita, accanto all'insieme.
* È la prima funzione che costruisce motivi suoi senza essere una check: `E_RECUPERO_NUMERO_FUORI_FASCIA`,
  `E_RECUPERO_FATTURA_SOTTO_IL_SEME`, `E_RECUPERO_SEQUENZA_NON_INTERA`, `E_RECUPERO_FATTURA_SENZA_LOTTO`. Quei
  quattro motivi non li leggeva nessun presidio.

#### La decisione (Tid, 2026-12-24)

Fra le tre strade (riconoscere la sorgente dal contratto, portare i quattro motivi in una `fn_check_*`, eccezione
nominale nel test) Tid sceglie la prima, col range `20261224-01 … -10`.

**Una sorgente di motivi è una `fn_check_*`, riconosciuta dal nome, oppure una funzione che dichiara in uscita un
argomento `motivi` di tipo `jsonb`, riconosciuta dal contratto in `pg_proc`.** Lo stesso nome in uno schema dove il
contratto non c'è non è una sorgente.

#### Che cosa è scritto

| File | Che cosa fa |
| --- | --- |
| `20_code/dbops/20261224-01-update-vw-funzioni-check-codici-sorgenti-dal-contratto` | la vista riconosce le sorgenti dal contratto: nel legame dal punto, nella chiusura, nelle due forme della delega e nel prefiltro; COMMENT riscritto |
| — | i numeri `20261224-02 … -10` del range sono **liberi**: gli scheletri che li occupavano sono tolti lo stesso giorno, su richiesta di Tid. Una correzione dopo l'apply prende il numero da `scripts/prossimo_changeset.py` |
| `db/pgtap/dbops/test-punti-canale-campo-v1.sql` | da 19 a 21 casi: il 20 costruisce la domanda coi motivi in uscita e il verbo che ne solleva il primo, il 21 l'omonima senza contratto in un secondo schema |
| `80_data/sql/dbops/presidi.csv` | la nota di `dbops.vw_funzioni_check_codici` dice le due specie di sorgente (mirror all'apply) |
| `docs/it/dbzero/dbops/manual/` | `vw_funzioni_check_codici`, `vw_punti_primo_motivo`, `vw_punti_canale_campo`, `fn_corpo_leggibile` |

Le viste `dbops.vw_punti_canale_campo` e `dbops.vw_punti_primo_motivo` non cambiano: leggono la risalita.

#### La prova

* **I sei pgTAP che leggono la risalita, senza e con l'estratto** (`scripts/prova_changeset.py`):
  `dbops/test-punti-canale-campo-v1` senza 19 ok e 2 rossi (il 2 e il 20), con 21 su 21; invariati
  `dbops/test-vw-funzioni-check-codici-sotto-jit-v1` (5), `script/test-rubinetto-primo-motivo-v1` (7),
  `script/test-catalogo-messaggi-errore-completo` (7), `dbops/test-presidi-codici-corpo-leggibile-v1` (11),
  `pagamenti/test-righe-contabili-eliminazione-v1` (35).
* **Mutazione**: tolto il filtro sul contratto dalla chiusura e dalle sorgenti, il test 21 diventa rosso.
* **Le tre viste riga per riga, prima e dopo, sullo scratch.** Cambiano solo le righe attese:
  * il verbo si lega a otto codici, i quattro della domanda e i quattro di `script.fn_check_fatture_recuperabili`;
  * i quattro codici della domanda passano da `NOMINATO` a `MOTIVO`, con i quattro ereditati;
  * due legami in più, senza effetto sui presidi: `vendite.fn_recupero_fatture_punti_di_partenza` verso la
    domanda, e `anagrafiche.fn_check_copia_indirizzo_soggetto` verso
    `anagrafiche.fn_tipi_indirizzo_proponibili_soggetto`, che ha il contratto e non nomina codici.
* **Costo stimato** (soglia del JIT 100.000): la risalita da 16.668 a 20.701, il canale del campo da 50.780 a
  58.845, il rubinetto da 21.102 a 25.134. Misure dello scratch del 2026-12-24.
* **Censimento del contratto** (catalogo di dbdev, 2026-12-24): fuori dalle `fn_check_*` dichiarano `motivi jsonb`
  in uscita sette funzioni, le due domande del recupero e cinque `anagrafiche.fn_*_proponibili_*`. Solo
  `vendite.fn_recupero_fatture_insieme` costruisce motivi suoi.
* **Lettori della vista**: le sole `dbops.vw_punti_primo_motivo` e `dbops.vw_punti_canale_campo` (`pg_depend`);
  nessuna funzione; i sei pgTAP sopra.

**Non provato sullo scratch**: il mirror di `presidi.csv` (cambia il testo di una nota, tredici campi su tutte le
righe dopo la modifica) e la corsa col runner su dbdev, che è di Tid.

#### Limiti dichiarati

* Una domanda che legge un'altra domanda in `FROM` e ne passa i motivi per un record
  (`vendite.fn_recupero_fatture_punti_di_partenza` con l'insieme) non è una delega riconosciuta. Chi ne sollevasse
  il primo motivo uscirebbe come ramo cieco: si vede.
* Il contratto è il nome `motivi` e il tipo `jsonb`: una funzione che restituisce i motivi in una colonna dal nome
  diverso non entra.

#### Per Tid

⚠️ D-RC-1 è **accolta** (Tid, 2026-12-24): il building block entra nella risalita. Che cosa è scritto: «D-RC-1,
che cosa è scritto», in fondo.

* **D-RC-1 — il motivo dei legami resta fuori dalla lettura.** `script.fn_motivo_fatture_legami_fermano`
  (`20261223-61`) costruisce il motivo `E_FATTURE_LEGAMI_FERMANO` e lo restituisce come oggetto `jsonb` a due
  check, `script.fn_check_fatture_legami_fermano_pulizia` e `script.fn_check_fatture_recuperabili`. Non si chiama
  `fn_check_*` e non ha il contratto: per la risalita il codice è `NOMINATO` nel building block e non è un motivo
  delle due check, né un codice dei punti che ne sollevano il primo. Non fa rosso nessun presidio. Le strade:
  riconoscere anche i building block `fn_motivo_*` come sorgenti (un changeSet sulla stessa vista, dal range), o
  lasciare com'è. Non è scritto niente.
* **Guide verificate** (`scripts/guide_coinvolte.py` sugli oggetti delle tre viste): nessuna guida e nessuna nota di
  dominio le cita; `Messaggi-di-Errore-e-Generazione-Log` e `presidi-e-registri-del-debito` nominano il rubinetto
  senza descrivere come la risalita riconosce una sorgente: coerenti.

#### D-RC-1, che cosa è scritto (2026-12-24)

**La regola.** È una sorgente di motivi anche il building block `fn_motivo_*`, riconosciuto dal nome come la
check: costruisce un motivo solo e lo restituisce alla check, che lo accoda ai suoi. La forma con cui la check lo
prende (`v_m := x.fn_motivo_…(…)`) era già una delega riconosciuta.

| File | Che cosa fa |
| --- | --- |
| `20_code/dbops/20261224-02-update-vw-funzioni-check-codici-sorgenti-fn-motivo` | accanto a `fn_check_*` la vista riconosce `fn_motivo_*`: nei pattern, nel prefiltro, nei due filtri e nell'esclusione dalle sorgenti dal contratto; COMMENT riscritto. Base: il corpo applicato di `-01` |
| `db/pgtap/dbops/test-punti-canale-campo-v1.sql` | da 21 a 22 casi: il 22 costruisce il building block, la check che ne accoda il motivo e il verbo che solleva il primo |
| `presidi.csv`, quattro pagine `manual/` di `dbops` | la terza specie di sorgente |

**Censimento** (catalogo di dbdev, 2026-12-24): le funzioni `fn_motivo_*` sono due.

* `script.fn_motivo_fatture_legami_fermano` costruisce `E_FATTURE_LEGAMI_FERMANO`.
* `script.fn_motivo_delegato` il motivo lo riceve e lo veste: entra come sorgente che non nomina codici (quattro
  legami in più, dalle check che vestono, col codice vuoto) e non aggiunge né toglie niente a nessuno.

**La prova** (`scripts/prova_changeset.py`, scratch già col `-01`):

* `dbops/test-punti-canale-campo-v1` senza 21 ok e 1 rosso (il 22), con 22 su 22. Invariati i cinque pgTAP del
  primo giro e `script/test-motivo-delegato-v1` (7).
* **Le tre viste riga per riga, prima e dopo.** Il buco era più largo di come l'avevo descritto: il codice
  `E_FATTURE_LEGAMI_FERMANO` diventa `MOTIVO` di **sei** check (le due che chiamano il building block,
  `fn_check_lotto_fatture_demolibili`, `fn_check_lotto_annullabile`, `fn_check_lotto_riportabile_a_draft`,
  `fn_check_fattura_eliminabile_da_lotto`) e della domanda del recupero, e un codice del primo motivo di **cinque**
  verbi: `fn_svuota_fatture_by_ids`, `fn_annulla_lotto_da_draft`, `fn_riporta_lotto_a_draft`,
  `fn_elimina_fattura_da_lotto`, `fn_recupera_numeri_fatture`. Nessun'altra riga cambia; `check_emette_valori` non
  cambia per nessuno.
* **Costo stimato**: la risalita da 20.701 a 20.720, il canale del campo da 58.845 a 58.884 (soglia 100.000).
  Misure dello scratch del 2026-12-24.

**Non provato sullo scratch**: il mirror di `presidi.csv` e la corsa col runner su dbdev.

#### Esito dell'apply (2026-12-24)

* **Applicati da Tid** `20261224-01` e `20261224-02`, su dbdev e sullo scratch (`databasechangelog`, letto in sola
  lettura), col mirror di `presidi.csv`.
* **pgTAP verdi dal runner** (riferito da Tid).
* **Doc auto-generata rigenerata** dalla sessione DB (`scripts/gen_db_docs.py`, da dbdev): la pagina della vista e
  le sue righe nei due indici di `dbops`. Nessun altro file cambia.
* **Committato** su richiesta di Tid. Nessun residuo.

## 12. Proposta del passo 4 — lo SDI e la mail intorno al recupero (2026-12-24)

Presentata in chat a Tid il 2026-12-24, alla ripresa del brief. **Niente è scritto**: gli YAML partono col suo ok,
con le risposte a T-1 … T-4 e col range. I fatti sono di **struttura** (corpi, trigger, vincoli e seed letti dalla
doc auto-generata, rigenerata dopo `20261224-02`, dai CSV e dai pgTAP).

### 12.1 Che cosa esiste già, e che cosa il passo riusa

| Oggetto | Che cosa dà | Il passo 4 |
| --- | --- | --- |
| `vendite.fn_fattura_partita_sdi` | «partita» = un tentativo in uno stato diverso da `DA_INVIARE`, o illeggibile | **non cambia**: lo stato «in invio» conta come partito senza toccarla |
| `config.stati_sdi` (CSV, id 1 … 4) | `DA_INVIARE`, `INVIATA`, `CONSEGNATA`, `SCARTATA` | una riga in più |
| `vendite.fn_recupera_numeri_fatture` | `FOR UPDATE` su fatture e tentativi, poi la domanda sotto i lucchetti (i primi due pezzi di D-13) | non cambia |
| evento `SUPERATO` (`-91`, `-96`) | il recupero lo scrive sulle stampe delle fatture liberate | nasce il predicato che lo legge |
| `script.fn_check_invia_email_documento` | due motivi (azienda non scelta, senza file); la legge `documenti.vw_documenti_generati_azioni`, la solleva `config.fn_email_bozza_da_documento` | prende i motivi nuovi |
| `config.fn_check_email_allegato_documento` | giudica la stampa **allegata** a una bozza (altra azienda, altra controparte), dai due guard di `config.email_allegato` e `config.email_outbox` | vedi T-3 |

### 12.2 Fatti trovati, che decidono la forma

* **Il guard deve prendere il lucchetto, non solo leggere il numero.** Un tentativo nuovo, inserito già «in invio»
  mentre il recupero è in corso: un guard `BEFORE` che legge `fatture.numero` senza lucchetto lo trova ancora
  scritto (il recupero non ha chiuso), lascia passare, e l'INSERT aspetta solo dopo, sulla chiave esterna. Il
  recupero chiude, e resta un tentativo partito su una fattura senza numero. La lettura del guard chiede quindi
  `FOR KEY SHARE` sulla fattura: aspetta il recupero e rilegge. L'ordine dei lucchetti è lo stesso del verbo
  (fattura, poi tentativo): niente stallo. La gara non si prova in un pgTAP, che ha una sessione sola: è un presidio
  dichiarato.
  ⚠️ **Corretto scrivendo (2026-12-24): vale per l'INSERT, non per l'UPDATE.** In UPDATE la riga del tentativo è già
  bloccata quando il trigger gira, e chiedere dopo la fattura è l'ordine **inverso** a quello del verbo: uno stallo.
  Il guard in UPDATE legge il numero senza lucchetto; il perché basta è nel §12.7.
* **La lettura non sta sotto la RLS di chi scrive** (linee guida dei trigger, «Un guard che decide su una riga
  correlata»): una funzione `SECURITY DEFINER` del proprietario, che risponde solo «ha il numero».
* **«Partita» si legge dalla tabella, e l'applicazione la scrive direttamente.** `zeroerp_app` ha INSERT, UPDATE e
  DELETE su `vendite.fatture_sdi` (§4.1). Cancellare un tentativo partito, riportarlo a `DA_INVIARE` o spostarlo su
  un'altra fattura rende la fattura «non partita», e il suo numero liberabile. D-13 non lo copre: è T-2.
* **Una stampa entra in una mail da tre strade**, e `fn_check_invia_email_documento` ne giudica una: il gesto
  «invia per email» sulla riga della stampa. Le altre due: la stampa aggiunta come allegato a una bozza (il drawer
  propone «le altre stampe dello stesso documento»), e la bozza aperta **prima** del recupero e confermata dopo.
  `config.fn_email_bozza_conferma` non richiama nessuna delle due check. È T-3.
* **Due fixture pgTAP aprono un tentativo «nel primo stato per id»**, che è `INVIATA`, su una fattura costruita
  senza numero: `script/test-fn-resolve-controparte-ba-id-v1` e `rls/test-rls-fatture-residuo`. Col guard
  diventano rosse: passano a `DA_INVIARE` nello stesso giro (lo stato non è ciò che provano).
* **`vendite.fn_prepare_sdi_payload` riceve lo stato dal chiamante**: l'applicazione può aprire un tentativo in
  qualunque stato. Col guard, uno stato diverso da `DA_INVIARE` passa solo su una fattura numerata. Un verbo per i
  passaggi di stato del tentativo non esiste e non nasce qui: è del cantiere dell'invio allo SDI.

### 12.3 I pezzi

| # | Oggetto | Che cosa fa |
| --- | --- | --- |
| 1 | `config/stati_sdi.csv` | riga `IN_INVIO` («In invio», id 5, ordine fra `DA_INVIARE` e `INVIATA`) (S-6) |
| 2 | lettura riservata «la fattura ha il numero», `SECURITY DEFINER`, con `FOR KEY SHARE` | il minimo che serve al guard |
| 3 | `vendite.trgfn_fatture_sdi_guard_…` + trigger `a10` su `vendite.fatture_sdi`, INSERT e UPDATE | un tentativo in uno stato diverso da `DA_INVIARE` chiede una fattura numerata (D-13). Codice nuovo, `CONFLITTO_STATO` |
| 4 | predicato «questa stampa è superata» (ha l'evento `SUPERATO`) | la regola di S-4 in un posto solo |
| 5 | `script.fn_check_invia_email_documento` | motivo `SUPERATO`, **prima** di `SENZA_FILE` (su una stampa superata «stampa di nuovo» è il consiglio sbagliato). Codice e frase nuovi, `reason_key` `documenti.generati.invia_email_reason.superato`. Il corpo della vista non cambia, cambia il suo COMMENT |
| 6 | catalogo errori (due CSV), pgTAP nuovo del guard (anche come applicazione), `config/test-email-verbi-bozza-v1` e `script/test-rubinetto-primo-motivo-v1` adeguati, le due fixture | — |
| 7 | pagine `manual/` (`fatture_sdi`, `stati_sdi`, le check), guide | vedi §12.5 |

Più ciò che Tid sceglie in T-1 … T-3.

### 12.4 I punti per Tid

✅ **Decisi tutti e quattro da Tid il 2026-12-24: come da proposta.** Range accolto: da `20261224-03`.

* **T-1 — Il motivo «la fattura non è ancora inviata allo SDI» sulla mail non è in nessun passo.** D-2 (c) lo mette
  nel database («il controllo sta nel verbo DB della mail, con un motivo») e S-6 lo conferma; il §5 porta al team
  BE/FE la sola metà del pulsante. Senza, una fattura numerata e non inviata si spedisce per mail e poi il suo
  numero si libera: il caso che D-2 voleva togliere.
  * **Proposta**: entra in questo passo, nella stessa riscrittura della check. Un predicato nuovo, «inviata» =
    l'**ultimo** tentativo è `INVIATA` o `CONSEGNATA` (D-2 a: non `SCARTATA`, e non «in invio», che è incerto).
    Vale per le stampe di sorgente FATTURA. Codice e frase nuovi.
  * **Conseguenza già dichiarata in S-6**: finché l'invio allo SDI non è costruito nessuna fattura si spedisce per
    mail; per provarla in sviluppo lo stato del tentativo si scrive a mano.
  * Alternativa: resta fuori, e lo costruisce il cantiere dell'invio allo SDI. Il buco resta aperto fino ad allora.
* **T-2 — Un tentativo partito non torna indietro.** Completa D-13 (2026-12-22).
  * **Proposta**: lo stesso guard rifiuta la DELETE di un tentativo in uno stato diverso da `DA_INVIARE` e l'UPDATE
    che lo riporta a `DA_INVIARE`; `fattura_id` e `tentativo_num` diventano identità (lucchetto di colonna
    generato). Il recupero cancella solo tentativi `DA_INVIARE`, e la pulizia arriva solo su fatture senza numero,
    che col pezzo 3 hanno solo tentativi `DA_INVIARE`: nessuna porta da aprire. «In invio» incerto resta tale
    finché qualcuno non scrive l'esito: si sbaglia dal lato sicuro (S-6).
  * Alternativa: resta la disciplina dell'applicazione. La regola che protegge un contatore fiscale dipenderebbe
    da chi scrive la tabella.
* **T-3 — Fin dove arriva «una stampa superata non si spedisce».** S-4 nomina la sola check del gesto.
  * **Proposta**: tutte e tre le strade, dallo stesso predicato. Il gesto (pezzo 5); l'allegato
    (`config.fn_check_email_allegato_documento` prende il motivo, e lo sollevano i due guard che la chiamano già);
    la conferma (`config.fn_email_bozza_conferma` rifiuta una bozza che cita una stampa superata: si toglie
    l'allegato e si rimanda). Se T-1 è accolta, il motivo dello SDI segue le stesse tre strade.
  * Alternativa: solo il gesto, come scritto in S-4. Le altre due strade restano aperte.
* **T-4 — Il nome dello stato**: `IN_INVIO`, descrizione «In invio». E la guida dello SDI resta fra quelle da
  decidere (testata): `config.stati_sdi`, `vendite.fatture_sdi` e `vendite.fn_fattura_partita_sdi` non li cita
  nessuna guida. In questo passo le regole vanno nella guida della fatturazione e nelle pagine `manual/`.

### 12.5 Le guide (`scripts/guide_coinvolte.py --oggetti`, 2026-12-24)

| Guida | Esito atteso |
| --- | --- |
| documenti-e-stampe §6.1 | indietro → i motivi di blocco dell'invio, e che la stampa superata non si spedisce |
| gestione-mail, «Quando un documento non si può spedire» | indietro → le righe nuove della tabella dei motivi (lo script non la trova: nessuno dei suoi oggetti la nomina; era nel §6.3) |
| fatturazione | indietro → lo stato «in invio», il guard dei tentativi, la mail dopo lo SDI se T-1 è accolta |

### 12.6 Che cosa va al team BE/FE (entra nella richiesta del passo 5)

* scrivere `IN_INVIO` e confermarlo (commit) **prima** della chiamata allo SDI; un UPDATE del tentativo che non
  trova la riga vuol dire «la fattura è stata recuperata»: non si spedisce;
* gestire il rifiuto del guard (codice nuovo), e con T-2 i due rifiuti in più;
* le `reason_key` nuove nei locales, il file generato degli errori;
* censire chi elenca gli stati SDI per codice (filtri, etichette): ne compare uno nuovo;
* con T-1: i test e i percorsi che spediscono la stampa di una fattura.

### 12.7 Che cosa è scritto (2026-12-24)

Scritto e provato sullo scratch (`zeroerp_ruoli`, da proprietario, in `ROLLBACK`). **Non applicato, non
committato.** T-1 … T-4 come da proposta.

#### I changeSet

| # | File (`20_code/…`) | Che cosa |
| --- | --- | --- |
| `-03` | `documenti/…create-fn-documento-generato-superato` | il predicato «la stampa è superata» (ha l'evento `SUPERATO`) |
| `-04` | `vendite/…create-fn-fattura-inviata-sdi` | il predicato «la fattura è inviata»: l'**ultimo** tentativo è `INVIATA` o `CONSEGNATA` (T-1) |
| `-05` | `script/…create-fn-motivo-stampa-non-spedibile` | building block: il motivo della stampa, `SUPERATO` poi `FATTURA_NON_INVIATA_SDI` |
| `-06` | `script/…update-fn-check-invia-email-documento-…` | la check del gesto accoda il motivo, fra `AZIENDA_NON_SCELTA` e `SENZA_FILE` |
| `-07` | `config/…update-fn-check-email-allegato-documento-…` | la check dell'allegato accoda il motivo, dopo azienda e controparte (T-3) |
| `-08` | `vendite/…create-trgfn-fatture-sdi-guard-fattura-numerata` | guard `a10`, `SECURITY DEFINER`: stato diverso da `DA_INVIARE` ⇒ fattura numerata (D-13) |
| `-09` | `vendite/…create-trgfn-fatture-sdi-guard-partito-non-torna` | guard `a05`: un tentativo partito non si cancella e non torna `DA_INVIARE` (T-2) |
| `-10` | `vendite/…update-fn-recupera-numeri-fatture-superato-dal-predicato` | il verbo chiede al predicato di `-03`; la sua copia del `NOT EXISTS` si ritira |
| `-11` | `documenti/…update-comment-vw-documenti-generati-azioni-…` | solo COMMENT: i motivi nuovi |
| `-12` | `config/…update-comment-email-verbi-e-guard-…` | solo COMMENT: i due verbi della bozza e i due guard degli allegati |

CSV: `config/stati_sdi.csv` (`5, IN_INVIO`, «In invio», ordine 7); `config/codici_errore.csv` e
`config/messaggi_errore.csv` (quattro codici, tutti `CONFLITTO_STATO`, id 1758 … 1761:
`E_EMAIL_DOCUMENTO_SUPERATO`, `E_EMAIL_FATTURA_NON_INVIATA_SDI`, `E_SDI_TENTATIVO_FATTURA_SENZA_NUMERO`,
`E_SDI_TENTATIVO_PARTITO_NON_TORNA`); `dbops/automation_lock_columns.csv` (`vendite.fatture_sdi.fattura_id` e
`.tentativo_num`, `E_COLONNA_NON_MODIFICABILE`).

#### Le scelte fatte scrivendo

* **Il lucchetto sulla fattura solo in INSERT** (corregge il §12.2). In UPDATE la gara col recupero la decide la
  riga del tentativo, che chi modifica ha già bloccato: se l'UPDATE arriva prima, il verbo rilegge sotto i suoi
  lucchetti un tentativo partito e si ferma; se arriva dopo, il tentativo è stato cancellato e l'UPDATE non trova
  righe (il trigger non gira). Vale perché il verbo blocca **tutti** i tentativi dell'insieme prima di rileggere, e
  perché il numero lo toglie solo lui. Un secondo scrittore che togliesse il numero senza bloccare i tentativi
  riaprirebbe la gara: oggi non esiste, e la porta del numero è una sola.
* **La conferma è coperta senza toccare `config.fn_email_bozza_conferma`.** La conferma copia gli allegati sul
  registro, quell'INSERT passa da `config.trgfn_email_allegato_guard_documento`, che chiama la check di `-07`. Il
  corpo del verbo non cambia, cambia il suo COMMENT. Provato: caso 18 … 20 del pgTAP della mail.
* **Un building block, non due copie.** I due motivi riguardano la stampa, e li chiedono due check con firme e
  diritti diversi: stanno in `script.fn_motivo_stampa_non_spedibile` (`fn_motivo_*`, riconosciuto dalla risalita
  dal `20261224-02`). `INVOKER`: dal gesto legge sotto la RLS di chi guarda, dalla check dell'allegato (`DEFINER`)
  legge da proprietario.
* **L'ordine dei motivi.** Nel gesto: azienda non scelta, superata, non inviata, senza file. Nell'allegato:
  azienda, controparte, poi la stampa. Di una stampa che non è di chi scrive non si dice nemmeno che è superata; e
  su una stampa superata «stampa di nuovo e riprova» porterebbe a rispedire quella.
* **«Inviata» è un elenco, «partita» è una negazione**, apposta: uno stato nuovo o illeggibile conta come partito
  (il numero non si libera) e non conta come inviato (il PDF non parte). `vendite.fn_fattura_partita_sdi` non
  cambia.
* **Nessuna porta sul guard `a05`.** Il recupero cancella solo tentativi `DA_INVIARE` (la domanda sotto i lucchetti
  ha escluso i partiti); la pulizia arriva solo su fatture senza numero, che col guard `a10` hanno solo tentativi
  `DA_INVIARE`.
* **`SECURITY INVOKER` esplicito** su `script.fn_check_invia_email_documento` (era il default, non scritto).
* **`-10` riemette il verbo del recupero per quattro righe.** È la seconda copia della regola «è superata»: si
  ritira nello stesso giro. Corpo generato per script dallo YAML `20261223-96`, rollback = quel corpo.

#### I pgTAP

| File | Esito sullo scratch |
| --- | --- |
| `vendite/test-fatture-sdi-guard-v1.sql` (nuovo, 24) | 24 su 24 |
| `documenti/test-stampa-non-spedibile-v1.sql` (nuovo, 23: il 23 nasce dalla verifica critica) | 23 su 23 |
| `script/test-fn-resolve-controparte-ba-id-v1.sql`, `rls/test-rls-fatture-residuo.sql` (la fixture apre il tentativo in `DA_INVIARE`, non più nel «primo stato per id», che era `INVIATA` su una fattura senza numero) | 12 su 12, 13 su 13 |
| `vendite/test-fn-prepare-sdi-payload-v1.sql` (il lotto pescato dai dati non ha fatture partite: lo «slate» cancella i tentativi) | 10 su 10 |
| regressione senza modifiche: `config/test-email-verbi-bozza-v1`, i tre del recupero, `script/test-rubinetto-primo-motivo-v1`, `dbops/test-definer-senza-public-v1`, `test-trigger-definer-non-montabili-v1`, `test-vw-codici-errore-motivo-nominato`, `script/test-catalogo-messaggi-errore-completo`, `dbops/test-punti-canale-campo-v1`, `test-immutabilita-parla-per-prima-v1`, `test-comment-al-presente-v1` | stesso esito con e senza il lotto |

I rossi che lo scratch ha **anche senza** il lotto (cinque: `test-email-verbi-bozza-v1` 17,
`test-recupera-numeri-fatture-v1` 8, 9, 10, `test-recupero-fatture-domanda-v1` 30) sono casi di RLS e di porte
chiuse all'applicazione, che da proprietario non valgono: non sono di questo giro.

#### ⚠️ Che cosa la prova sullo scratch non ha visto

* **Il ruolo.** La prova gira da proprietario: i due pgTAP nuovi scrivono `vendite.fatture_sdi`,
  `documenti.documenti_generati_eventi` e numerano le fatture con DML diretto, come fanno i pgTAP del recupero. Dal
  runner girano come `zeroerp_app` sotto RLS: è la conferma che manca.
* **I mirror e le automazioni.** Seed e lucchetti di colonna sono entrati con due YAML di simulazione nello
  scratchpad (INSERT generati dai CSV, poi `dbops.fn_run_automations_lock_columns('CI', NULL, false)`), e i grant
  col loop di `90_end/ci_apply/20260205-41`. Il caricatore dei CSV non è provato.
* **La gara fra due sessioni** (INSERT «in invio» contro recupero in corso): presidiata sulla forma (test 3 del
  pgTAP dei guard: `FOR KEY SHARE` nel corpo), non eseguita.
* **Le preCondition** di `-05`, `-06`, `-07`, `-10` chiedono funzioni che nascono nello stesso lotto: sullo scratch
  risultano non soddisfatte prima del lotto, ed è atteso. In apply girano nell'ordine dei numeri.
* **I dati.** Lo scratch non ha lotti con fatture: `test-fn-prepare-sdi-payload-v1` lì salta i casi che pescano dai
  dati. Fatto datato (2026-12-24): `vendite.fatture_sdi` è vuota su dbdev e sullo scratch.

#### Le guide e le pagine

| Guida | Esito |
| --- | --- |
| documenti-e-stampe §6.1 | era indietro → aggiornata: i quattro motivi, la stampa superata non si spedisce, la stampa di fattura parte dopo lo SDI, la regola vale da ogni strada |
| gestione-mail, «Quando un documento non si può spedire» | era indietro → aggiornata: le due righe nuove della tabella, l'ordine, le tre strade |
| fatturazione | era indietro → sezione nuova «I tentativi di invio allo SDI: partita, inviata» sotto il recupero |

Pagine `manual/` nuove: `documenti/fn_documento_generato_superato`, `vendite/fn_fattura_inviata_sdi`,
`script/fn_motivo_stampa_non_spedibile`, `vendite/trgfn_fatture_sdi_guard_fattura_numerata`,
`vendite/trgfn_fatture_sdi_guard_partito_non_torna`. Aggiornate: `config/stati_sdi` e `vendite/fatture_sdi`
(riscritte: erano del gennaio e del febbraio 2026), `vendite/fn_fattura_partita_sdi`,
`script/fn_check_invia_email_documento`, `config/fn_check_email_allegato_documento`,
`config/trgfn_email_allegato_guard_documento`.

**La guida dello SDI resta da decidere** (T-4): le regole stanno nella guida della fatturazione.

#### Che cosa va al team BE/FE (si aggiunge al §12.6, entra nella richiesta del passo 5)

* `reason_key` nuove nei locales: `documenti.generati.invia_email_reason.superato` e
  `documenti.generati.invia_email_reason.fattura_non_inviata_sdi`. Fino ad allora `check_i18n_keys` è rosso;
* il file generato degli errori (quattro codici nuovi, `CONFLITTO_STATO`);
* i due motivi arrivano anche da `POST …/bozze/da-documento/`, dall'aggiunta di un allegato di stampa e **dalla
  conferma** di una bozza: il drawer deve mostrare il rifiuto e lasciar togliere l'allegato;
* ⚠️ **da quando il passo è applicato nessuna stampa di fattura si spedisce per mail** finché l'invio allo SDI non
  scrive `INVIATA` (conseguenza dichiarata in S-6 e in T-1): i test e i percorsi BE/FE che spediscono la stampa di
  una fattura vanno censiti prima dell'apply sul loro ambiente. In sviluppo lo stato del tentativo si scrive a mano,
  su una fattura numerata;
* chi invia allo SDI: `IN_INVIO` scritto e confermato prima della chiamata; UPDATE a zero righe = fattura
  recuperata; dopo uno scarto un tentativo **nuovo** (`fn_prepare_sdi_payload(…, true)`), mai lo stato riportato
  indietro; `fattura_id` e `tentativo_num` non si scrivono in modifica;
* `vendite.fn_prepare_sdi_payload` chiamata con uno stato diverso da `DA_INVIARE` su un lotto con fatture senza
  numero ora è rifiutata (`E_SDI_TENTATIVO_FATTURA_SENZA_NUMERO`).

#### Esito della verifica critica (2026-12-24, `/verifica-db`, sessione di revisione)

Perimetro: `20261224-03 … -12`, i quattro CSV, i cinque pgTAP, guide e pagine. Nessuno dei dieci changeSet è
applicato (letto dal `databasechangelog` di dbdev e dello scratch).

* **Corretto: un caso in più nel pgTAP della stampa** (`documenti/test-stampa-non-spedibile-v1`, 23). L'ordine dei
  motivi nella check dell'allegato (azienda, controparte, poi la stampa) era dichiarato nel COMMENT e qui sopra, e
  nessun test lo costruiva: il 23 chiama `config.fn_check_email_allegato_documento` sulla stampa superata di F2 con
  la controparte giusta (`E_EMAIL_DOCUMENTO_SUPERATO`), con un'altra controparte e senza azienda (i due motivi di
  prima, senza valori: a chi non è della stampa non arriva che è superata). 23 su 23 sullo scratch. La prova del
  rosso col mutante (il building block chiamato prima della controparte) **non** è stata fatta.
* **Nessun difetto nei changeSet.** Controllati: numeri, `id` e `logicalFilePath`; le fasi dei trigger (`a05`, `a10`
  dopo `a03` e `a09`) e i loro eventi; `BEGIN ATOMIC` da solo nel suo `sql:`; i COMMENT al presente, e nessuna fase
  tardiva che li riscrive; il rollback di `-06`, `-07`, `-10`, `-11`, `-12` eseguito da solo su dbdev e sullo
  scratch non cambia né corpo né COMMENT (il «prima» nei file è il vivo); andata e ritorno del lotto intero:
  definizione, COMMENT, proprietario e permessi identici, nessun trigger rimasto.
* **Censimenti rifatti cercando.** Chi scrive `vendite.fatture_sdi`: nel database `vendite.fn_prepare_sdi_payload`
  (INSERT, stato dal chiamante) e `vendite.fn_recupera_numeri_fatture` (DELETE dei soli tentativi da inviare);
  `vendite.fn_svuota_fatture_by_ids` non li cancella, li pretende assenti. Nessun changeSet di `80_data` scrive la
  tabella. Nei pgTAP: gli otto file che la nominano sono quelli adeguati o provati. Nessun pgTAP spedisce la
  stampa di una fattura, tranne quello nuovo. `script.fn_check_fatture_recupero_avvisi` legge gli eventi `SCARICATO`
  e `INVIATO_EMAIL`, non è una terza copia di «è superata».
* **Prova rifatta** (scratch, da proprietario, `ROLLBACK`): il lotto con i seed simulati dai CSV, il giro dei
  lucchetti di colonna e il loop dei grant. I due pgTAP nuovi 24 su 24 e 23 su 23; i tre adeguati verdi, e tredici di
  regressione (i dodici elencati sopra più `vendite/test-famiglie-documento-crud-v1`, che nomina la tabella) con lo
  stesso esito con e senza il lotto (i cinque rossi sono quelli dichiarati qui sopra). Guardrail statici verdi.
  I limiti restano quelli di «Che cosa la prova sullo scratch non ha visto».
* **Per Tid, senza correzione.** (1) Il pre-commit è rosso su `check-i18n-keys` per due chiavi di
  `config/eventi_dominio.csv` del passo 3 (`lotto_numeri_recuperati`, `lotto_testate_sganciate`: K-9 al team BE/FE),
  non per le due `reason_key` di questo passo, che oggi non segnala. (2) `test-fn-prepare-sdi-payload-v1` pesca il
  lotto dai dati: su dbdev i casi 7 … 10 girano, e lì non è stato provato col lotto (dbdev non riceve prove).

#### Esito dell'apply (2026-12-24)

**Applicato da Tid e committato.** `20261224-03 … -12` sono nel `databasechangelog` di dbdev e dello scratch (letto
dalla sessione DB dopo l'apply), nello stesso giro di `-15 … -21` dell'altro cantiere. Su `vendite.fatture_sdi`
sono montati i tre trigger del passo: `trg_fatture_sdi_a03_lock_columns_upd` (generato dal giro delle automazioni),
`trg_fatture_sdi_a05_guard_partito_non_torna_upd_dlt`, `trg_fatture_sdi_a10_guard_fattura_numerata_ins_upd`.
pgTAP verdi dal runner (riferito da Tid): è la conferma come applicazione che la prova sullo scratch non dava. Doc
auto-generata rigenerata.

Restano dichiarati, non chiusi da questo giro: la gara fra due sessioni presidiata solo sulla forma; la prova del
rosso col mutante sul caso 23 del pgTAP della stampa, non fatta; `check-i18n-keys` rosso per le chiavi del passo 3
(K-9) e, quando la doc rigenerata le fa emergere, per le due `reason_key` di questo passo, che sono del team BE/FE.

#### Per l'apply (fatto il 2026-12-24, resta come storia)

1. ~~`/verifica-db` in una sessione nuova.~~ Fatta (qui sopra).
2. Migrate: `-03 … -12` nell'ordine dei numeri, coi mirror di `stati_sdi`, `codici_errore`, `messaggi_errore`,
   `automation_lock_columns`.
3. `db-ci-apply`: monta `trg_fatture_sdi_a03_lock_columns_upd` e toglie `EXECUTE` a PUBLIC dove serve. Senza, il
   test 5, 21 e 22 del pgTAP dei guard sono rossi.
4. pgTAP dal runner: `vendite/test-fatture-sdi-guard-v1`, `documenti/test-stampa-non-spedibile-v1`, poi
   `script/test-fn-resolve-controparte-ba-id-v1`, `rls/test-rls-fatture-residuo`,
   `vendite/test-fn-prepare-sdi-payload-v1`, `config/test-email-verbi-bozza-v1`, i tre del recupero.
5. Doc auto-generata rigenerata; B-7 per le sole righe del giro.

## 13. Passo 5 — la richiesta al team BE/FE della procedura (2026-12-24)

Via di Tid il 2026-12-24. **È il passaggio unico**: riunisce ciò che i passi 1 … 4 hanno lasciato per il team
(K-3, K-9, §12.6, §12.7) e ciò che serve perché la procedura si usi dall'applicazione. **Il DB è già cambiato**, ed
è applicato su dbdev: il backend emette oggi gli stessi codici e le stesse frasi di prima, e nessuna riga qui sotto
aspetta un altro giro DB. Nessun changeSet nasce da questo passo.

### 13.1 Il percorso, censito in lettura

Letto su `dev/db-tid` il 2026-12-24, backend e frontend, in sola lettura. I numeri di riga sono di quel giorno.

* **Nessuno chiama ancora le funzioni nuove.** `vendite.fn_recupera_numeri_fatture`,
  `fn_recupero_fatture_punti_di_partenza`, `fn_recupero_fatture_insieme`, `fn_fatture_legami`, le due tabelle della
  traccia, i due predicati dello SDI e l'azione `recupera_numeri_fatture` non compaiono in `backend/` né in
  `frontend/src/`, tranne che nei commenti del file generato degli errori.
* **I verbi d'uscita del lotto sono il modello del gesto.** View in `backend/apps/vendite/api/views.py`
  (`ApiRiportaLottoADraft`, riga 658), con `handle_post_json(…, require_idempotency_key=True)`; rotte in
  `urls_v1.py:406-422`; service `lotto_reset_service.py:44`; repository `pipeline_repository.py:3291-3376`, una
  `SELECT … FROM vendite.fn_…(%s)`. L'utente arriva al DB dalle GUC di sessione
  (`jwt_audit_authentication.py:223-228`), l'errore DB diventa risposta in `error_responses.py:41`.
* **I contatori di un registro si leggono già**: `ApiRegistroDetail` (`views_registri.py:203`) con
  `registri_repository.py:323` (`list_progressivi`). È la riga da cui parte la domanda: registro, anno, serie.
* **Il pannello dei legami ha un modello, non per la fattura.** `legami_views.py:42` (`build_legami_view`) serve
  sei documenti da `vendite.fn_documento_legami`, e nel frontend `_shared/annullo/legamiApi.js` con
  `DocumentoAnnulloLegamiDialog.vue`. La fattura non ha una view dei legami, e il suo dettaglio
  (`fatture_views.py:55`) non porta il blob `capabilities`.
* **Lo SDI non è costruito.** Nessun codice spedisce, e nessuno porta un tentativo a INVIATA, CONSEGNATA o
  SCARTATA. Il solo scrittore è il task `prepare_sdi_payload_lotto`, che apre il tentativo in `DA_INVIARE`
  (default in `pipeline_repository.py:2510`, `pipeline_service.py:739`, `pipeline_step_executor.py:1118`): coi
  guard del passo 4 resta valido com'è. `vendite.fatture_sdi` e `fatture_sdi_eventi` non hanno lettori né
  scrittori diretti. Nessun enum, filtro o mappa di colori elenca gli stati SDI per codice: `IN_INVIO` non rompe
  niente. La lista delle fatture del lotto legge lo stato SDI del ponte con una LEFT JOIN
  (`vendite_repository.py:3715`): dopo un recupero è vuoto, e lo regge.
* **La mail di una stampa ha tre porte**, tutte in `backend/apps/core/api/email_views.py`: la bozza dal documento
  (riga 235), l'allegato di stampa su una bozza (421), la conferma (363). Nel frontend il composer è
  `documenti/components/EmailDocumentoDrawer.vue`, e il pulsante sta in `DocumentiGeneratiSorgenteList.vue:189-197`
  col motivo da `useAzioneRiga('INVIA_EMAIL_DOCUMENTO')`.
* **Nessun test spedisce la stampa di una fattura.** I test che creano una bozza da una stampa usano la sorgente
  PREVENTIVO (`core/tests/db/test_email_bozza_invio_db.py:98-104`, `EmailDocumentoDrawer.spec.js`,
  `EmailDopoEmissione.spec.js`) o un mock. La regola «la fattura si spedisce dopo lo SDI» non ne rompe nessuno.
* **Gli eventi di una stampa non hanno lettori per codice**: il backend li scrive e basta. `SUPERATO` non rompe
  niente, e oggi non si vede da nessuna parte se non come motivo di blocco della mail.
* **Il giornale del lotto etichetta gli eventi dalla chiave del catalogo** (`vendite_repository.py:5632`,
  `GiornaleCella.vue:69`): i due eventi nuovi escono col codice nudo finché mancano le due chiavi.
* **Il consumo di plafond non ricalcola dopo la spezzatura** (`plafond_fattura_service.py:355-421`):
  `ricalcola_iva_lotto` e `genera_scadenze_lotto` girano nello step EMESSA, prima.

### 13.2 L'elenco chiuso

**A. Subito: sblocca i presidi, non cambia nessun comportamento**

| # | Che cosa | File |
| --- | --- | --- |
| K-9a, K-10 | Rigenerare il file generato degli errori (`genera_error_policies`), col ripiego di ogni codice. Mancano sei codici: `E_RECUPERO_INSIEME_CAMBIATO`, `E_RECUPERO_MOTIVO_OBBLIGATORIO` (K-9a), `E_SDI_TENTATIVO_FATTURA_SENZA_NUMERO`, `E_SDI_TENTATIVO_PARTITO_NON_TORNA`, `E_EMAIL_DOCUMENTO_SUPERATO`, `E_EMAIL_FATTURA_NON_INVIATA_SDI` (passo 4). Sono tutti `CONFLITTO_STATO`, tranne `E_RECUPERO_MOTIVO_OBBLIGATORIO`, che è `DATO_ERRATO` | `backend/apps/core/services/error_policies_generated.py`, `error_messages_fallback.py` |
| K-9b, K-11 | Quattro chiavi nei locales, italiano e inglese: `config.eventi_dominio.lotto_numeri_recuperati`, `config.eventi_dominio.lotto_testate_sganciate` (K-9b); `documenti.generati.invia_email_reason.superato`, `documenti.generati.invia_email_reason.fattura_non_inviata_sdi` (passo 4). ⚠️ Le due della mail si scrivono **senza segnaposto**: la riga della lista delle stampe porta `reason` e `reason_key` e non `valori` (`documenti.vw_documenti_generati_azioni`), e `useAzioneRiga.js:58-68` non ne passa. Il titolo del documento è già sulla riga. Finché mancano, `scripts/check_i18n_keys.py` è rosso | `frontend/src/locales/it.json`, `en.json` |

✅ **Esito del blocco A (team BE/FE, 2026-12-25, committato).** K-9a e K-10: `genera_error_policies`
rilanciato, sei codici in più e nessuna classe cambiata (1481 voci), `--check` allineato; sei frasi di ripiego
senza segnaposto in `error_messages_fallback.py`; i due cancelli dei ripieghi verdi
(`apps.core.tests.services.test_error_policies_classi`). K-9b e K-11: le quattro chiavi in `it.json` e `en.json`,
le due della mail senza segnaposto. Con loro le quindici `vendite.recuperi_numeri.col_*` di K-20, con le
etichette del seed: `scripts/check_i18n_keys.py` è verde. Della lista di K-20 restano view, repository e tab.

**B. La procedura nell'applicazione**

| # | Che cosa | File |
| --- | --- | --- |
| K-12 | **La domanda, in lettura.** Due letture sotto la RLS di chi chiama: i punti di partenza di un contatore (`vendite.fn_recupero_fatture_punti_di_partenza`) e l'insieme di un punto (`vendite.fn_recupero_fatture_insieme`). Contratto nel §9. La rotta sta sotto il registro, accanto alla lettura dei contatori che c'è già | `backend/apps/vendite/api/views_registri.py`, `urls_registri.py`, `db/registri_repository.py` (o un modulo vicino, a scelta del team) |
| K-13 | **Il gesto** (K-9d). `POST` con chiave di idempotenza, sul modello di `ApiRiportaLottoADraft`. La view dichiara `post_permission = "recupera_numeri_fatture"`: il permesso lo chiede comunque il verbo, ma senza la dichiarazione il pulsante non si spegne. Corpo: registro, anno del contatore, serie, numero di partenza, motivo, e `fatture_attese` = i `fatture_ids` della riga che l'operatore ha confermato. Contratto nel §13.3 | `backend/apps/vendite/api/views.py` o `views_registri.py`, rotte, `services/`, `db/pipeline_repository.py` |
| K-14 | **La schermata.** Si parte dalla riga di un contatore di un registro di fatture. Mostra i punti di partenza così come arrivano; per quello scelto, i lotti trascinati, le fatture, ogni contatore con `last_numero` → `last_numero_nuovo` e `ultima_data` → `ultima_data_nuova`, i `motivi` del punto che ferma e gli `avvisi`. Conferma forte, col motivo scritto obbligatorio. Su `E_RECUPERO_INSIEME_CAMBIATO` rilegge la domanda e chiede di confermare di nuovo. Motivi e avvisi con `labelOrCode` e `valori` (non `dettaglio`, §9). Il codename va in `vendite/constants.js:162-167`, e la voce si filtra con `useActionPermission` | `frontend/src/vendite/…` (scheda del registro o `ToolFatturazioneView.vue`, a scelta del team), `vendite/api/`, `vendite/constants.js`, i locales per i testi della schermata |
| K-20 | ✅ 2026-12-25 (§13.6, «Esito di K-20»). **La lista dei recuperi fatti** (D-P5-1, §13.6). Una lista configurabile di sola lettura, `lista_codice` `vendite.recuperi_numeri`, sulla vista `vendite.vw_recuperi_numeri`, sul modello di `vendite.fondi_fattura_da_decidere` (`views_fondi_fattura.py:46`, `FondiFatturaDaDecidereTab.vue`): view di lista ed export con lo stesso `lista_codice`, repository, tab accanto alla schermata del recupero. Quindici chiavi nei locales, `vendite.recuperi_numeri.col_*` (i codici sono nel §13.6): `check_i18n_keys` legge il CSV delle colonne, e le chiede da subito. La whitelist di ordinamento del repository porta le colonne che il seed dà per ordinabili: tutte tranne `motivo` e `registro_descrizione` (`scripts/gen_seed_lista.py --verifica-ordinamento vendite.recuperi_numeri`). La lista ha il perimetro dell'azienda e non il bollino multi-emittente: chi vede più aziende ne sceglie una. Nessuna azione di riga nel seed: se il team vuole il dettaglio delle fatture liberate (`vendite.recuperi_numeri_fatture`, in sola lettura sotto RLS), la colonna delle azioni è una riga di CSV da chiedere al DB | `backend/apps/vendite/api/`, `db/`, `urls`; `frontend/src/vendite/components/`, `api/`, `stores/`; `frontend/src/locales/it.json`, `en.json` |
| K-3 | **Il pannello dei legami della fattura**, per l'assistenza. Contratto nel §7. Una view in più da `build_legami_view` non basta: quella fabbrica legge `vendite.fn_documento_legami`, la fattura legge `vendite.fn_fatture_legami` con un gruppo di una fattura, e ha colonne sue (`chi_disfa`, `come_si_disfa`, `ferma_pulizia`, `ferma_recupero`) | `backend/apps/vendite/api/fatture_views.py`, `urls_fatture.py`, `db/vendite_repository.py`; `frontend/src/vendite/components/FatturaDrawer.vue` |

**✅ Esito di K-12, K-13, K-14 (team BE/FE, 2026-12-25, committato)**

*Backend.* Tre rotte sotto il registro, in `apps/vendite/api/views_recupero_numeri.py` (rotte in
`urls_registri.py`), col service `services/recupero_numeri_service.py` e il repository
`db/recupero_numeri_repository.py`:

| Metodo | Path | Che cosa fa |
| --- | --- | --- |
| `GET` | `/api/v1/vendite/registri/<id>/recupero-numeri/punti/?anno=&serie=` | I punti di partenza del contatore, così come li dà `vendite.fn_recupero_fatture_punti_di_partenza`: `{registro, anno, serie, punti}` |
| `GET` | `/api/v1/vendite/registri/<id>/recupero-numeri/insieme/?anno=&serie=&numero_da=` | La riga di `vendite.fn_recupero_fatture_insieme`, più `fatture` e `lotti`: gli stessi id di `fatture_ids` e `lotti_ids` coi campi per riconoscerli a video (numero, data, cliente, totale; codice del lotto) |
| `POST` | `/api/v1/vendite/registri/<id>/recupero-numeri/` | Il gesto: corpo `{anno, serie, numero_da, motivo, fatture_attese}`, `Idempotency-Key` obbligatoria, `post_permission = "recupera_numeri_fatture"`. Risponde con la riga del verbo |

* `anno` è obbligatorio (0 = numerazione continua) e non si deduce mai dalla data di oggi; `serie` assente o vuota è
  il contatore senza serie.
* Le due letture applicano il perimetro sul **registro** (`RegistriRepository.get_registro` con gli emittenti di chi
  chiama, 404 `E_VENDITE_NOT_FOUND`): `vendite.registri_fatturazione` non ha la RLS, e senza quel cancello un id
  altrui riceverebbe l'ultimo numero di un sezionale non suo. Il gesto non ripete né perimetro né permesso: li
  controlla il verbo.
* Il service controlla la sola **forma** del corpo (400 `E_VENDITE_VALIDATION` col campo). Il motivo assente o vuoto
  viaggia com'è: lo rifiuta il verbo, con `E_RECUPERO_MOTIVO_OBBLIGATORIO`. `fatture_attese` non si riordina e non
  si deduplica.
* La `serie` è un pezzo della chiave del contatore e viaggia com'è (revisione del 2026-12-25): le due letture
  la ripulivano dagli spazi e il gesto no, e la colonna non li vieta.
* Presìdi: `tests/api/test_recupero_numeri_api.py` (14), `tests/services/test_recupero_numeri_service.py` (6),
  `tests/db/test_recupero_numeri_db.py` (6, sul database provvisto: il mondo minimo dei pgTAP, la domanda, il gesto
  riuscito, i rifiuti `E_RECUPERO_MOTIVO_OBBLIGATORIO`, `E_RECUPERO_INSIEME_CAMBIATO`, `E_PERMESSO_NEGATO`, il
  registro fuori perimetro). Verdi, come i presìdi delle rotte (schema OpenAPI, rotte, azioni dichiarate) e mypy.
  ⚠️ `ruff` non è installato su questa macchina: lo passa il pre-commit.

*Frontend.* La schermata è il dialog `amministrazione/components/RecuperoNumeriDialog.vue`, aperto dal pulsante
«Recupera numeri» sulla riga del contatore nel drawer del registro (`RegistroNumerazioneDrawer.vue`): «si parte dalla
riga di un contatore», e lì l'emittente, il registro e il contatore sono già scelti. Il client è
`amministrazione/api/recuperoNumeri.js`.

* Mostra i punti come arrivano; il punto che ferma ha i suoi motivi e non si sceglie. Per il punto scelto: i
  contatori con `last_numero → last_numero_nuovo` e `ultima_data → ultima_data_nuova`, i lotti, le fatture, gli
  avvisi. Motivi e avvisi con `labelOrCode` e `valori`.
* Conferma forte con `MotivoDialog`, motivo obbligatorio. Al gesto partono `numero_da` e `fatture_ids`
  dell'**insieme** (a metà di un lotto il numero è quello a cui il database è sceso), con la chiave del gesto
  (`useChiaveGesto`).
* ⭐ Dopo un rifiuto del gesto la domanda si rifà e la conferma si richiede, **qualunque sia il codice**: il
  frontend resta cieco ai codici, e `E_RECUPERO_INSIEME_CAMBIATO` è il caso che lo chiede. Fa eccezione il rifiuto
  che nomina un campo (il motivo): lì il dialog del motivo resta aperto.
* Il pulsante c'è per chi ha l'azione e non è in sola lettura (`useActionPermission`). Dopo il recupero il drawer
  rilegge i soli contatori.
* Presìdi: `RecuperoNumeriDialog.spec.js` (10), `RegistroNumerazioneDrawer.spec.js` (5, invariata), `npm run lint`,
  `npm run guards`, `check_i18n_keys` verdi. Provata a video da Tid il 2026-12-25 (recuperi 21 e 22, §13.8).

*Pagine API* (`docs/it/backend/vendite/manual/`), allineate il 2026-12-25: `api_registri_numerazione` (le tre rotte, le
risposte, i rifiuti), `api_reset_lotto_draft` (`E_FATTURE_LEGAMI_FERMANO`, e il limite dopo un recupero: ⚠️ da togliere
col §13.8), `api_preventivi` (`righe_ids` con un elemento non valido è un 400).

*Tre scostamenti dalla riga di K-14, dichiarati.*

1. **La sede è il drawer del registro, in `amministrazione/`, non `frontend/src/vendite/…`.** La scheda del registro
   vive lì dal CRUD dei registri (rotte sotto `/vendite/`, maschera nel drawer dell'emittente), e
   `amministrazione -> vendite` non è un arco ammesso da `check-confini-domini`. Da «Tool fatturazione» la schermata
   avrebbe dovuto far scegliere emittente, registro e contatore, e la lista dei registri rifiuta (422) chi ha più
   emittenti nello scope senza indicarne uno.
2. **Il codename sta in `amministrazione/constants.js`** (`AZIONE_RECUPERA_NUMERI_FATTURE`), per lo stesso confine.
3. **La classe `.app-mini-table` è passata da scoped a `main.css`**: la tabellina dei contatori e quelle del dialog
   hanno la stessa forma (regola del 2 su un CSS; vedi la domanda 3).

**Domande aperte (per Tid)**

1. ✅ **La sede della schermata** (Tid, 2026-12-25): tutte e due. Resta la riga del contatore nel drawer del registro,
   e in «Tool fatturazione» la lista dei recuperi ha il pulsante che fa scegliere il registro (§13.6, «Esito di K-20»).
2. ✅ **«Registro di fatture»** (Tid, 2026-12-25): il pulsante si mostra solo dove il recupero esiste, e a dirlo è il
   DB. Richiesta nel §13.7 A.
3. ✅ **Regola del 2, CSS** (Tid, 2026-12-25): `.app-mini-table` resta in `main.css`.
4. ✅ **Regola del 2, backend** (Tid, 2026-12-25): estratto `PayloadValidator.interi_positivi`. Le copie erano
   cinque, non tre: anche `commesse_service._parse_ids_list` e `preventivi_views._parse_righe_ids`, che con un
   elemento non numerico dava un 500. Tutte passano dal BB.
> ↪ **Resta nel [documento vivo](../../work-in-progress/brief-db-fattura-numerata-non-inviata.md), §13.2**: la domanda 5, il gesto dalle righe dei lotti, ancora aperta.

**C. Ciò che il recupero cambia per chi legge già**

| # | Che cosa | File |
| --- | --- | --- |
| K-15 | **Una fattura può essere una bozza vuota fuori da ogni lotto** (la testata che la rigenerazione non ritrova, K-9c). Censito: testata, lista delle fatture e scheda non passano dal lotto, e la reggono. Due letture partono dal ponte e non la vedono più: la lista delle fatture del lotto (`vendite_repository.py:3786`, giusto così) e il giornale del lotto (`vendite_repository.py:5313-5316`), dove gli eventi di quella fattura spariscono dalla storia del lotto: resta `LOTTO_TESTATE_SGANCIATE`, che dice quante ne sono uscite. Da decidere nel team come la scheda della fattura dice «vuota, uscita dal lotto dopo un recupero»: oggi mostra una bozza senza righe e senza numero | `backend/apps/vendite/db/vendite_repository.py`, `frontend/src/vendite/components/FatturaDrawer.vue`, `FattureSearchTable.vue` |
| K-16 | **La stampa superata si deve vedere.** Oggi lo dice solo il motivo che spegne «invia per email». La lista delle stampe legge per ogni riga `documenti.fn_documento_generato_superato(id)`, eseguibile dall'applicazione, e mostra il segno. Il frontend non ricalcola dagli eventi | `backend/apps/documenti/db/documenti_repository.py:1425` (`list_documenti_per_sorgente`), `frontend/src/documenti/components/DocumentiGeneratiSorgenteList.vue` |
| K-17 | **I due motivi della mail arrivano da tre porte**: la bozza dal documento, l'allegato di stampa, la conferma di una bozza aperta prima del recupero. Il composer mostra il rifiuto e lascia togliere l'allegato. ⚠️ Da quando il passo 4 è applicato **nessuna stampa di fattura si spedisce per mail** finché l'invio SDI non scrive `INVIATA`: `EmailDopoEmissione.vue` sulla fattura trova sempre il motivo. In sviluppo lo stato del tentativo si scrive a mano, su una fattura numerata | `backend/apps/core/api/email_views.py` (235, 363, 421), `frontend/src/documenti/components/EmailDocumentoDrawer.vue`, `EmailDopoEmissione.vue` |

> ↪ **Resta nel [documento vivo](../../work-in-progress/brief-db-fattura-numerata-non-inviata.md), §13.2 D**: K-18, le regole per il cantiere dell'invio allo SDI.

**✅ Esito di K-3, K-15 … K-17, K-19 (team BE/FE, 2026-12-25, committato)**

* **K-3.** `GET /vendite/fatture/<id>/legami/` (`ApiFatturaLegami`, `get_fattura_legami`,
  `VenditeRepository.list_fattura_legami`): le righe di `vendite.fn_fatture_legami` come arrivano, più il numero della
  controparte dalla sede unica del formato. Nel drawer della fattura c'è la scheda «Legami» (`FatturaLegamiTab.vue`):
  prima ciò che ferma, poi il resto, un gruppo per tipo e risposta col conto. ⛔ Nessuna regola nel backend né nel
  frontend. La `famiglia` arriva nella risposta e a video non si mostra.
* **K-15.** Il dettaglio porta `uscita_dal_lotto`: valorizzato se la fattura è senza numero, senza righe, fuori da ogni
  lotto e nella traccia dei recuperi. La scheda lo dice in testa, col numero e la data che portava e il giorno del
  recupero. Provato in lettura su dbdev: la 45105 risponde (109 - VX2), la 81407 no, perché è ancora nel lotto. La
  **lista** delle fatture non ha un segno: vorrebbe un campo in `vendite.vw_fatture_lista`, e si lega alla domanda del
  §13.8 su chi vede e chi chiude queste testate.
* **K-16.** Ogni riga della lista delle stampe porta `superata`, da `documenti.fn_documento_generato_superato`, e
  mostra il segno «Superata» accanto allo stato.
* **K-17.** Le tre porte rispondevano già col rifiuto del DB. Mancava che il motivo restasse a video: il composer lo
  tiene sopra gli allegati, finché l'operatore ne toglie uno o ritenta. `EmailDopoEmissione` non è montato sulla
  fattura, che non ha un'emissione dal drawer: lì non c'è niente da cambiare.
* **K-19.** Mancava un ricalcolo: provato e risolto nel backend, §13.9.

*Prove.* I test del blocco coi test sul DB vero accesi (`ZEROERP_TEST_DB_E2E=1`), le spec del pannello e di
`src/documenti`, eslint e mypy sui file toccati: verdi. La suite intera non è stata lanciata, e le schermate non sono
state provate a video.
*Guide.* `fatturazione` e `documenti-e-stampe` erano indietro, aggiornate nel giro; `gestione-mail`,
`audit-e-tracciabilita`, `automazione-db` e `modello-documento-di-vendita` coerenti. Coerenti anche
`termini-di-pagamento` (§5, «Quando il piano si rifà») e `gestione-dei-pagamenti`: dicono che il piano si rifà finché
la fattura è modificabile, e che una rata già citata da un incasso ferma l'operazione.

**Verifica critica di K-3, K-15 … K-17, K-19 e K-20 (2026-12-25, `/verifica` in una sessione nuova).** Corretti, coi
test rossi sul codice di prima:

* la scheda «Legami» non si rileggeva quando il drawer rileggeva la fattura: ora passa dal BB `useLetturaDocumento`;
* nella scelta del contatore l'errore di lettura restava a video alla riapertura e nascondeva il menu;
* nella procedura di recupero, chiusa e riaperta mentre rileggeva dopo un rifiuto, l'avviso «è stata riletta» passava
  all'apertura nuova.

> ↪ **Resta nel [documento vivo](../../work-in-progress/brief-db-fattura-numerata-non-inviata.md), §13.2**: la richiesta dell'indice su `vendite.recuperi_numeri_fatture (fattura_id)`.

**E. Una domanda, non un lavoro**

| # | Che cosa | File |
| --- | --- | --- |
| K-19 | Dopo la spezzatura delle righe coperte in parte dal plafond, nessuno ricalcola riepiloghi IVA, totali e rate: si rifanno solo nello step EMESSA, che gira prima. La numerazione non ricalcola: verifica che i totali tornino. È voluto, cioè la spezzatura non cambia mai i totali per aliquota e le rate, o manca un ricalcolo? Il lotto rigenerato dopo un recupero ripassa da lì. Se manca, è una richiesta che torna al DB tutta insieme. **✅ Risposta (2026-12-25): mancava, risolto nel backend, §13.9** | `backend/apps/vendite/services/plafond_fattura_service.py:355-421` |

Fuori da questo elenco, perché è il secondo giro: la rigenerazione delle righe sul posto della strada A (S-7).

### 13.3 Il contratto del gesto

`vendite.fn_recupera_numeri_fatture(registro, anno del contatore, serie, numero di partenza, motivo, fatture
attese)`, eseguibile dall'applicazione, una transazione. L'anno è quello del contatore: `0` per un registro a
numerazione continua. Restituisce una riga: `recupero_id`, `numero_da`, `lotti_ids`, `fatture_ids`, `contatori`
(la forma della domanda, prima e dopo), `avvisi`.

| Rifiuto | Vuol dire |
| --- | --- |
| `E_PERMESSO_NEGATO` | manca l'azione `recupera_numeri_fatture` |
| `E_VENDITE_CHIAMATA_NON_VALIDA` | un argomento obbligatorio è nullo, o l'elenco delle fatture attese è vuoto |
| `E_RECUPERO_MOTIVO_OBBLIGATORIO` | il motivo è vuoto |
| `E_RECUPERO_CONTATORE_NON_TROVATO` | il contatore non esiste, o il registro è fuori dal perimetro di chi chiama |
| `E_RECUPERO_REGISTRO_NON_DI_FATTURE` | il registro non numera fatture (lo solleva la domanda, che il verbo richiama) |
| `E_RECUPERO_INSIEME_CAMBIATO` | sotto i lucchetti l'insieme non è l'elenco atteso: si rilegge la domanda e si conferma di nuovo |
| `E_RECUPERO_SEQUENZA_NON_INTERA` | chi chiama non vede tutte le fatture della coda |
| il primo motivo della domanda | non è liberabile: lo stesso codice e la stessa frase che la domanda dà in `motivi` |

⛔ L'applicazione non decide che cosa è liberabile, non filtra i lotti e non tiene un elenco suo dei motivi: mostra
ciò che la domanda risponde, e manda al verbo l'elenco che l'operatore ha visto.

### 13.4 Guide verificate (`scripts/guide_coinvolte.py --oggetti`, 2026-12-24)

Sugli oggetti che la richiesta nomina: il verbo, le due funzioni della domanda, `vendite.fn_fatture_legami`,
`vendite.fatture_sdi`, `config.stati_sdi`, `vendite.fn_prepare_sdi_payload`, `vendite.recuperi_numeri`,
`script.fn_check_invia_email_documento`, `config.fn_email_bozza_da_documento`.

| Guida | Esito |
| --- | --- |
| [fatturazione](../../../guide/fatturazione.md), «Recuperare i numeri di fatture non inviate» e «I tentativi di invio allo SDI» | coerente: descrive la domanda, il gesto, l'elenco atteso, le tre regole sui tentativi. È il testo a cui la richiesta rimanda |
| [documenti-e-stampe](../../../guide/documenti-e-stampe.md) §6.1, [gestione-mail](../../../guide/gestione-mail.md) | coerenti: i due motivi e le tre porte (aggiornate col passo 4) |
| [audit-e-tracciabilita](../../../guide/audit-e-tracciabilita.md), [automazione-db](../../../guide/automazione-db.md) | coerenti: nominano la traccia |
| nome senza guida: `vendite.fn_prepare_sdi_payload` | è la guida dello SDI che manca (T-4, §5.1) |

La doc applicativa del backend e del frontend non è stata aperta: la aggiorna il team col suo giro.

### 13.5 Un punto per Tid

✅ **Accolta da Tid il 2026-12-24, come da proposta, con lo sviluppo DB subito.** Le colonne le ha scelte la
sessione DB: che cosa è scritto è nel §13.6.

* **D-P5-1 — La traccia dei recuperi non ha un lettore nell'applicazione.** `vendite.recuperi_numeri` e
  `vendite.recuperi_numeri_fatture` sono in sola lettura per l'applicazione, sotto RLS, e nessuna schermata le
  mostra: chi ha fatto un recupero lo ritrova solo nel giornale del lotto (`LOTTO_NUMERI_RECUPERATI`), che scade
  con la pulizia a 750 giorni. La traccia è nata senza scadenza proprio per questo (C-3).
  * **Proposta**: una lista di sola lettura dei recuperi, nello stesso giro della schermata (K-14). La definizione
    della lista è un seed (`80_data/sql/ui/lista_definizione.csv` e i suoi fratelli): è lavoro DB, e lo fa la
    sessione DB quando il team dice quali colonne vuole.
  * **Alternativa**: resta fuori, e la traccia si legge dal database. Se Tid la scarta, il punto si cancella.

### 13.6 La lista dei recuperi fatti: che cosa è scritto (2026-12-24)

Scritto e provato sullo scratch (`zeroerp_ruoli`, da proprietario, in `ROLLBACK`). **Non applicato, non
committato.**

| File | Che cosa |
| --- | --- |
| `20_code/vendite/20261224-46-create-vw-recuperi-numeri` | `vendite.vw_recuperi_numeri`, `security_invoker`, sola lettura per l'applicazione: una riga per atto |
| `80_data/sql/ui/lista_definizione.csv` | la lista `vendite.recuperi_numeri`, id 129: schema `vendite`, vista `vw_recuperi_numeri`, col perimetro dell'azienda, senza bollino multi-emittente, misura `PAGINA` |
| `80_data/sql/ui/lista_colonna.csv` | quindici colonne, id 1299 … 1313 |
| `80_data/sql/ui/lista_preset.csv`, `lista_preset_colonna.csv` | il preset di sistema `recuperi_numeri_default` (id 129), ordinato per `data_recupero` dal più recente, con dodici colonne visibili e tre a scelta |
| `db/pgtap/vendite/test-recuperi-numeri-traccia-v1.sql` | da 16 a 20 casi |
| `docs/it/dbzero/vendite/manual/vw_recuperi_numeri.md` | pagina nuova |
| `docs/it/guide/fatturazione.md` | «Che cosa resta scritto»: i recuperi fatti si leggono in un elenco; la vista nel «Vedi anche» |

**Le colonne** (codice della colonna → campo della vista). Visibili nel preset: `recupero` → `recupero_id`
(identificatore), `data_recupero`, `registro` → `registro_codice`, `contatore_anno`, `serie`, `numero_da`,
`numero_a`, `fatture_liberate`, `lotti_riaperti`, `motivo`, `utente`, `emittente_fiscale` →
`emittente_ragione_sociale`. A scelta dell'operatore: `avvisi_accettati`, `plafond_movimenti_cancellati`,
`registro_descrizione`. La chiave di traduzione di ognuna è `vendite.recuperi_numeri.col_<codice>`.

**Le scelte fatte scrivendo**

* **La coda è del contatore chiesto, i conti sono dell'insieme.** `numero_a` è l'ultimo numero liberato sul
  contatore dell'atto; `fatture_liberate` e `lotti_riaperti` contano tutte le righe di
  `vendite.recuperi_numeri_fatture`, anche quelle su altri contatori. Un recupero libera lotti interi, e un lotto
  numera su più registri (P-1).
* **Chi ha fatto il recupero viene da `auth_user_id`, non da `user_insert`**, che è il proprietario: la traccia la
  scrive un verbo `SECURITY DEFINER`. Il nome utente viene da `script.fn_credenziali()`, la sola strada con cui una
  vista legge le credenziali, in `LEFT JOIN`: un atto resta nell'elenco anche se la credenziale non si legge.
* **Le tre fotografie jsonb non si espongono**: di avvisi e movimenti di plafond la vista dà il numero. I contatori
  prima e dopo restano nella tabella.
* **Il bollino multi-emittente nasce spento**, come vuole la guida delle liste (§11.6): la colonna dell'azienda
  c'è già, e il bollino si accende quando la lista è a video su dati veri.
* **Nessuna colonna delle azioni**: la lista è di sola lettura e oggi non ha un gesto di riga.
* **Registro e azienda sono in `JOIN`**, come nelle altre liste: chi vede l'atto vede il registro e l'azienda dello
  stesso perimetro. Se non li vedesse, la riga non uscirebbe: si sbaglia dal lato chiuso.

**La prova** (`scripts/prova_changeset.py`, col seed dei quattro CSV simulato da uno YAML nello scratchpad, generato
dai CSV dopo l'ultima modifica):

* l'estratto passa per intero e il catalogo torna identico;
* `vendite/test-recuperi-numeri-traccia-v1`: senza il lotto si interrompe al caso 14, col lotto **20 su 20**. I casi
  nuovi: 17 la forma della vista e la postura dell'applicazione; 18 una riga per atto, con una seconda fattura su un
  altro contatore e un altro lotto (entra nei conti, non nella coda); 19 la RLS attraverso la vista, per le tre
  vesti; 20 il seed della lista (legge la vista, ogni colonna attiva ha il suo campo nella vista, l'azienda è
  esposta, il preset ha colonne visibili);
* invariati senza e con il lotto: `ui/test-liste-preset-default-v1`, `ui/test-lista-definizione-multi-emittente-v1`,
  `ui/test-ui-legami-preset-v1`, `ui/test-lista-colonna-testi-non-vuoti-v1`,
  `ui/test-fn-lista-colonne-ricerca-full-v1`, `ui/test-lista-colonna-vuoto-ordinato-come-massimo-v1`,
  `ui/test-seed-primo-impianto-ui-installazione-v1`, `dbops/test-viste-app-solo-select-v1`,
  `dbops/test-comment-al-presente-v1`. I rossi che alcuni hanno già senza il lotto sono casi di perimetro, rossi da
  proprietario;
* gli id: 129 e 1299 … 1313 sono il massimo più uno nei CSV, su dbdev e sullo scratch (letto il 2026-12-24).

`pre-commit` sui file del giro: verde, tranne `check-i18n-keys`, rosso per 19 chiavi che sono del team BE/FE: le
quattro del blocco A e le quindici delle colonne (K-20). Il guard le legge dal CSV, quindi è rosso da ora.

**⚠️ Che cosa la prova non ha visto**

* **Il caricatore dei CSV**: il seed è entrato con `INSERT` generati dai CSV. I campi per riga sono contati con
  `csv.reader` dopo l'ultima scrittura (nessuna riga storta).
* **Le sequenze**: nella simulazione le ho riallineate a mano, come fa la rete di `90_end` dopo i seed con id
  esplicito. Senza, `ui/test-ui-legami-preset-v1` cade su una chiave duplicata.
* **Il ruolo**: il pgTAP della traccia ha il runner proprietario, e il perimetro si esercita col `FORCE` sulle due
  tabelle della traccia. Registro, azienda e credenziali la vista li legge lì da proprietario: che un operatore li
  veda come applicazione lo dice la lista a video, e non un test.
* **`gen_seed_lista.py --verifica`** confronta la lista con la vista sul database: si lancia dopo l'apply.

**Guide verificate** (`scripts/guide_coinvolte.py` sugli oggetti del giro): [fatturazione](../../../guide/fatturazione.md)
era indietro, aggiornata; [configurazione-liste](../../../guide/configurazione-liste.md) coerente (una lista nuova
nasce dal seed, col perimetro e senza bollino); [audit-e-tracciabilita](../../../guide/audit-e-tracciabilita.md) e
[automazione-db](../../../guide/automazione-db.md) coerenti, nominano la traccia e non il modo di leggerla.

**Esito della verifica critica (2026-12-24, `/verifica-db` in una sessione nuova).** Nessun difetto. Riletti la
vista, i quattro CSV e i casi 17 … 20. Rifatto: i campi per riga dei quattro CSV (nessuna riga storta, nessun id
doppio, solo `LF`); gli id 129 e 1299 … 1313 contro i massimi di dbdev e dello scratch (128 e 1298); la prova del
changeSet in coda al lotto di Q-S-2 col seed simulato rigenerato dai CSV, 20 su 20, e senza rossi nuovi
`ui/test-liste-preset-default-v1`, `ui/test-lista-colonna-testi-non-vuoti-v1`, `dbops/test-viste-app-solo-select-v1`,
`dbops/test-comment-al-presente-v1`. I `JOIN` su registro e azienda non possono nascondere un atto: sul catalogo
`vendite.registri_fatturazione`, `anagrafiche.soggetti_ruoli` e `anagrafiche.soggetti` non hanno la row security
(letto su dbdev), e `script.fn_credenziali()` è `INVOKER` con l'`EXECUTE` all'applicazione. Le fotografie `avvisi` e
`plafond_movimenti` sono `NOT NULL` con un `CHECK` che le vuole elenchi: `jsonb_array_length` non può sollevare.
Aggiunto il rimando inverso sulla pagina `manual/` di `script.fn_credenziali`, che elenca le viste che la leggono.

**Esito dell'apply (2026-12-25).** Tid ha applicato `20261224-46` coi quattro CSV `ui/lista_*`, lanciato i pgTAP
dal runner (verdi) e rigenerato la doc auto-generata, dopo la `/verifica-db` del 2026-12-24. Su dbdev il changeSet
è nel registro di Liquibase come `EXECUTED` (letto il 2026-12-25): il caricatore dei CSV, che la prova non aveva
visto, ha caricato le righe.

`scripts/gen_seed_lista.py --verifica vendite.recuperi_numeri`, lanciato dalla sessione DB su dbdev il 2026-12-25:
quindici colonne attive, quindici campi letti dalla vista, tutti esposti; la vista ne espone altri tre che la lista
non mostra (`auth_user_id`, `emittente_soggetto_ruolo_id`, `registro_id`).

Al primo lancio il comando segnalava tre colonne «configurate ma non nella vista», `recupero`, `registro` ed
`emittente_fiscale`: confrontava il **codice** della colonna col nome nella vista, e quelle tre hanno un codice
diverso dal campo che leggono. Il seed era giusto, il comando no: corretto lo stesso giorno, col via di Tid, ora
confronta il `campo_sorgente` delle colonne attive che leggono dalla vista (un'azione, una colonna calcolata e una
colonna `LINEAGE` restano fuori dal confronto, contate a parte). Rilanciato sulle 39 liste attive con una vista su
dbdev: nessuna segnalazione.

`--verifica-ordinamento vendite.recuperi_numeri` diceva «non mappata» finché il repository del backend non esisteva:
la riga in `WHITELIST_BE` è nata con K-20, e ora il comando dà la whitelist allineata nelle tre direzioni (15 colonne,
13 ordinabili).

**✅ Esito di K-20 (team BE/FE, 2026-12-25, committato).** La lista è a video e si esporta.

| Pezzo | Dove |
| --- | --- |
| Rotte | `GET /api/v1/vendite/registri/recuperi-numeri/` e `…/export/`, in `urls_registri.py`: `ApiRecuperiNumeriList` e `ApiRecuperiNumeriExport` (`views_recupero_numeri.py`), tutte e due con `lista_codice = vendite.recuperi_numeri` |
| Lettura | `RecuperoNumeriRepository.list_recuperi` (`recupero_numeri_repository.py`): `RECUPERI_ORDER_COLS`, `RICERCA_RECUPERI`, scope sull'emittente, ordine di partenza `data_recupero` discendente poi `recupero_id`. Il service la passa com'è |
| Schermata | Tab «Recuperi di numeri» di Tool fatturazione: `RecuperiNumeriTab.vue`, store `stores/recuperiNumeri.js` (`createListaStore` per scheda), client `api/recuperiNumeri.js`. Ricerca, ordinamento, personalizzazione delle colonne, export |
| Presìdi | `_RICERCHE` (`test_ricerca_full_seed`), la whitelist in `test_liste_configurabili_seed` e in `scripts/gen_seed_lista.py` |
| Test | `test_recupero_numeri_api.py` (sei casi nuovi), `test_recupero_numeri_db.py` (due: la riga dopo un recupero vero, ogni ordinamento nei due versi e la ricerca colonna per colonna; il rifiuto senza utente), `stores/recuperiNumeri.spec.js` |
| Doc | [api_registri_numerazione](../../../backend/vendite/manual/api_registri_numerazione.md), «La lista dei recuperi fatti»; guida della fatturazione, «Che cosa resta scritto» |

Scostamenti dalla richiesta, e scelte:

- **Le rotte stanno sotto `registri/`**, accanto a quelle del gesto, e non in un ramo nuovo: view, service e
  repository sono quelli del recupero.
- **Il tab è in Tool fatturazione**, come la richiesta lo pensava, e ha anche il gesto (Tid, 2026-12-25: risposta
  alla domanda 1 di §13.2 B). Il pulsante «Recupera numeri» apre `RecuperoNumeriSceltaDialog.vue`: registro, poi
  contatore, poi la procedura di sempre (`RecuperoNumeriDialog`). Dalla riga del contatore resta com'era.
  `vendite -> amministrazione` non è un arco ammesso: il gesto arriva dal punto di estensione
  `RECUPERI_NUMERI_AZIONI`, iscritto in `amministrazione/iscrizioni.js`.
- ⚠️ **L'elenco dei registri filtra per famiglia `FATTURA`** (`listRegistriRecuperabili`). Restringe la scelta e non
  decide: a rifiutare resta il DB. Col predicato di §13.7 A il filtro si legge da lì.
- **Nessun filtro oltre la ricerca**: la colonna `filtrabile` del seed non è letta dalle liste, e la richiesta non
  ne chiede.
- **Una colonna d'ordinamento fuori whitelist dà l'ordine di partenza**, non un 400 (`sql_order_clause`).
- **Nessun guard sul canale di sistema nel repository**: la vista passa dalla RLS di chi chiama e lo scope
  applicativo si aggiunge sempre; senza utente la lettura rifiuta (`E_SCOPE_SENZA_UTENTE`, provato).
- **Nessuna azione di riga**: il dettaglio delle fatture liberate non è stato chiesto al DB.

Guide (`scripts/guide_coinvolte.py --oggetti vendite.vw_recuperi_numeri vendite.recuperi_numeri`):
[fatturazione](../../../guide/fatturazione.md) era **indietro** (non diceva dove si legge l'elenco) ed è aggiornata
nello stesso giro; [audit-e-tracciabilita](../../../guide/audit-e-tracciabilita.md) e
[automazione-db](../../../guide/automazione-db.md) sono coerenti: nominano la traccia, non la schermata.

Verdi: i test del blocco coi test sul DB vero accesi, `check_mypy_baseline.py` (0 rilievi), lint e guard del
frontend, `check_i18n_keys`. Non fatto: la suite intera e la prova della schermata nel browser.

> ↪ **Resta nel [documento vivo](../../work-in-progress/brief-db-fattura-numerata-non-inviata.md), §13.7 e §13.8**: le richieste alla sessione DB (il registro recuperabile, gli utenti di prova, l'annullo del lotto).

### 13.9 Il ricalcolo dopo il consumo del plafond (K-19): risolto nel backend (2026-12-25)

**Mancava un ricalcolo, provato sul DB vero.** Fattura `EMESSA` da 1000 sotto un titolo con 400 di capienza: dopo il
consumo le righe dicevano 400 al titolo e 600 al 22%, il riepilogo ancora 1000 a zero. `fn_assign_numero_fattura` le
dava il numero con imposta **0,00** invece di **132,00**. Lo stesso con la capienza finita prima: 0,00 invece di 220,00.

*Perché.* Riepilogo, totali e rate nascono nello step EMESSA, quando la riga ha ancora l'IVA del titolo. Il consumo gira
nello step DEFINITIVA e porta all'ordinaria ciò che il plafond non copre. La numerazione confronta riepilogo, testata e
rate **fra loro**, mai con le righe; dopo, il ricalcolo è vietato (`congela_fiscale`).

**✅ Il rimedio (team BE/FE, 2026-12-25, committato).** Il ricalcolo sta nel consumo, non in due task in più nella pipeline:
`PlafondFatturaService.consuma_lotto` chiama `vendite.fn_ricalcola_fattura` e poi `vendite.fn_genera_scadenze_fattura`
sulle fatture in cui una riga ha cambiato codice IVA.

* **Nella stessa transazione del consumo**: se il ricalcolo è rifiutato (per esempio `E_SCADENZE_RATE_IMPEGNATE`) non
  resta né plafond consumato né riga spezzata. Con task separati resterebbero righe nuove e totali vecchi.
* **Solo sulle fatture cambiate**: le altre tengono le loro rate, con gli stessi id.
* Nessuna migrazione e nessuna modifica al seed: ⛔ i due task **non** vanno aggiunti allo step DEFINITIVA.

*Prove.* `vendite/tests/db/test_plafond_ricalcolo_db.py`, cinque casi sul DB vero in transazione annullata: copertura
parziale, capienza finita, copertura piena, numerazione dopo il ricalcolo, rifiuto che annulla il consumo. Rossi i tre
casi del difetto prima della modifica, tutti verdi dopo. Con i test unitari del servizio e il blocco della pipeline: 240
verdi. Verde anche lo smoke `smoke-consuma-plafond-lotto.py`. Non provati sul DB vero: un kit, un lotto con fondi e
arrotondamenti, una rata davvero impegnata, un giro di pipeline intero.

> ↪ **Resta nel [documento vivo](../../work-in-progress/brief-db-fattura-numerata-non-inviata.md), §13.9**: il controllo da aggiungere alla numerazione, col suo pgTAP e col fatto datato sulle tre fatture a zero.

### Le voci del piano (§5) e del §5.1 chiuse col passo 5

Nel documento vivo erano sotto «La procedura di recupero» e in testa al §5.1.

  * [x] passo 5, la richiesta al team BE/FE, scritta il 2026-12-24 (§13): la mail dopo lo SDI, la lista della procedura, il rifiuto dell'invio
    SDI su una fattura senza numero, il pannello dei legami, lo stato «in invio» scritto e confermato prima della
    chiamata allo SDI (S-6). I pezzi già scritti, da riunire: K-3 col suo contratto (§7), il contratto della
    domanda (§9), K-9 (§11), ciò che nasce dal passo 4 (§12.6, §12.7), la domanda sul ricalcolo dopo la
    spezzatura delle righe (§5.1)
  * [x] D-P5-1 accolta, la lista dei recuperi fatti: `20261224-46` e il seed della lista, scritti e provati sullo
    scratch il 2026-12-24 (§13.6)
  * [x] verifica (2026-12-24) e apply della lista dei recuperi (Tid, 2026-12-25)

**Portato nel passo 5** (2026-12-24: K-19 e blocco A del §13.2)

* **Il ricalcolo dopo la spezzatura delle righe** (archivio §4.3, S-2). Il consumo di plafond cambia `iva_id` e
  quantità delle righe con una `UPDATE` diretta, e dopo non ricalcola nessuno riepiloghi IVA, totali e rate: si
  rifanno solo nello step EMESSA. È un fatto del consumo, non di questo brief, e va al team BE/FE come domanda,
  perché il lotto rigenerato dopo un recupero ci ripassa. Non è ancora entrato in nessuna richiesta.
* **Lo stato delle richieste già fatte**, letto il 2026-12-24 su `dev/db-tid` in sola lettura. Fatte: K-1, K-2,
  K-4 … K-8 (le chiavi `recupero_reason` e `recupero_avviso` sono nei locales, `E_RECUPERO_TRACCIA_IMMUTABILE` è
  nel file generato degli errori). Aperte: K-3 (§7), K-9a e K-9b (§11), le chiavi e i codici del passo 4 (§12).
