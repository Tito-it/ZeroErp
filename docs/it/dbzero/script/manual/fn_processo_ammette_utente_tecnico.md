## 📘 Documentazione Concettuale – Funzione `script.fn_processo_ammette_utente_tecnico`

> **Ultimo aggiornamento**: 21 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [dbops.processi](/dbzero/dbops/tabelle/processi) — il catalogo dei processi: classe, canale e data di ritiro
>
> Approfondimento viste:
>
> * [dbops.vw_emittenti_non_serviti](/dbzero/dbops/views/vw_emittenti_non_serviti) — le aziende che un processo non serve
> * [dbops.vw_processi_dominio_senza_identita](/dbzero/dbops/views/vw_processi_dominio_senza_identita) — i processi senza utente tecnico
>
> Approfondimento funzioni:
>
> * [script.fn_crea_utente_tecnico](/dbzero/script/funzioni/fn_crea_utente_tecnico) — crea l'utente tecnico di un processo
> * [script.fn_riattiva_utente_tecnico](/dbzero/script/funzioni/fn_riattiva_utente_tecnico) — lo riaccende
> * [script.fn_e_obsoleto](/dbzero/script/funzioni/fn_e_obsoleto) — quando un processo è ritirato
>
> Guide:
>
> * [I lavori automatici](/guide/processi-automatici-classe-e-identita) — per conto di chi lavora un processo

---

### 🎯 Scopo Principale

Risponde sì o no: un processo automatico con questa classe, questo canale e questa data di ritiro può avere un utente
tecnico?

È la sede unica della regola. La leggono i verbi che creano e riaccendono l'utente, e le due viste che controllano se
manca: nessuna vista chiede un utente che un verbo rifiuterebbe.

---

### La regola

| Il processo | Risposta |
| --- | --- |
| di classe `DOMINIO`, non ritirato, sul canale `PGAGENT`, `COMMAND` o `CODA_AUTOMATICA` | sì |
| sul canale `CODA` | no: gira con l'identità dell'operatore che lo accoda, e un utente tecnico cancellerebbe il suo nome |
| di manutenzione o di amministrazione | no: non lavora i documenti di un'azienda |
| ritirato, dal giorno del ritiro compreso | no |

Un ritiro programmato non conta fino al suo giorno: il processo continua a girare, e gli serve ancora il suo utente. Un
valore che manca vale «no», mai una risposta vuota.

---

### Riceve i valori della riga, non il codice del processo

Le viste la chiamano su righe che hanno già in mano. Chi parte dal codice di un processo legge prima la sua riga in
`dbops.processi`: così può anche distinguere «non esiste» da «non può».

---

### Test

* `db/pgtap/script/test-fn-processo-ammette-utente-tecnico-v1.sql` — i canali, le classi, il ritiro di oggi e quello di
  domani, i valori assenti; i verbi e le viste dipendono da questa funzione.
* `db/pgtap/dbops/test-processo-vivo-v1.sql` — chi legge il ritiro dei processi passa da qui o da `script.fn_e_obsoleto`.

---

{% include-markdown "signature-core.md" %}
