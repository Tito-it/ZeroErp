## 📘 Documentazione Concettuale – Funzione `script.fn_check_registro_chiuso`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.inventari](/dbzero/magazzino/tabelle/inventari) — la data del conteggio e il suo stato
> * [magazzino.inventari_righe](/dbzero/magazzino/tabelle/inventari_righe) — gli articoli contati
>
> Approfondimento funzioni:
>
> * [magazzino.fn_scrivi_movimento](/dbzero/magazzino/funzioni/fn_scrivi_movimento) — la primitiva, che la chiama dentro i lucchetti e rifiuta
> * [script.fn_check_documento_interno_registrabile](/dbzero/script/funzioni/fn_check_documento_interno_registrabile) — il pulsante «Registra» dei documenti interni
> * [script.fn_check_ddt_merce](/dbzero/script/funzioni/fn_check_ddt_merce) — il pulsante «Emetti» della bolla
> * [script.fn_check_reso_merce](/dbzero/script/funzioni/fn_check_reso_merce) — la conferma del reso
>
> Guide:
>
> * [Linee guida SQL](/linee-guida-sql) — §12.5 la madre chiama la check
> * [Gestione del magazzino](/guide/gestione-magazzino) — l'inventario e il registro

---

### 🎯 Scopo Principale

Dice se un articolo, in un magazzino, accetta ancora un movimento di un certo giorno; se no, risponde con un motivo
solo, che nomina l'inventario che ha chiuso quel giorno.

Un inventario registrato dice quanta merce c'era alla fine del suo giorno, e corregge il registro
della differenza. Se dopo si scrive un movimento con la data di quel giorno, o di uno precedente,
cambia la giacenza da cui la differenza è partita: la correzione scritta non è più quella giusta.

Un esempio: il registro dice 10, se ne contano 8, l'inventario scrive −2. Poi arriva una bolla
dimenticata, due pezzi usciti il giorno prima della conta. La conta li ha già trovati mancanti:
scaricarli ancora porterebbe la giacenza a 6, con 8 pezzi a scaffale.

---

### Che cosa chiude, e che cosa no

* Chiude **gli articoli contati**, nel magazzino dell'inventario. Un inventario può contarne una
  parte: un articolo che non ha una riga resta libero, e lo stesso articolo negli altri magazzini
  anche.
* Conta la **riga**, non il movimento: un articolo contato senza differenze non ha scritto niente a
  registro, ed è chiuso lo stesso.
* Chiude l'articolo **intero**, anche quando la riga ne conta un lotto o un'ubicazione.
* Chiude il giorno dell'inventario e **tutti i precedenti**; il giorno dopo è aperto.
* Conta solo gli inventari `POSTED`. Uno in bozza, confermato o annullato non chiude niente.

Con più inventari dello stesso articolo il motivo nomina l'**ultimo**, che dice fino a quale giorno
l'articolo è chiuso.

---

### Come si rimedia

Se la merce si è mossa **dopo** la conta, la data del documento è sbagliata: si corregge. Se si era
già mossa **prima**, il conteggio ne ha tenuto conto: il documento si registra con una data
successiva, e una rettifica di pari quantità e segno opposto lo compensa.

⚠️ Cambiare soltanto la data di una bolla uscita davvero prima della conta scarica la merce due
volte.

---

### Chi la chiama

La primitiva la chiama **dentro i lucchetti**, così una registrazione d'inventario in corso finisce
prima che la domanda sia fatta. Le check dei documenti la chiamano prima, per spegnere il pulsante
col motivo: è la stessa funzione, e le due risposte non possono divergere. Bolla, reso e
documenti interni la chiedono per tutti i loro articoli attraverso
[script.fn_primo_registro_chiuso](/dbzero/script/funzioni/fn_primo_registro_chiuso), e ognuno
mette la propria `reason_key`, con le parole del suo documento
([script.fn_motivo_delegato](/dbzero/script/funzioni/fn_motivo_delegato)).

L'annullo di una bolla o di un reso non la incontra: lo storno porta il momento in cui avviene, e un
inventario si registra solo a giorno finito.

Gira coi diritti di chi la chiama: sotto la sicurezza di riga vede gli inventari del perimetro di chi
chiede.

Il giorno è quello dell'azienda: chi ha un istante lo converte prima con
[script.fn_giorno_operativo](/dbzero/script/funzioni/fn_giorno_operativo).

---

### Codici errore

* `E_MAG_REGISTRO_CHIUSO` (`reason` `REGISTRO_CHIUSO`, `reason_key`
  `magazzino.registro.blocco.registro_chiuso`) — il motivo, **ritornato** e non sollevato. Il
  `dettaglio` porta `inventario_id` e `contato_al`.
* `E_MAG_CHIAMATA_NON_VALIDA` — magazzino, articolo o giorno assenti (sollevato): rispondere `[]`
  vorrebbe dire «aperto» a una domanda non fatta.

---

### Test

* `db/pgtap/magazzino/test-inventario-alla-data-v1.sql` — che cosa si chiude e che cosa resta aperto, e
  il rifiuto di rettifica, inventario, trasferimento, bolla e reso;
* `db/pgtap/magazzino/test-fn-scrivi-movimento-controlli-v1.sql` (24 e 25) — il rifiuto della
  primitiva, all'ultimo istante del giorno contato e al primo di quello dopo.

---

### Note di migrazione

* 2026-12-10 — nasce con il taglio dell'inventario alla sua data.

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
