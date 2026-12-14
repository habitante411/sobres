# Sobres de casa

App web de contabilidad doméstica por sobres, al estilo Goodbudget, para usar en familia desde el iPhone.

- Cada sobre tiene un importe mensual que se renueva el día 1. Lo que sobra cuenta como ahorro y lo que se pasa lo resta.
- Los gastos se apuntan con foto o PDF del ticket. El propio móvil lee el importe, la fecha y el comercio, y propone el sobre.
- Un ticket se puede repartir entre varios sobres.
- Incluye galería de tickets, informes con gráficos y exportación a Excel y a PDF.

## Cómo funciona

- **Página:** GitHub Pages (`index.html`, `config.js`).
- **Datos y fotos:** Supabase. Las reglas de acceso están en `setup.sql`.
- **Acceso:** por enlace con clave. Hay dos cuentas:
  - `familia@example.com`: apunta gastos y edita los suyos.
  - `admin@example.com`: además gestiona los sobres y sus importes.

Los enlaces tienen esta forma (la clave va después de `#`, así que nunca llega al servidor de GitHub):

- Familia: `https://<usuario>.github.io/sobres/#f-<contraseña de familia>`
- Administrador: `https://<usuario>.github.io/sobres/#a-<contraseña de admin>`

Las contraseñas **no** están en este repositorio.

## Puesta en marcha

1. En Supabase, crea un proyecto y ejecuta `setup.sql` en **SQL Editor**.
2. En **Authentication → Users**, crea `admin@example.com` y `familia@example.com` con **Auto Confirm User** marcado.
3. En **Authentication → Sign In / Providers**, desactiva **Allow new users to sign up**.
4. Pon la Project URL y la clave *publishable* (o *anon*) en `config.js`.
5. En GitHub, ve a **Settings → Pages → Deploy from a branch** y elige `main` y `/ (root)`.

## Cambiar una clave de acceso

En Supabase, ve a **Authentication → Users**, elige el usuario y cambia su contraseña. El enlace antiguo deja de servir para entrar en móviles nuevos, pero los que ya habían entrado pueden seguir dentro hasta que caduque su sesión. Para echarlos a todos, borra el usuario y vuelve a crearlo con otra contraseña. Los gastos no se pierden, porque no dependen del usuario.
