## 📘 Documentazione Concettuale – Trigger function `script.trgfn_guard_sorgente`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — il catalogo dei tipi: chiave, tabelle di documento, righe e dettaglio
>
> Approfondimento viste:
>
> * [dbops.vw_sorgenti_orfane](/dbzero/dbops/views/vw_sorgenti_orfane) — il presidio di ciò che resta orfano dopo la scrittura
>
> Approfondimento funzioni:
>
> * [script.fn_sorgente_guard_argomenti](/dbzero/script/funzioni/fn_sorgente_guard_argomenti) — la grammatica dei due argomenti del trigger
> * [script.fn_sorgente_documento](/dbzero/script/funzioni/fn_sorgente_documento) — il BB che risolve, per la verifica d'esistenza
> * [script.fn_sorgente_chiave](/dbzero/script/funzioni/fn_sorgente_chiave) — chi scrive la coppia di colonne giusta, prima di arrivare qui
> * [script.trgfn_sorgente_in_uscita](/dbzero/script/funzioni/trgfn_sorgente_in_uscita) — l'altro lato: che cosa succede quando l'origine si cancella
>
> Guide:
>
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — il guard unico e il presidio di struttura

---

### 🎯 Scopo Principale

Il guard unico della provenienza: su ogni tabella che dice «questa riga nasce da un documento», verifica
alla scrittura che la provenienza sia un documento che esiste, citato con la chiave del suo tipo, e che
la riga e il dettaglio indicati gli appartengano.

La provenienza non ha una chiave esterna vera, perché il documento può stare in tabelle diverse: il
guard fa il lavoro della FK in ingresso, leggendo dal catalogo dove sta ogni livello.

---

### Prima la forma, poi l'esistenza

Una riga **senza tipo** passa: non dichiara una provenienza, e la forma delle colonne la tiene il
`CHECK` della tabella. Con il tipo valorizzato, il guard verifica in quest'ordine:

1. il tipo esiste, è attivo e dichiara la tabella del documento e la chiave;
2. la chiave è **una sola**, quella del `key_selector` del tipo, e l'uid è un uuid in forma canonica;
3. i livelli indicati esistono per il tipo, e un dettaglio sta sempre con la sua riga;
4. la riga arriva al **livello minimo** che la tabella chiede;
5. il documento esiste ed è visibile a chi scrive, letto con il BB che risolve;
6. la riga indicata è di quel documento, e il dettaglio è di quella riga, nelle tabelle che il catalogo
   dichiara.

L'ordine conta: un errore di forma si dice prima di andare a leggere, e chi sbaglia la chiave riceve
«chiave non conforme», non «documento non trovato».

---

### Ogni tabella dichiara il proprio livello e la propria cancellazione

La tabella monta il guard con due argomenti:

* il **livello minimo** della sua provenienza: `DOCUMENTO` (il default), `RIGA` o `DETTAGLIO`. Il
  registro di magazzino, per esempio, vuole il dettaglio di una bolla;
* che cosa succede quando l'origine si cancella: `BLOCCA` (il default) o `CANCELLA`, come un
  `ON DELETE`. Questo argomento il guard non lo usa: lo legge il lato «in uscita».

⭐ Il livello minimo vale **solo per i livelli che il tipo ha**: una tabella che chiede la riga accetta
la provenienza da un tipo senza righe, ferma solo con il documento. Un tipo nuovo nel catalogo non
costringe a cambiare gli argomenti delle tabelle.

Argomenti fuori grammatica (un valore fuori elenco, più di due) sono un errore di configurazione e
fermano ogni scrittura sulla tabella.

---

### Legge le colonne che la tabella ha

Il guard è uno per tutte le tabelle, e le tabelle non hanno tutte le stesse colonne: alcune si fermano
al documento, altre hanno la riga, altre anche il dettaglio. Il guard legge la riga nuova come un
oggetto, e una colonna che la tabella non ha vale vuoto. Non c'è una variante per forma di tabella.

---

### Gira come chi scrive

Il guard è `SECURITY INVOKER`: sotto la row security dei documenti, un documento che chi scrive non
vede non esiste, e la scrittura si ferma. Nessuno può dichiarare la provenienza da un documento fuori
dal proprio perimetro.

⚠️ Il guard non confronta il perimetro del documento con quello della riga che scrive: verifica solo che
chi scrive veda il documento.

---

### Codici errore

* `E_SORG_CONF` — argomenti del trigger fuori grammatica; tipo assente, spento o senza tabella.
* `E_SORG_FORMATO` — `sorgente_uid` non è un uuid in forma canonica.
* `E_SORG_CHIAVE_NON_CONFORME` — manca la chiave del tipo, o c'è anche quella dell'altra specie.
* `E_SORG_LIVELLO_NON_PREVISTO` — una riga o un dettaglio per un tipo che non li ha, o un dettaglio
  senza la sua riga.
* `E_SORG_LIVELLO_MANCANTE` — la riga non arriva al livello minimo che la tabella chiede.
* `E_SORG_NOT_FOUND` — il documento non esiste o non è visibile a chi scrive.
* `E_SORG_RIGA_NON_DEL_DOCUMENTO` — la riga indicata non è del documento.
* `E_SORG_DETTAGLIO_NON_DELLA_RIGA` — il dettaglio indicato non è della riga.

---

### Test

* `db/pgtap/script/test-guard-sorgente-v1.sql` — ogni controllo e il loro ordine, su tabelle di prova
  montate a ciascun livello minimo, e la grammatica degli argomenti.
* `db/pgtap/dbops/test-sorgenti-struttura-v1.sql` — il presidio di struttura: ogni tabella con le
  colonne della provenienza monta il guard, con argomenti validi; le eccezioni sono un elenco chiuso.
* `db/pgtap/dbops/test-sorgenti-orfane-v1.sql` — il presidio di ciò che resta orfano.

---

### Note di migrazione

* 2026-11-06 — nasce come guard unico della provenienza, al posto dei guard per famiglia e del guard
  sulla chiave in testo, che è stato ritirato.

---

{% include-markdown "signature-core.md" %}
