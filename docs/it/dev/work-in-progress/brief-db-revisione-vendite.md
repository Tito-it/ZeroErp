# Brief DB — Revisione dello schema `vendite`: la documentazione che manca, quella che dice il falso, il codice che non la mantiene

## ⏭️ Chi riparte — aggiornato al 2027-01-02

**Riparte: Tid**, con l'intervallo dei numeri per il giro 1 (un'altra sessione DB è attiva). Il giro 0 è chiuso e committato
(§4.1, 2027-01-02); del giro 1 il primo blocco è scritto e provato (§4.2). Nel database non è cambiato niente. Le decisioni del §5.1 servono al giro 2.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ sessione DB | Il censimento dei 636 oggetti, in tredici aree, e la rilettura dei difetti più gravi (2027-01-02) | §3, allegato | — |
| 2 | ✅ sessione DB | Giro 0: le pagine `manual/` e le guide (2027-01-02) | §4.1 | 1 |
| 2-bis | ✅ sessione DB | Il commit del giro 0, con le schede rigenerate (2027-01-02) | §4.1 | 2 |
| 2-ter | Tid | L'intervallo dei numeri per il giro 1: circa 55-60 changeSet, si può cominciare con 30 | §4.2 | — |
| 3 | sessione DB | Giro 1: i difetti che non chiedono una decisione, ognuno col pgTAP che costruisce il caso (via di Tid, 2027-01-02) | §4.2 | 2-ter |
| 4 | Tid | Le decisioni che sbloccano gli altri difetti di classe A (sedici; la 5 è presa), con D-NEG-1 e D-NEG-2 | §5.1, §5.3 | 1 |
| 5 | sessione DB | Giro 2: i difetti con decisione, per tema | §4.3 | 3, 4 |
| 6 | Tid | `/verifica-db` in una sessione nuova, apply, pgTAP, rigenerazione della doc | — | 3, 5 |
| 7 | team BE/FE | Le richieste, tutte insieme | §7 | 6 |
| 8 | sessione DB | Giro 3: ritiri, building block, COMMENT al presente e presidio esteso a `vendite` | §4.4 | 6 |
| 9 | Tid, sessione DB | Suite pgTAP intera, debito che resta, archiviazione in `work-done/` | fase 5 | 7, 8 |

**Decisioni aperte di Tid:** sedici del §5.1 (la 5 è decisa), con D-NEG-1 e D-NEG-2 del §5.3; le altre al §5.2, non urgenti.
**Da committare:** niente (2027-01-02). I file del primo blocco del giro 1 non sono nel repository: aspettano i numeri.

> **Chi scrive:** sessione DB (`dev/db-tid`), 2027-01-02. **A chi:** Tid e team DB.
> **Origine:** richiesta di Tid, 2027-01-02: rivedere lo schema `vendite` come è stato fatto per `script`
> ([brief-db-revisione-script](../work-done/2026/brief-db-revisione-script.md)): quali documenti mancano, quali non dicono più il
> vero, e dove la documentazione dice il vero ma le funzioni non fanno ciò che promette.
> **Brief vicini verificati:**
>
> * [brief-db-be-fe-business-pronto](brief-db-be-fe-business-pronto.md): era in lavorazione in un'altra sessione, che l'ha committato il 2027-01-02 coi
>   changeSet `20261230-44 … -56`. Riscrive `trgfn_listini_guard_tipologia_utility`,
>   `fn_get_pipeline_task_policy`, `fn_resolve_lotto_task_execution_mode` e `fn_coppie_fattura_scoperte`. Il censimento ha letto i corpi
>   **prima** di quei changeSet: le voci LO-22 e NU-2, e le quattro pagine di quelle funzioni, si rileggono nel giro 1;
> * [brief-area-clienti-fatture-e-saldi](brief-area-clienti-fatture-e-saldi.md): ha costruito «dichiara inviate». Le pagine che mancano alle sue funzioni
>   sono nel giro 0 di questo brief;
> * [brief-db-acquisti-allineamento-tabelle](brief-db-acquisti-allineamento-tabelle.md) §8-bis: le otto capability di vendita su un building block comune
>   restano là;
> * [brief-negozio-area-clienti](brief-negozio-area-clienti.md), [sviluppo-rettifiche](sviluppo-rettifiche.md) e
>   [brief-db-be-fe-tipi-di-listino-per-utility](brief-db-be-fe-tipi-di-listino-per-utility.md): usano gli stessi oggetti per temi diversi;
> * [registro dei residui](registro-residui-aperti.md): le voci già scritte non sono riproposte come scoperte.
>
> **Guide verificate:** `scripts/guide_coinvolte.py` su tutti i 636 oggetti dà 42 guide e 5 note di dominio. Gli esiti non
> coerenti sono al §3.6; gli altri nell'allegato, sezione 3 di ogni area.

⚠️ Il DDL e il corpo di ogni oggetto si prendono dal catalogo o dalla doc auto-generata, non dagli YAML. Gli id delle scoperte
(`PR-3`, `CO-1`…) e delle domande (`D-PR-4`…) rimandano all'allegato
[brief-db-revisione-vendite-censimento](brief-db-revisione-vendite-censimento.md), dove stanno fatto, citazione e proposta.

## 0. Il piano da percorrere

Si spunta una voce quando è fatta, nello stesso turno, con la data.

* **Fase 1 — Il censimento**
  * [x] Inventario dal catalogo, forma delle pagine, chiamanti di ogni oggetto (2027-01-02)
  * [x] I tredici rapporti per area: 636 oggetti su 636 (2027-01-02)
  * [x] La rilettura sul catalogo dei difetti più gravi (§3.7, 2027-01-02)
* **Fase 2 — Le decisioni**
  * [x] La 5, quantità e prezzi negativi (Tid, 2027-01-02, §5.3)
  * [ ] Le altre sedici del §5.1, con D-NEG-1 e D-NEG-2
* **Fase 3 — I giri DB**
  * [x] Il via ai giri 0 e 1, in quest'ordine (Tid, 2027-01-02)
  * [x] Giro 0, pagine e guide (§4.1, 2027-01-02)
  * [ ] Giro 1, i difetti senza decisione (§4.2)
    * [x] Primo blocco scritto e provato, senza numero: G0-12, OC-1, CO-3 (2027-01-02)
    * [ ] I numeri (Tid), i file nel repository, gli altri blocchi
  * [ ] Giro 2, i difetti con decisione (§4.3)
  * [ ] `/verifica-db`, apply e pgTAP verdi (Tid), doc rigenerata, commit
* **Fase 4 — BE/FE e metadati**
  * [ ] Le richieste al BE/FE (§7)
  * [ ] Giro 3: ritiri, building block, COMMENT, presidio (§4.4)
* **Fase 5 — Chiusura**
  * [ ] Suite pgTAP intera (Tid), debito che resta, archiviazione

## 1. Il perimetro

Lo schema `vendite` contiene, al 2027-01-02, 95 tabelle, 73 viste, 324 funzioni e 144 trigger function: 636 oggetti. Per leggerlo è
diviso in tredici aree; un oggetto sta in una sola area. Pagine mancanti: fra parentesi quelle che servono davvero, perché
l'oggetto è un concetto del dominio; per le altre basta un COMMENT giusto.

| Area | Che cosa | Oggetti | Senza pagina | Pagina falsa | Pagina indietro | Pagina vera | Codice A | Codice B | Codice C | Domande |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| PR | preventivi | 37 | 1 (1) | 7 | 15 | 14 | 4 | 4 | 2 | 5 |
| OC | offerte e contratti | 64 | 11 (6) | 12 | 19 | 22 | 7 | 3 | 1 | 7 |
| LI | listini, prezzi e promo | 58 | 17 (14) | 6 | 10 | 25 | 4 | 4 | 1 | 5 |
| OR | ordini | 32 | 8 (4) | 9 | 6 | 9 | 4 | 2 | 0 | 6 |
| DD | DDT | 53 | 19 (8) | 13 | 5 | 16 | 6 | 1 | 2 | 6 |
| RE | resi | 39 | 7 (3) | 7 | 8 | 17 | 6 | 2 | 3 | 4 |
| CO | commesse e attività fatturabili | 67 | 8 (4) | 7 | 20 | 32 | 5 | 6 | 4 | 6 |
| FA | fatture, IVA, scadenze, SDI | 49 | 6 (4) | 6 | 14 | 23 | 5 | 2 | 2 | 6 |
| FO | fondi fattura, atti, rettifiche | 23 | 2 (0) | 4 | 9 | 8 | 5 | 1 | 3 | 6 |
| NU | numerazione, registri, recupero, correzioni | 58 | 21 (8) | 9 | 11 | 17 | 1 | 4 | 3 | 7 |
| LO | lotto: stato, corse, pipeline | 43 | 5 (3) | 6 | 14 | 18 | 2 | 3 | 2 | 6 |
| LF | fatture dentro il lotto | 45 | 3 (2) | 12 | 12 | 18 | 3 | 4 | 1 | 5 |
| TR | parti trasversali e cruscotti | 68 | 15 (4) | 16 | 10 | 27 | 2 | 1 | 1 | 4 |
| | **totale** | **636** | **123 (61)** | **114** | **153** | **246** | **54** | **37** | **25** | **73** |

«Codice A, B, C» sono i difetti di codice per classe del danno (`.codex/AGENTS.md`, «Un difetto si pesa sul danno»): **A** soldi, IVA,
numerazione, permessi o dati sbagliati senza un errore; **B** operatore fermo o messaggio falso; **C** il resto. Ogni difetto si
regge su ciò che colonne, vincoli e corpi ammettono: i conteggi sono fatti datati, non motivi.

## 2. La forma della documentazione

* **Schede auto-generate**: allineate al catalogo, nessun oggetto senza scheda e nessuna scheda senza oggetto.
* **Pagine `manual/`**: 513, di cui 126 passano i sei controlli di `standard-guide.md` §«Verifica di una pagina `manual/`». Nessuna pagina è orfana.

| Difetto di forma | Pagine |
| --- | --- |
| marcatori `rev`, `latest review`, `brief-` fuori da «Note di migrazione» | 296 |
| «Ultimo aggiornamento» assente | 256 |
| primo paragrafo dello Scopo che comincia con `(` | 201 |
| blocchi di codice | 140 |
| firma `signature-core.md` assente | 114 |
| «🎯 Scopo Principale» assente | 52 |
| etichette del «Vedi anche» senza `>` | 43 |
| «Vedi anche» assente | 22 |
| titolo fuori cornice | 17 |
| link `/dbzero/…` morti | 8 |

## 3. Che cosa ha trovato il censimento

### 3.1 Il codice non fa ciò che la doc promette: classe A

Raggruppati per tema. «Riletto» = ricontrollato dalla sessione che coordina sul corpo vivo (§3.7). **Nessuno è stato eseguito.**

**Ciò che si fattura**

| Id | Che cosa succede | Stato |
| --- | --- | --- |
| **TR-1** | Lo **sconto di riga** di preventivo, ordine e DDT non arriva in fattura: le funzioni che portano i documenti in commessa non lo leggono, commessa e attività fatturabile non hanno la colonna, il generatore lo scrive solo sulle note di credito. Il documento mostra 90, la fattura esce a 100 | riletto, backend compreso |
| **CO-1** | L'emissione marca col proprio lotto anche righe che quel lotto non può fatturare (altro tipo di documento, mese futuro, `posticipa_al` non raggiunto). Dopo, nessun lotto le riprende | riletto |
| **CO-2** | La scoperta delle commesse cerca il mese uguale, corsia e selezione «fino a quel mese»: gli arretrati restano fuori senza errore | riletto |
| **CO-3** | L'emissione non blocca la riga di commessa: una riga annullata durante il giro può tornare `EMESSA` | riletto |
| **OC-3** | La riga una tantum di un contratto finito o cessato prima del giro non si addebita mai, e non compare fra gli scartati | letto |

**I kit**

| Id | Che cosa succede | Stato |
| --- | --- | --- |
| **PR-3** | Dal preventivo all'ordine un componente spento, o a prezzo zero, rinasce acceso e col prezzo di listino | riletto |
| **OC-2** | Lo stesso dall'offerta all'ordine | letto |
| **DD-1** | La bolla di riconsegna di un kit nasce senza componenti: se il kit si muove per componenti, la merce esce e il magazzino non la scarica | riletto |

**Fatture congelate**

| Id | Che cosa succede | Stato |
| --- | --- | --- |
| **FA-1** | I totali di una fattura si riscrivono anche a fattura congelata; riepiloghi IVA e scadenze invece si fermano | riletto |
| **FA-2** | Lista e stampa mostrano l'aliquota IVA del catalogo di oggi, non quella scritta sulla riga | riletto |
| **FA-5** | Riga, rata o indirizzo di una fattura congelata si possono spostare su una bozza cambiando `fattura_id`: il guard guarda solo la fattura nuova | riletto |
| **FO-1** | Un fondo si applica anche a una fattura congelata, e poi non si toglie più. Il backend lo evita a mano | riletto |

**I fondi**

| Id | Che cosa succede | Stato |
| --- | --- | --- |
| **FO-2** | La «stessa chiave» del fondo confronta nove elementi, la fattura ne ha undici: mancano natura del documento e serie | riletto |
| **FO-3** | Generazione e applicazione accettano ogni tipo di fondo; sincronizzazione, reset e vista conoscono solo `F_F_ADD_ACC` | riletto |
| ~~**FO-6**, **FO-7**~~ | ⚠️ Cadute dalla classe A il 2027-01-02: §4.1, riga FO | smentita la 7, la 6 è di classe C |

**Numerazione**

| Id | Che cosa succede | Stato |
| --- | --- | --- |
| **NU-1** | Un registro che torna alla politica di azzeramento di prima riprende il contatore vecchio e ridà numeri già consegnati. Dalla schermata non ci si arriva | letto due volte |
| **OR-5**, **DD-7** | Con un numero arrivato da fuori, l'anno è quello di oggi e non quello della data del documento | sospetti |

**Offerte, contratti e prezzi**

| Id | Che cosa succede | Stato |
| --- | --- | --- |
| **OC-1** | Revisione dell'offerta e passaggio a contratto non copiano la valuta: torna quella predefinita | riletto |
| **OC-4** | Un contratto cessato non dà più prezzo né tipo d'uso IVA ai documenti datati quando era in vigore | riletto |
| **OC-5** | La successione chiude il contratto in corso per far nascere una bozza; se la bozza si annulla, non lo riapre | riletto |
| **OC-6** | La successione può accorciare un contratto nel passato, senza l'azione che la cessazione chiede | sospetto |
| **LI-1** | Un contratto con il tipo di variazione e senza il valore dà un prezzo nullo, detto «risolto». L'offerta ha il vincolo, il contratto no | riletto, ristretto |
| **LI-2** | Le promo non hanno un'azienda: la promo di una vale per i prezzi di tutte | riletto |
| **LI-5** | Con un'AGGIUNTA e un'eccezione sullo stesso articolo, il resolver ne prende una a caso | riletto |
| **PR-4** | Una revisione superata del preventivo si accetta, si smista e si revisiona ancora | letto |

**Quantità e prezzi negativi**

| Id | Che cosa succede | Stato |
| --- | --- | --- |
| **PR-1**, **PR-2** | La guida ammette la quantità negativa sul preventivo; riepilogo IVA, totali, revisione e smistamento dei servizi la scartano in silenzio | riletti |
| **G0-18** | Una riga d'ordine a prezzo negativo (uno sconto, un abbuono) è accettata, ma non arriva in fattura: la scarta l'invio in commessa | riletto |
| ~~**OR-3**~~ | Pagina e guida dicono «prezzo ≥ 0» sull'ordine; nel database non c'è nessun vincolo. ⚠️ Deciso il 2027-01-02: il prezzo negativo è ammesso, sono indietro guida e pagina (§5.3) | non è un difetto |
| **LI-3** | Niente ferma un prezzo finale negativo; il prezzo del componente di listino non ha `>= 0` | vincoli riletti |

**Permessi, perimetro e porte**

| Id | Che cosa succede | Stato |
| --- | --- | --- |
| **OR-1** | La proiezione dell'evasione, chiamata su un ordine in bozza, lo conferma senza chiedere `emetti_ordine` | riletto |
| **DD-3** | Il segno «vendita confermata», che toglie il freno al cliente sospeso, si scrive anche senza il verbo | riletto |
| **DD-4**, **RE-3** | Generare la bolla dall'ordine e quattro verbi del reso non hanno il controllo di permesso che la gemella ha | letti |
| **CO-11** | «Rendi emittibile» senza righe agisce anche su una commessa di un'altra azienda | sospetto |
| **LO-1** | I due verbi dello stato del lotto non spengono la porta del reset: se chi chiama la tiene accesa, il guard tace | riletto |
| **LF-1** | Il timbro d'uscita di un documento dal giro si può scrivere a mano | riletto |
| **FA-6**, **OR-6** | Il tentativo SDI può nascere già «inviato»; il legame di evasione non guarda lo stato dell'ordine | sospetti |

**Coerenza fra documenti, e operazioni insieme**

| Id | Che cosa succede | Stato |
| --- | --- | --- |
| **RE-1** | Una riga di reso può puntare a una bolla diversa da quella del reso. Il backend lo controlla, il database no | riletto |
| **RE-5**, **RE-11** | Due guard del reso lasciano passare quando la RLS nasconde la riga che dovrebbero leggere | RE-5 riletto, RE-11 sospetto |
| **TR-2** | Su un reso confermato senza billing account il destinatario si può ancora cambiare; sulla bolla è bloccato | letto |
| **DD-2** | Alla consegna di un trasferimento gli arrivi dipendono dalla causale di oggi: se è cambiata in viaggio, la merce sparisce | letto |
| **DD-5** | Generando la bolla, una riga chiesta e già evasa salta senza un avviso | letto |
| **RE-2**, **RE-4**, **OC-8** | Due operazioni insieme: accredito doppio, stato della bolla, due revisioni vive della stessa offerta | sospetti |
| **CO-10** | La chiave della commessa ha undici elementi, il guard ne protegge due | sospetto |
| **FA-4**, **LO-4**, **LF-5**, **LF-7** | Quattro controlli che con un `NULL`, o un elenco vuoto, rispondono «va bene» | FA-4 verificato sul corpo, gli altri sospetti |

### 3.2 Il codice non fa ciò che la doc promette: classe B

Trentasette voci. Quattro famiglie le coprono quasi tutte:

* **«Non trovato» che dice altro**: il documento che non c'è, o che la RLS nasconde, risponde «indicare un valore», «manca il termine di
  pagamento», «stato corrente non trovato». FA-3, PR-5, NU-4, NU-5, LO-3, LF-4, CO-5, CO-6. In FA-3 e CO-5 il ramo giusto c'è ma non scatta mai,
  perché la variabile di esito diventa nulla.
* **Frasi coi valori sbagliati**: più valori dei segnaposto, o un id al posto del numero. OR-2, CO-4, LO-2, NU-3, LI-7, LI-8, OC-10, DD-6, RE-6, PR-8, OR-4. Il
  presidio statico vede i valori che mancano, non quelli in più: estenderlo chiude la famiglia.
* **Un pulsante acceso e poi un rifiuto, o un errore nudo**: OC-7, PR-6, PR-7, FO-4, NU-2, LF-2, LO-5, CO-7, CO-8, CO-9, OC-11.
* **Il resto**: LI-4 (il listino in scadenza smette di essere segnalato anche se resta un vuoto), LI-6, RE-7, FA-7, LF-3, LF-6, TR-4.

Fuori dalla sezione «codice» ma di classe B: CO-27 (`prezzo_da_riallineare` non la accende nessuno, e due guide la promettono), LF-29 (un presidio che
nessuno legge), LI-28 (tre definizioni di «versione successiva»).

### 3.3 I documenti che mancano

Centoventitré oggetti non hanno una pagina. **Sessantuno la vogliono**, perché sono verbi, regole o tabelle del dominio; per gli altri
sessantadue basta il COMMENT (elenco nell'allegato, sezioni DOC-MANCANTE).

| Area | Pagine da scrivere |
| --- | --- |
| PR | `fn_annulla_preventivo` |
| OC | `fn_annulla_contratto`, `fn_genera_ordine_da_offerta`, `fn_canone_periodi`, `fn_contratto_canone_pezzi`, `fn_contratti_addebiti_maturati_con_provenienza`, `fn_offerta_documenti_vivi` |
| LI | `fn_listini_in_scadenza_senza_successore`, `fn_listini_selezionabili`, `fn_listino_contratti_senza_prezzi`, `fn_listino_versione_stato_visibile`, `fn_listino_versione_ferma`, `fn_listino_versione_operativa`, `fn_listino_versione_alla_data`, `fn_listino_quote_fisse`, `fn_origine_prezzo_ammessa`, `fn_provenienza_prezzo_coerente`, `fn_check_listino_provenienza_emittente`, `trgfn_riga_documento_provenienza_prezzo`, `trgfn_riga_documento_guard_listino_provenienza`, `trgfn_listini_kit_guard` |
| OR | `fn_annulla_ordine`, `fn_ordine_conferma_vendita`, `fn_ordine_proietta_stato_evasione`, `vw_ordini_vendita_azioni` |
| DD | `fn_cambia_stato_ddt`, `fn_annulla_ddt`, `fn_ddt_conferma_vendita`, `fn_ddt_riga_correggi_qta_evasa`, `fn_ddt_merce_da_movimentare`, `fn_posta_ddt`, `trgfn_ddt_riga_legame_guard`, `vw_ddt_vendita_azioni` |
| RE | `fn_posta_reso`, `fn_reso_merce_da_rientrare`, `note_resi` |
| CO | `vw_commesse_attivita_emittibilita` (la più urgente: sei pagine la nominano), `fn_gruppo_fatturabile_key_di_attivita`, `fn_riga_documento_dell_attivita`, `trgfn_attivita_fatturabili_note_alla_riga_fattura` |
| FA | `fn_dichiara_fatture_inviate`, `fn_fattura_incoerenze`, `fn_fatture_cliente_da_risolvere`, `vw_fatture_lista` |
| NU | `fn_apri_correzione_fattura`, `fn_chiudi_correzione_fattura`, `fn_correzione_riprendi_attivita`, `correzioni_fatture`, `correzioni_fatture_attivita`, `fn_fattura_precede`, `fn_seme_secchio_progressivo`, `trgfn_fatture_guard_numero_fiscale` |
| LO | `fn_dichiara_lotto_inviato`, `fn_check_rollback_step_automatico`, `vw_documenti_trattenuti_da_lotto` |
| LF | `fatturazione_lotti_esiti`, `fn_list_lotto_segnalazioni` |
| TR | `fn_documento_riga_scambia`, `fn_documento_ritira_legami`, `fn_articolo_erogazioni`, `fn_doc_fornitura_da_anagrafica` |

### 3.4 I documenti che non dicono più il vero

«Dicono il falso» = almeno un'affermazione che il corpo smentisce. «Indietro» = elenca chiamanti, nomi o passi superati, o tace una parte
importante. La frase da correggere e il fatto stanno nell'allegato, nella riga dell'oggetto e nelle sezioni DOC-FALSA e DOC-STANTIA.

**PR — preventivi**

* *Dicono il falso (7):* `fn_cambia_stato_preventivo`, `fn_crea_revisione_preventivo`, `fn_preventivo_riga_componenti_init`, `preventivi`, `preventivi_riepiloghi_iva`, `vw_preventivi_riepilogo_iva_dettaglio`, `vw_preventivi_righe_smistabili_commessa`
* *Indietro (15):* `fn_preventivo_ha_residuo_commessa`, `fn_preventivo_ha_residuo_ordine`, `fn_preventivo_riga_componenti_preview`, `fn_push_preventivo_a_ordine`, `fn_ricalcola_riepilogo_iva_preventivo`, `fn_ricalcola_totali_preventivo`, `preventivi_indirizzi`, `preventivi_righe`, `preventivi_righe_componenti`, `trgfn_preventivi_gen_codice`, `trgfn_preventivi_guard_annullamento`, `trgfn_preventivi_normalize`, `trgfn_preventivi_righe_ricalcola_totali`, `vw_preventivi_lista`, `vw_preventivi_smistamento`

**OC — offerte e contratti**

* *Dicono il falso (12):* `fn_chiudi_contratto_per_successione`, `fn_contratti_addebiti_maturati`, `fn_contratto_sovrapposto`, `fn_get_contratto_attivo`, `fn_offerta_eccezione_componenti_preview`, `fn_offerta_righe_preview`, `fn_push_offerta_a_contratto`, `contratti`, `contratti_utilities`, `offerte_commerciali`, `offerte_commerciali_eccezioni_componenti`, `trgfn_contratti_default_valuta`
* *Indietro (19):* `fn_cambia_stato_offerta`, `fn_contratto_riga_componenti_init`, `fn_contratto_righe_preview`, `fn_crea_revisione_offerta`, `fn_create_contratto`, `fn_offerta_eccezione_componenti_init`, `fn_offerta_righe_espanse`, `contratti_indirizzi`, `contratti_righe`, `contratti_righe_componenti`, `offerte_commerciali_indirizzi`, `offerte_commerciali_utilities`, `note_offerte_commerciali`, `trgfn_contratti_freeze_listino_versione`, `trgfn_contratti_gen_codice`, `trgfn_contratti_normalize`, `trgfn_offerte_commerciali_gen_codice`, `trgfn_offerte_commerciali_guard_transizione`, `vw_offerte_commerciali_lista`

**LI — listini, prezzi e promo**

* *Dicono il falso (6):* `fn_documento_listino_operativo`, `fn_resolve_prezzo_listino_v2`, `listini`, `listini_righe`, `listini_righe_componenti`, `promo_articoli`
* *Indietro (10):* `fn_attiva_versione_listino`, `fn_check_listino_provenienza`, `fn_espandi_listino_versione`, `fn_listino_periodicita_articolo`, `fn_listino_versione_in_vigore`, `fn_resolve_prezzo_listino_v2_esito`, `listini_versioni`, `trgfn_listini_righe_comp_guard_immutabilita_v5`, `trgfn_listini_righe_guard_uom_periodo`, `trgfn_listini_versioni_guard_transizione_stato`

**OR — ordini**

* *Dicono il falso (9):* `fn_ordine_riga_componenti_init`, `fn_ricalcola_totali_ordine`, `ordini`, `ordini_righe`, `ordini_righe_componenti`, `ordini_righe_fulfillment`, `trgfn_ordini_normalize`, `trgfn_ordini_righe_ricalcola_totali`, `vw_situazione_merce_ordine`
* *Indietro (6):* `fn_ordine_ha_residuo_evasione`, `fn_ordine_riga_qta_riconsegna`, `fn_situazione_merce_ordine`, `ordini_indirizzi`, `trgfn_ordini_ful_guard_consistenza`, `vw_ordini_lista`

**DD — DDT**

* *Dicono il falso (13):* `fn_af_merce_per_riga`, `fn_ddt_push_diagnosi`, `fn_ddt_riga_componenti_init`, `ddt`, `ddt_indirizzi`, `ddt_righe`, `ddt_righe_componenti`, `ddt_righe_prelievi`, `trgfn_ddt_guard_causale_emissione`, `trgfn_ddt_guard_indirizzi_obbligatori`, `trgfn_dlt_block_ordrig_ddtrig`, `vw_af_merce_per_riga`, `vw_partite_merce`
* *Indietro (5):* `fn_genera_ddt_riconsegna`, `fn_partite_merce`, `trgfn_ddt_guard_transizione`, `vw_ddt_righe_dettaglio`, `vw_ddt_righe_iva_base`

**RE — resi**

* *Dicono il falso (7):* `fn_annulla_accredito_riga_reso`, `fn_resi_riga_tetti_accredito`, `fn_riapri_riconsegna_reso`, `vw_resi_da_accreditare`, `vw_resi_da_riconsegnare`, `vw_resi_righe_dettaglio`, `vw_resi_righe_effettive`
* *Indietro (8):* `fn_accredita_riga_reso`, `fn_annulla_reso`, `fn_chiudi_riconsegna_reso`, `fn_conferma_reso`, `fn_resi_da_accreditare`, `fn_resi_riga_accreditato_partita`, `resi_righe_riconsegne`, `resi_righe_rinunce`

**CO — commesse e attività fatturabili**

* *Dicono il falso (7):* `fn_annulla_commessa_attivita`, `fn_libera_attivita_fatturabili`, `fn_list_consumi_da_pushare`, `fn_riporta_attivita_da_emettere`, `commesse_attivita_log`, `trgfn_attivita_fatturabili_normalize`, `trgfn_commesse_guard_transizione`
* *Indietro (20):* `fn_build_gruppo_fatturabile_key`, `fn_emit_attivita_fatturabili_da_commessa`, `fn_get_or_create_commessa`, `fn_list_commesse_emittibili`, `fn_list_contratti_da_pushare`, `fn_list_ddt_da_pushare`, `fn_list_emittibili_lane`, `fn_list_ordini_da_pushare`, `fn_list_preventivi_da_pushare`, `fn_ritira_commessa_attivita_da_sorgente`, `fn_select_attivita_fatturabili`, `fn_upsert_commessa_attivita`, `attivita_consumi`, `attivita_fatturabili`, `commesse`, `transizioni_stati_commessa`, `trgfn_attivita_fatturabili_guard_quantita_immutabile`, `trgfn_commesse_attivita_guard_prezzo_rettifica`, `trgfn_commesse_attivita_guard_tipo_doc_emittibile`, `trgfn_commesse_guard_chiave_immutabile`

**FA — fatture, IVA, scadenze, SDI**

* *Dicono il falso (6):* `fn_fattura_proietta_stato`, `fn_genera_scadenze_fattura`, `fn_get_or_create_fattura_header`, `fatture_riepiloghi_iva`, `fatture_righe`, `trgfn_fatture_guard_uscita_draft`
* *Indietro (14):* `fn_build_fattura_key`, `fn_get_valuta_id`, `fn_resolve_iva_riga`, `fn_ricalcola_totali_fattura`, `articolo_regole_fatturazione`, `fatture`, `fatture_indirizzi`, `fatture_scadenze`, `fatture_sdi_eventi`, `trgfn_fattura_satellite_guard_congelamento`, `trgfn_fatture_guard_stato`, `trgfn_fatture_righe_importo`, `vw_fattura_righe_esposte`, `vw_fattura_righe_lista`

**FO — fondi fattura, atti, rettifiche**

* *Dicono il falso (4):* `fn_applica_cancellazione_fondo_fattura`, `fn_reset_fondi_fattura`, `fatture_atti`, `vw_fondi_fattura_da_decidere`
* *Indietro (9):* `fn_applica_fondi_fattura`, `fn_cancella_fondo_fattura`, `fn_popola_fatture_rettifiche`, `fn_sync_contabili_fondo_fattura`, `fatture_fondi_fattura`, `fatture_fondi_fattura_source`, `tipi_fondi_fattura`, `trgfn_fondi_source_guard_importo`, `trgfn_fondi_source_guard_transizione`

**NU — numerazione, registri, recupero, correzioni**

* *Dicono il falso (9):* `fn_assign_numero_fattura`, `fn_get_limite_emissione_default`, `fn_get_pavimento_data_documento`, `fn_get_registro_id`, `fn_lookup_registro_id`, `fn_numera_fattura_opz_emessa`, `fn_provision_registri`, `registri_fatturazione`, `vw_recuperi_numeri`
* *Indietro (11):* `fn_assegna_numero_documento`, `fn_calcola_data_documento`, `fn_get_anno_registro`, `fn_get_next_progressivo`, `fn_get_pavimento_emissione`, `fn_get_pavimento_sequenza`, `fn_numero_documento_fattura`, `fn_provision_registri_emittente`, `fn_provision_registri_famiglia`, `fn_resolve_registro_documento`, `registri_fatturazione_progressivi`

**LO — lotto: stato, corse, pipeline**

* *Dicono il falso (6):* `fn_cambia_stato_lotto`, `fn_get_or_create_lotto`, `fn_list_lotto_task_runs`, `fn_resolve_stato_esecuzione`, `fn_riporta_lotto_a_draft`, `fn_set_runtime_task_run_esito`
* *Indietro (14):* `fn_close_giornaliero_lotto`, `fn_create_fatturazione_lotto`, `fn_get_data_minima_numerabile_lotto`, `fn_guard_passaggio_lotto`, `fn_imposta_data_documento_lotto`, `fn_lotto_da_emit_batch`, `fn_lotto_natura_dal_segno`, `fn_porta_reset_lotto_aperta`, `fn_resolve_lotto_utility_emittente`, `fatturazione_lotti`, `fatturazione_lotti_task_runs`, `fatturazione_pipeline`, `trgfn_fatturazione_lotti_guard_stato`, `vw_lotti_fase`

**LF — fatture dentro il lotto**

* *Dicono il falso (12):* `fn_accoda_stampe_lotto`, `fn_esito_gruppi_giro`, `fn_get_arrotondamento_scope`, `fn_guard_lotto_fatture_stato_coerente`, `fn_segna_esito_gruppo_lotto`, `fn_set_arrotondamento_scope`, `fn_sync_fatture_log_critical_lotto`, `fatturazione_lotti_fatture`, `fatture_log`, `trgfn_fatturazione_lotti_esiti_uscita`, `trgfn_lotto_fatture_guard_stato_coerente`, `vw_lotti_gruppi_serviti`
* *Indietro (12):* `fn_cleanup_fatture_by_ids`, `fn_get_lotto_segnalazioni_summary`, `fn_get_scope_fatture_lotto`, `fn_log_lotto_esito_fatture`, `fn_log_pipeline_fase`, `fn_sync_fattura_critical`, `fn_sync_lotto_fatture_stato`, `fatturazione_lotti_gruppi`, `fatturazione_lotti_log`, `trgfn_logs_guard_delete`, `vw_lotti_fatture_incoerenti`, `vw_segnalazioni_con_documento_ignoto`

**TR — parti trasversali e cruscotti**

* *Dicono il falso (16):* `fn_crea_famiglia_documento`, `fn_log_event`, `articoli_descrizioni_aggiuntive`, `articoli_gruppi`, `articoli_spesa`, `articoli_tipologie`, `event_log`, `trgfn_doc_righe_lock_fuori_bozza`, `trgfn_famiglie_documento_guard_struttura`, `trgfn_tipi_indirizzi_only_allowed`, `vw_dash_aperto_documenti`, `vw_dash_backlog_documenti`, `vw_dash_competenza_mensile`, `vw_dash_fatturazione_commesse`, `vw_dash_fatturazione_documenti`, `vw_dash_fatturazione_ordini`
* *Indietro (10):* `fn_documento_lineage_legami`, `fn_documento_righe_eccezione`, `fn_documento_righe_preview`, `note`, `trgfn_doc_guard_annullo_con_legami`, `trgfn_doc_guard_delete_solo_bozza`, `trgfn_famiglie_documento_guard_riferimenti`, `vw_dash_commesse_respinte`, `vw_dash_fatturazione_ddt`, `vw_note`

Le false che ingannano di più, perché parlano di soldi: `fn_genera_scadenze_fattura` (dice «zero rate» su un totale negativo, e ne scrive una),
`fatture_riepiloghi_iva` (calcolo dell'imposta con una colonna che non esiste), `fatture_righe` (l'esigibilità «scelta a mano» che il
trigger riscrive), `fn_provision_registri` (dice che l'applicazione non può chiamarla).

### 3.5 Duplicati, oggetti morti, COMMENT

**Copie della stessa regola** (regola del 2, giudicata sul significato). Le prime tre hanno già prodotto un difetto.

| Regola | Dove | Voci |
| --- | --- | --- |
| I componenti di un kit: nascita e anteprima | quattro copie per documento; PR-8 e OR-4 sono lo stesso difetto, PR-3 e OC-2 passano dall'init dell'ordine | PR-28, OR-25, OC-30 |
| «La riga che conta» | cinque posti, tre forme: è la radice di PR-1, PR-2 e PR-7 | PR-30 |
| La formula della variazione di prezzo | quattro copie: dà una sede anche a LI-1 e LI-3 | LI-26, LI-27 |
| Il residuo di una riga d'ordine | sei volte, in due versioni | OR-23 |
| La serie effettiva di una fattura | cinque posti | NU-22 |
| La chiave dell'arrotondamento | quattro punti | LF-30 |
| Il valore predefinito della valuta | tre trigger function identiche | PR-29 |
| «Riproietta gli ordini toccati dal reso»; «bolla resa per intero»; stato della riconsegna | quattro copie, due e due | RE-26, RE-27, RE-28 |
| Preamboli di correzione e recupero; le due porte | tre copie, tre blocchi, due funzioni | NU-23, NU-24, NU-25 |
| L'emittente della riga di documento | copia di `script.fn_resolve_emittente_sr_id` | TR-21 |

Le altre, minori, sono nell'allegato (sezioni DUPLICATO / BB).

**Senza chiamanti** (restano i soli pgTAP): `vw_preventivi_pratiche` (PR-27), `fn_get_lotto_task_last_run` (LO-21), `fn_close_giornaliero_lotto` (LO-23),
`fn_sync_fattura_critical` (LF-28), `vw_segnalazioni_con_documento_ignoto` (LF-29). `fn_get_pipeline_task_policy` (LO-22) lo era al censimento, ma
la sessione di «business pronto» la sta riscrivendo: **non si ritira**. Orfane le sequenze `ordini_numero_seq`, `ddt_numero_seq` e `resi_numero_seq`.
Senza lettori fuori dai test, ma da decidere: `vw_partite_merce`, `vw_af_merce_per_riga`, `vw_documento_lineage_archi`, `area_geografica_fatturazione_comuni`.

**COMMENT** dei 636 oggetti: 126 con «rev», 185 che citano un brief, 70 con un id di changeSet, 176 con una data, 3 vuoti. Quelli che dicono il falso
sono nelle sezioni COMMENT dell'allegato. `vendite` non è nell'elenco del presidio `dbops/test-comment-al-presente-v1`: entra lì nel giro 3.

### 3.6 Le guide

**Contraddette dal codice**: si riscrivono solo dopo la decisione, o dopo la correzione del codice.

| Guida | Che cosa promette | Voce |
| --- | --- | --- |
| `gestione-preventivi` §2.2 | la quantità può essere negativa. ✅ Confermata (§5.3): si corregge il codice, non la guida | PR-1, PR-2 |
| `gestione-preventivi` §4.3, §4.5, §9.2 | vale solo la revisione non superata | PR-4 |
| `gestione-offerte-commerciali` §8.2, §8.bis | il contratto prende la valuta; l'ordine conserva i prezzi negoziati | OC-1, OC-2 |
| `gestione-contratti` §4-bis.2, §8.2, §9.5 | l'una tantum si addebita una volta; le bozze preparano la successione; il contratto nuovo può cominciare il giorno in cui finisce il vecchio (serve il giorno dopo) | OC-3, OC-5 |
| `gestione-listini` §2.1, §10, §7 | codice unico per azienda; nessun ripiego silenzioso; `prezzo_da_riallineare` | LI-6, D-LI-2, CO-27 |
| `gestione-commesse`, «Lifecycle prezzo» | quando il prezzo è bloccato o da riallineare | CO-27 |
| `fatturazione`, «Un documento può produrre più fatture», «Fattura adesso» | righe di tipo diverso vanno in lotti diversi | CO-1, CO-2 |
| `numerazione-documenti-e-codici` §8-bis | cambiare politica è sicuro nei due versi | NU-1 |
| `architettura-permessi-e-autorizzazioni` | dalla porta del reset passa solo la pulizia | LO-1 |
| `gestione-magazzino` | la bolla di trasferimento carica all'arrivo | DD-2 |
| `linee-guida-sql` §7c | comandano le date, non lo stato | OC-4 |
| `modello-documento-di-vendita` §7 | una colonna non sta in due lucchetti | TR-3 |

**Indietro**, si aggiornano nel giro 0: `gestione-preventivi` (§4.2, §7.1, §8, §9, §10, §11.2), `gestione-ordini` (cinque punti), `gestione-ddt` (sei punti: non parla di prelievi, scarico
e magazzini; §11-bis sui resi), `gestione-offerte-commerciali` e `gestione-contratti` (più punti), `gestione-listini` (modalità A/B/C ritirate), `gestione-commesse` (firme ed esempi),
`fatturazione` (tabelle del lotto, rollback, `event_log`), `cruscotti-fatturazione` §3.1 (⚠️ dice all'operatore che una riga emessa «il prossimo giro la prende da sé»: non è vero),
`modello-documento-di-vendita` (chi scrive lo stato della fattura), `analisi-tracciamento-processi-e-job`, `Messaggi-di-Errore-e-Generazione-Log`, `processi-pgagent-funzionali`.

**Concetti che nessuna guida nomina**: 345 oggetti, quasi tutti dettagli interni. Fra quelli di dominio mancano una descrizione degli **esiti del lotto e di «escludi dal giro»** e una
della **rinuncia alla riconsegna**. Dove scriverle lo decide Tid.

### 3.7 Le verifiche della sessione che coordina (2027-01-02)

Riletti sul catalogo di dbdev i difetti segnati «riletto» al §3.1. Che cosa è cambiato rispetto ai rapporti:

* **FA-5, LI-5, RE-5** passano da «sospetto», o da «verificato a metà», a confermati. FA-5: nessun lucchetto di colonna su `fattura_id`. LI-5: gli indici unici sono due, uno per `AGGIUNTA` e uno per le altre eccezioni, quindi la coppia
  è ammessa. RE-5: il controllo dei padri è `SECURITY DEFINER`, quindi vede la riga e non ferma ciò che il guard non vede.
* **LI-1** si restringe. Su ordini e preventivi il prezzo è `NOT NULL` e un prezzo nullo si ferma con un errore; passa in silenzio dove il prezzo è nullable
  (DDT, righe di contratto, eccezioni d'offerta, attività fatturabili).
* **OR-1** si restringe. Il guard dell'ordine ricontrolla righe, prezzi autorizzati e check della conferma: manca **solo** il permesso.
* **Corretti scrivendo le pagine** (2027-01-02): **FA-1**, su una fattura inesistente la risposta è giusta (`E_FATTURA_NON_TROVATA`, dalla sincronizzazione dei fondi che gira prima); resta la sola
  mancanza della soglia, e `fn_ricalcola_fattura` non la eredita. **LO**, la chiusura del lotto giornaliero all'arrivo in `INVIATA` è viva: la fa `fn_sync_lotto_fatture_stato`. La guida diceva il vero, e
  `fn_close_giornaliero_lotto` è una seconda copia senza chiamanti (**D-LO-1** si legge così).
* **CO-3** confermato: il ciclo blocca l'attività fatturabile già esistente, non la riga di commessa.
* **TR-1** seguito fino al backend: lo sconto si compila nei form di preventivo, ordine e DDT, e il generatore delle righe di fattura lo scrive solo se la riga è una rettifica. Il buco era già descritto
  in `brief-design-note-credito-resi` (2026-08-18), giudicato innocuo guardando le sole note di credito.
* **`EXECUTE` a `PUBLIC`**: lo hanno 237 funzioni, tutte `INVOKER`. È deciso (`linee-guida-sql` §11.8): non è un difetto, e in RE-3 conta il solo permesso mancante.

**Non verificato:** nessun effetto è stato eseguito. Le guide secondarie, i brief e i pgTAP sono stati letti per punti; ogni rapporto lo dichiara in testa.

## 4. I lavori proposti

### 4.1 Giro 0: pagine e guide

Come il giro 0 di `script`: un'area per volta, la cornice di `standard-guide.md`, il comportamento di **oggi** difetti compresi. Un difetto aperto sta in «⚠️ Che cosa oggi
non copre», col suo id, e si toglie col giro che lo corregge. Ordine proposto: FA, CO, NU, DD, poi le altre. Dentro un'area: prima le false, poi le 61 mancanti, poi le indietro, infine la sola forma.

**Lo stato per area.** Ogni area finita passa il controllo di forma ed è riletta a campione dalla sessione che coordina.

| Area | Esito | Trovato scrivendo, che il censimento non aveva |
| --- | --- | --- |
| LF | ✅ 2027-01-02: 2 pagine nuove, 27 corrette nel contenuto, 9 nella forma. Resta `fn_coppie_fattura_scoperte`, di «business pronto» | **G0-1** (B): `fn_segna_esito_gruppo_lotto`, passando la commessa, risponde sempre zero in `fuori_perimetro`, e il backend usa quel numero per un avviso. **G0-2** (C): la riga `W` di `fn_log_lotto_esito_fatture` non la ritira nessuno, completa LF-6 |
| NU | ✅ 2027-01-02: 8 pagine nuove, 22 corrette nel contenuto, 9 nella forma. Dopo l'apply di «business pronto» si rilegge il paragrafo sulla fattura in `fn_provision_registri` e `tipi_doc_fiscale_registri` | Due COMMENT indietro in più (`fn_seme_secchio_progressivo`, `fn_blocca_sequenza_progressivo`): vanno con NU-26. Nessun pgTAP nomina `trgfn_fatture_numerata_non_annulabile` |
| DD | ✅ 2027-01-02: 8 pagine nuove, 21 corrette nel contenuto, 11 nella forma. Guida `gestione-ddt` aggiornata in nove punti, più i dati del trasporto fuori bozza (§4.1, §5) | **G0-3** (A, riletto): `script.trgfn_qta_from_operativa` esce se non cambiano quantità operativa, unità, fattore e articolo: un `UPDATE` della sola `quantita` resta, e le due quantità della riga non tornano più. Vale per le righe di contratto, bolla, ordine, reso, preventivo e per le eccezioni d'offerta. È uno schema fuori perimetro (`script`): va nel giro 1 |
| FA | ✅ 2027-01-02: 4 pagine nuove, 28 corrette nel contenuto, 8 nella forma | **G0-4** (B): `articolo_regole_fatturazione` si legge e non si applica: il backend la mette solo nella chiave di raggruppamento, dove l'articolo c'è già. **G0-5** (C): nessuna funzione calcola bollo e data di contabilizzazione, e il cambio si scrive sempre a 1. Due COMMENT falsi in più, da unire a FA-33 |
| LO | ✅ 2027-01-02: 3 pagine nuove, 22 corrette nel contenuto, 14 nella forma. Guide `fatturazione` e `analisi-tracciamento-processi-e-job` aggiornate. Restano due pagine di «business pronto» | **G0-6** (B): `fn_resolve_lotto_utility_emittente`, senza cliente né azienda predefinita, rifiuta anche quando l'azienda è indicata |
| CO | ✅ 2027-01-02: 4 pagine nuove, le false e le indietro corrette, le altre nella forma. Guida `gestione-commesse` aggiornata | **G0-7** (da classificare): l'emissione non controlla che la commessa sia in uno stato emittibile, lo guarda solo la scoperta |
| PR | ✅ 2027-01-02: 1 pagina nuova, 27 corrette nel contenuto, 7 nella forma. Guida `gestione-preventivi` aggiornata in otto punti | **G0-8** (A): il riepilogo IVA del preventivo mostra l'aliquota base del catalogo, mentre l'imposta usa quella per stato dell'azienda; la gemella della bolla mostra quella applicata. È la forma di FA-2. **PR-2 corretta**: la merce negativa non entra nell'ordine, la ferma un vincolo con un errore nudo. Una sesta sede di «la riga che conta», `script.fn_check_preventivo_emettibile`: va in PR-30 |
| FO | ✅ 2027-01-02: 13 pagine corrette nel contenuto, 8 nella forma; nessuna da scrivere | **G0-9** (B, riletto): quando un fondo decade, la sincronizzazione annulla l'atto ma lo lascia agganciato alla fattura (`fattura_figlia_id`); il reset guarda solo gli atti assegnati, e cancellare quella fattura si ferma su un errore nudo di chiave esterna. Va con FO-4. **FO-7 smentita**: il saldo non è mai nullo. **FO-6** oggi non si raggiunge coi verbi: resta come regola da allineare, classe C |
| OR | ✅ 2027-01-02: 4 pagine nuove, 17 corrette nel contenuto, 6 nella forma. Guida `gestione-ordini` aggiornata in sei punti | **G0-10** (B, riletto): il numero dell'ordine si genera prima che la utility sia ricavata dal cliente. Un registro di ordini dedicato a una utility viene saltato; se c'è solo quello, l'ordine si ferma. **G0-11** (C, riletto): l'anteprima dei componenti di ordine, preventivo e contratto scrive una riga nel registro errori per ogni prezzo che manca; quella della bolla usa già la via giusta. **DD-3** vale anche per `vendite.ordini` |
| RE | ✅ 2027-01-02: 3 pagine nuove, 16 corrette nel contenuto, 12 nella forma | **G0-12** (A, riletto): **accredito in più su due resi della stessa riga di bolla**, senza bisogno di due operazioni insieme. `fn_partite_merce` conta una rettifica solo quando è emessa; `fn_resi_da_accreditare` toglie il già accreditato dalla riga di reso ma non dal dovuto della partita. Dovuto 3, resi da 4 e da 3: accreditato il primo per 3, prima dell'emissione la coda offre ancora 2 sul secondo. Il tetto della riga di fattura non lo ferma se ha fatturato abbastanza. **G0-13** (C): una riga di `p_righe` senza quantità non si chiude in `fn_chiudi_riconsegna_reso`, e in `fn_riapri_riconsegna_reso` si riapre tutta; `trgfn_resi_accrediti_guard` somma il già accreditato sotto la RLS di chi scrive |
| TR | ✅ 2027-01-02: 4 pagine nuove, 31 corrette nel contenuto, 11 nella forma. Guide `cruscotti-fatturazione`, `modello-documento-di-vendita`, `Messaggi-di-Errore-e-Generazione-Log` aggiornate; in `gestione-degli-indirizzi` la regola «l'indirizzo è del cliente del documento» | **G0-14** (B, riletto): una commessa che non si emette scrive una riga di registro per ogni fattura che alimenta, e i cruscotti `vw_dash_commesse_respinte` e `vw_dash_competenza_errori` contano le righe: una commessa con due fatture vale due |
| OC | ✅ 2027-01-02: 6 pagine nuove, le 12 false e le 19 indietro corrette, le altre nella forma. Guide `gestione-offerte-commerciali`, `gestione-contratti`, `processi-pgagent-funzionali` aggiornate | **G0-15** (A, riletto): i componenti di un kit, in contratto e offerta in bozza, prendono il prezzo da un altro contratto attivo della stessa fornitura o dal listino di categoria, **non dal listino scelto sul documento**: la ricerca ha il parametro per dirglielo e le funzioni non lo passano. Nessuna decisione trovata. **G0-16** (B): una bozza di contratto vuota, con la scheda di fornitura, non si cancella (chiave esterna `RESTRICT`; sull'offerta è `CASCADE`) |
| LI | ✅ 2027-01-02: 14 pagine nuove, 19 corrette nel contenuto, 14 nella forma. Guida `gestione-listini` aggiornata in sette punti. Resta `trgfn_listini_guard_tipologia_utility`, di «business pronto» | **G0-17** (A, riletto): azienda, utility e tipologia di un listino si cambiano anche con versioni attivate e prezzi già usati; il backend accetta azienda e utility in modifica. Decisione 17 del §5.1. **LI-5** si precisa: l'ambiguità è fra un'AGGIUNTA e un OVERRIDE o un'ESCLUSIONE |

**Chiuso il 2027-01-02.** Controllo finale sulle 574 pagine: forma, link, codici errore, oggetti e pgTAP nominati, id dei difetti. Restano fuori norma le quattro pagine su cui lavora «business pronto».
In `gestione-listini` §1 la frase «Non ci sono tie-break» è smentita da LI-5: si corregge con quel difetto.

### 4.2 Giro 1: i difetti che non chiedono una decisione

La regola è già scritta in una guida, in una gemella o in una decisione di Tid. Ognuno nasce col pgTAP che **costruisce** il caso.

| Tema | Voci |
| --- | --- |
| Fatturazione | CO-3 |
| Aliquote e quantità | FA-2 (lato DB), G0-8, G0-3 |
| Fatture congelate | FA-5 |
| Numerazione | G0-10; NU-1 (il 2026-09-08 si è riparato il contatore, senza vietare il cambio: `brief-db-registri-numerazione-chiave-del-contatore` §11.7), NU-2 |
| Offerte e prezzi | G0-15, G0-16, OC-1, OC-8, LI-1, LI-4 |
| Permessi e porte | DD-3, LO-1, LF-1, CO-11 |
| Resi e bolle | G0-12, RE-2, RE-4, RE-5, TR-2, DD-2, DD-5 |
| Controlli che tacciono col `NULL` | FA-4, LF-5, LF-7 |
| «Non trovato» e frasi | tutte le voci delle prime due famiglie del §3.2, con il presidio esteso ai valori in più |

⚠️ I sospetti (OC-8, RE-2, RE-4, CO-11, LF-5, LF-7) si provano **prima** di correggere: se la prova non riesce, la voce si chiude come smentita. NU-2 aspetta l'apply di «business pronto».

**Primo blocco, scritto e provato il 2027-01-02, senza numero** (aspetta l'intervallo di Tid). Corpi dal catalogo vivo, firme ancorate, ritorno al corpo di prima.

| Voce | Funzione | Prova sullo scratch, in `ROLLBACK` |
| --- | --- | --- |
| G0-12 | `fn_resi_da_accreditare`: dal dovuto della partita si tolgono gli accrediti non ancora emessi | **difetto riprodotto**: il caso nuovo in `test-fn-resi-da-accreditare-chiusura-v1` (7-bis) è rosso senza e verde con |
| OC-1 | `fn_crea_revisione_offerta`, `fn_push_offerta_a_contratto`: copiano `valuta_id` | **difetto riprodotto**: `test-offerta-copia-la-valuta-v1`, nuovo, 2 rossi senza e 4 su 4 con |
| CO-3 | `fn_emit_attivita_fatturabili_da_commessa`: blocca la riga di commessa e ne rilegge lo stato | solo regressione: la gara fra due sessioni non si prova in un pgTAP |

Regressione: 112 corse di pgTAP fra i file che nominano le quattro funzioni, nessun esito cambiato oltre ai casi nuovi. Lo scratch gira da proprietario: i casi di perimetro li conferma il runner su dbdev.

### 4.3 Giro 2: i difetti con decisione

Un tema per volta, nell'ordine del danno: sconto (TR-1, G0-18); perimetro dell'emissione (CO-1, CO-2); kit (PR-3, OC-2, DD-1); totali e fondi sulle fatture congelate (FA-1, FO-1, FO-2, FO-3); negativi (PR-1, PR-2, PR-7, LI-3, §5.3); contratti (OC-3 … OC-7); il resto del §5.1.

### 4.4 Giro 3: ritiri, building block, metadati

I ritiri del §3.5 confermati da Tid; i building block della tabella, con le copie ritirate nello stesso giro; i COMMENT al presente, per area; `vendite` nell'elenco del presidio.
I building block dei kit e della «riga che conta» vanno col giro 2, perché sono la correzione stessa.

## 5. Le decisioni per Tid

### 5.1 Quelle che sbloccano la classe A

| # | La domanda | Proposta |
| --- | --- | --- |
| 1 · D-TR-1 | Lo sconto di riga arriva in fattura, e come? | **Sì**, con una colonna su attività di commessa e attività fatturabile, che entra nel raggruppamento: la fattura mostra prezzo e sconto come l'ordine. Scontare il prezzo alla push è più corto, ma perde lo sconto a video e arrotonda il prezzo |
| 2 · D-CO-1 | L'emissione si ferma a ciò che il suo lotto può fatturare? | **Sì**: tipo di documento, mese «fino a», posticipo raggiunto; e la scoperta passa a «fino a». Nello stesso giro |
| 3 · D-PR-4, D-OC-7 | Verso l'ordine, un componente spento resta spento e lo zero resta zero? | **Sì**: l'ordine riceve l'elenco chiuso dei componenti, da preventivo e da offerta |
| 4 · D-DD-1 | La riconsegna di un kit copia i componenti della bolla d'origine? | **Sì**. Rivede la scelta del 2026-08-28, presa prima che la bolla scaricasse il magazzino |
| 5 · D-PR-2, D-OR-2, D-LI-5 | Quantità e prezzi negativi sono ammessi? | ✅ **Decisa (Tid, 2027-01-02)**, §5.3: quantità negativa **sì** sul preventivo e **no** sull'ordine; prezzo di riga negativo **sì** sull'ordine, per scrivere sconti e abbuoni come riga; prezzo negativo del componente di kit **sì** |
| 6 · D-FA-2, D-FO-1 | Totali e fondi si fermano sulla fattura congelata, come IVA e scadenze? | **Sì**, con la sola eccezione della fattura in correzione |
| 7 · D-FO-2, D-FO-3 | Il fondo segue anche natura e serie? Il tipo di fondo è uno solo? | La **serie sì**, la natura no (la nota di credito di minimo porta il credito sulla fattura). Il tipo **uno solo**: si tolgono i parametri, e `RAI` dal seed |
| 8 · D-OC-1 | Un contratto cessato vale ancora per i documenti del suo periodo? | **Sì**: comandano le date, come dicono le linee guida |
| 9 · D-OC-2, D-OC-3 | Quando si chiude il contratto in corso nella successione, e chi può farlo? | **All'attivazione** del nuovo, con l'azione della cessazione e mai nel passato |
| 10 · D-OC-4 | L'una tantum: quando è dovuta? | Da quando comincia il contratto, anche se poi cessa |
| 11 · D-PR-1 | Su una revisione superata del preventivo si può agire? | **No**: si spengono i pulsanti, e i guard seguono |
| 12 · D-LI-1, D-LI-4 | La promo è di un'azienda? E il codice di listino e promo è unico per azienda? | **Sì** a tutte e due, come il listino dal 2026-09-05 |
| 13 · D-OR-1 | La proiezione dell'evasione su una bozza: errore o niente? | **Niente**: una proiezione non scrive un passaggio manuale |
| 14 · D-RE-1, D-DD-3 | Il permesso di accredito, riconsegna e bolla dall'ordine sta nel database? | **Sì**, come le gemelle. Rivede la scelta del 2026-08-18 sull'accredito |
| 15 · D-RE-2 | Una riga di reso può stare su un'altra bolla? | **No**: un guard |
| 16 · LI-5 | Sullo stesso contratto, un articolo può avere insieme un'AGGIUNTA e un OVERRIDE o un'ESCLUSIONE? | **No**: un vincolo solo, una riga per articolo. Sono due risposte opposte alla domanda «è a listino?» |
| 17 · G0-17 | Azienda, utility e tipologia di un listino si cambiano quando ha versioni attivate? | **No**: ferme dalla prima attivazione, come già articolo e unità sulle sue righe |

### 5.2 Le altre

Non fermano il giro 1. Testo e motivi nell'allegato, sezione 4 di ogni area.

| Area | Domande |
| --- | --- |
| PR | D-PR-3, lo stato per generare la pratica resta nel backend; D-PR-5, ritiro di `vw_preventivi_pratiche` |
| OC | D-OC-5, l'offerta accettata quando cambia il listino; D-OC-6, la variazione `VALORE_FISSO` |
| LI | D-LI-2, il ripiego sulla categoria; D-LI-3, la promo che peggiora il prezzo negoziato |
| OR | D-OR-3, «evadibile» regola del verbo o della tabella; D-OR-4, i due residui; D-OR-5, i componenti in un building block; D-OR-6, l'anno del numero da fuori |
| DD | D-DD-2, la porta della vendita confermata; D-DD-4, l'IVA della riconsegna; D-DD-5, due viste senza lettori; D-DD-6, i cinque guard d'emissione |
| RE | D-RE-3, la merce della quota rinunciata; D-RE-4, la riga di reso disattivata |
| CO | D-CO-2, la commessa di soli oneri; D-CO-3, la chiave della commessa; D-CO-4, il perimetro della push; D-CO-5, il vocabolario del log; D-CO-6, `prezzo_da_riallineare` |
| FA | D-FA-1, i riepiloghi IVA nel guard; D-FA-3, l'aliquota congelata in stampa; D-FA-4, le aree per comune; D-FA-5, lo stato di partenza SDI; D-FA-6, il lucchetto su `fattura_id` |
| FO | D-FO-4, `fatture_atti`; D-FO-5, il permesso sui fondi; D-FO-6, il diario del reset |
| NU | D-NU-1, come si rialza il contatore; D-NU-2, la politica di nascita; D-NU-3, le porte da spegnere; D-NU-4, il registro spento; D-NU-5, un guard doppio; D-NU-6, la famiglia di un registro che ha numerato; D-NU-7, il parametro senza effetto |
| LO | D-LO-1, la chiusura giornaliera; D-LO-2, le colonne scrivibili del lotto; D-LO-3, la porta del recupero; D-LO-4, la data su un lotto chiuso; D-LO-5, lo stato `ERRORE`; D-LO-6, i due passi davanti a una fattura congelata |
| LF | D-LF-1, un codice solo per il lotto non visto; D-LF-2, la riga «Esito fatture lotto»; D-LF-3, il presidio non letto; D-LF-4, lo storico del ponte; D-LF-5, ritiro di `fn_sync_fattura_critical` |
| TR | D-TR-2, l'eccezione uscita dal listino; D-TR-3, una vista solo per i test; D-TR-4, le voci di spesa |

Per D-FA-3, D-FA-6, D-NU-1 e D-DD-2 la regola è già scritta altrove: la sessione DB le tratta come accolte nel giro 1, salvo diversa indicazione di Tid.

### 5.3 Quantità e prezzi negativi: la decisione e che cosa ne segue (Tid, 2027-01-02)

| Dove | Quantità negativa | Prezzo negativo |
| --- | --- | --- |
| Preventivo | **ammessa**, resta com'è | non toccato dalla decisione: il database lo accetta, il backend lo rifiuta |
| Ordine | **vietata**, resta com'è (`chk_ordini_v_r_qta_pos`) | **ammesso**: uno sconto o un abbuono si scrive come riga a sé |
| Componente di kit | — | **ammesso**, come dichiara `script.trgfn_componenti_check_prezzo_obbligatorio` |

La proposta della sessione DB (niente quantità negativa sul preventivo, prezzo di riga ≥ 0) è **scartata**: non si ripropone.

**Che cosa si costruisce nel giro 2:**

1. **Il preventivo conta la riga negativa ovunque** (PR-1, PR-2, PR-7, PR-30): riepilogo IVA, totali, revisione, smistamento dei servizi, check di emissione. Il filtro `quantita > 0` esce da
   tutte le sedi, e «la riga che conta» si scrive in una sola.
2. **G0-18** (A, riletto): **lo sconto scritto come riga d'ordine non arriva in fattura.** `fn_list_ordini_da_pushare` prende solo le righe con `prezzo_unitario >= 0`, e `commesse_attivita` ha il vincolo
   `chk_commesse_attivita_prezzo` (`prezzo_snapshot >= 0`). L'ordine mostra il totale scontato, la fattura esce senza lo sconto, e niente lo dice. Si tolgono filtro e vincolo, si censiscono i lettori che contano su un prezzo
   non negativo (**garanzia ritirata**, §6), e si prova il percorso intero fino alla fattura. Va insieme a TR-1: è lo stesso danno, lo sconto promesso e non fatturato.
3. **OR-3 non è un difetto del database**: sono indietro la guida degli ordini §3.2 e la pagina di `ordini_righe`, che dicono «prezzo ≥ 0». Si correggono quando il punto 2 è applicato, perché dicano anche che lo sconto arriva in fattura.
4. **LI-3 si restringe** al prezzo finale negativo calcolato da una variazione di listino: uno sconto si scrive, non nasce da un calcolo. Il prezzo del componente di listino resta senza vincolo.

**Da decidere ancora, D-NEG-1:** una riga di **merce** a quantità negativa sul preventivo non può entrare nell'ordine, e oggi lo smistamento si ferma con un errore tecnico. Proposta: passa a quantità positiva e prezzo negativo
(−1 a 50 € diventa 1 a −50 €), con lo stesso importo. L'alternativa è fermarsi con una frase chiara.
**Da confermare, D-NEG-2:** il prezzo negativo vale anche sulla riga di **DDT**, dove il database già lo accetta? Proposta: sì, come l'ordine da cui nasce.

## 6. Garanzie ritirate

Nessuna, per ora: il censimento non cambia niente. Il giro 2 toglie «il prezzo di commessa non è negativo» (§5.3). Il giro 2 ne può ritirare (il contratto «attivo» che diventa anche «cessato», punto 8 del §5.1): la sezione si riempie prima di scriverlo,
col censimento dei lettori lato DB.

## 7. Ricadute su BE e FE

Da confermare dopo le decisioni; partono tutte insieme, a DB applicato.

* **FA-2**: il riepilogo IVA della fattura (`list_fattura_riepilogo_iva`, `vendite_repository.py`) legge l'aliquota dal catalogo, non da `fatture_riepiloghi_iva.aliquota_iva`.
* **G0-18**: censite i lettori di `commesse_attivita.prezzo_snapshot` che contano su un prezzo non negativo.
* **TR-1**: push in commessa e generatore delle righe di fattura, col raggruppamento. Censite i lettori del prezzo di commessa che contano su «il prezzo è quello finale».
* **«Non trovato»**: censite chi intercetta `E_VALORE_MANCANTE` su lotto e commessa, prima che il codice cambi (LF-4, LO-3, CO-6).
* **FO-3, FO-9**: le firme delle funzioni dei fondi, se si tolgono i parametri.
* **OC-5**: la conferma «chiudi il contratto esistente», se la chiusura passa all'attivazione.

## 8. Vicoli ciechi

* «Nessun chiamante» calcolato per nome non basta: `fn_porta_correzione_fattura_aperta` sembrava morta, e la legge la clausola `WHEN` di un trigger di `anagrafiche`.
* La chiave del gruppo fatturabile, controllata dopo FO-2, è allineata: un costruttore solo, tutti i lettori passano da lì.
