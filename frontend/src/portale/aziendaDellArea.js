// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: l'azienda da cui si entra nell'area clienti, per le pagine dentro la
//        sua cornice. La legge una volta `AreaClientiLayout` e la offre a chi
//        sta sotto: una pagina che la nomina non la richiede al backend.
// Note: `{ nome, immagine_sha256 }`; `undefined` finche' non si sa, `null` se
//       non si legge. Fuori dalla cornice (uno spec, un'altra area) vale
//       `null`: chi la usa ha il suo testo senza nome.
// ------------------------------------------------------------
import { inject, provide, ref } from 'vue'

const CHIAVE = Symbol('aziendaDellArea')

// Scopo: offre l'azienda (un ref) alle pagine della cornice.
export function fornisciAziendaDellArea(azienda) {
  provide(CHIAVE, azienda)
}

// Scopo: l'azienda della cornice in cui si e', come ref.
export function useAziendaDellArea() {
  return inject(CHIAVE, () => ref(null), true)
}
