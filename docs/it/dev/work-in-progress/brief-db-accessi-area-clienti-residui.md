# Brief DB — Gli accessi e l'area clienti: i residui dopo la chiusura

## ⏭️ Chi riparte — aggiornato al 2026-12-12

**Riparte: la sessione DB, col via e il range di Tid (riga 3).** **Aperto, non iniziato** dal 2026-12-12: il brief
madre [brief-db-accessi-area-clienti](../work-done/2026/brief-db-accessi-area-clienti.md) è chiuso e archiviato lo
stesso giorno, con la suite pgTAP intera verde. Non ha sviluppo e non ha un range di changeSet. Le decisioni del §2
sono prese (Tid, 2026-12-12).

⚠️ Fino al 2026-12-12 qui c'era «Riparte: nessuno finché il brief madre non è chiuso. È una bozza, …»: il brief madre
è chiuso.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ~~sessione DB~~ | ~~La bozza si rilegge alla chiusura del brief madre~~ ✅ 2026-12-12, riletta alla chiusura: nessun residuo DB nuovo. L'occhio sulle pagine dell'iscrizione è passato al copione `collaudo-in-app-accessi-clienti-invito-e-porta` §5-bis, e il link «Iscriviti» dal login della porta è lavoro FE, fatto lo stesso giorno | — | — |
| 2 | ~~Tid~~ | ~~D-RS-1 … D-RS-3~~ ✅ decise da Tid il 2026-12-12, come proposto | §2 | — |
| 3 | sessione DB | R-RS-1 … R-RS-4 lato DB: i builder del soggetto estero e il test 8, il quarto parametro di `fn_pgtap_crea_cliente` e il caso di «Altri accessi», la categoria per insieme in `vw_accessi_sistema`, il bersaglio di `E_SOGGETTO_NO_CONTATTI`. Con la richiesta al team BE/FE (la lista degli operatori, il gesto del bersaglio) | §1, §2 | via di Tid e range |
| 4 | Tid | Apply, pgTAP, commit | — | 3 |
| 4-bis | team BE/FE | La lista degli operatori con la categoria per insieme (D-RS-2), il gesto del bersaglio di `E_SOGGETTO_NO_CONTATTI` (D-RS-3) | §2 | 4 |
| 5 | sessione DB | Archiviazione in `work-done/` | — | 4, 4-bis |

**Decise da Tid il 2026-12-12:** D-RS-1 … D-RS-3, come proposto (§2).
**Decisioni aperte di Tid:** nessuna.
**Da committare:** questo brief, nato in bozza il 2026-12-12 e aperto lo stesso giorno, alla chiusura del brief madre.

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-12. **A chi:** Tid e team DB.
> **Origine:** i residui dichiarati in [brief-db-accessi-area-clienti](../work-done/2026/brief-db-accessi-area-clienti.md) e nel suo
> archivio [brief-db-accessi-area-clienti-storia](../work-done/2026/brief-db-accessi-area-clienti-storia.md), censiti
> il 2026-12-12. Le voci rimandano al paragrafo di origine del brief madre: alla sua archiviazione i rimandi
> passano a `work-done/2026/`.
> **Brief vicini verificati:** [analisi-modello-area-clienti](analisi-modello-area-clienti.md): tiene D-M6 (il negozio)
> e la riscrittura della guida multi-face. Queste voci restano lì e qui hanno solo un rimando (§3).
> [sviluppo-multi-face-da-completare](sviluppo-multi-face-da-completare.md): il §3.6 è chiuso (l'azienda del cliente
> iscritto da sé, Tid 2026-11-28), e nessuna delle voci qui sotto ci entra.
> [clienti-temi-aperti](clienti-temi-aperti.md): non nomina accessi, builder o le liste dell'area Accessi.
> Nessun altro brief aperto nomina gli oggetti di questo.
> **Guide verificate** (`scripts/guide_coinvolte.py --oggetti`, 7 oggetti, 2026-12-12):
>
> | Guida | Esito |
> | --- | --- |
> | [pgtap-come-si-scrive-un-test](../../guide/pgtap-come-si-scrive-un-test.md) | **coerente**: la tabella dei builder non promette un soggetto estero. Se R-RS-1 aggiunge il parametro, la riga del builder si aggiorna nel giro |
> | [risorse-umane-e-accessi](../../guide/risorse-umane-e-accessi.md) | **coerente**: descrive le tre liste e la regola della categoria, non il costo per riga (D-RS-2) |
>
> Nessun orfano.

---

## 1. I residui

| # | Residuo | Da dove viene | Chi | Proposta |
| --- | --- | --- | --- | --- |
| R-RS-1 | **I builder non costruiscono un soggetto estero.** `dbops.fn_pgtap_crea_soggetto_pg` fuori dall'Italia si ferma sulla forma giuridica, e `dbops.fn_pgtap_crea_soggetto_pf` non ha un privato per gli altri stati (provati il 2026-12-08: AT, DE, FR, SM). Il modello ammette un conto padre e un conto figlio su due soggetti diversi solo se il soggetto ha lo stesso identificativo fiscale in due stati (`anagrafiche.trgfn_billing_account_guard_normalize`). Per questo il caso padre/figlio con due soggetti non è provato: `vendite/test-vw-dash-competenza-gruppi-soggetto-da-verificare-v1`, test 8, passa dal ramo del padre sullo stesso soggetto, ed è dichiarato in testa al file | brief madre §5.15.16, «Il nucleo INVOKER, la costruzione» e «L'analisi critica di ciò che resta» | sessione DB | I builder si estendono: lo stato è un parametro facoltativo, e la forma giuridica e i dati obbligatori dipendono dallo stato. Non si ricopiano nel test (regola del 2). Poi il test 8 con due soggetti |
| R-RS-2 | **I clienti della veste per azienda in «Altri accessi» non sono coperti da un pgTAP.** Servono le righe di `anagrafiche.clienti` di un cliente su due aziende, e `dbops.fn_pgtap_crea_cliente` non ha il parametro del ruolo cliente che esiste già, quello che `-05` ha dato a `fn_pgtap_crea_cliente_ba` | archivio §5.13, «Il G6», «Non coperti dal G6» | sessione DB | D-RS-1 |
| R-RS-3 | **`anagrafiche.vw_accessi_sistema` e la lista degli operatori del BE chiamano `script.fn_categoria_accesso` una riga alla volta.** Le risposte sono giuste. Il building block per insieme, `script.fn_categorie_accesso`, esiste dal 2026-12-11 | brief madre §5.15.16, F, «R-P26-2, la costruzione», «Resta fuori, dichiarato» | sessione DB, poi team BE/FE | D-RS-2 |
| R-RS-4 | **`E_SOGGETTO_NO_CONTATTI` ed `E_FORNITORE_NON_ATTIVO` senza bersaglio.** Dalla riga `SOGGETTO` di `config.tipi_entita` (R-F-3) potrebbero averne uno. Il bersaglio si accende codice per codice (T-5b), e la riga da sola non ne accende nessuno | brief madre §5.15.16, R-F-3, «Fuori perimetro, residuo» | sessione DB, poi team BE/FE | D-RS-3 |

## 2. Le decisioni di Tid

| # | Domanda | Proposta |
| --- | --- | --- |
| D-RS-1 | R-RS-2: si copre «Altri accessi» per i clienti su due aziende? | ✅ **Tid, 2026-12-12: come proposto.** **Sì.** Si estende `dbops.fn_pgtap_crea_cliente` con un quarto parametro, nella stessa forma del `-05` (un changeSet, un progressivo), e il caso va in `rls/test-rls-vesti-scope-emittente-v1`. La regola del perimetro per azienda vale anche per la lista: oggi la provano solo le vesti |
| D-RS-2 | R-RS-3: è un debito o una scelta? | ✅ **Tid, 2026-12-12: come proposto.** **Un debito, con la cura di R-P26-2.** La regola ha già una sede sola (`fn_categoria_accesso` legge `fn_categorie_accesso`), quindi non diverge. Resta il costo: una funzione chiamata per ogni credenziale letta, che è il caso di `linee-guida-sql` §13.2. Nessuna delle due liste è piccola per modello: gli operatori crescono con l'azienda. Lato DB, `vw_accessi_sistema` legge la categoria per insieme, come `vw_accessi_altri`. Lato BE, la richiesta è la stessa per la lista degli operatori |
| D-RS-3 | R-RS-4: i due codici prendono il bersaglio `SOGGETTO`? | ✅ **Tid, 2026-12-12: come proposto.** Il criterio è chi li vede a video: il bersaglio serve se l'operatore, dal rifiuto, deve aprire il soggetto per correggerlo. `E_SOGGETTO_NO_CONTATTI` sì (si correggono i contatti del soggetto). `E_FORNITORE_NON_ATTIVO` no: si corregge il fornitore, non il soggetto |

## 3. Che cosa non sta qui, e dove sta

- **D-M6** (il negozio: chi lo vede, a che cosa si lega la ricevuta): [analisi-modello-area-clienti](analisi-modello-area-clienti.md)
  §7, aspetta il cantiere del negozio.
- **La guida multi-face riscritta sul modello nuovo**: [analisi-modello-area-clienti](analisi-modello-area-clienti.md), riga 4
  della tabella in testa (team BE/FE e doc).
- **I collaudi a video**: [collaudo-in-app-accessi-clienti-invito-e-porta](collaudo-in-app-accessi-clienti-invito-e-porta.md)
  e [collaudo-in-app-accessi-sessioni-per-veste](collaudo-in-app-accessi-sessioni-per-veste.md). Il secondo va
  riallineato sulla veste `CLIENTE` prima di eseguirlo (`PROJECT_CONTEXT`). Sono documenti a sé.
