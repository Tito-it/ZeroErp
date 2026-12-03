# Brief DB — La chiave verso un catalogo che non esiste, detta prima della FK

## ⏭️ Chi riparte — aggiornato al 2026-12-01

**Riparte: Tid, con le decisioni D-PI-1 … D-PI-3 e il via all'analisi** (aperto, non iniziato). Nasce da V-1 di
[brief-db-tipi-di-garanzia-del-cliente](../work-done/2026/brief-db-tipi-di-garanzia-del-cliente.md) (§3.11), portato
qui perché quel brief potesse chiudersi (Tid, 2026-12-01: «(a) + brief nuovo»). Il guard dei cataloghi del cliente
resta com'è finché questo giro non decide la forma generale.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | D-PI-1 … D-PI-3; il via all'analisi | §3 | — |
| 2 | sessione DB | L'analisi sul catalogo: le FK verso un catalogo, chi parla oggi prima di loro, le copie della regola; guide con esito | §4 | 1 |
| 3 | Tid | Le decisioni dell'analisi; il via al giro e il range | — | 2 |
| 4 | sessione DB | Il giro: il BB, il ritiro delle copie, pgTAP, guide; prova sullo scratch | — | 3 |
| 5 | sessione DB nuova | `/verifica-db` | — | 4 |
| 6 | Tid | Apply, pgTAP col runner, doc rigenerata; commit | — | 5 |
| 7 | team BE/FE | Il campo acceso dove prima arrivava `E_DATABASE`; le traduzioni per nome della FK che diventano inutili | — | 6 |
| 8 | sessione DB | Verifica del ritorno BE/FE; archiviazione | — | 7 |

**Decisioni aperte di Tid:** D-PI-1 … D-PI-3 (§3).
**Da committare:** questo brief.

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-01. **A chi:** Tid, team DB; il team BE/FE al passo 7.
>
> **Brief vicini verificati** (2026-12-01, ricerca su `23503`, `E_PADRE_INESISTENTE`,
> `child_requires_active_parent` in `work-in-progress/`):
> * [brief-db-spegnimento-del-soggetto](../work-done/2026/brief-db-spegnimento-del-soggetto.md): un `23503` al COMMIT, ma della FK del
>   puntatore al contatto predefinito, non di una chiave scritta verso un catalogo. Altro oggetto.
> * [brief-db-titoli-iva-restituzione-plafond](../work-done/2026/brief-db-titoli-iva-restituzione-plafond.md) (§«b»): il titolo
>   **spento** che si ferma solo al COMMIT, perché il require ATTIVO è differito. È il gemello di questo sul momento
>   (`BEFORE` contro differito), per un'altra regola (spento, non inesistente): l'analisi lo legge, e se le due cure
>   sono la stessa forma lo dice a Tid.
> * [migliorie-generali-da-test-valutazione](migliorie-generali-da-test-valutazione.md) (D9): il costo dei trigger
>   generici istanziati una volta per figlia. Un guard per FK ne aggiunge: l'analisi ne tiene conto.
> * `listini-fornitori`, `analisi-ruolo-agente`: nominano il require ATTIVO come pattern, per altri temi.
>
> **Guide verificate** (`scripts/guide_coinvolte.py --oggetti anagrafiche.trgfn_clienti_guard_cataloghi
> dbops.trgfn_child_requires_active_parent dbops.trgfn_child_requires_non_obsolete_parent`, 2026-12-01):
> `generazione-cliente`, `gestione-conti-bancari`, `uso-di-obsoleto`, `automazione-db`, `emittenti-fiscali`,
> `gestione-degli-indirizzi`, `risorse-umane-e-accessi`; nessuna nota di dominio, nessun orfano. Esiti **da dare
> all'analisi**, sul censimento intero delle FK.
>
> **Decisioni da cui parte:** il COMMENT di `20261201-04` (`trgfn_clienti_guard_cataloghi`): «alla seconda tabella si
> estrae il building block» (2026-12-01). Questo brief anticipa quella domanda per tutte le tabelle, non la revoca.

## 0. Il piano da percorrere

- [x] Il brief aperto da V-1 del brief del tipo di garanzia (Tid, 2026-12-01)
- [ ] D-PI-1 … D-PI-3 e il via all'analisi (Tid)
- [ ] L'analisi sul catalogo, guide con esito (§4)
- [ ] Le decisioni dell'analisi; il via al giro e il range (Tid)
- [ ] Il giro scritto e provato sullo scratch
- [ ] `/verifica-db` in una sessione nuova
- [ ] Apply, pgTAP verdi, doc rigenerata, commit (Tid)
- [ ] La richiesta al team BE/FE e il suo ritorno
- [ ] L'archiviazione in `work-done/`

## 1. Il problema, sul modello

Una riga che nomina una chiave verso un catalogo (`termine_pagamento_id`, `stato_cliente_id`, …) che nessuna riga del
catalogo ha viola la FK: `23503`, che il client riceve come `E_DATABASE`, codice tecnico, **senza campo**. La maschera
non può accendere la tendina sbagliata, e chi usa il programma legge un errore di sistema per un dato scritto male.

La regola che lo dice col codice esiste già: `dbops.trgfn_child_requires_active_parent` (e il gemello
`_non_obsolete_parent`) ha il ramo «la chiave non riferisce nessuna riga» → `E_PADRE_INESISTENTE`, `DATO_ERRATO`, col
campo e i valori di contesto `parent_table`, `child_table`, `ref_col`, `ref_val`. Ma il require è **differito**: parla
al COMMIT, dopo la FK, che arriva prima. Su una tabella con la FK dichiarata, quel ramo non scatta mai.

Oggi la regola è detta **prima** della FK solo dove un guard `BEFORE` l'ha scritta a mano:

* `anagrafiche.trgfn_clienti_guard_cataloghi` (2026-12-01): tre blocchi identici per termine, modalità e stato, con gli
  stessi valori di contesto del require. Il quarto (tipo di garanzia) ha un codice suo, perché la chiave è un codice e
  non un id;
* casi noti dalla revisione di `anagrafiche` (in archivio): il tipo d'indirizzo (`E_TIPO_INDIRIZZO_NON_TROVATO`, S49)
  e il tipo di contatto (S46) con un codice proprio; il billing account di DDT e resi
  (`E_BILLING_ACCOUNT_NOT_FOUND`). Sono la stessa domanda con frasi diverse.

Per il modello: **ogni** FK verso un catalogo scritta da una maschera risponde `23503` su ogni altra tabella. Non
dipende da quante volte capita: basta un id sbagliato in una PATCH.

## 2. Che cosa resta com'è

Il guard del cliente non si tocca finché questo giro non decide (V-1 **a**, Tid 2026-12-01). Spento e ritirato restano
ai require (`E_ATTIVO_PADRE_NON_ATTIVO`, `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA`): qui si tratta solo il padre che **non
esiste**.

## 3. Le decisioni per Tid (prima dell'analisi)

* **D-PI-1 — il perimetro.** (a) le FK verso le tabelle di codici e configurazione (`config.*` e i cataloghi degli
  altri schemi), cioè quelle che una persona sceglie da una tendina; (b) ogni FK. Proposta: **(a)**: una FK fra due
  righe di dominio (la riga verso la sua testata) la scrive il programma, non una persona, e un `23503` lì è un
  difetto del chiamante.
* **D-PI-2 — chi monta il guard.** (a) il framework, come per i require ATTIVO (dal registro, alla nascita della FK);
  (b) a mano, tabella per tabella. Proposta: **(a)**: a mano è la copia che questo brief vuole ritirare.
* **D-PI-3 — le frasi proprie.** I casi con un codice suo (tipo d'indirizzo, tipo di contatto, tipo di garanzia,
  billing account): (a) restano, il BB parla solo dove non c'è niente; (b) passano tutti a `E_PADRE_INESISTENTE`.
  Proposta: **decide l'analisi** caso per caso, con la classe e il campo di ognuno; la chiave per codice
  (`garanzia_tipo`) resta comunque col suo, perché il BB lavora sull'id.

## 4. L'analisi (da fare)

Sul catalogo di dbdev, mai dalle righe di oggi:

1. le FK verso un catalogo nel perimetro di D-PI-1 (`pg_constraint`), con la colonna e la tabella;
2. per ognuna, chi parla oggi prima della FK: un guard `BEFORE`, un verbo che controlla, nessuno;
3. le copie della regola (`prosrc` su `NOT EXISTS` verso il padre seguito da un raise), da ritirare nello stesso giro;
4. il costo: un trigger in più per tabella, o un trigger per tabella che legge tutte le sue FK (vedi D9 di
   `migliorie-generali-da-test-valutazione`);
5. l'ordine rispetto ai normalizzatori `BEFORE` che scrivono una FK (il guard viene dopo chi la scrive);
6. le guide dell'intestazione con l'esito; la ricaduta BE/FE (le traduzioni per nome della FK che diventano inutili,
   da censire lato BE).
