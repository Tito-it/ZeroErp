## 📘 Documentazione Concettuale – Funzione `config.fn_email_destinatari_proposti`

> **Ultimo aggiornamento**: 26 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [documenti.documenti_generati](/dbzero/documenti/tabelle/documenti_generati) — il documento stampato di cui si chiede
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — il catalogo che dichiara le parti di ogni tipo di documento
>
> Approfondimento funzioni:
>
> * [script.fn_get_contatti](/dbzero/script/funzioni/fn_get_contatti) — i contatti di un soggetto, il migliore per ogni tipo
> * [script.fn_get_contatto_default](/dbzero/script/funzioni/fn_get_contatto_default) — il contatto predefinito
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — la mail di un documento stampato
> * [Gestione dei contatti](/guide/gestione-dei-contatti) — come si sceglie il contatto di un documento

---

### 🎯 Scopo Principale

Elenca a chi si propone di scrivere la mail di un documento stampato: i contatti con un indirizzo di posta delle
parti del documento, col predefinito segnato.

---

### Di chi sono i contatti

* **La controparte** del documento, per prima, col contatto predefinito in testa.
* **Le altre parti**, quando il tipo di documento le dichiara: il vettore di una bolla, l'agente di un ordine. Ogni
  riga dice di quale parte è.

Quali colonne di un documento portino una parte lo dice il catalogo dei tipi di documento. Qui non c'è un elenco di
documenti: un tipo nuovo che dichiara le sue parti riceve i destinatari proposti senza toccare la funzione.

---

### Quali contatti

Quelli che la regola dei contatti darebbe per quella parte: il migliore per ogni tipo di contatto, tenendo conto del
conto della controparte e del reparto di chi chiede. Solo posta ordinaria: la PEC non si propone, perché una mail del
gestionale non è una PEC.

---

### È una proposta

La funzione legge e non scrive. I destinatari restano liberi: l'operatore può scrivere a chi vuole, e la mail resta
della controparte del documento.

Una parte che è il cliente di un'azienda fuori dal perimetro di chi chiama non si propone: le altre parti sì.

Un documento che non esiste, che chi chiama non vede, o senza parti con un indirizzo: nessuna riga, nessun errore.

---

### Test

* `db/pgtap/config/test-email-verbi-bozza-v1.sql` — la controparte col predefinito segnato, la PEC esclusa.
* `db/pgtap/script/test-sorgente-controparte-v1.sql` — da dove vengono la controparte e le altre parti.

---

{% include-markdown "signature-core.md" %}
