## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_provisiona_dati_di_sviluppo`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [dbops.credenziali_di_prova](/dbzero/dbops/tabelle/credenziali_di_prova) — l'etichetta delle credenziali di prova
> * [dbops.soggetti_di_prova](/dbzero/dbops/tabelle/soggetti_di_prova) — l'etichetta dei soggetti di prova
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — le vesti degli utenti di prova
>
> Approfondimento funzioni:
>
> * [dbops.fn_dati_di_sviluppo_ammessi_su_valori](/dbzero/dbops/funzioni/fn_dati_di_sviluppo_ammessi_su_valori) — la regola dell'ambiente
> * [script.fn_ambiente_installazione](/dbzero/script/funzioni/fn_ambiente_installazione) — l'ambiente dichiarato dell'installazione
> * [anagrafiche.fn_crea_operatore](/dbzero/anagrafiche/funzioni/fn_crea_operatore) — crea gli operatori di prova
> * [anagrafiche.fn_crea_auth_user](/dbzero/anagrafiche/funzioni/fn_crea_auth_user) — crea le credenziali dei portali di prova
> * [anagrafiche.fn_crea_veste](/dbzero/anagrafiche/funzioni/fn_crea_veste) — crea le vesti dei clienti e del fornitore di prova
> * [anagrafiche.fn_accendi_veste](/dbzero/anagrafiche/funzioni/fn_accendi_veste) — riaccende le vesti a ogni corsa
> * [script.fn_totp_obbligatorio](/dbzero/script/funzioni/fn_totp_obbligatorio) — chi ha l'obbligo del secondo fattore
> * [dbops.trgfn_etichette_di_prova_guard](/dbzero/dbops/funzioni/trgfn_etichette_di_prova_guard) — un'etichetta di prova non nasce in produzione

---

### 🎯 Scopo Principale

`anagrafiche.fn_provisiona_dati_di_sviluppo` crea, o rimette a posto, gli utenti e i dati di prova di
un'installazione di sviluppo, e restituisce una riga per ognuno. In un'installazione che non è di sviluppo non
parte.

La chiama il comando del backend che prepara gli utenti di sviluppo; dentro il database non la chiama nessuno.

---

### ⛔ Fuori dallo sviluppo non parte

Per prima cosa la funzione legge l'ambiente dichiarato dell'installazione: se non è `SVILUPPO` si ferma con
`E_DATI_DI_SVILUPPO_IN_PRODUZIONE`, e se l'ambiente non è dichiarato con `E_CONFIG_MANCANTE`. È la stessa regola
che impedisce a un'etichetta di prova di nascere in produzione.

---

### Che cosa crea

* due aziende emittenti di prova, `DEVA` e `DEVB`, ciascuna col suo magazzino predefinito;
* le società clienti di prova 1, 2 e 3 sull'azienda A e la B sull'azienda B, e il **privato** di prova 1 sull'azienda
  A, ciascuno col suo conto di fatturazione legato alla sua azienda;
* il fornitore di prova 1, dell'azienda A;
* due profili di prova su tutte le aree che ci sono: `DEV_LETTURA` (lettura) e `DEV_OPERATIVO` (tutto);
* gli operatori, ciascuno con la sua persona:
  * `dev.smoke`, super admin, senza limiti di azienda;
  * `dev.lettura`, col profilo di lettura;
  * `dev.bloccato`, col profilo di lettura e i contratti di vendita bloccati;
  * `dev.emittente`, col profilo operativo;
  * `dev.multiveste`, col profilo di lettura;

  tutti tranne `dev.smoke` limitati all'azienda A, e tutti con l'azienda A come azienda attiva;
* gli utenti dell'area clienti e del fornitore: `dev.portale1` sul privato 1, `dev.portale2` sulla società 2,
  `dev.fornitore` sul fornitore 1, e la veste `CLIENTE` di `dev.multiveste` sulla **sua stessa persona**, che per
  questo è anche cliente. Le vesti dei clienti sono sull'azienda A: la veste del cliente è per azienda, e il cliente ha
  un conto con quell'azienda.

⭐ Due utenti entrano per un privato e due per un'azienda, perché **chi entra per un'azienda ha l'obbligo del secondo
fattore**: `dev.portale1` e `dev.multiveste` entrano con la sola password, `dev.portale2` e `dev.fornitore` devono
configurare il telefono al primo ingresso. `dev.multiveste` non può avere come cliente un altro privato: una
credenziale è di una persona fisica sola (`E_CREDENZIALE_ALTRA_PERSONA`).

Le aziende, i clienti, il fornitore, le persone degli operatori e le credenziali portano l'**etichetta di prova**
(`dbops.soggetti_di_prova`, `dbops.credenziali_di_prova`); i profili, i magazzini e l'indirizzo di prova no.

---

### ⭐ Si può rilanciare

Una seconda corsa ritrova ogni soggetto e ogni credenziale dalla sua etichetta e lo rimette a posto: i profili
riscritti su tutte le aree che ci sono in quel momento, le vesti accese, i profili legati, le aziende, le eccezioni,
l'azienda attiva, le vesti dei portali che mancano, i magazzini che mancano, la riga del fornitore se per l'azienda A manca. Ciò che c'è già non si ricrea.

Per gli operatori rimette anche ciò che il tempo o una prova hanno tolto: il soggetto acceso, il rapporto di lavoro e la
veste validi oggi, il segno della revoca tolto, il profilo `SUPER_ADMIN` di `dev.smoke`.

**Le vesti che l'elenco non ha si spengono.** Una veste di cliente o di fornitore accesa, di uno di questi utenti, su un
soggetto di prova che oggi non gli spetta viene spenta, non revocata. Serve quando l'elenco cambia: su
un'installazione provvista prima, `dev.portale1` e `dev.multiveste` stavano sulle società 1 e 3, e basta rilanciare. Le
due società restano, senza utenti. Una veste su un soggetto che non è di prova non si tocca.

Un omonimo nato altrove **non si adotta**: se uno username o la sigla di un'azienda dell'elenco esistono già senza
etichetta, la funzione si ferma con `E_RADICE_DI_PROVA_SENZA_ETICHETTA`. L'etichetta la mette solo lei, quando crea:
è l'unico scrittore delle etichette, e per questo gira coi diritti del proprietario, con un percorso di ricerca
fissato.

Gli oggetti li scrive solo attraverso i building block e le madri dei rispettivi domini; suoi sono soltanto le
etichette e la password di una credenziale rimessa a posto. Dove la madre è un verbo che chiede il SUPER_ADMIN
(l'operatore, il profilo, il legame, lo scope), chiama la sua primitiva: il comando del backend la lancia senza un
utente in sessione, e il verbo si fermerebbe.

---

### Le password e il secondo fattore

Le password arrivano già cifrate dal comando, come un oggetto da username a hash. Un utente nuovo senza password
nasce con una password inutilizzabile, e non entra finché non la si dà; uno esistente senza password tiene la sua.
Un argomento che non è un oggetto si rifiuta con `E_SCRIPT_CHIAMATA_NON_VALIDA`.

Il secondo fattore lo configura il comando dopo, e la funzione gli dice a chi (`dev.smoke`). ⚠️ Non è l'elenco di chi ne
ha l'obbligo: quello lo dice `script.fn_totp_obbligatorio`, e `dev.portale2` e `dev.fornitore` se lo configurano da sé.

---

### Il contesto della sessione torna com'era

Per creare le cose che hanno un padrone la funzione imposta da sé l'utente e l'azienda della sessione (vuoti per i
conti di fatturazione, `dev.smoke` dentro l'azienda per i magazzini e il fornitore), e alla fine li rimette com'erano.

---

### Che cosa restituisce

Una riga per ogni soggetto e ogni credenziale: che cos'è, la chiave dell'elenco, l'identificativo, se è stato creato
o rimesso a posto e, per le credenziali, se il comando le deve configurare il secondo fattore. Una credenziale con più vesti
(`dev.multiveste`) compare una volta sola.

---

### ⚠️ Che cosa oggi non copre

* **I clienti e il fornitore non si rimettono validi.** Per loro una corsa riaccende la veste, ma non tocca le sue date
  né lo stato del soggetto: se una prova li ha spenti o fatti scadere, l'utente del portale resta senza accesso.
* **Una veste revocata di un utente del portale ferma il comando.** La revoca tiene, e il rilancio non la toglie: la
  toglie un nuovo invito.

---

### Codici errore

| Codice | Quando |
| --- | --- |
| `E_DATI_DI_SVILUPPO_IN_PRODUZIONE` | l'installazione non è di sviluppo |
| `E_CONFIG_MANCANTE` | l'ambiente dell'installazione non è dichiarato (da `script.fn_ambiente_installazione`) |
| `E_SCRIPT_CHIAMATA_NON_VALIDA` | le password non sono un oggetto da username a hash |
| `E_RADICE_DI_PROVA_SENZA_ETICHETTA` | uno username o la sigla di un'azienda dell'elenco esistono già senza l'etichetta di prova |

Più quelli dei building block e delle madri che chiama.

---

### Test

* `db/pgtap/anagrafiche/test-fn-provisiona-dati-di-sviluppo-v1.sql` (gira da proprietario) — la forma (diritti del
  proprietario, percorso di ricerca fissato); la prima corsa: le radici create o rimesse a posto, le etichette, il
  secondo fattore, il super admin, le vesti accese e solo quelle dell'elenco, profili, aziende, eccezioni, azienda attiva, conti di
  fatturazione, magazzini, il contesto rimesso com'era; la seconda corsa: tutto rimesso a posto senza etichette
  nuove, la password data che si scrive, un'area nuova che entra nel profilo; l'omonimo senza etichetta rifiutato e
  non adottato; l'obbligo del secondo fattore dei quattro utenti del portale, e un'installazione di prima rimessa a
  posto. Dove lo schema di Django è vuoto (la CI) i casi che creano credenziali si saltano, e resta la forma.
* `db/pgtap/dbops/test-etichette-di-prova-v1.sql` — il rifiuto in produzione.
* Nessun test prova l'ambiente non dichiarato, le password che non sono un oggetto, né che il super admin tolto non
  torni al rilancio.

---

### Note di migrazione

* 2026-10-18 — nasce insieme al comando del backend per gli utenti di sviluppo; gli indirizzi dei soggetti di prova
  passano a `fn_crea_indirizzo_soggetto` nel contratto nuovo della madre.
* 2026-11-27 — le eccezioni sugli oggetti degli utenti di prova dalla primitiva
  [`config.fn_applica_imposta_override`](/dbzero/config/funzioni/fn_applica_imposta_override): il verbo chiede un
  SUPER_ADMIN, e il comando gira senza (brief-db-porte-aperte-dalla-sola-guc, giro 10-quater).
* 2026-12-17 — `dev.portale1` passa su un privato e `dev.multiveste` sulla sua persona; le vesti di prova fuori elenco
  si spengono (`20261217-30`, brief-db-secondo-fattore-vesti-aziendali).

---

{% include-markdown "signature-core.md" %}
