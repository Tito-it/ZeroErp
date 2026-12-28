---
search:
  exclude: true
---

# Schema `shop`

## 📚 Tabelle (manuale)
- [ricevute](manual/ricevute.md) — `shop.ricevute` è la testata delle **ricevute**, il documento fiscale del cliente privato che non chiede la fattura. Una riga è una ricevuta già emessa: nasce col suo numero, i suoi totali e l'esito del pagamento, e non ha una bozza né uno stato.

## ⚙️ Funzioni (manuale)
- [trgfn_ricevute_guard_ba_canale](manual/trgfn_ricevute_guard_ba_canale.md) — Rifiuta una ricevuta legata a un conto che non è del canale `SHOP`.
- [trgfn_ricevute_guard_soggetto_da_verificare](manual/trgfn_ricevute_guard_soggetto_da_verificare.md) — Non lascia nascere una ricevuta sul conto di un soggetto **da verificare**, cioè iscritto da sé e non ancora controllato da un operatore.
