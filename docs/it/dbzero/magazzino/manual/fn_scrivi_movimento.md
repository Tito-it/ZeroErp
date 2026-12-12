## 📘 Documentazione Concettuale – Funzione `magazzino.fn_scrivi_movimento`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.movimenti](/dbzero/magazzino/tabelle/movimenti) — il registro che questa funzione è l'unica a scrivere
> * [magazzino.valore_giacenza](/dbzero/magazzino/tabelle/valore_giacenza) — la copia del valore che aggiorna
> * [magazzino.causali](/dbzero/magazzino/tabelle/causali) — verso, rettifica, stock negativo
>
> Approfondimento viste:
>
> * [magazzino.vw_costo_medio](/dbzero/magazzino/views/vw_costo_medio) — la media corrente (il passo 12)
> * [dbops.vw_magazzino_movimenti_senza_costo](/dbzero/dbops/views/vw_magazzino_movimenti_senza_costo) — la spia delle entrate senza costo
>
> Approfondimento funzioni:
>
> * [script.fn_check_riga_magazzino](/dbzero/script/funzioni/fn_check_riga_magazzino) — articolo, lotto, seriale, ubicazione (i passi 5-8)
> * [script.fn_check_disponibilita_uscita](/dbzero/script/funzioni/fn_check_disponibilita_uscita) — quanto può uscire (il passo 11)
> * [script.trgfn_guard_emittente_scope](/dbzero/script/funzioni/trgfn_guard_emittente_scope) — il perimetro, anche qui dentro
> * [magazzino.fn_prendi_lucchetti_registro](/dbzero/magazzino/funzioni/fn_prendi_lucchetti_registro) — i lucchetti (il passo 8-bis)
> * [script.fn_check_registro_chiuso](/dbzero/script/funzioni/fn_check_registro_chiuso) — il giorno già contato da un inventario (il passo 8-ter)
> * [magazzino.fn_ricalcola_valore_giacenza](/dbzero/magazzino/funzioni/fn_ricalcola_valore_giacenza) — la ri-somma della copia del valore
>
> Guide:
>
> * [Linee guida SQL](/linee-guida-sql) — §5b la funzione madre
> * [Messaggi di errore e generazione log](/guide/Messaggi-di-Errore-e-Generazione-Log) — come si sollevano i codici

---

### 🎯 Scopo Principale

**L'unica funzione che scrive un movimento di magazzino**: fa tutti i controlli nell'ordine
del contratto, scrive la riga sul registro e aggiorna la copia del valore. Ritorna l'id del
movimento.

Riceve la merce (magazzino, articolo, quantità *con segno* in unità base,
lotto/seriale/ubicazione se servono), la **causale** per codice (`INV_INIZIALE`, `RETT_NEG`, …),
la **provenienza** e, quando hanno senso, un costo e il **beneficiario** dell'uscita
(`p_beneficiario_soggetto_ruolo_id`: il soggetto, nel suo ruolo, i cui blocchi non la fermano).
L'uscita di un trasferimento porta anche il magazzino di arrivo (`p_magazzino_arrivo_id`): se è lo
stesso della partenza la merce non lascia il magazzino, e i blocchi non la fermano. La provenienza ha i livelli del modello: il tipo
del documento a catalogo (`p_sorgente_tipo_id`), **una** chiave del documento (`p_sorgente_id` o
`p_sorgente_uid`), la riga (`p_sorgente_riga`) e il dettaglio (`p_sorgente_dettaglio`, solo con la
sua riga). Il guard unico della sorgente, montato sul registro, pretende il livello più fine che il
tipo ha e verifica che riga e dettaglio siano del documento.

Le **operazioni** (l'inventario, la rettifica, il trasferimento, la bolla, il reso, lo storno)
non ricontrollano niente: compongono le righe e la chiamano, in una transazione sola. Se la
settima riga di dieci è rifiutata, le prime sei si annullano con lei.

---

### È chiusa a chiave, ed è il punto

L'applicazione **non ha il permesso di scrivere** sul registro né sulla copia del valore: può
solo leggerli. E **non esegue questa funzione**: ci arriva solo attraverso i verbi che la
chiamano. Questa funzione gira con i permessi del **proprietario** delle tabelle (non di
un superuser), quindi è la sola strada. *«Scrive solo la primitiva»* non è una disciplina: è un
fatto che il database garantisce. La postura sta in tre sedi (la migrazione che la applica, il
ciclo dei permessi di `ci_apply`, il provisioning dei ruoli) e il pgTAP `test-porta-ledger-v1`
le tiene allineate.

⚠️ Girare da proprietario vuol dire **scavalcare** la sicurezza di riga del registro. Il
perimetro dell'operatore lo rimette il guard di perimetro comune a tutto il progetto, montato
sul registro e sulla copia del valore: legge chi è in sessione e chiede se può scrivere su quel
magazzino. Il guard si ferma **anche senza identità in sessione**: una sessione che non dice
chi è non scrive un movimento, nemmeno passando di qui.

---

### I passi (l'ordine è il contratto)

| # | Controllo | Se fallisce |
| --- | --- | --- |
| 1 | i parametri hanno una forma possibile (identificativi maggiori di zero, quantità diversa da zero, costo non negativo, una chiave di sorgente sola); il magazzino di arrivo solo su un'uscita con `p_transfer_uid` | `E_MAG_CHIAMATA_NON_VALIDA` — tecnico: chi chiama è rotto |
| 2 | la causale esiste ed è attiva, cercata per `codice_interno` | `E_CONFIG_MANCANTE` |
| 3 | il segno della quantità è quello della causale | `E_MAG_MOVIMENTO_VERSO_INCOERENTE` (la frase la dà qui la funzione; il trigger sul registro resta la rete) |
| 4 | il magazzino esiste ed è attivo; da qui la sua riga, e quella dell'ubicazione, sono **ferme** fino alla fine della transazione | `E_MAG_MAGAZZINO_NON_VALIDO` |
| 5-8 | magazzino e ubicazione non sono **ritirati**; l'articolo è gestito a magazzino; lotto e seriale come l'articolo pretende; l'ubicazione come il magazzino pretende; il seriale è dell'emittente del magazzino — letti da [fn_check_riga_magazzino](/dbzero/script/funzioni/fn_check_riga_magazzino) | il **primo motivo** della check, col campo da correggere |
| 8-bis | **i lucchetti**, su ogni scrittura: il magazzino condiviso, la coppia magazzino e articolo, il seriale ([fn_prendi_lucchetti_registro](/dbzero/magazzino/funzioni/fn_prendi_lucchetti_registro)) | — (si aspetta) |
| 8-ter | il giorno del movimento è **aperto** per quell'articolo in quel magazzino: nessun inventario registrato lo ha contato a quella data o dopo ([fn_check_registro_chiuso](/dbzero/script/funzioni/fn_check_registro_chiuso)) | `E_MAG_REGISTRO_CHIUSO` |
| 9 | una causale di storno pretende l'originale; se nomina un originale, lo storno ne è lo specchio esatto (stesso articolo, magazzino, posizione, provenienza intera; quantità opposta; causale di storno) e l'originale non è già stornato | `E_MAG_STORNO_INCOERENTE` |
| 9-bis | la **posizione del seriale**: in entrata non è dentro da nessuna parte, in uscita è qui | `E_MAG_ASSET_POSIZIONE_INCOERENTE` |
| 10 | lo stesso movimento non è già a registro (sorgente + causale + posizione) | `E_MAG_MOVIMENTO_GIA_REGISTRATO`, con l'id esistente nella frase |
| 11 | **solo in uscita**: chiede a [fn_check_disponibilita_uscita](/dbzero/script/funzioni/fn_check_disponibilita_uscita) se la merce c'è nella posizione dichiarata (seriale, lotto, ubicazione) e non è bloccata da altri, con la provenienza e il beneficiario di chi chiede — salvo `consente_stock_negativo`; una rettifica, uno storno e l'uscita di uno spostamento nello stesso magazzino ignorano i blocchi ma non il fisico | `E_MAG_GIACENZA_INSUFFICIENTE` · `E_MAG_MERCE_BLOCCATA` |
| 12 | il **costo**, deciso dalla struttura del movimento (sotto) | `E_MAG_COSTO_NON_AMMESSO` · `E_MAG_GEMELLA_NON_TROVATA` |
| 12-bis | il **valore** che il movimento sposta (sotto) | — |
| 13 | la riga sul registro, con costo e valore | — |
| 14 | la copia del valore: aumenta del valore del movimento | — |

---

### Il costo, deciso dalla struttura

Il costo non lo sceglie il chiamante: lo dice il movimento stesso.

| Se il movimento è… | il costo è | e un costo passato da chi chiama |
| --- | --- | --- |
| uno **storno** | quello dell'originale | non è ammesso |
| l'**entrata gemella** di un trasferimento (stesso `transfer_uid`, segno positivo) | quello della sua uscita: stessa provenienza intera, stesso articolo, lotto e seriale. Deve esistere già ed essere una sola | non è ammesso |
| un'**uscita** qualunque | la **media corrente** di (articolo, magazzino), letta da `vw_costo_medio` dentro il lock | non è ammesso |
| un'**entrata** da documento o da conteggio | quello passato, oppure la media corrente | facoltativo |

⭐ Un'entrata senza costo e senza media (il primo carico di un articolo mai valorizzato) scrive
il costo vuoto, lascia il valore com'è e **diluisce** la media: è un fatto dichiarato, non un
errore, e lo si vede nella spia `dbops.vw_magazzino_movimenti_senza_costo`. Non si inventa uno
zero.

Il costo è un tasso, arrotondato a sei decimali. Quanto il movimento sposta davvero lo dice il
**valore**.

---

### Il valore, deciso da quanta merce resta

Ogni movimento porta scritto il proprio `valore`, con il segno. La primitiva lo decide guardando la
quantità e il valore della coppia (magazzino, articolo) prima del movimento:

| Caso | Il valore del movimento |
| --- | --- |
| dopo il movimento **non resta merce** (zero o meno) | l'opposto di tutto il valore che c'era: la coppia va a **zero esatto** |
| un'entrata **risale da sotto zero** | il costo per le sole unità che restano in casa, non per tutte quelle entrate |
| lo **storno di un carico**, e resta merce | l'opposto del valore dell'originale, ma **al massimo il valore che c'è** |
| lo **storno di un'uscita** | l'opposto del valore dell'originale |
| l'**entrata gemella** | l'opposto del valore della sua uscita |
| ogni altro | la quantità per il costo, arrotondata a sei decimali |

⭐ Storno e gemella **copiano** il valore, non lo ricalcolano dal costo arrotondato: annullare una
bolla o spostare tutta la merce fra due scaffali non cambia il valore di un arrotondamento.

⭐ **La merce in casa non vale mai meno di zero.** Se fra un carico e il suo storno esce merce alla
media, una parte di quel valore è già uscita: lo storno porta via ciò che resta, e non di più. Il
costo scritto sullo storno resta quello dell'originale.

⚠️ **Due limiti, accettati.** Nel caso appena detto la merce rimasta vale zero, non il suo costo
d'acquisto. E con una causale che ammette la giacenza negativa, se un carico cade fra un movimento e
il suo storno, la media dopo lo storno può non tornare quella di prima. Evitarli vorrebbe dire
riscrivere i movimenti in mezzo, e un movimento scritto è un fatto.

La copia del valore aumenta del valore del movimento, e il ricalcolo somma gli stessi numeri: copia
e ri-somma coincidono per costruzione. La riga della copia nasce anche quando il valore è zero, così
«giacenza con movimenti ma senza riga di valore» resta la spia di una scrittura fuori porta.

---

### I lucchetti, e perché stanno al passo 8-bis

I lucchetti si prendono su **ogni** scrittura, entrate comprese, **dopo** i controlli sui parametri e
sulla riga (una chiamata sbagliata non si mette in fila con le altre) e **prima** di leggere il
registro. Ciò che si legge da lì in poi decide la scrittura e deve restare vero finché non è fatta:
che nessun inventario abbia chiuso quel giorno, che il movimento non sia già stornato, che il seriale non sia dentro da nessuna parte, la merce, i
blocchi, la media, il valore. Con una giacenza di dieci pezzi e due bolle da dieci emesse insieme, la
seconda aspetta la prima e trova zero.

Chi registra un documento di molte righe prende i lucchetti di **tutte** le righe prima della prima
scrittura; la richiesta della primitiva trova allora il lucchetto già suo, e non aspetta. L'ordine e
le chiavi stanno in una sede sola,
[fn_prendi_lucchetti_registro](/dbzero/magazzino/funzioni/fn_prendi_lucchetti_registro).

---

### Il magazzino fermo mentre si scrive

Al passo 4 la porta prende in lettura (`FOR SHARE`) la riga del magazzino e quella dell'ubicazione.
Due movimenti non si aspettano fra loro; aspetta invece chi sta **cambiando** il magazzino: il
ritiro, e il cambio di `usa_ubicazioni`. Chi arriva secondo trova il fatto del primo: il movimento
trova il magazzino ritirato, o il ritiro trova la merce appena entrata.

⛔ Un magazzino o un'ubicazione ritirati non ricevono **nessun** movimento, nemmeno uno storno.

---

### La data del movimento, e il giorno chiuso

La data la dà chi chiama: le registrazioni dei documenti passano quella del documento, lo storno e
l'arrivo di una bolla di trasferimento il momento in cui avvengono. Una data nel passato è ammessa
finché nessun inventario registrato ha contato quell'articolo, in quel magazzino, a quella data o
dopo.

Il passo sta **dentro** i lucchetti perché una registrazione d'inventario può essere in corso: la
scrittura l'aspetta, e poi trova il giorno chiuso. L'inventario non ferma sé stesso, perché mentre
scrive i suoi movimenti è ancora `CONFIRM`.

---

### Chi la chiama

* [fn_posta_inventario](/dbzero/magazzino/funzioni/fn_posta_inventario) e
  [fn_posta_rettifica](/dbzero/magazzino/funzioni/fn_posta_rettifica) — i documenti interni di
  conteggio e correzione;
* [fn_posta_trasferimento](/dbzero/magazzino/funzioni/fn_posta_trasferimento) — la coppia
  uscita / entrata gemella del trasferimento interno;
* [fn_storna_movimenti_sorgente](/dbzero/magazzino/funzioni/fn_storna_movimenti_sorgente) —
  lo storno, attraverso il ramo storno;
* [vendite.fn_posta_ddt](/dbzero/vendite/funzioni/fn_posta_ddt) e
  [vendite.fn_posta_reso](/dbzero/vendite/funzioni/fn_posta_reso) — lo scarico da bolla e il
  rientro da reso, al costo dell'uscita da cui la merce torna.

Le tre registrazioni dei documenti interni sono verbi che l'applicazione esegue; storno, posting
della bolla e del reso li chiamano a loro volta i verbi della bolla e del reso.

---

### Codici errore

I codici dei passi, nella tabella sopra. Dal passo 5-8 e dal passo 11 arriva il
**primo motivo** della check chiamata, con il suo codice.

---

### Test

* `db/pgtap/magazzino/test-fn-scrivi-movimento-controlli-v1.sql` — i passi, uno per test;
* `db/pgtap/magazzino/test-fn-scrivi-movimento-disponibilita-v1.sql`,
  `test-fn-scrivi-movimento-seriali-v1.sql`, `test-fn-scrivi-movimento-valore-v1.sql`;
* `db/pgtap/magazzino/test-registro-lucchetti-e-valore-v1.sql` — il valore di ogni caso, la
  posizione in uscita, i rifiuti dello storno e della gemella, i lucchetti presi;
* `db/pgtap/magazzino/test-porta-ledger-v1.sql` — la porta, il proprietario, il perimetro anche
  senza identità;
* `db/pgtap/magazzino/test-documenti-interni-merce-e-identita-v1.sql` — il magazzino di arrivo:
  lo spostamento fra scaffali con la merce bloccata, e il parametro rifiutato su un'entrata.

---

### Note di migrazione

* 2026-09-18 — nasce con `brief-db-magazzino-lotto-2-motore` (§4.2), insieme alla porta
  (l'applicazione perde la scrittura sul registro e sulla copia del valore, e il guard di
  perimetro si ferma anche senza identità) e alle due check condivise.
* 2026-12-10 — `brief-db-revisione-magazzino`: il movimento porta il proprio valore, la giacenza che si svuota torna a
  zero esatto, i lucchetti si prendono su ogni scrittura, la disponibilità guarda l'ubicazione e il
  beneficiario, la gemella si cerca per intera provenienza e lo storno ignora i blocchi; un giorno già
  contato da un inventario registrato non accetta più movimenti.
* 2026-12-10 — `brief-db-revisione-magazzino`: magazzino e ubicazione ritirati non ricevono movimenti, e la loro riga resta
  ferma mentre si scrive.
* 2026-12-12 — `brief-db-revisione-magazzino`: il parametro `p_magazzino_arrivo_id`, ultimo della
  firma; la firma cambia, e la funzione si ricrea con la revoca.

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
