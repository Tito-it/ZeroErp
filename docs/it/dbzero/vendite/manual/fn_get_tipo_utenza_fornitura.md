## 📘 Documentazione Concettuale – Funzione `vendite.fn_get_tipo_utenza_fornitura`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti_utilities](/dbzero/vendite/tabelle/contratti_utilities) — la scheda di fornitura del contratto, dove il tipo d'uso è scritto
> * [config.tipi_utenze](/dbzero/config/tabelle/tipi_utenze) — il catalogo dei tipi d'uso
>
> Approfondimento funzioni:
>
> * [vendite.fn_get_contratto_attivo](/dbzero/vendite/funzioni/fn_get_contratto_attivo) — il contratto in vigore a una data
> * [vendite.fn_resolve_iva_riga](/dbzero/vendite/funzioni/fn_resolve_iva_riga) — l'IVA di riga, che usa la risposta
>
> Guide:
>
> * [Il risolutore IVA di riga](/guide/iva-risolutore-di-riga) — come il tipo d'uso entra nell'aliquota

---

### 🎯 Scopo Principale

Dice a che uso è destinata una fornitura a una certa data: domestico, altri usi, condominio, pubblico. In alcuni settori il tipo d'uso
cambia l'aliquota IVA a parità di merce: il gas di casa non paga come il gas di uno stabilimento.

---

### ⭐ Si chiede col cliente, non col contratto

Il tipo d'uso non sta sul documento: sta sul **contratto** che governa la fornitura. Ma la testata di un documento porta il cliente e la
utility, non il contratto.

Per questo si passano billing account, utility e data. Chi dovesse passare il contratto se lo troverebbe da solo, riscrivendo la regola del
«contratto attivo» in ogni posto che ne ha bisogno. Qui la regola si **chiama**: è la stessa funzione che usa il calcolo del prezzo, e prezzo e
aliquota della stessa riga vengono dalla stessa fornitura per costruzione.

⚠️ **La data la dà chi chiama**: su un documento vecchio conta l'uso di allora.

---

### Quando non c'è risposta

Torna vuoto, senza errore, in tre casi:

* il cliente non ha un contratto attivo a quella data, come su un preventivo a un cliente nuovo;
* il contratto non ha la scheda di fornitura;
* la scheda non dichiara un tipo d'uso. È corretto quando la utility non ha tipi d'uso a catalogo: non è un dato che manca, è una
  fornitura di specie diversa.

I casi non si distinguono, di proposito: per chi chiama significano la stessa cosa, «da qui non arriva nessuna risposta». Nel calcolo
dell'IVA vuol dire che questo ripiego non si applica, e vale quello che dice l'articolo.

---

### Test

* `db/pgtap/vendite/test-fn-resolve-iva-riga.sql` — il tipo d'uso dentro il calcolo dell'IVA.

---

{% include-markdown "signature-core.md" %}
