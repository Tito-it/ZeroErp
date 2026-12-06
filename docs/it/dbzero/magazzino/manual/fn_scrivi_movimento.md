## 📘 Documentazione Concettuale – Funzione `magazzino.fn_scrivi_movimento`

> **Ultimo aggiornamento**: 6 dicembre 2026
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
la **provenienza** e, quando ha senso, un costo. La provenienza ha i livelli del modello: il tipo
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

### I quattordici passi (l'ordine è il contratto)

| # | Controllo | Se fallisce |
| --- | --- | --- |
| 1 | i parametri hanno una forma possibile (identificativi maggiori di zero, quantità diversa da zero, costo non negativo, una chiave di sorgente sola) | `E_MAG_CHIAMATA_NON_VALIDA` — tecnico: chi chiama è rotto |
| 2 | la causale esiste ed è attiva, cercata per `codice_interno` | `E_CONFIG_MANCANTE` |
| 3 | il segno della quantità è quello della causale | `E_MAG_MOVIMENTO_VERSO_INCOERENTE` (la frase la dà qui la funzione; il trigger sul registro resta la rete) |
| 4 | il magazzino esiste ed è attivo | `E_MAG_MAGAZZINO_NON_VALIDO` |
| 5-8 | l'articolo è gestito a magazzino; lotto e seriale come l'articolo pretende; l'ubicazione come il magazzino pretende; il seriale è dell'emittente del magazzino — letti da [fn_check_riga_magazzino](/dbzero/script/funzioni/fn_check_riga_magazzino) | il **primo motivo** della check, col campo da correggere |
| 9 | se nomina un originale, lo storno ne è lo specchio esatto (stesso articolo, magazzino, posizione, provenienza intera; quantità opposta; causale di storno) e l'originale non è già stornato | `E_MAG_STORNO_INCOERENTE` |
| 9-bis | la **posizione del seriale**: in entrata non è dentro da nessuna parte, in uscita è qui | `E_MAG_ASSET_POSIZIONE_INCOERENTE` |
| 10 | lo stesso movimento non è già a registro (sorgente + causale + posizione) | `E_MAG_MOVIMENTO_GIA_REGISTRATO`, con l'id esistente nella frase |
| 11 | **solo in uscita**: prende il lock su (magazzino, articolo) e chiede a [fn_check_disponibilita_uscita](/dbzero/script/funzioni/fn_check_disponibilita_uscita) se la merce c'è (all'articolo, al lotto o al seriale) e non è bloccata da altri, con la provenienza intera di chi chiede — salvo `consente_stock_negativo`; una rettifica ignora i blocchi ma non il fisico | `E_MAG_GIACENZA_INSUFFICIENTE` · `E_MAG_MERCE_BLOCCATA` |
| 12 | il **costo**, deciso dalla struttura del movimento (sotto) | `E_MAG_COSTO_NON_AMMESSO` · `E_MAG_GEMELLA_NON_TROVATA` |
| 13 | la riga sul registro | — |
| 14 | la copia del valore: aumenta della quantità per il costo, arrotondata a sei decimali | — |

---

### Il costo, deciso dalla struttura

Il costo non lo sceglie il chiamante: lo dice il movimento stesso.

| Se il movimento è… | il costo è | e un costo passato da chi chiama |
| --- | --- | --- |
| uno **storno** | quello dell'originale | non è ammesso |
| l'**entrata gemella** di un trasferimento (stesso `transfer_uid`, segno positivo) | quello della **prima** uscita dello stesso articolo con lo stesso `transfer_uid`, che deve esistere già | non è ammesso |
| un'**uscita** qualunque | la **media corrente** di (articolo, magazzino), letta da `vw_costo_medio` dentro il lock | non è ammesso |
| un'**entrata** da documento o da conteggio | quello passato, oppure la media corrente | facoltativo |

⭐ Un'entrata senza costo e senza media (il primo carico di un articolo mai valorizzato) scrive
il costo vuoto, lascia il valore com'è e **diluisce** la media: è un fatto dichiarato, non un
errore, e lo si vede nella spia `dbops.vw_magazzino_movimenti_senza_costo`. Non si inventa uno
zero.

Il costo scritto è arrotondato a sei decimali *prima* di calcolare il contributo al valore, e il
ricalcolo somma gli stessi arrotondamenti: copia e ri-somma coincidono per costruzione. La riga
della copia nasce anche quando il contributo è zero, così «giacenza con movimenti ma senza riga
di valore» resta la spia di una scrittura fuori porta.

---

### Il lock, e perché sta al passo 11

Il lock (advisory, transazionale, sulla coppia magazzino e articolo) si prende **solo in
uscita** e **dopo** i controlli 1-10: una chiamata sbagliata non deve mettersi in fila con le
altre. Fra i controlli e il lock nessuna lettura decide una scrittura non idempotente
(l'identità del passo 10 è protetta anche dal vincolo unico), quindi la finestra è benigna.
Tutto ciò che si legge dentro il lock — il fisico dell'articolo, del lotto o del seriale, i
blocchi, la media — sta dentro la coppia (magazzino, articolo): un lock più stretto non
serializzerebbe niente.

⚠️ **Una corsa benigna che qualcuno cercherà**: due entrate simultanee dello *stesso seriale*
in due magazzini si fermano sul secondo solo se la prima è già visibile — un'entrata non ha
lock per regola. La posizione derivata (9-bis) la difende al primo movimento successivo.

---

### ⚠️ Che cosa oggi non copre

* **L'ubicazione in uscita.** Il controllo del fisico guarda l'articolo, il lotto o il seriale, mai
  l'ubicazione: in un magazzino con le ubicazioni un'uscita da uno scaffale vuoto passa se la merce
  c'è altrove, e la giacenza per ubicazione va sotto zero. La correzione prevista: il controllo
  riceve l'ubicazione e la primitiva gliela passa.
* **La gemella dell'arrivo.** L'entrata gemella prende il costo della prima uscita dello stesso
  articolo con lo stesso `transfer_uid`, non quella della stessa riga: con più righe dello stesso
  articolo (lotti diversi) ogni arrivo prende il costo della prima uscita. La correzione prevista:
  la gemella si cerca per riga e dettaglio della provenienza.
* **Una causale di storno senza originale.** `STORNO_POS` e `STORNO_NEG` passano anche senza
  `p_storno_di_movimento_id`: uno «storno» così è un movimento qualunque, con il costo di un
  movimento qualunque. La correzione prevista: la causale di storno pretende l'originale.
* **La posizione del seriale prima del lucchetto.** Il passo 9-bis si fa prima del passo 11; in
  uscita la posizione la rilegge, dentro il lucchetto, il controllo di disponibilità alla grana del
  seriale, ma con una causale che consente lo stock negativo nessuno la rilegge. La correzione
  prevista: il controllo del seriale dentro il lucchetto.
* **Lo storno di un'entrata passa dai blocchi.** `STORNO_NEG` non è una rettifica, e al passo 11
  conta anche i blocchi di altri: un blocco può impedire di annullare un fatto. La correzione
  prevista: nel ramo dello storno il controllo ignora i blocchi.
* **Il blocco manuale ferma anche il suo beneficiario** e l'uscita non lo consuma: il passo 11
  conta come altrui ogni blocco senza sorgente. È deciso che il blocco non fermi l'uscita verso il
  suo soggetto e che quell'uscita lo consumi.
* **Il valore a quantità zero.** Il passo 14 somma il contributo e basta: il valore può restare
  diverso da zero quando la quantità arriva a zero (l'uscita alla media arrotondata, lo storno di
  un'entrata al costo dell'originale) o diventare negativo. È deciso che la primitiva porti a zero
  il valore quando la quantità arriva a zero, e che la differenza vada nel movimento che ci arriva;
  lo storno resta al costo dell'originale.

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

I codici dei quattordici passi, nella tabella sopra. Dal passo 5-8 e dal passo 11 arriva il
**primo motivo** della check chiamata, con il suo codice.

---

### Test

* `db/pgtap/magazzino/test-fn-scrivi-movimento-controlli-v1.sql` — i passi, uno per test;
* `db/pgtap/magazzino/test-fn-scrivi-movimento-disponibilita-v1.sql`,
  `test-fn-scrivi-movimento-seriali-v1.sql`, `test-fn-scrivi-movimento-valore-v1.sql`;
* `db/pgtap/magazzino/test-porta-ledger-v1.sql` — la porta, il proprietario, il perimetro anche
  senza identità.

---

### Note di migrazione

* 2026-09-18 — nasce con `brief-db-magazzino-lotto-2-motore` (§4.2), insieme alla porta
  (l'applicazione perde la scrittura sul registro e sulla copia del valore, e il guard di
  perimetro si ferma anche senza identità) e alle due check condivise.

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
