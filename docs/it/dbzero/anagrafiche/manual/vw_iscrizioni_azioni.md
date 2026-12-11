## 📘 Documentazione Concettuale – Vista `anagrafiche.vw_iscrizioni_azioni`

> **Ultimo aggiornamento**: 11 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.iscrizioni](/dbzero/anagrafiche/tabelle/iscrizioni) — una riga della vista per ogni domanda
> * [config.azioni_riga](/dbzero/config/tabelle/azioni_riga) — il registro che la nomina superficie di `APPROVA_ISCRIZIONE` e `RIFIUTA_ISCRIZIONE`
>
> Approfondimento viste:
>
> * [anagrafiche.vw_iscrizioni_lista](/dbzero/anagrafiche/views/vw_iscrizioni_lista) — le colonne della domanda, che qui non ci sono
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_check_decisione_iscrizione](/dbzero/anagrafiche/funzioni/fn_check_decisione_iscrizione) — il motivo che la vista mostra
> * [anagrafiche.fn_approva_iscrizione](/dbzero/anagrafiche/funzioni/fn_approva_iscrizione) · [anagrafiche.fn_rifiuta_iscrizione](/dbzero/anagrafiche/funzioni/fn_rifiuta_iscrizione) — i verbi che lo sollevano
>
> Guide:
>
> * [Architettura Multi-Face Auth](/guide/architettura-multi-face-auth) — l'iscrizione da sé, e la decisione dell'operatore

---

### 🎯 Scopo Principale

`anagrafiche.vw_iscrizioni_azioni` dice, per ogni domanda d'iscrizione, se «Approva» e «Rifiuta» sono spenti e perché.
È la superficie delle azioni `APPROVA_ISCRIZIONE` e `RIFIUTA_ISCRIZIONE` nel registro `config.azioni_riga`.

---

### Due coppie di colonne, una per gesto

* `approvazione_blocco_reason` e `approvazione_blocco_reason_key`: il motivo per cui la domanda non si approva, e la sua
  chiave di traduzione. Vuote, si può approvare.
* `rifiuto_blocco_reason` e `rifiuto_blocco_reason_key`: lo stesso per il rifiuto.

Oggi le due coppie dicono la stessa cosa, perché la regola è la stessa: la domanda dev'essere dell'azienda su cui lavora
l'operatore (`ALTRA_AZIENDA`) e deve aspettare un operatore (`NON_IN_RICHIESTA`). Ogni gesto ha comunque le sue colonne:
se un giorno uno dei due chiedesse qualcosa in più, la lista non cambierebbe forma.

La vista porta solo la chiave della riga (`iscrizione_id`): le colonne della domanda stanno in
`anagrafiche.vw_iscrizioni_lista`, dove la domanda è `id`.

⭐ Il motivo non si calcola qui: la vista chiama la stessa check che i due verbi sollevano. Il pulsante spento e l'errore
del verbo dicono la stessa frase. Il livello `TUTTO` sul cliente, e per «Approva» anche su indirizzo e contatto, non sta
nella check: è un permesso, lo chiedono i verbi, e il pulsante lo legge dalla mappa dei permessi.

---

### Perché la lista ne ha bisogno

La lista mostra le domande di tutte le aziende del perimetro di chi legge, ma un operatore decide solo quelle della sua
azienda di lavoro. Senza questa vista «Approva» e «Rifiuta» restavano accesi su una domanda di un'altra azienda, e il
rifiuto arrivava solo dopo il clic.

La vista gira coi permessi di chi legge: vede le domande che la sua sicurezza di riga gli mostra.

---

### Test

* `db/pgtap/anagrafiche/test-iscrizione-v1.sql` — la check sulle due aziende e sui due stati, le due coppie di colonne
  della vista, i due verbi che chiamano la check invece di riscriverne il confronto.
* `db/pgtap/config/test-azioni-riga-registro-v1.sql` — il registro: la vista, le colonne, la check e i verbi esistono,
  la vista dipende dalla check e i verbi la chiamano.

---

### Note di migrazione

* 2026-12-09 — nasce, con la check della decisione; i due verbi la chiamano.

---

{% include-markdown "signature-core.md" %}
