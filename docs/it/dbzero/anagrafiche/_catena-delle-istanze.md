### 🔗 La catena delle istanze

> **Ultimo aggiornamento**: 15 dicembre 2026

`parent_istanza_id` di `anagrafiche.istanze_utilities` lega un'istanza a quella della fornitura che l'ha
preceduta: sullo stesso punto di prelievo (il subentro) o, per i clienti manuali senza PDP, sulla stessa
chiave soggetto, servizio e azienda (la fornitura che riparte). Chi scrive l'istanza non la sceglie: la
calcola il database, dai clienti.

#### Chi è un anello

Un'istanza è un **anello** della catena quando ha almeno un cliente che **è o è stato una fornitura**: uno
stato dell'elenco di `anagrafiche.fn_stati_cliente_fornitura` (attivo, in richiesta di sospensione, sospeso,
chiuso in ogni sua forma) e un periodo. Il pre-contrattuale, anche con la data di attivazione già scritta,
e l'annullato non fanno anello: l'istanza resta senza precedente finché il suo cliente non si attiva.

Gli anelli si ordinano per **prima attivazione** dei loro clienti e, a parità di giorno, per id
dell'istanza: ognuno ha per precedente l'anello che viene subito prima, il primo non ne ha. Le istanze del
perimetro che non sono anelli restano senza precedente.

#### Due perimetri

| L'istanza | Il perimetro | Chi lo ricalcola |
| --- | --- | --- |
| ha un PDP | tutte le istanze di quel PDP | `anagrafiche.fn_ricalcola_catena_istanze_pdp` |
| è fittizia | le istanze fittizie dei clienti con la stessa chiave soggetto, servizio e azienda | `anagrafiche.fn_ricalcola_catena_istanze_chiave` |
| è vera senza PDP, o non ha clienti | nessuno: l'istanza resta senza precedente | — |

Sulle fittizie gli anelli sono i clienti che occupano la chiave, letti da `anagrafiche.fn_clienti_stessa_chiave`:
la stessa lettura del rifiuto `E_CLIENTE_STESSA_CHIAVE`, così la catena e la regola della chiave non possono
dire due cose diverse. L'azienda della chiave è quella del collegamento del billing account
all'installazione (`script.fn_get_ba_emittente_sr_id_installazione`). Un'istanza fittizia ha un solo
servizio (`E_ISTANZA_FITTIZIA_PIU_UTILITY`), e quindi una chiave sola: con due servizi starebbe in due
catene, e avrebbe due precedenti.

`anagrafiche.fn_ricalcola_catena_dell_istanza` sceglie il perimetro guardando l'istanza ed è la porta che
usano i trigger: chi ha un'istanza in mano non deve sapere in quale catena sta.

#### ⭐ Si ricalcola intera, e scrive solo dove cambia

Ogni ricalcolo riprende **tutto** il perimetro, non il solo anello toccato: un cliente che si annulla, una
data di attivazione spostata indietro, un cliente inserito fra due, rimettono in fila tutti gli anelli in
un colpo, senza cicli. Il ricalcolo riscrive `parent_istanza_id` solo sulle istanze dove il precedente
cambia: una scrittura del cliente che non sposta niente non tocca le istanze, e non fa scattare i loro
trigger (il clone del catasto dalla precedente, per esempio).

Un'istanza non può essere la precedente di sé stessa (`chk_istanze_utilities_parent_non_se_stessa`).

#### Chi fa scattare il ricalcolo

La catena dipende da tre tabelle, e ognuna ha il suo trigger:

| Che cosa cambia | Il trigger | Che cosa ricalcola |
| --- | --- | --- |
| un cliente nasce, cambia data di attivazione o stato, o si cancella | `anagrafiche.trgfn_clienti_ricalcola_catena_istanze` | la catena della sua istanza; sulla cancellazione da un'istanza senza PDP, anche la chiave del cliente tolto |
| un'istanza cambia PDP, o entra o esce dalle fittizie | `anagrafiche.trgfn_istanze_utilities_ricalcola_catena` | la copia del PDP sui suoi clienti; la chiave che lascia uscendo dalle fittizie; il PDP che lascia; la catena in cui sta adesso |
| il collegamento di un billing account all'azienda nasce o cambia azienda | `anagrafiche.trgfn_efba_ricalcola_catena_istanze` | per i clienti del billing account su istanze fittizie, la chiave con l'azienda di prima e quella nuova |

Il PDP di un cliente non fa scattare il suo trigger: è la copia di quello dell'istanza, e l'istanza di un
cliente non cambia. Cambia solo quando lo copia il trigger delle istanze, che ricalcola già il PDP lasciato e la
catena nuova.

Sulla cancellazione di un cliente l'istanza, da sola, non dice più la chiave in cui stava: il trigger la
legge dal cliente tolto. Il collegamento che nasce sposta il billing account dall'azienda predefinita
all'azienda scritta: la chiave di prima è quella della predefinita. La riga della predefinita, che non è il
collegamento di nessun billing account, non fa scattare niente.

#### ⭐ Perché il ricalcolo è privilegiato

Clienti e billing account sono visibili per azienda; il PDP invece è un luogo fisico, e sullo stesso PDP
nel tempo si succedono clienti di aziende diverse. Coi permessi di chi scrive, un cliente di un'altra
azienda sarebbe invisibile, e la catena salterebbe un anello. Le funzioni del ricalcolo, i trigger di
istanze e collegamenti che leggono i clienti, e `anagrafiche.fn_lucchetti_catena_clienti_istanza`, che legge le
chiavi dei clienti di un'istanza, girano coi privilegi del proprietario. Il trigger dei clienti no: gira come chi
scrive, e delega. Le funzioni dei lucchetti che chiama direttamente non leggono tabelle, e per questo restano
eseguibili dall'applicazione.

#### I lucchetti: una catena alla volta

Due operazioni che ricalcolano la stessa catena nello stesso momento leggerebbero ciascuna gli anelli
senza quelli dell'altra. Ogni ricalcolo prende quindi un **lucchetto di transazione** sul suo perimetro,
tenuto fino alla conferma: la seconda operazione aspetta la prima, e ricalcola vedendo il suo risultato.

* La chiave del lucchetto ha una sede sola per perimetro: `anagrafiche.fn_chiave_lucchetto_catena_pdp` per il
  PDP, `anagrafiche.fn_chiave_lucchetto_catena_chiave` per la chiave del cliente manuale. Un perimetro
  incompleto (un PDP che manca, una parte della chiave che manca) non ha lucchetto.
* Chi in un'istruzione ricalcola più perimetri prende **tutti** i suoi lucchetti prima di cominciare, con
  `anagrafiche.fn_prendi_lucchetti_catena`: in ordine crescente, una volta ciascuno. Lo fanno il trigger delle
  istanze (l'istanza che passa da un PDP a un altro, o entra o esce dalle fittizie), quello del collegamento (il
  billing account che cambia azienda), quello dei clienti sulla cancellazione da un'istanza senza PDP (la catena
  dell'istanza e la chiave del cliente tolto) e `anagrafiche.fn_ricalcola_catena_dell_istanza` su un'istanza
  fittizia coi clienti di più chiavi. Due istruzioni che si scambiano due perimetri li prendono nello stesso
  ordine e non si aspettano a vicenda. I ricalcoli che seguono riprendono gli stessi lucchetti, e passano: chi
  li tiene già non aspetta.
* Le chiavi dei lucchetti dei clienti di un'istanza le legge una funzione sola,
  `anagrafiche.fn_lucchetti_catena_clienti_istanza`, che vede anche i clienti di un'altra azienda: la usano i
  trigger dei clienti, delle istanze e del collegamento, e il ricalcolo dell'istanza.

#### ⚠️ Che cosa i lucchetti non coprono

L'ordine vale dentro un'istruzione. Un lucchetto preso da un'istruzione precedente della stessa transazione
e uno preso da un'altra transazione in ordine opposto possono ancora incrociarsi: PostgreSQL scioglie lo
stallo annullando una delle due (`40P01`), e chi la riceve la ripete. Lo stesso può succedere fra un lucchetto della
catena e la riga di un'istanza: chi modifica l'istanza ne blocca la riga prima che il trigger prenda i lucchetti, e
un ricalcolo che li tiene già può dover scrivere il precedente di quella stessa istanza.

#### I test

* `db/pgtap/anagrafiche/test-catena-istanze-v1.sql` — la catena sul PDP (il cliente annullato che esce e il
  successore che si riallaccia, l'inserimento fra due, lo spostamento in testa senza cicli, l'aggiornamento
  che non riscrive, il cliente di un'altra azienda che fa anello), il pre-contrattuale che non è anello finché
  non si attiva, il primo PDP di un'istanza, la catena delle fittizie per chiave (il billing account che
  cambia azienda, l'istanza che esce ed entra nelle fittizie), i rifiuti di istanze e PDP, i lucchetti.
* `db/pgtap/anagrafiche/test-catena-istanze-cancellazione-v1.sql` — il cliente cancellato esce dalla catena,
  sul PDP e sulla chiave.
* `db/pgtap/anagrafiche/test-catena-lucchetti-prima-v1.sql` — il trigger dei clienti non scatta sul PDP; chi
  ricalcola più perimetri prende tutti i lucchetti prima; la funzione delle chiavi dei clienti di un'istanza gira
  coi privilegi del proprietario ed è dell'applicazione, non di tutti.
* `db/pgtap/anagrafiche/test-istanza-cliente-chain.sql` e `db/pgtap/anagrafiche/test-simula-subentro.sql` — la
  catena del subentro sullo stesso PDP.
* `db/pgtap/anagrafiche/test-cliente-manuale-chiave-unica-v1.sql` — la catena nuova di un cliente manuale che
  si collega alla precedente.
