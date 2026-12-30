## 📘 Documentazione Concettuale – Vista `shop.vw_richieste_prezzo_lista`

> **Ultimo aggiornamento**: 29 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [shop.carrelli_righe](/dbzero/shop/tabelle/carrelli_righe) — la richiesta
> * [shop.carrelli](/dbzero/shop/tabelle/carrelli) — il carrello, che deve essere aperto
> * [anagrafiche.clienti](/dbzero/anagrafiche/tabelle/clienti) — il cliente che chiede
> * [ui.lista_definizione](/dbzero/ui/tabelle/lista_definizione) — la lista configurabile `shop.richieste_prezzo`
>
> Approfondimento viste:
>
> * [shop.vw_richieste_prezzo_azioni](/dbzero/shop/views/vw_richieste_prezzo_azioni) — da cui vengono i motivi delle azioni
> * [shop.vw_articoli_vendibili_lista](/dbzero/shop/views/vw_articoli_vendibili_lista) — la lista degli articoli in vendita
> * [shop.vw_categorie_lista](/dbzero/shop/views/vw_categorie_lista) — la lista delle categorie
>
> Approfondimento funzioni:
>
> * [shop.fn_richiesta_prezzo_stato](/dbzero/shop/funzioni/fn_richiesta_prezzo_stato) — lo stato della riga, lo stesso del cliente
> * [shop.fn_richiesta_prezzo_rispondi](/dbzero/shop/funzioni/fn_richiesta_prezzo_rispondi) — la risposta
> * [shop.fn_richiesta_prezzo_rifiuta](/dbzero/shop/funzioni/fn_richiesta_prezzo_rifiuta) — il rifiuto
>
> Guide:
>
> * [Il negozio dell'area clienti](/guide/negozio-area-clienti) — la lista delle richieste di prezzo
> * [Configurazione liste](/guide/configurazione-liste) — come funziona una lista configurabile

---

### 🎯 Scopo Principale

`shop.vw_richieste_prezzo_lista` è la sorgente della **lista delle richieste di prezzo**: ciò che i clienti hanno
chiesto dal carrello e che un operatore deve decidere, o ha già deciso.

---

### Una riga per richiesta ancora viva

C'è una riga per ogni riga di un carrello **aperto** di cui il cliente ha chiesto il prezzo. Una richiesta esce dalla
lista quando il cliente conferma il carrello, toglie la riga o ne cambia la quantità: in tutti e tre i casi non c'è più
niente da decidere.

Le richieste già decise restano finché il carrello è aperto, col loro esito: servono a vedere che cosa è stato risposto
e se il cliente è stato avvisato.

---

### ⭐ La lista non ricalcola niente

Due cose della riga sono delicate, e la lista le prende da chi le sa:

* **lo stato**, da `shop.fn_richiesta_prezzo_stato`: è lo stesso che legge il cliente, compreso «pronta» per la
  richiesta che il listino ha superato;
* **i motivi delle azioni**, da `shop.vw_richieste_prezzo_azioni`, che li chiede alle funzioni dei verbi.

Se la lista li ricavasse da sé dalle colonne, potrebbe mostrare «in attesa» una richiesta che non si può più decidere.

---

### Di chi è la richiesta

L'azienda della riga è quella del conto del cliente, come la legge il negozio. La lista la mostra perché un operatore con
più aziende deve sapere per chi sta rispondendo.

---

### Chi vede che cosa

La vista gira coi permessi di chi la legge. Un operatore vede le richieste dei clienti delle sue aziende; un cliente non
ne vede nessuna, perché le sue richieste le legge nel suo carrello.

---

### Test

* `db/pgtap/shop/test-negozio-liste-operatore-v1.sql` (1-6, 14-16) — la lista vuota senza richieste, la richiesta in attesa e dopo la risposta, l'uscita alla
  conferma del carrello, chi la vede.
* `db/pgtap/ui/test-lista-colonna-campo-sorgente-in-vista-v1.sql` — ogni colonna iscritta nella lista esiste nella
  vista.

---

### Note di migrazione

* 2026-12-29 — nasce col negozio dell'area clienti.

---

{% include-markdown "signature-core.md" %}
