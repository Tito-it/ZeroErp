## 📘 Documentazione Concettuale – Tabella `storico.stradario`

> **Ultimo aggiornamento**: 1 dicembre 2026
>
> 👀 **Vedi anche**
>
> * [config.stradario](/dbzero/config/tabelle/stradario) — la madre: il significato delle colonne dello snapshot sta lì
> * [script.trgfn_storico_generic](/dbzero/script/funzioni/trgfn_storico_generic) — il trigger che scrive le versioni
> * [Storicizzazione delle tabelle](/guide/storicizzazione-tabelle) — il meccanismo, uno per tutte le tabelle di storico

La tabella **`storico.stradario`** conserva le versioni di le vie di `config.stradario`: com'era una riga prima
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

* `config.stradario` è nel registro dello storico, classe `C` (continuo): una via è un dato deciso.
* `change_type` vale sempre `A`, il suo default: nessuno lo scrive. Il tipo di evento è
  `tipo_operazione`. Le fusioni e le divisioni di vie non stanno qui: le registra
  [storico.stradario_trasformazioni](/dbzero/storico/tabelle/stradario_trasformazioni), scritta da
  [dbops.fn_admin_merge_stradario](/dbzero/dbops/funzioni/fn_admin_merge_stradario).
* Il cambio di una via si porta dietro i civici che la usano: la loro storia è in
  [storico.indirizzi_dettaglio](/dbzero/storico/tabelle/indirizzi_dettaglio). La procedura è nella guida
  [Riclassificazione vie](/guide/riclassificazione-vie).
