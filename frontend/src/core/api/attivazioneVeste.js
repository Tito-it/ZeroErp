// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: client API pubblico dell'attivazione di una veste (operatore,
//   portale, shop): verifica del token e conferma. Una strada sola, come il
//   building block del backend (`apps/core/services/invito_veste.py`): fra le
//   porte cambiano solo gli endpoint e la sezione i18n.
// Note: endpoint pubblici (AllowAny), nessun JWT.
//   ⭐ Il CONTRATTO di una porta (la prop `porta` del BB `AttivazioneVestePage`,
//   2026-12-08, regola del 2, ok Tid: la seconda pagina dei link con password
//   e' quella dell'iscrizione da se'):
//     - `i18n`: la sezione delle frasi della pagina;
//     - `valida(token)`: la verifica, che rende `{valid, requires_password}`;
//     - `conferma(token, {newPassword, newPasswordConfirm})`: la conferma
//       (password vuota = il flusso con un clic);
//     - `esito(res)` (facoltativa): `{messaggio, versoLogin}` dalla risposta
//       della conferma. Senza, la frase di successo della sezione e il login.
//   Una porta che non e' una veste (l'iscrizione, `anagrafiche/api/iscrizione`)
//   sta nel suo dominio: `core` non importa i domini.
// ------------------------------------------------------------
import api from '../api'

// Scopo: La password del corpo di una conferma, coi nomi che il BE legge.
//        Senza password da scegliere (il flusso con un clic) i campi non si
//        mandano: il BE li ignorerebbe, per non sovrascrivere la password che
//        la persona usa gia'. La usano tutte le porte (regola del 2,
//        2026-12-08: le vesti e l'iscrizione da se').
export function corpoPassword({ newPassword, newPasswordConfirm } = {}) {
  return newPassword
    ? { new_password: newPassword, new_password_confirm: newPasswordConfirm }
    : {}
}

// Scopo: Una porta di attivazione di una veste: verifica col token nel
//        percorso, conferma col token nel corpo.
function portaVeste({ validatePath, confermaPath, i18n }) {
  return Object.freeze({
    i18n,
    valida: (token) => api.get(validatePath(token)),
    conferma: (token, password) => api.post(confermaPath, { token, ...corpoPassword(password) }),
  })
}

export const PORTE_ATTIVAZIONE = Object.freeze({
  OPERATORE: portaVeste({
    validatePath: (token) => `/auth/attivazione-validate/${token}/`,
    confermaPath: '/auth/attivazione/',
    i18n: 'auth'
  }),
  PORTALE: portaVeste({
    validatePath: (token) => `/portale/attivazione/validate/${token}/`,
    confermaPath: '/portale/attivazione/conferma/',
    i18n: 'portale'
  }),
  SHOP: portaVeste({
    validatePath: (token) => `/shop/attivazione/validate/${token}/`,
    confermaPath: '/shop/attivazione/conferma/',
    i18n: 'shop'
  })
})
