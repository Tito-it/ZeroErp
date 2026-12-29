# Brief DB + BE/FE — I tipi di listino di un'utility si configurano dall'interfaccia

> **Aperto il** 2026-12-29 · **Ultima revisione:** 2026-12-29
> **Chi scrive:** sessione DB (`dev/db-tid`), su richiesta di Tid. **A chi:** Tid, team DB, team BE/FE.
> **Origine:** trovato scrivendo la guida [tipo-di-business-utility](../../guide/tipo-di-business-utility.md).

## ⏭️ Chi riparte — aggiornato al 2026-12-29

**Riparte: Tid, che rilegge il brief e dà il via al giro DB. Le decisioni sono prese. Aperto, non iniziato.**

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 0 | ✅ Tid | Q-1, Q-2 e Q-3, come proposte (2026-12-29) | §4 | — |
| 1 | Tid | La rilettura e il via | — | — |
| 2 | sessione DB | Il giro DB | §5 | 1 |
| 3 | Tid | Apply, `ci_apply`, pgTAP, doc auto-generata, commit | — | 2 |
| 4 | team BE/FE | La pagina della matrice | §6 | 3 |
| 5 | Tid | Il collaudo a video | §7 | 4 |
| 6 | chi chiude | Le guide del §8, poi il brief in `work-done/` | §8 | 5 |

**Decisioni aperte di Tid:** nessuna; manca il via. **Da committare:** niente.

---

## 1. Il difetto

Un'utility nuova (per esempio «Mobilificio») si aggiunge dal pannello di configurazione, e i ruoli ammessi si danno dalla
pagina Matrici. Ma **non può avere un listino**:

1. quali tipi di listino ammette un'utility lo dice `config.listini_tipologie_utilities`;
2. senza una riga accesa per la coppia, `vendite.trgfn_listini_guard_tipologia_utility` rifiuta il listino con
   `E_LISTINO_TIPOLOGIA_UTILITY`, e la tendina dei tipi di listino resta vuota;
3. **nessuna pagina e nessun endpoint scrivono quella tabella**: le righe arrivano solo dal CSV del programma.

**Classe B**: l'operatore è fermo, e lo sblocca solo chi sviluppa.

## 2. DB o BE/FE? Tutti e due

| Lato | Che cosa manca |
| --- | --- |
| **DB** | La tabella è un seed di **catalogo**: il CSV comanda, e a ogni suo ritocco riscriverebbe ciò che l'azienda ha configurato. In più il CSV porta l'`id`: una riga nata dall'interfaccia potrebbe prendere un numero che il CSV userà domani |
| **BE/FE** | La pagina e i suoi endpoint |

⛔ **Il BE/FE non parte prima del DB**: una pagina su questa tabella, oggi, farebbe configurare dati che un aggiornamento può
riscrivere.

**Il modello da ricopiare c'è:** è la matrice gemella `config.utilities_tipi_ruolo` (quali ruoli ammette un'utility),
passata a seed di primo impianto con D-U-10
([brief-db-utility-gestite-dall-emittente](../work-done/2026/brief-db-utility-gestite-dall-emittente.md) §6).

## 3. La strada scartata: il pannello generico

Aggiungere la tabella a `config.tabelle_gestibili` sembrava bastare: il verbo la saprebbe scrivere, e il form risolve
da solo le chiavi esterne. Ma l'**elenco** del pannello mostra codice, descrizione e stato, e una matrice non ha né
codice né descrizione: si vedrebbero righe senza nome.

## 4. Le decisioni

### Q-1 — La specie del seed ✅ Tid, 2026-12-29

**Primo impianto, per riga**, come la gemella. Il CSV crea le righe e le aggiorna finché nessuno le tocca;
una riga modificata dall'installazione resta com'è.

### Q-2 — Chi scrive, e da dove ✅ Tid, 2026-12-29: B

| Strada | Pro | Contro |
| --- | --- | --- |
| A. Il backend scrive la tabella, come fa per la gemella | Meno lavoro | Il permesso sta solo nel backend |
| **B. Un verbo del DB, col guard del super admin nella prima riga** | È il modello «una scrittura, un verbo»; la tabella si chiude all'applicazione | Un verbo in più |

**B.** Nessuno scrive oggi quella tabella dall'applicazione, quindi chiuderla non toglie niente a nessuno. La
gemella resta com'è: ci passa quando un lavoro la riapre.

### Q-3 — Togliere a un'utility un tipo di listino che sta già usando ✅ Tid, 2026-12-29: A

Si spegne **la coppia**, cioè la riga della matrice: né l'utility, né il tipo di listino. «Mobilificio + Servizi» spento
vuol dire che il mobilificio non fa più listini di servizi. Il mobilificio resta, e «Servizi» resta per le altre utility.

La domanda nasce solo se il mobilificio ha **già** un listino di servizi:

| Strada | Che cosa succede |
| --- | --- |
| **A. Si può spegnere** | Il listino che c'è continua a dare prezzi; non se ne creano altri di quel tipo. La pagina avvisa prima: «c'è 1 listino di questo tipo» |
| B. Si rifiuta | Prima si chiude il listino, poi si spegne la coppia |

**A.** È ciò che il guard fa già: guarda il listino che nasce o cambia tipo, non quelli che ci sono.

## 5. Il giro DB

- [ ] **DB-1.** La riga in `dbops.automazione_seed_primo_impianto`, forma per riga (Q-1).
- [ ] **DB-2.** Il lucchetto di colonna su `utility_id` e `tipologia_id`: una riga sbagliata si spegne e se ne scrive
  un'altra. Serve il suo codice d'errore.
- [ ] **DB-3.** Il CSV senza `id` e un caricamento **ri-ancorato** sulla chiave naturale `(utility_id, tipologia_id)`, già
  `UNIQUE`; quello vecchio (`20260413-04`) smette di caricare. ⚠️ Da verificare scrivendo: la regola «una tabella entra
  in un rilascio precedente al primo ritocco del suo CSV» (linee guida SQL §11.7), e come la gemella l'ha risolta.
- [ ] **DB-4.** Il verbo di scrittura (Q-2) e la tabella in sola lettura per l'applicazione, dal loop dei grant.
- [ ] **DB-5.** Il messaggio di `E_LISTINO_TIPOLOGIA_UTILITY`: oggi il guard gli passa gli **id** («utility 5 / tipologia 1»).
  Passano le descrizioni.
- [ ] **DB-6.** pgTAP, che si costruisce i dati: un'utility nuova senza righe rifiuta il listino; dopo il verbo lo accetta;
  chi non è super admin è respinto; una riga modificata sopravvive al ricaricamento del CSV; le due colonne non si
  spostano; il caso di Q-3.

I numeri dei changeSet si prendono al momento, con `scripts/prossimo_changeset.py`.

## 6. La richiesta al BE/FE

- [ ] **BE-1.** Elenco, creazione e modifica della matrice, riservati al super admin (`AdminAPIView`), sul modello di
  `views_utilities_tipi_ruolo.py`. La scrittura chiama il verbo di DB-4. Nell'elenco, le **descrizioni** di utility e tipo.
- [ ] **BE-2.** Il numero dei listini che usano la coppia, per l'avviso di Q-3.
- [ ] **BE-3.** I codici d'errore nuovi (`genera_error_policies`) e la pagina della doc API.
- [ ] **FE-1.** Una quarta scheda, «Utility/Tipi di listino», in `MatriciListView.vue`, accanto a Utilities/Ruoli, con
  elenco e drawer sul modello di `UtilityTipoRuoloDrawer.vue`. Le etichette in `it.json` e `en.json`.
- [ ] **FE-2.** Nel drawer del listino, quando la tendina dei tipi è vuota, una frase che dice perché e dove si configura.
- [ ] **Da censire:** chi legge la tendina dei tipi di listino e ne tiene una copia in memoria, perché dopo una modifica
  la veda aggiornata.

⚠️ La sessione DB ha letto questi file solo per scrivere la richiesta: la forma la decide il team BE/FE.

## 7. Il collaudo a video

1. Dal pannello, un'utility nuova «Mobilificio», senza contatore.
2. In Matrici, i ruoli emittente e cliente; poi, nella scheda nuova, i tipi Prodotti e Servizi.
3. Sull'azienda, si accende l'utility.
4. Si crea un listino di tipo Prodotti: **deve riuscire**. Nella tendina non c'è «Consumi».
5. Si spegne Prodotti: l'avviso conta un listino; quello esistente resta, uno nuovo è rifiutato (Q-3).

Il collaudo prova l'intera catena di un business nuovo: se si ferma in un altro punto, è un difetto da segnare qui.

## 8. Vicini, guide, garanzie

**Brief vicini verificati (2026-12-29):** [analisi-modello-di-estensione](analisi-modello-di-estensione.md) §4-bis, che
rimanda qui. Decide come un modulo si lega a un'utility e non serve per questo lavoro.
[listini-fornitori](listini-fornitori.md) e [sviluppo-listini-da-flussi](sviluppo-listini-da-flussi.md) parlano di listini, non
di quali tipi ammette un'utility.

**Guide verificate** (`scripts/guide_coinvolte.py`, 2026-12-29):

| Guida | Esito |
| --- | --- |
| tipo-di-business-utility | Coerente oggi: dice che il passo 3 non ha una pagina. **Si aggiorna alla chiusura**, con la voce in «Che cosa oggi non c'è» |
| configurazione-iniziale-e-aggiornamenti | Si aggiorna alla chiusura: il §4 elenca dove vale il primo impianto |
| automazione-db, architettura-permessi-e-autorizzazioni | Coerenti: il lavoro usa i meccanismi che descrivono |
| gestione-listini | Non restituita dallo script. Da rileggere nel giro, perché parla dei tipi di listino |

Si aggiornano anche le pagine `manual/` di `config.listini_tipologie_utilities` e del registro del primo impianto.

**Garanzie ritirate:** una. Oggi le righe della matrice sono uguali su ogni installazione, perché le scrive solo il CSV.
Dopo, un'installazione può averne di sue. Nel giro DB si censiscono i lettori della tabella che danno per scontato il
contenuto del seed; al BE/FE si chiede lo stesso.

---

{% include-markdown "signature-core.md" %}
