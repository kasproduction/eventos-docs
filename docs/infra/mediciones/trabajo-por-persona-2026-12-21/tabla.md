| # | Pantalla | Donde | Pedidos a la API | Consultas a la base | De esas, identidad y permisos | Procesador de la Api (ms) | Tiempo de la base (ms) | Del total |
|---|---|---|---|---|---|---|---|---|
| 1 | /es/home | webapp | 22 | 194 | 150 (77 %) | 117 | 30 | 5.0 % |
| 2 | /es/session-stream/240 | webapp | 16 | 138 | 104 (75 %) | 64 | 19 | 3.5 % |
|  | falta costo: /api/v1/sessions/240/poll/active |||||||
| 3 | /es/attendee/1 | webapp | 15 | 138 | 102 (74 %) | 68 | 20 | 3.5 % |
| 4 | /es/networking | webapp | 15 | 134 | 102 (76 %) | 70 | 20 | 3.4 % |
| 5 | /es/desafio | webapp | 15 | 132 | 102 (77 %) | 72 | 19 | 3.4 % |
| 6 | /es/sponsor/1 | webapp | 16 | 124 | 94 (76 %) | 62 | 17 | 3.2 % |
|  | falta costo: /api/v1/events/1/sponsors/1/view, /api/v1/events/1/visit-stand/1 |||||||
| 7 | Mission Control (abrir) | mission control | 11 | 120 | 82 (68 %) | 49 | 17 | 3.1 % |
| 8 | Arranque de la app (en frio) | app | 13 | 119 | 92 (77 %) | 112 | 20 | 3.0 % |
| 9 | /es/sponsors | webapp | 13 | 117 | 96 (82 %) | 66 | 17 | 3.0 % |
| 10 | /es/perfil | webapp | 13 | 113 | 90 (80 %) | 66 | 16 | 2.9 % |
| 11 | /es/mi-agenda | webapp | 12 | 109 | 85 (78 %) | 56 | 15 | 2.8 % |
| 12 | /es/paginas/1 | webapp | 12 | 109 | 88 (81 %) | 56 | 14 | 2.8 % |
| 13 | /es/live | webapp | 12 | 108 | 87 (81 %) | 58 | 15 | 2.8 % |
| 14 | /es/faq | webapp | 12 | 103 | 87 (84 %) | 53 | 14 | 2.6 % |
| 15 | /es/speakers | webapp | 11 | 100 | 80 (80 %) | 53 | 13 | 2.6 % |
| 16 | /es/about | webapp | 11 | 100 | 77 (77 %) | 58 | 13 | 2.6 % |
| 17 | /es/agenda | webapp | 11 | 98 | 75 (77 %) | 53 | 13 | 2.5 % |
| 18 | /es/social | webapp | 11 | 98 | 75 (77 %) | 53 | 13 | 2.5 % |
| 19 | /es/mi-qr | webapp | 12 | 98 | 80 (82 %) | 61 | 15 | 2.5 % |
| 20 | /es/paginas | webapp | 11 | 98 | 78 (80 %) | 53 | 13 | 2.5 % |
| 21 | /es/soporte | webapp | 11 | 96 | 76 (79 %) | 51 | 13 | 2.5 % |
| 22 | /es/speaker/19 | webapp | 11 | 95 | 70 (74 %) | 52 | 13 | 2.4 % |
| 23 | /es/encuestas | webapp | 10 | 92 | 75 (82 %) | 54 | 13 | 2.4 % |
| 24 | /es/session/240 | webapp | 10 | 89 | 70 (79 %) | 50 | 12 | 2.3 % |
| 25 | /es/anuncios | webapp | 10 | 89 | 70 (79 %) | 50 | 12 | 2.3 % |
| 26 | /es/documentos | webapp | 10 | 89 | 70 (79 %) | 50 | 12 | 2.3 % |
| 27 | Volver la app al frente (lo que vencio) | app | 8 | 70 | 54 (77 %) | 72 | 12 | 1.8 % |
| 28 | /admin | panel | 7 | 50 | 24 (48 %) | 23 | 6 | 1.3 % |
| 29 | Desafio / ranking | app | 6 | 48 | 36 (75 %) | 38 | 9 | 1.2 % |
| 30 | /admin/eventos/1/agenda | panel | 6 | 44 | 22 (50 %) | 19 | 5 | 1.1 % |
| 31 | Reconexion del tiempo real | app | 4 | 42 | 35 (83 %) | 35 | 7 | 1.1 % |
| 32 | Networking | app | 5 | 42 | 28 (67 %) | 22 | 8 | 1.1 % |
| 33 | /admin/eventos/1/asistentes | panel | 6 | 41 | 22 (54 %) | 16 | 5 | 1.0 % |
| 34 | /admin/eventos/1/sponsors | panel | 6 | 40 | 22 (55 %) | 15 | 5 | 1.0 % |
| 35 | Sesion en vivo | app | 4 | 40 | 29 (73 %) | 12 | 5 | 1.0 % |
| 36 | Perfil | app | 5 | 39 | 31 (79 %) | 25 | 6 | 1.0 % |
| 37 | /admin/eventos/1 | panel | 5 | 38 | 18 (47 %) | 17 | 4 | 1.0 % |
| 38 | /admin/eventos/1/identidad | panel | 6 | 38 | 21 (55 %) | 15 | 4 | 1.0 % |
| 39 | Social (cada vez que se enfoca) | app | 4 | 37 | 30 (81 %) | 13 | 5 | 0.9 % |
|  | falta costo: /api/v1/events/1/photos/contest |||||||
| 40 | /admin/eventos/1/social | panel | 5 | 35 | 18 (51 %) | 16 | 4 | 0.9 % |
| 41 | /admin/eventos/1/modulos | panel | 5 | 34 | 18 (53 %) | 15 | 4 | 0.9 % |
| 42 | /admin/eventos/1/anuncios | panel | 5 | 33 | 18 (55 %) | 15 | 4 | 0.8 % |
| 43 | /admin/eventos/1/gamificacion | panel | 5 | 33 | 18 (55 %) | 16 | 4 | 0.8 % |
| 44 | /admin/eventos/1/speakers | panel | 5 | 33 | 18 (55 %) | 15 | 4 | 0.8 % |
| 45 | /admin/eventos/1/entrada | panel | 5 | 33 | 18 (55 %) | 15 | 4 | 0.8 % |
| 46 | /admin/eventos/1/encuestas | panel | 5 | 33 | 18 (55 %) | 12 | 4 | 0.8 % |
| 47 | /admin/eventos/1/soporte | panel | 5 | 33 | 18 (55 %) | 16 | 4 | 0.8 % |
| 48 | /admin/eventos/1/staff | panel | 5 | 33 | 19 (58 %) | 15 | 4 | 0.8 % |
| 49 | Votar una encuesta | escritura | 1 | 32 | 5 (16 %) | 45 | 11 | aparte |
| 50 | Registrarse en la landing | escritura | 1 | 31 | 1 (3 %) | 280 | 11 | aparte |
| 51 | Mi agenda (cada vez que se enfoca) | app | 2 | 20 | 17 (85 %) | 14 | 4 | 0.5 % |
| 52 | Mi QR (abrir) | app | 3 | 19 | 15 (79 %) | 14 | 4 | 0.5 % |
| 53 | Speaker | app | 2 | 18 | 16 (89 %) | 6 | 6 | 0.5 % |
| 54 | FAQ | app | 2 | 13 | 12 (92 %) | 2 | 2 | 0.3 % |
| 55 | Encuestas | app | 1 | 13 | 10 (77 %) | 6 | 2 | 0.3 % |
| 56 | Perfil de otra persona | app | 1 | 13 | 4 (31 %) | 2 | 2 | 0.3 % |
| 57 | Sponsors | app | 1 | 11 | 9 (82 %) | 6 | 2 | 0.3 % |
| 58 | Speakers | app | 1 | 9 | 9 (100 %) | 8 | 1 | 0.2 % |
| 59 | Documentos | app | 1 | 9 | 9 (100 %) | 6 | 1 | 0.2 % |
| 60 | /es/e/summit-empresarial-2026 | webapp publica | 2 | 7 | 0 (0 %) | 5 | 1 | 0.2 % |
| 61 | Mi QR (cada 50 s, montada aunque no se vea) | app | 1 | 7 | 5 (71 %) | 7 | 2 | 0.2 % |
| 62 | Onboarding (antes de entrar) | app | 2 | 5 | 0 (0 %) | 6 | 1 | 0.1 % |
| 63 | /es/login | webapp publica | 1 | 1 | 0 (0 %) | 2 | 0 | 0.0 % |
