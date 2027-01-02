## 📘 Documentazione Concettuale – Funzione `vendite.fn_accredita_riga_reso`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.resi_righe_accrediti](/dbzero/vendite/tabelle/resi_righe_accrediti) — l'accredito registrato
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — dove nasce la rettifica
> * [vendite.commesse_attivita_log](/dbzero/vendite/tabelle/commesse_attivita_log) — la traccia dell'evento
> * [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe) — la riga che si rettifica, e da cui si copia il prezzo
>
> Approfondimento viste:
>
> * [vendite.vw_resi_da_accreditare](/dbzero/vendite/views/vw_resi_da_accreditare) — la coda che questo verbo lavora
> * [vendite.vw_partite_merce](/dbzero/vendite/views/vw_partite_merce) — il conto che l'accredito pareggia
>
> Approfondimento funzioni:
>
> * [vendite.fn_resi_da_accreditare](/dbzero/vendite/funzioni/fn_resi_da_accreditare) — quanto si deve accreditare
> * [vendite.fn_annulla_accredito_riga_reso](/dbzero/vendite/funzioni/fn_annulla_accredito_riga_reso) — il verbo opposto
> * [vendite.fn_upsert_commessa_attivita](/dbzero/vendite/funzioni/fn_upsert_commessa_attivita) — la scrittura in commessa, comune
> * [vendite.trgfn_resi_accrediti_guard](/dbzero/vendite/funzioni/trgfn_resi_accrediti_guard) — il tetto della riga di fattura
> * [vendite.fn_aggiungi_onere_commessa](/dbzero/vendite/funzioni/fn_aggiungi_onere_commessa) — la porta degli oneri, costruita allo stesso modo
> * [vendite.trgfn_attivita_fattore_alla_data](/dbzero/vendite/funzioni/trgfn_attivita_fattore_alla_data) — il fattore di conversione, se mancasse
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — la nota di credito
> * [Gestione DDT](/guide/gestione-ddt) — il reso e l'accredito
> * [Il risolutore dell'IVA di riga](/guide/iva-risolutore-di-riga) — la riga spezzata dal plafond

---

### 🎯 Scopo Principale

Accredita una riga di reso: scrive in commessa una rettifica a quantità negativa, legata alla riga di fattura che corregge, e registra l'accredito.

La nota di credito non nasce qui. La rettifica entra nel giro di fatturazione come ogni altra attività, e il documento lo produce lui: non c'è una seconda strada. Quando la rettifica arriva fra le righe da fatturare, il conto della merce torna in pari da sé.

Restituisce una riga per rettifica creata: sempre almeno una, di più su un kit o quando si toccano più righe di fattura.

---

### ⭐ L'accredito è sempre pieno

La quantità non si chiede: è l'accredito dovuto che la coda dichiara per quella riga. Fuori dalla coda quel numero non esiste, quindi una riga che non è in coda non si accredita.

Un accredito parziale lascerebbe un residuo che **nessuno può chiudere**: non una rinuncia, che riguarda la riconsegna e non muove numeri, e non un onere, che non entra nel conto della merce. Sarebbe una riga in coda per sempre.

Il caso commerciale dietro il parziale è vero, ma è un **addebito**: si accredita tutto e si aggiunge un onere con la sua causale. La cifra netta è la stessa, e i due fatti hanno un nome ciascuno.

Per questo, se le righe di fattura non bastano a coprire il dovuto, la funzione si ferma (`E_ACCREDITO_QUOTA_NON_COPERTA`): meglio non farlo che farlo a metà.

---

### Una riga per volta

Più righe insieme le manda il backend, ognuna per conto suo. È giusto che una possa fallire senza fermare le altre: il verbo non è l'atto fiscale. Un esito a metà non lascia mezzo documento, lascia una riga in coda che si riprova. Con un tutto o niente, una riga già accreditata
da un collega bloccherebbe tutte le altre.

---

### ⛔ La rettifica sta sempre sulla bolla

La chiave della rettifica è quella della **riga di bolla** resa, con un progressivo proprio, anche quando a fatturare è stato l'ordine.

Un esempio. Un ordine fatturato per 10 pezzi e spedito con due bolle, da 6 e da 4. Tornano 4 pezzi dalla prima. Se la rettifica abbassasse il fatturato dell'ordine a 6, la divisione fra le bolle darebbe 6 alla prima e 0 alla seconda: l'accredito finirebbe sulla bolla **sbagliata**. Il totale
tornerebbe, e nessun controllo sul totale se ne accorgerebbe.

Una riga di reso ha sempre la sua riga di bolla, perché la merce non torna se non è uscita. Se mai mancasse la funzione solleva un errore (`E_ACCREDITO_SENZA_SPEDIZIONE`), e non ripiega su un'altra bolla: un ripiego silenzioso farebbe proprio lo sbaglio qui sopra.

---

### ⛔ Il prezzo si copia dalla fattura

Mai ricalcolato, mai riletto dal listino, mai una media: una nota di credito non può differire da ciò che è stato fatturato. Ogni riga della nota ha la sua riga di fattura gemella: stesso articolo, stesso prezzo, stessa IVA, stesso sconto, quantità non superiore.

**Sconto e IVA** non passano dalla commessa, che non ha una colonna per lo sconto. Li legge il generatore delle righe dalla riga rettificata, quando scrive il documento.

Un'attività della partita mai finita in fattura non ha un prezzo da cui accreditare (`E_ACCREDITO_ATTIVITA_NON_FATTURATA`).

---

### Quale riga di fattura si tocca per prima

Se la merce è stata fatturata in più volte, si consuma **dall'ultima fatturata** andando indietro. Non è un modo di valorizzare, perché il prezzo è sempre quello della sua riga: è solo un ordine. Una divisione in proporzione inventerebbe un prezzo medio che in fattura non esiste.

Il già accreditato si conta **per attività**, non per riga di fattura. Il generatore fonde in una riga sola le attività uguali di più bolle, e l'accredito della prima non deve consumare i pezzi della seconda.

---

### La riga che il plafond ha coperto in parte

Una riga coperta in parte da una dichiarazione d'intento sta in fattura su **due** righe, con due IVA. Il reso si divide fra loro in **proporzione** alle quantità, con una rettifica per parte. Su 10 pezzi, 4 col titolo e 6 all'ordinaria, un reso di 5 ne toglie 2 e 3.

* Su più resi la proporzione si tiene sul totale reso fin lì: quando tornano tutti i pezzi, ogni parte si chiude esatta.
* **Il prezzo.** Il plafond può correggere di poco il prezzo di una parte, e quello concordato resta annotato. La parte resa per intero usa il prezzo che porta, così rende il suo importo. Resa a pezzi, usa il concordato.
* Su un kit ogni parte è un kit intero. ⚠️ La quota si arrotonda in modo che la quantità di ogni componente resti esatta: altrimenti il conto della merce direbbe la partita non misurabile.

---

### Il kit

La quantità si conta in **kit**, non in componenti: tre componenti fatturati valgono un kit. Da un kit accreditato nascono tante rettifiche quanti sono i componenti, ciascuna specchio della sua riga di fattura.

Servono due cose su ogni componente: quanti ne entrano in un kit (`E_ACCREDITO_KIT_NON_MISURABILE` se manca) e di quale kit è parte (`E_ACCREDITO_KIT_SENZA_PADRE`).

⭐ Il secondo si controlla **qui** perché scoprirlo dopo è la cosa peggiore: il verbo riuscirebbe, la riga uscirebbe dalla coda, e il generatore rifiuterebbe la rettifica. La coda direbbe «fatto» senza nessuna nota di credito.

La rettifica **eredita** tutte le annotazioni della riga che corregge, invece di copiarne alcune scelte: così porta con sé anche quelle che si aggiungeranno. Riscrive solo ciò che sarebbe falso, cioè quanti kit rende, col segno meno. Ereditato, direbbe «+10 kit» per un reso di 3.

---

### ⚠️ La rettifica non dichiara un documento d'origine

Nasce **contro una commessa**, non da un documento, e non porta il reso come provenienza: il legame sta nella chiave e nell'accredito registrato. Ne segue che il suo gruppo di fatturazione è quello della commessa, e non quello della bolla resa. È corretto: il gruppo è l'unità dell'emissione.

⛔ Scriverci la bolla non darebbe nessun errore, e porterebbe la rettifica nel gruppo della merce.

Che non finisca in una fattura ordinaria lo garantisce un'altra cosa: nasce con la natura della nota di credito, che fa parte della chiave del documento.

---

### Perché un secondo clic non accredita due volte

L'accredito si registra **nel momento del verbo**, prima che la nota di credito esista, e la coda lo toglie subito. Chi clicca due volte di fila su una riga accreditata per intero trova «già eseguito» e non un secondo accredito. Non c'è un segnale da mantenere.

Sotto c'è un vincolo: la stessa riga di reso non si accredita due volte contro la stessa riga di fattura.

---

### I due tetti

| Tetto | Chi lo tiene | Forma |
| --- | --- | --- |
| la **merce**: i pezzi accreditati sono quelli dovuti | questa funzione | uguaglianza |
| il **documento**: non più di quanto la riga ha fatturato | il controllo della tabella degli accrediti | massimo |

La merce si misura in kit e il documento in righe: un controllo riga per riga leggerebbe «3» dove la merce dice «1», e rifiuterebbe il secondo componente di un accredito giusto. Solo questa funzione conosce l'unità della merce, e sa quando l'operazione è finita.

---

### Il progressivo e il lucchetto

Il progressivo della rettifica è il più alto già usato, più uno. Contare le righe sarebbe un'altra cosa: i buchi sono ammessi e non significano niente.

Il lucchetto è sulla **riga di bolla**, perché è lì che gira il progressivo, e una riga di bolla può stare in due commesse. Ha uno spazio di nomi suo, e si prende dopo i controlli: una chiamata sbagliata non deve far aspettare gli altri.

L'accredito è una creazione, mai un aggiornamento. La scrittura comune in commessa saprebbe fare tutti e due: se aggiornasse, qui è un errore (`E_ACCREDITO_SEGMENT_DUPLICATO`).

---

### ⚠️ Chi aggiunge una lettura delle attività di commessa

Deve entrare dall'uguaglianza sulla **base della chiave** (`segment_base`) e tenere il confronto sul testo come filtro in più. Sotto la policy il solo confronto sul testo non arriva all'indice: la tabella si leggerebbe intera a ogni accredito. I risultati resterebbero giusti, e se ne accorgerebbe
solo il tempo. Un test ne controlla la forma.

Allo stesso modo la coda si chiede per **quella** bolla, non per tutte. Se la riga non si vede, la bolla è vuota e la coda risponde zero righe. Un elenco mancante, invece, vorrebbe dire «tutta la coda».

---

### Il permesso lo controlla il backend

La funzione non ha un controllo suo, per scelta: resta usabile da un processo autorizzato. Nel database chiunque possa collegarsi la può eseguire, e sotto vale solo il perimetro delle tabelle. (RE-3)

---

### ⚠️ Che cosa oggi non copre

* **Il dovuto si legge prima del lucchetto**, e dopo non si rilegge. Due chiamate contemporanee sulla stessa riga partono dallo stesso numero. Ciò che ferma il doppione è il vincolo, che guarda la stessa riga di fattura; se la merce è stata fatturata su righe diverse non lo vede. (RE-2)
* **Quando il dovuto è meno di ciò che è stato reso, prima dell'emissione la coda offre ancora una quota già impegnata**, alla stessa riga o a un altro reso della stessa bolla. Qui si controlla che ci sia un dovuto, non che la riga non abbia già un accredito. Lo racconta la pagina della coda.
* **La riga resa può non essere della bolla citata dal reso.** Nessun controllo lo impone. Si rettifica la fattura della bolla **della riga**, mentre il cliente del reso è quello della bolla citata. (RE-1)

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — riga di reso mancante o non valida.
* `E_ACCREDITO_NON_IN_CODA` — per la riga non c'è nessun accredito dovuto.
* `E_ACCREDITO_GIA_ESEGUITO` — come sopra, ma perché è già stata accreditata.
* `E_ACCREDITO_ATTIVITA_NON_FATTURATA` — un'attività della partita non è mai finita in fattura.
* `E_ACCREDITO_KIT_NON_MISURABILE`, `E_ACCREDITO_KIT_SENZA_PADRE` — il kit non dice quanti componenti entrano, o di quale kit sono.
* `E_ACCREDITO_QUOTA_NON_COPERTA` — le righe di fattura non coprono tutto il dovuto.
* `E_ACCREDITO_SENZA_SPEDIZIONE`, `E_ACCREDITO_SEGMENT_DUPLICATO` — non devono mai scattare: se succede è una regressione.
* `E_CONFIG_MANCANTE` — manca la natura della nota di credito.

Dalla tabella degli accrediti: `E_RESO_ACCREDITO_SUPERA_RIGA_FATTURA`.

---

### Test

* `db/pgtap/vendite/test-fn-accredita-riga-reso-v1.sql` — la rettifica, il prezzo copiato, la riga che esce dalla coda, i due clic, la partita che pareggia, la merce fatturata dall'ordine, la forma delle letture.
* `db/pgtap/vendite/test-accredita-riga-spezzata-plafond-v1.sql` — le due parti, i resi in più volte, il prezzo, il kit, due bolle in una riga di fattura.
* `db/pgtap/vendite/test-accredito-kit-meta-v1.sql` — una rettifica per componente, le annotazioni ereditate, il kit senza padre rifiutato.
* `db/pgtap/vendite/test-fn-resi-da-accreditare-chiusura-v1.sql` — il verbo sulla coda del documento.

---

### Note di migrazione

* 2026-08-18 — nasce: la coda degli accrediti esisteva, ma nessun verbo la lavorava.
* 2026-09-21 — la coda si legge per la sola bolla della riga resa.
* 2026-10-03 — la rettifica di un kit dice quanti kit rende (brief-db-bom-flag-quantita-e-kit-in-fattura).
* 2026-10-18 — le letture in commessa entrano dalla base della chiave (brief-db-plancache-funzioni-con-query-incorporate).
* 2026-11-10 — il fattore di conversione si copia com'è; prima un fattore mancante diventava 1 (brief-db-revisione-catalogo).

---

{% include-markdown "signature-core.md" %}
