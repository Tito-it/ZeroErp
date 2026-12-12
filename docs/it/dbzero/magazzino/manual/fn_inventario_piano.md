## 📘 Documentazione Concettuale – Funzione `magazzino.fn_inventario_piano`

> **Ultimo aggiornamento**: 10 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.inventari](/dbzero/magazzino/tabelle/inventari) — la testata dell'inventario
> * [magazzino.inventari_righe](/dbzero/magazzino/tabelle/inventari_righe) — le righe contate
> * [magazzino.movimenti](/dbzero/magazzino/tabelle/movimenti) — il registro contro cui si confronta
>
> Approfondimento funzioni:
>
> * [magazzino.fn_posta_inventario](/dbzero/magazzino/funzioni/fn_posta_inventario) — chi lo legge per postare
> * [script.fn_check_riga_magazzino](/dbzero/script/funzioni/fn_check_riga_magazzino) — l'esito `NON_POSTABILE`

---

### 🎯 Scopo Principale

**Che cosa scriverà il posting di un inventario, prima di confermare**: una riga per ogni
posizione del magazzino che il registro ha o che il conteggio nomina, con l'esito che avrà.

Il caso da cui nasce: l'articolo A sta in UX a registro, l'inventario lo conta in UY. Postare
carica UY e lascia UX com'è — può essere giusto (spostato senza documento) ma *qualcuno deve
saperlo prima*. Il numero lo dà il database, in una funzione sola che il drawer legge al
passaggio a `CONFIRM` e che il posting legge per scrivere: il posting non rifà il conto per
conto suo.

---

### ⭐ Il registro fino alla chiusura del giorno contato

Un inventario dice quanta merce c'era **alla fine del suo giorno**. Il piano confronta perciò il
contato con il registro fino a lì: entra ogni movimento del giorno dell'inventario e dei giorni
prima, resta fuori tutto ciò che è successo dal giorno dopo. Il giorno è quello dell'azienda
([script.fn_inizio_giorno_operativo](/dbzero/script/funzioni/fn_inizio_giorno_operativo)).

Un esempio: lunedì sera a scaffale ci sono 8 pezzi e il registro ne dice 10. Martedì ne escono 2.
L'inventario di lunedì, registrato mercoledì, corregge di −2, e la giacenza di mercoledì è 6: il
contato di lunedì meno ciò che è uscito martedì.

Il piano non si conserva, si calcola a ogni lettura. Un movimento dei giorni dopo non lo cambia; lo
cambia soltanto un movimento scritto, prima della registrazione, con la data di quel giorno o di
uno precedente. Dopo la registrazione quei movimenti non si scrivono più, per gli articoli contati
([script.fn_check_registro_chiuso](/dbzero/script/funzioni/fn_check_registro_chiuso)).

---

### Una riga per posizione

Una **posizione** è la combinazione di articolo, ubicazione, lotto e seriale. Il piano ne dà
una per ogni posizione che il registro del magazzino **ha** (con giacenza diversa da zero) o
che il conteggio **nomina**, limitandosi agli articoli contati. La giacenza di una posizione è
la somma dei movimenti del magazzino su quella posizione, fino alla chiusura del giorno
dell'inventario:

| `esito` | Che cos'è |
| --- | --- |
| `INV_INIZIALE` | riga contata con differenza positiva su un articolo **mai movimentato** in questo magazzino fino a quel giorno: il primo carico, anche se l'articolo si è mosso nei giorni dopo |
| `RETT_POS` / `RETT_NEG` | riga contata con differenza: verrà postata così |
| `INVARIATA` | riga contata, differenza zero: nessun movimento |
| `NON_CONTATA` | posizione a registro con giacenza che nessuna riga copre (`riga_id` e `qta_contata` vuoti): **resta com'è**. Informazione, non blocco — l'operatore può aggiungere una riga (UX = 0, o UX = 10) o lasciare |
| `NON_POSTABILE` | riga che la primitiva rifiuterebbe — articolo non gestito, lotto/seriale/ubicazione mancanti o non ammessi — con `posting_blocco_reason` e `posting_blocco_reason_key` dal primo motivo di [fn_check_riga_magazzino](/dbzero/script/funzioni/fn_check_riga_magazzino): la stessa funzione che la primitiva chiama |

Per correggere una `NON_POSTABILE` o aggiungere una riga il documento **torna in bozza**
(da `CONFIRM` a `DRAFT`): è la ragione per cui quella transizione esiste.

---

### Legge con gli occhi di chi la chiama

La funzione gira con i permessi di chi la chiama. Letta dall'applicazione, sta sotto la
sicurezza di riga dell'operatore: una testata fuori perimetro dà zero righe (il «non trovato»
lo dà l'applicazione sulla testata). Dentro la registrazione la chiama il verbo, che gira da
proprietario: lì la sicurezza di riga non vale, e il perimetro l'ha già controllato il verbo
sulla testata.

---

### Codici errore

* `E_MAG_CHIAMATA_NON_VALIDA` — l'inventario manca o non è un identificativo valido: chi
  chiama è rotto.

---

### Test

`db/pgtap/magazzino/test-fn-posta-inventario-v1.sql` (test 1, 5, 6, 12-15);
`db/pgtap/magazzino/test-inventario-alla-data-v1.sql` (test 1 e 14: il taglio alla chiusura del
giorno).

---

### Note di migrazione

* 2026-09-18 — nasce con `brief-db-magazzino-lotto-2-motore` (§3 D-L2-n, §6-ter C8).
* 2026-12-10 — `brief-db-revisione-magazzino`: il registro si conta fino alla chiusura del giorno
  dell'inventario; prima contava ogni movimento, di qualunque data.

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
