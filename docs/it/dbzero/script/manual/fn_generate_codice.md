## 📘 Documentazione Concettuale – Funzione `script.fn_generate_codice`

> **Ultimo aggiornamento**: 21 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.sistema_codici](/dbzero/config/tabelle/sistema_codici) — una riga per tipo di codice: prefisso, separatore, cifre, colonna da numerare
>
> Approfondimento funzioni:
>
> * [script.trgfn_config_sistema_codici_sync_gen_codice](/dbzero/script/funzioni/trgfn_config_sistema_codici_sync_gen_codice) — crea la sequenza e il trigger che chiama questa funzione
> * [vendite.fn_create_contratto](/dbzero/vendite/funzioni/fn_create_contratto) — l'unico verbo che la chiama direttamente
>
> Guide:
>
> * [Automazione DB](/guide/automazione-db) — §7, la generazione automatica di codici e numeri

---

### 🎯 Scopo Principale

`script.fn_generate_codice` compone il prossimo codice di un tipo configurato in `config.sistema_codici`: il prefisso, il
separatore e il numero preso dalla sequenza del tipo, completato a sinistra con zeri fino alle cifre previste.

La chiamano i trigger generati dal sincronizzatore di `config.sistema_codici`, quando una riga nasce o si salva senza
codice, e il verbo di creazione del contratto, che il numero lo prende prima di scrivere.

---

### Il tipo è il `codice_interno` della configurazione

Chi chiama passa il `codice_interno` di una riga di `config.sistema_codici` (per esempio `soggetto`, `pratica`,
`contratto`). Da quella riga vengono prefisso, separatore e numero di cifre, e la colonna che il tipo numera: la sequenza
si chiama come lo schema, la tabella e la colonna, col suffisso `_seq`.

* Un tipo con la generazione spenta (`usa_sequenza` falso) dà un risultato vuoto, senza errore: il codice lo scrive chi
  inserisce.
* Quando il numero ha più cifre di quelle configurate la funzione **si ferma** con `E_CODICE_CIFRE_ESAURITE`: completarlo a
  sinistra lo taglierebbe, e il codice sarebbe uguale a uno già dato. Si alza `lunghezza_numero` nella configurazione.
* La sequenza la crea il sincronizzatore quando la riga di configurazione nasce o cambia: questa funzione non la crea,
  e se manca solleva.
* «Nessun separatore» è la stringa vuota, non il NULL: la colonna non ammette il NULL, che renderebbe vuoto l'intero
  codice composto.

---

### ⚠️ Che cosa oggi non copre

* **Nomi solo minuscoli.** Il nome della sequenza si compone quotando a parte schema, tabella e colonna: regge solo con
  nomi in minuscolo, mentre `nome_tabella` e `nome_colonna` sono testo libero.

---

### Codici errore

* `E_SEQUENZA_NON_CONFIGURATA` — il tipo non ha una riga in `config.sistema_codici`; oppure la riga ha la generazione
  accesa ma senza schema, tabella o colonna; oppure la sequenza del tipo non esiste.
* `E_CODICE_CIFRE_ESAURITE` — il numero della sequenza non sta nelle cifre configurate; la frase dice il generatore, il
  numero e le cifre.

---

### Test

* `db/pgtap/config/test-sistema-codici-gen-codice.sql` — per i tipi con la generazione accesa esistono la funzione e il
  trigger generati, e la funzione generata chiama questa.
* `db/pgtap/config/test-sistema-codici-separatore-v1.sql` — il separatore non è mai NULL e ha per default la stringa
  vuota, perché il codice composto non diventi NULL.
* `db/pgtap/anagrafiche/test-vettori-gen-codice.sql` — un vettore inserito senza codice riceve un codice col prefisso e
  le cifre della sua configurazione.
* `db/pgtap/config/test-sistema-codici-cifre-e-tabella-v1.sql` — l'ultimo numero che sta nelle cifre si compone, il
  successivo si rifiuta.

---

{% include-markdown "signature-core.md" %}
