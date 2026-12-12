## 📘 Documentazione Concettuale – Funzione `magazzino.fn_posta_trasferimento`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.trasferimenti](/dbzero/magazzino/tabelle/trasferimenti) — la testata che porta a `POSTED`
> * [magazzino.trasferimenti_righe](/dbzero/magazzino/tabelle/trasferimenti_righe) — le righe da spostare
> * [magazzino.movimenti](/dbzero/magazzino/tabelle/movimenti) — dove finiscono l'uscita e l'entrata
>
> Approfondimento funzioni:
>
> * [magazzino.fn_posta_rettifica](/dbzero/magazzino/funzioni/fn_posta_rettifica) — la gemella della stessa famiglia di documenti
> * [magazzino.fn_scrivi_movimento](/dbzero/magazzino/funzioni/fn_scrivi_movimento) — la primitiva che chiama due volte per riga
> * [script.fn_check_documento_interno_registrabile](/dbzero/script/funzioni/fn_check_documento_interno_registrabile) — le condizioni per registrare
> * [script.fn_sorgente_provenienza](/dbzero/script/funzioni/fn_sorgente_provenienza) — la sorgente da scrivere sui movimenti
> * [script.fn_available_actions_documento_interno](/dbzero/script/funzioni/fn_available_actions_documento_interno) — la capability comune dei documenti interni
>
> Guide:
>
> * [Linee guida SQL](/linee-guida-sql) — §12.5.2 la madre chiama la check

---

### 🎯 Scopo Principale

**Registra un trasferimento interno confermato**: per ogni riga scrive con la primitiva
l'uscita dalla partenza (`TRASF_OUT`) e l'entrata nell'arrivo (`TRASF_IN`), poi porta la
testata a `POSTED`. Una transazione sola; ritorna, riga per riga, i due movimenti scritti.

Ha la forma delle registrazioni di inventari e rettifiche: il permesso in testa, la porta
(`zeroerp.magazzino_posting_trasferimento`), i rifiuti sulla testata (non trovata, non
`CONFIRM`, senza righe) e il «tutto o niente». Cambia ciò che scrive: due movimenti per riga
invece di uno.

---

### È un verbo: il permesso viene per primo

La prima cosa che fa è chiedere il permesso dell'azione `registra_magazzino`, lo stesso delle
altre registrazioni di magazzino (`E_PERMESSO_NEGATO`, anche senza un utente in sessione). Gira
con i permessi del **proprietario** delle tabelle: è la sola strada verso la primitiva.

Poiché gira da proprietario, la sicurezza di riga qui non vale: il perimetro dell'operatore lo
rimette lo stesso predicato della policy, applicato al magazzino di **partenza** nella lettura
della testata. Fuori perimetro il trasferimento **non c'è** (`E_MAG_DOCUMENTO_NON_TROVATO`), e
non si prende nessun lock. L'arrivo non si controlla di nuovo: è della stessa azienda della
partenza per il guard della testata.

---

### Le condizioni per registrare non sono scritte qui

Le dice [script.fn_check_documento_interno_registrabile](/dbzero/script/funzioni/fn_check_documento_interno_registrabile),
e questa funzione ne solleva il **primo motivo**. Per il trasferimento i motivi sono, in
ordine: lo stato non `CONFIRM`; nessuna riga; nello stesso magazzino, una riga senza le due
ubicazioni, perché partenza e arrivo coinciderebbero
(`E_MAG_TRASFERIMENTO_STESSA_POSIZIONE`); una riga che la primitiva rifiuterebbe in uscita dal
magazzino di partenza; una riga che rifiuterebbe in entrata nel magazzino di arrivo; un articolo che
un inventario registrato, in partenza o in arrivo, ha già contato alla data del trasferimento o dopo
(`E_MAG_REGISTRO_CHIUSO`); la merce, movimento per movimento nell'ordine in cui questa funzione li
scrive: un'uscita che non la trova o la trova bloccata, un seriale fuori posto. Le due domande sulla riga sono la verifica di riga della primitiva, con il codice della riga (l'ubicazione che non è
di quel magazzino, il lotto o il seriale mancanti o non ammessi, l'articolo non gestito).

La testata si blocca in scrittura **prima** della check: è il lock che serializza due
registrazioni dello stesso documento. Subito dopo si prendono insieme i lucchetti di tutte le righe, in
partenza **e** in arrivo ([fn_prendi_lucchetti_registro](/dbzero/magazzino/funzioni/fn_prendi_lucchetti_registro)):
due trasferimenti incrociati fra gli stessi magazzini si aspettano, e non si bloccano a vicenda.

---

### Che cosa scrive

* per ogni riga, in ordine di id, **due movimenti**: l'uscita dal magazzino e dall'ubicazione di
  partenza, con la quantità negativa, e l'entrata nel magazzino e nell'ubicazione di arrivo, con
  la quantità positiva; lotto e seriale sono gli stessi;
* tutti e due con la **stessa sorgente** (il documento `TRASFERIMENTO` e la riga) e la stessa
  **data**, l'inizio del giorno operativo della data del trasferimento: non c'è merce in
  viaggio;
* tutti e due con il **`transfer_uid`** del trasferimento: è ciò che lega l'entrata alla sua
  uscita. L'uscita va alla media corrente della partenza; l'entrata non riceve un costo: costo e
  valore li prende la primitiva dall'uscita della **stessa riga**, con lo stesso lotto e lo stesso
  seriale. Spostare merce non ne cambia il valore, lo sposta.

Che la merce ci sia lo dice prima la check, coi codici della primitiva; la primitiva resta la
rete alla scrittura, e un suo rifiuto annulla tutto.

⭐ **Lo spostamento fra scaffali dello stesso magazzino non guarda i blocchi.** Sull'uscita la
funzione passa alla primitiva il magazzino di arrivo (`p_magazzino_arrivo_id`): quando è lo stesso
della partenza la merce non lascia il magazzino, e un blocco, che sta sul magazzino intero, non
la ferma. Il fisico dello scaffale di partenza si guarda sempre. Fra due magazzini i blocchi
contano, come per ogni uscita.

---

### ⚠️ Che cosa oggi non copre

* **L'applicazione non conosce ancora la famiglia.** Il pulsante «Registra» ha la sua capability,
  [script.fn_available_actions_trasferimento](/dbzero/script/funzioni/fn_available_actions_trasferimento),
  ma il backend conosce l'inventario e la rettifica: oggi il verbo si chiama solo dal database.

---

### Codici errore

* `E_PERMESSO_NEGATO` — manca il permesso `registra_magazzino`, o manca l'utente in sessione.
* `E_MAG_CHIAMATA_NON_VALIDA` — il trasferimento manca o non è un identificativo valido.
* `E_MAG_DOCUMENTO_NON_TROVATO` — trasferimento inesistente, o con la partenza fuori perimetro.
* `E_MAG_DOCUMENTO_TRANSIZIONE_NON_AMMESSA` — il trasferimento non è in `CONFIRM`.
* `E_MAG_DOCUMENTO_SENZA_RIGHE` — il trasferimento non ha righe.
* `E_MAG_TRASFERIMENTO_STESSA_POSIZIONE` — nello stesso magazzino, una riga senza le due
  ubicazioni.
* il primo motivo di una riga non postabile, in uscita o in entrata, con il codice della check.
* `E_MAG_REGISTRO_CHIUSO` — un inventario registrato in uno dei due magazzini ha già contato un articolo
  alla data del trasferimento o dopo.
* `E_SORG_CONF` — il tipo `TRASFERIMENTO` non è a catalogo in `config.sorgenti` o non è attivo
  (dal BB che compone la sorgente).
* i codici della primitiva, se una riga viene rifiutata alla scrittura (fra questi la giacenza
  insufficiente sull'uscita).

---

### Test

`db/pgtap/magazzino/test-fn-posta-trasferimento-v1.sql`: lo spostamento fra due ubicazioni
dello stesso magazzino e fra due magazzini, la coppia di movimenti con il `transfer_uid` e
l'entrata al costo dell'uscita, le giacenze dopo, le due ubicazioni uguali o mancanti nello
stesso magazzino, `POSTED` chiesto al verbo dello stato, le righe congelate dopo la
registrazione. `db/pgtap/magazzino/test-registro-lucchetti-e-valore-v1.sql`: spostare tutto fra due
scaffali lascia il valore com'era, e con due lotti ogni arrivo prende il valore della sua uscita.
`db/pgtap/magazzino/test-documenti-interni-merce-e-identita-v1.sql`: la merce che manca detta prima
del clic, e lo spostamento fra scaffali con tutta la merce bloccata, che si registra e lascia il
blocco aperto.

---

### Note di migrazione

* 2026-09-28 — nasce con il trasferimento interno (`brief-db-magazzino-lotto-3-scarico-da-ddt`),
  già come verbo con il permesso in testa.
* 2026-11-08 — la sorgente dei movimenti diventa il documento con la riga (prima il tipo
  `TRASFERIMENTO_RIGA`, ritirato), composta da `script.fn_sorgente_provenienza`.
* 2026-12-10 — `brief-db-revisione-magazzino`: i lucchetti di partenza e arrivo, e la gemella per riga;
  il rifiuto su un giorno già contato da un inventario, in partenza o in arrivo.
* 2026-12-12 — `brief-db-revisione-magazzino`: l'uscita passa alla primitiva il magazzino di
  arrivo, e nello stesso magazzino non guarda i blocchi.

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
