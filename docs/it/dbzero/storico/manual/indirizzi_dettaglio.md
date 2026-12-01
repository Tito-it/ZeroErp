## 📘 Documentazione Concettuale – Tabella `storico.indirizzi_dettaglio`

> **Ultimo aggiornamento**: 1 dicembre 2026
>
> 👀 **Vedi anche**
>
> * [anagrafiche.indirizzi_dettaglio](/dbzero/anagrafiche/tabelle/indirizzi_dettaglio) — la madre: il significato delle colonne dello snapshot sta lì
> * [script.trgfn_storico_generic](/dbzero/script/funzioni/trgfn_storico_generic) — il trigger che scrive le versioni
> * [Storicizzazione delle tabelle](/guide/storicizzazione-tabelle) — il meccanismo, uno per tutte le tabelle di storico

La tabella **`storico.indirizzi_dettaglio`** conserva le versioni di i civici di `anagrafiche.indirizzi_dettaglio`: com'era una riga prima
di ogni cambio o cancellazione, con l'intervallo in cui è stata quella corrente.

---

### Come si popola

La scrive il trigger generico [script.trgfn_storico_generic](/dbzero/script/funzioni/trgfn_storico_generic),
`BEFORE UPDATE OR DELETE` sulla madre, montato dall'automazione `STORICO`. Il meccanismo è uno per
tutte le tabelle di storico, e sta in un posto solo: la nota in testa a questa pagina e la guida
[Storicizzazione delle tabelle](/guide/storicizzazione-tabelle). In breve:

* una versione nasce a ogni modifica che **cambia** la riga e a ogni cancellazione; un salvataggio
  che riscrive la riga identica non ne lascia;
* `tipo_operazione`: `1` la versione di partenza (lo stato di prima, scritto al primo cambio, con
  `valid_from` al 1950-01-01), `2` una modifica, `3` una cancellazione. L'inserimento non lascia
  versioni;
* `valid_from` e `valid_to` sono istanti (`timestamptz`), non date;
* un errore nello scrivere la versione **ferma** la modifica della madre: lo storico non perde
  versioni in silenzio;
* `user_insert` è l'operatore, `ruolo_sessione` la porta del database da cui è passata la scrittura.

### Che cosa ha di suo

* `anagrafiche.indirizzi_dettaglio` è nel registro dello storico, classe `C` (continuo).
* Il ricalcolo della normalizzazione (per esempio dopo il cambio di una via, con
  [maintenance.proc_bump_indirizzi_dettaglio](/dbzero/maintenance/funzioni/proc_bump_indirizzi_dettaglio))
  lascia una versione solo sui civici che cambiano davvero.
* ⚠️ `indirizzo_normalizzato` è una colonna generata: nello snapshot è vuota, e si ricava dalle altre
  colonne della versione.
* `change_type` vale sempre `A`, il suo default: nessuno lo scrive. Il tipo di evento è
  `tipo_operazione`.
