## 📘 Documentazione Concettuale – Tabella `vendite.promo_articoli`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.categorie_clienti](/dbzero/anagrafiche/tabelle/categorie_clienti) — dice quali clienti partecipano alle promo
> * [vendite.listini](/dbzero/vendite/tabelle/listini) — da dove viene il prezzo base
> * [catalogo.articoli](/dbzero/catalogo/tabelle/articoli) — l'articolo in promozione
> * [catalogo.unita_misura](/dbzero/catalogo/tabelle/unita_misura) — l'unità del prezzo
>
> Approfondimento funzioni:
>
> * [vendite.fn_resolve_prezzo_listino_v2](/dbzero/vendite/funzioni/fn_resolve_prezzo_listino_v2) — il risolutore che la applica
> * [vendite.fn_promo_vincoli_temporali](/dbzero/vendite/funzioni/fn_promo_vincoli_temporali) — stato, colonne ferme e date minime
> * [vendite.trgfn_promo_articoli_guard_campi_fermi](/dbzero/vendite/funzioni/trgfn_promo_articoli_guard_campi_fermi) — che cosa non si cambia più
> * [vendite.trgfn_promo_articoli_guard_data_driven](/dbzero/vendite/funzioni/trgfn_promo_articoli_guard_data_driven) — niente date nel passato
> * [script.fn_check_articolo_riga](/dbzero/script/funzioni/fn_check_articolo_riga) — quale articolo può avere una promo
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — la promo fra gli stadi del prezzo

---

### 🎯 Scopo Principale

`vendite.promo_articoli` contiene le promozioni temporanee sul prezzo di un articolo: una riga è una promo per una coppia
(articolo, unità di misura) in un periodo. Il risolutore la applica al prezzo base che ha trovato nel contratto o nella categoria
del cliente, e da quel momento il prezzo è quello della promo.

---

### Chi riceve la promo

Lo decide **solo** la categoria del cliente: la riceve il billing account la cui categoria ha `partecipa_promo`. La promo non si
segmenta per categoria: non porta la categoria, e due promo sullo stesso articolo, nella stessa unità e nello stesso periodo sono
vietate. Chi vuole un prezzo diverso per una sola categoria lo scrive nella matrice dei listini di categoria.

---

### ⭐ Come cambia il prezzo: il segno dice la direzione

| Tipo | Prezzo finale | Esempio |
| --- | --- | --- |
| `PERCENTUALE` | prezzo base per (1 + valore / 100) | −10 toglie il dieci per cento |
| `VALORE_FISSO` | prezzo base più il valore | −5 toglie cinque euro |
| `PREZZO_FISSO` | il valore, qualunque sia il prezzo base | 12,50 è il prezzo |

Un valore **negativo è uno sconto**, uno positivo è una maggiorazione: è la stessa convenzione della variazione globale del
contratto e di quella della categoria. Nessun vincolo limita il segno, perché il calcolo li ammette tutti e due.

`PREZZO_FISSO` esiste solo qui: contratto, offerta e matrice delle categorie non lo ammettono.

---

### Prende il posto delle altre variazioni, non si somma

La promo parte sempre dal prezzo **base**, prima della variazione del contratto o della categoria: quella variazione si scarta, così
non nasce un doppio sconto. Parte dal prezzo base anche quando quello è il prezzo che il contratto ha scritto per l'articolo (un
OVERRIDE o un'AGGIUNTA): la promo batte anche quello.

La promo però non crea un prezzo. Il risolutore cerca prima il prezzo base, e se non lo trova si ferma lì: un articolo senza prezzo
resta senza prezzo anche se ha una promo.

⛔ Dentro un kit le promo non si applicano: il prezzo di un componente nel contesto del suo kit è già un prezzo specifico.

---

### Quale articolo può avere una promo

Una promo si crea solo se il calcolo del prezzo la può applicare. Un articolo **solo componente** non ha un prezzo suo, e dentro un
kit le promo non valgono: è rifiutato con `E_PROMO_ARTICOLO_SOLO_COMPONENTE`, in inserimento e quando cambia l'articolo. Il
**composito** è ammesso: riceve la promo quando il contratto gli dà un prezzo con un'eccezione. La ricerca dell'articolo mostra la
stessa regola prima della scelta.

---

### Il periodo

* Ha sempre un inizio e una fine: una promo è temporanea per definizione. La fine è l'ultimo giorno **incluso**.
* Non c'è una colonna di stato: se una promo è futura, iniziata o scaduta lo dicono le date contro il giorno operativo.
* Nello stesso periodo una coppia (articolo, unità) ha al più una promo accesa (`ex_promo_articoli_no_overlap`): il risolutore non
  deve scegliere.
* Le date scritte non vanno nel passato. Su una promo iniziata cambiano solo descrizione, fine e `meta`; su una scaduta niente. Per
  chiudere prima una promo in corso si porta la fine a oggi.
* La fine prima dell'inizio la rifiuta il guard comune delle date (`script.trgfn_guard_date_validita`).

---

### ⚠️ Che cosa oggi non copre

* **L'azienda.** La promo non porta l'emittente e la tabella non ha la sicurezza per riga: un operatore di un'azienda scrive una promo
  che il risolutore applica anche ai clienti delle altre, e ne occupa il periodo per tutte. I listini, che decidono lo stesso prezzo,
  il perimetro ce l'hanno (LI-2).
* **Un prezzo negativo.** Il valore deve solo essere un numero finito: una percentuale sotto −100, uno sconto più grande del prezzo o
  un prezzo fisso negativo danno un prezzo finale sotto zero, e il risolutore lo rende come risolto (LI-3).
* **Il codice è unico fra tutte le aziende.** Chi sceglie un codice già usato da un'altra riceve il rifiuto del vincolo (LI-6).

---

### Codici errore

* `E_PROMO_ARTICOLO_SOLO_COMPONENTE` — l'articolo si vende solo dentro un kit.
* `E_PROMO_RETROATTIVA` — una data scritta nel passato.
* `E_PROMO_INIZIATA_CAMPI_RISTRETTI`, `E_PROMO_SCADUTA_IMMUTABILE` — una colonna ferma.
* `E_DATA_AL_MINORE_DAL` — la fine prima dell'inizio.

---

### Test

* `db/pgtap/vendite/test-promo-articoli-v1.sql` — i tipi di variazione, il valore zero ammesso, il codice unico, la sovrapposizione
  rifiutata, il periodo generato dalle date.
* `db/pgtap/vendite/test-promo-articoli-guard-data-driven-v1.sql` — che cosa si cambia da futura, da iniziata e da scaduta.
* `db/pgtap/vendite/test-promo-vincoli-temporali-v1.sql` — la regola del tempo e i suoi lettori.
* `db/pgtap/vendite/test-fn-resolve-prezzo-listino-v2-v1.sql` — la promo a prezzo fisso che prende il posto del prezzo risolto.

---

### Note di migrazione

* 2026-04-15 — tolto il vincolo che voleva il valore positivo (`chk_promo_articoli_valore`): impediva lo sconto, che è un valore
  negativo.
* 2026-10-14 — entra la regola dell'articolo ammesso.

---

{% include-markdown "signature-core.md" %}
