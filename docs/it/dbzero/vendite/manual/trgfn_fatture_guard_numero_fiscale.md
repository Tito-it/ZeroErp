## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_fatture_guard_numero_fiscale`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la tabella su cui è montato
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_fatture_guard_data_numerata](/dbzero/vendite/funzioni/trgfn_fatture_guard_data_numerata) — il fratello che ferma la data
> * [vendite.trgfn_fatture_numerata_non_annulabile](/dbzero/vendite/funzioni/trgfn_fatture_numerata_non_annulabile) — il fratello che ferma l'annullamento
> * [vendite.fn_porta_recupero_numeri_aperta](/dbzero/vendite/funzioni/fn_porta_recupero_numeri_aperta) — la sola porta
> * [vendite.fn_recupera_numeri_fatture](/dbzero/vendite/funzioni/fn_recupera_numeri_fatture) — il verbo che la apre
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — il recupero dei numeri e la correzione di una fattura numerata

---

### 🎯 Scopo Principale

Impedisce di cancellare una fattura che ha un numero fiscale, e di cambiarne registro, anno, serie o numero.

La numerazione consuma un progressivo del registro. Una fattura numerata che sparisce, o che cambia numero, lascia un
buco nella sequenza fiscale.

---

### Conta il numero, non lo stato

Il guard scatta su ogni modifica o cancellazione di una fattura che **ha già** un numero. Non guarda lo stato: la fattura
si numera mentre è ancora emessa, e una soglia per stato lascerebbe una finestra. È la stessa scelta dei due fratelli.

* La **numerazione** passa: prima di lei il numero non c'era.
* Una modifica che **non tocca** registro, anno, serie e numero passa. Si confrontano i valori: riscrivere gli stessi non
  è un cambio.

---

### ⛔ Una porta sola, e stretta

Il recupero dei numeri può riportare il numero **a vuoto**, lasciando fermi registro, anno e serie. Nient'altro: anche a
porta aperta la fattura non si cancella, e un numero non diventa un altro numero.

La porta si apre solo dall'interno di quel verbo, e solo per il proprietario della tabella. Per l'applicazione è sempre
chiusa. La correzione di una fattura numerata non ne ha bisogno: il numero lo tiene.

---

### È la rete, non il primo controllo

I percorsi che cancellano fatture hanno già i loro controlli, con frasi che dicono che cosa fare. Questo guard vale per
ogni altra strada, e per la fattura che prende il numero fra il controllo e la cancellazione.

Il messaggio porta il **numero** della fattura, quello scritto sul documento, e un bersaglio che la apre. Su una modifica
il contesto dice anche quali valori cambiavano.

---

### Codici errore

* `E_FATTURA_NUMERATA_NON_CANCELLABILE` — cancellazione di una fattura numerata.
* `E_FATTURA_NUMERO_NON_MODIFICABILE` — cambio di registro, anno, serie o numero.

---

### Test

* `db/pgtap/vendite/test-fatture-guard-numero-fiscale-v1.sql` — che cosa passa e che cosa si ferma, caso per caso.
* `db/pgtap/vendite/test-recupera-numeri-fatture-v1.sql` — la porta, chiusa per l'applicazione.
* `db/pgtap/dbops/test-immutabilita-parla-per-prima-v1.sql` — il guard parla prima degli altri controlli della tabella.

---

{% include-markdown "signature-core.md" %}
