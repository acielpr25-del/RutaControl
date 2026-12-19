# RutaControl

Prototipo PWA para gestión de transporte tercerizado.

## Qué incluye
- Panel resumen.
- Alta y consulta local de transportistas y vehículos.
- Servicios, paquetes y liquidaciones.
- Cambio de estados y exportación CSV.
- Manifest y service worker para instalación como PWA.

## Probar
Abrir `index.html` en un navegador para una prueba básica. Para instalar como PWA, publicar por HTTPS (por ejemplo GitHub Pages).

## Importante: estado de esta entrega
Esta es una **primera versión demostrativa**. Los datos se guardan en el almacenamiento local del navegador de ese teléfono. No hay todavía cuentas reales, sincronización entre dispositivos, seguimiento GPS en vivo, escaneo de códigos, fotografías subidas a servidor ni seguridad multiempresa activa en la interfaz.

El archivo `supabase_schema.sql` contiene una base inicial con aislamiento por empresa mediante Row Level Security. Debe revisarse y completarse el flujo seguro de alta de empresa/administrador antes de usar datos reales. No publicar nunca la clave `service_role`.

## Publicación Android
1. Crear un repositorio GitHub llamado `RutaControl`.
2. Subir el contenido de esta carpeta manteniendo `index.html`, `manifest.json`, `sw.js`, `supabase_schema.sql` y `icons/`.
3. En GitHub: Settings → Pages → Deploy from a branch → `main` → `/ (root)` → Save.
4. Abrir la URL HTTPS de GitHub Pages desde Chrome Android.
5. Menú ⋮ → Instalar aplicación o Añadir a pantalla de inicio.

## Próxima etapa para producción
Conectar autenticación Supabase, perfiles y roles, asignación de empresa, Storage privado para evidencias, políticas RLS por rol y sincronización en tiempo real. Validar permisos y pruebas antes de operar comercialmente.


## Publicación automática
El repositorio incluye un flujo de GitHub Actions para publicar la PWA en GitHub Pages al actualizar la rama `main`.
