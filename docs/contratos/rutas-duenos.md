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
| GET | `/api/v1/events/{eventId}/agenda` | C# | 2026-11-28 | MSI 2026-11-28: CPU por pedido PHP 36,78 ms / C# 7,58 ms; p95 sostenida PHP 7065 ms / C# 12 ms (con PHP saturado a esa carga: su p95 es la cola, no el tiempo de un pedido) |
| GET | `/api/v1/events/{eventId}/agenda/shared` | C# | 2026-11-28 | MSI 2026-11-28: CPU por pedido PHP 36,43 ms / C# 6,88 ms; p95 sostenida PHP 6975 ms / C# 9 ms (con PHP saturado a esa carga: su p95 es la cola, no el tiempo de un pedido) |
| GET | `/api/v1/events/{eventId}/agenda/mine` | C# | 2026-11-28 | MSI 2026-11-28: CPU por pedido PHP 33,69 ms / C# 4,79 ms; p95 sostenida PHP 5886 ms / C# 6 ms (con PHP saturado a esa carga: su p95 es la cola, no el tiempo de un pedido) |
| GET | `/api/v1/events/{eventId}/tracks` | C# | 2026-11-28 | MSI 2026-11-28: CPU por pedido PHP 33,76 ms / C# 4,59 ms; p95 sostenida PHP 6030 ms / C# 14 ms (con PHP saturado a esa carga: su p95 es la cola, no el tiempo de un pedido) |
| GET | `/api/v1/events/{eventId}/sessions/{sessionId}/calendar.ics` | C# | 2026-11-28 | MSI 2026-11-28: CPU por pedido PHP 34,78 ms / C# 5,20 ms; p95 sostenida PHP 6537 ms / C# 8 ms (con PHP saturado a esa carga: su p95 es la cola, no el tiempo de un pedido) |
| GET | `/api/v1/events/{eventId}/happening-now` | C# | 2026-11-28 | MSI 2026-11-28: CPU por pedido PHP 34,15 ms / C# 4,82 ms; p95 sostenida PHP 6387 ms / C# 6 ms (con PHP saturado a esa carga: su p95 es la cola, no el tiempo de un pedido) |
| GET | `/api/v1/events/{eventId}/speakers` | C# | 2026-11-28 | MSI 2026-11-28: CPU por pedido PHP 32,61 ms / C# 4,60 ms; p95 sostenida PHP 5490 ms / C# 5 ms (con PHP saturado a esa carga: su p95 es la cola, no el tiempo de un pedido) |
| GET | `/api/v1/events/{eventId}/speakers/{speakerId}` | C# | 2026-11-28 | MSI 2026-11-28: CPU por pedido PHP 33,08 ms / C# 4,70 ms; p95 sostenida PHP 5721 ms / C# 7 ms (con PHP saturado a esa carga: su p95 es la cola, no el tiempo de un pedido) |
| GET | `/api/v1/events/{eventId}/announcements` | C# | 2026-11-28 | MSI 2026-11-28: CPU por pedido PHP 32,52 ms / C# 4,85 ms; p95 sostenida PHP 5568 ms / C# 6 ms (con PHP saturado a esa carga: su p95 es la cola, no el tiempo de un pedido) |
| GET | `/api/v1/events/{eventId}/pages` | C# | 2026-11-28 | MSI 2026-11-28: CPU por pedido PHP 31,79 ms / C# 4,41 ms; p95 sostenida PHP 5276 ms / C# 5 ms (con PHP saturado a esa carga: su p95 es la cola, no el tiempo de un pedido) |
| GET | `/api/v1/events/{eventId}/pages/{pageId}` | C# | 2026-11-28 | MSI 2026-11-28: CPU por pedido PHP 31,91 ms / C# 4,46 ms; p95 sostenida PHP 5321 ms / C# 5 ms (con PHP saturado a esa carga: su p95 es la cola, no el tiempo de un pedido) |
| GET | `/api/v1/events/{eventId}/highlights` | C# | 2026-11-28 | MSI 2026-11-28: CPU por pedido PHP 31,50 ms / C# 4,21 ms; p95 sostenida PHP 5141 ms / C# 4 ms (con PHP saturado a esa carga: su p95 es la cola, no el tiempo de un pedido) |
| GET | `/api/v1/events/{eventId}/documents` | C# | 2026-11-28 | MSI 2026-11-28: CPU por pedido PHP 31,62 ms / C# 4,56 ms; p95 sostenida PHP 5295 ms / C# 5 ms (con PHP saturado a esa carga: su p95 es la cola, no el tiempo de un pedido) |
| GET | `/api/v1/events/{eventId}/faqs` | C# | 2026-11-28 | MSI 2026-11-28: CPU por pedido PHP 30,95 ms / C# 4,18 ms; p95 sostenida PHP 5001 ms / C# 4 ms (con PHP saturado a esa carga: su p95 es la cola, no el tiempo de un pedido) |
| GET | `/api/v1/events/{eventId}/sponsors` | C# | 2026-11-28 | MSI 2026-11-28: CPU por pedido PHP 32,75 ms / C# 4,85 ms; p95 sostenida PHP 5663 ms / C# 7 ms (con PHP saturado a esa carga: su p95 es la cola, no el tiempo de un pedido) |
| GET | `/api/v1/events/{eventId}/sponsors/shared` | C# | 2026-11-28 | MSI 2026-11-28: CPU por pedido PHP 32,30 ms / C# 4,55 ms; p95 sostenida PHP 5499 ms / C# 6 ms (con PHP saturado a esa carga: su p95 es la cola, no el tiempo de un pedido) |
| GET | `/api/v1/events/{eventId}/sponsors/mine` | C# | 2026-11-28 | MSI 2026-11-28: CPU por pedido PHP 31,02 ms / C# 4,06 ms; p95 sostenida PHP 5035 ms / C# 4 ms (con PHP saturado a esa carga: su p95 es la cola, no el tiempo de un pedido) |
| GET | `/api/v1/events/{eventId}/branding` | C# | 2026-11-28 | MSI 2026-11-28: CPU por pedido PHP 31,87 ms / C# 4,68 ms; p95 sostenida PHP 5397 ms / C# 6 ms (con PHP saturado a esa carga: su p95 es la cola, no el tiempo de un pedido) |
| GET | `/api/v1/events/{eventId}/modules` | C# | 2026-11-28 | MSI 2026-11-28: CPU por pedido PHP 31,80 ms / C# 4,46 ms; p95 sostenida PHP 5305 ms / C# 5 ms (con PHP saturado a esa carga: su p95 es la cola, no el tiempo de un pedido) |
| GET | `/api/v1/events/{eventId}/mine` | C# | 2026-11-28 | MSI 2026-11-28: CPU por pedido PHP 33,78 ms / C# 5,53 ms; p95 sostenida PHP 6092 ms / C# 13 ms (con PHP saturado a esa carga: su p95 es la cola, no el tiempo de un pedido) |
| GET | `/api/v1/events/by-slug/{slug}` | C# | 2026-11-28 | MSI 2026-11-28: CPU por pedido PHP 26,21 ms / C# 2,25 ms; p95 sostenida PHP 4366 ms / C# 3 ms (con PHP saturado a esa carga: su p95 es la cola, no el tiempo de un pedido) |
| GET | `/api/v1/events/{slug}/login-slides` | C# | 2026-11-28 | MSI 2026-11-28: CPU por pedido PHP 25,11 ms / C# 1,73 ms; p95 sostenida PHP 3880 ms / C# 1 ms (con PHP saturado a esa carga: su p95 es la cola, no el tiempo de un pedido) |
| GET | `/api/v1/public/events/{slug}/landing` | C# | 2026-11-28 | MSI 2026-11-28: CPU por pedido PHP 25,24 ms / C# 1,78 ms; p95 sostenida PHP 3950 ms / C# 1 ms (con PHP saturado a esa carga: su p95 es la cola, no el tiempo de un pedido) |
| GET | `/api/v1/presets/{type}` | C# | 2026-11-28 | MSI 2026-11-28: CPU por pedido PHP 24,20 ms / C# 1,35 ms; p95 sostenida PHP 3467 ms / C# 1 ms (con PHP saturado a esa carga: su p95 es la cola, no el tiempo de un pedido) |
| GET | `/api/v1/presets/cities/{countryCode}` | C# | 2026-11-28 | MSI 2026-11-28: CPU por pedido PHP 24,20 ms / C# 1,36 ms; p95 sostenida PHP 3451 ms / C# 1 ms (con PHP saturado a esa carga: su p95 es la cola, no el tiempo de un pedido) |
| GET | `/api/v1/events/{eventId}/registration-fields` | C# | 2026-11-28 | MSI 2026-11-28: CPU por pedido PHP 25,55 ms / C# 1,85 ms; p95 sostenida PHP 4046 ms / C# 2 ms (con PHP saturado a esa carga: su p95 es la cola, no el tiempo de un pedido) |
| GET | `/api/v1/events/{eventId}/onboarding-fields` | C# | 2026-11-28 | MSI 2026-11-28: CPU por pedido PHP 25,39 ms / C# 1,81 ms; p95 sostenida PHP 4047 ms / C# 2 ms (con PHP saturado a esa carga: su p95 es la cola, no el tiempo de un pedido) |
| GET | `/api/v1/events/{eventId}/onboarding` | C# | 2026-11-28 | MSI 2026-11-28: CPU por pedido PHP 25,75 ms / C# 1,83 ms; p95 sostenida PHP 4151 ms / C# 2 ms (con PHP saturado a esa carga: su p95 es la cola, no el tiempo de un pedido) |
| PUT | `/api/v1/events/{eventId}/agenda/{sessionId}/in-person` | C# | 2026-12-02 | solo C# (M4b.7a, PHP no la tiene) |

Ademas, todo `/api/admin/v1/*` es de C# (API del admin nuevo, M2.1.4): Nginx manda el prefijo entero
(`proxy/nginx-api.conf`), sin pasar por esta tabla.

Todo lo demas: PHP.
