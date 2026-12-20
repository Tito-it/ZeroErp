## 📘 Documentazione Concettuale – Trigger function `script.trgfn_default_emittente_fiscale`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ordini](/dbzero/vendite/tabelle/ordini), [vendite.preventivi](/dbzero/vendite/tabelle/preventivi), [vendite.contratti](/dbzero/vendite/tabelle/contratti), [vendite.offerte_commerciali](/dbzero/vendite/tabelle/offerte_commerciali) — i documenti di vendita che la montano
> * [vendite.ddt](/dbzero/vendite/tabelle/ddt) — la bolla, l'unica col montaggio che salta le righe nate da un documento
> * [magazzino.magazzini](/dbzero/magazzino/tabelle/magazzini), [magazzino.assets](/dbzero/magazzino/tabelle/assets), [magazzino.lotti](/dbzero/magazzino/tabelle/lotti) — le ancore del perimetro di magazzino
> * [pratiche.pratiche](/dbzero/pratiche/tabelle/pratiche), [documenti.template_documenti](/dbzero/documenti/tabelle/template_documenti), [documenti.template_asset](/dbzero/documenti/tabelle/template_asset), [anagrafiche.soggetti_titoli_iva](/dbzero/anagrafiche/tabelle/soggetti_titoli_iva) — le altre tabelle ancorate all'emittente
>
> Approfondimento funzioni:
>
> * [script.fn_resolve_emittente_for_user](/dbzero/script/funzioni/fn_resolve_emittente_for_user) — chi risponde «l'emittente di lavoro di questo operatore»
> * [script.trgfn_guard_emittente_scope](/dbzero/script/funzioni/trgfn_guard_emittente_scope) — il guard che scatta dopo: il default riempie, lo scope giudica
> * [vendite.trgfn_ddt_normalize](/dbzero/vendite/funzioni/trgfn_ddt_normalize) — il normalize della bolla, che eredita l'emittente dall'ordine
> * [vendite.trgfn_commesse_default_emittente](/dbzero/vendite/funzioni/trgfn_commesse_default_emittente) — il default della commessa, che deriva dal billing account e non dalla sessione: non è una copia

---

### 🎯 Scopo Principale

Riempie l'emittente fiscale di una riga che arriva senza, con l'emittente di lavoro di chi la scrive; se non c'è nessuno da
cui dedurlo, la riga non entra.

È una regola sola, scritta una volta e montata su tutte le tabelle ancorate all'emittente che la vogliono. Il trigger è
`BEFORE INSERT` per riga, e legge sempre la colonna `emittente_fiscale_id`: è il nome su cui poggia il perimetro RLS, e tutte
le tabelle montate la chiamano così.

---

### Le cinque risposte, in ordine

1. **Valore esplicito** → non si tocca mai: una scelta dichiarata non si sovrascrive.
2. **Riga nata da un documento**, con il montaggio che lo chiede → non si tocca: l'emittente è quello del documento padre e lo
   mette il normalize a valle (vedi «La regola della sorgente»).
3. **Nessun utente di sessione** → nessuno da cui dedurre: secondo il montaggio, la riga esce vuota oppure il trigger solleva
   `E_EMITTENTE_NON_RISOLTO`.
4. **L'operatore non ha un emittente di lavoro** (un amministratore globale senza assegnazione, in modalità «tutti gli
   emittenti») → come sopra.
5. Altrimenti la colonna prende l'emittente di lavoro: l'attivo di sessione se è nel perimetro, altrimenti quello assegnato in
   `config.user_emittenti_fiscali`.

---

### Il montaggio dice che cosa fare quando non si ricava niente

Il primo argomento del montaggio è obbligatorio e vale `SOLLEVA` (si solleva `E_EMITTENTE_NON_RISOLTO`) oppure `LASCIA_NULL`
(la riga esce vuota e decide chi viene dopo: un normalize, o il vincolo di colonna obbligatoria). Il secondo, facoltativo, vale
`SALTA_CON_SORGENTE`: se la riga porta il tipo del documento d'origine e una delle sue chiavi (l'id o l'uid), il default non
scatta. Le colonne della sorgente si leggono dalla riga in sola lettura: possono mancare sulla tabella, e una colonna che manca
vale vuota.

Un montaggio sbagliato (modo sconosciuto, terzo argomento, un'operazione diversa dall'inserimento) solleva
`E_TRIGGER_ARGOMENTI_INVALIDI` al primo inserimento: è un difetto di chi installa, e deve morire subito, non tacere.

---

### Dove è montata, e come

| Tabelle | Montaggio |
| --- | --- |
| `vendite.ordini`, `preventivi`, `contratti`, `offerte_commerciali` | `SOLLEVA` |
| `vendite.ddt` | `LASCIA_NULL` con `SALTA_CON_SORGENTE` |
| `magazzino.magazzini`, `assets`, `lotti` | `SOLLEVA` |
| `pratiche.pratiche`, `documenti.template_documenti`, `documenti.template_asset`, `anagrafiche.soggetti_titoli_iva` | `SOLLEVA` |

**Non** è montata, per scelta, su: `vendite.resi` (eredita dal DDT sorgente o dal billing account nel normalize),
`documenti.documenti_generati` (il backend lo deriva dal documento sorgente), `vendite.commesse` (altra colonna, dal billing
account), `config.user_emittente_attivo` e `config.user_emittenti_fiscali` (sono la mappa stessa). Il test asserisce l'elenco
esatto delle tabelle montate e di quelle escluse: una tabella montata in più «per imitazione» fa rosso.

Il nome del trigger è sempre `trg_<tabella>_a10_default_emittente_ins`.

---

### L'ordine è il nome

I trigger `BEFORE` per riga scattano in ordine alfabetico, e `default_` viene prima di `guard_` e di `normalize`: il default
riempie, poi `script.trgfn_guard_emittente_scope` giudica se chi scrive ha quell'emittente nel perimetro, poi il guard del
billing account verifica la coerenza col cliente. Se un trigger venisse rinominato l'ordine cambierebbe in silenzio: il test lo
asserisce per ogni tabella montata.

---

### La regola della sorgente

Il normalize della bolla eredita l'emittente dall'ordine sorgente solo se la riga non ne ha già uno: **vince ciò che c'è già**.
Se il default di sessione riempisse la colonna prima, un super admin con l'emittente B attivo che evade un ordine dell'emittente A
produrrebbe una bolla di B, e `script.trgfn_doc_guard_emittente_ba` la rifiuterebbe. L'argomento `SALTA_CON_SORGENTE` dice: un
documento che nasce da un altro documento eredita l'emittente di quello, non della sessione.

⚠️ Il normalize della bolla eredita dall'**ordine**. Una bolla che nasce da un'altra provenienza (la bolla di riconsegna, che
nasce dal reso) non trova lì il suo emittente: lo porta già chi la scrive (il verbo della riconsegna lo copia dalla bolla
d'origine), e altrimenti lo prende dal billing account, nel ripiego del normalize.

---

### Codici errore

* `E_EMITTENTE_NON_RISOLTO` — classe `DATO_ERRATO`, campo `emittente_fiscale_id`: chi può rimediare è una persona, che sceglie
  l'emittente in alto o lo dichiara nella riga. Il messaggio non ha segnaposto: perché non si è risolto (nessun utente di
  sessione, operatore senza assegnazione) sta nel contesto del log, non a video. È un codice solo per tutte le tabelle montate,
  come `E_SCOPE_EMITTENTE`. Da non confondere con `E_FATTURA_EMITTENTE_NON_RISOLTO` e `E_SORG_EMITTENTE_NON_RISOLTO`, tecnici:
  là è un documento già esistente a non avere l'emittente.
* `E_TRIGGER_ARGOMENTI_INVALIDI` — classe `TECNICO`: il montaggio è sbagliato.

---

### Test

* `db/pgtap/script/test-trgfn-default-emittente-fiscale-v1.sql` — la forma (le copie ritirate assenti, l'elenco esatto delle
  tabelle montate e di quelle escluse, l'ordine alfabetico, i due argomenti della bolla) e il comportamento con una fixture
  costruita: il default dall'operatore, il valore esplicito non sovrascritto, l'attivo di sessione, la sorgente che vince sulla
  sessione, l'amministratore globale senza emittente, nessun utente di sessione, `LASCIA_NULL`, il montaggio sbagliato, e la
  revisione del preventivo che si porta dietro l'emittente.

---

### Note di migrazione

* 2026-09-15 — prende il posto di quattro trigger di `vendite`, uno per ordini, preventivi e contratti (tre copie esatte) e
  uno per la bolla (la variante che non solleva e salta le righe nate da un documento). Le loro pagine sono cancellate. Con
  loro escono tre codici di dominio, uno per documento, ritirati con una data di fine e non cancellati, perché il diario degli
  errori deve restare leggibile. Nello stesso giro la regola si estende alle tabelle ancorate all'emittente che non l'avevano,
  fra cui `magazzino.magazzini`, dove un inserimento senza emittente dal pannello di amministrazione moriva sul vincolo di
  colonna obbligatoria. Censendo chi si appoggiava al default senza dirlo è uscito che la revisione del preventivo non copiava
  l'emittente sulla revisione nuova: corretto allora.
* 2026-11-06 — `SALTA_CON_SORGENTE` riconosce la provenienza dal tipo e da una delle due chiavi del modello (l'id o l'uid), non
  più dal solo uid.
* 2026-11-22 — montata anche su `magazzino.lotti`.

---

{% include-markdown "signature-core.md" %}
