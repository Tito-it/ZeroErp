# Collaudo in-app · Accessi dei clienti: la porta dell'azienda, l'invito, l'ingresso «per chi»

> **Ultimo aggiornamento**: 6 dicembre 2026

> **Cos'è.** Il copione della validazione a video dell'accesso dei clienti: si tiene aperto accanto
> all'applicazione e si spunta, dall'alto in basso. Non è il piano: il *perché* sta in
> [brief-db-accessi-area-clienti.md](brief-db-accessi-area-clienti.md) (§5.10, la veste `CLIENTE` per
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
> **Stato**: ✏️ scritto il 2026-12-06 rileggendo il codice; **da eseguire**.
> **Ambiente**: sviluppo (`dbdev`).
> **Dove**: Amm. Software → *Emittenti fiscali* (kebab → «Porte del portale»); Anagrafiche → *Clienti* →
> drawer → pulsante **Web** («Accessi web»); Amm. Software → *Giornale email*.

---

## ⛔ Prima di cominciare

| | Cosa | Perché |
| --- | --- | --- |
| **Utenti** | Il **super admin** (binding al profilo `SUPER_ADMIN`) solo per il §1. Per il resto un **operatore** con `TUTTO` sul cliente e l'azienda di prova nel suo perimetro, che lavora su quell'azienda | ⚠️ Il super admin passa senza permessi: i casi del §5 sarebbero verdi per costruzione. Dal 2026-11-24 il flag `is_superuser` di Django non concede più niente |
| **Browser** | Due: uno per l'operatore, uno in **incognito** per il cliente | Il cookie di refresh è uno per browser: un login del cliente sostituirebbe quello dell'operatore |
| **Mail** | In sviluppo la mail non parte: è stampata, e il *Giornale email* la segna `SIMULATA`. Il **link** si copia da lì. ⚠️ Vale solo con `DEBUG` acceso: il 2026-12-11 `backend-dev` ha `DEBUG` spento e un account SMTP vero, e la mail **parte** (`SENT`). Usare indirizzi `@example.invalid` | Ogni invito del copione si apre da lì |
| **Persone** | Un cliente **A** con un'email mai vista in anagrafica; un cliente **B** di cui la persona di prova è già referente o operatore (un'email con una credenziale e una password) | §2 e §3 |
| **Aziende** | L'azienda di prova **X**, e una seconda azienda **Y** del perimetro dell'operatore | §4.3 |
| **Porte** | Il §1 le costruisce. L'indirizzo è quello con cui apri il frontend in sviluppo (host e porta TCP) più un percorso, per esempio `…/ProvaX` | Senza porta principale l'invito di un cliente non parte (§1.5) |

---

## 1. Le porte dell'azienda (super admin)

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **1.1** | *Emittenti fiscali* → kebab di **X** → «Porte del portale» | Si apre il drawer «Porte del portale», con l'aiuto e «Nuova porta» | — |
| **1.2** | Prima di creare la porta: dal browser dell'operatore, **invita** il cliente A (§2.1) | Rifiutato: `E_AZIENDA_SENZA_PORTA`, col suo messaggio (non «mail non partita») | Messaggio di mail fallita = il codice è stato inghiottito dal `try` della spedizione |
| **1.3** | «Nuova porta»: `…/ProvaX` → salva | «Porta aperta»; in lista, accesa | — |
| **1.4** | Kebab della porta → «Rendi principale» → conferma | «Porta principale cambiata»; la colonna principale la segna | — |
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

Dal 2026-12-11 il cliente entra a video (R-PROFILO-1): il §4.1 lo prova dal form. I passi da 4.2 in poi chiamano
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
| **4.1** | Incognito, `…/ProvaX/login`: entra con email e password del cliente A dal **form** | Il primo campo è **Email** e non c'è il link «Accesso operatori». Si entra, sotto `/ProvaX/portale`: in testata le iniziali del cliente, e nella scheda che si apre da lì il suo nome e «Cliente». Non c'è la lente della ricerca, e Ctrl+K non apre niente. Menu e linguetta dicono «Portale» e «Home» | Nome di un'altra persona, o dell'operatore = il profilo non è quello della veste. Campo «Username», o «L'utente non ha accesso a questo canale» = il form chiama la porta dell'amministrazione: `GET /core/porta/` non dice `porta: true` |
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

## 6. 🔴 I punti già noti, da confermare a video

- ✅ **Il cliente entra (2026-12-11).** Fino a quel giorno `/api/v1/core/me/` rispondeva 400, perché il profilo
  voleva la veste di operatore (R-PROFILO-1 in
  [brief-db-accessi-area-clienti](brief-db-accessi-area-clienti.md) §5.15.16, A).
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
| 2026-12-12 | §4.3-bis: il cliente non apre le rotte senza area (Q-PROFILO-1); §6 riallineato |
| 2026-12-11 | Il cliente entra dal form (R-PROFILO-1): §4.1 con ciò che si vede in testata, tolto l'avviso, §6 riallineato |
| 2026-12-11 | Il form di login segue la porta: §4.1 riscritto, aggiunti §4.1-bis … quater; nel §6 il profilo che rifiuta il cliente (R-PROFILO-1) |
| 2026-12-11 | «Prima di cominciare»: con `DEBUG` spento la mail parte davvero |
| 2026-12-10 | §5.4: `activate-shop` risponde 404, la rotta è tolta; tolto dal §6 il punto sui due stub, ritirati |
| 2026-12-06 | Scritto dallo smoke di aprile (`smoke-b1-invito-shop-checklist.md`, archiviato), riletto sul codice: la veste `CLIENTE` per azienda e le porte al posto di portale e shop; tolti il cross-veste dal profilo e gli inviti dello shop (ritirati), le regressioni automatiche (non sono un collaudo a video); il login del cliente provato dalla console, perché il form è forzato sull'amministrazione |
