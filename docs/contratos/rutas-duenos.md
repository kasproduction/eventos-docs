# Dueños de ruta (M1.5.8)

> **Generado** por `eventos-api-dotnet/scripts/cruzar.sh` y `descruzar.sh` desde `proxy/rutas-csharp.tsv`. No se
> edita a mano (regla 28). Lo que no esta en la tabla lo atiende PHP. Nginx manda por metodo y ruta exacta
> (`proxy/rutas-csharp.conf`); cada respuesta dice quien contesto en `X-Backend: php|dotnet`.

| Metodo | Ruta | Dueño | Cruzada | Medicion |
|---|---|---|---|---|
| GET | `/api/v1/health` | C# | 2026-10-25 | sin medir (M1.5.2) |
| GET | `/api/v1/version` | C# | 2026-10-25 | sin medir (M1.5.2) |
| GET | `/api/v1/auth/me` | C# | 2026-10-25 | MSI 2026-10-25: p95 sostenida PHP 6246 ms / C# 6 ms; CPU por pedido PHP 36,1 ms / C# 5,3 ms (docs/infra/MEDICION-PHP-VS-CSHARP.md) |
| POST | `/api/v1/admin/sessions/{sessionId}/start` | C# | 2026-10-27 | sin medir |
| POST | `/api/v1/admin/sessions/{sessionId}/end` | C# | 2026-10-27 | sin medir |
| POST | `/api/v1/admin/sessions/{sessionId}/cancel` | C# | 2026-10-27 | sin medir |
| POST | `/api/v1/admin/sessions/{sessionId}/delay` | C# | 2026-10-27 | sin medir |
| GET | `/api/v1/events/{eventId}/documents/zip` | C# | 2026-10-29 | sin medir |
| GET | `/api/v1/events/{eventId}/badge` | C# | 2026-11-06 | solo C# (M2.8.2, PHP no la tiene) |
| GET | `/api/v1/events/{eventId}/agenda` | C# | 2026-11-28 | MSI 2026-12-02: p95 sostenida PHP 6778 ms / C# 8 ms; CPU por pedido PHP 42.59 ms / C# 7.55 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/agenda/shared` | C# | 2026-11-28 | MSI 2026-12-02: p95 sostenida PHP 6590 ms / C# 7 ms; CPU por pedido PHP 41.70 ms / C# 6.74 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/agenda/mine` | C# | 2026-11-28 | MSI 2026-12-02: p95 sostenida PHP 5768 ms / C# 5 ms; CPU por pedido PHP 36.97 ms / C# 5.58 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/tracks` | C# | 2026-11-28 | MSI 2026-12-02: p95 sostenida PHP 5695 ms / C# 5 ms; CPU por pedido PHP 36.68 ms / C# 5.54 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/sessions/{sessionId}/calendar.ics` | C# | 2026-11-28 | MSI 2026-12-02: p95 sostenida PHP 6184 ms / C# 7 ms; CPU por pedido PHP 39.27 ms / C# 7.01 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/happening-now` | C# | 2026-11-28 | MSI 2026-12-02: p95 sostenida PHP 5712 ms / C# 6 ms; CPU por pedido PHP 36.69 ms / C# 5.71 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/speakers` | C# | 2026-11-28 | MSI 2026-12-02: p95 sostenida PHP 6014 ms / C# 6 ms; CPU por pedido PHP 38.75 ms / C# 6.40 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/speakers/{speakerId}` | C# | 2026-11-28 | MSI 2026-12-02: p95 sostenida PHP 6285 ms / C# 8 ms; CPU por pedido PHP 39.86 ms / C# 6.87 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/announcements` | C# | 2026-11-28 | MSI 2026-12-02: p95 sostenida PHP 5968 ms / C# 7 ms; CPU por pedido PHP 38.60 ms / C# 7.14 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/pages` | C# | 2026-11-28 | MSI 2026-12-02: p95 sostenida PHP 5608 ms / C# 6 ms; CPU por pedido PHP 36.82 ms / C# 5.83 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/pages/{pageId}` | C# | 2026-11-28 | MSI 2026-12-02: p95 sostenida PHP 5665 ms / C# 6 ms; CPU por pedido PHP 37.22 ms / C# 5.99 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/highlights` | C# | 2026-11-28 | MSI 2026-12-02: p95 sostenida PHP 5481 ms / C# 5 ms; CPU por pedido PHP 36.32 ms / C# 5.15 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/documents` | C# | 2026-11-28 | MSI 2026-12-02: p95 sostenida PHP 5729 ms / C# 6 ms; CPU por pedido PHP 37.23 ms / C# 6.28 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/faqs` | C# | 2026-11-28 | MSI 2026-12-02: p95 sostenida PHP 5363 ms / C# 5 ms; CPU por pedido PHP 35.50 ms / C# 5.03 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/sponsors` | C# | 2026-11-28 | MSI 2026-12-02: p95 sostenida PHP 6164 ms / C# 8 ms; CPU por pedido PHP 39.62 ms / C# 7.18 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/sponsors/shared` | C# | 2026-11-28 | MSI 2026-12-02: p95 sostenida PHP 5955 ms / C# 7 ms; CPU por pedido PHP 38.82 ms / C# 6.21 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/sponsors/mine` | C# | 2026-11-28 | MSI 2026-12-02: p95 sostenida PHP 5368 ms / C# 5 ms; CPU por pedido PHP 35.82 ms / C# 4.67 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/branding` | C# | 2026-11-28 | MSI 2026-12-02: p95 sostenida PHP 5773 ms / C# 7 ms; CPU por pedido PHP 37.56 ms / C# 6.70 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/modules` | C# | 2026-11-28 | MSI 2026-12-02: p95 sostenida PHP 5726 ms / C# 6 ms; CPU por pedido PHP 37.57 ms / C# 5.87 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/mine` | C# | 2026-11-28 | MSI 2026-12-02: p95 sostenida PHP 6562 ms / C# 15 ms; CPU por pedido PHP 41.40 ms / C# 9.17 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/by-slug/{slug}` | C# | 2026-11-28 | MSI 2026-12-02: p95 sostenida PHP 4244 ms / C# 3 ms; CPU por pedido PHP 29.18 ms / C# 3.97 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{slug}/login-slides` | C# | 2026-11-28 | MSI 2026-12-02: p95 sostenida PHP 3457 ms / C# 1 ms; CPU por pedido PHP 27.12 ms / C# 2.45 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/public/events/{slug}/landing` | C# | 2026-11-28 | MSI 2026-12-02: p95 sostenida PHP 3847 ms / C# 2 ms; CPU por pedido PHP 28.18 ms / C# 2.48 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/presets/{type}` | C# | 2026-11-28 | MSI 2026-12-02: p95 sostenida PHP 2381 ms / C# 1 ms; CPU por pedido PHP 24.60 ms / C# 1.39 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/presets/cities/{countryCode}` | C# | 2026-11-28 | MSI 2026-12-02: p95 sostenida PHP 2390 ms / C# 1 ms; CPU por pedido PHP 24.66 ms / C# 1.35 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/registration-fields` | C# | 2026-11-28 | MSI 2026-12-02: p95 sostenida PHP 3996 ms / C# 2 ms; CPU por pedido PHP 28.58 ms / C# 2.62 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/onboarding-fields` | C# | 2026-11-28 | MSI 2026-12-02: p95 sostenida PHP 3809 ms / C# 2 ms; CPU por pedido PHP 27.69 ms / C# 2.59 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/onboarding` | C# | 2026-11-28 | MSI 2026-12-02: p95 sostenida PHP 3977 ms / C# 2 ms; CPU por pedido PHP 28.47 ms / C# 2.65 ms; errores PHP 0.0 % / C# 0.0 % |
| PUT | `/api/v1/events/{eventId}/agenda/{sessionId}/in-person` | C# | 2026-12-02 | solo C# (M4b.7a, PHP no la tiene) |
| GET | `/api/v1/me/profile` | C# | 2026-12-02 | MSI 2026-12-02: p95 sostenida PHP 5086 ms / C# 4 ms; CPU por pedido PHP 33.60 ms / C# 4.19 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/me/onboarding-data` | C# | 2026-12-02 | MSI 2026-12-02: p95 sostenida PHP 5209 ms / C# 4 ms; CPU por pedido PHP 34.18 ms / C# 4.24 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/me/registration-fields` | C# | 2026-12-02 | MSI 2026-12-02: p95 sostenida PHP 5493 ms / C# 5 ms; CPU por pedido PHP 35.70 ms / C# 5.20 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/my-interests` | C# | 2026-12-02 | MSI 2026-12-02: p95 sostenida PHP 5866 ms / C# 6 ms; CPU por pedido PHP 37.68 ms / C# 6.37 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/wall` | C# | 2026-12-02 | MSI 2026-12-02: p95 sostenida PHP 6280 ms / C# 9 ms; CPU por pedido PHP 39.78 ms / C# 7.58 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/wall/shared` | C# | 2026-12-02 | MSI 2026-12-02: p95 sostenida PHP 6151 ms / C# 8 ms; CPU por pedido PHP 39.09 ms / C# 7.05 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/wall/mine` | C# | 2026-12-02 | MSI 2026-12-02: p95 sostenida PHP 5479 ms / C# 4 ms; CPU por pedido PHP 35.63 ms / C# 4.73 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/wall/{postId}/comments` | C# | 2026-12-02 | MSI 2026-12-02: p95 sostenida PHP 6228 ms / C# 7 ms; CPU por pedido PHP 39.31 ms / C# 7.02 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/photos` | C# | 2026-12-02 | MSI 2026-12-02: p95 sostenida PHP 6277 ms / C# 9 ms; CPU por pedido PHP 39.58 ms / C# 7.97 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/photos/mine` | C# | 2026-12-02 | MSI 2026-12-02: p95 sostenida PHP 5601 ms / C# 5 ms; CPU por pedido PHP 36.26 ms / C# 5.19 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/stories` | C# | 2026-12-02 | MSI 2026-12-02: p95 sostenida PHP 5981 ms / C# 7 ms; CPU por pedido PHP 38.14 ms / C# 7.51 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/sessions/{sessionId}/questions` | C# | 2026-12-02 | MSI 2026-12-02: p95 sostenida PHP 6424 ms / C# 11 ms; CPU por pedido PHP 40.36 ms / C# 8.28 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/my-ratings` | C# | 2026-12-02 | MSI 2026-12-02: p95 sostenida PHP 5700 ms / C# 6 ms; CPU por pedido PHP 36.67 ms / C# 5.60 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/my-speaker-ratings` | C# | 2026-12-02 | MSI 2026-12-02: p95 sostenida PHP 5667 ms / C# 6 ms; CPU por pedido PHP 36.47 ms / C# 5.61 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/gamification-config` | C# | 2026-12-02 | MSI 2026-12-02: p95 sostenida PHP 5535 ms / C# 5 ms; CPU por pedido PHP 36.49 ms / C# 5.56 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/gamification/rules` | C# | 2026-12-02 | MSI 2026-12-02: p95 sostenida PHP 5719 ms / C# 6 ms; CPU por pedido PHP 37.40 ms / C# 6.49 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/leaderboard` | C# | 2026-12-02 | MSI 2026-12-02: p95 sostenida PHP 6033 ms / C# 8 ms; CPU por pedido PHP 38.54 ms / C# 7.40 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/leaderboard/shared` | C# | 2026-12-02 | MSI 2026-12-02: p95 sostenida PHP 5802 ms / C# 7 ms; CPU por pedido PHP 37.25 ms / C# 6.54 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/leaderboard/mine` | C# | 2026-12-02 | MSI 2026-12-02: p95 sostenida PHP 5568 ms / C# 5 ms; CPU por pedido PHP 36.25 ms / C# 5.15 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/sessions/{sessionId}/poll/active` | C# | 2026-12-02 | MSI 2026-12-02: p95 sostenida PHP 6431 ms / C# 11 ms; CPU por pedido PHP 41.23 ms / C# 8.47 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/photos/contest` | C# | 2026-12-02 | MSI 2026-12-02: p95 sostenida PHP 6005 ms / C# 11 ms; CPU por pedido PHP 38.53 ms / C# 8.28 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/surveys` | C# | 2026-12-02 | MSI 2026-12-02: p95 sostenida PHP 5900 ms / C# 7 ms; CPU por pedido PHP 38.00 ms / C# 6.72 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/post-event-survey` | C# | 2026-12-02 | MSI 2026-12-02: p95 sostenida PHP 5880 ms / C# 7 ms; CPU por pedido PHP 38.03 ms / C# 6.37 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/attendees` | C# | 2026-12-02 | MSI 2026-12-02: p95 sostenida PHP 6789 ms / C# 11 ms; CPU por pedido PHP 41.95 ms / C# 7.55 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/suggested-contacts` | C# | 2026-12-02 | MSI 2026-12-02: p95 sostenida PHP 5656 ms / C# 6 ms; CPU por pedido PHP 37.10 ms / C# 5.57 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/attendees/{attendeeId}/profile` | C# | 2026-12-02 | MSI 2026-12-02: p95 sostenida PHP 6422 ms / C# 9 ms; CPU por pedido PHP 41.13 ms / C# 7.72 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/rewards` | C# | 2026-12-02 | MSI 2026-12-02: p95 sostenida PHP 5376 ms / C# 5 ms; CPU por pedido PHP 35.56 ms / C# 5.34 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/my-passport` | C# | 2026-12-02 | MSI 2026-12-02: p95 sostenida PHP 5487 ms / C# 7 ms; CPU por pedido PHP 35.68 ms / C# 6.82 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/me/prizes` | C# | 2026-12-02 | MSI 2026-12-02: p95 sostenida PHP 5123 ms / C# 5 ms; CPU por pedido PHP 34.14 ms / C# 4.76 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/me/redemptions` | C# | 2026-12-02 | MSI 2026-12-02: p95 sostenida PHP 5130 ms / C# 5 ms; CPU por pedido PHP 33.82 ms / C# 4.74 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/me/points` | C# | 2026-12-02 | MSI 2026-12-02: p95 sostenida PHP 5090 ms / C# 6 ms; CPU por pedido PHP 33.87 ms / C# 5.70 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/me/contacts` | C# | 2026-12-02 | MSI 2026-12-02: p95 sostenida PHP 5447 ms / C# 6 ms; CPU por pedido PHP 35.58 ms / C# 5.75 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/me/contact-requests` | C# | 2026-12-02 | MSI 2026-12-02: p95 sostenida PHP 5413 ms / C# 6 ms; CPU por pedido PHP 35.69 ms / C# 5.71 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/me/contact-requests/sent` | C# | 2026-12-02 | MSI 2026-12-02: p95 sostenida PHP 5386 ms / C# 6 ms; CPU por pedido PHP 35.20 ms / C# 5.70 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/me/blocked` | C# | 2026-12-02 | MSI 2026-12-02: p95 sostenida PHP 5218 ms / C# 5 ms; CPU por pedido PHP 34.37 ms / C# 4.71 ms; errores PHP 0.0 % / C# 0.0 % |
| DELETE | `/api/v1/events/{eventId}/stories/{storyId}` | C# | 2026-12-02 | escribe: se mide en el servidor real (M4f.1); cruzada porque las lecturas de su modulo salen mejor que PHP (Kamilo 2026-12-02) |
| POST | `/api/v1/events/{eventId}/stories` | C# | 2026-12-02 | escribe: se mide en el servidor real (M4f.1); cruzada porque las lecturas de su modulo salen mejor que PHP (Kamilo 2026-12-02) |
| POST | `/api/v1/events/{eventId}/photos/{photoId}/like` | C# | 2026-12-02 | escribe: se mide en el servidor real (M4f.1); cruzada porque las lecturas de su modulo salen mejor que PHP (Kamilo 2026-12-02) |
| POST | `/api/v1/events/{eventId}/photos` | C# | 2026-12-02 | escribe: se mide en el servidor real (M4f.1); cruzada porque las lecturas de su modulo salen mejor que PHP (Kamilo 2026-12-02) |
| DELETE | `/api/v1/events/{eventId}/photos/{photoId}/like` | C# | 2026-12-02 | escribe: se mide en el servidor real (M4f.1); cruzada porque las lecturas de su modulo salen mejor que PHP (Kamilo 2026-12-02) |
| POST | `/api/v1/contacts/block/{attendeeId}` | C# | 2026-12-02 | escribe: se mide en el servidor real (M4f.1); cruzada porque las lecturas de su modulo salen mejor que PHP (Kamilo 2026-12-02) |
| PUT | `/api/v1/contacts/request/{id}` | C# | 2026-12-02 | escribe: se mide en el servidor real (M4f.1); cruzada porque las lecturas de su modulo salen mejor que PHP (Kamilo 2026-12-02) |
| POST | `/api/v1/contacts/request` | C# | 2026-12-02 | escribe: se mide en el servidor real (M4f.1); cruzada porque las lecturas de su modulo salen mejor que PHP (Kamilo 2026-12-02) |
| DELETE | `/api/v1/contacts/block/{attendeeId}` | C# | 2026-12-02 | escribe: se mide en el servidor real (M4f.1); cruzada porque las lecturas de su modulo salen mejor que PHP (Kamilo 2026-12-02) |
| POST | `/api/v1/events/{eventId}/onboarding/survey` | C# | 2026-12-02 | escribe: se mide en el servidor real (M4f.1); cruzada porque las lecturas de su modulo salen mejor que PHP (Kamilo 2026-12-02) |
| PUT | `/api/v1/events/{eventId}/my-interests` | C# | 2026-12-02 | escribe: se mide en el servidor real (M4f.1); cruzada porque las lecturas de su modulo salen mejor que PHP (Kamilo 2026-12-02) |
| POST | `/api/v1/events/polls/{poll}/vote` | C# | 2026-12-02 | escribe: se mide en el servidor real (M4f.1); cruzada porque las lecturas de su modulo salen mejor que PHP (Kamilo 2026-12-02) |
| DELETE | `/api/v1/me/photo` | C# | 2026-12-02 | escribe: se mide en el servidor real (M4f.1); cruzada porque las lecturas de su modulo salen mejor que PHP (Kamilo 2026-12-02) |
| PUT | `/api/v1/me/profile` | C# | 2026-12-02 | escribe: se mide en el servidor real (M4f.1); cruzada porque las lecturas de su modulo salen mejor que PHP (Kamilo 2026-12-02) |
| PUT | `/api/v1/me/onboarding-data` | C# | 2026-12-02 | escribe: se mide en el servidor real (M4f.1); cruzada porque las lecturas de su modulo salen mejor que PHP (Kamilo 2026-12-02) |
| POST | `/api/v1/me/photo` | C# | 2026-12-02 | escribe: se mide en el servidor real (M4f.1); cruzada porque las lecturas de su modulo salen mejor que PHP (Kamilo 2026-12-02) |
| POST | `/api/v1/events/{eventId}/sessions/{sessionId}/questions` | C# | 2026-12-02 | escribe: se mide en el servidor real (M4f.1); cruzada porque las lecturas de su modulo salen mejor que PHP (Kamilo 2026-12-02) |
| POST | `/api/v1/events/{eventId}/sessions/{sessionId}/questions/{questionId}/upvote` | C# | 2026-12-02 | escribe: se mide en el servidor real (M4f.1); cruzada porque las lecturas de su modulo salen mejor que PHP (Kamilo 2026-12-02) |
| POST | `/api/v1/events/{eventId}/sessions/{sessionId}/rate` | C# | 2026-12-02 | escribe: se mide en el servidor real (M4f.1); cruzada porque las lecturas de su modulo salen mejor que PHP (Kamilo 2026-12-02) |
| POST | `/api/v1/rewards/confirm` | C# | 2026-12-02 | escribe: se mide en el servidor real (M4f.1); cruzada porque las lecturas de su modulo salen mejor que PHP (Kamilo 2026-12-02) |
| POST | `/api/v1/events/{eventId}/rewards/{rewardId}/redeem` | C# | 2026-12-02 | escribe: se mide en el servidor real (M4f.1); cruzada porque las lecturas de su modulo salen mejor que PHP (Kamilo 2026-12-02) |
| POST | `/api/v1/events/{eventId}/speakers/{speakerId}/rate` | C# | 2026-12-02 | escribe: se mide en el servidor real (M4f.1); cruzada porque las lecturas de su modulo salen mejor que PHP (Kamilo 2026-12-02) |
| POST | `/api/v1/events/{eventId}/wall/{postId}/like` | C# | 2026-12-02 | escribe: se mide en el servidor real (M4f.1); cruzada porque las lecturas de su modulo salen mejor que PHP (Kamilo 2026-12-02) |
| POST | `/api/v1/events/{eventId}/wall` | C# | 2026-12-02 | escribe: se mide en el servidor real (M4f.1); cruzada porque las lecturas de su modulo salen mejor que PHP (Kamilo 2026-12-02) |
| POST | `/api/v1/events/{eventId}/wall/{postId}/comments` | C# | 2026-12-02 | escribe: se mide en el servidor real (M4f.1); cruzada porque las lecturas de su modulo salen mejor que PHP (Kamilo 2026-12-02) |
| DELETE | `/api/v1/events/{eventId}/wall/{postId}/like` | C# | 2026-12-02 | escribe: se mide en el servidor real (M4f.1); cruzada porque las lecturas de su modulo salen mejor que PHP (Kamilo 2026-12-02) |
| PUT | `/api/v1/me/registration-fields` | C# | 2026-12-02 | escribe: se mide en el servidor real (M4f.1); cruzada porque las lecturas de su modulo salen mejor que PHP (Kamilo 2026-12-02) |
| POST | `/api/v1/auth/check-email` | C# | 2026-12-03 | sin medir |
| POST | `/api/v1/auth/verify-identity` | C# | 2026-12-03 | sin medir |
| POST | `/api/v1/auth/login` | C# | 2026-12-03 | sin medir |
| POST | `/api/v1/auth/magic-link` | C# | 2026-12-03 | sin medir |
| POST | `/api/v1/auth/verify-magic-link` | C# | 2026-12-03 | sin medir |
| POST | `/api/v1/auth/refresh` | C# | 2026-12-03 | sin medir |
| POST | `/api/v1/auth/verify-email` | C# | 2026-12-03 | sin medir |
| POST | `/api/v1/auth/logout` | C# | 2026-12-03 | sin medir |
| GET | `/api/v1/auth/verify-email/{token}` | C# | 2026-12-03 | sin medir: redirige (302) a la webapp y k6 sigue la redireccion (MSI 2026-12-03: 50 % de errores iguales en PHP y C#, medicion no valida) |
| POST | `/api/v1/auth/forgot-password` | C# | 2026-12-03 | sin medir |
| POST | `/api/v1/auth/reset-password` | C# | 2026-12-03 | sin medir |
| POST | `/api/v1/auth/activate` | C# | 2026-12-03 | sin medir |
| POST | `/api/v1/auth/register` | C# | 2026-12-03 | sin medir |
| POST | `/api/v1/auth/expo-token` | C# | 2026-12-03 | sin medir |
| GET | `/api/v1/auth/web-push-key` | C# | 2026-12-03 | MSI 2026-12-03: p95 sostenida PHP 4623 ms / C# 3 ms; CPU por pedido PHP 31.59 ms / C# 4.02 ms; errores PHP 0.0 % / C# 0.0 % |
| POST | `/api/v1/auth/web-push-subscription` | C# | 2026-12-03 | sin medir |
| DELETE | `/api/v1/auth/web-push-subscription` | C# | 2026-12-03 | sin medir |
| PATCH | `/api/v1/me/email` | C# | 2026-12-03 | sin medir |
| POST | `/api/v1/public/events/{slug}/register` | C# | 2026-12-03 | sin medir |
| POST | `/api/v1/public/handoff` | C# | 2026-12-03 | sin medir |
| POST | `/api/v1/admin/attendees/{attendeeId}/ban` | C# | 2026-12-09 | sin medir |
| DELETE | `/api/v1/admin/attendees/{attendeeId}/ban` | C# | 2026-12-09 | sin medir |
| POST | `/api/v1/admin/games` | C# | 2026-12-09 | sin medir |
| PATCH | `/api/v1/admin/games/{id}` | C# | 2026-12-09 | sin medir |
| DELETE | `/api/v1/admin/games/{id}` | C# | 2026-12-09 | sin medir |
| POST | `/api/v1/admin/games/{id}/close-round` | C# | 2026-12-09 | sin medir |
| POST | `/api/v1/admin/games/{id}/draw` | C# | 2026-12-09 | sin medir |
| GET | `/api/v1/admin/games/{id}/export` | C# | 2026-12-09 | sin medir |
| POST | `/api/v1/admin/games/{id}/launch` | C# | 2026-12-09 | sin medir |
| POST | `/api/v1/admin/games/{id}/next-question` | C# | 2026-12-09 | sin medir |
| GET | `/api/v1/admin/games/{id}/results` | C# | 2026-12-09 | sin medir |
| POST | `/api/v1/admin/games/{id}/spin` | C# | 2026-12-09 | sin medir |
| GET | `/api/v1/admin/sessions/{sessionId}/games` | C# | 2026-12-09 | sin medir |
| GET | `/api/v1/admin/sessions/{sessionId}/live-config` | C# | 2026-12-09 | sin medir |
| PATCH | `/api/v1/admin/sessions/{sessionId}/live-config` | C# | 2026-12-09 | sin medir |
| POST | `/api/v1/checkin` | C# | 2026-12-09 | sin medir |
| GET | `/api/v1/events/attendance-checks/active` | C# | 2026-12-09 | MSI 2026-12-09: p95 sostenida PHP 5153 ms / C# 5 ms; CPU por pedido PHP 34.37 ms / C# 4.65 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/attendance-checks/history` | C# | 2026-12-09 | sin medir |
| GET | `/api/v1/events/attendance-checks/pending` | C# | 2026-12-09 | MSI 2026-12-09: p95 sostenida PHP 5116 ms / C# 5 ms; CPU por pedido PHP 34.36 ms / C# 4.65 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/attendance-checks/report` | C# | 2026-12-09 | sin medir |
| POST | `/api/v1/events/attendance-checks/trigger` | C# | 2026-12-09 | sin medir |
| POST | `/api/v1/events/attendance-checks/{checkId}/confirm` | C# | 2026-12-09 | sin medir |
| GET | `/api/v1/events/attendance-checks/{checkId}/results` | C# | 2026-12-09 | sin medir |
| POST | `/api/v1/events/games/{id}/answer` | C# | 2026-12-09 | sin medir |
| POST | `/api/v1/events/games/{id}/join` | C# | 2026-12-09 | sin medir |
| GET | `/api/v1/events/rooms/{eventId}/occupancy` | C# | 2026-12-09 | sin medir |
| GET | `/api/v1/events/rooms/{roomId}/attendees` | C# | 2026-12-09 | sin medir |
| GET | `/api/v1/events/sessions/{sessionId}/game/active` | C# | 2026-12-09 | MSI 2026-12-09: p95 sostenida PHP 5570 ms / C# 8 ms; CPU por pedido PHP 35.88 ms / C# 7.69 ms; errores PHP 0.0 % / C# 0.0 % |
| POST | `/api/v1/events/staff-checkin/accept-assignment` | C# | 2026-12-09 | sin medir |
| POST | `/api/v1/events/staff-checkin/assign` | C# | 2026-12-09 | sin medir |
| GET | `/api/v1/events/staff-checkin/my-rooms` | C# | 2026-12-09 | sin medir |
| GET | `/api/v1/events/staff-checkin/pending-assignment` | C# | 2026-12-09 | sin medir |
| POST | `/api/v1/events/staff-checkin/reassign` | C# | 2026-12-09 | sin medir |
| POST | `/api/v1/events/staff-checkin/reject-assignment` | C# | 2026-12-09 | sin medir |
| GET | `/api/v1/events/staff-checkin/rooms` | C# | 2026-12-09 | sin medir |
| POST | `/api/v1/events/staff-checkin/scan` | C# | 2026-12-09 | sin medir |
| POST | `/api/v1/events/staff-checkin/scan-batch` | C# | 2026-12-09 | sin medir |
| POST | `/api/v1/events/staff-checkin/unassign` | C# | 2026-12-09 | sin medir |
| POST | `/api/v1/events/support` | C# | 2026-12-09 | sin medir |
| GET | `/api/v1/events/support/mine` | C# | 2026-12-09 | MSI 2026-12-09: p95 sostenida PHP 5272 ms / C# 5 ms; CPU por pedido PHP 34.76 ms / C# 5.10 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/attendance` | C# | 2026-12-09 | sin medir |
| GET | `/api/v1/events/{eventId}/sessions/{sessionId}/live-config` | C# | 2026-12-09 | MSI 2026-12-09: p95 sostenida PHP 5436 ms / C# 7 ms; CPU por pedido PHP 35.41 ms / C# 6.46 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/events/{eventId}/sessions/{sessionId}/questions/pending` | C# | 2026-12-09 | sin medir |
| PATCH | `/api/v1/events/{eventId}/sessions/{sessionId}/questions/{questionId}/moderate` | C# | 2026-12-09 | sin medir |
| GET | `/api/v1/events/{eventId}/sessions/{sessionId}/ratings` | C# | 2026-12-09 | sin medir |
| POST | `/api/v1/events/{eventId}/sponsors/{sponsorId}/contact` | C# | 2026-12-09 | sin medir |
| POST | `/api/v1/events/{eventId}/sponsors/{sponsorId}/favorite` | C# | 2026-12-09 | sin medir |
| DELETE | `/api/v1/events/{eventId}/sponsors/{sponsorId}/favorite` | C# | 2026-12-09 | sin medir |
| POST | `/api/v1/events/{eventId}/sponsors/{sponsorId}/view` | C# | 2026-12-09 | sin medir |
| POST | `/api/v1/events/{eventId}/trivia/{triviaId}/answer` | C# | 2026-12-09 | sin medir |
| POST | `/api/v1/events/{eventId}/visit-stand/{sponsorId}` | C# | 2026-12-09 | sin medir |
| GET | `/api/v1/leads` | C# | 2026-12-09 | sin medir |
| POST | `/api/v1/leads` | C# | 2026-12-09 | sin medir |
| PUT | `/api/v1/leads/{lead}` | C# | 2026-12-09 | sin medir |
| GET | `/api/v1/leads/{lead}/edits` | C# | 2026-12-09 | sin medir |
| GET | `/api/v1/me/leads/export` | C# | 2026-12-09 | sin medir |
| GET | `/api/v1/me/pending-invitations` | C# | 2026-12-09 | MSI 2026-12-09: p95 sostenida PHP 5331 ms / C# 6 ms; CPU por pedido PHP 35.18 ms / C# 5.60 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/me/qr` | C# | 2026-12-09 | MSI 2026-12-09: p95 sostenida PHP 5474 ms / C# 6 ms; CPU por pedido PHP 36.45 ms / C# 5.41 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/me/stand` | C# | 2026-12-09 | sin medir |
| GET | `/api/v1/me/stand/contacts` | C# | 2026-12-09 | sin medir |
| POST | `/api/v1/me/stand/members` | C# | 2026-12-09 | sin medir |
| DELETE | `/api/v1/me/stand/members/{attendeeId}` | C# | 2026-12-09 | sin medir |
| POST | `/api/v1/me/stand/resolve-qr` | C# | 2026-12-09 | sin medir |
| GET | `/api/v1/me/stand/search-attendees` | C# | 2026-12-09 | sin medir |
| POST | `/api/v1/me/stand/share-link` | C# | 2026-12-09 | sin medir |
| GET | `/api/v1/me/stand/stats` | C# | 2026-12-09 | sin medir |
| POST | `/api/v1/me/stand/transfer` | C# | 2026-12-09 | sin medir |
| GET | `/api/v1/pulse/validate` | C# | 2026-12-09 | MSI 2026-12-09: p95 sostenida PHP 2878 ms / C# 1 ms; CPU por pedido PHP 25.52 ms / C# 1.80 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/pulse/{slug}/bootstrap` | C# | 2026-12-09 | MSI 2026-12-09: p95 sostenida PHP 4478 ms / C# 5 ms; CPU por pedido PHP 29.97 ms / C# 5.23 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/pulse/{slug}/checkins` | C# | 2026-12-09 | MSI 2026-12-09: p95 sostenida PHP 4327 ms / C# 3 ms; CPU por pedido PHP 28.92 ms / C# 3.25 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/pulse/{slug}/connections` | C# | 2026-12-09 | MSI 2026-12-09: p95 sostenida PHP 4343 ms / C# 3 ms; CPU por pedido PHP 29.52 ms / C# 3.22 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/pulse/{slug}/leaderboard` | C# | 2026-12-09 | MSI 2026-12-09: p95 sostenida PHP 4237 ms / C# 4 ms; CPU por pedido PHP 28.99 ms / C# 3.88 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/pulse/{slug}/leads` | C# | 2026-12-09 | MSI 2026-12-09: p95 sostenida PHP 4079 ms / C# 2 ms; CPU por pedido PHP 28.64 ms / C# 2.75 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/pulse/{slug}/ratings` | C# | 2026-12-09 | MSI 2026-12-09: p95 sostenida PHP 4289 ms / C# 4 ms; CPU por pedido PHP 29.40 ms / C# 3.32 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/pulse/{slug}/rooms` | C# | 2026-12-09 | MSI 2026-12-09: p95 sostenida PHP 4389 ms / C# 3 ms; CPU por pedido PHP 30.37 ms / C# 2.58 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/pulse/{slug}/social` | C# | 2026-12-09 | MSI 2026-12-09: p95 sostenida PHP 3866 ms / C# 2 ms; CPU por pedido PHP 27.87 ms / C# 2.36 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/rooms/manifest` | C# | 2026-12-09 | MSI 2026-12-09: p95 sostenida PHP 4912 ms / C# 4 ms; CPU por pedido PHP 32.18 ms / C# 3.86 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/rooms/ping` | C# | 2026-12-09 | MSI 2026-12-09: p95 sostenida PHP 4584 ms / C# 4 ms; CPU por pedido PHP 30.67 ms / C# 3.81 ms; errores PHP 0.0 % / C# 0.0 % |
| POST | `/api/v1/rooms/scan` | C# | 2026-12-09 | sin medir |
| POST | `/api/v1/rooms/scan/batch` | C# | 2026-12-09 | sin medir |
| POST | `/api/v1/staff-invitations/{token}/accept` | C# | 2026-12-09 | sin medir |
| GET | `/api/v1/staff-invitations/{token}/info` | C# | 2026-12-09 | MSI 2026-12-09: p95 sostenida PHP 5467 ms / C# 5 ms; CPU por pedido PHP 36.04 ms / C# 5.04 ms; errores PHP 0.0 % / C# 0.0 % |
| POST | `/api/v1/staff-invitations/{token}/reject` | C# | 2026-12-09 | sin medir |
| POST | `/api/v1/track` | C# | 2026-12-09 | sin medir |
| POST | `/api/v1/webhooks/checkin` | C# | 2026-12-09 | sin medir |
| POST | `/api/v1/webhooks/checkin/batch` | C# | 2026-12-09 | sin medir |
| GET | `/api/v1/data-center/events` | C# | 2026-12-16 | sin medir |
| GET | `/api/v1/data-center/multi` | C# | 2026-12-16 | sin medir |
| GET | `/api/v1/data-center/{event}/stats` | C# | 2026-12-16 | sin medir |
| GET | `/api/v1/data-center/{event}/exports` | C# | 2026-12-16 | sin medir |
| POST | `/api/v1/data-center/{event}/export` | C# | 2026-12-16 | sin medir |
| POST | `/api/v1/data-center/{event}/export-all` | C# | 2026-12-16 | sin medir |
| DELETE | `/api/v1/data-center/{event}/export/{id}` | C# | 2026-12-16 | sin medir |
| GET | `/api/v1/data-center/{event}/notifications` | C# | 2026-12-16 | sin medir |
| POST | `/api/v1/data-center/{event}/notifications/read-all` | C# | 2026-12-16 | sin medir |
| DELETE | `/api/v1/data-center/{event}/notifications/clear` | C# | 2026-12-16 | sin medir |
| GET | `/api/v1/data-center/{event}/goals` | C# | 2026-12-16 | sin medir |
| POST | `/api/v1/data-center/{event}/goals` | C# | 2026-12-16 | sin medir |
| DELETE | `/api/v1/data-center/{event}/goals/{metric}` | C# | 2026-12-16 | sin medir |
| GET | `/api/v1/data-center/{event}/scheduled` | C# | 2026-12-16 | sin medir |
| POST | `/api/v1/data-center/{event}/scheduled` | C# | 2026-12-16 | sin medir |
| DELETE | `/api/v1/data-center/{event}/scheduled/{id}` | C# | 2026-12-16 | sin medir |
| GET | `/api/v1/data-center/{event}/embeds` | C# | 2026-12-16 | sin medir |
| POST | `/api/v1/data-center/{event}/embeds` | C# | 2026-12-16 | sin medir |
| DELETE | `/api/v1/data-center/{event}/embeds/{token}` | C# | 2026-12-16 | sin medir |
| GET | `/api/v1/events/{eventId}/my-recap` | C# | 2026-12-16 | MSI 2026-12-16: p95 sostenida PHP 5446 ms / C# 7 ms; CPU por pedido PHP 35.44 ms / C# 7.46 ms; errores PHP 0.0 % / C# 0.0 % (personas sin asistencia: responde threshold_not_met; con el recap armado se mide en M4f.1) |
| GET | `/r/{code}` | C# | 2026-12-16 | sin medir |
| GET | `/dc-embed/{token}` | C# | 2026-12-16 | sin medir |
| GET | `/password/reset/{token}` | C# | 2026-12-16 | sin medir |
| GET | `/join/{token}` | C# | 2026-12-16 | sin medir |
| GET | `/join-team/{token}` | C# | 2026-12-16 | sin medir |
| GET | `/auth/verify-email/{id}/{hash}` | C# | 2026-12-16 | sin medir |
| GET | `/monitor/{sessionId}` | C# | 2026-12-16 | sin medir |
| GET | `/display/session/{sessionId}` | C# | 2026-12-16 | sin medir |
| GET | `/data-center/{resto}` | C# | 2026-12-16 | sin medir |
| POST | `/api/v1/events/{eventId}/agenda/{sessionId}/favorite` | C# | 2026-12-16 | sin medir |
| GET | `/api/v1/sessions/{sessionId}/chat/messages` | C# | 2026-12-16 | MSI 2026-12-16: p95 sostenida PHP 6025 ms / C# 6 ms; CPU por pedido PHP 39.23 ms / C# 6.56 ms; errores PHP 0.0 % / C# 0.0 % |
| GET | `/api/v1/admin/polls` | C# | 2026-12-16 | sin medir |
| POST | `/api/v1/admin/polls` | C# | 2026-12-16 | sin medir |
| POST | `/api/v1/admin/polls/{poll}/start` | C# | 2026-12-16 | sin medir |
| POST | `/api/v1/admin/polls/{poll}/close` | C# | 2026-12-16 | sin medir |
| GET | `/api/v1/admin/polls/{poll}/results` | C# | 2026-12-16 | sin medir |
| POST | `/api/v1/admin/polls/votes/{vote}/approve` | C# | 2026-12-16 | sin medir |
| POST | `/api/v1/admin/polls/votes/approve-batch` | C# | 2026-12-16 | sin medir |
| DELETE | `/api/v1/admin/polls/votes/{vote}` | C# | 2026-12-16 | sin medir |

Ademas, todo `/api/admin/v1/*` es de C# (API del admin nuevo, M2.1.4): Nginx manda el prefijo entero
(`proxy/nginx-api.conf`), sin pasar por esta tabla.

Todo lo demas: PHP.
