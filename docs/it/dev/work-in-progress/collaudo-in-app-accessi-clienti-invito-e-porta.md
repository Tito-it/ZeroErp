# Collaudo in-app · Accessi dei clienti: la porta dell'azienda, l'invito, l'ingresso «per chi»

> **Ultimo aggiornamento**: 31 dicembre 2026

> **Cos'è.** Il copione della validazione a video dell'accesso dei clienti: si tiene aperto accanto
> all'applicazione e si spunta, dall'alto in basso. Non è il piano: il *perché* sta in
> [brief-db-accessi-area-clienti.md](../work-done/2026/brief-db-accessi-area-clienti.md) (§5.10, la veste `CLIENTE` per
> azienda; §5.14, le porte), nell'analisi
> [analisi-modello-area-clienti.md](analisi-modello-area-clienti.md) (§2, le decisioni del 2026-11-25) e
> nella guida [architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md) (§7.3 il login per
> porta, §8.1 l'invito).
>
> Qui c'è solo **cosa fare, cosa deve succedere, e cosa fare se non succede**.
>
> **Da dove viene.** Sostituisce lo smoke di aprile
> [smoke-b1-invito-shop-checklist.md](../work-done/2026/smoke-b1-invito-shop-checklist.md), archiviato il
> 2026-12-06. Quello provava un modello che non c'è più: portale e shop come due porte, tre vesti separate
> (`OPERATORE`, `CLIENTE_PORTALE`, `SHOP_CUSTOMER`), l'invito allo shop e il pulsante «Attiva accesso shop».
> Dal 2026-12-03/04 la veste del cliente è **una**, `CLIENTE`, e vale **presso un'azienda**; il cliente entra
> dalla **porta** di quell'azienda; l'invito allo shop e il pulsante sono ritirati. Del vecchio smoke restano
> le domande, non i passi: l'invito con un'email nuova e con un'email già nota, l'isolamento delle vesti, i
> casi limite.
>
> **Perché esiste.** Il giro è chiuso a codice su tutti i lati (DB applicato e verde, BE e FE committati il
> 2026-12-04, test sul DB vero), ma **nessuno l'ha mai visto a video**: che il link dell'invito parta
> dall'indirizzo della porta, che la pagina di attivazione si apra sotto la base della porta, che la porta
> sbagliata non apra la veste. Un link costruito sulla base sbagliata non dà errori: porta il cliente su una
> pagina che non lo fa entrare.
>
> **Stato**: ✏️ scritto il 2026-12-06 rileggendo il codice; **eseguito in parte** (riscontro del 2026-12-31, §7):
> fatti i passi 1.1, 1.3 e 1.4 e l'ingresso del 4.1, sulla porta `…/negozio-test` aperta il 2026-12-30 per il
> negozio dell'area clienti. **Tutto il resto è da eseguire**: i passi fatti portano un ✅ accanto al numero.
> **Ambiente**: sviluppo (`dbdev`).
> **Dove**: Amm. Software → *Emittenti fiscali* (kebab → «Porte del portale»; la matrice delle utility);
> Anagrafiche → *Clienti* → drawer → pulsante **Web** («Accessi web»); Anagrafiche → *Iscrizioni*;
> Amm. Software → *Giornale email*. Dal lato del cliente: `…/ProvaX/login` e `…/ProvaX/iscrizione`.
>
> **L'iscrizione da sé** (§5-bis) è entrata qui il 2026-12-12 dalla chiusura di
> [brief-db-accessi-area-clienti](../work-done/2026/brief-db-accessi-area-clienti.md) (§5.15.16, A, «Da provare a mano dalla
> porta vera»): le API sono provate dalla porta vera il 2026-12-11, **le pagine nessuno le ha guardate**.
> Il *come funziona* sta nella guida [architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md)
> §8.2.
>
> **Il secondo fattore di chi entra per un'azienda** (§4-bis) è entrato qui il 2026-12-18 dalla chiusura di
> [brief-db-secondo-fattore-vesti-aziendali](../work-done/2026/brief-db-secondo-fattore-vesti-aziendali.md) (D-M5):
> la regola è provata sul DB vero e da un test che entra dalla porta, ma **nessuno ha visto le pagine**. Si fa con
> gli utenti di prova, non con i clienti A e B. Il *come funziona* sta nella guida
> [risorse-umane-e-accessi](../../guide/risorse-umane-e-accessi.md) §«Secondo fattore di autenticazione».

---

## ⛔ Prima di cominciare

| | Cosa | Perché |
| --- | --- | --- |
| **Utenti** | Il **super admin** (binding al profilo `SUPER_ADMIN`) solo per il §1. Per il resto un **operatore** con `TUTTO` sul cliente e l'azienda di prova nel suo perimetro, che lavora su quell'azienda | ⚠️ Il super admin passa senza permessi: i casi del §5 sarebbero verdi per costruzione. Dal 2026-11-24 il flag `is_superuser` di Django non concede più niente |
| **Browser** | Due: uno per l'operatore, uno in **incognito** per il cliente | Il cookie di refresh è uno per browser: un login del cliente sostituirebbe quello dell'operatore |
| **Mail** | In sviluppo la mail non parte: è stampata, e il *Giornale email* la segna `SIMULATA`. Il **link** si copia da lì. ⚠️ Vale solo con `DEBUG` acceso: il 2026-12-11 `backend-dev` ha `DEBUG` spento e un account SMTP vero, e la mail **parte** (`SENT`). Usare indirizzi `@example.invalid` | Ogni invito del copione si apre da lì |
| **Persone** | Un cliente **A** con un'email mai vista in anagrafica; un cliente **B** di cui la persona di prova è già referente o operatore (un'email con una credenziale e una password) | §2 e §3 |
| **Aziende** | L'azienda di prova **X**, e una seconda azienda **Y** del perimetro dell'operatore | §4.3 |
| **Porte** | Il §1 le costruisce. L'indirizzo è quello con cui apri il frontend in sviluppo (host e porta TCP) più un percorso, per esempio `…/ProvaX`. Dal 2026-12-30 su `dbdev` c'è già una porta accesa e principale, la 3430 `…/negozio-test`: chi prende la sua azienda come **X** legge `/negozio-test` dove il copione scrive `/ProvaX`, e salta 1.3 e 1.4 | Senza porta principale l'invito di un cliente non parte (§1.2) |

---

## 1. Le porte dell'azienda (super admin)

> **Riscontro del 2026-12-31.** I passi col ✅ sono fatti sulla porta 3430 `…/negozio-test`, aperta e resa
> principale il 2026-12-30. ⚠️ 1.2 su quell'azienda non si può più provare (la porta principale c'è): si prova su
> un'azienda che non ne ha ancora una. 1.5, 1.6 e 1.7 non sono fatti: una porta non si cancella, e in tabella ci
> sono solo la 3430 e la 1627 (`…/ProvaX` su `DEVA`, spenta dal 2026-12-11).

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **1.1** ✅ | *Emittenti fiscali* → kebab di **X** → «Porte del portale» | Si apre il drawer «Porte del portale», con l'aiuto e «Nuova porta» | — |
| **1.2** | Prima di creare la porta: dal browser dell'operatore, **invita** il cliente A (§2.1) | Rifiutato: `E_AZIENDA_SENZA_PORTA`, col suo messaggio (non «mail non partita») | Messaggio di mail fallita = il codice è stato inghiottito dal `try` della spedizione |
| **1.3** ✅ | «Nuova porta»: `…/ProvaX` → salva | «Porta aperta»; in lista, accesa | — |
| **1.4** ✅ | Kebab della porta → «Rendi principale» → conferma | «Porta principale cambiata»; la colonna principale la segna | — |
| **1.5** | Un indirizzo lungo (più di 255 caratteri, sotto i 300) | Accettato | Rifiutato prima del DB = il limite è tornato quello della chiave (255) |
| **1.6** | Una seconda porta, **spenta**; prova a renderla principale | Rifiutato sul campo `principale` (`E_ANAG_VALIDAZIONE`) | — |
| **1.7** | Apri una porta anche per **Y** (`…/ProvaY`), principale | Accesa e principale | Serve al §4.3 |

---

## 2. L'invito con un'email nuova (cliente A)

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **2.1** | Operatore, lavorando su **X**: cliente A → pulsante **Web** → invita con l'email nuova | Toast; il referente è **«Invito inviato»**, con l'azienda accanto alla veste | «Invito non spedito» con la mail partita = il verbo che segna l'invito non è stato chiamato |
| **2.2** | *Giornale email*: l'ultima mail | Testo dell'invito con la scelta della password; il link comincia con l'**indirizzo della porta principale** di X, seguito da `/attivazione-portale/<token>` | Link su `FRONTEND_URL` = l'invito non legge la porta: il cliente attiverebbe una veste su una pagina che non lo fa entrare |
| **2.3** | Browser in incognito: apri il link | La pagina di attivazione si apre **sotto la base della porta** (`/ProvaX/…`) e chiede la password | Pagina vuota o 404 = la base del router non è quella della porta (`GET /core/porta/`) |
| **2.4** | Scegli una password che rispetta le regole → conferma | Attivato; si torna al login | — |
| **2.5** | Operatore: riapri «Accessi web» del cliente A | Il referente è **Attivo** | — |
| **2.6** | Riapri lo stesso link | «Il link non è valido o è scaduto» | Il link riattiva = il token non è monouso |

---

## 3. L'invito con un'email già nota (cliente B)

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **3.1** | Operatore: cliente B → **Web** → invita con l'email della persona che ha già una credenziale | Toast, «Invito inviato» | — |
| **3.2** | *Giornale email* | Il testo dice di entrare **con le credenziali che usi già**; nessuna password da scegliere | — |
| **3.3** | Incognito: apri il link | Attivazione con **un clic**, senza password | Chiede la password = l'invito ha creato una credenziale nuova invece di riusare quella dell'email |
| **3.4** | Dal browser normale: esci e rientra nell'amministrazione con la **password di sempre** (se la persona è operatore) | Entra | La password non va più = l'attivazione ha toccato la credenziale |

---

## 4. L'ingresso dalla porta

Dal 2026-12-11 il cliente entra a video (R-PROFILO-1): il §4.1 lo prova dal form. ⚠️ Il ✅ del 4.1 vale per
l'ingresso (si entra dalla porta `…/negozio-test` e si lavora nel negozio, 2026-12-30/31) con clienti che la veste
l'avevano già: l'ingresso di un cliente **appena invitato** (A) resta da fare, col §2. Ciò che si vede dopo
l'ingresso è riscritto il 2026-12-31 sul layout dell'area clienti (2026-12-29). I passi da 4.2 in poi chiamano
l'API dalla **console del browser in incognito**, aperto sulla pagina della porta (`…/ProvaX/login`), così la chiamata passa dallo stesso proxy
dell'app.

```js
// Lo snippet di tutto il §4: cambia email, password e percorso secondo il passo.
const entra = async (email, password, percorso = '/ProvaX/login') => {
  const r = await fetch('/api/v1/portale/token/', {
    method: 'POST',
    credentials: 'include',
    headers: { 'Content-Type': 'application/json', 'X-Pagina-Percorso': percorso },
    body: JSON.stringify({ email, password }),
  })
  const body = await r.json()
  console.log(r.status, body)
  return body
}
const me = async (access) => {
  const r = await fetch('/api/v1/core/me/', { headers: { Authorization: `Bearer ${access}` } })
  const b = await r.json()
  const data = b.data ?? b
  console.log(r.status, { ruolo: data?.ruolo_applicativo, super: data?.is_super_admin, aree: data?.permessi_area })
}
```

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **4.1** ✅ | Incognito, `…/ProvaX/login`: entra con email e password del cliente A dal **form** | Il primo campo è **Email** e non c'è il link «Accesso operatori». Si entra, sotto `/ProvaX/portale`, nell'**area clienti**: la pagina è il catalogo del negozio, senza il menu laterale e senza le schede dell'operatore. In alto l'azienda della porta, le voci «Catalogo», «Ordini», «Carrello» e «Profilo» (sul telefono in basso), «Benvenuto» col nome del cliente e le sue iniziali o la sua immagine; nella scheda che si apre da lì il suo nome e «Cliente». Non c'è la lente della ricerca, e Ctrl+K non apre niente | Il menu laterale o le schede dell'operatore = la rotta non usa il layout dell'area clienti. Nome di un'altra persona, o dell'operatore = il profilo non è quello della veste. Campo «Username», o «L'utente non ha accesso a questo canale» = il form chiama la porta dell'amministrazione: `GET /core/porta/` non dice `porta: true` |
| **4.1-bis** | Dalla stessa pagina: «Password dimenticata?» | Chiede l'**email** | «Nome utente o email» = la pagina non sa di essere di una porta |
| **4.1-ter** | Pagina dell'operatore, senza porta: `/login` | Chiede **Username**, e l'operatore entra come sempre | — |
| **4.1-quater** | Solo se X ha una porta **senza percorso**: apri `/login` su quell'host | Chiede l'**Email**; «Accesso operatori» passa a **Username**, e da lì l'operatore entra | Nessun link = l'operatore resta fuori da quell'host |
| **4.2** | Console: `const a = await entra('<email di A>', '<password>')` | **200** con `access` nel corpo (il refresh esce nel cookie) | `E_PORTA_NON_TROVATA` = la porta di 1.3 non combacia con host e percorso |
| **4.3** | `await me(a.access)` | `ruolo: "CLIENTE"`, `super: false`, nessuna area dell'operatore | `super: true` o le aree dell'operatore = il resolver non legge la veste della sessione |
| **4.3-bis** | `fetch('/api/v1/anagrafiche/risorse-umane/lookup/', { headers: { Authorization: `Bearer ${a.access}` } }).then(r => r.status)`, poi lo stesso con `/api/v1/core/parameters/settings/` | **403** tutte e due: le rotte senza area sono della sola veste `OPERATORE` (Q-PROFILO-1) | 200 = il cliente legge i dipendenti e i parametri dell'azienda |
| **4.4** | `await entra('<email di A>', '<password>', '/ProvaY/login')` | **403** `E_VESTE_NON_ATTIVA`: la veste di A vale presso X, non presso Y | 200 = la porta non filtra le vesti per azienda |
| **4.5** | `await entra('<email di A>', '<password>', '/NonEsiste/login')` | `E_PORTA_NON_TROVATA` | — |
| **4.6** | `await entra('<email di A>', '<password>', 'ProvaX/login')` (senza la `/`) | `E_AUTH_CHIAMATA_NON_VALIDA` | — |
| **4.7** | Spegni la porta di X (super admin, §1); riprova 4.2 | `E_PORTA_NON_TROVATA`. Riaccendila | — |
| **4.8** | La persona del §3, se è referente di **due** clienti su X: `entra(...)` | Nessun token: la risposta porta `veste_da_scegliere: true`, una sfida e l'elenco dei soggetti. La scelta si completa con `POST /api/v1/portale/token/veste/` `{ sfida, identita_id }` | Token diretto con due vesti = la porta non chiede «per chi» |
| **4.9** | Dal browser normale: login dell'**amministrazione** con l'email del cliente A (che non è operatore) | Rifiutato: `E_VESTE_NON_ATTIVA` | — |
| **4.10** | `fetch('/api/v1/shop/token/', …)` con le credenziali di A | `E_VESTE_NON_ATTIVA`: lo shop oggi non apre nessuna veste | — |

---

## 4-bis. Il secondo fattore di chi entra per un'azienda (D-M5)

Chi ha una veste di cliente o di fornitore del portale su un soggetto che **non è un privato** (ditta individuale
compresa) deve usare il secondo fattore: è il motivo `SOGGETTO` di `script.fn_totp_obbligatorio`. La regola è della
**credenziale**, e il cancello del backend la legge a ogni richiesta, non solo al login.

**Prima:**

- **Gli utenti di prova** (run book §11): `dev.portale2` (cliente di una società, senza telefono configurato) e
  `dev.portale1` (cliente privato), sull'azienda di prova A (`DEVA`). Entrano con l'email,
  `<username>@sviluppo.invalid`. Le password le dà `./manage-env.sh provision_utenti_sviluppo`: chi non le ha più
  le rigenera con `--nuove-password`.
- **La porta di `DEVA` accesa**: quella del 2026-12-11 è la 1627, oggi **spenta**. Si riaccende da «Porte del
  portale» (§1). Nei passi l'indirizzo è `…/ProvaA`: va sostituito con il percorso vero.
- **Un'app di autenticazione sul telefono** (Google Authenticator, Microsoft Authenticator…).
- **Due browser**: il SUPER_ADMIN nel normale, il cliente in **incognito**.

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **4b.1** | SUPER_ADMIN: area *Accessi* → «Altri accessi», filtro sul secondo fattore **obbligatorio** | Ci sono `dev.portale2` e `dev.fornitore`; **non** ci sono `dev.portale1` né `dev.multiveste` | `dev.portale2` assente = la colonna non legge il motivo del soggetto. `dev.portale1` presente = il privato è preso per un'azienda |
| **4b.2** | Il drawer di `dev.portale2` → sezione «Secondo fattore» | Obbligatorio, con la frase «È obbligatorio comunque perché la persona accede per un'azienda: dipende dal soggetto dell'accesso, non si toglie da qui.» | Interruttore spento senza spiegazione = il drawer non conosce il motivo `SOGGETTO` |
| **4b.3** | Incognito: `…/ProvaA/login`, email e password di `dev.portale2` | Dopo la password si apre «Sicurezza dell'accesso», con «Prima di continuare devi attivare il secondo fattore di autenticazione.» e il motivo «Lo richiede l'accesso per un'azienda.» | Si apre il portale = il cancello non vede l'obbligo. A video la chiave `auth.secondo_fattore.motivo.SOGGETTO` = manca la frase |
| **4b.4** | Dalla barra degli indirizzi: `…/ProvaA/portale` | Si torna su «Sicurezza dell'accesso»: il portale resta chiuso finché il telefono non è configurato | Il portale si apre = il cancello lascia passare (403 `E_TOTP_CONFIGURAZIONE_RICHIESTA` atteso) |
| **4b.5** | «Configura il secondo fattore»: la password, il QR inquadrato, i codici di recupero scaricati, il codice dell'app → «Attiva» | «Secondo fattore attivato.», e il portale si apre **nella stessa sessione**, senza rifare il login | Si torna al login = la sessione non si accorge che l'obbligo è soddisfatto |
| **4b.6** | Esci, poi rientra con email e password | Dopo la password chiede il **codice dell'app**; col codice si entra | Si entra con la sola password = il login della porta non legge l'obbligo |
| **4b.7** | Esci, poi entra con `dev.portale1` | Si entra con la **sola password**, senza la pagina «Sicurezza dell'accesso» | La pagina si apre = il privato ha un obbligo che non deve avere |
| **4b.8** | Rientra con `dev.portale2` e resta nel portale. SUPER_ADMIN: drawer di `dev.portale2` → disattiva il secondo fattore, col motivo (per esempio «collaudo»). Incognito: un'azione qualunque (apri una pagina del portale) | Si torna su «Sicurezza dell'accesso» **a sessione aperta**, senza un nuovo login | Si continua a navigare = il cancello legge l'obbligo solo al login. ⚠️ Una pagina già caricata resta a video finché non chiama il backend |
| **4b.9** | SUPER_ADMIN: riapri il drawer di `dev.portale2` | Secondo fattore non configurato, obbligo **ancora acceso** con la frase del 4b.2 | Obbligo spento = disattivare il dispositivo ha tolto anche l'obbligo del soggetto |

**Alla fine:** `dev.portale2` resta senza telefono, come lo lascia il provisioning (lo ha già fatto il 4b.8). Si
spegne di nuovo la porta 1627, se era stata riaccesa. Sul telefono si cancella la voce dell'app.

---

## 5. Reinvio, disattivazione, ciò che è ritirato

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **5.1** | Cliente A: invita un **secondo** referente con un'altra email nuova, **non** attivare; copia il link. Poi «Reinvia invito» | Parte un link nuovo; il **vecchio** link dà «non valido o scaduto» | Il vecchio link attiva = il reinvio non chiude il token precedente |
| **5.2** | Su quel referente, col link nuovo non usato: **disattiva** | Il referente è spento; il link pendente dà «non valido o scaduto» | Il link attiva = la disattivazione non chiude gli inviti pendenti: difetto di **modello** |
| **5.3** | Operatore che **non** ha l'azienda X nel perimetro, o non ha `TUTTO` sul cliente: «Accessi web» di A | L'invito e la disattivazione sono rifiutati | — |
| **5.4** | Incognito, console: `fetch('/api/v1/portale/profile/activate-shop/', { method: 'POST', headers: { Authorization: 'Bearer ' + a.access } })` | **404**: la rotta è tolta (2026-12-10) | — |
| **5.5** | Il profilo del cliente (se la pagina si raggiunge) | Nessun pulsante «Attiva accesso shop» | — |
| **5.6** | Il pannello «Accessi web» del cliente | Nessuna sezione shop, nessun «Invia invito shop» | — |

---

## 5-bis. L'iscrizione da sé (la pagina della porta)

**Prima:** la porta di X accesa (§1.3; quella di prova del 2026-12-11 è la 1627 su `DEVA`, oggi **spenta**:
si riaccende da «Porte del portale») e almeno una utility **aperta** su X (*Emittenti fiscali* → la matrice
delle utility). Browser in incognito. Email `@example.invalid`, una diversa per ogni domanda. Il cliente di
prova del 2026-12-11 (`SGT-0462693`) resta in anagrafica: non si riusa la sua email per una domanda nuova.

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **5b.0** | Incognito: `…/ProvaX/login` | Sotto il form, accanto a «Password dimenticata?», il link **«Non hai ancora un accesso? Iscriviti»**; porta a `…/ProvaX/iscrizione`. Con «Accesso operatori» (solo su una porta senza percorso) il link sparisce | Nessun link con l'iscrizione aperta = il modulo della porta non si legge dal login (rete, freno, porta) |
| **5b.1** | Incognito: `…/ProvaX/iscrizione` | Pagina «Iscriviti» sotto `/ProvaX/`, con l'invito a compilare. Il campo **Servizio** propone le sole utility aperte su X; la natura, le sole che il ruolo cliente ammette | Pagina vuota o 404 = la base del router non è quella della porta. Utility chiuse in elenco = il modulo non legge la matrice |
| **5b.2** | Invia senza compilare | «Completa i campi obbligatori evidenziati.», e i campi segnati | Domanda partita, o errore generico = il controllo dei campi non c'è |
| **5b.3** | Privato, **codice fiscale sbagliato** → invia | L'errore sta **sul campo** del codice fiscale (`E_CF_NON_VALIDO`) | Toast generico, campo non segnato = il codice non arriva al suo campo |
| **5b.4** | Natura **società** | Compaiono i dati societari e il **Referente** | — |
| **5b.5** | Privato, dati giusti, email nuova → «Invia la domanda» | La frase di sempre (non dice se l'email o il soggetto esistono già). Nel *Giornale email*: la mail col nome di **X** (non del prodotto), un link che comincia con l'indirizzo della porta seguito da `/iscrizione/<token>`, e la scadenza | Link su `FRONTEND_URL` = la domanda non legge la porta. Nome del prodotto = `azienda` non letta (Q-A-EMAIL-1) |
| **5b.6** | Apri il link | Pagina sotto `/ProvaX/`: «Ci sei quasi: scegli la password con cui accederai.» | Chiede la password per un'email che ha già un accesso = la pagina non chiede al DB se serve (5b.11) |
| **5b.7** | Una password **debole** → «Completa l'iscrizione» | Rifiutata sul campo (`E_ISCRIZIONE_PASSWORD_NON_VALIDA`); il link **resta buono**: si riprova dalla stessa pagina | «Link non valido» al secondo tentativo = il token si consuma anche quando la conferma si ferma |
| **5b.8** | Password buona → «Completa l'iscrizione» | Si va al **login** della porta; da lì si entra come al §4.1 (l'area clienti, col nome del cliente e le sue iniziali) | Entra con un nome che non è il suo = il profilo non è quello della veste |
| **5b.9** | Riapri lo stesso link | «Il link non è valido o è scaduto. Puoi fare di nuovo la domanda d'iscrizione.» | Il link conferma di nuovo = il token non è monouso |
| **5b.10** | Operatore: *Clienti* → il cliente nuovo | C'è, cliente di X, col soggetto **da verificare** | — |
| **5b.11** | Una domanda con l'email della persona del §3 (ha già una credenziale), come privato → apri il link | «Ci sei quasi: accederai con la password che usi già.», **nessuna** password da scegliere | Chiede una password = la conferma creerebbe una seconda credenziale |
| **5b.12** | Una domanda di una **società** con un'email nuova → conferma dal link | Non nasce niente: la domanda passa all'operatore. In *Iscrizioni* è «Da decidere», col motivo (`PARTITA_IVA`) | Nasce il cliente = una società entra senza che nessuno ne controlli la rappresentanza |
| **5b.13** | Operatore che lavora su X: quella domanda → «Approva» → conferma | «Domanda approvata: invito spedito a …»; nel *Giornale email* l'invito del §2.2 | — |
| **5b.14** | Un'altra domanda come in 5b.12 → «Rifiuta» col motivo | «Domanda rifiutata.»; nel dettaglio il motivo scritto, accanto a quello per cui era arrivata | — |
| **5b.15** | Operatore con X nel perimetro che lavora su **Y**, oppure senza `TUTTO` sul cliente: la lista *Iscrizioni* | Le domande di X ci sono, ma «Approva» e «Rifiuta» sono **spenti**, col motivo | Pulsanti accesi e rifiuto al clic = la lista non legge `vw_iscrizioni_azioni` |
| **5b.16** | Chiudi tutte le utility di X; ricarica `…/ProvaX/iscrizione` | «Questa azienda non accetta iscrizioni online.», nessun modulo | Il modulo si compila e la domanda viene rifiutata all'invio = la pagina non legge il modulo vuoto |
| **5b.17** | Alla fine | Riapri le utility come le hai trovate; spegni di nuovo la porta 1627, se l'avevi riaccesa | — |

Dopo 5b.16 (utility chiuse): ricarica `…/ProvaX/login`, il link «Iscriviti» **non** c'è più.

---

## 6. 🔴 I punti già noti, da confermare a video

- **Che cosa non ha traccia sul DB di sviluppo al 2026-12-31** (fatto datato, letto da super admin):
  nessuna mail d'invito nel *Giornale email* dal 2026-12-06 e nessuna veste `CLIENTE` nata da un invito (§2, §3,
  §5); nessuna domanda d'iscrizione dopo quella dell'11 dicembre sulla porta 1627, che da allora non è più stata
  riaccesa (§4-bis e §5-bis sulle pagine). I passi dalla console (§4.2 … 4.10) non lasciano traccia: nessuno li
  ha registrati come fatti.

- ✅ **Il cliente entra (2026-12-11).** Fino a quel giorno `/api/v1/core/me/` rispondeva 400, perché il profilo
  voleva la veste di operatore (R-PROFILO-1 in
  [brief-db-accessi-area-clienti](../work-done/2026/brief-db-accessi-area-clienti.md) §5.15.16, A).
- **Ricaricare la pagina molte volte di fila riporta al login.** Nginx frena i rinnovi del token ravvicinati e
  risponde 429: fra un ricaricamento e l'altro si aspetta qualche secondo.
- ✅ **Il cliente non legge più elenchi che non sono suoi** (Q-PROFILO-1, 2026-12-12): lo prova il §4.3-bis.
- **Il collaudo delle sessioni per veste**
  ([collaudo-in-app-accessi-sessioni-per-veste](collaudo-in-app-accessi-sessioni-per-veste.md)) costruisce
  le sue persone con l'**invito allo shop** (§0.2) e prova «Disattiva accesso shop» (§4.2), entrambi ritirati
  il 2026-12-04: va riallineato sulla veste `CLIENTE` e sulla porta prima di eseguirlo.

## 7. Registro

| Data | Che cosa |
| --- | --- |
| 2026-12-31 | Riscontro di ciò che è già fatto, dopo l'apertura della porta `…/negozio-test` per il negozio (2026-12-30): ✅ su 1.1, 1.3, 1.4 e sull'ingresso del 4.1; stato «eseguito in parte»; §4.1 riscritto sul layout dell'area clienti (catalogo, voci in alto, niente «Portale» e «Home»), e 5b.8 con lui; «Prima di cominciare» con la porta 3430; nel §6 ciò che sul DB non ha traccia. §4.10 riletto sul codice: resta valido |
| 2026-12-18 | §4-bis: il secondo fattore di chi entra per un'azienda (D-M5), dalla chiusura di `brief-db-secondo-fattore-vesti-aziendali` (passo 7, il collaudo a video) |
| 2026-12-12 | §5-bis: il link «Iscriviti» dal login della porta (5b.0); l'iscrizione da sé, dalla chiusura di `brief-db-accessi-area-clienti` (l'occhio sulle pagine, mai fatto); «Dove» con *Iscrizioni* e la pagina della porta |
| 2026-12-12 | §4.3-bis: il cliente non apre le rotte senza area (Q-PROFILO-1); §6 riallineato |
| 2026-12-11 | Il cliente entra dal form (R-PROFILO-1): §4.1 con ciò che si vede in testata, tolto l'avviso, §6 riallineato |
| 2026-12-11 | Il form di login segue la porta: §4.1 riscritto, aggiunti §4.1-bis … quater; nel §6 il profilo che rifiuta il cliente (R-PROFILO-1) |
| 2026-12-11 | «Prima di cominciare»: con `DEBUG` spento la mail parte davvero |
| 2026-12-10 | §5.4: `activate-shop` risponde 404, la rotta è tolta; tolto dal §6 il punto sui due stub, ritirati |
| 2026-12-06 | Scritto dallo smoke di aprile (`smoke-b1-invito-shop-checklist.md`, archiviato), riletto sul codice: la veste `CLIENTE` per azienda e le porte al posto di portale e shop; tolti il cross-veste dal profilo e gli inviti dello shop (ritirati), le regressioni automatiche (non sono un collaudo a video); il login del cliente provato dalla console, perché il form è forzato sull'amministrazione |
