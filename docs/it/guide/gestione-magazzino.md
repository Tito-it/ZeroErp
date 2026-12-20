# Guida — Il magazzino

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> **Destinatari**: analisti funzionali, operatori di magazzino, sviluppatori backend/frontend, DBA
>
> **Vedi anche** — schemi DB:
>
> * [magazzino.magazzini](/dbzero/magazzino/tabelle/magazzini) — il deposito di un'azienda, l'ancora del perimetro
> * [magazzino.ubicazioni](/dbzero/magazzino/tabelle/ubicazioni) — gli scaffali di un magazzino, anche annidati
> * [magazzino.lotti](/dbzero/magazzino/tabelle/lotti) — la partita di merce di un articolo, dell'azienda
> * [magazzino.assets](/dbzero/magazzino/tabelle/assets) — il pezzo con la sua matricola (il seriale), dell'azienda
> * [magazzino.eventi_assets](/dbzero/magazzino/tabelle/eventi_assets) — la vita di un pezzo serializzato
> * [magazzino.causali](/dbzero/magazzino/tabelle/causali) — il perché di un movimento: verso, rettifica, stock negativo
> * [magazzino.movimenti](/dbzero/magazzino/tabelle/movimenti) — il registro: ogni entrata e ogni uscita di merce
> * [magazzino.movimenti_attesi](/dbzero/magazzino/tabelle/movimenti_attesi) — i blocchi: la merce riservata per qualcuno
> * [magazzino.valore_giacenza](/dbzero/magazzino/tabelle/valore_giacenza) — la copia del valore per articolo e magazzino, ricostruibile dal registro
> * [magazzino.inventari](/dbzero/magazzino/tabelle/inventari) e [inventari_righe](/dbzero/magazzino/tabelle/inventari_righe) — la conta
> * [magazzino.rettifiche](/dbzero/magazzino/tabelle/rettifiche) e [rettifiche_righe](/dbzero/magazzino/tabelle/rettifiche_righe) — la correzione a mano
> * [magazzino.trasferimenti](/dbzero/magazzino/tabelle/trasferimenti) e [trasferimenti_righe](/dbzero/magazzino/tabelle/trasferimenti_righe) — lo spostamento fra magazzini o fra scaffali
> * [magazzino.note](/dbzero/magazzino/tabelle/note) — le note del dominio, una partizione per bersaglio: [note_asset](/dbzero/magazzino/tabelle/note_asset), [note_evento_asset](/dbzero/magazzino/tabelle/note_evento_asset), [note_movimento](/dbzero/magazzino/tabelle/note_movimento), [note_inventario](/dbzero/magazzino/tabelle/note_inventario), [note_inventario_riga](/dbzero/magazzino/tabelle/note_inventario_riga), [note_rettifica](/dbzero/magazzino/tabelle/note_rettifica), [note_rettifica_riga](/dbzero/magazzino/tabelle/note_rettifica_riga), [note_trasferimento](/dbzero/magazzino/tabelle/note_trasferimento), [note_trasferimento_riga](/dbzero/magazzino/tabelle/note_trasferimento_riga)
> * [magazzino.vw_giacenza](/dbzero/magazzino/views/vw_giacenza) — la merce che c'è, per posizione
> * [magazzino.vw_giacenza_ubicazione](/dbzero/magazzino/views/vw_giacenza_ubicazione) — la merce che c'è, per scaffale
> * [magazzino.vw_costo_medio](/dbzero/magazzino/views/vw_costo_medio) — il costo medio per articolo e magazzino
> * [magazzino.vw_costo_medio_globale](/dbzero/magazzino/views/vw_costo_medio_globale) — il costo medio di un articolo su tutti i magazzini
> * [magazzino.vw_giacenza_valorizzata](/dbzero/magazzino/views/vw_giacenza_valorizzata) — la giacenza col suo valore
> * [magazzino.vw_disponibilita](/dbzero/magazzino/views/vw_disponibilita) — giacenza e blocchi, per articolo e magazzino
> * [magazzino.vw_disponibilita_articolo](/dbzero/magazzino/views/vw_disponibilita_articolo) — la disponibilità di un articolo su tutti i magazzini
> * [magazzino.vw_note](/dbzero/magazzino/views/vw_note) — le note del dominio, da leggere o stampare
> * [dbops.vw_magazzino_dipendenze_inverse](/dbzero/dbops/views/vw_magazzino_dipendenze_inverse) — la spia: il magazzino non nomina i domini che lo usano
> * [dbops.vw_magazzino_valore_giacenza_divergente](/dbzero/dbops/views/vw_magazzino_valore_giacenza_divergente) — la spia: la copia del valore e il registro dicono lo stesso
> * [dbops.vw_magazzino_movimenti_senza_costo](/dbzero/dbops/views/vw_magazzino_movimenti_senza_costo) — le entrate scritte senza costo
> * [dbops.vw_articoli_a_magazzino_prontezza](/dbzero/dbops/views/vw_articoli_a_magazzino_prontezza) — se esiste almeno un articolo gestito a magazzino
>
> **Vedi anche** — funzioni e trigger DB:
>
> * [magazzino.fn_scrivi_movimento](/dbzero/magazzino/funzioni/fn_scrivi_movimento) — la porta: l'unica scrittura del registro
> * [magazzino.fn_prendi_lucchetti_registro](/dbzero/magazzino/funzioni/fn_prendi_lucchetti_registro) — i lucchetti di un documento, tutti insieme e in un solo ordine
> * [magazzino.fn_storna_movimenti_sorgente](/dbzero/magazzino/funzioni/fn_storna_movimenti_sorgente) — lo storno dei movimenti di un documento
> * [magazzino.fn_ricalcola_valore_giacenza](/dbzero/magazzino/funzioni/fn_ricalcola_valore_giacenza) — la copia del valore riscritta dal registro
> * [magazzino.trgfn_movimenti_guard_verso](/dbzero/magazzino/funzioni/trgfn_movimenti_guard_verso) — il segno della quantità è quello della causale
> * [script.fn_check_riga_magazzino](/dbzero/script/funzioni/fn_check_riga_magazzino) — se una riga è scrivibile a registro: lotto, seriale, scaffale
> * [script.fn_check_disponibilita_uscita](/dbzero/script/funzioni/fn_check_disponibilita_uscita) — se un'uscita trova la merce, e libera dai blocchi altrui
> * [script.fn_check_registro_chiuso](/dbzero/script/funzioni/fn_check_registro_chiuso) — i giorni che un inventario ha già contato
> * [magazzino.fn_apri_blocco](/dbzero/magazzino/funzioni/fn_apri_blocco) — apre un blocco
> * [magazzino.fn_libera_blocco](/dbzero/magazzino/funzioni/fn_libera_blocco) — libera un blocco
> * [magazzino.fn_consuma_blocchi](/dbzero/magazzino/funzioni/fn_consuma_blocchi) — l'uscita verso il beneficiario chiude i suoi blocchi
> * [magazzino.fn_riapri_blocchi_consumati](/dbzero/magazzino/funzioni/fn_riapri_blocchi_consumati) — lo storno di quell'uscita li riapre
> * [magazzino.fn_aggiungi_magazzino](/dbzero/magazzino/funzioni/fn_aggiungi_magazzino), [fn_modifica_magazzino](/dbzero/magazzino/funzioni/fn_modifica_magazzino), [fn_crea_magazzino](/dbzero/magazzino/funzioni/fn_crea_magazzino), [fn_magazzini_colonne_ammesse](/dbzero/magazzino/funzioni/fn_magazzini_colonne_ammesse) — nascita e modifica del magazzino
> * [magazzino.fn_aggiungi_ubicazione](/dbzero/magazzino/funzioni/fn_aggiungi_ubicazione), [fn_modifica_ubicazione](/dbzero/magazzino/funzioni/fn_modifica_ubicazione), [fn_crea_ubicazione](/dbzero/magazzino/funzioni/fn_crea_ubicazione), [fn_ubicazioni_colonne_ammesse](/dbzero/magazzino/funzioni/fn_ubicazioni_colonne_ammesse) — nascita e modifica dell'ubicazione
> * [magazzino.fn_aggiungi_lotto](/dbzero/magazzino/funzioni/fn_aggiungi_lotto), [fn_modifica_lotto](/dbzero/magazzino/funzioni/fn_modifica_lotto), [fn_crea_lotto](/dbzero/magazzino/funzioni/fn_crea_lotto), [fn_lotti_colonne_ammesse](/dbzero/magazzino/funzioni/fn_lotti_colonne_ammesse) — nascita e modifica del lotto
> * [magazzino.fn_aggiungi_asset](/dbzero/magazzino/funzioni/fn_aggiungi_asset), [fn_crea_asset](/dbzero/magazzino/funzioni/fn_crea_asset), [fn_assets_colonne_ammesse](/dbzero/magazzino/funzioni/fn_assets_colonne_ammesse) — nascita del pezzo serializzato
> * [magazzino.trgfn_assets_seriale_normalizzato](/dbzero/magazzino/funzioni/trgfn_assets_seriale_normalizzato) — la matricola in maiuscolo, senza spazi ai lati
> * [magazzino.trgfn_magazzini_guard_usa_ubicazioni](/dbzero/magazzino/funzioni/trgfn_magazzini_guard_usa_ubicazioni) — quando un magazzino può accendere o spegnere gli scaffali
> * [magazzino.trgfn_ubicazioni_guard_parent](/dbzero/magazzino/funzioni/trgfn_ubicazioni_guard_parent) — lo scaffale contenitore è dello stesso magazzino
> * [magazzino.trgfn_magazzini_guard_ritiro](/dbzero/magazzino/funzioni/trgfn_magazzini_guard_ritiro) e [trgfn_ubicazioni_guard_ritiro](/dbzero/magazzino/funzioni/trgfn_ubicazioni_guard_ritiro) — il ritiro di magazzino e scaffale
> * [script.fn_check_magazzino_ritirabile](/dbzero/script/funzioni/fn_check_magazzino_ritirabile) — i motivi per cui un magazzino o uno scaffale non si ritirano
> * [script.fn_magazzino_documenti_aperti](/dbzero/script/funzioni/fn_magazzino_documenti_aperti) — i documenti che possono ancora muovere merce in un magazzino
> * [magazzino.fn_documento_interno_famiglia](/dbzero/magazzino/funzioni/fn_documento_interno_famiglia) — il registro delle tre famiglie di documenti interni
> * [magazzino.fn_documento_interno_transizioni](/dbzero/magazzino/funzioni/fn_documento_interno_transizioni) — la matrice degli stati, in una sede sola
> * [magazzino.fn_documento_interno_colonne_ammesse](/dbzero/magazzino/funzioni/fn_documento_interno_colonne_ammesse) — le colonne che ogni gesto accetta
> * [magazzino.fn_documento_interno_blocca](/dbzero/magazzino/funzioni/fn_documento_interno_blocca) — la testata presa sotto lucchetto, nel perimetro
> * [magazzino.fn_guard_magazzino_nel_perimetro](/dbzero/magazzino/funzioni/fn_guard_magazzino_nel_perimetro) — il magazzino in cui qualcosa nasce è dell'operatore
> * [magazzino.fn_aggiungi_inventario](/dbzero/magazzino/funzioni/fn_aggiungi_inventario), [fn_aggiungi_rettifica](/dbzero/magazzino/funzioni/fn_aggiungi_rettifica), [fn_aggiungi_trasferimento](/dbzero/magazzino/funzioni/fn_aggiungi_trasferimento) — la nascita delle testate
> * [magazzino.fn_aggiungi_riga_inventario](/dbzero/magazzino/funzioni/fn_aggiungi_riga_inventario), [fn_aggiungi_riga_rettifica](/dbzero/magazzino/funzioni/fn_aggiungi_riga_rettifica), [fn_aggiungi_riga_trasferimento](/dbzero/magazzino/funzioni/fn_aggiungi_riga_trasferimento) — la nascita delle righe
> * [magazzino.fn_modifica_documento_interno](/dbzero/magazzino/funzioni/fn_modifica_documento_interno), [fn_modifica_riga_documento_interno](/dbzero/magazzino/funzioni/fn_modifica_riga_documento_interno), [fn_togli_riga_documento_interno](/dbzero/magazzino/funzioni/fn_togli_riga_documento_interno), [fn_elimina_documento_interno](/dbzero/magazzino/funzioni/fn_elimina_documento_interno), [fn_cambia_stato_documento_interno](/dbzero/magazzino/funzioni/fn_cambia_stato_documento_interno) — i verbi comuni alle tre famiglie
> * [magazzino.trgfn_documento_interno_guard_transizione](/dbzero/magazzino/funzioni/trgfn_documento_interno_guard_transizione) — la matrice fatta rispettare dalla tabella
> * [magazzino.trgfn_documento_interno_guard_stato_strada](/dbzero/magazzino/funzioni/trgfn_documento_interno_guard_stato_strada) — «registrato» solo dalla registrazione, si cancella solo una bozza
> * [magazzino.trgfn_documento_interno_righe_guard_testata](/dbzero/magazzino/funzioni/trgfn_documento_interno_righe_guard_testata) — le righe si scrivono solo in bozza
> * [magazzino.trgfn_documento_interno_righe_guard_ubicazione](/dbzero/magazzino/funzioni/trgfn_documento_interno_righe_guard_ubicazione) — lo scaffale di una riga è del magazzino del documento
> * [magazzino.trgfn_trasferimenti_guard_stesso_emittente](/dbzero/magazzino/funzioni/trgfn_trasferimenti_guard_stesso_emittente) — un trasferimento resta dentro un'azienda
> * [magazzino.trgfn_trasferimenti_guard_stesso_magazzino](/dbzero/magazzino/funzioni/trgfn_trasferimenti_guard_stesso_magazzino) — da un magazzino a sé stesso, solo con gli scaffali
> * [magazzino.fn_inventario_piano](/dbzero/magazzino/funzioni/fn_inventario_piano) — il piano dell'inventario: contato, registro, differenza, esito
> * [magazzino.fn_posta_inventario](/dbzero/magazzino/funzioni/fn_posta_inventario), [fn_posta_rettifica](/dbzero/magazzino/funzioni/fn_posta_rettifica), [fn_posta_trasferimento](/dbzero/magazzino/funzioni/fn_posta_trasferimento) — le registrazioni
> * [script.fn_check_documento_interno_registrabile](/dbzero/script/funzioni/fn_check_documento_interno_registrabile) — se un documento interno si può registrare
> * [script.fn_available_actions_documento_interno](/dbzero/script/funzioni/fn_available_actions_documento_interno), [fn_available_actions_inventario](/dbzero/script/funzioni/fn_available_actions_inventario), [fn_available_actions_rettifica](/dbzero/script/funzioni/fn_available_actions_rettifica), [fn_available_actions_trasferimento](/dbzero/script/funzioni/fn_available_actions_trasferimento) — i pulsanti di un documento interno
> * [vendite.fn_posta_ddt](/dbzero/vendite/funzioni/fn_posta_ddt) — la merce della bolla
> * [vendite.fn_posta_reso](/dbzero/vendite/funzioni/fn_posta_reso) — la merce del reso
> * [vendite.fn_annulla_reso](/dbzero/vendite/funzioni/fn_annulla_reso) e [script.fn_check_reso_annullabile](/dbzero/script/funzioni/fn_check_reso_annullabile) — quando un reso si annulla
> * [script.fn_check_ddt_merce](/dbzero/script/funzioni/fn_check_ddt_merce) — se la merce di una bolla si può emettere
> * [script.fn_magazzino_dell_emittente](/dbzero/script/funzioni/fn_magazzino_dell_emittente) — il magazzino che un documento nomina è della sua azienda
> * [script.fn_scope_ef_whitelist_via_magazzino](/dbzero/script/funzioni/fn_scope_ef_whitelist_via_magazzino) — il perimetro di un magazzino, per verbi e guard
> * [script.fn_scope_ef_whitelist_via_asset](/dbzero/script/funzioni/fn_scope_ef_whitelist_via_asset), [via_evento_asset](/dbzero/script/funzioni/fn_scope_ef_whitelist_via_evento_asset), [via_inventario](/dbzero/script/funzioni/fn_scope_ef_whitelist_via_inventario), [via_rettifica](/dbzero/script/funzioni/fn_scope_ef_whitelist_via_rettifica), [via_trasferimento](/dbzero/script/funzioni/fn_scope_ef_whitelist_via_trasferimento) — il perimetro risalito dal figlio: oggi non le chiama nessun verbo né policy, le policy confrontano il perimetro con l'azienda del risolutore. Il lotto di magazzino non ha un adattatore: `via_lotto` è il lotto di fatturazione
> * [script.fn_scope_note_magazzino_ef_perimetro](/dbzero/script/funzioni/fn_scope_note_magazzino_ef_perimetro) — il perimetro delle note
>
> **Vedi anche** — guide correlate:
>
> * [Gestione ddt](/guide/gestione-ddt) — la bolla e il reso, che muovono merce attraverso il magazzino
> * [Architettura Permessi e Autorizzazioni](/guide/architettura-permessi-e-autorizzazioni#74-il-permesso-nel-verbo-di-scrittura) — il permesso nel verbo di scrittura, e il pannello delle causali (§7.5)
> * [Uso di obsoleto](/guide/uso-di-obsoleto) — il ritiro di un'anagrafica con la data `obsoleto_dal`
> * [Gli emittenti fiscali](/guide/emittenti-fiscali) — l'azienda a cui ogni magazzino appartiene
> * [Le unità di misura](/guide/unita-di-misura) — l'unità base in cui il registro conta la merce
> * [Storicizzazione delle tabelle](/guide/storicizzazione-tabelle) — lo storico dei documenti interni
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — come un movimento dice quale operazione l'ha scritto

---

## 1. Che cos'è il magazzino

Il magazzino tiene il conto della merce: **quanta** ce n'è, **dove** sta e **quanto vale**. Lo fa con un
**registro**: ogni volta che la merce entra o esce si scrive un movimento, e tutto il resto (la giacenza, il valore,
la disponibilità) si ricava dalla somma dei movimenti.

Il magazzino è un **servizio per gli altri domini**. Una bolla che spedisce, un reso che rientra, un inventario che
conta: ciascuno scrive la propria registrazione e chiede al magazzino di muovere la merce. Il registro non sa che cosa
sia una bolla e non ne legge le tabelle: sa solo che un movimento arriva da una certa operazione, e quale. Per questo
la registrazione della bolla e quella del reso stanno nel dominio delle vendite, non qui, e nessun oggetto del
magazzino nomina un dominio che lo usa. Lo controlla una spia che deve restare vuota
(`dbops.vw_magazzino_dipendenze_inverse`).

---

## 2. Le anagrafiche

| Anagrafica | Che cos'è | Di chi è |
| --- | --- | --- |
| **magazzino** | un deposito | di un'**azienda** (un emittente fiscale), fin dalla nascita |
| **ubicazione** | uno scaffale, un ripiano, una zona; può contenerne altre | del suo magazzino |
| **lotto** | una partita di merce di un articolo | dell'azienda: si sposta fra i suoi magazzini |
| **seriale** (asset) | un pezzo con la sua matricola | dell'azienda: dove si trova lo dice il registro |
| **causale** | il perché di un movimento: carico, scarico, rettifica, storno | del programma, uguale per tutti |

Che cosa si muove lo dice l'**articolo** del catalogo: se è gestito a magazzino, se vuole il lotto, se vuole il
seriale. Come si muove lo dice il **magazzino**: se usa le ubicazioni, ogni movimento nomina lo scaffale; se non le
usa, nessun movimento può nominarne.

### 2.1 Ciò che è fermo dalla nascita

Ciò che dice **di chi** e **di che cosa** è un'anagrafica non cambia mai: l'azienda del magazzino, il magazzino di
un'ubicazione, l'articolo e l'azienda di un lotto e di un seriale. I codici (del magazzino, del lotto, la matricola)
sono unici dentro l'azienda, non su tutto il sistema: due aziende possono avere ciascuna il suo magazzino «MAG01». La
matricola si salva in maiuscolo e senza spazi ai lati, quindi `sn1` e `SN1` sono lo stesso pezzo.

### 2.2 Gli scaffali si decidono prima della merce

Se un magazzino usa le ubicazioni è la **grana** del suo registro: si sceglie alla nascita e si cambia solo finché il
magazzino non ha mai avuto un movimento. Anche a registro vuoto il cambio si ferma se una bolla di trasferimento è in
viaggio verso quel magazzino (i suoi prelievi dicono già dove va la merce), e, per spegnere gli scaffali, se è aperto
un trasferimento da quel magazzino a sé stesso, che senza scaffali non si registrerebbe più. Le altre bozze non
fermano il cambio: si correggono.

### 2.3 Come finisce un'anagrafica usata

Un'anagrafica che compare in un movimento, in un blocco (anche chiuso) o in un documento non si spegne: lo storico la
nomina. Ognuna ha la sua fine.

| Anagrafica | Come finisce |
| --- | --- |
| **magazzino**, **ubicazione** | si **ritira** con la data `obsoleto_dal`, quando è vuota: saldo zero in ogni posizione, nessun blocco aperto, nessun documento che possa ancora muovere merce lì e, per uno scaffale, nessuno scaffale interno ancora in uso. La data va dal giorno dell'ultimo movimento a oggi: il ritiro non si programma. Da ritirato non entra né esce niente, storni compresi; chi deve correggere toglie la data |
| **lotto** | finisce col suo saldo; può ancora rientrare con un reso |
| **seriale** | finisce col suo stato (dismesso) e con l'evento che lo racconta |
| **causale** | è del programma: ritirarne una è un aggiornamento del programma |

Il magazzino **predefinito** non si ritira e non si spegne, e un magazzino ritirato non diventa predefinito.

---

## 3. Il registro

### 3.1 Una porta sola

La merce entra ed esce da **una porta sola**: la primitiva `magazzino.fn_scrivi_movimento`. Nessuno scrive il
registro direttamente, nemmeno l'applicazione: ci arrivano le **operazioni**, e ogni operazione chiama la porta una
volta per movimento, nella stessa transazione.

```text
operazione (riga di inventario, di rettifica, di trasferimento · prelievo di bolla · rientro di reso)
   └─→ PORTA     fn_scrivi_movimento   (l'unica scrittura: controlla, blocca, valorizza)
          └─→ registro  movimenti
                 ├─→ giacenza       per posizione, per scaffale
                 ├─→ valore         la copia per articolo e magazzino, ricostruibile dal registro
                 │                    └─→ costo medio, giacenza valorizzata
                 └─→ disponibilità  giacenza meno i blocchi
blocchi  movimenti_attesi   (la merce riservata a mano: ciò che i documenti non dicono)
```

La porta, nell'ordine:

1. controlla la causale, il verso e il magazzino;
2. controlla la **riga**: il lotto se l'articolo lo vuole (e mai se non lo vuole), il seriale allo stesso modo, lo
   scaffale se il magazzino usa le ubicazioni; lotto e seriale devono essere dell'articolo, attivi e della stessa
   azienda del magazzino. La regola è una sola (`script.fn_check_riga_magazzino`), e la leggono anche i pulsanti dei
   documenti: un pulsante si spegne per ciò che il registro rifiuterebbe;
3. prende i **lucchetti**;
4. controlla lo storno, la posizione del pezzo serializzato (un seriale non entra dove c'è già e non esce da dove non
   è) e i giorni già contati da un inventario (§6.4);
5. in uscita, controlla che la merce ci sia e che non la tengano i blocchi di altri (§5);
6. valorizza il movimento (§4) e scrive registro e copia del valore in un colpo.

### 3.2 Che cosa dice un movimento

| Che cosa | Significato |
| --- | --- |
| **la sorgente** | quale operazione l'ha scritto, e quale sua riga: obbligatoria, presa da un catalogo, verificata ([Sorgente polimorfa](/guide/sorgente-polimorfa)) |
| **la quantità** | in unità base dell'articolo, col segno: positiva in entrata, negativa in uscita. Il segno è quello della causale, e la tabella rifiuta un movimento che non lo rispetta |
| **la posizione** | magazzino, e dove servono scaffale, lotto, seriale |
| **il valore** | quanto vale la merce che entra o esce (§4) |
| **l'identità** | l'operazione per tranche: la stessa riga non si registra due volte |

### 3.3 Un movimento non si cancella: si storna

Un movimento scritto resta. Per annullare un'operazione si scrive lo **storno**: un movimento contrario, legato
all'originale, nella stessa posizione e allo stesso valore. Lo scrive `fn_storna_movimenti_sorgente`, che i verbi di
annullo della bolla e del reso chiamano sempre: che cosa c'è da stornare lo dice il registro, non lo stato del
documento. Se l'uscita stornata aveva consumato dei blocchi, lo storno li riapre (§5).

⚠️ **Un documento interno registrato non si storna.** Inventario, rettifica e trasferimento, una volta registrati,
restano: un errore si corregge con un documento nuovo (§6.5).

### 3.4 Un solo ordine per i lucchetti

Chi registra un documento prende tutti i lucchetti insieme, prima della prima riga e sempre nello stesso ordine. Due
documenti con gli stessi articoli si aspettano l'un l'altro, e non si bloccano a vicenda. Un pezzo serializzato ha un
lucchetto suo, in entrata e in uscita: due operazioni sullo stesso pezzo non passano insieme.

---

## 4. Il valore

Il magazzino valorizza al **costo medio**, per articolo e magazzino.

| Movimento | A che valore |
| --- | --- |
| entrata con un costo (carico, inventario, rettifica) | il costo dato; senza, la media corrente |
| uscita | la media corrente |
| arrivo di un trasferimento | il costo dell'uscita gemella, nel magazzino di partenza |
| storno | il valore dell'originale |
| rientro di un reso | il costo al quale la merce era uscita |

⭐ **Ogni movimento porta il proprio valore**, che non è sempre quantità per costo: il movimento che svuota la
giacenza porta via tutto il valore rimasto. Così senza merce il valore è zero esatto, e un residuo d'arrotondamento non
passa nel carico successivo.

La copia del valore per articolo e magazzino è una **somma** del valore dei movimenti, e si può sempre ricostruire dal
registro (`fn_ricalcola_valore_giacenza`). Due spie la tengono d'occhio: una dice dove la copia e il registro non
coincidono, l'altra elenca le entrate scritte senza costo.

---

## 5. La disponibilità e i blocchi

La **giacenza** è la merce che c'è. La **disponibilità** è la giacenza meno la merce già riservata: i **blocchi**.

Un **blocco** riserva una quantità di un articolo, in un magazzino, **per qualcuno** (un soggetto nel suo ruolo,
per esempio un cliente) o **per un motivo** scritto in una nota. Vale sull'articolo intero, non su un lotto, un
seriale o uno scaffale.

* Si **apre** a mano e si **libera** a mano, col permesso di bloccare la merce.
* Lo **consuma** l'uscita verso il suo beneficiario: la bolla per quel cliente chiude il blocco, nella stessa
  transazione. Se l'uscita ne prende solo una parte, il blocco si chiude e ne nasce uno nuovo per il resto, con lo
  stesso beneficiario.
* Se quella bolla si **annulla**, il blocco torna aperto.
* Un blocco con la sola nota non è di nessuno: ferma tutti, e si chiude solo liberandolo.

Il **controllo dell'uscita** (`script.fn_check_disponibilita_uscita`) è lo stesso per la porta e per l'interfaccia:
il numero che l'operatore vede è quello con cui la porta rifiuta. Dice due cose, in quest'ordine:

1. **la merce c'è** nella posizione da cui esce: il lotto, il seriale, lo scaffale, tutti insieme;
2. **non è bloccata da altri**: la giacenza dell'articolo nel magazzino, tolti i blocchi che non sono del beneficiario
   né del documento che chiede, basta.

Il secondo controllo non vale per una rettifica, per uno storno e per lo spostamento fra due scaffali dello stesso
magazzino, perché la merce non va a nessuno. Una causale che ammette la giacenza negativa non passa dal controllo.

Le colonne «impegnata» e «in arrivo» della disponibilità arrivano con gli acquisti, che sapranno riempirle.

---

## 6. I documenti interni

Tre documenti cambiano la merce senza un soggetto esterno:

| Documento | Che cosa fa |
| --- | --- |
| **inventario** | conta la merce, e registra le differenze col registro; il primo inventario di un articolo è il suo carico iniziale |
| **rettifica** | corregge a mano, con il segno |
| **trasferimento** | sposta merce fra due magazzini della stessa azienda, o fra due scaffali dello stesso magazzino, senza trasporto |

Hanno la stessa forma, una testata con le sue righe, e la stessa vita. Ogni riga è la sorgente dei suoi movimenti.

### 6.1 La vita di un documento interno

```text
   bozza ──→ confermato ──→ registrato
     │  ↖────────┘
     └──→ annullato
```

* Dalla bozza si conferma o si annulla; da confermato si registra o si riapre in bozza.
* **Si annulla solo una bozza**: un confermato si riapre, poi si annulla.
* Annullato e registrato non si lasciano.
* **Registrato** lo scrive solo la registrazione: chiederlo come un cambio di stato qualunque è rifiutato.
* Si **elimina** solo una bozza, e le righe vanno con lei.

La matrice sta in una sede sola (`fn_documento_interno_transizioni`): la leggono la tabella, che la fa rispettare, e
i pulsanti a video.

### 6.2 Che cosa si cambia, e quando

* Le **righe** si scrivono solo in bozza, e la **testata** si modifica solo in bozza; la data compresa.
* Il **magazzino** del documento (partenza e arrivo, per il trasferimento) e la sua **provenienza** non si cambiano in
  nessuno stato: sono l'identità del documento. Si scelgono alla nascita.
* **Lo scaffale di una riga è del magazzino del documento**: quello della testata per inventario e rettifica; nel
  trasferimento la partenza è del magazzino di partenza e l'arrivo di quello di arrivo. Lo dice la tabella quando la
  riga si scrive, non la registrazione: una riga nata sbagliata non potrebbe diventare giusta.
* Ciò che può ancora cambiare fra la scrittura e la registrazione (se il magazzino usa gli scaffali, se l'articolo
  vuole lotto o seriale) si guarda alla registrazione.

### 6.3 La registrazione

Un documento si registra **da confermato**, con il permesso di registrare il magazzino. Se si può registrare lo dice
una check sola (`script.fn_check_documento_interno_registrabile`): la solleva la registrazione e spegne il pulsante
«Registra» col suo motivo, prima del clic. Per rettifica e trasferimento guarda anche la merce, movimento per
movimento, nell'ordine in cui la registrazione li scriverebbe: un'uscita che non trova la merce o la trova bloccata, e
un seriale che entra dove c'è già o esce da dove non è, si dicono prima.

La registrazione scrive tutti i movimenti nella stessa transazione: o passano tutti, o non passa niente.

### 6.4 La data, e i giorni già contati

La data del documento è quella con cui la merce si muove sul registro.

* **L'inventario vale alla chiusura del suo giorno**: confronta il contato col registro fino alla fine di quel giorno,
  e si registra solo quando il giorno è finito.
* **Un inventario registrato chiude quel giorno per gli articoli che ha contato**, in quel magazzino: un movimento di
  quegli articoli con quella data o una precedente non si registra più, da qualunque documento arrivi (rettifica,
  trasferimento, altro inventario, bolla, reso). Gli articoli non contati restano liberi. La regola è scritta una
  volta sola (`script.fn_check_registro_chiuso`): la chiede la porta e la guardano i pulsanti.

### 6.5 L'inventario e il suo piano

L'inventario ha un **piano** (`fn_inventario_piano`): per ogni posizione, il contato, il registro, la differenza e
che cosa la registrazione ne farà. Una posizione a registro che l'inventario non ha contato compare come «non
contata»: è un'informazione, non un blocco. Una riga che il registro rifiuterebbe compare come «non registrabile»,
col motivo. Il piano è la stessa sede per il video e per la registrazione: ciò che l'operatore vede è ciò che verrà
scritto.

Un errore in un documento registrato si corregge con un documento nuovo: una rettifica, un altro inventario, il
trasferimento inverso.

### 6.6 Il trasferimento

* Resta dentro un'**azienda**: fra magazzini di aziende diverse è rifiutato.
* **Da un magazzino a sé stesso** sposta merce fra due scaffali, e nasce solo se il magazzino usa le ubicazioni:
  senza, le righe non potrebbero indicarne e il documento non si registrerebbe mai. Per la stessa ragione gli scaffali
  di quel magazzino non si spengono mentre un trasferimento così è aperto.
* L'arrivo porta il costo dell'uscita gemella (§4).

### 6.7 Lo storico

Testate e righe dei tre documenti lasciano una versione a ogni cambio, anche in bozza. La regola è nella guida
[Storicizzazione delle tabelle](/guide/storicizzazione-tabelle).

---

## 7. Le operazioni degli altri domini

| Operazione | Che cosa fa al magazzino |
| --- | --- |
| **bolla di vendita** | all'emissione scarica la merce dal magazzino di partenza; la bolla di trasferimento, alla consegna, la carica in quello d'arrivo. Consuma i blocchi del cliente. All'annullo la merce si storna e i blocchi tornano |
| **reso** | carica la merce che rientra, al costo al quale era uscita |

Un reso **non si annulla** se ha già una ri-spedizione, se ha un accredito, o se la merce che ha caricato è già
ripartita (`script.fn_check_reso_annullabile`, letta dal verbo e dal pulsante). Il ritiro del magazzino non è un motivo
a sé: un magazzino ritirato è vuoto, e se il reso aveva caricato merce, quella è già uscita.

Come si emettono e si annullano bolla e reso lo racconta la guida [Gestione ddt](/guide/gestione-ddt).

---

## 8. Chi può fare che cosa

Tutte le tabelle del magazzino sono in **sola lettura** per l'applicazione: ogni scrittura passa da un **verbo**,
come vuole il modello dei permessi
([guida dei permessi §7.4](/guide/architettura-permessi-e-autorizzazioni#74-il-permesso-nel-verbo-di-scrittura)).
Ogni verbo fa gli stessi passi, nello stesso ordine:

1. **il permesso**: per le anagrafiche e i documenti, il livello pieno sull'oggetto; i gesti di processo chiedono la
   loro azione: la registrazione di un documento interno chiede `registra_magazzino`, l'apertura e la liberazione di
   un blocco `blocca_merce`;
2. **il perimetro**: la riga su cui si lavora, o il magazzino in cui qualcosa nasce, è dell'azienda dell'operatore.
   Fuori perimetro e inesistente rispondono allo stesso modo, «non trovato»: chi chiede non scopre che cosa esiste in
   un'altra azienda;
3. **i campi**: il verbo accetta solo le colonne della sua lista, la stessa che il backend legge per disegnare il
   form; un campo fuori lista è rifiutato col suo nome. Una modifica manda solo ciò che cambia;
4. **la scrittura**, con i controlli della tabella: vincoli, perimetro, padri attivi, stati, colonne ferme.

### 8.1 Il perimetro

Un operatore vede i magazzini della propria azienda e tutto ciò che vi risale: ubicazioni, movimenti, blocchi,
documenti, lotti, seriali, note. Nessuna operazione attraversa due aziende: una riga di magazzino (un movimento, una
riga di documento, un prelievo di bolla) non nomina il lotto o il seriale di un'altra, e i due magazzini di un evento
di un seriale sono della stessa. Restano fuori, per costruzione, i vocabolari uguali per tutti, come le causali e i
tipi di ubicazione.

### 8.2 Le causali nel pannello

Le causali sono del programma: il codice le legge per codice. Nel pannello di configurazione si cambiano solo la
descrizione e l'ordine, e lì non nascono righe nuove
([guida dei permessi §7.5](/guide/architettura-permessi-e-autorizzazioni#75-il-pannello-di-configurazione-un-verbo-generico)).

---

## 9. Le note

Si annotano i seriali, i loro eventi, i movimenti e testate e righe dei tre documenti interni: una partizione per
ogni bersaglio, ciascuna legata a ciò che annota. La nota di testata vale per il documento intero, quella di riga per
una voce: sceglierne una per l'altra fa comparire la nota nel posto sbagliato in stampa. Una nota se ne va con ciò che
annota, e non impedisce di spegnerlo.

Oggi l'applicazione le legge soltanto: nessun verbo le scrive.

---

## 10. Che cosa manca ancora

* il **ricevimento** della merce da fornitore, cioè il carico del ciclo acquisti, e con lui le colonne «impegnata» e
  «in arrivo» della disponibilità;
* le **operazioni** degli eventi dei seriali (installazione, rientro, sostituzione, manutenzione): gli eventi si
  descrivono, ma non muovono merce;
* il verbo di modifica del seriale e un verbo per i suoi eventi;
* un verbo per le **note**, che controlli anche che la riga annotata sia del documento annotato;
* la **vista per il portale dei clienti**: un cliente non vede il magazzino, ma potrà sapere se un articolo è
  disponibile per la consegna immediata, da una vista che espone quel solo dato.
