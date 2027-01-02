## 📘 Documentazione Concettuale – Funzione `vendite.fn_resolve_registro_documento`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il punto di partenza, con il padre e la utility
>
> Approfondimento viste:
>
> * [vendite.vw_dash_competenza_attivita](/dbzero/vendite/views/vw_dash_competenza_attivita) — chi la usa per **mostrare** la previsione
>
> Approfondimento funzioni:
>
> * [vendite.fn_build_fattura_key](/dbzero/vendite/funzioni/fn_build_fattura_key) — chi la usa per **scrivere** la fattura
> * [vendite.fn_lookup_registro_id](/dbzero/vendite/funzioni/fn_lookup_registro_id) — la ricerca del registro
> * [vendite.fn_calcola_data_documento](/dbzero/vendite/funzioni/fn_calcola_data_documento) — la data, dal registro trovato qui
> * [script.fn_get_ba_emittente_sr_id](/dbzero/script/funzioni/fn_get_ba_emittente_sr_id) — l'azienda di un billing account
> * [anagrafiche.fn_guard_albero_ba_emittente](/dbzero/anagrafiche/funzioni/fn_guard_albero_ba_emittente) — padre e figlio hanno la stessa azienda
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — la dashboard di competenza e la chiave di una fattura

---

### 🎯 Scopo Principale

Dice su quale registro nascerà una fattura, con quale serie e politica di data, partendo dal billing account della riga.

⭐ La usano chi **scrive** la fattura e chi la **mostra in lista** prima che esista. La previsione e il documento vero
coincidono perché è la stessa funzione, non due che si comportano uguale.

---

### ⛔ I due ancoraggi

È il motivo per cui esiste. La catena legge due cose da due billing account diversi:

| Che cosa | Da dove |
| --- | --- |
| il billing account di **fatturazione** | dal **padre**, quando c'è; altrimenti dalla riga stessa |
| la **utility** | dalla **riga** |

⚠️ Chi ricopia la catena a occhio li scambia, e il difetto è silenzioso: la lista mostra un sezionale e la fattura ne
prende un altro.

Il rischio vive sulla **utility**. L'azienda è la stessa per padre e figlio, e lo impone un guard; la utility no, nessun
vincolo la lega. Ed è uno dei due dati con cui si sceglie il registro.

---

### ⛔ Il parametro dice «riga» apposta

Dev'essere il billing account **della riga**, perché è da lì che esce la utility. Il padre lo trova la funzione.

⚠️ Chi passasse quello di fatturazione, che le liste espongono a portata di mano, avrebbe una previsione plausibile e
sbagliata proprio sui billing account con un padre. Il nome è l'unico presidio possibile.

---

### Che cosa restituisce, e perché

**Sempre una riga**, anche tutta vuota: una vista che la aggancia non perde righe.

⭐ Escono anche gli anelli intermedi: billing account di fatturazione, utility e azienda. Chi scrive la fattura ne ha
bisogno per la sua chiave, e senza li ricalcolerebbe: i due ancoraggi tornerebbero scritti in due posti.

---

### ⛔ Non ferma sui dati

Tipo documento assente, natura non risolta, registro non configurato: esce vuoto. È ciò che la rende usabile da una vista.
I rifiuti stanno sul percorso di scrittura, che quando manca qualcosa richiama le funzioni che sollevano.

L'unica eccezione è il parametro: un billing account vuoto non lo produce nessuna interfaccia, quindi è un guasto del
programma e si ferma subito.

---

### ⛔ Un billing account che non si vede non dà una previsione

La funzione gira coi diritti di chi la chiama, e per un operatore fuori perimetro quella riga **non c'è**. In quel caso si
ferma lì e risponde vuoto, senza cercare un registro con dati mancanti.

> ⭐ «Non lo so» è una risposta. Un registro plausibile è una bugia.

---

### ⚠️ L'azienda si legge col lettore puro

Non con l'involucro che solleva. I due non sono intercambiabili in generale: l'involucro ha un suo ripiego per chi non ha
un billing account. Qui la differenza non si presenta, perché il vuoto è già stato rifiutato; chi riusa questo pezzo
altrove deve saperlo.

La funzione deve inoltre restare di sola lettura: finisce dentro una vista su cui poggiano altre viste.

---

### Come la usa la lista

La vista delle attività la aggancia **solo dove la riga di fattura non esiste ancora**: accanto a una fattura che ha già
la sua data, mostrare che cosa succederebbe rifatturando sarebbe una mezza verità.

⚠️ Conta la riga di fattura, non lo stadio. Un'attività già emessa e non fatturata non ha ancora il documento, e lì la
previsione serve: è anche lo stadio di quelle rimaste orfane di una fattura eliminata.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — billing account assente o non positivo.

---

### Test

* `db/pgtap/vendite/test-registro-documento-previsto-v1.sql` — i due ancoraggi su un padre e un figlio con utility
  diverse, il billing account inesistente che dà tutto vuoto, e la lista che sopravvive a un'attività senza tipo documento.

---

{% include-markdown "signature-core.md" %}
