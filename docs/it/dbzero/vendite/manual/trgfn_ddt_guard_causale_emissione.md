## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_ddt_guard_causale_emissione`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt](/dbzero/vendite/tabelle/ddt) — la bolla che si emette
> * [vendite.ddt_righe](/dbzero/vendite/tabelle/ddt_righe) — le righe, col prezzo e l'aliquota
> * [config.causali_trasporto](/dbzero/config/tabelle/causali_trasporto) — perché la merce viaggia, e che cosa ne segue
> * [config.messaggi_errore](/dbzero/config/tabelle/messaggi_errore) — le frasi dei codici
>
> Approfondimento funzioni:
>
> * [script.fn_check_ddt_emittibile](/dbzero/script/funzioni/fn_check_ddt_emittibile) — la sede delle regole
> * [vendite.fn_cambia_stato_ddt](/dbzero/vendite/funzioni/fn_cambia_stato_ddt) — il verbo che emette
> * [vendite.trgfn_ddt_guard_transizione](/dbzero/vendite/funzioni/trgfn_ddt_guard_transizione) — il passaggio, e la bolla senza righe
> * [vendite.trgfn_ddt_guard_indirizzi_obbligatori](/dbzero/vendite/funzioni/trgfn_ddt_guard_indirizzi_obbligatori) — gli indirizzi
> * [vendite.trgfn_ddt_guard_transizione_approvazione](/dbzero/vendite/funzioni/trgfn_ddt_guard_transizione_approvazione) — i prezzi da approvare
> * [vendite.trgfn_ddt_guard_cliente_emissione](/dbzero/vendite/funzioni/trgfn_ddt_guard_cliente_emissione) — il cliente da verificare o sospeso
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — l'emissione vista dall'operatore

---

### 🎯 Scopo Principale

Ferma l'emissione di una bolla che non dice perché la merce viaggia, o le cui righe non tornano con quel perché: senza cliente, senza prezzo,
senza aliquota, con un onere fuori posto.

⚠️ Il nome parla della sola causale, ed è rimasto quello di quando il motivo era uno. Oggi è il controllo del **valore** della bolla.

---

### ⭐ L'intento si dichiara, non si indovina

Una bolla ammette righe senza prezzo: campioni, trasferimenti, conto lavoro. Ma una riga senza prezzo, da sola, è ambigua: una scelta o una dimenticanza?
Invece di indovinarlo dall'assenza, il sistema lo fa dichiarare con un campo che l'operatore compila già, la causale di trasporto.

Così un prezzo dimenticato diventa un errore all'emissione, e non una bolla classificata male che più tardi andrebbe in commessa senza prezzo.

In **bozza** manca quello che manca: la bolla si lavora, e si dichiara completa quando esce.

---

### Che cosa pretende

| Regola | Codice |
| --- | --- |
| la causale c'è | `E_DDT_CAUSALE_OBBLIGATORIA` |
| se la causale manda merce a un cliente, la bolla ha il cliente | `E_DDT_CLIENTE_OBBLIGATORIO` |
| se la causale è fatturabile, ogni riga attiva ha un prezzo **risolvibile** | `E_DDT_PREZZO_NON_RISOLVIBILE` |
| ogni riga attiva che porta un prezzo porta anche l'aliquota | `E_DDT_RIGA_IVA_MANCANTE` |
| fra le righe c'è almeno della merce, non solo oneri | `E_DDT_EMISSIONE_SOLO_ONERI` |
| nessun onere che non verrebbe mai fatturato | `E_DDT_ONERE_NON_FATTURABILE` |
| nessun addebito del trasporto che il cliente non deve | `E_DDT_TRASPORTO_NON_DOVUTO` |

Se una causale è fatturabile, e se vuole un cliente, lo dicono due colonne del vocabolario, non il suo codice. Un caso dubbio si risolve cambiando la
configurazione.

---

### ⚠️ Prezzo risolvibile non è prezzo presente

Una riga che evade un ordine può non avere un prezzo suo: lo legge dalla riga d'ordine, attraverso il legame. Pretendere il prezzo sulla riga di bolla
fermerebbe un caso giusto. Vale per questo controllo come per l'interfaccia.

Con una causale non fatturabile i prezzi non si guardano.

---

### ⭐ L'aliquota si lega al prezzo, non alla causale

Una riga con un prezzo entra nel riepilogo IVA della bolla qualunque sia la causale, e un conto visione può avere dei prezzi. Senza aliquota darebbe un
imponibile pieno con imposta zero, su un foglio che si stampa e si consegna. Il controllo ha quindi lo stesso perimetro del riepilogo che protegge.

Per la stessa ragione guarda il prezzo **scritto sulla riga**, non quello ereditato dall'ordine: una riga dal prezzo solo ereditato nel riepilogo non entra.

⛔ L'aliquota non è obbligatoria sulla colonna. L'ordine può non averla, e la sua evasione la copia così com'è: un vincolo farebbe fallire l'evasione con un
errore tecnico, invece di chiederla a chi la può fornire.

---

### Gli oneri

* **Solo oneri**: una bolla porta merce. Un addebito senza merce si fa in commessa.
* **Mai fatturato**: un onere su una bolla con causale non fatturabile, anche copiato dall'ordine; oppure scritto a mano su una bolla il cui ordine si fattura
  alla conferma, quando la bolla in commessa non ci va.
* **Trasporto non dovuto**: un onere di trasporto su una bolla in porto assegnato, dove paga il destinatario al vettore, o con addebito a terzi.

È un errore e non un avviso: un addebito perso non lo vede nessuno.

---

### Chi decide, e chi solleva

Le regole non stanno qui. Le valuta `script.fn_check_ddt_emittibile`, la stessa che spegne il pulsante «Emetti»; questo guard prende dalla risposta i motivi
suoi e li solleva. Gli altri guard dell'emissione fanno lo stesso coi loro.

⚠️ Un motivo che non riconosce lo lascia passare, perché tocca a un altro guard. Ne segue che un motivo nuovo nella check vuole il suo ramo in uno dei guard:
senza, il pulsante sarebbe spento ma l'emissione passerebbe.

Gli errori si vedono uno alla volta: corretto il primo, l'emissione può fermarsi sul secondo.

---

### Nella frase, il numero di riga

La frase la legge una persona, che sulla bolla cerca il numero di riga. L'id va nel contesto, per chi fa diagnosi. Nessuno di questi errori accende un campo:
la richiesta è «emetti», ed è la situazione della bolla a non permetterlo.

---

### ⚠️ Che cosa oggi non copre

* **La frase del prezzo mancante mostra l'id della riga**, non il suo numero: chi la legge non trova quella riga sulla bolla. Gli altri motivi di riga portano
  il numero. (DD-6)

---

### Codici errore

I sette della tabella qui sopra. Sono tutti «l'operazione non si può fare in questo stato».

---

### Test

* `db/pgtap/vendite/test-ddt-solo-trasporto-causale-v1.sql` — la causale, e il prezzo risolvibile.
* `db/pgtap/vendite/test-fn-genera-ddt-riconsegna-eredita-v1.sql` — l'aliquota, nelle combinazioni di causale e prezzo.
* `db/pgtap/vendite/test-ddt-onere-emissione-v1.sql` — gli oneri.
* `db/pgtap/vendite/test-ddt-trasporto-non-dovuto-v1.sql` — il trasporto non dovuto.
* `db/pgtap/vendite/test-esecutivi-ba-coppia-v1.sql` — il cliente obbligatorio.

⚠️ «Bolla di solo trasporto» vuol dire due cose insieme: causale non fatturabile **e** righe senza prezzo. Chi costruisce una bolla di prova con la causale di
vendita e una riga senza prezzo si ferma sul prezzo, non sull'aliquota.

---

### Note di migrazione

* 2026-08-28 — arriva la regola dell'aliquota (brief-db-ddt-riconsegna-eredita-testata).
* 2026-10-09 — arriva il cliente obbligatorio (brief-db-esecutivi-ba-coppia).
* 2026-11-03 — arrivano le tre regole sugli oneri (brief-db-addebito-trasporto-ordine).

---

{% include-markdown "signature-core.md" %}
