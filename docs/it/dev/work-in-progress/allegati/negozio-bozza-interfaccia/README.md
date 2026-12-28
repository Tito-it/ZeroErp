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
| `canvas.json` | La disposizione dei quattro schermi |

**I file non si aprono da soli nel browser:** richiedono `support.js`, il motore di claude.ai, che qui non è copiato.
Si leggono come sorgente: struttura, misure, colori e testi sono scritti per intero nel markup.

È un disegno, non codice del progetto: i calcoli che contiene (IVA, totali) non si portano nel frontend.
