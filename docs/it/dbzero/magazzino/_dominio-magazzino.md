> **Ultimo aggiornamento**: 6 dicembre 2026

### 🏗️ Lo stato del dominio `magazzino`

La merce ha **una porta sola** per entrare e uscire: la primitiva
`magazzino.fn_scrivi_movimento`. Il registro dei movimenti e la copia del valore non sono
scrivibili dall'applicazione: ci arrivano soltanto le **operazioni**, ciascuna con il proprio
verbo, che chiamano la porta una volta per movimento nella stessa transazione.

Le operazioni che oggi muovono merce:

* l'**inventario** (`fn_posta_inventario`), che registra le differenze fra il contato e il
  registro, e il primo carico di un articolo;
* la **rettifica** (`fn_posta_rettifica`), la correzione a mano;
* il **trasferimento interno** (`fn_posta_trasferimento`), fra due ubicazioni dello stesso
  magazzino o fra due magazzini dello stesso emittente, senza trasporto;
* la **bolla di vendita** (`vendite.fn_posta_ddt`): lo scarico all'emissione e, per la bolla
  di trasferimento, l'arrivo alla consegna;
* il **reso** (`vendite.fn_posta_reso`): il carico della merce che rientra, al costo al quale
  era uscita.

Lo **storno** di un'operazione registrata lo scrive `fn_storna_movimenti_sorgente`, che i
verbi di annullo (della bolla, del reso) chiamano. Il **blocco manuale** di merce per
qualcuno si apre e si libera con `fn_apri_blocco` e `fn_libera_blocco`. La **disponibilità**
ha una vista e un controllo. La vista somma la giacenza e i blocchi aperti, per articolo e
magazzino. Il controllo dell'uscita parte dalla stessa somma, ma guarda anche la merce del lotto
o del seriale che esce, non conta i blocchi del documento che chiede, e per una rettifica
non conta i blocchi affatto; una causale che ammette lo stock negativo non passa dal controllo.

---

### Il disegno in una riga

```text
operazione (riga di inventario, di rettifica, di trasferimento · prelievo di bolla · rientro di reso)
   └─→ PORTA     magazzino.fn_scrivi_movimento   (l'unica scrittura: controlla, blocca, valorizza)
          └─→ registro  magazzino.movimenti   (sorgente a catalogo · quantità con segno in unità base · identità per tranche)
                 ├─→ giacenza       vw_giacenza, vw_giacenza_ubicazione     (somma del registro)
                 ├─→ valore         magazzino.valore_giacenza               (copia ricostruibile: fn_ricalcola_valore_giacenza)
                 │                    └─→ vw_costo_medio, vw_costo_medio_globale, vw_giacenza_valorizzata
                 └─→ disponibilità  vw_disponibilita, vw_disponibilita_articolo   (giacenza + blocchi aperti)
attese   magazzino.movimenti_attesi   (blocco manuale: ciò che i documenti non dicono)
```

⭐ **Il registro è l'unica scrittura che conta.** Ogni movimento porta la sua **sorgente**
(quale operazione lo ha generato: obbligatoria, a catalogo, verificata), il **verso** nella
quantità (con il segno, coerente con la causale: un guard lo pretende), la quantità in
**unità base**, e un'**identità** che è l'operazione per tranche (lotto, pezzo serializzato,
posizione). Un movimento non si spegne: si **storna**, con un movimento contrario legato
all'originale. Lo storno c'è per la bolla e per il reso. Un documento interno registrato non
si storna: si corregge con un documento nuovo.

I due cataloghi che guidano la scrittura: la **causale** (verso, rettifica, stock negativo)
e l'**articolo** (`gestito_a_magazzino`, `requires_lotto`, `requires_serial`), più il
**magazzino** (`usa_ubicazioni`: la grana del suo registro, che si cambia solo a registro
vuoto).

⭐ **La porta** (`fn_scrivi_movimento`, `SECURITY DEFINER`): controlla i parametri, la
causale, il verso, il magazzino, la **riga** (lotto, seriale, ubicazione:
`script.fn_check_riga_magazzino`), lo storno, la **posizione del pezzo serializzato**,
l'identità; in uscita blocca la coppia magazzino e articolo e rifiuta se manca merce o se la
tengono **blocchi aperti** (`script.fn_check_disponibilita_uscita`); valorizza (la media
corrente in uscita, il costo dato o la media in entrata, il costo dell'uscita gemella
nell'arrivo di un trasferimento, il costo dell'originale nello storno) e scrive registro e
copia in un colpo.

---

### ⭐ Il registro non conosce chi lo usa

Il magazzino è un servizio per gli altri domini: chi muove merce scrive il **proprio**
posting e chiama la porta, e il registro non legge le tabelle di un documento. Per questo i
posting della bolla e del reso stanno in `vendite`, non qui. Nessun oggetto dello schema
`magazzino` nomina uno schema di processo (`vendite`, `acquisti`, `pagamenti`): lo presidia
la spia `dbops.vw_magazzino_dipendenze_inverse`, che deve restare vuota.

---

### Le famiglie di oggetti

* **Anagrafiche** — `magazzini` (di un **emittente**: è l'ancora del perimetro; nascono
  dal verbo `fn_aggiungi_magazzino`), `ubicazioni`, `assets` (il pezzo serializzato, anch'esso di un
  emittente; la sua posizione la dice il registro), `lotti` (la partita di merce, anch'essa di un emittente: il codice è unico dentro
  l'azienda).
* **Documenti interni** — `inventari`, `rettifiche`, `trasferimenti`, ciascuno con le
  proprie righe: sono le **operazioni** del magazzino, e ogni riga è la sorgente dei suoi
  movimenti. Le tre famiglie hanno lo stesso ciclo: dalla bozza (`DRAFT`) alla conferma
  (`CONFIRM`), da cui si registra (`POSTED`), si annulla (`CANCEL`) o si riapre in bozza.
  * La matrice degli stati sta in una sede sola, `fn_documento_interno_transizioni`: la
    leggono il guard che la fa rispettare e la capability che disegna i pulsanti
    (`script.fn_available_actions_documento_interno`).
  * `POSTED` lo scrive solo il verbo dell'operazione; se il documento si può registrare lo
    dice `script.fn_check_documento_interno_registrabile`, la stessa check che il verbo
    solleva e che dà il motivo al pulsante «Registra».
  * Le righe si scrivono solo in bozza e si congelano con la testata; si cancella solo una
    bozza.
  * Il **magazzino** di un inventario o di una rettifica non si cambia in nessuno stato: è
    l'identità del documento, non un suo attributo, e lo rifiuta la tabella. Partenza e arrivo
    del trasferimento non sono fra le colonne che il verbo di modifica accetta, ma la tabella
    non le blocca. La `data` si modifica solo in bozza, come il resto della testata.
  * Un documento **registrato** non si lascia e non si storna: un errore si corregge con un
    documento nuovo (una rettifica, un altro inventario, il trasferimento inverso).
  * L'inventario ha un **piano** (`fn_inventario_piano`): per ogni posizione, il contato,
    il registro, la differenza e che cosa la registrazione ne farà. È la stessa sede per il
    video e per la registrazione.
* **Eventi degli asset** — `eventi_assets`: la vita di un pezzo serializzato (installazione,
  rientro, sostituzione, manutenzione). Oggi non c'è un'operazione che li registri a
  magazzino.
* **Registro e derivati** — `movimenti`, `movimenti_attesi`, `valore_giacenza` e le sette
  viste (giacenza, giacenza per ubicazione, costo medio, costo medio globale, giacenza
  valorizzata, disponibilità, disponibilità per articolo), tutte `security_invoker`.
* **Note** — `magazzino.note`, partizionata per bersaglio, con il perimetro sul padre e su
  ogni partizione.

---

### Il perimetro

Tutto ciò che porta merce o valore è sotto **row level security**: un operatore vede i
magazzini del proprio emittente e tutto ciò che vi risale, dal magazzino, dall'asset, dal
lotto, dalla testata; i verbi, che scrivono per lui, controllano lo stesso perimetro. Il lotto e il seriale sono dell'azienda, non del magazzino: si spostano
fra i magazzini della stessa azienda. Nessuna operazione attraversa due emittenti: un
trasferimento fra magazzini di emittenti diversi si rifiuta, e una riga di magazzino (un
movimento, una riga di documento, un prelievo di bolla) non può nominare il lotto o il seriale
di un'altra azienda. Gli eventi degli asset non hanno questo controllo sui loro due magazzini:
la tabella accetta un evento che nomina il magazzino di un'altra azienda (oggi nessuna
operazione li scrive). Restano fuori, per costruzione, i vocabolari uguali per tutti (`causali`,
`config.tipi_ubicazione`, `config.assets_ownership`).
Il meccanismo è quello comune del progetto:
[Linee guida SQL — sezione 10](/linee-guida-sql#10-row-level-security-rls).

---

### La porta

Tutte le tabelle di `magazzino` sono in sola lettura per l'applicazione: ogni scrittura passa da
un **verbo**, come vuole il modello dei permessi
([guida dei permessi §7.4](/guide/architettura-permessi-e-autorizzazioni#74-il-permesso-nel-verbo-di-scrittura)).
I seriali, i loro eventi e le note non hanno ancora un verbo per ogni gesto (sezione seguente).

---

### Che cosa manca ancora

* le **operazioni** degli eventi degli asset e il **ricevimento** della merce da fornitore
  (il carico del ciclo acquisti);
* le colonne «impegnata» e «in arrivo» della disponibilità: arrivano con i satelliti che le
  sanno riempire (acquisti);
* il verbo di modifica del seriale e un verbo per gli eventi dei seriali;
* un verbo per le **note**: le partizioni ci sono, ma oggi nessuno le scrive (l'applicazione
  le legge soltanto);
* una strada dall'applicazione per il **trasferimento interno**: a database ha i suoi verbi,
  dalla nascita alla registrazione, ma l'applicazione conosce solo l'inventario e la
  rettifica.

E ciò che le regole di oggi non coprono:

* ⚠️ **Il blocco manuale** ferma ogni uscita, anche quella verso il soggetto per cui è
  aperto, e l'uscita non lo chiude: resta aperto finché qualcuno non lo libera. Il verbo
  accetta lotto, seriale e ubicazione, ma il controllo somma i blocchi per articolo. È deciso
  che il blocco non fermi l'uscita verso il suo soggetto, che l'uscita lo consumi, e che si
  apra solo per articolo.
* ⚠️ **L'ubicazione in uscita** non si controlla: la merce si conta per articolo, lotto e
  seriale. In un magazzino con ubicazioni un'uscita da uno scaffale vuoto passa se la merce
  c'è altrove, e la giacenza per ubicazione va sotto zero.
* ⚠️ **L'inventario non taglia alla data**: il piano conta tutto il registro del magazzino
  al momento della registrazione, che scrive i movimenti alla data dell'inventario, e niente
  ferma il magazzino fra la conferma e la registrazione. Due inventari dello stesso magazzino
  registrati insieme possono scrivere due volte la stessa correzione. È deciso che il piano
  conti il registro fino alla data dell'inventario e che la registrazione prenda un lucchetto
  per magazzino.
* ⚠️ **Il valore a giacenza zero**: quando la quantità di un articolo in un magazzino arriva a
  zero, il valore può restare diverso da zero (l'uscita alla media arrotonda, e lo storno va al
  costo del movimento originale), e il residuo passa nel carico successivo. È deciso che a
  giacenza zero il valore si azzeri.
* ⚠️ **Le anagrafiche usate non si spengono**: un magazzino, un'ubicazione, un lotto, un
  asset, una causale che compaiono in un movimento, in un blocco (anche chiuso), in un
  documento o in una nota non si spengono più, nemmeno a saldo zero. È deciso che magazzini,
  ubicazioni, lotti e asset usati non si spengano ma si ritirino con `obsoleto_dal`, e che una
  nota non impedisca più né lo spegnimento né il ritiro.
