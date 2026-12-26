## 📘 Documentazione Concettuale – Funzione `script.fn_check_documento_interno_registrabile`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.inventari](/dbzero/magazzino/tabelle/inventari) — la testata dell'inventario
> * [magazzino.rettifiche](/dbzero/magazzino/tabelle/rettifiche) — la testata della rettifica
> * [magazzino.trasferimenti](/dbzero/magazzino/tabelle/trasferimenti) — la testata del trasferimento
>
> Approfondimento funzioni:
>
> * [magazzino.fn_posta_inventario](/dbzero/magazzino/funzioni/fn_posta_inventario) — registra l'inventario e solleva il primo motivo
> * [magazzino.fn_posta_rettifica](/dbzero/magazzino/funzioni/fn_posta_rettifica) — registra la rettifica e solleva il primo motivo
> * [magazzino.fn_posta_trasferimento](/dbzero/magazzino/funzioni/fn_posta_trasferimento) — registra il trasferimento e solleva il primo motivo
> * [script.fn_available_actions_documento_interno](/dbzero/script/funzioni/fn_available_actions_documento_interno) — spegne il pulsante «Registra» con lo stesso motivo
> * [script.fn_check_riga_magazzino](/dbzero/script/funzioni/fn_check_riga_magazzino) — la stessa check che la primitiva chiama, per i motivi di riga
> * [magazzino.fn_inventario_piano](/dbzero/magazzino/funzioni/fn_inventario_piano) — per l'inventario, la sede che dice quali righe sono postabili
> * [script.fn_check_registro_chiuso](/dbzero/script/funzioni/fn_check_registro_chiuso) — il giorno già contato da un inventario
> * [script.fn_primo_registro_chiuso](/dbzero/script/funzioni/fn_primo_registro_chiuso) — il primo articolo col giorno chiuso
> * [script.fn_motivo_delegato](/dbzero/script/funzioni/fn_motivo_delegato) — come il motivo di una primitiva si veste da motivo del documento
> * [script.fn_check_disponibilita_uscita](/dbzero/script/funzioni/fn_check_disponibilita_uscita) — la merce per la differenza negativa di un inventario
> * [magazzino.fn_documento_interno_famiglia](/dbzero/magazzino/funzioni/fn_documento_interno_famiglia) — il registro delle famiglie: tabelle e colonne
>
> Guide:
>
> * [Linee guida SQL](/linee-guida-sql) — §12.1 e §12.5: la capability e la madre leggono la stessa check
> * [Gestione del magazzino](/guide/gestione-magazzino) — i documenti interni e la loro registrazione

---

### 🎯 Scopo Principale

Elenca, in ordine, i motivi che impediscono di registrare un documento interno di magazzino: un inventario, una
rettifica o un trasferimento. Se si può, risponde con un elenco vuoto.

«Registrare» è il verbo irreversibile del magazzino: scrive i movimenti sul registro. Per
questo la domanda *«si può?»* serve in due momenti diversi: prima, per accendere o spegnere il
pulsante; e nell'istante in cui si preme, per rifiutare. Le due risposte devono essere **la
stessa**, e lo sono perché sono la stessa funzione.

---

### I motivi, nell'ordine che è il contratto

Precedenza dichiarata: **stato → righe → giorno finito → postabilità → giorno chiuso → merce**.
Si esce al primo: gli altri parlerebbero di un documento che comunque non si registra.

| # | `reason` | Quando | `codice` | `valori` |
| --- | --- | --- | --- | --- |
| 1 | `DOCUMENTO_NON_CONFERMATO` · `DOCUMENTO_GIA_REGISTRATO` · `DOCUMENTO_ANNULLATO` | lo stato non è `CONFIRM` | `E_MAG_DOCUMENTO_TRANSIZIONE_NON_AMMESSA` | lo stato attuale e `POSTED` |
| 2 | `DOCUMENTO_SENZA_RIGHE` | nessuna riga | `E_MAG_DOCUMENTO_SENZA_RIGHE` | l'id del documento |
| 3 | `GIORNO_NON_FINITO` | solo **inventario**: la sua data è oggi o nel futuro | `E_MAG_INVENTARIO_GIORNO_APERTO` | la data |
| 4 | `RIGHE_NON_POSTABILI` | la prima riga, in ordine di id, che non si può registrare | **quello della riga** (vedi sotto) | quelli della riga |
| 5 | `REGISTRO_CHIUSO` | un inventario registrato ha già contato un articolo del documento alla sua data o dopo; per il trasferimento si chiede a partenza e arrivo | `E_MAG_REGISTRO_CHIUSO` | articolo, magazzino, data dell'inventario, data del documento |
| 6 | `MERCE_GIA_USCITA` | solo **inventario**: una differenza negativa è maggiore della merce che la posizione ha **adesso** | `E_MAG_GIACENZA_INSUFFICIENTE` | quelli della disponibilità |
| 6 | `MERCE_NON_DISPONIBILE` | solo **rettifica** e **trasferimento**: un'uscita che la registrazione scriverebbe non trova la merce, o la trova bloccata (vedi sotto) | `E_MAG_GIACENZA_INSUFFICIENTE` · `E_MAG_MERCE_BLOCCATA` | quelli della primitiva |
| 6 | `SERIALE_FUORI_POSTO` | solo **rettifica** e **trasferimento**: un seriale che entra dove è già dentro, o esce da dove non è | `E_MAG_ASSET_POSIZIONE_INCOERENTE` | il seriale e dove è, o dove manca |

⭐ **Un codice, tre motivi** (riga 1), e non è una svista. Il `codice` sceglie la frase
dell'**errore**, e su tutti e tre gli stati è la stessa cosa: *«il passaggio a POSTED non è
ammesso»*. Il `reason` sceglie il **suggerimento sul pulsante**, e lì «il documento non è
confermato» detto di un documento **già registrato** sarebbe falso. Un motivo sbagliato è
peggio di nessun motivo (§12.1).

⭐ **Il quarto motivo tiene il codice della riga** e i suoi `valori`: la frase che l'operatore
legge quando preme «Registra» è la stessa che darebbe la primitiva. Cambia solo il vestito che
serve al pulsante: `reason` e `reason_key` sono del **documento**, perché il suggerimento dice
*«ci sono righe da sistemare»*; quale riga e perché sta nel `dettaglio` (`riga_id`,
`riga_reason`, `riga_reason_key`, il campo) e nella lista delle righe.

Lo stesso vestito lo portano tutti i motivi che vengono da una primitiva: la riga, il giorno
chiuso, la merce già uscita e la merce di rettifica e trasferimento. Codice e `valori` della
primitiva, `reason` e `reason_key` del documento, e nel `dettaglio` la famiglia, il documento,
la riga e la ragione della primitiva con la sua chiave. Lo mette
[script.fn_motivo_delegato](/dbzero/script/funzioni/fn_motivo_delegato).

Il giorno chiuso si chiede per ogni articolo, nell'ordine della sua prima riga, e per ognuno
nei magazzini che il documento tocca (il trasferimento ne tocca due, la partenza e poi
l'arrivo). La riga del motivo è la prima riga con quell'articolo
([script.fn_primo_registro_chiuso](/dbzero/script/funzioni/fn_primo_registro_chiuso)).

Le `reason_key` sono `magazzino.documenti_interni.registra_reason.{non_confermato,
gia_registrato, annullato, senza_righe, giorno_non_finito, righe_non_postabili, registro_chiuso,
merce_gia_uscita, merce_non_disponibile, seriale_fuori_posto}`.

---

### ⭐ Il quarto motivo, famiglia per famiglia

La regola è una sola, le famiglie sono tre, e la domanda sulla riga cambia per una ragione di
modello:

* l'**inventario** ha un piano ([fn_inventario_piano](/dbzero/magazzino/funzioni/fn_inventario_piano)):
  quali righe siano postabili lo dice già lì (l'esito `NON_POSTABILE`), e la check legge quella
  sede invece di rifare il conto;
* la **rettifica** non ha un piano (i delta sono un dato, non una differenza da calcolare):
  la check interroga [fn_check_riga_magazzino](/dbzero/script/funzioni/fn_check_riga_magazzino)
  riga per riga, sul magazzino della testata;
* il **trasferimento** fa tre domande, nell'ordine, e la prima che parla vince:
  * nello stesso magazzino, una riga senza le due ubicazioni: partenza e arrivo
    coinciderebbero (`E_MAG_TRASFERIMENTO_STESSA_POSIZIONE`, l'id della riga nei `valori`);
  * una riga che la primitiva rifiuterebbe **in uscita**: la check di riga sul magazzino di
    partenza, con l'ubicazione di partenza;
  * una riga che la primitiva rifiuterebbe **in entrata**: la check di riga sul magazzino di
    arrivo, con l'ubicazione di arrivo.

Per rettifica e trasferimento la check **anticipa** un rifiuto che altrimenti arriverebbe
dalla primitiva a metà ciclo, con lo stesso codice e la stessa frase.

---

### L'inventario e il suo giorno

Il conteggio vale alla **chiusura** del giorno. Da qui tre motivi: il giorno deve essere finito
(3), non deve essere già stato contato (5), e la correzione calcolata su allora deve trovare la merce
di adesso (6). Nell'ultimo caso a registro manca un'entrata, e il documento non è sbagliato: si
registra quando l'entrata c'è.

Il quinto vale per tutte e tre le famiglie, perché anche una rettifica o un trasferimento portano
la loro data sul registro.

---

### ⭐ La merce di rettifica e trasferimento, nell'ordine in cui si scrive

Il sesto motivo guarda i movimenti che la registrazione scriverebbe, **nell'ordine** in cui li
scrive: le righe per id e, nel trasferimento, l'uscita e poi l'entrata della stessa riga. Ognuno
si giudica sulla giacenza di adesso **più** ciò che i movimenti prima di lui hanno già spostato:
una rettifica con +5 e poi −5 sullo stesso scaffale si registra, con −5 e poi +5 no, come per la
primitiva. Le domande sono quelle della primitiva, coi suoi codici e i suoi numeri:

* **il seriale**: in entrata non è dentro da nessuna parte, in uscita è in questo magazzino;
* **in uscita, il fisico** della posizione (articolo, lotto, seriale, ubicazione), salvo una
  causale che ammette lo stock negativo;
* **in uscita, i blocchi** dell'articolo nel magazzino, dove la primitiva li guarda: mai per una
  rettifica, e per il trasferimento solo fra due magazzini. Lo spostamento fra scaffali dello
  stesso magazzino non li guarda: la merce non lascia il magazzino.

I `valori` sono quelli della frase della primitiva: per la merce la giacenza al momento del
movimento e la quantità della riga. La `reason` è quella del documento: `SERIALE_FUORI_POSTO` per
il seriale, `MERCE_NON_DISPONIBILE` per il fisico e per i blocchi. Per la merce la ragione della
primitiva (giacenza insufficiente, merce bloccata) resta in `riga_reason`. Il seriale fuori posto
non viene da una primitiva: il motivo lo compone questa check, e non ha `riga_reason`. Il
`dettaglio` aggiunge la famiglia, il documento, la riga, la causale e quanto i movimenti precedenti
avevano già spostato.

---

### ⚠️ Gira con i permessi di chi la chiama, e non risponde «si può» su ciò che non vede

Letta dall'applicazione, sta sotto la sicurezza di riga: un documento fuori perimetro **non
c'è**, e solleva `E_MAG_DOCUMENTO_NON_TROVATO`, lo stesso codice e la stessa frase della
registrazione, identici a quelli di un id inesistente. ⛔ Rispondere `[]` sarebbe *«si può
registrare»* detto di una cosa che non si vede.

Per questo la **capability** guarda la testata **prima** di chiamarla: una capability non
solleva mai, e su un documento che non vede torna `NULL`. Dentro la registrazione la chiama il
verbo, che gira da proprietario e ha già messo la testata nel perimetro.

---

### È una funzione pura

Non scrive e non solleva errori di dominio, salvo i due guard di chiamata (la famiglia o l'id
non validi, il documento che non si legge). Ritorna `[]` se si può registrare, altrimenti un
array **ordinato** di motivi, ciascuno con codice, `reason`, `reason_key`, dettaglio e
`valori`: chi solleva prende il **primo**, con
[script.fn_raise_primo_motivo_se_presente](/dbzero/script/funzioni/fn_raise_primo_motivo_se_presente).
Il `reason` non porta il prefisso `E_`.

La famiglia e le sue tabelle le legge dal registro delle famiglie: `p_documento_id` è un
`bigint` e non un `%TYPE`, ed è voluto, perché la funzione serve tre tabelle.

---

### ⚠️ Che cosa oggi non copre

**Un seriale in un magazzino che l'operatore non vede.** Letta dall'applicazione, la check sta
sotto la sicurezza di riga, come la disponibilità: un seriale dentro un magazzino di un'altra
azienda non si vede, e il pulsante resta acceso. La registrazione gira da proprietario, lo vede, e
rifiuta col codice della primitiva.

---

### Codici errore

* `E_MAG_DOCUMENTO_TRANSIZIONE_NON_AMMESSA` — motivo 1: lo stato non è `CONFIRM`.
* `E_MAG_DOCUMENTO_SENZA_RIGHE` — motivo 2.
* `E_MAG_INVENTARIO_GIORNO_APERTO` — motivo 3, solo per l'inventario.
* `E_MAG_TRASFERIMENTO_STESSA_POSIZIONE` — motivo 4, solo per il trasferimento nello stesso
  magazzino.
* `E_MAG_REGISTRO_CHIUSO` — motivo 5.
* `E_MAG_GIACENZA_INSUFFICIENTE` — motivo 6: per l'inventario la merce già uscita, per rettifica e
  trasferimento la merce che manca a un'uscita.
* `E_MAG_MERCE_BLOCCATA` — motivo 6, solo per il trasferimento fra due magazzini.
* `E_MAG_ASSET_POSIZIONE_INCOERENTE` — motivo 6, solo per rettifica e trasferimento.
* *quello della riga* — motivo 4: il codice non lo sceglie questa funzione, è il primo motivo di
  `fn_check_riga_magazzino`.
* `E_MAG_DOCUMENTO_NON_TROVATO` — il documento non si legge (sollevato).
* `E_MAG_CHIAMATA_NON_VALIDA` — famiglia diversa da `INVENTARIO`, `RETTIFICA`, `TRASFERIMENTO`, o
  id nullo o non positivo (sollevato).

I motivi non si sollevano qui: li solleva la registrazione che legge il primo.

---

### Test

* `db/pgtap/magazzino/test-capability-documenti-interni-v1.sql` (test 10-13): i motivi
  dell'inventario e della rettifica letti dalla capability.
* `db/pgtap/magazzino/test-fn-posta-trasferimento-v1.sql` (test 6): la riga senza ubicazioni
  nello stesso magazzino, rifiutata dalla registrazione.
* `db/pgtap/magazzino/test-inventario-alla-data-v1.sql`: il giorno non finito, il giorno chiuso per le
  tre famiglie, la merce già uscita.
* `db/pgtap/magazzino/test-documenti-interni-merce-e-identita-v1.sql` (test 1-14): la merce che manca a
  una rettifica e a un trasferimento, l'ordine delle righe nei due versi, il seriale, i blocchi
  fra scaffali e fra magazzini.
* I pgTAP delle tre registrazioni, che fissano le frasi.

---

### Note di migrazione

* 2026-09-22 — nasce per inventario e rettifica: le condizioni per registrare escono dalle due registrazioni e passano in una sede
  sola, letta anche dalla capability. La prima stesura rispondeva `DOCUMENTO_NON_CONFERMATO`
  anche su un documento registrato.
* 2026-09-28 — entra la terza famiglia, il trasferimento interno, con le tre domande per riga.
* 2026-12-10 — entrano il giorno non finito, il giorno chiuso e la merce
  già uscita.
* 2026-12-12 — la merce di rettifica e trasferimento, movimento per
  movimento; prima il rifiuto arrivava solo dalla primitiva, alla scrittura.
* 2026-12-22 — i motivi delegati prendono il vestito da `script.fn_motivo_delegato`: il giorno chiuso e la merce di
  rettifica e trasferimento portano anche loro la ragione della primitiva nel dettaglio, e quella della merce non si
  perde più sotto `MERCE_NON_DISPONIBILE`.

---

{% include-markdown "signature-core.md" %}
