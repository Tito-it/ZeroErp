## 📘 Documentazione Concettuale – Trigger function `pagamenti.trgfn_vendite_contabili_guard_chiusura`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — dove è montato
> * [pagamenti.vendite_contabili_stati](/dbzero/pagamenti/tabelle/vendite_contabili_stati) — la bandiera `is_registrata` che dice quando scatta
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — le righe che conta
> * [pagamenti.vendite_contabili_righe_stati](/dbzero/pagamenti/tabelle/vendite_contabili_righe_stati) — `codice_interno_alla_registrazione`, che decide quali righe bloccano
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_registra_distinta_interna](/dbzero/pagamenti/funzioni/fn_registra_distinta_interna) — la registrazione, l'unica strada per chiudere
> * [pagamenti.fn_posta_contabile](/dbzero/pagamenti/funzioni/fn_posta_contabile) — il verbo che la chiede
> * [pagamenti.trgfn_vendite_contabili_righe_guard_distinta_finale](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_distinta_finale) — la porta d'ingresso dello stesso difetto
> * [pagamenti.fn_get_saldo_fattura_contabili](/dbzero/pagamenti/funzioni/fn_get_saldo_fattura_contabili) — il saldo che si ferma al confine della distinta finale
> * [pagamenti.trgfn_vendite_contabili_guard_transizione](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_transizione) — la matrice dei passaggi, che parla prima
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — «Bozza, validata, chiusa — e l'annullo prima della registrazione»
> * [Linee guida trigger](/linee-guida-trigger) — l'ordine alfabetico dei `BEFORE ROW`

---

### 🎯 Scopo Principale

Una distinta contabile si chiude solo registrandola. Il guard scatta quando la testata entra in
uno stato registrato (`is_registrata` sul catalogo, oggi la sola `CHIUSA`) e pretende due cose:
la conferma scritta, e nessuna riga attiva che la registrazione avrebbe dovuto portare altrove.

È la porta d'**uscita** del difetto delle righe fuori da ogni conto: una riga abbinata o sospesa
chiusa dentro una distinta senza che la registrazione l'abbia portata a movimento non
entrerebbe né nel saldo contabile (la distinta è finale) né in quello dei movimenti (non è
registrata).

---

### ⭐ Chiudere è una conseguenza della registrazione

La registrazione
([fn_registra_distinta_interna](/dbzero/pagamenti/funzioni/fn_registra_distinta_interna))
scrive nella stessa istruzione `data_conferma`, `user_conferma` e lo stato `CHIUSA`, dopo aver
portato ogni riga nel suo stato alla registrazione. Chiude sempre, anche a zero righe. Il guard
riconosce questo gesto e rifiuta tutti gli altri:

* **senza conferma** (`E_CONTABILE_CHIUSURA_SENZA_CONFERMA`): a chiudere non è la
  registrazione, ma qualcuno che scrive lo stato. Nessun gesto dell'operatore ci arriva:
  il cambio di stato dei verbi rifiuta la chiusura, e il codice è tecnico;
* **con righe ancora da registrare** (`E_CONTABILE_CHIUSURA_CON_RIGHE_PRONTE`): righe attive
  in uno stato con `codice_interno_alla_registrazione` valorizzato, cioè le abbinate (che
  diventano `POSTATA`) e le sospese (che diventano `DA_ATTRIBUIRE`). La frase dice quante.

Le **scartate** non bloccano: la registrazione le lascia dove sono, senza movimento.

---

### ⚠️ Annullare non è chiudere

Il guard vale entrando in uno stato registrato, non in `ANNULLATA`. I due stati finali per le
righe dicono la stessa cosa (sotto nessuno dei due una riga si modifica), per il registro
l'opposto: la chiusa ha prodotto i movimenti, l'annullata non è mai successa, e le sue righe non
devono contare in nessun conto. La domanda si fa al catalogo (`is_registrata`), non al nome
dello stato.

---

### ⭐ Parla dopo la matrice dei passaggi

Il trigger si chiama `trg_vendite_contabili_a10_guard_verifica_chiusura_upd`, e il nome non è
indifferente: i `BEFORE ROW` scattano in ordine alfabetico, e così questo guard viene **dopo**
la matrice (`…_guard_transizione_upd`) e dopo il guard di validazione. Un passaggio che la
matrice non ammette, come `BOZZA → CHIUSA`, riceve «passaggio non ammesso»: prima si dice se il
passaggio esiste, poi quali condizioni gli mancano.

---

### Codici errore

* `E_CONTABILE_CHIUSURA_SENZA_CONFERMA` — si entra in uno stato registrato senza
  `data_conferma`: non è la registrazione a chiudere (tecnico).
* `E_CONTABILE_CHIUSURA_CON_RIGHE_PRONTE` — si entra in uno stato registrato con righe attive
  che la registrazione porta altrove (abbinate, sospese); la frase dice **quante**.

---

### Test

* `db/pgtap/pagamenti/test-fn-posta-contabile.sql` — dopo la registrazione la distinta è
  `CHIUSA`, anche con sole scartate.
* `db/pgtap/pagamenti/test-registrazione-presidi-v1.sql` — la distinta portata a `CHIUSA`
  senza registrarla: `E_CONTABILE_CHIUSURA_SENZA_CONFERMA`.
* `db/pgtap/pagamenti/test-contabile-guard-chiusura-v1.sql` — la chiusura rifiutata con una
  riga pronta, e l'ordine: `BOZZA → CHIUSA` riceve il codice della matrice, e i nomi dei
  trigger mettono la chiusura dopo transizione e validazione.

---

### Note di migrazione

* 2026-08-21 — nasce come porta d'uscita delle distinte già registrate; risolve in
  gran parte la domanda se chiudere sempre dopo la registrazione, o solo quando
  non restano righe lavorabili.
* 2026-11-03 — il trigger si rinomina da `trg_vendite_contabili_a10_guard_chiusura_upd` a
  `trg_vendite_contabili_a10_guard_verifica_chiusura_upd`: col nome vecchio scattava prima della
  matrice, e un passaggio non ammesso verso `CHIUSA` riceveva il rifiuto della chiusura.
* 2026-12-14 — revisione pagamenti, giro 2b: il guard legge le bandiere del catalogo al posto
  del letterale `CHIUSA` e di `is_postabile`. Prima bastava non avere righe pronte, e una
  distinta con sole sospese si chiudeva senza conferma, con le sospese ferme per sempre; ora
  entrare in uno stato registrato pretende la conferma (codice nuovo) e blocca anche le
  sospese.

---

{% include-markdown "signature-core.md" %}
