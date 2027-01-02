# Guida — L'utility: per quale tipo di business lavora l'azienda

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> **Destinatari**: chi configura ZeroErp per un'azienda, analisti funzionali, sviluppatori. È la prima guida da
> leggere per capire come lo stesso programma serve attività diverse
>
> **Vedi anche** — schemi DB:
>
> * [config.utilities](/dbzero/config/tabelle/utilities) — l'elenco dei tipi di business
> * [anagrafiche.emittenti_fiscali_utilities](/dbzero/anagrafiche/tabelle/emittenti_fiscali_utilities) — quali business tratta ogni azienda
> * [config.utilities_tipi_ruolo](/dbzero/config/tabelle/utilities_tipi_ruolo) — quali ruoli (cliente, fornitore…) sono ammessi in un business
> * [config.listini_tipologie_utilities](/dbzero/config/tabelle/listini_tipologie_utilities) — quali tipi di listino ha un business
> * [config.tipi_utenze](/dbzero/config/tabelle/tipi_utenze) — gli usi della fornitura, dove il business li distingue
> * [vendite.listini](/dbzero/vendite/tabelle/listini) — i listini, ognuno di un business
> * [vendite.fatturazione_pipeline](/dbzero/vendite/tabelle/fatturazione_pipeline) — i passi della fatturazione, comuni o di un business
>
> **Vedi anche** — funzioni e trigger DB:
>
> * [anagrafiche.fn_utilities_emittente](/dbzero/anagrafiche/funzioni/fn_utilities_emittente) — i business che un'azienda può attivare e quelli che gestisce
> * [anagrafiche.fn_business_pronto](/dbzero/anagrafiche/funzioni/fn_business_pronto) — che cosa manca a un'azienda e a un suo business per la prima fattura
> * [config.fn_tipologia_listino_ammessa](/dbzero/config/funzioni/fn_tipologia_listino_ammessa) — il business ammette quel tipo di listino
> * [anagrafiche.fn_parametri_importo_utility](/dbzero/anagrafiche/funzioni/fn_parametri_importo_utility) — gli arrotondamenti effettivi per azienda e business
> * [vendite.trgfn_listini_guard_tipologia_utility](/dbzero/vendite/funzioni/trgfn_listini_guard_tipologia_utility) — un listino nasce solo di un tipo ammesso per il suo business
> * [config.trgfn_utilities_guard_pdp_su_aperta](/dbzero/config/funzioni/trgfn_utilities_guard_pdp_su_aperta) — un business aperto all'iscrizione non passa a chiedere il contatore
>
> **Vedi anche** — guide correlate:
>
> * [Gli emittenti fiscali](/guide/emittenti-fiscali) — come si accende un business su un'azienda
> * [Generazione di un cliente](/guide/generazione-cliente)
> * [Gestione delle istanze utility](/guide/gestione-delle-istanze-utility)
> * [Gestione listini](/guide/gestione-listini)
> * [Fatturazione](/guide/fatturazione)

---

## In una frase

**ZeroErp è uno solo; l'utility gli dice per quale tipo di business sta lavorando.**

Vendere gas non è come vendere scarpe, e vendere scarpe non è come fare mobili su misura. Clienti, documenti,
magazzino e fatture però servono a tutti. ZeroErp tiene in comune ciò che è uguale, e usa l'utility per
distinguere ciò che cambia.

## Il nome può ingannare

In italiano «utility» fa pensare a gas, luce e acqua. In ZeroErp la parola è più larga:

> **utility = tipo di business.**

Il gas è un'utility, ma possono esserlo anche un negozio, una ferramenta, un calzaturificio o un mobilificio. Il
nome viene dal settore in cui il progetto è nato, ed è rimasto nelle tabelle e nelle maschere.

Il programma parte con cinque utility:

| Codice | Business | Ha un contatore? |
| --- | --- | :---: |
| `ENE` | Energia elettrica | sì |
| `GAS` | Gas naturale | sì |
| `ACQ` | Acqua potabile | sì |
| `TEL` | Telefonia | no |
| `BASE` | Il commercio e i servizi in generale | no |

**«Base» è il punto di partenza di chi vende prodotti o servizi.** Un negozio può lavorare su «Base» così com'è. Si
aggiunge un'utility sua quando serve tenerlo distinto: listini separati, registri separati, regole diverse.

## Tre esempi

### La ferramenta

«Rossi Ferramenta» vende al banco e alle imprese. Lavora con **una** utility, «Base». Fa preventivi, ordini, bolle e
fatture, e non vede niente che riguardi contatori o letture.

### La società del gas che apre un negozio

«Energia Verde» fornisce gas e ha anche un negozio di caldaie. Gestisce **due** utility, `GAS` e `BASE`.

Il signor Bianchi compra da tutte e due. Nel programma è **una persona sola**, con i suoi dati scritti una volta, ma ha
**due conti**: quello del gas e quello del negozio. Ogni conto ha i suoi prezzi e i suoi documenti, e la bolletta non si
mescola con la caldaia.

### Il gruppo con due aziende

Nello stesso ZeroErp ci sono una società del gas e un mobilificio. Ognuna accende **solo il suo** business. Chi
lavora nel mobilificio non può creare per sbaglio un cliente del gas: il programma lo rifiuta.

## Che cosa è uguale per tutti, e che cosa cambia

| Uguale per ogni business | Può cambiare da un business all'altro |
| --- | --- |
| Le persone e le società in anagrafica | I conti del cliente: uno per business |
| Gli articoli del catalogo | I listini, e i tipi di listino ammessi |
| I documenti: preventivo, contratto, ordine, bolla, fattura | I registri che danno il numero alle fatture, se si vogliono separati |
| Il magazzino | I passi della fatturazione |
| Gli incassi | Gli arrotondamenti del totale e la fattura minima |
| I permessi e la traccia di chi ha fatto cosa | L'obbligo del contatore, e gli usi della fornitura (domestico, altri usi…) |

⚠️ **Gli articoli non appartengono a un business.** Una caldaia è un articolo e basta: a dire in quale business e a
quale prezzo si vende è il listino.

## Come si decide il business di un documento

Quasi mai lo sceglie l'operatore, perché il programma lo sa già:

```text
l'azienda      dice quali business tratta        (Energia Verde: GAS e BASE)
     |
il conto       del cliente è di UN business      (Bianchi, conto del gas)
     |
il documento   prende il business dal conto      (il suo contratto è GAS)
     |
prezzi e fatturazione seguono quel business
```

Per questo il primo passo giusto è scegliere il **conto** giusto. Il resto viene da sé.

Un caso particolare: una bolla o un reso **senza cliente** (per esempio merce che si sposta) non ha un conto, quindi
non ha nemmeno un business.

## La regola comune e la sua versione

La fatturazione mostra bene l'idea. I suoi passi sono scritti in una configurazione, e il programma cerca **dal più
preciso al più generale**:

1. ci sono passi scritti per questo business e questo tipo di documento? Usa quelli;
2. altrimenti, ce ne sono per questo business?
3. altrimenti, per questo tipo di documento?
4. altrimenti, usa quelli comuni.

Ogni passo, a sua volta, può indicare **quale versione** del calcolo usare. Così un business con un calcolo suo ha la sua
versione, e tutti gli altri continuano a usare quella comune senza accorgersene.

⛔ Nel codice comune non si scrive «se è gas, allora…». Si chiede qual è la versione per quel business. Altrimenti ogni
business nuovo costringerebbe a toccare quello che funziona già per gli altri.

## Aggiungere un business

Un mobilificio vuole listini e registri suoi. Nell'ordine:

| # | Che cosa | Dove | Se manca |
| --- | --- | --- | --- |
| 1 | La riga dell'utility: codice, descrizione, e se chiede il contatore | Pannello di configurazione | Il business non esiste |
| 2 | I ruoli ammessi: almeno l'azienda che emette e il cliente | Matrice Utilities/Ruoli | Senza il ruolo dell'azienda il business non si accende. Senza quello del cliente si accende, ma **sparisce dalla scelta** quando si crea un conto, e nessun messaggio lo dice |
| 3 | I tipi di listino ammessi, per esempio prodotti e servizi | Matrice Utility/Tipi di listino, dal super admin | Non si può creare un listino |
| 4 | Il business acceso sull'azienda | Scheda dell'emittente, dal super admin | Non si può creare un conto cliente |
| 5 | Listini, registri e passi della fatturazione suoi | Solo dove servono diversi | Registri e passi usano quelli comuni; senza listino il programma non ha un prezzo da proporre |

Un tipo di listino del passo 3 si può anche spegnere. I listini di quel tipo che ci sono restano e danno ancora i
prezzi, ma non se ne creano di nuovi, e gli articoli di quel tipo non entrano più in offerte e contratti nuovi.

⛔ Un business acceso su un'azienda **non si spegne**. Se è stato un errore si cancella, ma solo finché nessun conto e
nessun documento lo usano.

## Il business è pronto?

Un business acceso non è ancora un business che arriva alla fattura. Che cosa manca lo dice una lettura sola,
[anagrafiche.fn_business_pronto](/dbzero/anagrafiche/funzioni/fn_business_pronto): una riga per ogni azienda e per ogni
business che l'azienda gestisce.

**Un blocco** impedisce di arrivare alla fattura. Il business è pronto quando non ne ha nessuno:

| Blocco | Che cosa succede se resta |
| --- | --- |
| Il ruolo cliente non è ammesso | Il business non si può scegliere creando il conto |
| Nessun tipo di listino ammesso | Non nasce un listino, e nessun articolo entra in offerte e contratti |
| La fattura non ha un registro | La fattura non si emette |
| Un documento che porta alla fattura (ordine, bolla, commessa) non ha un registro acceso | Il documento non nasce |

**Un avviso** non cambia la risposta: alla prima fattura si arriva lo stesso, ma c'è qualcosa da sistemare:

| Avviso | Che cosa succede se resta |
| --- | --- |
| Nessun listino in vigore con almeno un articolo | Il prezzo si scrive a mano: il programma non ne ha uno da proporre |
| Le note di credito o di debito non hanno un registro | La prima nota si ferma |
| Il reso o la distinta di incasso non hanno un registro acceso | Il documento non nasce |
| Un passo della fatturazione scritto per il business usa un processo senza la sua regola di ripresa | Il processo gira, ma la sua corsa non resta registrata: se il lotto si rilancia, il programma non sa se saltarlo o riprenderlo |

I registri nascono con l'azienda: mancano solo se qualcuno li ha spenti o scollegati. Le aziende spente o ritirate non
compaiono, perché non ci nasce più niente di nuovo.

La lettura non ha regole sue: chiede a chi fermerebbe davvero l'operatore. L'unica eccezione è l'avviso del listino.

### «Supportato» è un'altra cosa

La colonna `supportato` di [config.utilities](/dbzero/config/tabelle/utilities) è una dichiarazione su **ZeroErp**, non
sull'azienda: dice che il percorso di quel business, dal cliente alla prima fattura, è coperto da una prova automatica.
Nasce accesa solo su `BASE`, e si cambia dal pannello di configurazione. Non vieta niente: un business non supportato si
accende e si usa come gli altri.

## Quando la configurazione non basta

La domanda è: **quel business ha solo valori diversi, o ha regole diverse?**

* **Valori diversi** (altri prezzi, altri registri, altri arrotondamenti): basta la configurazione.
* **Regole diverse** (la bolletta calcolata dalle letture del contatore): serve software scritto per quel business, cioè
  un **modulo verticale**. Si appoggia alla parte comune e non la copia.

## Che cosa oggi non c'è

* **Aggiungere un'utility non accende da sola un modulo.** La riga dice che il business esiste; niente la collega a
  funzioni in più.
* **I moduli verticali sono da costruire.** I consumi di gas, energia e acqua si possono portare in fatturazione solo
  come riga unica: la scomposizione in materia, trasporto, oneri e imposte non c'è.
* **L'articolo non ha varianti** come taglia, colore o finitura.
* **I workflow delle pratiche** si distinguono per azienda e tipo di pratica, non per business.

## Le parole da non confondere

| Parola | Che cosa vuol dire |
| --- | --- |
| **Utility** | Il tipo di business: gas, negozio, mobilificio |
| **Utility con contatore** | Un business che consegna in un punto fisico misurato: gas, energia, acqua |
| **Istanza utility** | Il rapporto di una persona con un business: «Bianchi, gas, in via Roma 3». Senza contatore il programma la crea da sé |
| **Conto (billing account)** | Il conto su cui si fattura quel rapporto |
| **Azienda (emittente fiscale)** | Chi emette i documenti. Può trattare più business |

---

{% include-markdown "signature-core.md" %}
