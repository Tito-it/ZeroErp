## 📘 Documentazione Concettuale – Trigger function `script.trgfn_sorgente_in_uscita`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — il catalogo: quali tabelle sono documento, righe o dettaglio di un tipo
>
> Approfondimento funzioni:
>
> * [script.trgfn_guard_sorgente](/dbzero/script/funzioni/trgfn_guard_sorgente) — il lato in ingresso, i cui argomenti dicono BLOCCA o CANCELLA
> * [script.fn_sorgente_guard_montaggi](/dbzero/script/funzioni/fn_sorgente_guard_montaggi) — le tabelle figlie e che cosa hanno dichiarato
> * [dbops.fn_sorgente_converge_uscita](/dbzero/dbops/funzioni/fn_sorgente_converge_uscita) — chi monta questo trigger, dal catalogo
>
> Guide:
>
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — il lato «in uscita»

---

### 🎯 Scopo Principale

Il lato «in uscita» della provenienza polimorfa: quando si cancella un documento, una sua riga o un suo
dettaglio, decide che cosa succede alle righe che ne dichiarano la provenienza. Fa il lavoro dell'`ON
DELETE` di una chiave esterna che il legame polimorfo non ha.

---

### Il figlio dichiara, come in un `ON DELETE`

Che cosa fare non lo decide l'origine: lo dichiara ogni tabella figlia nel secondo argomento del suo
guard unico.

* `BLOCCA` — la cancellazione dell'origine si ferma, con il numero dei figli che la impediscono;
* `CANCELLA` — i figli se ne vanno con l'origine.

Il figlio si riconosce dalla colonna che corrisponde al livello cancellato: la chiave del documento
(`sorgente_id` o `sorgente_uid`, secondo la chiave del tipo) quando si cancella il documento,
`sorgente_riga` quando si cancella una riga, `sorgente_dettaglio` quando si cancella un dettaglio. Una
tabella figlia che non ha la colonna di quel livello non è toccata.

---

### ⭐ Prima conta, poi cancella

Il trigger lavora in due passi su tutte le tabelle figlie: prima conta i figli che bloccano, e se ce
n'è anche uno solo ferma tutto; solo dopo cancella quelli che seguono l'origine. Così una cancellazione
che si ferma non lascia a metà i figli `CANCELLA` di un'altra tabella.

Gira una volta per istruzione, sulle righe cancellate tutte insieme, non una volta per riga.

---

### Vede tutti i figli, come una FK

Il trigger è `SECURITY DEFINER`: conta e cancella anche i figli che la row security nasconde a chi
cancella. Una chiave esterna fa lo stesso, e un figlio fuori perimetro deve fermare la cancellazione
come uno visibile.

---

### Il montaggio deriva dal catalogo

Nessun changeSet monta questo trigger tabella per tabella: lo monta la convergenza dal catalogo a ogni
migrazione, su ogni tabella che `config.sorgenti` dichiara come documento, righe o dettaglio di un tipo,
e lo toglie dove il catalogo non la dichiara più.

⚠️ Il trigger non decide **se** l'origine si può cancellare: lo dice la regola della tabella padre (per
le testate di vendita, «si cancella solo la bozza vuota»). Il lato «in uscita» parla dopo, sui figli.

---

### Codici errore

* `E_SORG_ORIGINE_REFERENZIATA` — almeno un figlio ha dichiarato `BLOCCA`; la frase porta il loro
  numero.

---

### Test

* `db/pgtap/script/test-sorgente-in-uscita-v1.sql` — `BLOCCA` e `CANCELLA` ai tre livelli, il blocco
  che vince sulla cancellazione, un tipo a chiave uid, il montaggio su ogni tabella che il catalogo
  dichiara e su nessun'altra.
* `db/pgtap/magazzino/test-sorgente-registro-v1.sql`, `db/pgtap/vendite/test-sorgente-attivita-fatturabili-v1.sql`,
  `db/pgtap/shop/test-ricevute-nella-grammatica-documenti-v1.sql` — il trigger montato sulle tabelle
  vere dei domini.

---

### Note di migrazione

* 2026-11-06 — nasce come lato «in uscita» del guard unico, montato dal catalogo.

---

{% include-markdown "signature-core.md" %}
