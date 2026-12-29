# Personalizzazioni liste — viste nominate e condivisione (sviluppo futuro)

## ⏭️ Chi riparte — aggiornato al 2026-12-29

**Riparte: nessuno, finché Tid non riapre il tema.** DEF-3 e DEF-4 sono sviluppo futuro, non iniziato (Tid,
2026-11-25). Il 2026-12-29 Tid ha deciso che cos'è una vista nominata: **ricorda anche i filtri** (D-1).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ Tid | Che cosa ricorda una vista, dashboard, preset alternativi: D-1 … D-4 (2026-12-29) | §1 | — |
| 2 | Tid | Il via, e le domande operative di DEF-3 | §3.3 | la riapertura del tema |
| 3 | sessione DB, poi team BE/FE | DEF-3, le viste nominate | §3 | 2 |
| 4 | Tid, poi i team | DEF-4, la condivisione | §4 | DEF-3 fatto |

**Decisioni aperte di Tid**: le domande operative del §3.3 e del §4, da prendere alla riapertura.
**Da committare**: questa revisione, la riga in `PROJECT_CONTEXT.md` e la nota corretta in
`api_ui_admin_personalizzazioni.md`.

> **Che cosa c'è qui.** Le sole voci della roadmap DEF non realizzate. Ciò che è fatto sta nel
> [consuntivo](../work-done/2026/consuntivo-personalizzazioni-liste-def.md); il piano madre è
> [sviluppo-personalizzazioni-liste](../work-done/2026/sviluppo-personalizzazioni-liste.md).
>
> **Guide verificate (2026-12-29):** [configurazione-liste](../../guide/configurazione-liste.md), coerente: il suo §12
> dice che viste nominate e condivisione non ci sono. [configurazione-dashboard](../../guide/configurazione-dashboard.md):
> non toccata (D-2). Alla riapertura si rilancia `scripts/guide_coinvolte.py`.

---

## 1. Le decisioni di Tid — 2026-12-29

| # | Decisione |
| --- | --- |
| D-1 | **Una vista nominata ricorda anche i filtri**, oltre alle colonne e alle righe per pagina. È un pulsante con un nome: «Clienti morosi» mostra solo i morosi |
| D-2 | **Solo per le liste.** Le dashboard restano fuori |
| D-3 | **La condivisione viene dopo le viste nominate** e resta in programma: un preset non porta filtri, quindi non la sostituisce |
| D-4 | **Un solo preset acceso per posto**, come oggi: niente preset alternativi |

**Il rapporto con le decisioni del 2026-11-20** ([brief-db-revisione-ui](../work-done/2026/brief-db-revisione-ui.md)):

- **Q38 e Q39 restano valide.** La lista non ricorda da sola né i filtri né il clic sull'ordinamento, e si apre sempre
  pulita. D-1 riguarda una scelta esplicita: i filtri tornano solo quando l'operatore sceglie la vista;
- **Q26** rimandava qui i preset alternativi: li chiude D-4.

## 2. Da dove si parte

Letto sulla doc auto-generata e sul codice il 2026-12-29:

- `ui.lista_preferenza_utente` ammette una riga per utente e lista. La sua `configurazione` accetta le sole chiavi
  `colonne` e `pagina_dimensione`: il guard di forma rifiuta `filtri` e `ordinamento`;
- nessun endpoint e nessun selettore di viste;
- **il database non conosce i filtri di una lista.** `ui.lista_colonna.filtrabile` dice se una colonna si può filtrare, ma
  i filtri di una schermata li dichiara la schermata, e non coincidono per forza con le colonne;
- il frontend ha già una forma comune dei filtri: `useContrattoFiltriLista` e `<FiltriLista>`.

## 3. DEF-3 — Le viste nominate

**Stato:** futuro, non iniziato · **Sforzo:** L

### 3.1 Che cosa fa

L'operatore imposta filtri e colonne, sceglie «Salva come vista» e dà un nome. Da lì la ritrova in un selettore accanto a
«Personalizza». Aprire la lista non applica nessuna vista.

⚠️ **Il nome.** La guida [configurazione-iniziale-e-aggiornamenti](../../guide/configurazione-iniziale-e-aggiornamenti.md)
chiama «viste salvate» i preset. Quelle dell'operatore si chiamano **viste nominate**, e quando nascono il testo della
guida va distinto.

### 3.2 La forma proposta, da confermare alla riapertura

- **DB**: una tabella **nuova** per le viste (utente, lista, nome, configurazione). La preferenza di oggi resta com'è: vale
  da sola all'apertura, la vista solo su richiesta. ⚠️ Sostituisce il disegno precedente, che metteva `nome` e `is_attiva`
  sulla tabella delle preferenze: con D-1 e Q38 non c'è una vista attiva all'apertura;
- **DB**: la forma dei filtri si controlla alla scrittura, come già si fa per le colonne. Prima serve decidere dove si
  dichiarano i filtri validi di una lista (§3.3, domanda 1);
- **BE**: elenco, creazione, modifica e cancellazione delle viste, sotto `/api/v1/ui/liste/<codice>/`;
- **FE**: il selettore e «Salva come vista», come building block della lista configurabile, sul contratto dei filtri che c'è.

### 3.3 Le domande operative

1. **Dove si dichiarano i filtri validi di una lista?** Un catalogo nel database, o una dichiarazione della schermata che
   il database riceve? È la parte più costosa.
2. **Le date**: «questo mese» resta «questo mese», o si salvano le due date del giorno in cui la vista è nata?
3. **Un valore che non c'è più**, o che l'operatore non vede più (uno stato ritirato, un'utility di un'altra azienda): la
   vista si apre senza quel filtro e lo dice, o non si apre? ⛔ Ignorarlo in silenzio mostrerebbe più righe di quelle che il
   nome promette.
4. **La ricerca libera e l'ordinamento** fanno parte della vista?
5. **Quante viste** per lista e per operatore?

## 4. DEF-4 — La condivisione

**Stato:** futuro, non iniziato · **Sforzo:** M · **Prerequisito:** DEF-3

Un responsabile crea una vista e la mette a disposizione dei colleghi. Per dare **le colonne** a un gruppo c'è già il preset
di ruolo, che vale anche per il profilo di reparto, ma lo scrive chi amministra per tutti. La condivisione aggiunge i filtri,
e la può fare chi non amministra.

⛔ Condividere una vista **non dà accesso a niente**: chi la usa vede le sole righe e colonne dei propri permessi.

Domande operative:

1. Con chi si condivide: il reparto, un profilo di accesso, o entrambi?
2. Chi modifica una vista condivisa? Se l'autore la cambia, cambia per tutti o ognuno ha la sua copia?
3. Quando l'autore lascia il reparto, la vista a chi passa?

---

## 5. Registro delle revisioni

| Data | Che cosa |
| --- | --- |
| 2026-12-29 | Riletto contro codice e guide. Decise D-1 … D-4; DEF-3 ridisegnata (gli esempi erano viste di filtri, che dal 2026-11-21 la preferenza non salva più); tolta la domanda sulle dashboard, chiusa da D-2 |
| 2026-11-25 | DEF-3 e DEF-4 rimandate da Tid |
