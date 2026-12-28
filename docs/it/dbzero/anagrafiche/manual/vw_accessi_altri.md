## 📘 Documentazione Concettuale – Vista `anagrafiche.vw_accessi_altri`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — le vesti di ogni credenziale
> * [config.credenziali](/dbzero/config/tabelle/credenziali) — il blocco dell'amministratore
> * [anagrafiche.clienti](/dbzero/anagrafiche/tabelle/clienti) — i clienti collegati a una veste, sotto la visibilità per riga
>
> Approfondimento viste:
>
> * [anagrafiche.vw_accessi_sistema](/dbzero/anagrafiche/views/vw_accessi_sistema) — il tab gemello, le credenziali di sistema
> * [dbops.vw_credenziali_da_sanare](/dbzero/dbops/views/vw_credenziali_da_sanare) — il presidio che legge di qui le credenziali senza veste
>
> Approfondimento funzioni:
>
> * [script.fn_categorie_accesso](/dbzero/script/funzioni/fn_categorie_accesso) — le categorie che decidono il tab
> * [script.fn_stato_veste](/dbzero/script/funzioni/fn_stato_veste) — lo stato di ogni veste
> * [script.fn_credenziale_ha_vesti](/dbzero/script/funzioni/fn_credenziale_ha_vesti) — se la credenziale ha almeno una veste
> * [script.fn_credenziali](/dbzero/script/funzioni/fn_credenziali) — tutte le credenziali, da cui la vista parte
>
> Guide:
>
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — la credenziale e le sue vesti
> * [Architettura multi-face auth](/guide/architettura-multi-face-auth) — le vesti e le categorie di accesso

---

### 🎯 Scopo Principale

`anagrafiche.vw_accessi_altri` alimenta il tab «Altri accessi» dell'area Accessi: una riga per credenziale di
categoria `ALTRO`, cioè le persone senza veste operatore (clienti e fornitori del portale, clienti dello shop) e le
credenziali senza nessuna veste.

---

### La categoria decide il tab

La vista non ha un criterio suo: toglie le credenziali che `script.fn_categorie_accesso` mette in `SISTEMA` o in
`OPERATORE`, e tiene le altre. Ogni
credenziale ha una sola categoria (`SISTEMA` prima, poi `OPERATORE`, altrimenti `ALTRO`), quindi i tre tab dell'area
Accessi si dividono le credenziali senza sovrapporsi e senza lasciarne fuori nessuna. Una credenziale senza vesti
cade in `ALTRO`: è qui che si vede, e qui la legge il presidio delle credenziali da sanare.

La lista configurabile di questo tab è `anagrafiche.accessi_altri`, un codice di `ui.lista_definizione`. È globale,
senza perimetro per azienda: una credenziale non appartiene a un'azienda.

---

### Le colonne che vanno capite

| Colonna | Significato |
| --- | --- |
| `nome_visualizzato` | nome e cognome della credenziale; se mancano, lo username. Non il soggetto della veste: per il cliente di un'azienda sarebbe l'azienda |
| `vesti` | una voce per veste, anche spenta, col suo stato, le sue date e il soggetto collegato |
| `vesti → cliente_ids` | un **elenco**: sullo stesso ruolo ci possono essere più clienti (uno per istanza utility), e sceglierne uno vorrebbe dire scegliere per id |
| `vesti → fornitore_ids` | un **elenco**: sullo stesso ruolo c'è un fornitore per ogni azienda che compra da quel soggetto |
| `vesti → utilizzabile` | se la veste apre la porta oggi, da `script.fn_veste_utilizzabile`: accesa, dentro le sue date, col soggetto attivo. Lo `stato` dice a che punto è la veste, `utilizzabile` se lascia entrare: una veste `ATTIVO` con `utilizzabile` falso è accesa ma scaduta, o non ancora valida |
| `vesti_elenco`, `soggetti_elenco` | i tipi di veste e i soggetti in un testo: le colonne su cui la lista filtra e cerca |
| `nessun_accesso` | la credenziale non ha nessuna veste, nemmeno spenta |
| `stato_accesso` | un **riassunto per il filtro**: il migliore stato fra le vesti (`ATTIVO`, poi `PENDING`, poi `NON_SPEDITO`, poi `DISATTIVO`, poi `REVOCATA`), `NESSUNO` senza vesti. `REVOCATA` vuol dire che tutte le vesti sono revocate: una sola veste spenta senza segno fa `DISATTIVO`. Lo stato vero sta su ogni veste |
| `secondo_fattore_stato` | solo lo stato del secondo fattore: il segreto non esce |
| `bloccata`, `bloccata_dal`, `motivo_blocco` | il blocco dell'amministratore sulla credenziale |

---

### La visibilità per riga di clienti e fornitori

La vista è `security_invoker`: legge le tabelle coi permessi di chi la interroga, e attraversa
`anagrafiche.clienti` e `anagrafiche.fornitori`, che hanno la visibilità per riga. Le righe della vista non cambiano, ma
gli elenchi `cliente_ids` e `fornitore_ids` sì: un operatore vede solo quelli delle aziende del suo perimetro, e una
lettura senza contesto li vede vuoti. Un elenco vuoto non vuol dire «nessuno».

---

### Quanto costa leggerla

`vesti` e `secondo_fattore_obbligatorio` sono le due colonne più care, e servono soprattutto a essere mostrate. Nella
vista sono sottoquery nella lista delle colonne: una lista a pagine le calcola per le sole righe della pagina. Se però
la lista **filtra o ordina** su una di loro, PostgreSQL la calcola per tutte le righe della lista: mai per le credenziali
che ne restano fuori (operatori, utenti tecnici, e per l'operatore di un'azienda le vesti delle altre).

Per questo la vista calcola prima la lista, cioè la categoria e la visibilità, recintata, e le colonne sopra. Il
prezzo: un filtro su qualunque colonna si applica alla lista già calcolata, quindi **leggere una credenziale sola costa
la lista intera**. Chi deve leggere una credenziale sola, e spesso, parte dalle sue fonti, non da qui.

Per filtrare sul tipo di veste c'è `vesti_elenco`, che costa poco:
`'CLIENTE' = ANY (string_to_array(vesti_elenco, ', '))` dà le stesse righe di una ricerca dentro `vesti`.

⚠️ Le vesti sono lette in due punti della vista, uno per `vesti` e uno per i riassunti (`vesti_elenco`,
`soggetti_elenco`, `stato_accesso`). Chi cambia quali vesti contano li cambia insieme: un test confronta i due su ogni
riga.

---

### ⚠️ Che cosa oggi non copre

* **Il riassunto non guarda le date.** `stato_accesso` riassume gli stati delle vesti, che non guardano le date: una
  credenziale con la sola veste accesa ma scaduta risulta `ATTIVO`. Se la veste apre la porta lo dice `utilizzabile`,
  sulla voce di ogni veste, e se la credenziale può entrare lo dice `is_active`.

---

### Test

* `db/pgtap/anagrafiche/test-area-accessi-v1.sql` — ogni credenziale sta in un tab solo, e i tre tab insieme le
  contano tutte; la credenziale senza vesti c'è, con `nessun_accesso`, stato `NESSUNO` e vesti vuote; la voce di una
  veste porta il suo stato e il riassunto, coi `cliente_ids` come elenco; operatori e utenti tecnici non ci sono; la
  vista è `security_invoker`.
* `db/pgtap/anagrafiche/test-veste-accensione-invito-fixture-v1.sql` — `REVOCATA` quando tutte le vesti sono
  revocate, `DISATTIVO` con una revocata e una spenta; ogni stato di `script.fn_stato_veste` è nominato
  nell'aggregato.
* `db/pgtap/anagrafiche/test-accessi-altri-veste-utilizzabile-v1.sql` — `utilizzabile` accanto allo stato: accesa e
  nelle date, scaduta, non ancora valida, spenta; il riassunto della veste scaduta resta `ATTIVO`.

* `db/pgtap/anagrafiche/test-accessi-altri-costo-sulla-pagina-v1.sql` — le vesti di una credenziale con due aziende e
  un fornitore, i `cliente_ids` di ogni azienda, l'obbligo del secondo fattore; `vesti` e i riassunti d'accordo su ogni
  riga; le due colonne care calcolate per le sole righe della pagina; il filtro sull'obbligo calcolato per le righe
  della lista, da SUPER_ADMIN e dall'operatore di un'azienda.
* `db/pgtap/rls/test-rls-vesti-scope-emittente-v1.sql` — l'operatore di un'azienda vede solo le credenziali con una
  veste sulla sua.

* `db/pgtap/anagrafiche/test-fornitore-per-azienda-v1.sql` — `fornitore_ids`: tutti per il SUPER_ADMIN, i soli della sua
  azienda per l'operatore.

Nessun test prova gli elenchi dei clienti letti da un operatore col suo perimetro.

---

### Note di migrazione

* 2026-10-02 — nasce con l'area Accessi, insieme al tab «Di sistema».
* 2026-10-06 — «nessuna veste» si legge da `script.fn_credenziale_ha_vesti`, la stessa regola che rifiuta
  l'eliminazione di una credenziale che ha vesti.
* 2026-12-11 — `vesti` e l'obbligo del secondo fattore si calcolano per le righe mostrate; la categoria si legge per
  insieme.
* 2026-12-18 — la lista si calcola prima delle colonne care: il filtro sull'obbligo non gira più sulle credenziali che
  la lista non mostra (`20261217-33`).
* 2026-12-27 — `fornitore_ids`, un elenco, al posto di `fornitore_id`: il fornitore ha una riga per azienda.

---

{% include-markdown "signature-core.md" %}
