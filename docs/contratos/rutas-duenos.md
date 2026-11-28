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
| GET | `/api/v1/events/{eventId}/agenda` | C# | 2026-11-28 | sin medir |
| GET | `/api/v1/events/{eventId}/agenda/shared` | C# | 2026-11-28 | sin medir |
| GET | `/api/v1/events/{eventId}/agenda/mine` | C# | 2026-11-28 | sin medir |
| GET | `/api/v1/events/{eventId}/tracks` | C# | 2026-11-28 | sin medir |
| GET | `/api/v1/events/{eventId}/sessions/{sessionId}/calendar.ics` | C# | 2026-11-28 | sin medir |
| GET | `/api/v1/events/{eventId}/happening-now` | C# | 2026-11-28 | sin medir |
| GET | `/api/v1/events/{eventId}/speakers` | C# | 2026-11-28 | sin medir |
| GET | `/api/v1/events/{eventId}/speakers/{speakerId}` | C# | 2026-11-28 | sin medir |
| GET | `/api/v1/events/{eventId}/announcements` | C# | 2026-11-28 | sin medir |
| GET | `/api/v1/events/{eventId}/pages` | C# | 2026-11-28 | sin medir |
| GET | `/api/v1/events/{eventId}/pages/{pageId}` | C# | 2026-11-28 | sin medir |
| GET | `/api/v1/events/{eventId}/highlights` | C# | 2026-11-28 | sin medir |
| GET | `/api/v1/events/{eventId}/documents` | C# | 2026-11-28 | sin medir |
| GET | `/api/v1/events/{eventId}/faqs` | C# | 2026-11-28 | sin medir |
| GET | `/api/v1/events/{eventId}/sponsors` | C# | 2026-11-28 | sin medir |
| GET | `/api/v1/events/{eventId}/sponsors/shared` | C# | 2026-11-28 | sin medir |
| GET | `/api/v1/events/{eventId}/sponsors/mine` | C# | 2026-11-28 | sin medir |
| GET | `/api/v1/events/{eventId}/branding` | C# | 2026-11-28 | sin medir |
| GET | `/api/v1/events/{eventId}/modules` | C# | 2026-11-28 | sin medir |
| GET | `/api/v1/events/{eventId}/mine` | C# | 2026-11-28 | sin medir |
| GET | `/api/v1/events/by-slug/{slug}` | C# | 2026-11-28 | sin medir |
| GET | `/api/v1/events/{slug}/login-slides` | C# | 2026-11-28 | sin medir |
| GET | `/api/v1/public/events/{slug}/landing` | C# | 2026-11-28 | sin medir |
| GET | `/api/v1/presets/{type}` | C# | 2026-11-28 | sin medir |
| GET | `/api/v1/presets/cities/{countryCode}` | C# | 2026-11-28 | sin medir |
| GET | `/api/v1/events/{eventId}/registration-fields` | C# | 2026-11-28 | sin medir |
| GET | `/api/v1/events/{eventId}/onboarding-fields` | C# | 2026-11-28 | sin medir |
| GET | `/api/v1/events/{eventId}/onboarding` | C# | 2026-11-28 | sin medir |

Ademas, todo `/api/admin/v1/*` es de C# (API del admin nuevo, M2.1.4): Nginx manda el prefijo entero
(`proxy/nginx-api.conf`), sin pasar por esta tabla.

Todo lo demas: PHP.
