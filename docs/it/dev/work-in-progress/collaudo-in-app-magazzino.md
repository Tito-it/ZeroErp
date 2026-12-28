# Collaudo in-app · Magazzino: la merce entra, esce e rientra

> **Ultimo aggiornamento**: 29 dicembre 2026

> **Cos'è.** Il copione della validazione a video del magazzino: si tiene aperto accanto
> all'applicazione e si spunta, dall'alto in basso. Non è il piano: il *perché* sta
> - per la **Parte I** (inventario e rettifica, Lotto 2) in
>   [piano-be-fe-magazzino-lotto-2-motore.md](../work-done/2026/piano-be-fe-magazzino-lotto-2-motore.md)
>   (§5, §8) e nel brief chiuso
>   [brief-db-magazzino-lotto-2-bis-be-fe.md](../work-done/2026/brief-db-magazzino-lotto-2-bis-be-fe.md)
>   (R-1 … R-7);
> - per la **Parte II** (bolla e reso, Lotti 3 e 3-bis) in
>   [piano-be-fe-magazzino-lotto-3.md](../work-done/2026/piano-be-fe-magazzino-lotto-3.md) (giri A1 … C2) e nei due
>   brief DB chiusi
>   [brief-db-magazzino-lotto-3-scarico-da-ddt.md](../work-done/2026/brief-db-magazzino-lotto-3-scarico-da-ddt.md)
>   (D-L3-a … D-L3-k) e
>   [brief-db-magazzino-lotto-3-bis-carico-da-reso.md](../work-done/2026/brief-db-magazzino-lotto-3-bis-carico-da-reso.md)
>   (D-3b-a … D-3b-h);
> - per la **Parte III** (il ritiro di magazzini e ubicazioni, le causali nel pannello) in
>   [brief-db-revisione-magazzino.md](../work-done/2026/brief-db-revisione-magazzino.md) (§15.3, §15.5-§15.7).
>
> Qui c'è solo **cosa fare, cosa deve succedere, e cosa fare se non succede**.
>
> **Perché esiste.** I Lotti 2, 3 e 3-bis sono chiusi a codice su tutti i lati: DB applicato e
> verde, BE con prove sul DB vero (la matrice e i motivi di «Registra», il duplicato di
> posizione; l'emissione con e senza merce, il prelievo da lotto, il rientro dal prelievo
> scelto, i blocchi), lo smoke `smoke-magazzino-inventario-primo-carico.py`. Ma **nessun test
> monta i drawer**: la barra delle azioni di inventario e rettifica, le sezioni Prelievi e
> Rientri, i motivi dei pulsanti e la tendina del magazzino reggono sui **nomi** dei campi. Un
> nome sbagliato non fa fallire niente: lascia una sezione che non compare, o un pulsante
> spento che sembra una regola. A video è passato il solo **trasferimento interno** (prova di Tid
> del 2026-12-12): inventario, rettifica, bolla e reso non risultano ancora provati.
>
> **Un copione solo, in tre parti.** La Parte I carica la merce che la Parte II muove: si
> eseguono in quest'ordine, sullo stesso dato. Se la Parte I non carica, **fermati lì**. La
> Parte III ha un magazzino suo e si può eseguire da sola.
>
> **Stato**: ✏️ unificato il 2026-11-29 dai due copioni del 2026-09-25 (inventario e rettifica)
> e del 2026-10-14 (bolla e reso), riallineato ai dati di `dbdev`; **da eseguire**.
> Parti I e II riallineate il 2026-12-11 ai giri 1-4 della revisione (date, giorno chiuso, blocchi).
> **Ambiente**: sviluppo (`dbdev`). **Utente**: un operatore con Vendite (DDT, resi) e
> Magazzino in scrittura, e le azioni di processo `registra_magazzino`, `emetti_ddt`,
> `conferma_reso`, `blocca_merce`. ⚠️ **Non il super admin**, per tutto il copione e soprattutto
> per il §14: passa senza azioni, e i casi dei permessi sarebbero verdi per costruzione. Il
> super admin è il binding `SUPER_ADMIN`. Dal 2026-11-24 il flag `is_superuser` di Django non
> concede più niente (D-J di `brief-db-porte-aperte-dalla-sola-guc`).
> **Dove**: Magazzino → *Magazzini*, *Inventari*, *Rettifiche*, *Disponibilità*, *Movimenti*;
> Vendite → *DDT*, *Resi*, *Offerte*.

---

## ⛔ Prima di cominciare

Il dato del copione va **costruito**. Letto su `dbdev` il 2026-11-29, nell'azienda 44 (quella
con cui si lavora), è lo stesso del 2026-11-25:

* un solo magazzino, `EMITEST`: **predefinito**, «usa ubicazioni» acceso, **nessuna ubicazione**;
* tre articoli semplici gestiti a magazzino, esclusi quelli creati dagli smoke (`SMK-…`, `…GUARD…`);
* nessun articolo a lotti o a seriali, e nessun lotto né seriale;
* nessun kit con un componente gestito: i kit di `dbdev` hanno i componenti non gestiti;
* nessun movimento, nessun inventario, nessuna rettifica, nessun blocco.

Le altre aziende di `dbdev` hanno i loro magazzini (`TEST`, con due ubicazioni, inventari e
rettifiche; quelli degli smoke): servono solo al §14.4, che controlla di **non** vederli.

Il modello di due anagrafiche è cambiato dopo la stesura dei copioni d'origine. Dal 2026-11-22
il lotto appartiene all'**azienda**: nasce in quella della sessione, da «Gestisci lotti»
dell'articolo. E magazzini, ubicazioni e lotti si scrivono solo dai verbi del DB
([brief-db-magazzino-tutte-le-scritture-dal-verbo](../work-done/2026/brief-db-magazzino-tutte-le-scritture-dal-verbo.md)).
Le schermate sono le stesse. Un rifiuto con `E_PERMESSO_NEGATO` mentre crei un'anagrafica vuol
dire che l'operatore non ha il livello «tutto» su quell'oggetto: è il verbo che lo chiede.

| | Cosa | Perché conta |
| --- | --- | --- |
| **Magazzino senza scaffali, predefinito** | `EMITEST`: spegni «usa ubicazioni» (il registro è vuoto, si può). Se non si lascia spegnere, crea un magazzino nuovo senza scaffali e fallo predefinito | Il §1 è il carico semplice, senza campo ubicazione nella riga; il §7 è la bolla semplice, che senza scaffali si preleva **da sola**. Oggi `EMITEST` chiederebbe uno scaffale senza averne |
| **Magazzino con scaffali** | Un secondo magazzino della **stessa** azienda, con «usa ubicazioni» acceso e due ubicazioni `UX`, `UY` | Il §2 conta in `UY` con la merce in `UX`; il trasferimento (§8) e gli scaffali (§9.7) |
| **Articolo gestito, semplice** | Uno dei tre gestiti, senza lotto né seriale | Il carico base e la bolla base |
| **Articolo a lotti** | «Gestito a magazzino» + «Richiede lotto», e **due** lotti (`L1`, `L2`) da «Gestisci lotti» | Il §3.3 (il campo lotto che compare solo per lui), il §6, il §9.1, il §11.2 |
| **Articolo a seriali** | «Gestito a magazzino» + «Richiede Seriale», e **due** seriali: ⚠️ non c'è una schermata che li crea (gli asset non hanno scrittore dall'app), quindi via SQL, sotto | Il §6 e il §9.6 |
| **Articolo non gestito** | Uno qualunque senza «Gestito a magazzino» | Il §3.1 (il picker dell'inventario non lo propone) e il §7.4 (la bolla si emette come prima) |
| **Kit** | Un kit il cui padre **non** è gestito e almeno un componente sì. Su `dbdev` non c'è: va **costruito**. Nuovo articolo composito non gestito, con componente uno dei tre semplici gestiti. Non riusare i kit degli smoke: li ricrea ogni notte | Il §9.8 |
| **Cliente** | Un cliente dell'azienda | La bolla di vendita del §7, che porterai a Consegnata per il reso del §11 |
| **Operatori** | Uno **senza** `registra_magazzino`, uno **senza** `emetti_ddt`, uno **senza** `blocca_merce`, uno **senza** `conferma_reso`, uno con Vendite **sotto** «tutto» sui resi (anche lo stesso profilo, a turno), e uno di **un'altra azienda** | Il §14 |

I due seriali si creano da `dbdev` come proprietario (`zeroerp_owner`), sostituendo il codice
dell'articolo. Si passa dal building block di nascita `magazzino.fn_crea_asset`, la sede unica
della scrittura: un `INSERT` diretto la scavalcherebbe. Il verbo per l'operatore,
`fn_aggiungi_asset`, esiste, ma nessuna rotta del backend lo espone:

```sql
SELECT magazzino.fn_crea_asset(
         a.id, s.seriale,
         (SELECT id FROM config.stati_assets     WHERE codice_interno = 'ASSET_ST_IN_STOCK'),
         (SELECT id FROM config.assets_ownership WHERE codice_interno = 'ASSET_OWNED'),
         '{}'::jsonb,
         (SELECT emittente_fiscale_id FROM magazzino.magazzini WHERE codice = 'EMITEST'))
  FROM catalogo.articoli a
 CROSS JOIN (VALUES ('SN-COLL-001'), ('SN-COLL-002')) AS s(seriale)
 WHERE a.codice = '<codice articolo a seriali>';
```

⚠️ Il costo unitario vuoto vuol dire «alla media corrente del registro»: nel §1 scrivilo
(7 €), nel §4 lascialo vuoto apposta.

⚠️ Il §0 si fa **una volta**: i casi successivi consumano la giacenza. Dove un caso dice
«entro la giacenza», guarda prima la Disponibilità.

### Le date: un inventario chiude il suo giorno

Un inventario vale alla **fine** del giorno che porta: si registra solo dal giorno **dopo**. Una volta
registrato chiude quel giorno e i precedenti, per gli articoli contati in quel magazzino (l'articolo
intero, su tutti gli scaffali). Gli altri articoli e gli altri magazzini restano liberi. La data
proposta è oggi, quindi va **cambiata**. Con **G** = il giorno in cui cominci (scrivilo qui: ______):

| Documento | Data |
| --- | --- |
| §1, primo carico senza scaffali | **G−4** |
| §2.1, 5 pezzi in `UX` | **G−4** |
| §2.2, 12 pezzi in `UY` | **G−3** |
| §4, rettifica −5 | **G−2** |
| §3, righe che non passano (non si registrano) | **G−1** |
| §6, la giacenza per la Parte II | **G−1** |
| Bolle e resi della Parte II | **oggi** |

⚠️ Se ripeti un conteggio già registrato, la data deve essere **successiva** all'ultima contata, e
sempre prima di oggi.

---

## Parte I · La merce entra: inventario e rettifica

## 1. Il primo carico: inventario sul magazzino senza ubicazioni

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **1.1** | Inventari → «Nuovo»: magazzino **senza ubicazioni**, data **G−4**, una descrizione → «Apri» | Sotto la data l'aiuto *«Vale il conteggio alla fine di questo giorno, e si registra dal giorno dopo…»*. Il dialog si chiude e si apre il **drawer** del documento, in bozza. Il magazzino non è più modificabile | Se il drawer non si apre da solo, il dialog non passa l'id: il documento c'è in lista |
| **1.2** | Guarda la barra del drawer in bozza | **«Conferma»** e **«Annulla»** accesi; **«Registra» c'è ma è spento**, e il tooltip dice *«Il documento non è ancora confermato…»* | Barra vuota = il drawer non legge `detail.capabilities`. «Registra» **assente** invece che spento = è tornato un `v-if` sullo stato |
| **1.3** | «Nuova riga»: l'articolo **semplice**, quantità contata 10, costo 7 → Salva | La riga è in lista; **nessun** campo ubicazione, lotto o seriale nel form | Se compare l'ubicazione, il form non legge `usa_ubicazioni` del magazzino |
| **1.4** | «Conferma» → accetta la conferma | Stato **Confermato**; il **piano si apre da solo** con una riga **Carico iniziale**, contata 10 | Piano che non si apre = Q-5 non è agganciato al cambio stato riuscito |
| **1.5** | Chiudi il piano. Guarda righe e barra | Righe **in sola lettura** (*«Le righe si scrivono solo in bozza…»*); «Registra» **acceso**; «Riapri» presente, «Annulla» **assente** (si annulla solo una bozza); «Piano» col badge | «Annulla» presente = la matrice ammette ancora l'annullo da confermato: fermati e segnala |
| **1.6** | «Registra» | La conferma dice che è **irreversibile** e porta il riepilogo (*«1 con differenza · 0 non contate…»*). Conferma → toast *«Registrato: 1 movimenti sul registro.»* | — |
| **1.7** | Guarda il drawer dopo la registrazione | Il drawer **resta aperto**, stato **Registrato**, tutto in sola lettura; la nota di stato *«Registrato: i movimenti sono sul registro…»* compare **una volta sola**; «Registra» spento con *«…già registrato…»* | Due note uguali = la copia sulla testata è tornata |
| **1.8** | Lista inventari → kebab della riga | «**Movimenti**» c'è, «Elimina» no. «Movimenti» apre il registro col chip *«Movimenti dell'inventario #N»* e **un** movimento | Registro vuoto col chip = il filtro `inventario_id` non arriva, o il floor data lo taglia |
| **1.9** | Disponibilità → scheda per magazzino | L'articolo sul magazzino a **10** | — |
| **1.10** | Un altro inventario sullo stesso magazzino con data **oggi**: riga col semplice, contata 10 → «Conferma» | «Registra» **spento**, con *«L'inventario si registra quando il suo giorno è finito.»* Poi «Riapri» e «Annulla» il documento | Acceso = si registrerebbe un conteggio a giornata ancora aperta: fermati e segnala |

---

## 2. Le posizioni non contate: il caso di Tid (D-L2-n)

Sul magazzino **a ubicazioni**, con merce già in `UX`.

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **2.1** | Se `UX` è vuota: un primo inventario, data **G−4**, che conta 5 in `UX` → Conferma → Registra (come il §1) | Disponibilità a 5 sul magazzino con scaffali | — |
| **2.2** | Nuovo inventario sul magazzino con scaffali, data **G−3**: riga stesso articolo, **12 in `UY`** | Nel form c'è il campo **Ubicazione**: lo decide il magazzino (`usa_ubicazioni`), non l'articolo | Campo assente = il form non legge `usa_ubicazioni` dal dettaglio |
| **2.3** | «Conferma» | Il piano si apre con **due** righe: `UY` **Carico** 12, e `UX` **Non contata**, in giallo. La colonna «**A sistema a quella data**» dice 5 per `UX`: è la giacenza alla fine di G−3, non quella di adesso | Se `UX` non c'è, il piano non vede la merce a registro: fermati, è il difetto che D-L2-n doveva togliere |
| **2.4** | Leggi l'aiuto del piano e la conferma di «Registra» | Le non contate **restano come sono**: la conferma dice *«… 1 non contate, che restano come sono.»* | — |
| **2.5** | «Registra» → Disponibilità | Il totale è **17** (5 in UX + 12 in UY), non 12 | 12 = la non contata è stata azzerata |

---

## 3. Le righe che non passano

Gli inventari di questa sezione sono sul magazzino **senza scaffali**, con data **G−1**: con data
oggi «Registra» sarebbe spento per il giorno, e non per la riga che si vuole provare. Alla fine
tienine uno in Confermato e uno in bozza per il §5; gli altri si annullano.

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **3.1** | Nuovo inventario → riga: cerca l'articolo **non gestito** | ⭐ **Non lo trovi**: il picker propone solo gli articoli gestiti a magazzino (R-5) | Se compare, il filtro `gestitiAMagazzino: 'solo'` non arriva al lookup |
| **3.2** | (Solo se vuoi vedere l'anteprima gialla) spegni «Gestito a magazzino» su un articolo **dopo** averlo messo in una riga in bozza, poi riapri la riga. Usa uno degli altri due articoli gestiti, e alla fine **riaccendi** il flag | Nel form un avviso giallo *«…non sarà registrabile»*; il Salva **resta acceso** (Q-3). Confermando, il piano la mostra **Non registrabile** in rosso col motivo nel tooltip, e **«Registra» è spento** con *«Una o più righe non passerebbero…»* | Salva bloccato = una regola più stretta del modello, scritta nel FE |
| **3.3** | Riga sull'articolo **con lotto**, senza scegliere il lotto → Salva | Il campo **Lotto** compare solo per questo articolo. Il salvataggio passa in bozza con l'avviso giallo; il piano la dà **Non registrabile** | Se il campo lotto non compare, il form non legge `requires_lotto` dalla riga dell'articolo scelto |
| **3.4** | Due righe con **stesso articolo e stessa posizione** nello stesso inventario | Rifiuto con un messaggio sul duplicato e il campo **Articolo acceso** in rosso (R-2) | Un errore generico senza campo = il `23505` non è tradotto |
| **3.5** | 🔴 Forza la mano: con una riga non registrabile in Confermato, chiama `POST …/registra/` via API | Rifiuto, e il documento **resta in Confermato**, zero movimenti | Se registra qualcosa, il guard a DB non morde: fermati e segnala |

---

## 4. La rettifica

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **4.1** | Rettifiche → «Nuovo» sul magazzino **senza ubicazioni** (quello del §1), data **G−2** | Il dialog **non** chiede la descrizione; si apre il drawer | — |
| **4.2** | Riga: stesso articolo del §1, correzione **−5**, un motivo, costo **vuoto** | Il campo è «Correzione» (non «Quantità contata»), c'è il **motivo**; con 0 il form rifiuta | — |
| **4.3** | Il drawer della rettifica | ⛔ **Nessun** pulsante «Piano»: il piano è solo dell'inventario | — |
| **4.4** | Conferma → Registra | 1 movimento; Disponibilità a **5**; il movimento sul registro ha il costo **alla media** (7 €) | — |
| **4.5** | Un'altra rettifica sullo stesso magazzino, data **G−4** (il giorno contato al §1): semplice, +1 → «Conferma» | «Registra» **spento**, con *«Un articolo è già stato contato da un inventario a questa data o dopo.»* Poi «Riapri» e «Annulla» la rettifica | Acceso = il giorno chiuso dall'inventario si riscrive: fermati e segnala |

---

## 5. Gli stati

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **5.1** | Un documento in **Confermato** → «Riapri» | Torna in **Bozza**, le righe si riaprono | — |
| **5.2** | Un documento in **Bozza** → «Annulla» | La conferma porta l'etichetta **«Annulla»** (non «Elimina» col cestino); stato **Annullato**, nota *«Annullato: il documento è chiuso…»*, nessuna azione di stato | Cestino e «Elimina» = la conferma prende icona ed etichetta dalla severità, non dal dato |
| **5.3** | Lista → kebab di un documento **Registrato** | «Elimina» **non c'è**. Nel drawer la testata non si modifica | — |
| **5.4** | Lista → kebab di un documento in **Bozza** → «Elimina» | Il documento sparisce dalla lista | — |
| **5.5** | Nel drawer di un documento **non in bozza**, prova a cambiare il magazzino | Non si può: il magazzino è fisso dalla nascita (R-4, lucchetto a DB) | — |

---

## 6. La giacenza per la Parte II

Alla fine del §4 il magazzino senza scaffali ha **5** pezzi del semplice; quello con scaffali
ne ha **17** (5 in `UX`, 12 in `UY`, dal §2). La Parte II ne chiede di più, e chiede lotti e
seriali: li carica un ultimo inventario, che è anche la prova di un inventario **su una
giacenza che c'è già**.

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **6.1** | Inventario sul magazzino **senza scaffali**, data **G−1**: semplice contato **10**; a lotti 5 su `L1` e 5 su `L2`; i due seriali (`SN-COLL-001`, `SN-COLL-002`) → «Conferma» | Il piano mostra il semplice «A sistema a quella data» **5**, con una differenza di **+5** (non un carico di 10) e i carichi di lotti e seriali | Semplice a +10 = il piano non legge la giacenza a registro |
| **6.2** | «Registra» → Disponibilità | Semplice **10**, a lotti **10** (5 + 5), a seriali **2** | Se il carico non riesce, **fermati qui**: la Parte II non ha merce da muovere |
| **6.3** | Guarda il magazzino con scaffali | Il semplice resta a **17** (5 `UX`, 12 `UY`): basta per il §8 e il §9.7 | — |

---

## Parte II · La merce esce con la bolla e rientra col reso

Bolle e resi portano la data di **oggi**: il giorno G−1 l'ha chiuso l'inventario del §6.

## 7. La bolla semplice esce

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **7.1** | DDT → «Nuovo», causale di vendita | Alla creazione «**Magazzino di partenza**» si riempie da solo col predefinito (segnaposto *«Il predefinito dell'azienda, se non lo scegli»*). La tendina propone **solo** i magazzini dell'azienda della bolla | Campo vuoto = il default del DB (`trgfn_ddt_default_magazzino`) non arriva al dettaglio. Magazzino di un'altra azienda in tendina = il lookup non filtra su `emittente_fiscale_id` |
| **7.2** | Riga con l'articolo **semplice**, 3 pezzi | Sotto le righe compare la sezione «**Prelievi**»; la voce dice «**Automatico all'emissione**» | Sezione assente = il drawer non legge `muove_merce` dalla situazione dei prelievi |
| **7.3** | «Emetti» | Bolla **Emessa**. Disponibilità: il semplice scende di 3. Movimenti: **uno** scarico (`SCARICO_VEN`) della bolla | Emessa senza movimento = il cambio di stato non passa dal verbo (`fn_cambia_stato_ddt`): fermati, è il cuore di A1 |
| **7.4** | Nuova bolla con un solo articolo **non gestito** → «Emetti» | Si emette come prima; **nessuna** sezione Prelievi, **nessun** movimento | — |
| **7.5** | Nuova bolla: semplice **oltre** la giacenza → guarda «Emetti» | «Emetti» **spento**, tooltip *«La merce da spedire non è disponibile a magazzino in quantità sufficiente.»*; la bolla resta in bozza | Acceso e poi errore generico = il motivo fisico non arriva nella capability |
| **7.6** | Su una bolla in bozza svuota «Magazzino di partenza» → guarda «Emetti» | Spento con *«La bolla non indica il magazzino di partenza: senza, la merce non si può scaricare.»* | — |
| **7.7** | La bolla del §7.3, emessa | «Magazzino di partenza» **spento** | Modificabile = il campo manca da `CAMPI_FORM_TESTATA_*` |
| **7.8** | (Facoltativo) bolla con causale **Conto visione** e l'articolo semplice → «Emetti» | Si emette, **nessun** movimento: la merce presso terzi non muove (D-L3-g, buco dichiarato) | Uno scarico = la mappatura delle causali non è quella del seed |
| **7.9** | Porta la bolla del §7.3 a **Consegnata** | Nessun movimento in più (la vendita scarica all'emissione) | Serve al §11 |
| **7.10** | Nuova bolla in bozza dal predefinito, 1 pezzo del semplice, data **G−1** → guarda «Emetti» | Spento con *«Un articolo è già stato contato da un inventario alla data della bolla o dopo.»* Elimina la bozza, o riportala a oggi | Acceso = l'uscita entrerebbe in un giorno già contato: fermati e segnala |

---

## 8. Il trasferimento fra magazzini

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **8.1** | Nuova bolla, causale «**Trasferimento**» | Compare «**Magazzino di arrivo**», obbligatorio; la sua tendina **non** propone il magazzino di partenza | Campo assente = il form non legge `causale_magazzino` della causale |
| **8.2** | Torna a una causale di vendita | «Magazzino di arrivo» **sparisce e si svuota** | Resta valorizzato nascosto = il salvataggio lo manda e il DB rifiuta |
| **8.3** | Di nuovo «Trasferimento», senza arrivo → «Emetti» | Spento con *«La bolla di trasferimento non indica il magazzino di arrivo.»* | — |
| **8.4** | Partenza il predefinito, arrivo quello **con scaffali**, 2 pezzi del semplice → «Emetti» | Emessa. Movimenti: **solo** l'uscita (`TRASF_OUT`) dalla partenza. L'arrivo **non** sale ancora: la merce è in viaggio | Entrata subito = l'entrata non aspetta il `CONSEGNATO` (D-L3-c) |
| **8.5** | Nella sezione Prelievi della bolla emessa | «**Scaffale di arrivo**» si sceglie anche ora (fino alla consegna): scegli `UY`. Niente aggiunte né cestini sui prelievi | Spento = il guard o la capability chiudono anche l'arrivo. Tendina vuota in sola lettura = il difetto corretto dalla revisione del 13-10 è tornato |
| **8.6** | Porta la bolla a **Consegnata** | Movimenti: l'entrata (`TRASF_IN`) nel magazzino di arrivo, in `UY`. Disponibilità: −2 in partenza, +2 in arrivo. ⚠️ Questa consegna chiede anche `registra_magazzino`, perché è un'operazione di magazzino dentro il passaggio (T-4) | Nessuna entrata = fermati e segnala. *«Non hai i permessi»* = all'operatore manca `registra_magazzino` (il caso del §14.5) |
| **8.7** | Bolla consegnata: riapri i Prelievi | Anche lo scaffale di arrivo è **spento** | — |

---

## 9. I prelievi: lotti, seriali, scaffali, kit

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **9.1** | Bolla con l'articolo **a lotti**, 7 pezzi | La voce è «**Da completare**», `0 di 7`; «Aggiungi prelievo» propone come quantità **quella che manca** e chiede il **Lotto**. Prelievo 5 da `L1`, poi 2 da `L2` → «**Completo**» | Nessun campo Lotto = la voce non legge `requires_lotto`. Quantità proposta sbagliata = residuo calcolato male |
| **9.2** | Guarda «Emetti» **prima** di completare (con il solo `L1`) | Spento con *«Una o più righe non hanno prelievi che ne coprano la quantità…»* | — |
| **9.3** | Un secondo prelievo da `L1` sulla stessa riga | Rifiuto che dice di **aumentarne la quantità** (posizione ripetuta) | Errore generico = il vincolo non è tradotto dal service |
| **9.4** | Prelievo che porta la riga **oltre** la sua quantità | Tag «**Oltre la riga**», non «Da completare» | «Da completare» con l'aggiunta ancora aperta = il difetto dei tre stati è tornato |
| **9.5** | Completa a 7 → «Emetti» | Movimenti: **due** scarichi, uno per lotto (5 da `L1`, 2 da `L2`) | Uno scarico senza lotto = la sorgente non è il prelievo (D-L3-d) |
| **9.6** | Bolla con l'articolo **a seriali**, 1 pezzo | Nel prelievo **niente quantità**: si sceglie il **Seriale** fra i due del §0 | Tendina vuota = il lookup degli asset non trova l'azienda del magazzino |
| **9.7** | Bolla dal magazzino **con scaffali**, articolo **semplice** | La voce **non** è più automatica: chiede lo **Scaffale** | «Automatico» = la situazione non legge `usa_ubicazioni` del magazzino |
| **9.8** | Bolla con il **kit** | Una voce **per componente** gestito (tag «componente del kit»), nessuna per il padre | Voce del padre = la regola del kit (D-L3-f) non arriva |
| **9.9** | Bolla senza magazzino di partenza, con una riga gestita | La sezione dice *«Scegli prima il magazzino di partenza: lotti, seriali e scaffali dipendono da lui.»* | — |
| **9.10** | Sulla bolla del §9.7: un prelievo dal solo `UX`, per un pezzo **più** di quelli che `UX` ha, ma meno del totale del magazzino | «Emetti» **spento**, con *«La merce da spedire non è disponibile a magazzino in quantità sufficiente.»*: la merce si guarda **scaffale per scaffale** | Acceso = si preleva da uno scaffale che non ha la merce: fermati e segnala |

---

## 10. L'annullo storna

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **10.1** | Annulla una bolla **emessa** che ha mosso merce (non quella del §7.9) | La giacenza **torna su**. Movimenti: uno storno (`STORNO_POS`) per ogni scarico, che punta al suo originale | Annullata senza storno = l'annullo non passa dal verbo |
| **10.2** | Annulla una bolla emessa **senza** merce | Si annulla, nessun movimento | — |

---

## 11. Il reso

Dalla bolla **consegnata** del §7.9, e da una bolla a lotti consegnata (quella del §9.5,
portata a Consegnata).

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **11.1** | Reso dalla bolla del §7.9, 1 pezzo | «**Magazzino di rientro**» proposto **dalla bolla**, modificabile in bozza; la sezione «**Rientri**» con la voce «Automatico alla conferma» | Campo vuoto = il default del reso (`trgfn_resi_default_magazzino`) non arriva |
| **11.2** | Reso dalla bolla **a lotti**, 3 pezzi | La voce propone il **prelievo d'origine** («Da quale prelievo della bolla», lotto scritto accanto, «usciti N»); con un solo prelievo la scelta è già fatta | Nessuna scelta = la voce non legge i prelievi d'origine |
| **11.3** | La riga era uscita da **due** lotti: rientro di 2 da `L1` e lascia scoperto 1 → guarda «Conferma» | Spenta col motivo dei rientri incompleti, **coi numeri**: *«Riga N del reso: indicati 2 pezzi su 3. Indica quali lotti o seriali rientrano, e dove.»* (N = il numero della riga) | Acceso = il motivo non arriva. Frase coi segnaposti `{0}`, `{1}`, `{2}` = i `valori` non arrivano: la capability non porta `reasons` (`20261014-07` non applicato?), o il FE non lo legge (`testoMotivi`) |
| **11.4** | Completa (1 da `L2`) → «Conferma» | Movimenti: carichi `CARICO_RESO_VEN` sui lotti scelti; Disponibilità: `L1` +2, `L2` +1 | Conferma senza carico = la conferma non passa dal verbo (`fn_conferma_reso`) |
| **11.5** | Reso confermato | Magazzino di rientro **spento**; righe e rientri in sola lettura | — |
| **11.6** | Reso con magazzino di rientro **con scaffali** | Lo scaffale si chiede, e la voce non è più automatica | — |
| **11.7** | Rientro che supera l'uscito del suo lotto (contando gli altri resi della bolla) | «Conferma» spenta col motivo, **coi numeri**: *«Riga N del reso: rientrerebbero X pezzi di un lotto o seriale da cui ne erano usciti Y…»* | Segnaposti al posto dei numeri = come al §11.3 |
| **11.8** | Annulla il reso confermato del §11.4 | La giacenza riscende: storno (`STORNO_NEG`) dei carichi | Nessuno storno = l'annullo non passa dal verbo (`fn_annulla_reso`) |
| **11.9** | (Facoltativo) Il reso del §11.1, se è di tipo **«Reso per ri-consegna»** (`RESO_PER_RICONSEGNA`, l'unico che riapre il residuo), va **confermato**. Poi, dal reso, «**DDT ri-spedizione**»: tutte le righe, poi «Emetti» sulla bolla nata | Nasce una bolla **in bozza**, con la testata della bolla d'origine e la provenienza dal reso. La riga esce dalla coda «Da ri-consegnare». All'emissione la merce rientrata riparte: la giacenza torna a quella di prima del reso | Scarico che porta sotto zero = il reso non aveva ricaricato (l'errore che il 3-bis chiude). Azione assente = reso a credito, o non confermato (`E_RESO_NON_CONFERMATO`) |
| **11.10** | (Dopo il §11.9) «Annulla» sul reso ri-spedito | Rifiutato: *«Il reso e' gia' stato ri-spedito: non e' annullabile.»* | Annullato = la merce risulterebbe rientrata e ripartita insieme: fermati e segnala |

---

## 12. I blocchi

Un blocco riserva l'**articolo** nel magazzino, non un lotto o uno scaffale. Ferma le bolle degli
**altri**: quella verso il suo soggetto passa, e uscendo lo **consuma**. Un blocco con la sola nota
non ha un soggetto: ferma tutti, finché non si libera. Servono **due** clienti, `A` e `B`, e almeno 3
pezzi del semplice nel magazzino.

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **12.1** | Disponibilità → per magazzino → kebab della riga del semplice | «**Blocca merce**» c'è (con `blocca_merce` sul profilo) | — |
| **12.2** | «Blocca merce»: 2 pezzi, «Per chi» il cliente `A` → «Blocca» | Toast *«Merce bloccata»*; la colonna «Blocchi» sale, «Bloccata» +2, il disponibile −2 | — |
| **12.3** | Di nuovo, senza soggetto né nota | Il messaggio chiede **per chi**, col campo «**Nota**» acceso in rosso | Testo crudo del vincolo = il CHECK `per_chi` non è tradotto |
| **12.4** | Una bolla verso il cliente **`B`** per **tutta** la giacenza del semplice, pezzi bloccati compresi | «Emetti» spento col motivo della disponibilità. Elimina la bozza | Emessa = il disponibile non tiene conto dei blocchi |
| **12.5** | Popover dei blocchi («Promesse aperte in uscita») | «**Libera**» c'è **solo** sui blocchi manuali. «Libera» → *«Liberare 2 pezzi bloccati?»* → toast *«Blocco liberato»*; il disponibile torna su | — |
| **12.6** | Blocca di nuovo 2 pezzi per `A`. Bolla verso **`A`** per tutta la giacenza → guarda «Emetti», **senza** premerlo | **Acceso**: i pezzi bloccati sono i suoi | Spento = la bolla non riconosce il suo beneficiario |
| **12.7** | Riduci la bolla a **1** pezzo → «Emetti» → riapri il popover dei blocchi | Resta un blocco da **1** per `A`: l'uscita ne ha consumato uno. Giacenza −1, disponibile **invariato** | Blocco ancora a 2 = l'uscita non lo consuma, e il disponibile scende due volte |
| **12.8** | Libera il blocco rimasto. Bloccane 1 con la sola **nota**, poi rifai la bolla verso `A` per tutta la giacenza | «Emetti» **spento**: senza soggetto il blocco ferma anche `A`. Elimina la bozza e libera il blocco | — |

---

## 13. Nello stesso giro: l'offerta

Non è magazzino, ma è il giro C2 dello stesso piano.

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **13.1** | Offerta in **bozza**: cambia il cliente → Salva | Il cliente si cambia; la utility segue il cliente e resta **spenta**; dopo il salvataggio la scheda di fornitura mostra il contatore **nuovo** | Scheda vecchia = il form manda la scheda e la riscrive |
| **13.2** | Offerta **emessa** | Cliente spento | — |
| **13.3** | (Da API) eccezione su un'offerta emessa | Il messaggio delle righe «non è più in bozza», non un errore generico | — |

---

## 14. Chi può che cosa

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **14.1** | Operatore **senza** `emetti_ddt` → «Emetti» su una bolla, una che muove merce **e** una che non la muove | *«Non hai i permessi»* (o il pulsante assente), **in tutti e due i casi**: dal 2026-10-25 il permesso lo chiede il verbo su ogni emissione, dalla riga del passaggio | Emessa = il guard del verbo non morde: fermati e segnala |
| **14.2** | Operatore **senza** `blocca_merce` → Disponibilità | «Blocca merce» **non** c'è; «Libera» nemmeno | — |
| **14.3** | Operatore **senza** `conferma_reso` → «Conferma» su un reso | *«Non hai i permessi»* | — |
| **14.4** | Operatore di **un'altra azienda** | Non vede bolle, resi, magazzini, inventari, rettifiche, disponibilità e movimenti di questa; la tendina dei magazzini non li propone; un deep-link al drawer di un inventario di questa dà *non trovato* e chiude il drawer | Se li vede, la RLS non è quella attesa |
| **14.5** | Operatore **con** `emetti_ddt` ma **senza** `registra_magazzino` → porta a Consegnata la bolla di trasferimento del §8 | *«Non hai i permessi»*. La bolla resta Emessa, nessuna entrata | Consegnata senza il permesso = il guard della consegna del trasferimento non morde |
| **14.6** | Operatore **sotto** «tutto» sui resi → «DDT ri-spedizione» su un reso confermato | *«Non hai i permessi»*, nessuna bolla nata. Dal 2026-11-25 la ri-consegna si apre solo dal verbo, che chiede il livello «tutto» su `vendite.reso` (porta 11) | Bolla nata = il guard del verbo non morde |
| **14.7** | Entra con l'operatore **senza** `registra_magazzino`, apri un documento Confermato | «Registra» **non c'è** (è un'azione pericolosa: si nasconde, non si spegne) | Se c'è e risponde 403, il gate FE non legge l'azione |

---

## Parte III · Il magazzino si ritira

Il giro 4 della [revisione del magazzino](../work-done/2026/brief-db-revisione-magazzino.md) (§15.5-§15.7, applicato il
2026-12-11). Un magazzino o un'ubicazione **usati** non si spengono: si **ritirano** con una data, e
solo da **vuoti**. Le causali si modificano dal pannello, ma non ne nascono di nuove.

Si può eseguire **da sola**: usa un magazzino suo, e le servono solo l'articolo **semplice** del §0 e
un magazzino di partenza, senza scaffali, che ne abbia almeno 1 pezzo a giacenza (il predefinito; se
è vuoto, caricalo con una rettifica di +5, costo 7 €). I passi vanno **in ordine**: ognuno lascia il
dato che serve al successivo. Servono le stesse azioni di processo delle Parti I e II.

⚠️ Dopo ogni rifiuto il drawer resta aperto con il valore rifiutato nel campo: **rimettilo com'era**
prima del passo dopo, altrimenti il salvataggio lo rimanda.

## R1. Il magazzino nuovo: codice e azienda

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **R1.1** | Magazzini → «Nuovo magazzino»: codice `rit-coll` in minuscolo, una descrizione, un indirizzo da «Scegli», «Usa le ubicazioni» e «Predefinito» **spenti** → Salva | *«Magazzino creato.»*; in lista il codice è `RIT-COLL`. Nel form di creazione **non** ci sono né «Attivo» né «Ritirato dal» | — |
| **R1.2** | Riapri `RIT-COLL` | «Codice» **spento**, con *«Il codice non si cambia dopo la creazione.»*; in fondo, accanto ad «Attivo», il campo «**Ritirato dal**», vuoto | Codice modificabile = il salvataggio risponde 400: il backend non accetta più quel campo |
| **R1.3** | Crea un altro magazzino con lo stesso codice, nella **stessa** azienda | *«Esiste gia' un magazzino con questo codice in questa azienda.»*, col campo **Codice** in rosso | — |
| **R1.4** | Con l'operatore di **un'altra azienda** (§0) crea `RIT-COLL` | Si crea: il codice è unico **per azienda** (Q23) | Rifiutato = `uq_magazzini_codice` è ancora su tutto il database |
| **R1.5** | Con lo stesso operatore: kebab del magazzino appena creato → «Disattiva» | *«Magazzino disattivato.»*: mai usato, quindi si **spegne**. Sparisce dalla lista e torna con «Mostra non attivi» | — |

---

## R2. La merce in viaggio ferma il ritiro e il cambio delle ubicazioni

Si torna all'operatore dell'azienda del copione.

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **R2.1** | Bolla di **trasferimento** (come al §8.4) dal magazzino senza scaffali a `RIT-COLL`, 1 pezzo del semplice → «Emetti» | Emessa; l'uscita c'è, l'entrata no | — |
| **R2.2** | `RIT-COLL` → accendi «Usa le ubicazioni» → Salva | *«Al magazzino RIT-COLL deve ancora arrivare la bolla N del …: adesso l'uso delle ubicazioni non si cambia.»* Rispegni l'interruttore | Salvato = la bolla in viaggio arriverebbe senza scaffale in un magazzino che lo pretende: fermati e segnala |
| **R2.3** | «Ritirato dal» = oggi → Salva | *«Non si può ritirare il magazzino RIT-COLL: ci sono documenti ancora aperti (1), a partire da: la bolla N del ….»*, col campo «Ritirato dal» in rosso. Svuota la data | Ritirato = il ritiro non vede le bolle in arrivo: fermati e segnala |
| **R2.4** | **Annulla** la bolla del R2.1, poi rifai il R2.2 | *«Magazzino salvato.»*: nessun movimento ha mai toccato `RIT-COLL`, e niente è più in viaggio | — |
| **R2.5** | Trasferimenti → «Nuovo»: partenza e arrivo **`RIT-COLL`**, che ora usa le ubicazioni → «Apri» | Si apre il drawer, in bozza: è lo spostamento fra due scaffali | — |
| **R2.6** | `RIT-COLL` → spegni «Usa le ubicazioni» → Salva | *«Nel magazzino RIT-COLL è ancora aperto il trasferimento del … fra i suoi scaffali: adesso le ubicazioni non si spengono.»* | Salvato = il trasferimento resterebbe aperto e non si registrerebbe mai: fermati e segnala |
| **R2.7** | **Annulla** il trasferimento del R2.5, poi rifai il R2.6 | *«Magazzino salvato.»* | — |
| **R2.8** | Trasferimenti → «Nuovo»: partenza e arrivo `RIT-COLL`, che ora **non** usa le ubicazioni → «Apri» | Rifiutato all'apertura: *«Il magazzino RIT-COLL non usa le ubicazioni: un trasferimento da lì a lì non sposterebbe niente.»*, col campo dell'**arrivo** in rosso. Nessun documento nasce. Poi riaccendi «Usa le ubicazioni» su `RIT-COLL` → Salva: serve dal R3 | Nasce = lo si scoprirebbe solo al clic su «Registra», dopo aver scritto le righe: fermati e segnala |

---

## R3. Le ubicazioni: dalla più interna alla più esterna

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **R3.1** | `RIT-COLL` → «Gestisci ubicazioni» → crea `S1`, poi `S1-A` con padre `S1`, poi `S2` | Tre ubicazioni. Chiuso il drawer, la sezione dice «Ubicazioni (3)» | — |
| **R3.2** | Rettifica su `RIT-COLL`, data oggi: semplice, **+3** in `S1-A`, costo 7 → Conferma → Registra | Disponibilità: 3 in `RIT-COLL` | — |
| **R3.3** | «Gestisci ubicazioni» → kebab di `S1-A` → «Disattiva» | La conferma avvisa che vale solo per un'ubicazione **mai usata**. Confermando: *«Non si puo' disattivare: e' ancora usato. Per non sceglierlo piu' si ritira con una data di ritiro.»* | — |
| **R3.4** | Apri `S1-A`, «Ritirata dal» = oggi → Salva | *«Non si può ritirare l'ubicazione S1-A del magazzino RIT-COLL: non è vuoto. Articoli con giacenza: 1, a partire da (codice).»* | — |
| **R3.5** | Lo stesso su `S1`, che non ha merce sua | *«… contiene ubicazioni ancora in uso (1), a partire da S1-A.»* | Ritirata = resterebbe merce dentro uno scaffale che non esiste più |
| **R3.6** | Disponibilità → riga del semplice in `RIT-COLL` → «Blocca merce», 1 pezzo, con la sola **nota** | *«Merce bloccata»*. Serve al R4.3 | — |
| **R3.7** | Rettifica di **−3** da `S1-A` → Registra | Passa anche col blocco aperto: la rettifica corregge un fatto, e un fatto vince sulla promessa. Giacenza **0**, disponibile **−1** | Rifiutata per il blocco = la rettifica non li ignora più |
| **R3.8** | `S1-A` → «Ritirata dal» = oggi → Salva; poi lo stesso su `S1` | *«Ubicazione salvata.»* tutte e due le volte, col tag «**Ritirata**» accanto ad «Attiva». Il blocco non le ferma: riserva l'articolo nel magazzino, non sullo scaffale. La sezione del magazzino dice «Ubicazioni (1)»: conta quelle in uso | Conteggio fermo a 3 = il numero conta ancora solo le attive |
| **R3.9** | Riapri `S1-A` | «Ubicazione padre» mostra *«S1 — non attiva»* | Campo vuoto = la voce corrente non arriva alla tendina |
| **R3.10** | Svuota «Ritirata dal» su `S1-A`, con `S1` ancora ritirata → Salva | *«L'ubicazione S1-A sta dentro S1, che è ritirata: non può tornare in uso da sola.»* | — |
| **R3.11** | «Nuova ubicazione» → tendina «Ubicazione padre» | Solo `S2`. Chiudi senza salvare | — |
| **R3.12** | Nuova rettifica su `RIT-COLL`, data oggi → «Nuova riga» col semplice → tendina **Ubicazione** | Solo `S2`. Chiudi la riga senza salvarla, e **lascia la rettifica in bozza**: serve al R4.2 | `S1` o `S1-A` in tendina = il lookup filtra solo su `attivo`, e il DB rifiuterebbe la scelta |

---

## R4. Il ritiro del magazzino

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **R4.1** | Apri il calendario di «Ritirato dal» su `RIT-COLL` | I giorni **dopo oggi** non si scelgono: il ritiro non si programma (Q21) | — |
| **R4.2** | Data = **ieri** → Salva | *«Non si può ritirare il magazzino RIT-COLL dal …: l'ultimo movimento è del ….»* (oggi) | — |
| **R4.3** | Data = **oggi** → Salva | *«… ci sono blocchi di merce aperti (1), a partire dall'articolo ….»*: i motivi escono **uno alla volta**, e il blocco viene prima della rettifica in bozza. Libera il blocco dalla Disponibilità | — |
| **R4.4** | Di nuovo oggi → Salva | *«… ci sono documenti ancora aperti (1), a partire da: la rettifica del ….»* Annulla la rettifica del R3.12 | — |
| **R4.5** | Apri il magazzino **predefinito**, «Ritirato dal» = oggi → Salva | *«Il magazzino … è quello predefinito dell'azienda: il predefinito non si spegne e non si ritira.»* ⚠️ **Svuota la data** e chiudi | Ritirato = le bolle nuove nascono senza magazzino: togli subito la data e segnala |
| **R4.6** | `RIT-COLL`, data = oggi → Salva | *«Magazzino salvato.»* In lista resta visibile **senza** «Mostra non attivi», col tag «**Ritirato**» accanto ad «Attivo» | Sparito dalla lista = la lista tratta il ritirato come spento |
| **R4.7** | Tendine «per il nuovo»: «Nuovo» inventario e rettifica; partenza e arrivo di una bolla; magazzino di rientro di un reso in bozza | `RIT-COLL` **non** è proposto da nessuna | Proposto = manca `includi-obsoleti=false` in quella tendina. Se compare solo finché non ricarichi la pagina, la cache del lookup non si svuota |
| **R4.8** | Filtro «Magazzino» di Movimenti, Disponibilità, Inventari, Rettifiche | `RIT-COLL` **c'è**: la storia si cerca. In Movimenti, i due delle rettifiche R3.2 e R3.7 | — |
| **R4.9** | Svuota «Ritirato dal» → Salva → riapri la tendina di una rettifica nuova | È di nuovo in uso, senza tag, ed è di nuovo proposto | — |

**R4.10, facoltativo: l'annullo di un reso dopo il ritiro.** Serve una bolla consegnata col semplice
(quella del §7.9), e `RIT-COLL` in uso.

1. Un reso di 1 pezzo con rientro in `RIT-COLL`, scaffale `S2` → «Conferma». Non accreditarlo e non
   ri-spedirlo.
2. Rettifica di −1 da `S2` → Registra. Poi ritira `RIT-COLL` da oggi: **passa**, perché un reso
   confermato non è un documento aperto.
3. «Annulla» sul reso: il pulsante è **spento**, e il tooltip dice che la merce del reso è già
   ripartita, coi numeri (0 pezzi presenti, 1 da togliere). Il reso resta **Confermato**.
   Acceso = la capability non legge `script.fn_check_reso_annullabile` (giro 5 non applicato?), o il
   FE non ha la chiave `vendite.reso.annulla_reason.merce_uscita`: il clic rifiuta con
   `E_RESO_ANNULLO_MERCE_USCITA`.

Alla fine lascia `RIT-COLL` ritirato: usato, non si può più spegnere.

---

## R5. Le causali nel pannello

Configurazione → Tabelle → MAGAZZINO → **Causali**. ⚠️ Serve un utente che scrive la configurazione,
col livello «tutto» sulle causali di magazzino.

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **R5.1** | Guarda la barra; poi, per confronto, apri CONFIG → «Causali Trasporto» | Su Causali **non** c'è «Nuovo»; su Causali Trasporto sì | «Nuovo» presente = `ammette_righe_nuove` non arriva al pannello (il DB rifiuterebbe comunque la riga) |
| **R5.2** | Guarda le colonne dell'elenco delle causali | Codice, Codice Interno, Descrizione e Stato | Solo Descrizione = il backend gira ancora col codice vecchio (va ricaricato), o il metadata non porta le colonne d'identità |
| **R5.3** | Apri una causale | Si scrivono solo **Descrizione** e **Ordine**. Codice, Codice Interno e Stato si vedono, **spenti**: dicono quale causale è aperta. Segno e regole non ci sono: sono del programma | Codice o Stato modificabili = il form non legge `scrivibile` dal metadata (il DB rifiuterebbe comunque) |
| **R5.4** | Cambia la descrizione → Salva; poi rimettila com'era | *«Record salvato»* tutte e due le volte | — |

---

## 15. 🔴 I punti già noti, da confermare a video

| | Cosa | Dove sta scritto |
| --- | --- | --- |
| **Motivi del reso** | Chiuso lato DB (`20261014-07` applicato e pgTAP verde): la «Conferma» porta `reasons` coi `valori`, come la «Emetti» della bolla. Si conferma a video al §11.3 e al §11.7. | [brief-db-reso-motivi-conferma-con-valori](../work-done/2026/brief-db-reso-motivi-conferma-con-valori.md) (archiviato, il collaudo è passato qui) |
| ~~**Bolle senza merce**~~ | ✅ Superato il 2026-10-25. Il 28-09 il permesso all'emissione di una bolla che non muove merce lo controllava il backend. Ora lo chiede il verbo su ogni emissione (`fn_cambia_stato_ddt`, il passaggio con `emetti_ddt`): si prova al §14.1 | brief del Lotto 3, §9 (28-09); brief-modello-documento-vendita §7 |
| **Merce presso terzi** | Conto visione, riparazione, conto lavoro non muovono (§7.8): decisione a sé | D-L3-g |
| **Merce in viaggio** | Nessuna vista la mostra fra il §8.4 e il §8.6: nasce col suo lettore (P-13.2) | [registro dei residui](registro-residui-aperti.md) |
| **Seriali** | Nessuna schermata li crea. Il verbo `fn_aggiungi_asset` c'è dal 2026-11-22, ma nessuna rotta lo espone: il §0 passa dal building block in SQL | brief tutte-le-scritture-dal-verbo (chiuso), D-L2-l |
| **Testata** | Fuori da bozza la testata (data, descrizione) **a DB** resta modificabile: è una scelta (Q-2). A video il form è in sola lettura | [piano del Lotto 2](../work-done/2026/piano-be-fe-magazzino-lotto-2-motore.md) §10, Q-2 |
| **Prontezza** | Il presidio `NESSUNO_MARCATO` non ha UI: suona nel digest settimanale finché nessun articolo è gestito a magazzino | [piano del Lotto 2](../work-done/2026/piano-be-fe-magazzino-lotto-2-motore.md) §6 |
| **Barra** | Nessun presidio automatico FE della barra: questo collaudo **è** il presidio | [brief 2-bis](../work-done/2026/brief-db-magazzino-lotto-2-bis-be-fe.md), §A BE/FE |
| **Pannello delle causali** | ✅ Corretto il 2026-12-11, da confermare a video al R5.2 e al R5.3. L'elenco mostrava la sola Descrizione, perché il metadata portava solo le colonne scrivibili: ora porta anche codice, codice interno e stato, segnati come non scrivibili | `config_metadata_repository.py`, `GenericConfigDrawer.vue` |

---

## 16. Registro

Le righe fino al 2026-11-25 usano la numerazione del loro file d'origine (vedi la riga del 2026-11-29).

| Data | Cosa |
| --- | --- |
| **2026-09-25** | *(inventario-e-rettifica)* ✏️ Stesura, dal copione breve del piano (§8, a-g), alla chiusura del brief 2-bis (archiviato in `work-done/` lo stesso giorno). Tutto a codice, **niente visto a video** |
| **2026-10-14** | *(bolla-e-reso)* ✏️ Stesura, dall'elenco breve del piano BE/FE (§4, blocchi A, B, C) più i casi del modello che l'elenco non aveva: l'entrata del trasferimento al consegnato (§2.4-2.6), gli storni (§4, §5.8), la ri-consegna (§5.9), le causali che non muovono (§1.8). Dati di partenza letti su `dbdev`. Tutto a codice, **niente visto a video** |
| **2026-10-14** | *(bolla-e-reso)* Assorbito il collaudo del brief-db-reso-motivi-conferma-con-valori (archiviato): §5.3 e §5.7 ora attendono i numeri nel tooltip, §9 aggiornato |
| **2026-11-25** | *(bolla-e-reso)* 🔄 Riallineato prima dell'esecuzione, senza averlo ancora eseguito. Cosa è cambiato: **§0** dati riletti su `dbdev` (un solo magazzino nell'azienda 44, nessun kit utilizzabile, il lotto dell'azienda, le anagrafiche dai verbi, i seriali dal BB `fn_crea_asset` invece dell'`INSERT`); **§2.6** e **§8.5** la consegna del trasferimento chiede `registra_magazzino`; **§5.9** la ri-consegna nasce dal reso confermato «per ri-consegna», col nome a video, e il **§5.10** nuovo (reso ri-spedito non annullabile); **§8.1** il permesso anche sulle bolle senza merce, **§8.6** nuovo (porta 11); **§9** «Bolle senza merce» superato; **testata** il super admin è il binding, non `is_superuser` |
| **2026-11-29** | 🔀 **Unificati i due copioni** (su richiesta di Tid): `collaudo-in-app-magazzino-inventario-e-rettifica` e `collaudo-in-app-magazzino-bolla-e-reso` diventano questo file. Il primo caricava la merce che il secondo muove, e le due preparazioni costruivano gli stessi dati. **§0** unico, coi dati di `dbdev` riletti (azienda 44 come al 25-11); la Parte I perde il magazzino `TEST` di un'altra azienda (il magazzino a scaffali è quello nuovo dell'azienda 44) e prende il lotto dell'azienda da «Gestisci lotti» e l'avviso sul super admin, che non aveva. **§6** nuovo: l'inventario che carica la giacenza della Parte II. Numerazione: inventario §1…§5 → §1…§5, §6.1 → §14.7, §6.2 assorbito nel §14.4, §7 → §15; bolla §1…§8 → §7…§14, §9 → §15 |
| **2026-12-11** | ➕ **Parte III** (su richiesta di Tid): il ritiro di magazzini e ubicazioni e le causali nel pannello, dal giro 4 di `brief-db-revisione-magazzino`. Sezioni **R1 … R5**, con una sigla propria per non rinumerare §15 e §16, citati da altri documenti. Passi e messaggi vengono dal codice e dai messaggi di seed: **niente visto a video**. Due voci nuove al §15: il pannello delle causali, e le Parti I e II da riallineare ai giri 1-3 |
| **2026-12-11** | 🔄 **Parti I e II riallineate** ai giri 1-4 della revisione (su richiesta di Tid). **§0** lo schema delle date; **§1-§4, §6** un giorno per ogni documento; passi nuovi **1.10** (il giorno non è finito), **4.5** e **7.10** (il giorno è chiuso), **9.10** (la merce scaffale per scaffale), **12.6-12.8** (il beneficiario passa e consuma, la sola nota ferma tutti); **§12.4** con un altro cliente. **R5.2-R5.3** dopo la correzione del pannello. Numeri dei passi esistenti invariati. **Niente visto a video** |
| **2026-12-12** | 🔄 **R4.10** dal giro 5 di `brief-db-revisione-magazzino`: «Annulla» sul reso con la merce ripartita è spento col motivo, non più rifiutato al clic. **Niente visto a video** |
| **2026-12-12** | 🔄 Dal §16.13 di `brief-db-revisione-magazzino`: **1.5** «Annulla» assente da confermato, **1.10** e **4.5** si riapre prima di annullare (Q27); **R2.5 … R2.8** nuovi, il trasferimento da un magazzino a sé stesso (§16.9). **Niente visto a video** |
| **2026-12-29** | 🔄 Il piano BE/FE dei Lotti 3 e 3-bis è archiviato: questo copione resta il solo documento aperto. Corretta la testata: il trasferimento interno è già passato a video il 2026-12-12. Passi invariati |
