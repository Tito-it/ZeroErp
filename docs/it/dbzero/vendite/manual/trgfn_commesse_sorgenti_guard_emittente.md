## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_commesse_sorgenti_guard_emittente`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse_sorgenti](/dbzero/vendite/tabelle/commesse_sorgenti) — la tabella su cui è montato
>
> Approfondimento funzioni:
>
> * [vendite.fn_guard_commessa_sorgente_emittente](/dbzero/vendite/funzioni/fn_guard_commessa_sorgente_emittente) — compone il rifiuto
> * [vendite.fn_check_commessa_sorgente_emittente_omogeneo](/dbzero/vendite/funzioni/fn_check_commessa_sorgente_emittente_omogeneo) — la regola: sì o no
> * [script.fn_get_sorgente_emittente_sr_id](/dbzero/script/funzioni/fn_get_sorgente_emittente_sr_id) — l'azienda di un documento, per qualunque tipo
> * [script.trgfn_guard_sorgente](/dbzero/script/funzioni/trgfn_guard_sorgente) — verifica prima che il documento esista

---

### 🎯 Scopo Principale

Impedisce che a una commessa si colleghino documenti di aziende emittenti diverse dalla sua.

---

### Perché conta davvero

Una commessa raccoglie il lavoro che verrà fatturato insieme, e porta con sé **un** emittente: è quello a decidere su quale registro la
fattura verrà numerata. Se dentro ci finissero documenti di due aziende, una parte delle righe uscirebbe da un'azienda che con quel lavoro
non c'entra, con una numerazione non sua.

---

### ⭐ Il criterio è l'emittente, non il cliente

Più clienti possono stare sotto la stessa azienda, ed è a questo che serve l'albero dei clienti: un documento di un cliente «figlio» può
contribuire alla commessa del «padre». Il confronto è quindi fra due aziende, quella scritta sulla commessa e quella che il documento dice
di sé. Non passa dal billing account, che su alcuni documenti può mancare.

---

### ⛔ «Non lo so» vale no

Se l'azienda del documento o quella della commessa non si risolvono, il collegamento si rifiuta. Due aziende ignote non sono la stessa
azienda.

La regola legge la commessa coi diritti del proprietario: con quelli di chi scrive, una commessa fuori dal suo perimetro sembrerebbe
inesistente, e la risposta sarebbe falsa.

---

### Chi fa che cosa

Il trigger delega e basta. La decisione sta in una funzione che risponde sì o no, e una seconda compone la frase: nomina **la commessa, il
documento e le due aziende**. Se comporre la frase fallisce, il rifiuto esce lo stesso con un punto interrogativo al posto dell'azienda: il
messaggio non deve mai mangiarsi il verdetto.

---

### Perché sta sulla tabella

La funzione che collega è **uno** dei modi di scrivere qui. Un controllo dentro la funzione protegge chi ci passa; sulla tabella vale per
chiunque scriva.

---

### ⚠️ L'ordine fra due controlli

Sulla stessa tabella un altro guard verifica **che il documento esista davvero**, e deve parlare per primo: è più preciso, e di un documento
inesistente non c'è nessuna azienda da leggere. Fra due trigger dello stesso momento decide il **nome**, in ordine alfabetico: è il motivo
per cui questo si chiama così.

---

### Codici errore

* `E_COMMESSA_SORGENTE_EMITTENTE_MISTO` — il documento è di un'azienda diversa, o non si sa di quale.
* `E_SORG_*` — dalla lettura dell'azienda del documento: un tipo mal configurato, o un riferimento rotto.

---

### Test

* `db/pgtap/vendite/test-commesse-emittente-invariante-v1.sql` — l'emittente della commessa e dei suoi documenti.

---

### Note di migrazione

* 2026-08-26 — nasce (brief-db-emittente-commessa-invariante).

---

{% include-markdown "signature-core.md" %}
