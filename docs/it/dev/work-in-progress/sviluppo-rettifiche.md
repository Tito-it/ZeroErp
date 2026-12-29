# Rettifiche di prezzo — correggere il prezzo di una fattura già inviata

## ⏭️ Chi riparte — aggiornato al 2026-12-29

**Riparte: Tid, col via alla Parte 1 e le domande del §5.** Aperto, non iniziato: niente è costruito.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ Tid | Niente correzioni automatiche per ora; servono sia i due documenti sia il documento unico (2026-12-29) | §2 | — |
| 2 | Tid, col commercialista | Quando si usa l'una e quando l'altra forma, e la validità fiscale di tutte e due | §5, 1 e 2 | — |
| 3 | Tid | Le altre domande del §5, e il via | §5 | 2 |
| 4 | sessione DB, poi team BE/FE | Parte 1: la correzione manuale di una riga di fattura | §4.1 | 3 |
| 5 | sessione DB, poi team BE/FE | Parte 2: l'elenco delle righe fatturate a un prezzo superato | §4.2 | 4 |
| 6 | da definire | Parte 3: la procedura che ricalcola e rettifica da sola. **Futuro** | §4.3 | una decisione nuova di Tid |

**Decisioni aperte di Tid:** le domande del §5.
**Da committare**: questa riscrittura, la riga in `PROJECT_CONTEXT.md`, i rimandi in `api_listini.md` e in
`fatturazione-modello-utilities-gas-ee-idrico.md`, la guida `fatturazione` e tre pagine `manual/` di `vendite`.

> **Riscritto il 2026-12-29** (sessione DB, su richiesta di Tid). La stesura di aprile proponeva un modello suo, con le
> tabelle `vendite.rettifiche`, e un avvio automatico: il §6 dice perché non regge. Il testo vecchio è in `git log`.
>
> **Brief vicini verificati:**
> [brief-design-note-credito-resi](../work-done/2026/brief-design-note-credito-resi.md), l'accredito della merce resa: il
> modello da riusare. [brief-db-be-correzione-fattura-numerata](../work-done/2026/brief-db-be-correzione-fattura-numerata.md):
> la fattura **non** inviata. [brief-db-rettifiche-e-componenti](../work-done/2026/brief-db-rettifiche-e-componenti.md), il
> verbale di febbraio. Il [registro dei residui](registro-residui-aperti.md) ha due voci sullo stesso bordo: la nota di
> credito «dal segno» ad aliquota ordinaria e la rettifica di uno sconto che non muove il plafond.
>
> **Guide verificate:** [fatturazione](../../guide/fatturazione.md), [gestione-listini](../../guide/gestione-listini.md),
> [gestione-contratti](../../guide/gestione-contratti.md): coerenti con lo stato di oggi. La prima dichiara, dal 2026-12-29,
> che il solo prezzo sbagliato non ha una strada: la Parte 1 toglie quell'avviso.

---

## 1. Il problema

Una fattura è partita con un prezzo sbagliato. Il cliente non rende niente: va restituita, o chiesta, la sola differenza.

| Il prezzo è sbagliato e… | Che cosa si fa oggi |
| --- | --- |
| nessun documento l'ha ancora usato | la rettifica della riga di listino, col motivo (`vendite.fn_rettifica_riga_listino`) |
| la riga è in commessa, non fatturata | il riallineamento al listino, o la variazione eccezionale col motivo |
| la fattura è numerata e non inviata | la correzione guidata, che tiene numero e data, se il cliente non ha una fattura successiva; oppure il recupero del numero |
| la fattura è inviata, il prezzo era **troppo alto** | ⛔ **niente**: una nota di credito nasce solo da un reso di merce o dallo storno di un canone |
| la fattura è inviata, il prezzo era **troppo basso** | un onere in commessa, ma senza legame con la riga sbagliata |

⚠️ **Il prezzo può diventare sbagliato dopo.** Una versione di listino si può attivare con decorrenza passata: le fatture già
uscite in quel periodo tengono il prezzo di prima, e nessuno lo segnala.

## 2. Le decisioni di Tid — 2026-12-29

| # | Decisione |
| --- | --- |
| D-1 | **Per ora nessuna correzione automatica.** Una versione retroattiva non corregge da sola le fatture emesse: decide l'operatore |
| D-2 | **In futuro ci saranno casi automatici**: il calcolo di una fattura farà da sé le rettifiche, con una procedura apposita che ricalcola. Si progetta allora (§4.3) |
| D-3 | **Servono tutte e due le forme.** Due documenti: il primo restituisce tutto, il secondo riaddebita il giusto. Oppure un documento unico, con la sola differenza. Dipende dal caso |

D-1 conferma la regola dei contratti: ciò che è già addebitato non cambia, qualunque cosa faccia il listino
([gestione-contratti](../../guide/gestione-contratti.md) §11.2). D-2 la rivedrà nei casi che si decideranno.

## 3. Il modello proposto

### 3.1 Due righe sole, per tutte e due le forme

Esempio: 100 € fatturati al posto di 80 €.

| Riga in commessa | Importo | Che cos'è |
| --- | --- | --- |
| **storno** | −100 | una riga `RETTIFICA`, che cita la riga di fattura e ne copia prezzo, sconto e IVA |
| **riaddebito** | +80 | la stessa quantità al prezzo giusto, legata allo storno |

| Forma | Che cosa riceve il cliente |
| --- | --- |
| **Due documenti** | una nota di credito di 100 € e una fattura di 80 € |
| **Documento unico** | una nota di credito di 20 €, con dentro le due righe |

Cambia **solo come le righe si raggruppano in documenti**: il calcolo, il legame con la fattura e la traccia restano uguali.
Così non nasce un secondo modello di correzione, e lo storno rispetta la regola di oggi: una rettifica copia il prezzo
fatturato, non lo ricalcola.

⚠️ **È una proposta, da verificare sul motore.** Oggi le righe `RETTIFICA` fanno gruppo a sé e non si compensano mai con altre
([fatturazione](../../guide/fatturazione.md), «La natura la dà il segno del documento»). Il documento unico chiede
un'eccezione a quella regola, solo per la coppia storno e riaddebito. L'alternativa è una riga unica di −20 €, che però non
copia più la riga fatturata e vuole un tipo di rettifica nuovo.

### 3.2 Ciò che si riusa

- il legame di riga `fattura_riga_rettificata_id` e l'indice fra documenti `vendite.fatture_rettifiche`;
- la strada di sempre: commessa, attività fatturabile, lotto, numerazione;
- il criterio dell'accredito dei resi: l'operazione scrive in commessa e il documento nasce dopo. Finché non è entrata in un
  lotto si annulla, col motivo.

## 4. Che cosa si costruisce

### 4.1 Parte 1 — La correzione manuale

- [ ] DB: il controllo «questa riga di fattura si può correggere?», coi suoi motivi
- [ ] DB: il verbo che scrive storno e riaddebito in una transazione sola. Vuole riga, prezzo giusto, motivo e forma, e un
  permesso suo
- [ ] DB: il raggruppamento del documento unico (§3.1)
- [ ] DB: l'annullo, finché le righe non sono in un lotto
- [ ] BE: anteprima, conferma, annullo
- [ ] FE: dal drawer della fattura, il pulsante «Correggi il prezzo» sulla riga, con l'anteprima di ciò che riceverà il cliente
- [ ] pgTAP: le due forme; prezzo più alto e più basso; la stessa riga corretta due volte; un reso dopo una correzione; una
  fattura con dichiarazione d'intento
- [ ] Guida `fatturazione`: la strada nuova

### 4.2 Parte 2 — L'elenco degli impatti

Dopo l'attivazione di una versione con decorrenza passata, l'elenco delle righe fatturate in quel periodo a un prezzo diverso
da quello nuovo, con la differenza. L'operatore sceglie quali correggere e usa la Parte 1.

- [ ] DB: la lettura, che non scrive niente. Esclude i prezzi bloccati, quelli variati a mano e i contratti a prezzi bloccati
- [ ] BE/FE: la lista, e la correzione di più righe insieme, dove ognuna riesce o si ferma per conto suo
- [ ] FE: l'avviso all'attivazione di una versione con decorrenza passata

### 4.3 Parte 3 — La procedura automatica (futuro)

Decisa in linea di principio (D-2), non progettata. Il caso più vicino sono i conguagli delle utility, che ricalcolano un
periodo già fatturato ([modello di fatturazione utilities](fatturazione-modello-utilities-gas-ee-idrico.md) §10.9).

Due vincoli da tenere già adesso, perché la Parte 1 non vada rifatta:

1. **La procedura chiama il verbo della Parte 1**, non ne scrive uno suo: manuale e automatico danno lo stesso risultato;
2. **rilanciarla non corregge due volte**: ogni confronto parte dal prezzo già corretto, non da quello della prima fattura.

## 5. Le domande da chiudere

1. **Quando due documenti e quando uno solo?** Lo sceglie l'operatore ogni volta, lo dice una regola (il tipo di cliente,
   l'utility, il motivo), o una regola propone e l'operatore può cambiare?
2. **La conferma del commercialista** sulle due forme, e sui termini per la nota di credito.
3. **Il prezzo troppo basso nel documento unico**: la differenza è a favore nostro. Esce una fattura o una nota di debito? La
   natura `NOTA_DEBITO` è nel vocabolario, ma non ho trovato chi la fa nascere.
4. **Fino a quando si torna indietro?** Un limite di tempo, o nessuno?
5. **Il reso dopo la correzione**: l'accredito deve usare il prezzo corretto, non quello della prima fattura.
6. **La fattura già incassata**: la differenza diventa un credito da rimborsare, che nessun elenco mostra ancora
   ([brief degli incassi](brief-incassi-riconciliazione-rate-promemoria.md) §3.4).
7. **Il conto della merce fatturata** somma le righe normali e le rettifiche: lo storno da solo farebbe risultare la merce
   «da fatturare» di nuovo. Il riaddebito deve rientrare nello stesso conto, così il totale non cambia.
8. **I kit**: si corregge il prezzo del kit, dei componenti, o tutti e due?

## 6. Che cosa cade della stesura di aprile

| Proposta di aprile | Perché cade |
| --- | --- |
| Le tabelle `vendite.rettifiche` e `vendite.rettifiche_righe` | sarebbero un secondo modello di correzione accanto alle righe `RETTIFICA`. In più `magazzino.rettifiche` esiste già, e parla di merce |
| L'avvio automatico quando si modifica una riga di listino | una riga già usata da un documento non si può più modificare. Il prezzo cambia all'indietro solo con una versione nuova |
| Il canale automatico nella prima versione | D-1: futuro, §4.3 |
| Una riga col solo delta | da valutare solo come alternativa al §3.1: una rettifica copia il prezzo fatturato |

Restano validi i principi: una fattura emessa non si riscrive, ogni correzione è tracciata, il motore è uno solo per il
manuale e l'automatico, rilanciare non raddoppia.

---

## 7. Registro delle revisioni

| Data | Che cosa |
| --- | --- |
| 2026-12-29 | Riscritto sullo stato reale. Decisioni D-1 … D-3 di Tid; il modello a due righe; tre parti al posto dei due canali |
| 2026-08-18 | Nota in testa: il perché regge, il come è superato in più punti |
| 2026-04 | Prima stesura, estratta da `sviluppo-listini` |
