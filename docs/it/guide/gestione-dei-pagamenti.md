# Guida — Gestione dei Pagamenti Vendite

> **Ultimo aggiornamento**: 1 gennaio 2027
>
> **Destinatari**: operatori dell'area incassi, analisti funzionali, sviluppatori database e backend
>
> **Vedi anche** — schemi DB:
>
> * [pagamenti.centri_riscossione](/dbzero/pagamenti/tabelle/centri_riscossione) — da dove viene il denaro (banca, posta, cassa, e i due centri interni)
> * [pagamenti.enti_incasso](/dbzero/pagamenti/tabelle/enti_incasso) — i canali d'incasso, ognuno col suo conto
> * [pagamenti.sepa_mandati](/dbzero/pagamenti/tabelle/sepa_mandati) — i mandati di addebito diretto
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — la distinta
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — le somme dentro la distinta
> * [pagamenti.vendite_movimenti](/dbzero/pagamenti/tabelle/vendite_movimenti) — il movimento registrato sulla fattura
> * [pagamenti.vendite_contabili_lotti](/dbzero/pagamenti/tabelle/vendite_contabili_lotti) — le distinte nate da un lotto di fatturazione
> * [pagamenti.sistemazioni](/dbzero/pagamenti/tabelle/sistemazioni) — il registro delle eccedenze sistemate
> * [pagamenti.vendite_contabili_stati](/dbzero/pagamenti/tabelle/vendite_contabili_stati) · [pagamenti.transizioni_stati_contabile](/dbzero/pagamenti/tabelle/transizioni_stati_contabile) — gli stati della distinta e il loro grafo
> * [pagamenti.vendite_contabili_righe_stati](/dbzero/pagamenti/tabelle/vendite_contabili_righe_stati) · [pagamenti.transizioni_stati_contabile_riga](/dbzero/pagamenti/tabelle/transizioni_stati_contabile_riga) — gli stati della riga e il loro grafo
> * [pagamenti.vw_saldi_rate](/dbzero/pagamenti/views/vw_saldi_rate) — il saldo di ogni rata visibile
> * [pagamenti.vw_rate_fuori_capienza](/dbzero/pagamenti/views/vw_rate_fuori_capienza) — le rate uscite dalla loro banda
> * [pagamenti.vw_eccedenze_da_sistemare](/dbzero/pagamenti/views/vw_eccedenze_da_sistemare) — i documenti che hanno incassato più del dovuto
> * [pagamenti.vw_incassi_da_risolvere](/dbzero/pagamenti/views/vw_incassi_da_risolvere) — il denaro registrato da attribuire e le scartate ancora aperte
> * [pagamenti.vw_vendite_contabili_righe_azioni](/dbzero/pagamenti/views/vw_vendite_contabili_righe_azioni) — perché una riga non si lavora, non si ripensa, o il suo scarto non si chiude
> * [vendite.fatture_scadenze](/dbzero/vendite/tabelle/fatture_scadenze) · [vendite.vw_fatture_scadenze_lista](/dbzero/vendite/views/vw_fatture_scadenze_lista) — il piano rate
> * [vendite.fatture_fondi_fattura_source](/dbzero/vendite/tabelle/fatture_fondi_fattura_source) · [vendite.tipi_fondi_fattura](/dbzero/vendite/tabelle/tipi_fondi_fattura) — i fondi fattura
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — il lotto a cui una distinta si lega
> * [anagrafiche.psp](/dbzero/anagrafiche/tabelle/psp) · [anagrafiche.vw_psp_dettaglio](/dbzero/anagrafiche/views/vw_psp_dettaglio) — i PSP e la loro lista
> * [anagrafiche.soggetti_ruoli_conti_bancari](/dbzero/anagrafiche/tabelle/soggetti_ruoli_conti_bancari) — il legame col conto su cui atterra il denaro
> * [anagrafiche.emittenti_fiscali_utilities](/dbzero/anagrafiche/tabelle/emittenti_fiscali_utilities) — le soglie del minimo
>
> **Vedi anche** — funzioni e trigger DB:
>
> * La distinta: [pagamenti.fn_apri_distinta](/dbzero/pagamenti/funzioni/fn_apri_distinta) · [pagamenti.fn_modifica_distinta](/dbzero/pagamenti/funzioni/fn_modifica_distinta) · [pagamenti.fn_cambia_stato_distinta](/dbzero/pagamenti/funzioni/fn_cambia_stato_distinta) · [pagamenti.fn_get_or_create_vendite_contabile](/dbzero/pagamenti/funzioni/fn_get_or_create_vendite_contabile) · [pagamenti.trgfn_vendite_contabili_guard_nascita](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_nascita) · [pagamenti.trgfn_vendite_contabili_guard_centro_interno](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_centro_interno) · [pagamenti.trgfn_vendite_contabili_guard_anno](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_anno) · [pagamenti.fn_get_emittente_distinta](/dbzero/pagamenti/funzioni/fn_get_emittente_distinta) · [pagamenti.trgfn_vendite_contabili_emittente](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_emittente) · [pagamenti.trgfn_vendite_contabili_gen_codice](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_gen_codice) · [vendite.fn_assegna_numero_documento](/dbzero/vendite/funzioni/fn_assegna_numero_documento)
> * Il percorso della distinta: [pagamenti.trgfn_vendite_contabili_guard_transizione](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_transizione) · [pagamenti.trgfn_vendite_contabili_guard_finale](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_finale) · [pagamenti.trgfn_vendite_contabili_lotti_guard_emittente](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_lotti_guard_emittente) · [pagamenti.trgfn_vendite_contabili_guard_validazione](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_validazione) · [script.fn_check_contabile_validabile](/dbzero/script/funzioni/fn_check_contabile_validabile) · [pagamenti.trgfn_vendite_contabili_guard_chiusura](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_chiusura) · [pagamenti.trgfn_vendite_contabili_guard_ente_centro](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_ente_centro) · [pagamenti.trgfn_vendite_contabili_lotti_guard_sistemazione](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_lotti_guard_sistemazione) · [script.fn_get_sistemazione_di_contabile](/dbzero/script/funzioni/fn_get_sistemazione_di_contabile) · [script.fn_get_contabile_stato_origine](/dbzero/script/funzioni/fn_get_contabile_stato_origine)
> * La registrazione: [pagamenti.fn_posta_contabile](/dbzero/pagamenti/funzioni/fn_posta_contabile) · [pagamenti.fn_registra_distinta_interna](/dbzero/pagamenti/funzioni/fn_registra_distinta_interna) · [pagamenti.trgfn_vendite_movimenti_sync_contabile_from_riga](/dbzero/pagamenti/funzioni/trgfn_vendite_movimenti_sync_contabile_from_riga) · [pagamenti.trgfn_vendite_movimenti_guard_immutabile](/dbzero/pagamenti/funzioni/trgfn_vendite_movimenti_guard_immutabile) · [pagamenti.trgfn_vendite_contabili_righe_guard_movimento](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_movimento)
> * Dopo la registrazione: [pagamenti.fn_ripensa_righe](/dbzero/pagamenti/funzioni/fn_ripensa_righe) · [pagamenti.fn_get_ripensamento_fuori_capienza](/dbzero/pagamenti/funzioni/fn_get_ripensamento_fuori_capienza) · [pagamenti.fn_chiudi_scartata](/dbzero/pagamenti/funzioni/fn_chiudi_scartata) · [script.fn_check_riga_ripensabile](/dbzero/script/funzioni/fn_check_riga_ripensabile) · [script.fn_check_scarto_chiudibile](/dbzero/script/funzioni/fn_check_scarto_chiudibile) · [pagamenti.trgfn_vendite_contabili_righe_guard_colonne_verbo](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_colonne_verbo)
> * La riga, i verbi: [pagamenti.fn_crea_riga_contabile](/dbzero/pagamenti/funzioni/fn_crea_riga_contabile) · [pagamenti.fn_modifica_riga_contabile](/dbzero/pagamenti/funzioni/fn_modifica_riga_contabile) · [pagamenti.fn_abbina_riga_contabile](/dbzero/pagamenti/funzioni/fn_abbina_riga_contabile) · [pagamenti.fn_cambia_stato_riga_contabile](/dbzero/pagamenti/funzioni/fn_cambia_stato_riga_contabile) · [pagamenti.fn_elimina_riga_contabile](/dbzero/pagamenti/funzioni/fn_elimina_riga_contabile) · [script.fn_check_riga_contabile_lavorabile](/dbzero/script/funzioni/fn_check_riga_contabile_lavorabile) · [script.fn_check_riga_contabile_modificabile](/dbzero/script/funzioni/fn_check_riga_contabile_modificabile)
> * La riga, i guard: [pagamenti.trgfn_vendite_contabili_righe_guard_nascita](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_nascita) · [pagamenti.trgfn_vendite_contabili_righe_guard_cliente](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_cliente) · [pagamenti.trgfn_vendite_contabili_righe_guard_transizione](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_transizione) · [pagamenti.trgfn_vendite_contabili_righe_guard_contenuto](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_contenuto) · [script.fn_check_riga_contabile_eliminabile](/dbzero/script/funzioni/fn_check_riga_contabile_eliminabile) · [script.fn_check_riga_contabile_eliminabile_su_distinta](/dbzero/script/funzioni/fn_check_riga_contabile_eliminabile_su_distinta) · [pagamenti.trgfn_vendite_contabili_righe_guard_distinta_finale](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_distinta_finale) · [pagamenti.trgfn_vendite_contabili_righe_guard_stato_dati](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_stato_dati) · [pagamenti.trgfn_vendite_contabili_righe_marca_fondo_eseguito](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_marca_fondo_eseguito)
> * La rata: [pagamenti.trgfn_vendite_contabili_righe_guard_rata](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_rata) · [script.fn_check_importo_in_capienza](/dbzero/script/funzioni/fn_check_importo_in_capienza) · [script.fn_check_scadenza_di_fattura](/dbzero/script/funzioni/fn_check_scadenza_di_fattura) · [vendite.fn_genera_scadenze_fattura](/dbzero/vendite/funzioni/fn_genera_scadenze_fattura)
> * I saldi: [pagamenti.fn_get_saldo_fattura](/dbzero/pagamenti/funzioni/fn_get_saldo_fattura) · [pagamenti.fn_get_saldo_fattura_contabili](/dbzero/pagamenti/funzioni/fn_get_saldo_fattura_contabili) · [pagamenti.fn_get_saldo_rata](/dbzero/pagamenti/funzioni/fn_get_saldo_rata) · [pagamenti.fn_get_saldi_rate](/dbzero/pagamenti/funzioni/fn_get_saldi_rate) · [pagamenti.fn_get_saldi_rate_con_ipotesi](/dbzero/pagamenti/funzioni/fn_get_saldi_rate_con_ipotesi) · [pagamenti.fn_get_saldi_fatture](/dbzero/pagamenti/funzioni/fn_get_saldi_fatture) · [pagamenti.fn_get_importi_fatture](/dbzero/pagamenti/funzioni/fn_get_importi_fatture) · [pagamenti.fn_get_righe_in_lavorazione](/dbzero/pagamenti/funzioni/fn_get_righe_in_lavorazione) · [pagamenti.fn_get_eccedenze_fatture](/dbzero/pagamenti/funzioni/fn_get_eccedenze_fatture)
> * Le sistemazioni: [pagamenti.fn_crea_sistemazione](/dbzero/pagamenti/funzioni/fn_crea_sistemazione) · [pagamenti.fn_conferma_sistemazione](/dbzero/pagamenti/funzioni/fn_conferma_sistemazione) · [pagamenti.fn_annulla_sistemazione](/dbzero/pagamenti/funzioni/fn_annulla_sistemazione) · [pagamenti.trgfn_sistemazioni_guard_transizione](/dbzero/pagamenti/funzioni/trgfn_sistemazioni_guard_transizione) · [pagamenti.trgfn_sistemazioni_guard_atto_terminale](/dbzero/pagamenti/funzioni/trgfn_sistemazioni_guard_atto_terminale) · [pagamenti.trgfn_sistemazioni_guard_dati](/dbzero/pagamenti/funzioni/trgfn_sistemazioni_guard_dati)
> * I fondi fattura: [vendite.fatture_fondi_fattura](/dbzero/vendite/tabelle/fatture_fondi_fattura) (il fondo applicato a una fattura) · [vendite.fn_riallinea_figlia_fondo](/dbzero/vendite/funzioni/fn_riallinea_figlia_fondo) · [vendite.fn_sync_contabili_fondo_fattura](/dbzero/vendite/funzioni/fn_sync_contabili_fondo_fattura) (la distinta del fondo) · [vendite.fn_genera_fondi_fattura_source](/dbzero/vendite/funzioni/fn_genera_fondi_fattura_source) · [vendite.fn_ricalcola_totali_fattura](/dbzero/vendite/funzioni/fn_ricalcola_totali_fattura) · [vendite.fn_cancella_fondo_fattura](/dbzero/vendite/funzioni/fn_cancella_fondo_fattura) · [vendite.fn_applica_cancellazione_fondo_fattura](/dbzero/vendite/funzioni/fn_applica_cancellazione_fondo_fattura) · [vendite.fn_check_fondo_cancellabile](/dbzero/vendite/funzioni/fn_check_fondo_cancellabile) · [vendite.fn_reset_fondi_fattura](/dbzero/vendite/funzioni/fn_reset_fondi_fattura)
> * I canali: [pagamenti.fn_crea_ente_incasso](/dbzero/pagamenti/funzioni/fn_crea_ente_incasso) · [pagamenti.fn_modifica_ente_incasso](/dbzero/pagamenti/funzioni/fn_modifica_ente_incasso) · [script.fn_check_ente_incasso_ritirabile](/dbzero/script/funzioni/fn_check_ente_incasso_ritirabile) · [pagamenti.trgfn_enti_incasso_emittente](/dbzero/pagamenti/funzioni/trgfn_enti_incasso_emittente) · [pagamenti.trgfn_enti_incasso_guard_identita](/dbzero/pagamenti/funzioni/trgfn_enti_incasso_guard_identita) · [pagamenti.trgfn_enti_incasso_guard_ritiro](/dbzero/pagamenti/funzioni/trgfn_enti_incasso_guard_ritiro) · [pagamenti.trgfn_enti_incasso_guard_centro_interno](/dbzero/pagamenti/funzioni/trgfn_enti_incasso_guard_centro_interno) · [pagamenti.trgfn_centri_riscossione_guard_interno](/dbzero/pagamenti/funzioni/trgfn_centri_riscossione_guard_interno) · [pagamenti.trgfn_enti_incasso_guard_conto_incasso](/dbzero/pagamenti/funzioni/trgfn_enti_incasso_guard_conto_incasso) · [pagamenti.trgfn_enti_incasso_guard_psp](/dbzero/pagamenti/funzioni/trgfn_enti_incasso_guard_psp) · [dbops.trgfn_child_requires_non_obsolete_via_ponte](/dbzero/dbops/funzioni/trgfn_child_requires_non_obsolete_via_ponte) · [anagrafiche.fn_crea_psp](/dbzero/anagrafiche/funzioni/fn_crea_psp) · [anagrafiche.trgfn_psp_guard_enti_incasso_attivi](/dbzero/anagrafiche/funzioni/trgfn_psp_guard_enti_incasso_attivi)
> * Il perimetro e i permessi: [script.trgfn_guard_emittente_scope](/dbzero/script/funzioni/trgfn_guard_emittente_scope) · [script.fn_guard_azione](/dbzero/script/funzioni/fn_guard_azione) · [script.fn_guard_livello_area](/dbzero/script/funzioni/fn_guard_livello_area)
>
> **Vedi anche** — guide correlate:
>
> * [Fatturazione](/guide/fatturazione) — il ciclo della fattura, i lotti, il reset dei fondi
> * [Termini di pagamento](/guide/termini-di-pagamento) — quante rate nascono, e quando scadono
> * [Numerazione dei documenti e codici](/guide/numerazione-documenti-e-codici) — il registro che numera la distinta
> * [Gestione Conti Bancari](/guide/gestione-conti-bancari) — IBAN, legami col conto, mandati SEPA
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — come nasce un PSP
> * [Architettura Permessi e Autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — il permesso nel verbo di scrittura
> * [Tracciamento Processi e Job](/guide/analisi-tracciamento-processi-e-job) — pipeline e task run

---

## Il denaro entra da una distinta e diventa movimento solo registrandola

Quando arriva un pagamento, chi lavora non lo scrive sulla fattura: lo mette in una
**distinta**, un foglio che raccoglie gli importi arrivati insieme. Nella distinta ogni
importo è una **riga**, e la riga dice a quale fattura (e a quale rata) va. Finché la
distinta non viene **registrata**, il denaro è solo dichiarato: la fattura lo mostra «in
lavorazione», ma il suo residuo non cambia. Registrando, ogni riga abbinata diventa un
**movimento** sulla fattura, e quello è il fatto. Il denaro che non si sa ancora a chi
attribuire diventa anche lui un movimento, senza fattura: è arrivato, ed è nostro.

Lo stesso percorso lo fanno anche le distinte che il sistema produce da solo: quelle dei
fondi fattura, dei rimborsi e delle compensazioni. Non c'è un secondo modo di far pagare
una fattura.

```text
centro di riscossione   da dove viene il denaro (banca, posta, cassa, fondo fattura, compensazione)
   └─ canale d'incasso  il canale fisico, e il conto su cui il denaro atterra
        └─ distinta     il foglio: bozza → validata → chiusa
             └─ riga    una somma: fattura, cliente, rata (facoltativa), stato di lavorazione
                  └─ movimento   il fatto registrato (sulla fattura, o da attribuire), uno per riga
```

```mermaid
flowchart LR
  A[Operatore<br/>distinta manuale] --> D[Distinta]
  B[Giro dei fondi fattura] --> D
  C[Conferma di una sistemazione] --> D
  D --> R[Righe abbinate<br/>a fattura e rata]
  R -->|registrazione| M[Movimenti<br/>sulla fattura]
  M --> S[Saldi di fattura e rata]
```

Per chi sviluppa: la distinta è
[pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili), le righe
[pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe), i
movimenti [pagamenti.vendite_movimenti](/dbzero/pagamenti/tabelle/vendite_movimenti). Un
movimento nomina la sua riga, e una riga genera al più un movimento.

⚠️ **Che cosa oggi non copre.** L'import automatico di un file della banca non esiste: le
distinte di oggi le scrive una persona o le produce il sistema. Lo stato `IMPORTATA`, sulla
distinta e sulla riga, è nel catalogo ma non ha nessun passaggio verso altri stati.

---

## Il centro dice da dove viene il denaro; due centri non sono cassa

Ogni distinta dice da quale **centro** viene il denaro: banca, posta, cassa. Due centri
sono speciali e li usa solo il sistema: quello del **fondo fattura** e quello della
**compensazione**. Su quei due centri il denaro non entra: si **sposta** da un documento a
un altro. Per questo una distinta compilata a mano non ci nasce (`E_CONTABILE_CENTRO_INTERNO`).

Per questo i saldi danno due risposte diverse:

* «questa fattura è ancora da pagare?» — contano tutti i movimenti, perché un
  trasferimento salda davvero;
* «quanto denaro è **entrato**?» — i due centri interni sono esclusi. È il numero
  `incassato` dei saldi (vedi «I saldi»).

Per chi sviluppa: [pagamenti.centri_riscossione](/dbzero/pagamenti/tabelle/centri_riscossione).
Le bandiere `is_fondo_fattura` e `is_compensazione` sono esclusive, e ciascuna può stare su
un solo centro, acceso o spento. Un centro che ha dei canali non diventa interno
(`E_CENTRO_RISCOSSIONE_CON_CANALI`), e un centro usato da canali, distinte o movimenti non si
spegne.

I centri e i due cataloghi degli stati sono condivisi da tutte le aziende: dal pannello di
configurazione li scrive solo un SUPER_ADMIN.

⚠️ **Che cosa oggi non copre.** Un SUPER_ADMIN può ancora spostare la bandiera del fondo su un
centro senza canali, e cambia all'indietro il calcolo dell'incassato. Un centro usato una volta
non si spegne più, perché la distinta non ha uno stato «spenta» che lo liberi.

---

## Il canale dice su quale conto atterra il denaro, e il conto dice di chi è

Il **canale d'incasso** è la strada fisica del denaro: una filiale bancaria, un ufficio
postale, un PSP. Ogni canale dichiara **su quale conto dell'azienda** atterra il denaro, e
quel conto deve essere registrato per gli incassi. È così che il sistema sa di chi sono
dei soldi che non hanno ancora una fattura: l'ha deciso il cliente scegliendo su quale
conto pagare, e due aziende non incassano sullo stesso conto.

Le regole del canale:

* **l'azienda del canale viene dal conto**: nessuno la sceglie, e il conto deve essere di una
  nostra azienda (`E_ENTE_INCASSO_CONTO_NON_DI_EMITTENTE`). La filiale è quella del conto. Il
  codice è unico dentro l'azienda: due aziende possono avere un canale con lo stesso codice;
* il canale ha sempre il suo centro, e non può essere uno dei due interni
  (`E_ENTE_INCASSO_CENTRO_INTERNO`): da un canale arriva denaro vero;
* un canale `PSP` nomina un soggetto che sia davvero un PSP censito, e un canale in uso
  vuole il PSP acceso. Solo un canale `PSP` nomina un prestatore. Un PSP con canali in uso non
  si spegne: prima si ritirano i canali;
* su un conto ritirato non nasce un canale nuovo e non se ne sposta uno; i canali che ci
  sono già si modificano;
* il conto del canale si sceglie fra quelli dell'azienda registrati per gli incassi: senza
  un conto così, il canale non si configura. Meglio fermarsi lì che produrre incassi che
  nessuno vede.

### Un canale usato tiene la sua identità, e si ritira

Appena una distinta nomina il canale, in qualunque stato, **conto, centro, tipo e prestatore**
non cambiano più (`E_ENTE_INCASSO_IDENTITA_IMMUTABILE`): le distinte hanno preso da lui
l'azienda e il centro, e direbbero un'altra cosa degli incassi già arrivati. Codice e
descrizione si cambiano sempre. Per un conto nuovo si crea un canale nuovo e si ritira il
vecchio.

Un canale con delle distinte non si spegne: si **ritira**, con la data `obsoleto_dal`. Il
ritiro vuole tre cose:

* nessuna distinta ancora aperta sul canale (`E_ENTE_INCASSO_RITIRO_CON_DISTINTE_APERTE`);
* una data non futura (`E_ENTE_INCASSO_RITIRO_DATA_FUTURA`);
* una data non precedente all'ultima distinta (`E_ENTE_INCASSO_RITIRO_PRIMA_DI_UNA_DISTINTA`).
  Le annullate e le distinte di un ripensamento non contano.

| Su un canale ritirato | |
| --- | --- |
| una distinta nuova, o una spostata lì | no (`E_CATALOGO_OBSOLETO_NUOVA_ISTANZA`) |
| un rimborso che esce da lui | no, stesso codice |
| il ripensamento dei suoi incassi | sì: la distinta nuova tiene il canale di quella che corregge |
| lo spegnimento del suo PSP | sì, se non ha altri canali in uso |

Il ritiro si toglie svuotando la data, se il PSP è acceso.

Il conto, i legami e la loro unicità stanno in
[Gestione Conti Bancari](/guide/gestione-conti-bancari); come nasce un PSP in
[Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici#come-nasce-una-specializzazione).

Per chi sviluppa: [pagamenti.enti_incasso](/dbzero/pagamenti/tabelle/enti_incasso), scritta dai
verbi [fn_crea_ente_incasso](/dbzero/pagamenti/funzioni/fn_crea_ente_incasso) e
[fn_modifica_ente_incasso](/dbzero/pagamenti/funzioni/fn_modifica_ente_incasso); i motivi del
ritiro negato li elenca
[script.fn_check_ente_incasso_ritirabile](/dbzero/script/funzioni/fn_check_ente_incasso_ritirabile).
I guard sono
[trgfn_enti_incasso_guard_identita](/dbzero/pagamenti/funzioni/trgfn_enti_incasso_guard_identita),
[trgfn_enti_incasso_guard_ritiro](/dbzero/pagamenti/funzioni/trgfn_enti_incasso_guard_ritiro),
[trgfn_enti_incasso_guard_conto_incasso](/dbzero/pagamenti/funzioni/trgfn_enti_incasso_guard_conto_incasso)
e [trgfn_enti_incasso_guard_psp](/dbzero/pagamenti/funzioni/trgfn_enti_incasso_guard_psp); il
conto ritirato lo ferma
[dbops.trgfn_child_requires_non_obsolete_via_ponte](/dbzero/dbops/funzioni/trgfn_child_requires_non_obsolete_via_ponte),
il PSP con canali in uso
[anagrafiche.trgfn_psp_guard_enti_incasso_attivi](/dbzero/anagrafiche/funzioni/trgfn_psp_guard_enti_incasso_attivi).
I mandati SEPA ([pagamenti.sepa_mandati](/dbzero/pagamenti/tabelle/sepa_mandati)) poggiano
sullo stesso legame col conto, e li descrive la guida dei conti.

⚠️ **Che cosa oggi non copre.** Il formato del flusso e le regole di abbinamento del canale si
scrivono, ma nessuna funzione li legge: l'import e l'abbinamento automatico non ci sono.

---

## La distinta

### Tre specie: manuale, automatica, generata

Una distinta nasce in uno di tre modi, e il modo è scritto sulla distinta (`origine`):

| Specie | Che cos'è | Totale dichiarato |
| --- | --- | --- |
| **manuale** (`MANUALE`) | il blocco di lavoro di un operatore | facoltativo |
| **automatica** (`AUTOMATICA`) | il file arrivato dal canale | obbligatorio |
| **generata** (`GENERATA`) | la produce il sistema: fondi fattura, rimborsi, compensazioni | vietato: nessuno l'ha dichiarato |

La specie decide che cosa si può fare: solo una manuale torna in bozza dopo la
validazione, solo una manuale si annulla, e solo su una manuale il contenuto si ferma alla
validazione. Le righe di una **generata** le scrive solo il sistema: dicono ciò che dice il loro
atto (il fondo, il rimborso, la compensazione), quindi non si abbinano, non si sospendono e non
si correggono a mano. Si registrano come sono e, se il denaro doveva andare altrove, si
ripensano (`E_RIGA_CONTABILE_DISTINTA_GENERATA`). Le righe di un'**automatica** si abbinano, si
sospendono e si scartano, ma importo, date e riferimento restano quelli del file
(`E_RIGA_CONTABILE_DISTINTA_NON_MANUALE`).

Chi apre una distinta manuale con gli stessi dati di prima (centro, canale, azienda, date,
stato) ritrova la sua: la distinta manuale è **per operatore**, non per giornata, e per
questo non serve un lucchetto fra colleghi.

Una distinta nasce solo in **bozza** o **validata**, e validata solo se è generata (la
distinta del fondo): «ho finito» è il gesto dell'operatore, quindi una manuale nasce in bozza.
Una automatica oggi non nasce: la specie aspetta l'import del file che la riempie. La
distinta da riusare non è mai quella di una sistemazione, né una correzione di prima: sono
documenti propri. La distinta di un ripensamento nasce già validata e si registra subito.

Per chi sviluppa: l'operatore apre la distinta manuale con
[fn_apri_distinta](/dbzero/pagamenti/funzioni/fn_apri_distinta). Quella e la distinta del
fondo nascono dal building block interno
[fn_get_or_create_vendite_contabile](/dbzero/pagamenti/funzioni/fn_get_or_create_vendite_contabile),
che l'applicazione non chiama. Il ripensamento e la sistemazione la scrivono da sé
([fn_ripensa_righe](/dbzero/pagamenti/funzioni/fn_ripensa_righe),
[fn_conferma_sistemazione](/dbzero/pagamenti/funzioni/fn_conferma_sistemazione)). Gli stati in cui
si nasce li dice il catalogo (`nascita_ammessa` di
[vendite_contabili_stati](/dbzero/pagamenti/tabelle/vendite_contabili_stati)); la regola la fa
rispettare [trgfn_vendite_contabili_guard_nascita](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_nascita)
(`E_CONTABILE_NASCITA_NON_AMMESSA`).

### Il codice lo dà il registro dell'azienda, e l'azienda si ricava sempre

Ogni distinta ha un'**azienda emittente**, anche senza canale. Il sistema la ricava in
quest'ordine: quella indicata, quella del lotto da cui nasce, quella del conto del canale,
quella in cui lavora l'operatore. Se nessuna risponde, la distinta non nasce. Un canale
di un'altra azienda viene rifiutato.

Il **codice** (`DIS-<sigla>-<anno>-<numero>`) lo assegna alla nascita il registro delle
distinte di quell'azienda, sulla data contabile. Come funziona il registro lo spiega
[Numerazione dei documenti e codici](/guide/numerazione-documenti-e-codici).

Per chi sviluppa: [fn_get_emittente_distinta](/dbzero/pagamenti/funzioni/fn_get_emittente_distinta),
chiamata da [trgfn_vendite_contabili_emittente](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_emittente);
il numero lo chiede [trgfn_vendite_contabili_gen_codice](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_gen_codice)
a [vendite.fn_assegna_numero_documento](/dbzero/vendite/funzioni/fn_assegna_numero_documento).

Dopo la nascita l'**identità** della distinta non cambia: codice, registro, anno, azienda,
specie, centro e, sulle correzioni di prima, la distinta corretta. La data contabile si può spostare finché la
distinta è in bozza, ma resta nell'anno del suo numero: il numero è del registro di
quell'anno.

Per chi sviluppa: i lucchetti di colonna (`E_CODICE_NON_MODIFICABILE` per il codice,
`E_CONTABILE_IDENTITA_IMMUTABILE` per le altre) e
[trgfn_vendite_contabili_guard_anno](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_anno)
(`E_CONTABILE_ANNO_IMMUTABILE`).

⚠️ **Che cosa oggi non copre.** Se una funzione del proprietario passa già un codice (oggi lo
fanno solo le fixture dei test: l'applicazione la distinta non la scrive), il database lo tiene
così com'è, senza registro né anno.

### Bozza, validata, chiusa — e l'annullo prima della registrazione

```mermaid
stateDiagram-v2
  [*] --> BOZZA
  BOZZA --> VALIDATA : ho finito
  VALIDATA --> BOZZA : solo manuale
  VALIDATA --> CHIUSA : registrazione
  BOZZA --> ANNULLATA : solo manuale
  VALIDATA --> ANNULLATA : solo manuale
  CHIUSA --> [*]
  ANNULLATA --> [*]
```

* In **bozza** si digita, si corregge, si eliminano righe.
* **Validata** vuol dire «ho finito di inserire». Si torna in bozza solo se la distinta è
  manuale.
* **Chiusa** vuol dire registrata: ci si arriva solo registrando, anche a zero righe.
* **Annullata** vuol dire che non è mai successa: si annulla una distinta manuale non ancora
  registrata. Dopo la registrazione non si annulla, si ripensa (vedi «Dopo la
  registrazione»).

Quali passaggi esistono lo dice una matrice in tabella, non il codice. Tre condizioni la
matrice non le può dire, perché dipendono dalla distinta e non dalla coppia di stati:
validare chiede le condizioni del paragrafo dopo; tornare in bozza e annullare sono solo
della manuale. Una quarta la tiene un guard a parte: una distinta si chiude solo
registrandola, con la sua conferma, e nessuna riga resta indietro.

Per chi sviluppa: [vendite_contabili_stati](/dbzero/pagamenti/tabelle/vendite_contabili_stati)
porta `is_final`, `is_registrabile` (da qui si registra), `is_registrata` (la distinta è
registrata: vero solo per la chiusa) e `righe_lavorabili` (le righe sotto questo stato si
lavorano ancora: falso per la chiusa e per l'annullata). La matrice è
[transizioni_stati_contabile](/dbzero/pagamenti/tabelle/transizioni_stati_contabile), la fa
rispettare [trgfn_vendite_contabili_guard_transizione](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_transizione);
le condizioni della specie stanno in
[trgfn_vendite_contabili_guard_validazione](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_validazione),
quelle della chiusura (la conferma, `E_CONTABILE_CHIUSURA_SENZA_CONFERMA`; nessuna riga che la
registrazione porta altrove, `E_CONTABILE_CHIUSURA_CON_RIGHE_PRONTE`) in
[trgfn_vendite_contabili_guard_chiusura](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_chiusura).
Canale e centro della distinta devono coincidere:
[trgfn_vendite_contabili_guard_ente_centro](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_ente_centro).

Una distinta **chiusa** o **annullata** è ferma: nessuna sua colonna cambia più
(`E_CONTABILE_FINALE_IMMUTABILE`), e nessuna distinta si cancella.

Per chi sviluppa: i gesti sono verbi.
[fn_modifica_distinta](/dbzero/pagamenti/funzioni/fn_modifica_distinta) cambia le colonne che
l'operatore compila (date, canale, totale dichiarato) su una manuale in bozza
(`E_CONTABILE_NON_MODIFICABILE` altrimenti);
[fn_cambia_stato_distinta](/dbzero/pagamenti/funzioni/fn_cambia_stato_distinta) valida, riapre
e annulla, e rifiuta la chiusura, che è della registrazione. La distinta ferma la tiene
[trgfn_vendite_contabili_guard_finale](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_finale).

### Validare è dire «ho finito»: la quadratura e le righe guardate

Si valida quando ogni riga è stata guardata. Il database lo rifiuta, e dice perché, in due
casi:

* resta una riga che nessuno ha ancora lavorato (`DA_ABBINARE`, `IMPORTATA`);
* è stato dichiarato un totale, e la somma delle righe non torna.

Nella **quadratura** contano tutte le righe, anche le scartate: una riga scartata è denaro
arrivato che non è nostro, e il totale dichiarato dice «ho letto tutto ciò che c'era», non
«è tutto nostro». Una riga eliminata in bozza invece non è mai esistita.

Da validata, su una distinta manuale, il **contenuto è fermo**: niente righe nuove, niente
modifiche a importi e date, niente eliminazioni, finché non si torna in bozza. Le
**decisioni** restano libere: abbinare, sospendere, scartare.

Per chi sviluppa: il predicato è [script.fn_check_contabile_validabile](/dbzero/script/funzioni/fn_check_contabile_validabile),
lo stesso che il backend legge per spegnere il pulsante col motivo.

### Registrare è irreversibile, e dichiara la propria portata

Registrare trasforma in movimenti le righe della distinta e la chiude, sempre. Si registra
solo una distinta validata, e la registrazione è tutto o niente:

* la quadratura col totale dichiarato si ricontrolla;
* chi registra **dichiara** che cosa aveva davanti, in due coppie: quante righe abbinate e
  per che totale, quante sospese e per che totale. La dichiarazione è obbligatoria: se nel
  frattempo la distinta è cambiata, la registrazione viene rifiutata prima di scrivere
  (`E_CONTABILE_DICHIARAZIONE_NON_CORRISPONDE`);
* una riga abbinata senza fattura o senza cliente blocca tutto, con l'elenco delle righe;
* ogni riga **abbinata** diventa un movimento sulla sua fattura (`POSTATA`);
* ogni riga **sospesa** diventa un movimento **da attribuire**, senza fattura né cliente
  (`DA_ATTRIBUIRE`): il denaro è entrato, e resta nell'elenco degli incassi da risolvere;
* le righe **scartate** restano dove sono, contate a parte: non sono nostre, e non diventano
  movimento;
* «niente da registrare» non è un errore: una distinta di sole scartate, o vuota, si chiude
  con l'esito `NULLA_DA_POSTARE`.

Registrare chiede il permesso `registra_distinta`, e lo chiede il database nella prima riga:
chi non ce l'ha riceve `E_PERMESSO_NEGATO`. Una distinta fuori dal perimetro di chi agisce
«non c'è» (`E_CONTABILE_NON_TROVATA`).

Il movimento è un **fatto**: una volta scritto non cambia e non si cancella, nemmeno da un
processo di sistema (`E_MOVIMENTO_IMMUTABILE`). Porta la data del giorno in cui si registra.

Per chi sviluppa: il verbo è [fn_posta_contabile](/dbzero/pagamenti/funzioni/fn_posta_contabile),
che fa la porta (permesso, dichiarazione, perimetro) e affida il lavoro al nucleo
[fn_registra_distinta_interna](/dbzero/pagamenti/funzioni/fn_registra_distinta_interna), che
l'applicazione non esegue. Il nucleo blocca la distinta e le sue righe prima di contarle, e
legge dal catalogo dove va ogni riga (`codice_interno_alla_registrazione`, `ha_movimento`,
`richiede_abbinamento` di
[vendite_contabili_righe_stati](/dbzero/pagamenti/tabelle/vendite_contabili_righe_stati)).
Il movimento nasce dalla riga, e
[trgfn_vendite_movimenti_sync_contabile_from_riga](/dbzero/pagamenti/funzioni/trgfn_vendite_movimenti_sync_contabile_from_riga)
gli copia distinta, fattura, cliente, rata e importo, rifiutando un valore diverso passato da
chi scrive; fattura e cliente vuoti li ammette solo se lo stato d'arrivo della riga non li
pretende. Un movimento senza fattura nasce solo da una riga (vincoli di
[vendite_movimenti](/dbzero/pagamenti/tabelle/vendite_movimenti)). Il fatto lo tiene
[trgfn_vendite_movimenti_guard_immutabile](/dbzero/pagamenti/funzioni/trgfn_vendite_movimenti_guard_immutabile);
che una riga in uno stato con movimento abbia davvero il suo, coerente, lo tiene
[trgfn_vendite_contabili_righe_guard_movimento](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_movimento)
(`E_RIGA_CONTABILE_SENZA_MOVIMENTO`).

---

## La riga

### Una riga è metà fatto e metà decisione

Una riga porta due tipi di dati:

* i **fatti** — importo, date di pagamento, valuta e operazione, riferimento del canale —
  dicono che cosa è arrivato;
* le **decisioni** — fattura, cliente, rata, stato, motivo della sospensione — dicono a
  chi lo attribuiamo, e sono il lavoro dell'operatore.

Abbinare una riga non ne cambia l'importo, e quindi non rompe mai la quadratura.
L'importo non è mai zero.

Una riga manuale nasce **già abbinata** a fattura e cliente (la rata è facoltativa). Se chi
digita non sa a chi va il denaro, lo dichiara: la riga nasce `DA_ABBINARE` e va nella coda
da abbinare. Vale lo stesso quando il cliente non si riconosce da solo: la riga resta da
abbinare, e la abbina l'operatore, anche su una distinta arrivata da un file.

Il **cliente** di una riga non si sceglie: è quello della fattura a cui la si abbina, riletto a
ogni abbinamento. Se una fattura ancora in bozza cambia cliente, la registrazione si ferma
(`E_RIGA_CONTABILE_CLIENTE_DIVERSO`) invece di scrivere il denaro sul cliente di prima, e il
rimedio è riabbinare la riga. Gli importi sono in centesimi.

Per chi sviluppa: i gesti sulla riga sono cinque verbi.
[fn_crea_riga_contabile](/dbzero/pagamenti/funzioni/fn_crea_riga_contabile) aggiunge una riga a una manuale in bozza, abbinata se riceve la
fattura e da abbinare se non la riceve; [fn_modifica_riga_contabile](/dbzero/pagamenti/funzioni/fn_modifica_riga_contabile) corregge i fatti;
[fn_abbina_riga_contabile](/dbzero/pagamenti/funzioni/fn_abbina_riga_contabile) scrive destinazione e stato insieme;
[fn_cambia_stato_riga_contabile](/dbzero/pagamenti/funzioni/fn_cambia_stato_riga_contabile) sospende, scarta, riprende e riporta da abbinare;
[fn_elimina_riga_contabile](/dbzero/pagamenti/funzioni/fn_elimina_riga_contabile) spegne la riga. Se una riga si lavora lo dice una check sola,
[fn_check_riga_contabile_lavorabile](/dbzero/script/funzioni/fn_check_riga_contabile_lavorabile), che abbina e cambia stato sollevano; correggere
i fatti chiede anche che la distinta sia compilata a mano e in bozza, e lo dice
[fn_check_riga_contabile_modificabile](/dbzero/script/funzioni/fn_check_riga_contabile_modificabile) (elimina ha la sua). Le mostra
[vw_vendite_contabili_righe_azioni](/dbzero/pagamenti/views/vw_vendite_contabili_righe_azioni).
Il cliente lo tiene
[trgfn_vendite_contabili_righe_guard_cliente](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_cliente).

### Il percorso della riga

```mermaid
stateDiagram-v2
  DA_ABBINARE --> ABBINATA
  DA_ABBINARE --> SOSPESA
  DA_ABBINARE --> SCARTATA
  ABBINATA --> POSTATA : registrazione
  ABBINATA --> SOSPESA
  SOSPESA --> ABBINATA
  SOSPESA --> DA_ABBINARE
  SOSPESA --> SCARTATA
  SOSPESA --> DA_ATTRIBUIRE : registrazione
  SCARTATA --> SOSPESA : riprendi
  POSTATA --> [*]
  DA_ATTRIBUIRE --> [*]
```

| Stato | Vuol dire |
| --- | --- |
| `DA_ABBINARE` | non so ancora a chi va |
| `ABBINATA` | so dove va: fattura e cliente ci sono, è pronta |
| `SOSPESA` | l'ho guardata e c'è un problema, con un motivo |
| `SCARTATA` | denaro arrivato che non è nostro; si riprende portandola a sospesa, finché la distinta non è registrata |
| `POSTATA` | registrata sulla sua fattura |
| `DA_ATTRIBUIRE` | registrata senza fattura: denaro nostro, di un cliente da capire |

Una riga **nasce** solo da abbinare o abbinata: negli altri stati ci si arriva lavorandola. Le
destinazioni di un ripensamento nascono anche sospese o scartate, perché chi ripensa ha già
deciso.

Una riga abbinata non si riporta a «da abbinare»: si riabbina sulla destinazione nuova.

Ogni stato dice che cosa è, e i controlli lo leggono invece dei nomi: se la riga è **pronta**
da registrare, se pretende **fattura e cliente**, se qualcuno l'ha già **lavorata**, se ha
un **movimento**, e in quale stato la porta la registrazione. Per questo una sospesa o una
scartata contano come lavoro fatto, e una da abbinare no.

Per chi sviluppa: [vendite_contabili_righe_stati](/dbzero/pagamenti/tabelle/vendite_contabili_righe_stati)
(`is_postabile`, `richiede_abbinamento`, `lavorata`, `ha_movimento`, `nascita_ammessa`,
`codice_interno_alla_registrazione`; `STORNATA` è ritirata); la nascita la tiene
[trgfn_vendite_contabili_righe_guard_nascita](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_nascita)
(`E_RIGA_CONTABILE_NASCITA_NON_AMMESSA`), la matrice
[transizioni_stati_contabile_riga](/dbzero/pagamenti/tabelle/transizioni_stati_contabile_riga)
fatta rispettare da [trgfn_vendite_contabili_righe_guard_transizione](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_transizione);
fattura e cliente negli stati che li pretendono li chiede
[trgfn_vendite_contabili_righe_guard_stato_dati](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_stato_dati).

### Eliminare non è scartare

Una riga digitata male, su una distinta **manuale in bozza**, si **elimina**: non è un
fatto, è un errore di battitura, e la quadratura torna. Non la si scarta: scartare vuol dire
«denaro arrivato, non nostro», e la riga scartata resta nella quadratura.

Fuori da quel caso nessuna riga si elimina: non sotto una distinta validata, registrata o
generata dal sistema. Il perché di ogni rifiuto lo dice una regola sola, la stessa che
spegne il cestino a video. L'unica eccezione è la cancellazione di un fondo fattura (vedi
«Il fondo fattura»), che toglie le righe del suo atto.

Per chi sviluppa: il predicato è [script.fn_check_riga_contabile_eliminabile](/dbzero/script/funzioni/fn_check_riga_contabile_eliminabile)
(con [script.fn_check_riga_contabile_eliminabile_su_distinta](/dbzero/script/funzioni/fn_check_riga_contabile_eliminabile_su_distinta)),
il guard [trgfn_vendite_contabili_righe_guard_contenuto](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_contenuto).
Lo stato e la specie della distinta, anche fuori dal perimetro di chi scrive, li legge
[script.fn_get_contabile_stato_origine](/dbzero/script/funzioni/fn_get_contabile_stato_origine).

### Sotto una distinta chiusa o annullata le righe si leggono soltanto

Sotto una distinta **chiusa** nessuna riga si tocca: la registrazione le ha portate tutte
dove dovevano andare, e ciò che è registrato non si modifica, si **ripensa** con una distinta
nuova (vedi «Dopo la registrazione»). Non si cambia stato, non si corregge un motivo, non si
sposta una riga dentro o fuori. Sotto una distinta **annullata** vale lo stesso, perché quel
denaro non è mai stato dichiarato.

L'unica scrittura su una riga registrata è l'**esito di una scartata** (vedi «La scartata si
chiude»), e la fa il suo verbo.

Per chi sviluppa: [trgfn_vendite_contabili_righe_guard_distinta_finale](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_distinta_finale)
(`E_RIGA_CONTABILE_DISTINTA_REGISTRATA` sotto la chiusa, `E_RIGA_CONTABILE_DISTINTA_ANNULLATA`
sotto l'annullata); le colonne che scrivono solo i verbi le tiene
[trgfn_vendite_contabili_righe_guard_colonne_verbo](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_colonne_verbo)
(`E_RIGA_CONTABILE_COLONNA_DEL_VERBO`).

---

## La rata

### L'incasso si aggancia alla rata, e il piano non si tocca

Una fattura si paga in una o più **rate**, ognuna con la sua data. Quante sono e quando
scadono lo decide il termine di pagamento: vedi
[Termini di pagamento](/guide/termini-di-pagamento). Una nota di credito ha una rata sola,
negativa.

L'aggancio fra incasso e rata sta sulla **riga**: chi paga due rate con un bonifico solo fa
due righe, come le racconta la banca. Il piano rate non viene mai toccato: che una rata sia
pagata si **calcola**, non si scrive. La rata resta facoltativa: una riga può saldare la
fattura senza nominare una rata, e la riga di un fondo fattura lo fa sempre.

Per chi sviluppa: [vendite.fatture_scadenze](/dbzero/vendite/tabelle/fatture_scadenze),
generata da [vendite.fn_genera_scadenze_fattura](/dbzero/vendite/funzioni/fn_genera_scadenze_fattura)
e congelata oltre la soglia fiscale del documento; l'elenco delle rate è
[vendite.vw_fatture_scadenze_lista](/dbzero/vendite/views/vw_fatture_scadenze_lista).

### La coerenza si rifiuta, la capienza si segnala e si forza

Quando si abbina un incasso il database fa due domande, e risponde in modo opposto:

|              | Domanda                             | Che cosa fa                                                         |
| ------------ | ----------------------------------- | ------------------------------------------------------------------- |
| **Coerenza** | «questa rata è di questa fattura?»  | **rifiuta**: è un errore logico, nessun cliente può provocarlo      |
| **Capienza** | «c'è ancora spazio?»                | **segnala**: che un cliente paghi due volte è un fatto del mondo    |

La regola della capienza è una sola, per fatture e note di credito: un movimento normale
**riduce** ciò che resta e **al massimo lo azzera**. Ciò che resta è quello della rata, se la riga
la indica; senza rata, quello del documento. Tutto il resto — pagare una rata già saldata, pagare più del dovuto, pagare una nota di credito invece di rimborsarla,
correggere un incasso su una rata piena — si segnala.

Segnalare vuol dire chiedere: il primo tentativo è rifiutato coi numeri («restano 40,
questo importo è 90»); chi conferma scrive lo stesso, e sulla riga resta il segno della
**forzatura**, con un motivo facoltativo. Nessun permesso: l'operatore non è mai bloccato.
Una forzatura senza un elenco però è un modo per nascondere, e l'elenco c'è:
[vw_rate_fuori_capienza](/dbzero/pagamenti/views/vw_rate_fuori_capienza) mostra le rate
uscite dalla banda, in un verso o nell'altro.

La forzatura vale per la scrittura che la dichiara. Se poi l'importo cambia, o la riga si
riabbina, senza dichiararla di nuovo, cade, e lo spazio si chiede da capo: una riga forzata una
volta non accetta un importo qualunque.

Chi abbina denaro alla stessa fattura nello stesso momento si mette in fila: il secondo legge lo
spazio che il primo ha lasciato.

Lo stesso doppio tempo vale quando la riga nasce, quando la si modifica e nelle destinazioni
di un ripensamento. Lo storno di un ripensamento non fa la domanda: riporta indietro ciò che
era già registrato. Non la fanno nemmeno, senza rata, le righe che il sistema scrive sotto una
distinta generata: portano l'importo del loro atto.

In un ripensamento con più destinazioni si forzano solo quelle che non ci stanno: il database
le nomina tutte, una per una, e la forzatura resta scritta su quelle e non sulle altre.

Per chi sviluppa: [trgfn_vendite_contabili_righe_guard_rata](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_rata),
con la coerenza in [script.fn_check_scadenza_di_fattura](/dbzero/script/funzioni/fn_check_scadenza_di_fattura).
La fila la tiene [fn_prendi_lucchetti_fatture](/dbzero/pagamenti/funzioni/fn_prendi_lucchetti_fatture), interna.
Chi crea più righe in un giro solo chiama prima
[fn_prenota_fatture_distinta](/dbzero/pagamenti/funzioni/fn_prenota_fatture_distinta), nella stessa transazione:
prende la distinta e mette in fila tutte le fatture insieme. Senza, due giri con le stesse fatture
in ordine diverso si fermano a vicenda, e il database ne annulla uno.
Lo spazio lo legge dal nucleo dei saldi, escludendo la riga stessa: sono i numeri che il
picker mostra. La regola è una sola,
[fn_check_importo_in_capienza](/dbzero/script/funzioni/fn_check_importo_in_capienza), e per il
ripensamento la annuncia
[fn_get_ripensamento_fuori_capienza](/dbzero/pagamenti/funzioni/fn_get_ripensamento_fuori_capienza).

⚠️ **Che cosa oggi non copre.**

* Il controllo si fa solo sulle righe pronte: una sospesa non occupa spazio.
* Una rata di una fattura ancora in bozza si abbina.

### Gli incassi senza rata si imputano per scadenza

Un incasso registrato «sulla fattura, senza rata» non si perde fra le rate: il calcolo lo
**imputa** alle rate in ordine di scadenza, fino a riempirle, e l'ultima assorbe l'eccesso.
Nessuno scrive niente sulle righe: è un calcolo, come lo stato della rata. Così la somma dei
saldi delle rate è il saldo del documento, e il guard di capienza vede lo spazio che il
documento conosce.

L'ordine dei fatti conta: un acconto senza rata già imputato alla prima rata ne occupa lo
spazio, e una riga diretta su quella rata che arriva dopo trova quel che resta.

Un importo **nel verso opposto** (un rimborso, una compensazione) fa la strada contraria: toglie
prima l'eccesso dalle rate pagate oltre il dovuto, cominciando dalla più vecchia, e solo ciò che
avanza va sulla prima rata. Se il cliente ha pagato due volte la seconda rata e gliela si
rimborsa, torna in pari la seconda, e la prima non si muove. Vale già quando il rimborso è solo
dichiarato.

⚠️ **Che cosa oggi non copre.**

* Un documento a totale zero non ha rate: lì la somma delle rate e il saldo del documento
  non coincidono.

---

## I saldi: tre numeri

Su una fattura, e su ogni sua rata, il sistema risponde con tre numeri:

| Numero | Domanda |
| --- | --- |
| `saldo` | quanto resta da registrare (il totale meno i movimenti) |
| `in_lavorazione` | quanto è già dichiarato su righe pronte, in distinte non ancora registrate |
| `incassato` | quanto dei movimenti è denaro davvero entrato (i centri interni sono esclusi) |

Una riga pronta conta come «in lavorazione» da subito, anche in bozza; diventa saldo solo
quando la distinta è registrata. Conta anche la riga che sta sulla distinta di un'altra azienda,
se è sulla mia fattura. Chi corregge una riga può chiedere i numeri **senza** quella
riga: «quanto c'era prima di me».

Per chi sviluppa:

* che cosa è registrato, che cosa è cassa e che cosa è in lavorazione è scritto una volta, in
  [fn_get_importi_fatture](/dbzero/pagamenti/funzioni/fn_get_importi_fatture) e
  [fn_get_righe_in_lavorazione](/dbzero/pagamenti/funzioni/fn_get_righe_in_lavorazione): rata e
  documento sommano le stesse righe;
* documento: il nucleo per insiemi [fn_get_saldi_fatture](/dbzero/pagamenti/funzioni/fn_get_saldi_fatture),
  con la porta a un documento [fn_get_saldo_fattura](/dbzero/pagamenti/funzioni/fn_get_saldo_fattura)
  e il solo dichiarato in [fn_get_saldo_fattura_contabili](/dbzero/pagamenti/funzioni/fn_get_saldo_fattura_contabili);
* rate: il nucleo per insiemi [fn_get_saldi_rate](/dbzero/pagamenti/funzioni/fn_get_saldi_rate),
  con la porta a una rata [fn_get_saldo_rata](/dbzero/pagamenti/funzioni/fn_get_saldo_rata) e
  quella a tutte le rate visibili [vw_saldi_rate](/dbzero/pagamenti/views/vw_saldi_rate).
  Lo scadenzario legge [vendite.vw_fatture_scadenze_lista](/dbzero/vendite/views/vw_fatture_scadenze_lista)
  e chiede al nucleo i saldi delle sole rate che filtra, non a `vw_saldi_rate`.

⚠️ **Che cosa oggi non copre.**

* Con la veste del cliente `in_lavorazione` è sempre zero: il cliente vede i movimenti delle sue
  fatture, non le righe delle distinte. Non vuol dire «niente in arrivo», e non gli si mostra.

**Che cosa legge il cliente.** Nell'area clienti il cliente legge residuo e rate delle sue fatture inviate dagli
stessi due nuclei, senza un conto suo. Lì sta anche la regola di «scaduto» — una rata con un residuo e la scadenza
passata — in [shop.fn_fatture_rate](/dbzero/shop/funzioni/fn_fatture_rate), e la divisione fra denaro arrivato e
altri regolamenti (fondo, compensazione), che segue la stessa regola di «cassa» di `fn_get_importi_fatture`. Le
pagine sono in [Negozio dell'area clienti](negozio-area-clienti.md).

---

## Dopo la registrazione

### Una riga registrata non si modifica: si ripensa

Una riga registrata è un fatto, e i fatti non si cambiano. Se si scopre che il denaro andava
su un'altra fattura, che una parte era di un altro cliente, che il denaro da attribuire è di
qualcuno, o che una riga scartata era nostra, la riga si **ripensa**: si dice dove va davvero
quel denaro, in una o più **destinazioni**, e la somma delle destinazioni è l'importo della
riga.

| Destinazione | Che cosa diventa |
| --- | --- |
| una **fattura** | una riga abbinata a quella fattura, col suo cliente (e la rata, se la si sceglie) |
| **da attribuire** | una riga sospesa, col motivo: registrata, resta denaro nostro da capire |
| **non nostra** | una riga scartata: il denaro va restituito o spiegato |

Il ripensamento è **una distinta nuova**, generata e registrata nello stesso gesto:

* per ogni riga che aveva un movimento nasce lo **storno**: gli stessi fatti, l'importo
  opposto, la fattura di prima. Registrato, toglie il movimento di prima dal saldo;
* per ogni destinazione nasce una riga nuova, che registrata diventa il suo movimento;
* la distinta nuova dice da quale distinta nasce e perché (il motivo è obbligatorio), e ogni
  riga nuova dice quale riga ripensa.

Così il denaro di una riga resta sempre quello: originale, storno e destinazioni sommano
l'importo di partenza, e i saldi delle fatture si spostano di conseguenza. La riga di prima
resta com'era, ripensata una volta sola: se serve un altro cambio, si ripensano le sue
destinazioni. Uno storno non si ripensa. Tutto si controlla prima di scrivere: una
destinazione di segno opposto, o una somma che non torna, rifiutano tutto
(`E_RIGA_CONTABILE_RIPENSAMENTO_NON_QUADRA`); una riga che non si può ripensare lo dice col
motivo (`E_RIGA_CONTABILE_NON_RIPENSABILE`).

Più righe della stessa distinta si ripensano insieme, e così si scambiano due incassi finiti
ciascuno sulla fattura dell'altro: prima si toglie tutto, poi si rimette al posto giusto, e
nessuna delle due rate risulta piena.

Il gesto chiede il permesso `registra_distinta`, come la registrazione: muove denaro.

Per chi sviluppa: [fn_ripensa_righe](/dbzero/pagamenti/funzioni/fn_ripensa_righe), che
registra la distinta nuova col nucleo
[fn_registra_distinta_interna](/dbzero/pagamenti/funzioni/fn_registra_distinta_interna). Le
righe nuove portano `ripensa_riga_id` e `ruolo_ripensamento` (`STORNO`, `DESTINAZIONE`); uno
storno per riga, per vincolo. Lo storno nasce nello stato che alla registrazione torna a
quello dell'originale, letto dal catalogo.

### La scartata si chiude, e il denaro da attribuire si risolve

Dopo la registrazione restano due cose da fare, e un elenco le mostra:

* il denaro **da attribuire**: registrato, nostro, ma senza fattura. Si risolve ripensandolo
  verso la fattura giusta;
* il denaro **non nostro** (le scartate): si risolve dicendo com'è finito, **restituito** o
  **spiegato**, con una nota. L'esito si scrive una volta sola, con la data e chi l'ha
  scritto, e la riga esce dall'elenco; lo stato della riga non cambia. Se invece la scartata
  era nostra, la si ripensa.

Una riga ripensata esce dall'elenco, e ci entrano le sue destinazioni ancora aperte. Gli storni
non ci sono mai.

Per chi sviluppa: l'elenco è [vw_incassi_da_risolvere](/dbzero/pagamenti/views/vw_incassi_da_risolvere)
(`situazione` `DA_ATTRIBUIRE` o `NON_NOSTRO`), che l'applicazione legge soltanto; l'esito lo
scrive [fn_chiudi_scartata](/dbzero/pagamenti/funzioni/fn_chiudi_scartata)
(`E_RIGA_CONTABILE_SCARTO_NON_CHIUDIBILE` sulle righe che non lo ammettono), con permesso
`registra_distinta`. Se una riga si ripensa e se il suo scarto si chiude lo dicono due check,
[fn_check_riga_ripensabile](/dbzero/script/funzioni/fn_check_riga_ripensabile) e
[fn_check_scarto_chiudibile](/dbzero/script/funzioni/fn_check_scarto_chiudibile): i due verbi
ne sollevano il primo motivo, l'elenco tiene solo le righe che si ripensano, e
[vw_vendite_contabili_righe_azioni](/dbzero/pagamenti/views/vw_vendite_contabili_righe_azioni)
porta il motivo di ognuno dei due gesti, riga per riga, per spegnere il pulsante col perché.

⚠️ **Che cosa oggi non copre.** Le distinte di correzione nate prima del ripensamento restano
com'erano: si leggono, e la loro distinta corretta resta scritta sulla testata.

---

## Le eccedenze: un elenco e un registro

Capita che su un documento entri **più denaro del dovuto**: un cliente paga due volte, paga
un importo tondo, o riceve una nota di credito dopo aver già saldato. Quel credito è suo, e
qualcuno deve decidere che farne. Le due metà sono:

* **l'elenco** ([vw_eccedenze_da_sistemare](/dbzero/pagamenti/views/vw_eccedenze_da_sistemare)):
  i documenti il cui residuo ha cambiato segno, o che hanno un residuo su un totale a zero,
  raggruppati per cliente e azienda, col verso
  scritto (`chi_e_in_credito`: di solito il cliente, l'azienda su una nota di credito
  rimborsata in eccesso). Sbagliare il verso vorrebbe dire rimborsare denaro da incassare;
* **il registro** ([pagamenti.sistemazioni](/dbzero/pagamenti/tabelle/sistemazioni)): ogni
  decisione, per quanto, su quali documenti, quando e da chi.

| Si sceglie        | Che cosa succede                                                                    |
| ----------------- | ----------------------------------------------------------------------------------- |
| **Riporto**       | il credito scala il totale di un'altra fattura del cliente, ancora modificabile     |
| **Rimborso**      | il denaro esce da un canale dell'azienda: nasce una distinta con l'importo opposto  |
| **Compensazione** | il credito di un documento copre il debito di un altro dello stesso cliente         |

Nessuna strada è una macchina nuova: il riporto usa i fondi fattura, rimborso e compensazione
le distinte, con la stessa registrazione degli incassi.

Il giro:

```text
l'elenco mostra un'eccedenza
   → una persona sceglie che farne          (nessun automatismo decide)
   → la decisione si registra in bozza
   → alla conferma nasce il documento       (un fondo, oppure una distinta generata)
   → registrando quel documento il denaro si muove, e la riga esce dall'elenco da sola
```

* Si può sistemare anche **una parte**: su un documento possono esserci più sistemazioni.
* L'elenco dice anche quanta eccedenza è **ancora disponibile**: quella che nessuna decisione
  confermata ha già impegnato, in attesa della registrazione.
* Accanto a ogni documento c'è la **posizione netta** del cliente con quell'azienda: positiva se
  è a suo credito, negativa se è a suo debito.
* La verifica si fa **alla conferma**, non alla decisione, e guarda la parte **ancora
  disponibile**: lo stesso credito non si usa due volte, nemmeno se due persone confermano nello
  stesso momento.
* I due documenti sono dello stesso cliente, della stessa azienda e nella **stessa valuta**.
  L'importo si scrive sempre positivo: il verso lo dà il documento di partenza.
* **Annullare non è cancellare**: l'atto annullato resta a registro, con la sua ragione. Un
  atto in bozza si annulla; uno confermato no, con un'eccezione: il **riporto** confermato si
  annulla, e il suo fondo cade con lui (vedi «Il fondo fattura»). Un rimborso o una
  compensazione confermati si rimediano ripensando le righe della loro distinta.

### Il riporto: che cosa cambia sulla fattura che lo riceve

Alla conferma il credito si vede subito sulla fattura di destinazione: il suo **totale a pagare**
scende e il **piano rate** si rifà sul totale nuovo. Annullando il riporto tornano tutti e due
com'erano.

* La fattura di destinazione dev'essere **ancora modificabile**. Se è già un documento fiscale
  definitivo la conferma rifiuta, e la strada è la compensazione. Rifiuta anche una fattura
  **in correzione** (`E_CORREZIONE_GIA_APERTA`): è in bozza, ma ha già il suo numero.
* Se in credito è l'**azienda** (una nota di credito rimborsata più del dovuto), il verso è l'opposto:
  il totale a pagare della destinazione **sale**.
* Il credito **può superare** il totale: la fattura resta una fattura, con un totale a pagare
  negativo e una sola rata di credito.
* Se una rata della destinazione ha già un incasso, il piano non si può rifare e la conferma
  rifiuta. Lo stesso vale per l'annullo.
* Una fattura i cui totali non sono ancora stati calcolati riceve il credito lo stesso: lo
  conterà il suo lotto.
* Se dopo la conferma l'eccedenza sparisce per un'altra strada (l'incasso in più viene ripensato),
  il riporto **resta**. Registrandolo, il documento di partenza torna a debito, e quel debito si
  vede. Lo disfa solo chi annulla la sistemazione.
* La distinta del trasferimento porta il giorno della conferma. I riporti confermati lo stesso
  giorno stanno nella stessa distinta.

### La compensazione: deve starci

La compensazione copre il debito di un altro documento, e non può coprirne più di quanto ne resti.
Se l'importo supera il residuo della destinazione, o il documento non ha niente da coprire, la
conferma rifiuta. A differenza di un incasso qui non si forza: non è un fatto avvenuto fuori, è una
scelta, e si registra un atto più piccolo.

Per chi sviluppa: la regola dell'eccedenza, il verso e la parte disponibile stanno in
[fn_get_eccedenze_fatture](/dbzero/pagamenti/funzioni/fn_get_eccedenze_fatture); l'atto nasce in bozza da [fn_crea_sistemazione](/dbzero/pagamenti/funzioni/fn_crea_sistemazione),
che prende azienda e cliente dalla fattura di partenza e risponde `E_FATTURA_NON_TROVATA`
fuori dal perimetro; la conferma è [fn_conferma_sistemazione](/dbzero/pagamenti/funzioni/fn_conferma_sistemazione)
(il rimborso chiede il canale da cui esce il denaro; la compensazione, senza canale, va sul
centro della compensazione); l'annullo è [fn_annulla_sistemazione](/dbzero/pagamenti/funzioni/fn_annulla_sistemazione).
Tutti e tre chiedono il livello `TUTTO` sull'area `pagamenti`; conferma e annullo rispondono
`E_SISTEMAZIONE_NON_TROVATA` fuori dal perimetro. I rifiuti della conferma:
`E_SISTEMAZIONE_ECCEDENZA_INSUFFICIENTE`, `E_SISTEMAZIONE_DESTINAZIONE_CONGELATA`,
`E_SISTEMAZIONE_DESTINAZIONE_NON_CAPIENTE`, `E_SCADENZE_RATE_IMPEGNATE`; le valute diverse si fermano
già alla nascita dell'atto, con `E_SISTEMAZIONE_VALUTE_DIVERSE`. Totale e rate della destinazione li
rifà [vendite.fn_riallinea_figlia_fondo](/dbzero/vendite/funzioni/fn_riallinea_figlia_fondo),
riservata al proprietario. I guard dell'atto sono
[trgfn_sistemazioni_guard_transizione](/dbzero/pagamenti/funzioni/trgfn_sistemazioni_guard_transizione),
[trgfn_sistemazioni_guard_atto_terminale](/dbzero/pagamenti/funzioni/trgfn_sistemazioni_guard_atto_terminale)
(l'atto confermato o annullato non si modifica, salvo il varco del riporto) e
[trgfn_sistemazioni_guard_dati](/dbzero/pagamenti/funzioni/trgfn_sistemazioni_guard_dati).
Una distinta nata da una sistemazione non si lega a un lotto:
[trgfn_vendite_contabili_lotti_guard_sistemazione](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_lotti_guard_sistemazione),
che chiede l'atto con [script.fn_get_sistemazione_di_contabile](/dbzero/script/funzioni/fn_get_sistemazione_di_contabile).

⚠️ **Che cosa oggi non copre.**

* Se una fattura ancora in bozza cambia cliente fra la conferma e la registrazione, la distinta
  generata resta ferma finché il cliente non torna quello di prima.
* Un riporto confermato mentre un lotto ricalcola la stessa fattura può essere annullato dal
  database con un errore di blocco reciproco: si ripete il gesto.

---

## Il fondo fattura visto dagli incassi

Un **fondo fattura** riporta un piccolo importo sulla fattura successiva invece di incassarlo
o rimborsarlo da solo. Quando nasce, con quali soglie, e che cosa succede quando un lotto torna
in bozza lo spiegano [Fatturazione](/guide/fatturazione) e la scheda
[vendite.fatture_fondi_fattura_source](/dbzero/vendite/tabelle/fatture_fondi_fattura_source).
Qui conta la parte che passa dagli incassi:

* il trasferimento del fondo è una **distinta generata** sul centro del fondo fattura, già
  validata, con una riga abbinata alla fattura **da cui il fondo nasce** e senza rata: quella
  fattura risulta saldata per trasferimento;
* quando quella riga viene **registrata**, l'atto del fondo diventa `ESEGUITO`: il denaro si è
  mosso. `ESEGUITO` e `ANNULLATO` sono entrambi definitivi, per ragioni opposte — nel primo il
  denaro si è mosso, nel secondo è stato tolto dal tavolo — e un altro esito si ottiene con un
  atto nuovo;
* un fondo nasce anche da una sistemazione con destinazione **riporto**: l'atto è manuale e
  porta il motivo di chi ha deciso;
* se la fattura da cui nasce viene pagata prima del trasferimento, un fondo automatico **cade
  intero**: spariscono la riga della distinta e l'importo sulla fattura che lo aveva ricevuto, e
  l'atto va ad `ANNULLATO` con la ragione. Non cade il fondo di un riporto, e nemmeno quello di una
  fattura già definitiva.

Cancellare un fondo che non è mai diventato un fatto è un gesto con un permesso suo
(`governa_fondo_fattura`). Disfare un riporto si fa annullando la sistemazione, che fa cadere
il fondo con la stessa primitiva, senza chiedere quel permesso. Il criterio di che cosa si può
cancellare è uno solo, e lo condividono il gesto, l'annullo e il reset del lotto. Dopo il gesto e
dopo l'annullo totale e rate della fattura che aveva il fondo si rifanno, con lo stesso rifiuto se
una rata ha già un incasso.

La distinta del fondo è dell'azienda della fattura su cui il fondo è applicato, non di chi
ricalcola la fattura.

Per chi sviluppa: la distinta del fondo la scrive [vendite.fn_sync_contabili_fondo_fattura](/dbzero/vendite/funzioni/fn_sync_contabili_fondo_fattura),
conseguenza del ricalcolo della fattura: gira come proprietario senza un permesso suo, e una
fattura fuori perimetro risponde «non trovata»;
il legame della riga col suo atto (`fondo_source_id`) lo scrive solo lui, alla nascita, e non cambia;
il passaggio a `ESEGUITO` è [trgfn_vendite_contabili_righe_marca_fondo_eseguito](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_marca_fondo_eseguito);
la cancellazione è [vendite.fn_cancella_fondo_fattura](/dbzero/vendite/funzioni/fn_cancella_fondo_fattura),
con la primitiva [vendite.fn_applica_cancellazione_fondo_fattura](/dbzero/vendite/funzioni/fn_applica_cancellazione_fondo_fattura)
(riservata al proprietario) e il criterio [vendite.fn_check_fondo_cancellabile](/dbzero/vendite/funzioni/fn_check_fondo_cancellabile).
La primitiva toglie le righe del suo atto aprendo la porta del guard sul contenuto per
quell'atto soltanto. Il resto della vita del fondo:
[vendite.fn_genera_fondi_fattura_source](/dbzero/vendite/funzioni/fn_genera_fondi_fattura_source),
[vendite.fn_ricalcola_totali_fattura](/dbzero/vendite/funzioni/fn_ricalcola_totali_fattura),
[vendite.fn_reset_fondi_fattura](/dbzero/vendite/funzioni/fn_reset_fondi_fattura),
[vendite.tipi_fondi_fattura](/dbzero/vendite/tabelle/tipi_fondi_fattura),
[anagrafiche.emittenti_fiscali_utilities](/dbzero/anagrafiche/tabelle/emittenti_fiscali_utilities).

---

## Chi vede che cosa, e chi scrive

### Il denaro senza fattura appartiene all'azienda del conto

Un documento dice a quale azienda appartiene, e da lì si decide chi lo vede. Ma mille euro
appena arrivati in banca non hanno ancora una fattura. La risposta è il **conto**: ogni
distinta ha un'azienda emittente, ricavata dal conto del canale (o, senza canale, dal lotto o
da chi lavora), e chi lavora per quell'azienda vede la distinta e le sue righe.

| Che cosa | Chi la vede |
| --- | --- |
| una **distinta**, di canale o generata | chi lavora per la sua azienda emittente |
| le sue **righe**, anche non abbinate | gli stessi |
| una riga abbinata alla **fattura** di un'altra azienda | anche chi ha quella fattura |
| i **movimenti** | chi ha la fattura che il movimento paga, e il cliente di quella fattura |
| un **movimento da attribuire**, senza fattura | chi lavora per l'azienda della sua distinta |
| una **sistemazione** | chi lavora per la sua azienda |

La terza riga è voluta: se una riga finisce per sbaglio sulla distinta dell'azienda sbagliata,
chi possiede la fattura deve vederla, o il suo saldo direbbe che quel denaro non è arrivato
senza modo di scoprire perché.

Due presidi lavorano insieme: il **filtro in lettura** fa sparire ciò che non è proprio (un
silenzio dove serve riservatezza), il **blocco in scrittura** rifiuta di scrivere fuori dal
proprio perimetro con un messaggio (`E_SCOPE_EMITTENTE`, dove serve un rimedio). I lavori di
sistema girano come proprietario delle tabelle e vedono tutto.

Per chi sviluppa: la row security sta su canali, distinte, righe, legami coi lotti, movimenti
e sistemazioni, e risponde alla veste `OPERATORE`; la veste `CLIENTE` legge i soli movimenti delle
sue fatture. Il blocco in scrittura è
[script.trgfn_guard_emittente_scope](/dbzero/script/funzioni/trgfn_guard_emittente_scope) su
distinta, riga (per distinta e per fattura) e movimento (per fattura e per distinta). Lo stesso blocco
lascia passare un cliente dell'area clienti solo dentro un verbo che scrive per lui, come la conferma
di un ordine dal negozio: `pagamenti` non ha verbi così, e il cliente che scrive da sé una di queste
tabelle è rifiutato come un operatore di un'altra azienda. Centri, stati, matrici e mandati SEPA
non hanno row security. Il permesso nel verbo segue
[Architettura Permessi e Autorizzazioni](/guide/architettura-permessi-e-autorizzazioni).

### Una scrittura, un verbo: l'applicazione non scrive le tabelle da sola

`pagamenti` segue il modello «una scrittura = un verbo». I fatti (i movimenti e gli
atti di sistemazione), le matrici e i cataloghi degli stati, i centri, i mandati SEPA, la
testata delle distinte, i loro legami coi lotti e le loro righe si scrivono solo dai verbi e dai
processi, e così i canali.

| Verbo con guard | Permesso |
| --- | --- |
| [fn_posta_contabile](/dbzero/pagamenti/funzioni/fn_posta_contabile) — la registrazione | l'azione `registra_distinta` ([script.fn_guard_azione](/dbzero/script/funzioni/fn_guard_azione)) |
| [fn_ripensa_righe](/dbzero/pagamenti/funzioni/fn_ripensa_righe) — il ripensamento | l'azione `registra_distinta` |
| [fn_chiudi_scartata](/dbzero/pagamenti/funzioni/fn_chiudi_scartata) — l'esito della scartata | l'azione `registra_distinta` |
| [fn_crea_sistemazione](/dbzero/pagamenti/funzioni/fn_crea_sistemazione) — l'atto in bozza | il livello `TUTTO` sull'area `pagamenti` ([script.fn_guard_livello_area](/dbzero/script/funzioni/fn_guard_livello_area)) |
| [fn_conferma_sistemazione](/dbzero/pagamenti/funzioni/fn_conferma_sistemazione) — la conferma | il livello `TUTTO` sull'area `pagamenti` |
| [fn_annulla_sistemazione](/dbzero/pagamenti/funzioni/fn_annulla_sistemazione) — l'annullo | il livello `TUTTO` sull'area `pagamenti` |
| [fn_apri_distinta](/dbzero/pagamenti/funzioni/fn_apri_distinta) — la distinta manuale | il livello `TUTTO` sull'area `pagamenti` |
| [fn_modifica_distinta](/dbzero/pagamenti/funzioni/fn_modifica_distinta) — la testata in bozza | il livello `TUTTO` sull'area `pagamenti` |
| [fn_cambia_stato_distinta](/dbzero/pagamenti/funzioni/fn_cambia_stato_distinta) — valida, riapri, annulla | il livello `TUTTO` sull'area `pagamenti` |
| [fn_crea_riga_contabile](/dbzero/pagamenti/funzioni/fn_crea_riga_contabile) — una riga nuova in una manuale in bozza | il livello `TUTTO` sull'area `pagamenti` |
| [fn_modifica_riga_contabile](/dbzero/pagamenti/funzioni/fn_modifica_riga_contabile) — i fatti di una riga | il livello `TUTTO` sull'area `pagamenti` |
| [fn_abbina_riga_contabile](/dbzero/pagamenti/funzioni/fn_abbina_riga_contabile) — la fattura, e se serve la rata | il livello `TUTTO` sull'area `pagamenti` |
| [fn_cambia_stato_riga_contabile](/dbzero/pagamenti/funzioni/fn_cambia_stato_riga_contabile) — sospendi, scarta, riprendi, riporta da abbinare | il livello `TUTTO` sull'area `pagamenti` |
| [fn_elimina_riga_contabile](/dbzero/pagamenti/funzioni/fn_elimina_riga_contabile) — la riga digitata male | il livello `TUTTO` sull'area `pagamenti` |
| [fn_prenota_fatture_distinta](/dbzero/pagamenti/funzioni/fn_prenota_fatture_distinta) — la fila per un giro di righe | il livello `TUTTO` sull'area `pagamenti` |
| [fn_crea_ente_incasso](/dbzero/pagamenti/funzioni/fn_crea_ente_incasso) — un canale nuovo | il livello `TUTTO` sull'area `pagamenti` |
| [fn_modifica_ente_incasso](/dbzero/pagamenti/funzioni/fn_modifica_ente_incasso) — il canale, ritiro compreso | il livello `TUTTO` sull'area `pagamenti` |

A queste si aggiunge, fuori schema, [vendite.fn_cancella_fondo_fattura](/dbzero/vendite/funzioni/fn_cancella_fondo_fattura)
(l'azione `governa_fondo_fattura`). La distinta del fondo la scrive
[vendite.fn_sync_contabili_fondo_fattura](/dbzero/vendite/funzioni/fn_sync_contabili_fondo_fattura),
che non ha un permesso suo: è una conseguenza del ricalcolo della fattura.

Ogni verbo rimette da sé il perimetro dell'azienda: gira come proprietario, che la row
security non filtra, e una distinta, una fattura o un atto di un'altra azienda rispondono
«non trovato», come rispondeva il filtro. L'atto di sistemazione prende l'azienda e il cliente
dalla fattura di partenza: chi lo crea non li sceglie.

**Le tabelle in sola lettura** per l'applicazione: `vendite_movimenti`, `sistemazioni`,
`transizioni_stati_contabile`, `transizioni_stati_contabile_riga`, `vendite_contabili_stati`,
`vendite_contabili_righe_stati`, `centri_riscossione`, `sepa_mandati`, `vendite_contabili`,
`vendite_contabili_lotti`, `vendite_contabili_righe`, `enti_incasso`; la vista `vw_incassi_da_risolvere`. Il building block della
nascita della distinta, quello che ne ricava l'azienda, il nucleo della registrazione e i tre
dei verbi della riga (la riga bloccata, il cliente della fattura, la fila sulle fatture) non sono
eseguibili dall'applicazione: ci si arriva dai verbi.

Una distinta si lega solo a un lotto della sua azienda (`E_CONTABILE_LOTTO_ALTRA_AZIENDA`,
[trgfn_vendite_contabili_lotti_guard_emittente](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_lotti_guard_emittente)).

---

## ⛔ Che cosa non si fa

* ⛔ Non si scrive un movimento a mano, e non lo si cambia: il movimento nasce registrando
  una distinta.
* ⛔ Non si lavora a mano una riga prodotta dal sistema: si registra com'è e, se serve, si ripensa.
* ⛔ Non si corregge l'importo di una riga arrivata da un file: si decide di chi è.
* ⛔ Non si scarta una riga digitata male: si elimina, finché la distinta manuale è in bozza.
* ⛔ Non si modifica né si annulla una distinta registrata, e non si toccano le sue righe: si
  ripensano, con una distinta nuova.
* ⛔ Non si scrive lo stato di una rata: si calcola dai movimenti e dalle righe.
* ⛔ Non si confonde `incassato` con `saldo`: i centri interni spostano denaro, non lo fanno
  entrare.
* ⛔ Non si cancella una sistemazione: si annulla, e l'atto resta a registro.
* ⛔ Non si lega a un lotto una distinta nata da una sistemazione.
* ⛔ Non si ricalcola «la prossima rata» in un posto nuovo: è la prossima per data, e se sono
  tutte passate l'ultima. La regola oggi vive nel frontend, e una seconda copia farebbe dire a
  due schermate cose diverse sullo stesso documento.

---

## Diagrammi ER

```mermaid
erDiagram
    centri_riscossione ||--o{ enti_incasso : "ha canali"
    centri_riscossione ||--o{ vendite_contabili : "classifica"
    enti_incasso ||--o{ vendite_contabili : "canale"
    vendite_contabili_stati ||--o{ vendite_contabili : "stato"
    vendite_contabili ||--o{ vendite_contabili_righe : "contiene"
    vendite_contabili_righe_stati ||--o{ vendite_contabili_righe : "stato"
    vendite_contabili_righe ||--o| vendite_movimenti : "genera"
    fatture_scadenze ||--o{ vendite_contabili_righe : "rata"
    fatture_scadenze ||--o{ vendite_movimenti : "rata"
    vendite_contabili ||--o| vendite_contabili : "corregge (storia)"
    vendite_contabili_righe ||--o{ vendite_contabili_righe : "ripensa"
    vendite_contabili ||--o{ vendite_contabili_lotti : "nata da"
    fatturazione_lotti ||--o{ vendite_contabili_lotti : "include"
    sistemazioni |o--o| vendite_contabili : "genera"
    sistemazioni |o--o| fatture_fondi_fattura_source : "genera"
    fatture_fondi_fattura_source |o--o{ vendite_contabili_righe : "trasferisce"
```

---

{% include-markdown "signature-core.md" %}
