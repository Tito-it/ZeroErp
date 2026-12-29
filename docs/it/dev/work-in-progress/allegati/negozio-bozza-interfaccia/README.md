# Bozza dell'interfaccia del negozio — copia dei sorgenti

Copia del 2026-12-28 della bozza a video descritta in
[brief-fe-negozio-interfaccia](../../brief-fe-negozio-interfaccia.md).

- **Originale:** <https://claude.ai/artifact/HproJQckYSkSUoGYtiWAKM> (privato di Tid), versione `1798476393-1a8c`.
- **La versione:** la bozza è stata approvata il 2026-12-27; quella copiata porta la data del 2026-12-28, 17:46.
  Il confronto fra le due non è stato fatto: la versione del 27 non era disponibile.
- **I dati sono di prova:** nomi, indirizzo, codici e prezzi sono inventati.

| File | Schermo |
| --- | --- |
| `Main.dc.html` | Telefono: catalogo |
| `Product.dc.html` | Telefono: scheda articolo |
| `Cart.dc.html` | Telefono: carrello, con la scelta del documento per il privato |
| `Desktop.dc.html` | Schermo largo: catalogo |
| `canvas.json` | La disposizione degli schermi |

**Seconda proposta, 2026-12-29** (versione `1798553001-551f`), approvata da Tid lo stesso giorno. Un file per schermo, tutti per telefono:

| File | Schermo |
| --- | --- |
| `Supply.dc.html` | Per quale fornitura: il passo 2 dell'ingresso |
| `CartStates.dc.html` | Carrello coi sei stati della riga, non confermabile |
| `PriceChanged.dc.html` | Conferma fermata perché un prezzo è cambiato |
| `Confirmed.dc.html` | Ordine confermato |
| `Orders.dc.html` | I miei ordini |
| `OrderDetail.dc.html` | Dettaglio dell'ordine |
| `EmptyCart.dc.html` | Carrello vuoto |
| `NoResults.dc.html` | Ricerca senza risultati |
| `NoShop.dc.html` | Nessuna fornitura col negozio |

**Terza proposta, 2026-12-29** (chiesta da Tid e approvata lo stesso giorno): le fatture e che cosa resta da pagare.

| File | Schermo |
| --- | --- |
| `Invoices.dc.html` | Fatture: il residuo in testa, poi l'elenco |
| `InvoiceDetail.dc.html` | Dettaglio di una fattura con un insoluto: come pagare, rate, pagamenti ricevuti, PDF |
| `ToPay.dc.html` | Da pagare, rata per rata |
| `NothingToPay.dc.html` | Niente da pagare |

La barra di navigazione ha una voce in più, «Fatture», anche nel Catalogo. Gli altri tre schermi della prima proposta
non sono cambiati.

**I file non si aprono da soli nel browser:** richiedono `support.js`, il motore di claude.ai, che qui non è copiato.
Si leggono come sorgente: struttura, misure, colori e testi sono scritti per intero nel markup.

È un disegno, non codice del progetto: i calcoli che contiene (IVA, totali) non si portano nel frontend.
