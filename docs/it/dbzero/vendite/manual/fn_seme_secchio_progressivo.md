## 📘 Documentazione Concettuale – Funzione `vendite.fn_seme_secchio_progressivo`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.registri_fatturazione_progressivi](/dbzero/vendite/tabelle/registri_fatturazione_progressivi) — i contatori, un «secchio» per riga
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — la politica di azzeramento
>
> Approfondimento funzioni:
>
> * [vendite.fn_get_next_progressivo](/dbzero/vendite/funzioni/fn_get_next_progressivo) — il motore, che lo legge quando crea un secchio
> * [vendite.trgfn_registri_fatturazione_progressivi_guard_non_arretra](/dbzero/vendite/funzioni/trgfn_registri_fatturazione_progressivi_guard_non_arretra) — il guard, che non lascia scendere sotto il seme
> * [vendite.fn_recupero_fatture_insieme](/dbzero/vendite/funzioni/fn_recupero_fatture_insieme) — la domanda del recupero dei numeri
> * [vendite.fn_blocca_sequenza_progressivo](/dbzero/vendite/funzioni/fn_blocca_sequenza_progressivo) — il lucchetto, che prende chi chiama
>
> Guide:
>
> * [Numerazione dei documenti e codici automatici](/guide/numerazione-documenti-e-codici) — «Un contatore non nasce mai sotto il massimo già emesso»

---

### 🎯 Scopo Principale

Calcola il **seme** di un contatore: il numero più alto già consegnato dagli altri contatori con cui si potrebbe scontrare.

Un contatore nuovo parte da lì, e non da zero. Il recupero dei numeri non lo fa scendere più in basso.

---

### Secchio continuo e secchio d'anno

I contatori di un registro e di una serie sono divisi per anno, come secchi. Un registro che azzera ogni anno ha un
secchio per anno; uno che non azzera ne ha uno solo, con anno zero, che li attraversa tutti.

Due secchi si scontrano quando i loro documenti possono cadere nello **stesso anno solare**, perché lì l'unicità del
numero li confronta:

| Il secchio | Con chi si può scontrare |
| --- | --- |
| continuo (anno zero) | con tutti gli altri |
| di un anno | solo col continuo, se c'è |

Se non c'è nessuno con cui scontrarsi il seme è zero, e il primo numero è 1.

---

### ⛔ Non è «il massimo di sempre»

Sotto l'azzeramento annuale il primo documento dell'anno **deve** ripartire da 1: è il senso della politica. Un seme
uguale al massimo in assoluto spegnerebbe l'azzeramento su tutti i registri, e non se ne accorgerebbe nessuno fino al
primo gennaio. Gli altri anni quindi non contano.

---

### A che cosa serve

Un secchio nasce in un anno nuovo, oppure quando qualcuno cambia la politica di un registro che ha già numerato. Nel
secondo caso, partendo da zero, chiederebbe un numero che nell'anno del documento esiste già: la scrittura sarebbe
respinta, il contatore tornerebbe indietro, e al tentativo dopo si ricomincerebbe. Il numeratore resterebbe piantato.

---

### Il lucchetto lo prende chi chiama

La funzione legge gli altri contatori senza bloccarli. Chi la usa per scrivere prende prima la fila della sequenza: senza,
una numerazione contemporanea potrebbe alzare il massimo subito dopo la lettura.

---

### ⚠️ Che cosa oggi non copre

* **Un secchio che esiste già.** Il motore chiede il seme solo quando il secchio **nasce**. Se un registro cambia politica
  e poi torna a quella di prima, ritrova il secchio vecchio e riparte da dove quello era rimasto, anche se nel frattempo
  l'altro è andato avanti (NU-1). Che cosa ne segue è nella pagina del
  [registro](/dbzero/vendite/tabelle/registri_fatturazione).

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — registro assente o non positivo, anno assente o negativo, serie assente.

---

### Test

* `db/pgtap/vendite/test-secchio-nuovo-seme-v1.sql` — il cambio di politica nei due versi, con un secchio nuovo, e
  l'azzeramento annuale che regge.
* `db/pgtap/vendite/test-registri-progressivi-non-arretrano-v1.sql` — il contatore scritto a mano sotto il seme.

---

{% include-markdown "signature-core.md" %}
